"""PlluFullSimTop 64-PLLU 模型级 RTL 回归

目标:
  在 64-PLLU 全配置 RTL (PlluFullSimTop) 上跑通所有已验证模型，
  实现与 Python sim 的 hidden state + token 输出 + 多 token 自回归完全一致。

DUT: PlluFullSimTop — 完整 SoC (64 PLLU + L2 + DMA + SimDram + RISC-V + 外设)
DRAM: 内部 SimDram, cocotb 通过 Verilator 内部数组直接预加载权重。
"""
from __future__ import annotations

import sys
from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

NUM_PLLUS = 64


async def reset_dut(dut):
    """复位 PlluFullSimTop"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    dut.inReset.value = 1
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0
    for _ in range(10):
        await RisingEdge(dut.clk)
    dut.inReset.value = 0
    for _ in range(5):
        await RisingEdge(dut.clk)


@cocotb.test(timeout_time=120, timeout_unit="sec")
async def test_smoke_reset(dut):
    """Smoke: PlluFullSimTop 能正常复位"""
    await reset_dut(dut)
    assert int(dut.io_led.value) == 0, "LED should be 0 after reset"
    cocotb.log.info("smoke reset PASS")
