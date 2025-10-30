set(CMAKE_SYSTEM_NAME Generic)
set(CMAKE_SYSTEM_PROCESSOR avr)

# Use avr-gcc driver for ASM so -mmcu works across the toolchain
find_program(CMAKE_ASM_COMPILER avr-gcc)
find_program(CMAKE_OBJCOPY avr-objcopy)
find_program(CMAKE_OBJDUMP avr-objdump)

if(CMAKE_ASM_COMPILER STREQUAL "CMAKE_ASM_COMPILER-NOTFOUND")
  message(FATAL_ERROR "avr-gcc not found; install AVR-GCC and retry.")
endif()
if(CMAKE_OBJCOPY STREQUAL "CMAKE_OBJCOPY-NOTFOUND")
  message(FATAL_ERROR "avr-objcopy not found; install AVR binutils and retry.")
endif()
if(CMAKE_OBJDUMP STREQUAL "CMAKE_OBJDUMP-NOTFOUND")
  message(FATAL_ERROR "avr-objdump not found; install AVR binutils and retry.")
endif()

set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

# Pass -mmcu from top-level option
add_compile_options(-mmcu=${MCU} -Os -ffunction-sections -fdata-sections)
add_link_options(   -mmcu=${MCU} -Wl,--gc-sections)
