"""Debug Unit 测试"""
import numpy as np
import pytest
from sim.debug import DebugUnit
from sim.pllu import Pllu
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode

pytestmark = pytest.mark.smoke


def test_debug_unit_basic_counting():
    """基本计数: 非 stall 周期递增 cycles 和 alive"""
    debug = DebugUnit()
    debug.tick()
    debug.tick()
    debug.tick()
    assert debug.ctr_cycles == 3
    assert debug.alive_counter == 3


def test_debug_unit_stall_counting():
    """stall 计数: 各种 stall 原因正确分类"""
    debug = DebugUnit()
    debug.tick(stall_reason="wait_msg")
    debug.tick(stall_reason="barrier")
    debug.tick(stall_reason="barrier")
    debug.tick(stall_reason="dma_wait")
    debug.tick()  # 正常执行
    assert debug.ctr_cycles == 5
    assert debug.ctr_stall_msg == 1
    assert debug.ctr_stall_barrier == 2
    assert debug.ctr_stall_dma == 1
    assert debug.alive_counter == 1  # 只有最后一个周期执行了指令


def test_debug_unit_mac_counting():
    """MAC 活跃计数"""
    debug = DebugUnit()
    debug.tick(is_mac_active=True)
    debug.tick(is_mac_active=True)
    debug.tick(is_mac_active=False)
    assert debug.ctr_mac == 2


def test_debug_unit_dma_estimate():
    """DMA stall 概念性估算"""
    debug = DebugUnit()
    debug.add_dma_stall_estimate(256)  # 256B / 16 = 16 周期
    assert debug.ctr_stall_dma == 16
    debug.add_dma_stall_estimate(16)   # 16B / 16 = 1 周期
    assert debug.ctr_stall_dma == 17


def test_debug_unit_reset():
    """reset 清零所有计数器"""
    debug = DebugUnit()
    debug.tick()
    debug.tick(stall_reason="barrier")
    debug.add_dma_stall_estimate(128)
    debug.reset()
    assert debug.ctr_cycles == 0
    assert debug.ctr_stall_barrier == 0
    assert debug.ctr_stall_dma == 0
    assert debug.alive_counter == 0


def test_pllu_debug_integration():
    """Pllu 集成: 执行微程序后 debug 计数器正确"""
    pllu = Pllu(pllu_id=0)
    prog = [
        encode(Instruction(Opcode.NOP)),
        encode(Instruction(Opcode.NOP)),
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=42)),
        encode(Instruction(Opcode.HALT)),
    ]
    pllu.sequencer.load_program(prog)
    # 手动执行并调用 step_debug
    while pllu.sequencer.step():
        pllu.step_debug()
    pllu.step_debug()  # HALT 后最后一次

    assert pllu.get_cycle_count() >= 4  # 至少 4 条指令
    breakdown = pllu.get_stall_breakdown()
    assert breakdown["dma"] == 0
    assert breakdown["msg"] == 0
    assert breakdown["barrier"] == 0
