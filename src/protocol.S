#include "mcu_switch.h"

    .extern uart_rx_byte
    .extern uart_tx_byte
    .extern flash_page_erase
    .extern flash_page_write
    .extern flash_load_word
    .extern jump_to_app

    .section .text.boot, "ax", @progbits
    .global proto_dispatch

/* default page size comes from mcu_switch.h */
#ifndef PAGE_SIZE_BYTES
#  define PAGE_SIZE_BYTES 256
#endif

proto_dispatch:
    /* r22: command */
    ldi  ZL, lo8(jump_table)
    ldi  ZH, hi8(jump_table)
.next:
    lpm  r24, Z+
    cpi  r24, 0x00
    breq .done
    cp   r24, r22
    breq .hit
    adiw ZL, 2
    rjmp .next
.hit:
    lpm  r30, Z+
    lpm  r31, Z+
    ijmp
.done:
    ret

/* --- handlers --- */

handle_ping:
    ldi  r24, 'K'
    rcall uart_tx_byte
    ret

handle_go:
    rjmp jump_to_app

handle_write:
    /* read word address (little endian), Z <= page base */
    rcall uart_rx_byte
    mov  r30, r24
    rcall uart_rx_byte
    mov  r31, r24

    rcall flash_page_erase

    /* load PAGE_SIZE_BYTES bytes to temp buffer (two bytes per loop) */
    ldi  r20, lo8(PAGE_SIZE_BYTES/2)
    ldi  r21, hi8(PAGE_SIZE_BYTES/2)
.load_loop:
    rcall uart_rx_byte
    mov  r0, r24
    rcall uart_rx_byte
    mov  r1, r24
    rcall flash_load_word
    sbiw r20, 1
    brne .load_loop

    /* reset Z to page base before write */
    ldi  r24, lo8(PAGE_SIZE_BYTES/2)
    ldi  r25, hi8(PAGE_SIZE_BYTES/2)
    sub  ZL, r24
    sbc  ZH, r25

    rcall flash_page_write

    ldi  r24, 'K'
    rcall uart_tx_byte
    ret

    .section .rodata, "a", @progbits
jump_table:
    .byte 'U', lo8(handle_ping),  hi8(handle_ping)
    .byte 'G', lo8(handle_go),    hi8(handle_go)
    .byte 'W', lo8(handle_write), hi8(handle_write)
    .byte 0x00, 0x00, 0x00

