/* PLLU-T1 MMIO Register Addresses
 * Generated from docs/hardware_spec.md §5
 */
#ifndef PLLU_MMIO_H
#define PLLU_MMIO_H

#include <stdint.h>

/* Global Control */
#define REG_CHIP_ID          (*(volatile uint32_t*)0x80000000)
#define REG_CHIP_STATUS      (*(volatile uint32_t*)0x80000004)
#define REG_PLLU_ENABLE_LO   (*(volatile uint32_t*)0x80000008)
#define REG_PLLU_ENABLE_HI   (*(volatile uint32_t*)0x8000000C)
#define REG_PLLU_START_LO    (*(volatile uint32_t*)0x80000010)
#define REG_PLLU_START_HI    (*(volatile uint32_t*)0x80000014)
#define REG_PLLU_STOP_LO     (*(volatile uint32_t*)0x80000018)
#define REG_PLLU_STOP_HI     (*(volatile uint32_t*)0x8000001C)
#define REG_ERROR_MAP_LO     (*(volatile uint32_t*)0x80000020)
#define REG_ERROR_MAP_HI     (*(volatile uint32_t*)0x80000024)
#define REG_BARRIER_MASK_LO  (*(volatile uint32_t*)0x80000028)
#define REG_BARRIER_MASK_HI  (*(volatile uint32_t*)0x8000002C)
#define REG_TEMPERATURE      (*(volatile uint16_t*)0x80000030)
#define REG_WDT_RELOAD       (*(volatile uint32_t*)0x80000034)
#define REG_TEMP_THRESHOLD   (*(volatile uint32_t*)0x80000038)

/* Interrupt sources (8源):
 * bit0=DMA, bit1=GbE_rx, bit2=GbE_tx, bit3=TempAlert,
 * bit4=Watchdog, bit5=Timer, bit6=PLLU_error, bit7=UART */

/* PLLU Debug (base + n*0x100, n=0..63) */
#define PLLU_BASE(n)             (0x80001000 + (n)*0x100)
#define REG_PLLU_DEBUG_CTRL(n)   (*(volatile uint32_t*) (PLLU_BASE(n)+0x00))
#define REG_PLLU_BREAKPOINT(n)   (*(volatile uint32_t*) (PLLU_BASE(n)+0x04))
#define REG_PLLU_PC(n)           (*(volatile uint32_t*) (PLLU_BASE(n)+0x08))
#define REG_PLLU_STATUS_REG(n)   (*(volatile uint32_t*) (PLLU_BASE(n)+0x0C))
#define REG_PLLU_ERROR(n)        (*(volatile uint32_t*) (PLLU_BASE(n)+0x30))
#define REG_PLLU_CTR_CYCLES(n)   (*(volatile uint32_t*)(PLLU_BASE(n)+0x40))
#define REG_PLLU_CTR_MAC(n)      (*(volatile uint32_t*)(PLLU_BASE(n)+0x44))
#define REG_PLLU_ALIVE(n)        (*(volatile uint32_t*)(PLLU_BASE(n)+0x54))
#define REG_PLLU_IRAM_ADDR(n)    (*(volatile uint32_t*) (PLLU_BASE(n)+0x80))
#define REG_PLLU_IRAM_DATA(n)    (*(volatile uint32_t*)(PLLU_BASE(n)+0x84))
#define REG_PLLU_L1_ADDR(n)      (*(volatile uint32_t*)(PLLU_BASE(n)+0x88))
#define REG_PLLU_L1_DATA(n)      (*(volatile uint32_t*)(PLLU_BASE(n)+0x8C))

/* DMA */
#define REG_DMA_STATUS       (*(volatile uint32_t*)0x80005000)
#define REG_DMA_ERROR        (*(volatile uint32_t*)0x80005004)
#define REG_DMA_BASE_WEIGHT  (*(volatile uint32_t*)0x80005020)
#define REG_DMA_BASE_KV      (*(volatile uint32_t*)0x80005024)
#define REG_DMA_BASE_ACT     (*(volatile uint32_t*)0x80005028)
#define REG_DMA_TIMEOUT      (*(volatile uint32_t*)0x8000502C)

/* Interrupt Controller */
#define REG_INT_PENDING      (*(volatile uint32_t*)0x8000B000)
#define REG_INT_ENABLE       (*(volatile uint32_t*)0x8000B004)
#define REG_INT_CLEAR        (*(volatile uint32_t*)0x8000B008)

/* UART */
#define REG_UART_TX_DATA     (*(volatile uint32_t*)0x80009000)
#define REG_UART_RX_DATA     (*(volatile uint32_t*)0x80009004)
#define REG_UART_STATUS      (*(volatile uint32_t*)0x80009008)
#define REG_UART_BAUD_DIV    (*(volatile uint32_t*)0x8000900C)

/* Timer */
#define REG_TIMER_COUNT      (*(volatile uint32_t*)0x8000C000)
#define REG_TIMER_CMP        (*(volatile uint32_t*)0x8000C004)
#define REG_TIMER_CTRL       (*(volatile uint32_t*) 0x8000C008)

/* L2 via AXI */
#define L2_AXI_BASE          0x20000000
#define L2_LOGITS_OFFSET     0x7F0000
#define L2_LOGITS_ADDR       (L2_AXI_BASE + L2_LOGITS_OFFSET)

/* Protocol ports */
#define HOST_TCP_PORT         7777
#define TILE_PP_UDP_PORT      7778

#endif /* PLLU_MMIO_H */
