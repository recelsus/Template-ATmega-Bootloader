# Template ATmega Bootloader

## Overview
This project provides a tidy baseline bootloader you can extend or drop into an existing flow.

* AVR assembly with GCC pre-processing (`.S`) for conditional builds
* Clean CMake/Ninja set-up and reproducible artefacts
* MCU differences hidden behind `include/mcu_switch.h`
* Starts with **ATmega328P**, easy to widen later

---

## Features

* Simple UART protocol: **`PING` / `GO` / page-wise `WRITE`**
* Auto-boot: if no command arrives within a window, control jumps to the application
* Flash helpers for **page erase / page write / temp buffer fill** (`SPM`)
* Centralised build-time configuration via **CMake cache** and **header macros**
* Post-build artefacts: **`.hex`**, **`.bin`**, **`.lss`** (via `avr-objcopy` / `avr-objdump`)

---

## Requirements

* `avr-gcc` and `avr-libc`
* `avr-objcopy`, `avr-objdump`
* `cmake` and **Ninja** (or your preferred generator)

The bundled `toolchain-avr.cmake` fails fast if AVR tools are missing, so you won’t accidentally build with the host toolchain.

---

## Build

```sh
cmake -S . -B build -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE=toolchain-avr.cmake \
  -DMCU=atmega328p \
  -DF_CPU=16000000 \
  -DUART_BAUD=115200 \
  -DBOOT_KB=2
cmake --build build
```

To target a different device, add its register aliases to `include/mcu_switch.h` and pass the right `MCU` name via `-DMCU=`.

---

## Flashing

Use any programmer you fancy. A sample for `avrdude` lives at **`scripts/avrdude.example.sh`**—adjust the part, programmer, and serial port, then run it against **`build/avr_boot.hex`**.

*Mind the fuses:* enable **BOOTRST** and choose **BOOTSZ** to match your `BOOT_KB` setting.

---

## Runtime

* On reset the bootloader disables the watchdog, initialises the stack, and brings up UART.
* During the auto-boot window, any incoming byte enters the command loop; if nothing arrives, the bootloader validates the app reset vector and jumps.
* A compact **jump table** dispatches protocol commands, making handlers dead-simple to add or replace.

---

## Config

Tweak with CMake cache options:

* **`F_CPU`**: CPU clock in hertz (used for UART and delays)
* **`UART_BAUD`**: serial baud rate
* **`BOOT_KB`**: Boot section size (KiB). Converted to the boot origin by `calc_boot_start`.

Override on the assembly side if you prefer:

* **`AUTOBOOT_MS`**: milliseconds before auto-jump (default **1000 ms**)
* **`PAGE_SIZE_BYTES`**: flash page size (default **256 B**)

---

## Protocol (baseline)

* **`0x55 'U'`** → *PING* → responds with **`'K'`**
* **`0x57 'W'`** + **`[addr_lo addr_hi]`** + **`[page bytes]`** → page write → responds **`'K'`**

  * Address is a **word address** pointing at the **page base** (e.g. 256-byte pages on 328P).
* **`0x47 'G'`** → *GO* (jump to application)

---

## Extending

Add new commands by appending entries to the `jump_table` in **`src/protocol.S`** and implementing their handlers.
When moving to other MCUs, define their register aliases and page size inside **`include/mcu_switch.h`**; the rest of the code stays unchanged.

