"""单PLLU完整集成测试"""
import numpy as np
import pytest
from sim.l2_sram import L2Sram
from sim.pllu import Pllu
from sim.isa import Opcode, Instruction, encode
from sim.lut import make_silu_table

pytestmark = pytest.mark.smoke


class TestL2Sram:
    def test_read_write_block(self):
        l2 = L2Sram()
        data = np.array([1, 2, 3, 4], dtype=np.uint8)
        l2.write_block(0x1000, data)
        result = l2.read_block(0x1000, 4)
        np.testing.assert_array_equal(result, data)

    def test_size_8mb(self):
        l2 = L2Sram()
        assert l2.SIZE == 8 * 1024 * 1024


class TestPlluBasic:
    def test_create(self):
        pllu = Pllu(pllu_id=0)
        assert pllu.pllu_id == 0
        assert pllu.sequencer is not None
        assert pllu.mac is not None
        assert pllu.lut is not None

    def test_halt(self):
        pllu = Pllu(pllu_id=0)
        pllu.sequencer.load_program([encode(Instruction(Opcode.HALT))])
        pllu.sequencer.run()
        assert pllu.sequencer.halted is True

    def test_load_store_l1(self):
        pllu = Pllu(pllu_id=0)
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=42)),
            encode(Instruction(Opcode.STORE_L1, src2=1, src1=0, imm=0)),
            encode(Instruction(Opcode.LOAD_L1, dst=2, src1=0, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()
        assert pllu.sequencer.regs[2] == 42

    def test_vec_add(self):
        pllu = Pllu(pllu_id=0)
        a = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        b = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)
        pllu.l1.write_block(0x100, a.tobytes())
        pllu.l1.write_block(0x200, b.tobytes())

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x100 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x200 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x300 // 16)),
            encode(Instruction(Opcode.VEC_OP, dst=3, src1=1, src2=2, imm=0xFF0)),  # opcode=ADD(0), lane_mask=0xFF
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = np.frombuffer(pllu.l1.read_block(0x300, 16), dtype=np.float16)
        expected = a + b
        np.testing.assert_array_equal(result, expected)


class TestGemm:
    """GEMM 8×8 FP16 矩阵乘验收测试"""

    def test_gemm_8x8_fp16(self):
        """手写GEMM微程序: 8×8矩阵乘"""
        pllu = Pllu(pllu_id=0)
        rng = np.random.default_rng(42)
        weights = rng.standard_normal((8, 8)).astype(np.float16)
        inputs = rng.standard_normal(8).astype(np.float16)
        expected = (weights.astype(np.float32) @ inputs.astype(np.float32)).astype(np.float16)

        pllu.l1.write_block(0x000, weights.tobytes())
        pllu.l1.write_block(0x100, inputs.tobytes())

        prog = [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),  # FP16 mode
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x000 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),
            encode(Instruction(Opcode.MAC_START, src1=1, src2=2, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)
        np.testing.assert_allclose(result.astype(float), expected.astype(float),
                                   rtol=1e-2, atol=1e-2)

    def test_gemm_identity(self):
        """单位矩阵乘 → 输出=输入"""
        pllu = Pllu(pllu_id=0)
        weights = np.eye(8, dtype=np.float16)
        inputs = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)

        pllu.l1.write_block(0x000, weights.tobytes())
        pllu.l1.write_block(0x100, inputs.tobytes())

        prog = [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),
            encode(Instruction(Opcode.MAC_START, src1=1, src2=2, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)
        np.testing.assert_array_equal(result, inputs)


class TestActivation:
    """激活函数验收测试"""

    def test_silu_activation(self):
        """手写activation微程序: LUT查SiLU"""
        pllu = Pllu(pllu_id=0)
        table, x_min, x_max = make_silu_table(256)

        # L1 layout: range_min(4B) + range_max(4B) + inv_range(4B) + 256 entries(512B) at 0x000
        inv_range = np.float32(1.0 / (x_max - x_min))
        header = np.array([x_min, x_max, inv_range], dtype=np.float32).tobytes()
        pllu.l1.write_block(0x000, header + table.tobytes())

        # Test inputs at 0x300
        test_input = np.array([-2.0, -1.0, -0.5, 0.0, 0.5, 1.0, 2.0, 3.0],
                              dtype=np.float16)
        pllu.l1.write_block(0x300, test_input.tobytes())

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x000 // 16)),
            encode(Instruction(Opcode.SET_LUT, src1=1, imm=256)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x300 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x400 // 16)),
            encode(Instruction(Opcode.LUT_EXEC, dst=3, src1=2, imm=8)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = np.frombuffer(pllu.l1.read_block(0x400, 16), dtype=np.float16)
        x = test_input.astype(np.float32)
        expected = x / (1.0 + np.exp(-x))
        np.testing.assert_allclose(result.astype(float), expected,
                                   rtol=0.05, atol=0.05)


def test_l2_load_v_wakeup():
    """L2_LOAD_V should not hang — stall should be immediately resolved"""
    l2 = L2Sram()
    pllu = Pllu(pllu_id=0, l2=l2)
    test_data = np.arange(8, dtype=np.float16).tobytes()
    l2.write_block(0, test_data)
    pllu.sequencer._write_reg(3, 0)
    pllu.sequencer._write_reg(4, 0)
    insts = [encode(Instruction(Opcode.L2_LOAD_V, dst=3, src1=4, imm=0)),
             encode(Instruction(Opcode.HALT))]
    for i, inst in enumerate(insts):
        pllu.sequencer.iram[i] = inst
    for _ in range(10):
        pllu.tick()
    assert not pllu.sequencer.stalled, "L2_LOAD_V should not leave sequencer stalled"
    assert pllu.sequencer.halted


def test_l2_store_v():
    """L2_STORE_V should transfer 128-bit from L1 to L2 and not hang"""
    l2 = L2Sram()
    pllu = Pllu(pllu_id=0, l2=l2)

    # 写入已知的 128-bit 数据(8个FP16值)到 L1
    test_data = np.array([1.0, 2.0, 3.0, 4.0, 5.5, 6.5, 7.5, 8.5],
                         dtype=np.float16)
    l1_addr = 0x200
    pllu.l1.write_block(l1_addr, test_data.tobytes())

    # L2_STORE_V: L2[(R[src1]+sext(imm))*16] <- L1[R[src2]*16]
    # src2 → L1 地址 (slot), src1 → L2 地址 (slot), imm → 偏移
    l1_slot = l1_addr // 16       # R[src2] = 0x20
    l2_slot = 0x100 // 16         # R[src1] = 0x10, L2 目标地址 0x100
    pllu.sequencer._write_reg(3, l2_slot)  # src1 → R3 = L2 slot
    pllu.sequencer._write_reg(4, l1_slot)  # src2 → R4 = L1 slot

    # 编码 L2_STORE_V: src2=R4, src1=R3, imm=0
    insts = [
        encode(Instruction(Opcode.L2_STORE_V, src1=3, src2=4, imm=0)),
        encode(Instruction(Opcode.HALT)),
    ]
    for i, inst in enumerate(insts):
        pllu.sequencer.iram[i] = inst

    # 执行 tick 循环直到 halted
    for _ in range(10):
        pllu.tick()

    assert not pllu.sequencer.stalled, "L2_STORE_V should not leave sequencer stalled"
    assert pllu.sequencer.halted

    # 验证 L2 中数据与 L1 源数据一致
    l2_data = l2.read_block(0x100, 16)
    result = np.frombuffer(l2_data, dtype=np.float16)
    np.testing.assert_array_equal(result, test_data)


def test_set_prec():
    """SET_PREC should update Pllu.precision"""
    pllu = Pllu(pllu_id=0)
    assert pllu.precision == 0  # 默认值

    # SET_PREC imm=2 → precision = 2
    prog = [
        encode(Instruction(Opcode.SET_PREC, imm=2)),
        encode(Instruction(Opcode.HALT)),
    ]
    pllu.sequencer.load_program(prog)
    pllu.sequencer.run()

    assert pllu.precision == 2
    assert pllu.sequencer.halted


def test_set_prec_mask():
    """SET_PREC should only use lowest 2 bits of imm"""
    pllu = Pllu(pllu_id=0)

    # SET_PREC imm=0x07 → precision = 0x07 & 0x3 = 3
    prog = [
        encode(Instruction(Opcode.SET_PREC, imm=7)),
        encode(Instruction(Opcode.HALT)),
    ]
    pllu.sequencer.load_program(prog)
    pllu.sequencer.run()

    assert pllu.precision == 3


class TestDma:
    """DMA 通路测试"""

    def test_dram_to_l1(self):
        """DMA DRAM→L1"""
        dram = bytearray(1024 * 1024)
        dram[0:16] = bytes([0xAB] * 16)

        def dram_read(addr, size):
            return bytes(dram[addr:addr + size])

        pllu = Pllu(pllu_id=0, dram_read=dram_read)
        pllu.dma.set_base(0, 0)

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),
            encode(Instruction(Opcode.DMA_REQ, src1=1, src2=2, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = pllu.l1.read_block(0x100, 16, is_dma=True)
        assert bytes(result) == bytes([0xAB] * 16)

    def test_l2_to_l1(self):
        """DMA L2→L1"""
        l2 = L2Sram()
        l2.write_block(0x1000, bytes([0xCD] * 32))

        pllu = Pllu(pllu_id=0, l2=l2)

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x1000 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x200 // 16)),
            encode(Instruction(Opcode.DMA_REQ, src1=1, src2=2,
                               imm=2 | (0 << 10) | (2 << 12))),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = pllu.l1.read_block(0x200, 32, is_dma=True)
        assert bytes(result) == bytes([0xCD] * 32)


# === Error status tests (从 test_sequencer.py 迁移) ===

def test_pllu_error_status_illegal_inst():
    """Pllu 集成: 非法指令置 error_status[1]"""
    pllu = Pllu(pllu_id=0)
    reserved_word = 0x3E << 26  # 0x3E 是保留区间
    pllu.sequencer.load_program([reserved_word])
    pllu.sequencer.run(max_cycles=10)
    pllu.sync_error_status()
    assert pllu.error_status & 0x02
    assert pllu.sequencer.halted


def test_pllu_error_status_route_fail():
    """Pllu 集成: 消息路由失败置 error_status[2]"""
    from sim.message import MessageUnit
    msg_unit = MessageUnit(pllu_id=0)
    pllu = Pllu(pllu_id=0, message_unit=msg_unit)
    msg_unit.error_route_fail = True
    pllu.sync_error_status()
    assert pllu.error_status & 0x04


def test_pllu_error_status_barrier_timeout():
    """Pllu 集成: barrier 超时置 error_status[3]"""
    from sim.barrier import BarrierUnit
    barrier = BarrierUnit(num_pllus=4)
    pllu = Pllu(pllu_id=0, barrier_unit=barrier)
    barrier.error_barrier_timeout = True
    pllu.sync_error_status()
    assert pllu.error_status & 0x08
