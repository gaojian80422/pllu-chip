#include "mmio.h"

static void uart_putc(char c) {
    while (!(UART_STATUS & 1)) {}  /* wait tx_ready */
    UART_TX_DATA = c;
}

static void uart_puts(const char *s) {
    while (*s) uart_putc(*s++);
}

void main(void) {
    /* 喂狗 */
    WDT_RELOAD = 1;

    /* 读CHIP_ID */
    volatile uint32_t id = CHIP_ID;
    (void)id;

    /* 配置UART波特率 115200@125MHz */
    UART_BAUD_DIV = 1084;

    /* 使能所有PLLU */
    PLLU_ENABLE_L = 0xFFFFFFFF;
    PLLU_ENABLE_H = 0xFFFFFFFF;

    /* 使能中断 */
    INT_ENABLE = 0xFF;

    /* 主循环 */
    while (1) {
        WDT_RELOAD = 1;  /* 喂狗 */
    }
}
