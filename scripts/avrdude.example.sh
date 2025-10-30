#!/usr/bin/env bash
set -euo pipefail

HEX="${1:-build/avr_boot.hex}"
PROGRAMMER=${PROGRAMMER:-arduino}  # usbasp/arduino/avrisp-mkII...
PART=${PART:-m328p}
PORT=${PORT:-/dev/ttyACM0}
BAUD=${BAUD:-115200}

avrdude -p "${PART}" -c "${PROGRAMMER}" -P "${PORT}" -b "${BAUD}" -U "flash:w:${HEX}:i"

