/* PLLU-T1 RISC-V Firmware — Phase 2
 * See docs/hardware_spec.md §5 for MMIO register map
 * See docs/hardware_spec.md §10 for boot sequence
 */
#include "mmio.h"

static void uart_putc(char c) {
    while (!(REG_UART_STATUS & 1)) {}  /* wait tx_ready */
    REG_UART_TX_DATA = c;
}

static void uart_puts(const char *s) {
    while (*s) uart_putc(*s++);
}

void main(void) {
    /* 喂狗 */
    REG_WDT_RELOAD = 1;

    /* 读CHIP_ID */
    volatile uint32_t id = REG_CHIP_ID;
    (void)id;

    /* 配置UART波特率 115200@125MHz */
    REG_UART_BAUD_DIV = 1084;

    /* 使能所有PLLU */
    REG_PLLU_ENABLE_LO = 0xFFFFFFFF;
    REG_PLLU_ENABLE_HI = 0xFFFFFFFF;

    /* 使能中断 */
    REG_INT_ENABLE = 0xFF;

    /* 主循环 */
    while (1) {
        REG_WDT_RELOAD = 1;  /* 喂狗 */
    }
}
