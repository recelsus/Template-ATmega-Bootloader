#include "mcu_switch.h"
#include "boot_config.h"

    .section .vectors.boot, "ax", @progbits
    .global reset_vector

reset_vector:
    rjmp boot_reset

    .section .text.boot, "ax", @progbits
    .global boot_reset

boot_reset:
    cli

    /* clear WDRF and disable WDT */
    in   r24, MCUSR
    out  MCUSR, r1
    ldi  r24, (1<<WDCE)|(1<<WDE)
    out  WDTCSR, r24
    out  WDTCSR, r1

    /* init stack */
    ldi  r16, high(RAMEND)
    out  SPH, r16
    ldi  r16, low(RAMEND)
    out  SPL, r16

    rjmp boot_main

