#include "mcu_switch.h"

    .section .text.boot, "ax", @progbits
    .global flash_wait_ready, flash_page_erase, flash_page_write, flash_load_word

flash_wait_ready:
.wait:
    in   r24, SPMCSRn
    sbrc r24, SPMEN
    rjmp .wait
    ret

/* Z: word address at page base */
flash_page_erase:
    rcall flash_wait_ready
    ldi  r24, (1<<PGERS)|(1<<SPMEN)
    out  SPMCSRn, r24
    spm
    rcall flash_wait_ready
    ret

flash_page_write:
    rcall flash_wait_ready
    ldi  r24, (1<<PGWRT)|(1<<SPMEN)
    out  SPMCSRn, r24
    spm
    rcall flash_wait_ready
    ret

/* load R1:R0 into temp buffer at Z, post-increment Z by 2 bytes */
flash_load_word:
    rcall flash_wait_ready
    ldi  r24, (1<<SPMEN)
    out  SPMCSRn, r24
    spm
    adiw ZL, 2
    ret

