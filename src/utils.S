#include "mcu_switch.h"

    .section .text.boot, "ax", @progbits
    .global ms_delay, check_app_valid, jump_to_app

/* crude ~1ms delay per call; tune inner loop constant for your F_CPU if needed */
ms_delay:
    /* r24:r25 = ms */
.loop_ms:
    sbiw r24, 1
    brcs .done
    ldi  r18, 200
.inner:
    dec  r18
    brne .inner
    rjmp .loop_ms
.done:
    ret

/* Z=1 if app reset vector word != 0xFFFF */
check_app_valid:
    ldi  ZL, 0x00
    ldi  ZH, 0x00
    lpm  r24, Z+
    lpm  r25, Z
    cpi  r24, 0xFF
    brne .valid
    cpi  r25, 0xFF
    brne .valid
    clz
    ret
.valid:
    sez
    ret

jump_to_app:
    ldi  r30, 0x00
    ldi  r31, 0x00
    ijmp

