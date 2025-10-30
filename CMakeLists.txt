cmake_minimum_required(VERSION 3.20)
project(avr_boot ASM)

# Options (can be overridden via -D)
set(MCU atmega328p CACHE STRING "AVR MCU (e.g. atmega328p)")
set(F_CPU 16000000 CACHE STRING "CPU freq in Hz")
set(UART_BAUD 115200 CACHE STRING "UART baud")
set(BOOT_KB 2 CACHE STRING "Boot section size in KiB for 328P (0.5,1,2,4,8)")

# Flash size hint (for 328P = 32 KiB)
set(FLASH_SIZE 0x8000)

# Derive BOOT_START for 328P (others: extend as needed)
function(calc_boot_start out_var)
  if(${BOOT_KB} EQUAL 8)
    set(${out_var} 0x7000 PARENT_SCOPE)
  elseif(${BOOT_KB} EQUAL 4)
    set(${out_var} 0x7800 PARENT_SCOPE)
  elseif(${BOOT_KB} EQUAL 2)
    set(${out_var} 0x7C00 PARENT_SCOPE)
  elseif(${BOOT_KB} EQUAL 1)
    set(${out_var} 0x7E00 PARENT_SCOPE)
  else()
    set(${out_var} 0x7F00 PARENT_SCOPE) # 0.5 KiB
  endif()
endfunction()
calc_boot_start(BOOT_START)

add_executable(avr_boot
  src/boot_entry.S
  src/boot_main.S
  src/uart.S
  src/flash.S
  src/protocol.S
  src/utils.S
)

# Headers for the preprocessor
target_include_directories(avr_boot PRIVATE ${CMAKE_SOURCE_DIR}/include)

# Preprocessor defs usable from .S via #include "boot_config.h"
target_compile_definitions(avr_boot PRIVATE
  F_CPU=${F_CPU}UL
  UART_BAUD=${UART_BAUD}UL
)

# Linker script & symbols
target_link_options(avr_boot PRIVATE
  -Wl,-T,${CMAKE_SOURCE_DIR}/linker/avr_boot.ld
  -Wl,-Map,${CMAKE_BINARY_DIR}/avr_boot.map
  -Wl,-defsym,BOOT_START=${BOOT_START}
  -Wl,-defsym,FLASH_SIZE=${FLASH_SIZE}
)

# Post build artifacts
add_custom_command(TARGET avr_boot POST_BUILD
  COMMAND ${CMAKE_OBJDUMP} -h -S avr_boot.elf > ${CMAKE_BINARY_DIR}/avr_boot.lss
  COMMAND ${CMAKE_OBJCOPY} -O ihex   avr_boot.elf avr_boot.hex
  COMMAND ${CMAKE_OBJCOPY} -O binary avr_boot.elf avr_boot.bin
)

message(STATUS "MCU=${MCU} F_CPU=${F_CPU} UART_BAUD=${UART_BAUD} BOOT_START=${BOOT_START}")
