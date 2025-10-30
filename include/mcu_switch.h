#ifndef MCU_SWITCH_H
#define MCU_SWITCH_H

#include <avr/io.h>

#if defined(__AVR_ATmega328P__) || defined(__AVR_ATmega328PA__)
#  define UCSRnA  UCSR0A
#  define UCSRnB  UCSR0B
#  define UCSRnC  UCSR0C
#  define UBRRnL  UBRR0L
#  define UBRRnH  UBRR0H
#  define UDRn    UDR0
#  define RXENn   RXEN0
#  define TXENn   TXEN0
#  define UDREn   UDRE0
#  define RXCn    RXC0
#  define SPMCSRn SPMCSR
#else
#  error "Unsupported MCU: add aliases to mcu_switch.h"
#endif

#endif
