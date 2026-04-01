"""Phase 8 Step 8.4-8.7: 安全验证 + 故障注入

Step 8.4-8.6: 安全验证
- MMIO 非法地址安全响应
- DMA 越界触发 error_status
- 不同 PLLU 的 L1 互不可见
- Debug 接口读所有状态
- Debug 写入不影响计算

Step 8.7: 故障注入
- error_status 5 个位逐个触发
- error 后 clear → 恢复正常
- 损坏指令(非法opcode) → error → halt
"""
import numpy as np
import pytest
from sim.pllu import Pllu
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode, decode
from sim.sequencer import Sequencer
from sim.l1_sram import L1Sram
from sim.l2_sram import L2Sram
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.barrier import BarrierUnit
from sim.message import MessageUnit, Message
from sim.debug import DebugUnit

pytestmark = pytest.mark.smoke


def _enc(opcode, **kwargs):
    """快捷编码"""
    return encode(Instruction(opcode=opcode, **kwargs))


# ══════════════════════════════════════════════════════════════
# Step 8.4: MMIO 非法地址安全
# ══════════════════════════════════════════════════════════════

class TestMmioIllegalAddressSafe:
    """MmioDecoder 非法地址安全行为 (sim层验证逻辑, MmioDecoder在RTL层)

    sim 层验证: DMA/L1/L2 越界检测的等价逻辑
    """

    def test_dma_illegal_address_returns_error(self):
        """DMA 越界地址返回 error 而非崩溃"""
        l1 = L1Sram()
        dma = DmaController(
            l1=l1,
            dram_read=lambda a, s: b'\x00' * s,
            dram_write=lambda a, d: None,
        )
        # 写偏移 + 长度超出 L1 HALF
        result = dma.transfer(0, 0x7FF0, 32, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert result == "dma_bounds", "越界DMA应返回 dma_bounds 错误"

    def test_dma_l2_oob_returns_error(self):
        """DMA L2越界地址返回 error"""
        l1 = L1Sram()
        l2 = L2Sram()
        dma = DmaController(l1=l1, l2=l2)
        # L2 SIZE = 8MB, 超出
        result = dma.transfer(
            l2.SIZE - 10, 0, 32, DmaBaseSel.L2_DIRECT, DmaDirection.L2_TO_L1)
        assert result == "dma_bounds"

    def test_dma_all_directions_bounds_check(self):
        """所有 4 个 DMA 方向都有越界检测"""
        l1 = L1Sram()
        l2 = L2Sram()
        dma = DmaController(
            l1=l1, l2=l2,
            dram_read=lambda a, s: b'\x00' * s,
            dram_write=lambda a, d: None,
        )
        # DRAM_TO_L1: L1 越界
        assert dma.transfer(0, l1.HALF - 10, 32, 0, DmaDirection.DRAM_TO_L1) == "dma_bounds"
        # L1_TO_DRAM: L1 越界
        assert dma.transfer(l1.HALF - 10, 0, 32, 0, DmaDirection.L1_TO_DRAM) == "dma_bounds"
        # L2_TO_L1: L2 越界
        assert dma.transfer(l2.SIZE - 10, 0, 32, 0, DmaDirection.L2_TO_L1) == "dma_bounds"
        # L1_TO_L2: L2 越界
        assert dma.transfer(0, l2.SIZE - 10, 32, 0, DmaDirection.L1_TO_L2) == "dma_bounds"


# ══════════════════════════════════════════════════════════════
# Step 8.5: DMA 越界错误状态
# ══════════════════════════════════════════════════════════════

class TestDmaBoundsErrorStatus:
    """DMA 地址越界触发 error_status[dma_bounds]"""

    def test_dma_bounds_sets_error_bit(self):
        """DMA 越界: error_status[0] = 1"""
        pllu = Pllu(pllu_id=0,
                    dram_read=lambda a, s: b'\x00' * s,
                    dram_write=lambda a, d: None)
        pllu.dma.set_base(DmaBaseSel.WEIGHT, 0)
        assert pllu.error_status == 0
        pllu._on_dma_req(0, 0x7FF0, 32, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert pllu.error_status & 0x01

    def test_dma_bounds_is_sticky(self):
        """error_status[0] 是 sticky, 正常传输不清除"""
        pllu = Pllu(pllu_id=0,
                    dram_read=lambda a, s: b'\x00' * s,
                    dram_write=lambda a, d: None)
        pllu.dma.set_base(DmaBaseSel.WEIGHT, 0)
        pllu._on_dma_req(0, 0x7FF0, 32, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert pllu.error_status & 0x01
        # 正常传输
        pllu._on_dma_req(0, 0, 16, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        assert pllu.error_status & 0x01, "sticky bit 不应被正常传输清除"

    def test_dma_bounds_via_sequencer(self):
        """通过 Sequencer 执行 DMA_REQ 触发越界"""
        pllu = Pllu(pllu_id=0,
                    dram_read=lambda a, s: b'\x00' * s,
                    dram_write=lambda a, d: None)
        pllu.dma.set_base(DmaBaseSel.WEIGHT, 0)
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=0),
            _enc(Opcode.LOAD_IMM, dst=2, imm=0x7FF),  # L1 addr near boundary
            # length=4 → 64B, 0x7FF*16 + 64 > HALF
            _enc(Opcode.DMA_REQ, src1=1, src2=2, imm=4),
            _enc(Opcode.HALT),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()
        assert pllu.error_status & 0x01
        assert pllu.sequencer.halted, "DMA error 不阻止后续执行, 应到达 HALT"


# ══════════════════════════════════════════════════════════════
# Step 8.5: L1 内存隔离
# ══════════════════════════════════════════════════════════════

class TestMemoryIsolationBetweenPllus:
    """不同 PLLU 的 L1 互不可见"""

    def test_l1_per_pllu_isolation(self):
        """每个 PLLU 有独立的 L1, 写 PLLU 0 不影响 PLLU 1"""
        tile = Tile(rows=1, cols=2, dram_size=64 * 1024)
        p0 = tile.pllus[0]
        p1 = tile.pllus[1]

        # 写 PLLU 0 的 L1
        p0.l1.write_block(0, bytes([0xAA] * 16))
        # PLLU 1 的 L1 同一地址应为 0
        data = p1.l1.read_block(0, 16)
        assert all(b == 0 for b in data), "PLLU 1 L1 不应看到 PLLU 0 的数据"

    def test_l1_isolation_all_pllus(self):
        """4 PLLU 各写不同数据, 互不干扰"""
        tile = Tile(rows=2, cols=2, dram_size=64 * 1024)
        for i, pllu in enumerate(tile.pllus):
            pllu.l1.write_block(0, bytes([i + 1] * 16))

        # 验证各自读回自己的数据
        for i, pllu in enumerate(tile.pllus):
            data = pllu.l1.read_block(0, 16)
            assert all(b == i + 1 for b in data), f"PLLU {i} L1 数据被污染"

    def test_l2_shared_visible_to_all(self):
        """L2 是共享的: PLLU 0 通过 DMA 写, PLLU 1 通过 DMA 读"""
        tile = Tile(rows=1, cols=2, dram_size=64 * 1024)
        p0 = tile.pllus[0]
        p1 = tile.pllus[1]

        # PLLU 0 写 L1 DMA 侧数据 (L1_TO_L2 的 DMA 读取使用 is_dma=True)
        pattern = bytes([0xDE] * 16)
        p0.l1.write_block(0, pattern, is_dma=True)
        # PLLU 0: L1(DMA侧) → L2
        p0.dma.transfer(0, 0x1000, 16, DmaBaseSel.L2_DIRECT, DmaDirection.L1_TO_L2)
        # 验证 L2 有数据
        l2_data = tile.l2.read_block(0x1000, 16)
        assert bytes(l2_data) == pattern
        # PLLU 1: L2 → L1(DMA侧)
        p1.dma.transfer(0x1000, 0, 16, DmaBaseSel.L2_DIRECT, DmaDirection.L2_TO_L1)
        # PLLU 1 的 DMA 侧应有数据
        data = p1.l1.read_block(0, 16, is_dma=True)
        assert bytes(data) == pattern


# ══════════════════════════════════════════════════════════════
# Step 8.6: Debug 接口
# ══════════════════════════════════════════════════════════════

class TestDebugReadAllState:
    """Debug 接口能读所有状态"""

    def test_debug_read_registers(self):
        """通过 Sequencer.regs 读所有 16 个寄存器"""
        pllu = Pllu(pllu_id=0)
        # 设置各寄存器
        for i in range(1, 16):
            pllu.sequencer.regs[i] = i * 10
        # 读取验证
        for i in range(16):
            if i == 0:
                assert pllu.sequencer._read_reg(i) == 0, "R0 = 0"
            else:
                assert pllu.sequencer.regs[i] == i * 10

    def test_debug_read_pc(self):
        """读当前 PC"""
        pllu = Pllu(pllu_id=0)
        prog = [
            _enc(Opcode.NOP),
            _enc(Opcode.NOP),
            _enc(Opcode.HALT),
        ]
        pllu.sequencer.load_program(prog)
        # 执行 2 步后 PC 应为 2
        pllu.sequencer.step()
        assert pllu.sequencer.pc == 1
        pllu.sequencer.step()
        assert pllu.sequencer.pc == 2

    def test_debug_read_halted_status(self):
        """读 halted/stalled 状态"""
        pllu = Pllu(pllu_id=0)
        pllu.sequencer.load_program([_enc(Opcode.HALT)])
        assert not pllu.sequencer.halted
        pllu.sequencer.step()
        assert pllu.sequencer.halted

    def test_debug_read_error_status(self):
        """读 error_status 各位"""
        pllu = Pllu(pllu_id=0)
        pllu.error_status = 0
        assert pllu.error_status == 0
        pllu.error_status |= 0x0A  # bit1 + bit3
        assert pllu.error_status & 0x02
        assert pllu.error_status & 0x08
        assert not (pllu.error_status & 0x01)

    def test_debug_read_perf_counters(self):
        """读性能计数器"""
        pllu = Pllu(pllu_id=0)
        prog = [_enc(Opcode.NOP)] * 5 + [_enc(Opcode.HALT)]
        pllu.sequencer.load_program(prog)
        while pllu.sequencer.step():
            pllu.step_debug()
        pllu.step_debug()

        assert pllu.get_cycle_count() >= 6
        breakdown = pllu.get_stall_breakdown()
        assert isinstance(breakdown, dict)
        assert "dma" in breakdown
        assert "msg" in breakdown
        assert "barrier" in breakdown

    def test_debug_read_iram_content(self):
        """读 IRAM 内容"""
        pllu = Pllu(pllu_id=0)
        word = _enc(Opcode.LOAD_IMM, dst=3, imm=42)
        pllu.sequencer.load_program([word, _enc(Opcode.HALT)])
        assert pllu.sequencer.iram[0] == word
        assert pllu.sequencer.iram[1] == _enc(Opcode.HALT)


class TestDebugWriteDoesNotCorrupt:
    """Debug 写入不影响正在运行的计算"""

    def test_debug_write_reg_after_halt(self):
        """halt 后通过 debug 写寄存器, 不影响已计算结果"""
        pllu = Pllu(pllu_id=0)
        prog = [
            _enc(Opcode.LOAD_IMM, dst=3, imm=42),
            _enc(Opcode.HALT),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()
        assert pllu.sequencer.regs[3] == 42

        # Debug 写另一个寄存器
        pllu.sequencer.regs[5] = 999
        # R3 不受影响
        assert pllu.sequencer.regs[3] == 42

    def test_debug_read_l1_no_side_effect(self):
        """Debug 读 L1 不改变 L1 内容"""
        pllu = Pllu(pllu_id=0)
        data = np.arange(16, dtype=np.uint8)
        pllu.l1.write_block(0, data)

        # 多次读取
        for _ in range(10):
            readback = pllu.l1.read_block(0, 16)
            np.testing.assert_array_equal(readback, data)

    def test_debug_counter_read_no_side_effect(self):
        """读性能计数器不改变其值"""
        pllu = Pllu(pllu_id=0)
        pllu.debug.tick()
        pllu.debug.tick()
        c1 = pllu.debug.ctr_cycles
        c2 = pllu.debug.ctr_cycles
        assert c1 == c2 == 2, "读计数器不应改变值"


# ══════════════════════════════════════════════════════════════
# Step 8.7: 故障注入
# ══════════════════════════════════════════════════════════════

class TestErrorStatusAll5BitsTrigger:
    """逐个触发 5 个 error_status 位"""

    def test_bit0_dma_bounds(self):
        """注入 DMA 越界 → bit0"""
        pllu = Pllu(pllu_id=0,
                    dram_read=lambda a, s: b'\x00' * s,
                    dram_write=lambda a, d: None)
        pllu.dma.set_base(0, 0)
        pllu._on_dma_req(0, 0x7FF0, 32, 0, DmaDirection.DRAM_TO_L1)
        assert pllu.error_status & 0x01

    def test_bit1_illegal_inst(self):
        """注入非法指令 → bit1"""
        pllu = Pllu(pllu_id=0)
        pllu.sequencer.load_program([0x3E << 26])
        pllu.sequencer.run(max_cycles=5)
        pllu.sync_error_status()
        assert pllu.error_status & 0x02

    def test_bit2_route_fail(self):
        """注入路由失败 → bit2"""
        msg_unit = MessageUnit(pllu_id=0)
        pllu = Pllu(pllu_id=0, message_unit=msg_unit)
        pllu.l1.write_block(0, bytes(16))
        msg_unit.send(0, 16, target_id=99, msg_type=0, l1_sram=pllu.l1)
        pllu.sync_error_status()
        assert pllu.error_status & 0x04

    def test_bit3_barrier_timeout(self):
        """注入 barrier 超时 → bit3"""
        barrier = BarrierUnit(num_pllus=2, timeout_threshold=10)
        pllu = Pllu(pllu_id=0, barrier_unit=barrier)
        barrier.arrive(0, 0)  # 只有 1/2 到达
        for _ in range(15):
            barrier.tick()
        pllu.sync_error_status()
        assert pllu.error_status & 0x08

    def test_bit4_l2_ecc_manual(self):
        """手动设置 L2 ECC 双位错误 → bit4 (sim层无ECC模型)"""
        pllu = Pllu(pllu_id=0)
        pllu.error_status |= 0x10
        assert pllu.error_status & 0x10


class TestErrorAfterRecovery:
    """error 发生后 clear → 恢复正常执行"""

    def test_clear_then_normal_execution(self):
        """DMA error → clear → 正常执行"""
        pllu = Pllu(pllu_id=0,
                    dram_read=lambda a, s: b'\x00' * s,
                    dram_write=lambda a, d: None)
        pllu.dma.set_base(0, 0)

        # 触发 DMA error
        pllu._on_dma_req(0, 0x7FF0, 32, 0, DmaDirection.DRAM_TO_L1)
        assert pllu.error_status & 0x01

        # Clear
        pllu.clear_error()
        assert pllu.error_status == 0

        # 正常 DMA
        result = pllu.dma.transfer(0, 0, 16, 0, DmaDirection.DRAM_TO_L1)
        assert result is None
        assert pllu.error_status == 0

    def test_illegal_inst_clear_then_rerun(self):
        """非法指令 error → reset + clear → 重新执行正常程序"""
        pllu = Pllu(pllu_id=0)
        # 非法指令
        pllu.sequencer.load_program([0x3E << 26])
        pllu.sequencer.run(max_cycles=5)
        pllu.sync_error_status()
        assert pllu.error_status & 0x02
        assert pllu.sequencer.halted

        # Reset + clear
        pllu.sequencer.reset()
        pllu.clear_error()
        assert pllu.error_status == 0
        assert not pllu.sequencer.halted

        # 正常程序
        prog = [
            _enc(Opcode.LOAD_IMM, dst=3, imm=42),
            _enc(Opcode.HALT),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()
        assert pllu.sequencer.halted
        assert pllu.sequencer.regs[3] == 42
        pllu.sync_error_status()
        assert pllu.error_status == 0

    def test_route_fail_clear_then_succeed(self):
        """路由失败 → clear → 配置路由后成功发送"""
        msg_unit = MessageUnit(pllu_id=0)
        pllu = Pllu(pllu_id=0, message_unit=msg_unit)
        pllu.l1.write_block(0, bytes([0xAB] * 16))

        # 触发 route_fail (未配置路由表)
        msg_unit.send(0, 16, target_id=1, msg_type=0, l1_sram=pllu.l1)
        pllu.sync_error_status()
        assert pllu.error_status & 0x04

        # Clear
        pllu.clear_error()
        assert pllu.error_status == 0

        # 配置路由表后重发
        config = (1 << 12) | (1 << 9) | (1 << 3) | 0  # enable, port=East, match_id=1, type=0
        msg_unit.config_route(0, config)
        result = msg_unit.send(0, 16, target_id=1, msg_type=0, l1_sram=pllu.l1)
        assert result is True  # 成功入队
        assert not msg_unit.error_route_fail

    def test_multiple_errors_clear_all(self):
        """多个错误同时触发 → clear 全部清零"""
        msg_unit = MessageUnit(pllu_id=0)
        barrier = BarrierUnit(num_pllus=2, timeout_threshold=5)
        pllu = Pllu(pllu_id=0,
                    message_unit=msg_unit,
                    barrier_unit=barrier,
                    dram_read=lambda a, s: b'\x00' * s,
                    dram_write=lambda a, d: None)

        # 触发多个错误
        pllu._on_dma_req(0, 0x7FF0, 32, 0, DmaDirection.DRAM_TO_L1)  # bit0
        pllu.sequencer.error_illegal_inst = True  # bit1
        msg_unit.error_route_fail = True  # bit2
        barrier.error_barrier_timeout = True  # bit3
        pllu.error_status |= 0x10  # bit4

        pllu.sync_error_status()
        assert pllu.error_status == 0x1F

        pllu.clear_error()
        assert pllu.error_status == 0


class TestCorruptedInstructionHandling:
    """注入损坏指令(非法opcode) → error → halt"""

    def test_reserved_opcode_triggers_halt(self):
        """RESERVED opcode (0x3E) → error_illegal_inst + halt"""
        seq = Sequencer()
        seq.load_program([0x3E << 26])
        seq.run(max_cycles=10)
        assert seq.halted
        assert seq.error_illegal_inst

    def test_all_invalid_opcodes_halt(self):
        """所有无效 opcode 值都触发 halt"""
        valid = set(op.value for op in Opcode if op != Opcode.RESERVED)
        for raw in range(64):
            if raw not in valid:
                seq = Sequencer()
                seq.load_program([raw << 26])
                seq.run(max_cycles=10)
                assert seq.halted, f"opcode {raw:#04x} should halt"
                assert seq.error_illegal_inst, f"opcode {raw:#04x} should set error"

    def test_corrupted_mid_program(self):
        """正常指令中间插入损坏指令"""
        pllu = Pllu(pllu_id=0)
        prog = [
            _enc(Opcode.LOAD_IMM, dst=3, imm=42),  # 正常
            _enc(Opcode.NOP),                        # 正常
            0x3E << 26,                               # 损坏!
            _enc(Opcode.LOAD_IMM, dst=4, imm=99),   # 不应执行到
            _enc(Opcode.HALT),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()
        pllu.sync_error_status()

        assert pllu.sequencer.halted
        assert pllu.error_status & 0x02  # illegal_inst
        assert pllu.sequencer.regs[3] == 42, "损坏前的指令应已执行"
        assert pllu.sequencer.regs[4] == 0, "损坏后的指令不应执行"

    def test_corrupted_instruction_preserves_state(self):
        """损坏指令不破坏已有的寄存器状态"""
        seq = Sequencer()
        prog = [
            _enc(Opcode.LOAD_IMM, dst=1, imm=10),
            _enc(Opcode.LOAD_IMM, dst=2, imm=20),
            _enc(Opcode.LOAD_IMM, dst=3, imm=30),
            0x3F << 26,  # RESERVED
        ]
        seq.load_program(prog)
        seq.run()
        assert seq.regs[1] == 10
        assert seq.regs[2] == 20
        assert seq.regs[3] == 30
        assert seq.halted
        assert seq.error_illegal_inst

    def test_error_recovery_after_corruption(self):
        """损坏指令后 reset → 重新加载 → 正常执行"""
        seq = Sequencer()
        # 损坏程序
        seq.load_program([0x3E << 26])
        seq.run(max_cycles=5)
        assert seq.halted
        assert seq.error_illegal_inst

        # 恢复
        seq.reset()
        assert not seq.halted
        assert not seq.error_illegal_inst

        # 正常程序
        seq.load_program([
            _enc(Opcode.LOAD_IMM, dst=1, imm=42),
            _enc(Opcode.HALT),
        ])
        seq.run()
        assert seq.halted
        assert not seq.error_illegal_inst
        assert seq.regs[1] == 42
