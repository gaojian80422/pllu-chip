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


@cocotb.test(timeout_time=120, timeout_unit="sec")
async def test_smoke_signal_paths(dut):
    """Smoke: 探索并验证 Verilator 内部信号路径"""
    await reset_dut(dut)

    # 探索 SimDram mem
    found = {}
    for attr in dir(dut):
        a = attr.lower()
        if "simdram" in a and "mem" in a:
            found.setdefault("simdram", []).append(attr)
        if "pllus_0" in a and "l1sram" in a and "mem" in a:
            found.setdefault("l1", []).append(attr)
        if "pllus_0" in a and "iram" in a:
            found.setdefault("iram", []).append(attr)
        if "pllus_0" in a and "halted" in a:
            found.setdefault("halted", []).append(attr)
        if "pllus_0" in a and "regfile" in a:
            found.setdefault("regfile", []).append(attr)

    for key, attrs in found.items():
        for a in attrs[:5]:
            cocotb.log.info(f"  {key}: {a}")

    # 尝试直接访问 SimDram 子模块
    try:
        mem = dut.simDram_1.mem
        test_val = 0xDEADBEEF_CAFEBABE_12345678_9ABCDEF0
        mem[0].value = test_val
        await RisingEdge(dut.clk)  # Verilator 需要时钟沿刷新
        readback = int(mem[0].value)
        cocotb.log.info(f"SimDram mem[0] write/read: wrote {test_val:#034x}, got {readback:#034x}")
        assert readback == test_val, f"mismatch: {readback:#034x}"
    except Exception as e:
        cocotb.log.error(f"SimDram direct access failed: {e}")
        raise

    # 验证 L1 mem 路径
    try:
        pllu0 = dut.socCore.plluCluster_1.pllus_0
        l1_mem = pllu0.l1Sram_64.mem
        l1_mem[0].value = 0x1234_5678_9ABC_DEF0_0FED_CBA9_8765_4321
        await RisingEdge(dut.clk)
        rb = int(l1_mem[0].value)
        assert rb == 0x1234_5678_9ABC_DEF0_0FED_CBA9_8765_4321
        cocotb.log.info(f"L1 mem[0] OK: {rb:#034x}")
    except Exception as e:
        cocotb.log.error(f"L1 mem access failed: {e}")
        raise

    # 验证 IRAM 路径
    try:
        iram = pllu0.seq.iram
        iram[0].value = 0xDEADBEEF
        await RisingEdge(dut.clk)
        rb = int(iram[0].value)
        assert rb == 0xDEADBEEF
        cocotb.log.info(f"IRAM[0] OK: {rb:#010x}")
    except Exception as e:
        cocotb.log.error(f"IRAM access failed: {e}")
        raise

    # 验证 halted 信号路径 (PlluUnit 输出 io_halted)
    try:
        halted = pllu0.io_halted
        cocotb.log.info(f"PLLU 0 halted OK: {int(halted.value)}")
    except Exception as e:
        cocotb.log.error(f"halted access failed: {e}")
        raise

    cocotb.log.info("signal path exploration DONE")
