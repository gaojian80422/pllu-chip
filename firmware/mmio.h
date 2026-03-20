#ifndef MMIO_H
#define MMIO_H
#include <stdint.h>

/* 全局控制 0x8000_0000 */
#define MMIO_BASE        0x80000000UL
#define CHIP_ID          (*(volatile uint32_t*)(MMIO_BASE + 0x00))
#define CHIP_STATUS      (*(volatile uint32_t*)(MMIO_BASE + 0x04))
#define PLLU_ENABLE_L    (*(volatile uint32_t*)(MMIO_BASE + 0x08))
#define PLLU_ENABLE_H    (*(volatile uint32_t*)(MMIO_BASE + 0x0C))
#define PLLU_START_L     (*(volatile uint32_t*)(MMIO_BASE + 0x10))
#define PLLU_START_H     (*(volatile uint32_t*)(MMIO_BASE + 0x14))
#define PLLU_STOP_L      (*(volatile uint32_t*)(MMIO_BASE + 0x18))
#define PLLU_STOP_H      (*(volatile uint32_t*)(MMIO_BASE + 0x1C))
#define ERROR_MAP_L      (*(volatile uint32_t*)(MMIO_BASE + 0x20))
#define ERROR_MAP_H      (*(volatile uint32_t*)(MMIO_BASE + 0x24))
#define BARRIER_MASK_L   (*(volatile uint32_t*)(MMIO_BASE + 0x28))
#define BARRIER_MASK_H   (*(volatile uint32_t*)(MMIO_BASE + 0x2C))
#define TEMPERATURE      (*(volatile uint32_t*)(MMIO_BASE + 0x30))
#define WDT_RELOAD       (*(volatile uint32_t*)(MMIO_BASE + 0x34))

/* PLLU调试 0x8000_1000 + n*0x100 */
#define PLLU_DEBUG(n, off) (*(volatile uint32_t*)(0x80001000UL + (n)*0x100 + (off)))

/* DMA 0x8000_5000 */
#define DMA_BASE         0x80005000UL

/* GbE 0x8000_6000 */
#define GBE_BASE         0x80006000UL

/* SD 0x8000_7000 */
#define SD_BASE          0x80007000UL

/* SPI Flash 0x8000_8000 */
#define SPI_BASE         0x80008000UL

/* UART 0x8000_9000 */
#define UART_TX_DATA     (*(volatile uint32_t*)(0x80009000UL + 0x00))
#define UART_RX_DATA     (*(volatile uint32_t*)(0x80009000UL + 0x04))
#define UART_STATUS      (*(volatile uint32_t*)(0x80009000UL + 0x08))
#define UART_BAUD_DIV    (*(volatile uint32_t*)(0x80009000UL + 0x0C))

/* GPIO 0x8000_A000 */
#define GPIO_OUT         (*(volatile uint32_t*)(0x8000A000UL + 0x00))
#define GPIO_IN          (*(volatile uint32_t*)(0x8000A000UL + 0x04))
#define GPIO_DIR         (*(volatile uint32_t*)(0x8000A000UL + 0x08))

/* 中断 0x8000_B000 */
#define INT_PENDING      (*(volatile uint32_t*)(0x8000B000UL + 0x00))
#define INT_ENABLE       (*(volatile uint32_t*)(0x8000B000UL + 0x04))
#define INT_CLEAR        (*(volatile uint32_t*)(0x8000B000UL + 0x08))

/* 定时器 0x8000_C000 */
#define TIMER_COUNT      (*(volatile uint32_t*)(0x8000C000UL + 0x00))
#define TIMER_CMP        (*(volatile uint32_t*)(0x8000C000UL + 0x04))
#define TIMER_CTRL       (*(volatile uint32_t*)(0x8000C000UL + 0x08))

#endif
