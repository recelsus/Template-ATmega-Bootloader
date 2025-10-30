#ifndef F_CPU
#  define F_CPU 16000000UL
#endif
#ifndef UART_BAUD
#  define UART_BAUD 115200UL
#endif

/* UBRR = F_CPU/(16*BAUD) - 1, rounded */
#define UART_UBRR ((uint16_t)((F_CPU + (16UL*UART_BAUD)/2)/(16UL*UART_BAUD) - 1))

