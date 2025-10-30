#include "mcu_switch.h"
#include "boot_config.h"

    .extern uart_init
    .extern uart_rx_byte
    .extern proto_dispatch
    .extern check_app_valid
    .extern jump_to_app
    .extern ms_delay

    .section .text.boot, "ax", @progbits
    .global boot_main

/* autoboot timeout in ms; change at build time if needed */
#ifndef AUTOBOOT_MS
#  define AUTOBOOT_MS 1000
#endif

boot_main:
    rcall uart_init

#if (AUTOBOOT_MS > 0)
    ldi  r24, lo8(AUTOBOOT_MS)
    ldi  r25, hi8(AUTOBOOT_MS)
    rcall autoboot_wait_or_break
#endif

boot_loop:
    rcall uart_rx_byte
    mov  r22, r24
    rcall proto_dispatch
    rjmp boot_loop

autoboot_wait_or_break:
    /* if data arrives → fall through to command loop; else timeout then jump if app valid */
    movw r26, r24
    cpi  r26, 0
    brne wait_loop
    cpi  r27, 0
    brne wait_loop
    rjmp .timeout
wait_loop:
    /* byte available? */
    sbis UCSRnA, RXCn
    rjmp .no_data
    /* data present -> consume one to drain, leave for dispatcher to continue fresh */
    rcall uart_rx_byte
    ret
.no_data:
    /* 1 ms wait */
    ldi  r24, 1
    clr  r25
    rcall ms_delay
    sbiw r26, 1
    brne wait_loop

    /* timeout */
.timeout:
    rcall check_app_valid
    breq .go_app        /* Z=1 means valid */
    ret
.go_app:
    rjmp jump_to_app
