; Common config for the bootloader

    .set cpu_freq_hz,     16000000     ; board clock
    .set uart_baud,       115200       ; default baud

; Compute UBRR for async normal mode: UBRR = (F_CPU/(16*BAUD))-1
; For other modes, override below.
    .set uart_ubrr,       ((cpu_freq_hz/(16*uart_baud))-1)

; ATmega328P example:
; Flash = 32 KiB, page = 128 words = 256 bytes
    .set page_size_bytes, 256

; ---- Boot section mapping (set this for your BOOTSZ) ----
; 32 KiB flash devices (ATmega328P) typical BOOTSZ options:
; BOOTSZ=00: 4096 words (8 KiB)  -> boot_start = 0x7000
; BOOTSZ=01: 2048 words (4 KiB)  -> boot_start = 0x7800
; BOOTSZ=10: 1024 words (2 KiB)  -> boot_start = 0x7C00
; BOOTSZ=11: 512 words  (1 KiB)  -> boot_start = 0x7E00
; Set this to the physical byte address of your boot section start.
    .set boot_start_addr, 0x7C00       ; 2 KiB boot

; App start (usually 0x0000). ROM will vector here *if* BOOTRST disabled.
; We jump to this when boot stage finishes.
    .set app_reset_addr,  0x0000

; Auto-boot timeout (ms). If 0, no auto jump.
    .set autoboot_timeout_ms, 1000

; Feature flags (bitfield, for conditional assembly)
; bit0: enable_autoboot, bit1: enable_checksum, bit2: verbose_uart
    .set features,        0b00000111

