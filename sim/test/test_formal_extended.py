"""Phase 8 Step 8.1-8.3: 形式属性逻辑验证 + Step 8.8: 复位传播

形式 BMC/liveness 需要 SymbiYosys, 但可在 sim 层用有界测试验证属性逻辑:
- DMA 有界活性: 发出后必定在有限步内完成
- Sequencer 无永久 stall: max_cycles 内终止或 halt
- Barrier 有界释放: 所有参与者到达后 6 周期内释放
- 数据写读完整性: L1/L2 写入的数据能正确读回
- 复位传播: reset 清除所有状态
"""
import numpy as np
import pytest
from sim.pllu import Pllu
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode
from sim.sequencer import Sequencer
from sim.l1_sram import L1Sram
from sim.l2_sram import L2Sram
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.barrier import BarrierUnit
from sim.message import MessageUnit
from sim.debug import DebugUnit

pytestmark = pytest.mark.smoke


def _enc(opcode, **kwargs):
    """快捷编码"""
    return encode(Instruction(opcode=opcode, **kwargs))


# ══════════════════════════════════════════════════════════════
# Step 8.1: DMA 有界活性
# ══════════════════════════════════════════════════════════════

class TestDmaEventuallyCompletes:
    """DMA发出后必定在有限步内完成 (功能仿真中同步完成)"""

    def test_dma_eventually_completes_dram_to_l1(self):
        """DRAM→L1 DMA 传输在一步内完成"""
        l1 = L1Sram()
        dram_data = bytes(range(256)) * 4  # 1024B 数据
        dma = DmaController(
            l1=l1,
            dram_read=lambda a, s: dram_data[a:a+s],
            dram_write=lambda a, d: None,
        )
        dma.set_base(DmaBaseSel.WEIGHT, 0)
        count_before = dma.transfer_count
        result = dma.transfer(0, 0, 256, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert result is None, "传输应成功"
        assert dma.transfer_count == count_before + 1, "传输计数应+1"
        # DMA 写入 L1 的 DMA 侧, 用 is_dma=True 读回
        readback = l1.read_block(0, 256, is_dma=True)
        assert bytes(readback) == dram_data[:256]

    def test_dma_eventually_completes_l1_to_dram(self):
        """L1→DRAM DMA 传输在一步内完成"""
        l1 = L1Sram()
        test_data = np.arange(128, dtype=np.uint8)
        # DMA 读 L1 时用 is_dma=True (访问 DMA 侧半区), 所以写也用 is_dma=True
        l1.write_block(0, test_data, is_dma=True)
        dram_storage = {}

        def dram_write(addr, data):
            dram_storage[addr] = bytes(data) if not isinstance(data, bytes) else data

        dma = DmaController(l1=l1, dram_write=dram_write)
        dma.set_base(DmaBaseSel.ACT, 0x1000)
        result = dma.transfer(0, 0, 128, DmaBaseSel.ACT, DmaDirection.L1_TO_DRAM)
        assert result is None
        assert 0x1000 in dram_storage
        assert dram_storage[0x1000] == bytes(test_data)

    def test_dma_eventually_completes_l2_to_l1(self):
        """L2→L1 DMA 传输完成"""
        l1 = L1Sram()
        l2 = L2Sram()
        pattern = np.full(64, 0xAB, dtype=np.uint8)
        l2.write_block(0x100, pattern)
        dma = DmaController(l1=l1, l2=l2)
        result = dma.transfer(0x100, 0, 64, DmaBaseSel.L2_DIRECT, DmaDirection.L2_TO_L1)
        assert result is None
        # DMA 写入 L1 的 DMA 侧, 需用 is_dma=True 读回
        readback = l1.read_block(0, 64, is_dma=True)
        np.testing.assert_array_equal(readback, pattern)

    def test_dma_eventually_completes_l1_to_l2(self):
        """L1→L2 DMA 传输完成"""
        l1 = L1Sram()
        l2 = L2Sram()
        pattern = np.arange(32, dtype=np.uint8)
        # DMA 读 L1 用 is_dma=True 侧, 所以写也用 is_dma=True
        l1.write_block(0, pattern, is_dma=True)
        dma = DmaController(l1=l1, l2=l2)
        result = dma.transfer(0, 0x200, 32, DmaBaseSel.L2_DIRECT, DmaDirection.L1_TO_L2)
        assert result is None
        readback = l2.read_block(0x200, 32)
        np.testing.assert_array_equal(readback, pattern)

    def test_dma_2d_all_rows_complete(self):
        """2D DMA 所有行都完成"""
        l1 = L1Sram()
        dram_data = bytearray(4096)
        for i in range(len(dram_data)):
            dram_data[i] = i & 0xFF

        dma = DmaController(
            l1=l1,
            dram_read=lambda a, s: bytes(dram_data[a:a+s]),
            dram_write=lambda a, d: None,
        )
        dma.set_base(DmaBaseSel.WEIGHT, 0)
        # 4行, 每行32B, 源步长64B, 目标步长32B
        result = dma.transfer_2d(
            row_width=32, src_stride=64, dst_stride=32,
            num_rows=4, src_addr=0, dst_addr=0,
            base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert result is None
        # DMA 写入 L1 的 DMA 侧, 用 is_dma=True 读回
        for row in range(4):
            expected = dram_data[row * 64:row * 64 + 32]
            actual = bytes(l1.read_block(row * 32, 32, is_dma=True))
            assert actual == expected, f"Row {row} mismatch"

    def test_dma_completes_via_sequencer(self):
        """通过 Sequencer 执行 DMA_REQ 指令, 验证 DMA 在指令流内完成"""
        pllu = Pllu(pllu_id=0,
                    dram_read=lambda a, s: bytes([0x42] * s),
                    dram_write=lambda a, d: None)
        pllu.dma.set_base(DmaBaseSel.WEIGHT, 0)
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=0),   # DRAM offset = 0
            _enc(Opcode.LOAD_IMM, dst=2, imm=0),   # L1 offset = 0
            # DMA_REQ: length=2(→32B), base_sel=0(WEIGHT), dir=0(DRAM_TO_L1)
            _enc(Opcode.DMA_REQ, src1=1, src2=2, imm=2),
            _enc(Opcode.DMA_WAIT),
            _enc(Opcode.HALT),
        ]
        pllu.sequencer.load_program(prog)
        cycles = pllu.sequencer.run(max_cycles=100)
        assert pllu.sequencer.halted, "应正常 halt"
        assert cycles <= 10, f"DMA应快速完成, 实际 {cycles} 周期"
        # DMA 写入 L1 的 DMA 侧 (DRAM_TO_L1 用 is_dma=True 写入)
        data = pllu.l1.read_block(0, 32, is_dma=True)
        assert all(b == 0x42 for b in data)


# ══════════════════════════════════════════════════════════════
# Step 8.2: Sequencer 无永久 stall
# ══════════════════════════════════════════════════════════════

class TestSequencerNoPermanentStall:
    """Sequencer 不会永久卡住: max_cycles 内终止或 halt"""

    def test_simple_program_halts(self):
        """简单程序(无同步)必定 halt"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=100),
            _enc(Opcode.LOAD_IMM, dst=2, imm=200),
            _enc(Opcode.ADD_R, dst=3, src1=1, src2=2),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        cycles = seq.run(max_cycles=1000)
        assert seq.halted, "简单程序应 halt"
        assert cycles == 4

    def test_loop_program_halts(self):
        """循环程序必定在有限步内 halt"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOOP_START, imm=100),
            _enc(Opcode.NOP),
            _enc(Opcode.LOOP_END),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        cycles = seq.run(max_cycles=10000)
        assert seq.halted, "循环程序应 halt"
        # 100次循环: LOOP_START(1) + (NOP+LOOP_END)*100 + HALT = 202
        assert cycles == 202

    def test_nested_loop_halts(self):
        """3级嵌套循环仍然终止"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOOP_START, imm=5),    # 外层 5 次
            _enc(Opcode.LOOP_START, imm=4),    # 中层 4 次
            _enc(Opcode.LOOP_START, imm=3),    # 内层 3 次
            _enc(Opcode.NOP),
            _enc(Opcode.LOOP_END),
            _enc(Opcode.LOOP_END),
            _enc(Opcode.LOOP_END),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        cycles = seq.run(max_cycles=100000)
        assert seq.halted, "3级嵌套循环应 halt"
        assert cycles < 100000, "不应超时"

    def test_branch_program_halts(self):
        """带分支的程序不会无限循环"""
        seq = Sequencer()
        # R1=5, 循环递减到0
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=5),     # R1 = 5
            _enc(Opcode.LOAD_IMM, dst=2, imm=1),     # R2 = 1
            # loop start (PC=2):
            _enc(Opcode.SUB_R, dst=1, src1=1, src2=2),  # R1 -= 1
            _enc(Opcode.BRANCH_IF, src1=1, imm=-1),     # if R1 != 0, jump back
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        cycles = seq.run(max_cycles=1000)
        assert seq.halted
        assert seq.regs[1] == 0, "R1 应递减到 0"

    def test_illegal_inst_halts(self):
        """非法指令导致 halt, 不会 stall"""
        seq = Sequencer()
        seq.load_program([0x3E << 26])  # RESERVED opcode
        cycles = seq.run(max_cycles=100)
        assert seq.halted, "非法指令应 halt"
        assert seq.error_illegal_inst is True

    def test_max_cycles_terminates(self):
        """即使程序未 halt, max_cycles 保证终止"""
        seq = Sequencer()
        # 无限循环 (NOP 填满部分 IRAM, 无 HALT)
        prog = [_enc(Opcode.NOP)] * 256
        seq.load_program(prog)
        cycles = seq.run(max_cycles=500)
        # PC wrap 会继续执行 (IRAM 1024), 但 max_cycles 终止
        assert cycles == 500

    def test_stalled_sequencer_still_counts(self):
        """stall 状态下 cycle_count 仍递增 (max_cycles 仍有效)"""
        seq = Sequencer(callbacks={"wait_msg": lambda t: None})
        prog = [
            _enc(Opcode.WAIT_MSG, imm=0),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        cycles = seq.run(max_cycles=50)
        assert seq.stalled, "应在 stall 状态"
        assert cycles == 50, "max_cycles 应终止"


# ══════════════════════════════════════════════════════════════
# Step 8.3: Barrier 有界释放
# ══════════════════════════════════════════════════════════════

class TestBarrierEventuallyReleases:
    """所有参与者到达后 barrier 在 RELEASE_LATENCY(6) 周期内释放"""

    def test_all_arrive_releases_in_6_cycles(self):
        """2个 PLLU 全部到达 → 恰好 6 周期后释放"""
        barrier = BarrierUnit(num_pllus=2)
        barrier.arrive(0, 0)
        barrier.arrive(1, 0)
        assert not barrier.is_released()
        for i in range(6):
            barrier.tick()
        assert barrier.is_released(), "6个tick后应释放"

    def test_partial_arrive_does_not_release(self):
        """部分到达不释放"""
        barrier = BarrierUnit(num_pllus=4)
        barrier.arrive(0, 0)
        barrier.arrive(1, 0)
        # 只有 2/4 到达
        for _ in range(100):
            barrier.tick()
            if barrier.error_barrier_timeout:
                break
        # 未超时前不应释放 (除非超时)
        # 这里用小超时验证超时机制
        assert barrier.error_barrier_timeout or not barrier.is_released()

    def test_barrier_with_mask_releases(self):
        """掩码 barrier: 只需掩码中的 PLLU 到达"""
        barrier = BarrierUnit(num_pllus=8)
        barrier.set_barrier_mask(0x05)  # 只需 PLLU 0 和 2
        barrier.arrive(0, 0)
        barrier.arrive(2, 0)
        for _ in range(6):
            barrier.tick()
        assert barrier.is_released()

    def test_barrier_release_within_bound(self):
        """64 PLLU 全部到达后, 最多 6 周期释放"""
        barrier = BarrierUnit(num_pllus=64)
        for i in range(64):
            barrier.arrive(i, 0)
        released_at = None
        for cycle in range(20):
            barrier.tick()
            if barrier.is_released():
                released_at = cycle + 1
                break
        assert released_at is not None, "应在有限周期内释放"
        assert released_at <= 6, f"应在 6 周期内释放, 实际 {released_at}"

    def test_barrier_timeout_eventually_releases(self):
        """超时后 barrier 也释放 (通过 error 路径)"""
        barrier = BarrierUnit(num_pllus=2, timeout_threshold=20)
        barrier.arrive(0, 0)  # 只有 1/2 到达
        for _ in range(25):
            barrier.tick()
        assert barrier.is_released(), "超时后应释放"
        assert barrier.error_barrier_timeout is True

    def test_barrier_reset_and_reuse(self):
        """barrier 释放后 reset, 可再次使用"""
        barrier = BarrierUnit(num_pllus=2)
        # 第一轮
        barrier.arrive(0, 0)
        barrier.arrive(1, 0)
        for _ in range(6):
            barrier.tick()
        assert barrier.is_released()
        barrier.reset()
        assert not barrier.is_released()
        # 第二轮
        barrier.arrive(0, 0)
        barrier.arrive(1, 0)
        for _ in range(6):
            barrier.tick()
        assert barrier.is_released()


# ══════════════════════════════════════════════════════════════
# Step 8.3 续: 数据写读完整性
# ══════════════════════════════════════════════════════════════

class TestDataWriteReadIntegrity:
    """L1/L2 写入的数据能正确读回"""

    def test_l1_write_read_word(self):
        """L1 写16-bit → 读回一致"""
        l1 = L1Sram()
        test_values = [0x0000, 0xFFFF, 0x1234, 0xABCD, 0x8000, 0x7FFF]
        for i, val in enumerate(test_values):
            addr = i * 2
            l1.write_word(addr, val)
            readback = l1.read_word(addr)
            assert readback == val, f"addr={addr:#x}, wrote {val:#06x}, read {readback:#06x}"

    def test_l1_write_read_block(self):
        """L1 写块 → 读回一致"""
        l1 = L1Sram()
        rng = np.random.default_rng(8001)
        for size in [16, 64, 128, 256, 1024]:
            data = rng.integers(0, 256, size=size, dtype=np.uint8)
            addr = 0
            l1.write_block(addr, data)
            readback = l1.read_block(addr, size)
            np.testing.assert_array_equal(readback, data, err_msg=f"size={size}")

    def test_l2_write_read_block(self):
        """L2 写块 → 读回一致"""
        l2 = L2Sram()
        rng = np.random.default_rng(8002)
        for size in [16, 256, 4096]:
            data = rng.integers(0, 256, size=size, dtype=np.uint8)
            addr = 0x10000
            l2.write_block(addr, data)
            readback = l2.read_block(addr, size)
            np.testing.assert_array_equal(readback, data, err_msg=f"size={size}")

    def test_l1_double_buffer_isolation(self):
        """L1 双缓冲: 写 Buffer A, 切换后读 Buffer B 看到不同数据"""
        l1 = L1Sram()
        # 写 Buffer A (active_buf=0, 计算侧低32KB)
        data_a = np.full(16, 0xAA, dtype=np.uint8)
        l1.write_block(0, data_a)
        # 写 Buffer B (DMA 侧高32KB)
        data_b = np.full(16, 0xBB, dtype=np.uint8)
        l1.write_block(0, data_b, is_dma=True)

        # 计算侧读 A
        readback_a = l1.read_block(0, 16)
        np.testing.assert_array_equal(readback_a, data_a)

        # 切换后计算侧应读 B
        l1.swap_buffer()
        readback_b = l1.read_block(0, 16)
        np.testing.assert_array_equal(readback_b, data_b)

    def test_dma_data_integrity_roundtrip(self):
        """DMA 写入 L1 再读回: 数据完整"""
        l1 = L1Sram()
        l2 = L2Sram()
        pattern = np.arange(128, dtype=np.uint8)
        l2.write_block(0, pattern)
        dma = DmaController(l1=l1, l2=l2)
        # L2 → L1
        dma.transfer(0, 0, 128, DmaBaseSel.L2_DIRECT, DmaDirection.L2_TO_L1)
        readback = l1.read_block(0, 128, is_dma=True)
        np.testing.assert_array_equal(readback, pattern)

    def test_l1_fp16_data_integrity(self):
        """L1 存储 FP16 数据的位精确性"""
        l1 = L1Sram()
        values = np.array([0.0, 1.0, -1.0, 65504.0, np.float16('inf'),
                           np.float16('-inf'), 0.001], dtype=np.float16)
        l1.write_block(0, values.tobytes())
        readback = np.frombuffer(l1.read_block(0, len(values) * 2), dtype=np.float16)
        # 逐元素比较 (NaN 特殊处理)
        for i in range(len(values)):
            if np.isnan(values[i]):
                assert np.isnan(readback[i])
            else:
                assert values[i] == readback[i], f"index {i}: {values[i]} != {readback[i]}"


# ══════════════════════════════════════════════════════════════
# Step 8.8: 复位传播
# ══════════════════════════════════════════════════════════════

class TestResetClearsAllState:
    """reset 后所有寄存器/PC/状态归零"""

    def test_sequencer_reset_clears_all(self):
        """Sequencer reset 后 PC/regs/cycle/stall/error 全部归零"""
        seq = Sequencer()
        # 执行一些指令改变状态
        prog = [
            _enc(Opcode.LOAD_IMM, dst=3, imm=42),
            _enc(Opcode.LOAD_IMM, dst=5, imm=100),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        seq.run()
        assert seq.regs[3] == 42
        assert seq.regs[5] == 100
        assert seq.halted
        assert seq.cycle_count > 0

        seq.reset()
        assert seq.pc == 0
        assert all(r == 0 for r in seq.regs), f"regs should be zeroed: {seq.regs}"
        assert not seq.halted
        assert seq.cycle_count == 0
        assert not seq.stalled
        assert seq.stall_reason is None
        assert not seq.error_illegal_inst

    def test_debug_unit_reset_clears_all(self):
        """DebugUnit reset 后所有计数器归零"""
        debug = DebugUnit()
        debug.tick(is_mac_active=True)
        debug.tick(stall_reason="dma_wait")
        debug.tick(stall_reason="wait_msg")
        debug.tick(stall_reason="barrier")
        debug.add_dma_stall_estimate(256)

        debug.reset()
        assert debug.ctr_cycles == 0
        assert debug.ctr_mac == 0
        assert debug.ctr_stall_dma == 0
        assert debug.ctr_stall_msg == 0
        assert debug.ctr_stall_barrier == 0
        assert debug.alive_counter == 0

    def test_barrier_reset_clears_all(self):
        """Barrier reset 后所有状态清零"""
        barrier = BarrierUnit(num_pllus=4)
        barrier.arrive(0, 0)
        barrier.arrive(1, 0)
        barrier.arrive(2, 0)
        barrier.arrive(3, 0)
        for _ in range(6):
            barrier.tick()
        assert barrier.is_released()

        barrier.reset()
        assert not barrier.is_released()
        assert len(barrier.arrived) == 0
        assert barrier.release_countdown == 0
        assert barrier.cycle_count == 0
        assert not barrier.error_barrier_timeout

    def test_pllu_full_reset(self):
        """Pllu 完整 reset: sequencer + debug + error_status"""
        pllu = Pllu(pllu_id=0,
                    dram_read=lambda a, s: b'\x00' * s,
                    dram_write=lambda a, d: None)
        # 执行程序修改状态
        prog = [
            _enc(Opcode.LOAD_IMM, dst=3, imm=42),
            _enc(Opcode.HALT),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()
        pllu.step_debug()
        pllu.error_status = 0x1F  # 设置所有错误位

        # Reset
        pllu.sequencer.reset()
        pllu.debug.reset()
        pllu.clear_error()

        assert pllu.sequencer.pc == 0
        assert pllu.sequencer.regs[3] == 0
        assert not pllu.sequencer.halted
        assert pllu.debug.ctr_cycles == 0
        assert pllu.error_status == 0


class TestResetPreservesIram:
    """reset 是否清理 IRAM — 确认行为"""

    def test_sequencer_reset_preserves_iram(self):
        """Sequencer reset 后 IRAM 内容保持不变"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOAD_IMM, dst=3, imm=42),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        iram_before = seq.iram.copy()

        seq.run()
        seq.reset()

        # IRAM 应保持不变 (reset 只清寄存器/PC/状态)
        assert seq.iram == iram_before, "IRAM should be preserved after reset"

    def test_iram_preserved_can_rerun(self):
        """reset 后可重新执行同一程序"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOAD_IMM, dst=3, imm=99),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)

        # 第一次运行
        seq.run()
        assert seq.regs[3] == 99
        assert seq.halted

        # Reset 后重跑
        seq.reset()
        assert seq.regs[3] == 0
        seq.run()
        assert seq.regs[3] == 99
        assert seq.halted


class TestResetDuringExecution:
    """执行中 reset → 干净停止"""

    def test_reset_during_loop(self):
        """循环执行中 reset → PC/regs/stall 全清"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=0),
            _enc(Opcode.LOOP_START, imm=1000),
            _enc(Opcode.ADD_R, dst=1, src1=1, src2=0),  # R1 += R0 (R0=0, so NOP)
            _enc(Opcode.LOOP_END),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        # 执行 20 步后 reset
        for _ in range(20):
            seq.step()
        assert not seq.halted, "不应在 20 步内 halt"
        assert seq.cycle_count == 20

        seq.reset()
        assert seq.pc == 0
        assert seq.cycle_count == 0
        assert not seq.halted
        assert not seq.stalled

    def test_reset_during_stall(self):
        """stall 中 reset → 清除 stall 状态"""
        seq = Sequencer(callbacks={"wait_msg": lambda t: None})
        prog = [
            _enc(Opcode.WAIT_MSG, imm=0),
            _enc(Opcode.HALT),
        ]
        seq.load_program(prog)
        seq.step()  # 执行 WAIT_MSG, 进入 stall
        assert seq.stalled
        assert seq.stall_reason == "wait_msg"

        seq.reset()
        assert not seq.stalled
        assert seq.stall_reason is None
        assert seq.pc == 0

    def test_reset_during_error(self):
        """error 后 reset → 清除 error + halted 状态"""
        seq = Sequencer()
        seq.load_program([0x3E << 26])  # RESERVED opcode
        seq.run(max_cycles=10)
        assert seq.halted
        assert seq.error_illegal_inst

        seq.reset()
        assert not seq.halted
        assert not seq.error_illegal_inst
        assert seq.pc == 0

    def test_pllu_reset_mid_computation(self):
        """Pllu 执行 MAC 计算中 reset → 状态干净"""
        pllu = Pllu(pllu_id=0)
        # 准备 FP16 MAC 数据
        weights = np.eye(8, dtype=np.float16)
        inputs = np.arange(1, 9, dtype=np.float16)
        pllu.l1.write_block(0x000, weights.tobytes())
        pllu.l1.write_block(0x100, inputs.tobytes())

        prog = [
            _enc(Opcode.MAC_CONFIG, imm=0b00010),  # FP16
            _enc(Opcode.LOAD_IMM, dst=1, imm=0),
            _enc(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16),
            _enc(Opcode.MAC_START, src1=1, src2=2, imm=1),
            _enc(Opcode.LOAD_IMM, dst=3, imm=42),
            _enc(Opcode.HALT),
        ]
        pllu.sequencer.load_program(prog)
        # 执行几步
        for _ in range(3):
            pllu.tick()

        # Reset
        pllu.sequencer.reset()
        pllu.debug.reset()
        pllu.clear_error()

        assert pllu.sequencer.pc == 0
        assert pllu.sequencer.regs[3] == 0  # 还没执行到 LOAD_IMM R3
        assert pllu.debug.ctr_cycles == 0
        assert pllu.error_status == 0
