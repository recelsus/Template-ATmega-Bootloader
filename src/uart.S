#include "mcu_switch.h"
#include "boot_config.h"

    .section .text.boot, "ax", @progbits
    .global uart_init, uart_tx_byte, uart_rx_byte

uart_init:
    /* set baud */
    ldi  r24, lo8(UART_UBRR)
    ldi  r25, hi8(UART_UBRR)
    sts  UBRRnL, r24
    sts  UBRRnH, r25

    /* 8N1 */
    ldi  r24, (1<<UCSZ01)|(1<<UCSZ00)
    sts  UCSRnC, r24

    /* enable RX/TX */
    ldi  r24, (1<<RXENn)|(1<<TXENn)
    sts  UCSRnB, r24
    ret

uart_tx_byte:
    /* r24: byte */
.tx_wait:
    lds  r25, UCSRnA
    sbrs r25, UDREn
    rjmp .tx_wait
    sts  UDRn, r24
    ret

uart_rx_byte:
    /* returns r24 */
.rx_wait:
    lds  r25, UCSRnA
    sbrs r25, RXCn
    rjmp .rx_wait
    lds  r24, UDRn
    ret

