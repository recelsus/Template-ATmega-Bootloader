OUTPUT_FORMAT("elf32-avr","elf32-avr","elf32-avr")
OUTPUT_ARCH(avr)

/* BOOT_START / FLASH_SIZE are provided via -defsym from CMake */
PROVIDE(__boot_start = BOOT_START);

MEMORY
{
  text (rx)  : ORIGIN = BOOT_START, LENGTH = FLASH_SIZE - BOOT_START
  data (rw!x): ORIGIN = 0x800100,   LENGTH = 0x200
}

SECTIONS
{
  .text __boot_start :
  {
    KEEP(*(.vectors.boot))   /* reset vector in boot section */
    *(.text.boot*)
    *(.text*)
    *(.rodata*)
  } > text

  .data : { *(.data*) } > data
  .bss  : { *(.bss*)  } > data
}

