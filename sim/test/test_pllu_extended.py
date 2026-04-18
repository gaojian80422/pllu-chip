"""单PLLU扩展集成测试 — 计算流水线/DMA/精度/错误/边界"""
import numpy as np
import pytest
from sim.l2_sram import L2Sram
from sim.pllu import Pllu
from sim.isa import Opcode, Instruction, encode
from sim.lut import make_silu_table, make_exp_table


# ===== 辅助函数 =====

def _vec_imm(opcode: int, lane_mask: int = 0xFF,
             input_fp32: bool = False, output_fp32: bool = False) -> int:
    """构造 VEC_OP imm 字段: imm = opcode | (lane_mask << 4) | (input_fp32 << 12) | (output_fp32 << 13)"""
    return opcode | (lane_mask << 4) | (int(input_fp32) << 12) | (int(output_fp32) << 13)


def _reduce_imm(op: int, length: int = 8, fp32_accum: bool = False) -> int:
    """构造 REDUCE_OP imm 字段: imm = op | (length << 3) | (fp32_accum << 7)"""
    return op | (length << 3) | (int(fp32_accum) << 7)


def _dma_imm(length_slots: int, base_sel: int = 0, direction: int = 0) -> int:
    """构造 DMA_REQ imm 字段: imm = length_slots | (base_sel << 10) | (direction << 12)"""
    return length_slots | (base_sel << 10) | (direction << 12)


# ===== 计算流水线集成测试 =====


class TestComputePipeline:
    """计算流水线集成: VEC/MAC/LUT/REDUCE 多步链接"""

    def test_vec_sub_mul_chain(self):
        """VEC SUB 然后 MUL: (x - a) * b

        计算向量 x=[10,20,30,40,50,60,70,80], a=[1,2,3,4,5,6,7,8], b=[2]*8
        期望结果: [18,36,54,72,90,108,126,144]
        """
        pllu = Pllu(pllu_id=0)
        x = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)
        a = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        b = np.array([2, 2, 2, 2, 2, 2, 2, 2], dtype=np.float16)

        # L1 布局: x@0x100, a@0x200, b@0x300, 中间结果@0x400, 最终@0x500
        pllu.l1.write_block(0x100, x.tobytes())
        pllu.l1.write_block(0x200, a.tobytes())
        pllu.l1.write_block(0x300, b.tobytes())

        prog = [
            # 寄存器: R1=x, R2=a, R3=b, R4=tmp(x-a), R5=output
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x100 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x200 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x300 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x400 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0x500 // 16)),
            # VEC SUB: tmp = x - a (opcode=1)
            encode(Instruction(Opcode.VEC_OP, dst=4, src1=1, src2=2,
                               imm=_vec_imm(1))),
            # VEC MUL: output = tmp * b (opcode=2)
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=4, src2=3,
                               imm=_vec_imm(2))),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = np.frombuffer(pllu.l1.read_block(0x500, 16), dtype=np.float16)
        expected = (x.astype(np.float32) - a.astype(np.float32)) * b.astype(np.float32)
        np.testing.assert_allclose(result.astype(float), expected,
                                   rtol=1e-2, atol=1e-2)

    def test_mac_then_vec(self):
        """MAC → VEC 链: 矩阵乘后对结果做 VEC ADD 偏置

        weights=单位矩阵, inputs=[1..8], bias=[10]*8
        MAC 输出=[1..8], VEC ADD 后=[11..18]
        """
        pllu = Pllu(pllu_id=0)
        weights = np.eye(8, dtype=np.float16)
        inputs = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        bias = np.full(8, 10.0, dtype=np.float16)

        # L1 布局: weights@0x000, inputs@0x100, bias@0x200, output@0x300
        pllu.l1.write_block(0x000, weights.tobytes())
        pllu.l1.write_block(0x100, inputs.tobytes())
        pllu.l1.write_block(0x200, bias.tobytes())

        prog = [
            # MAC: FP16, 单位矩阵 × inputs → 结果写回 0x100
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),  # FP16
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x000 // 16)),  # weight
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),  # input/output
            encode(Instruction(Opcode.MAC_START, src1=1, src2=2, imm=1)),
            # VEC ADD: mac_output(0x100) + bias(0x200) → 0x300
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x200 // 16)),  # bias
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x300 // 16)),  # output
            encode(Instruction(Opcode.VEC_OP, dst=4, src1=2, src2=3,
                               imm=_vec_imm(0))),  # ADD
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = np.frombuffer(pllu.l1.read_block(0x300, 16), dtype=np.float16)
        expected = inputs + bias
        np.testing.assert_array_equal(result, expected)

    def test_mac_then_lut(self):
        """MAC → LUT 链: 矩阵乘输出送 SiLU 激活

        weights=单位矩阵, inputs=[-2..5], SiLU 查表
        验证 MAC 输出 → LUT 查表整条流水线
        """
        pllu = Pllu(pllu_id=0)
        weights = np.eye(8, dtype=np.float16)
        inputs = np.array([-2, -1, 0, 1, 2, 3, 4, 5], dtype=np.float16)
        table, x_min, x_max = make_silu_table(256)

        # L1 布局: weights@0x000, inputs@0x100, lut_data@0x400, lut_output@0x500
        pllu.l1.write_block(0x000, weights.tobytes())
        pllu.l1.write_block(0x100, inputs.tobytes())
        inv_range = np.float32(1.0 / (x_max - x_min))
        header = np.array([x_min, x_max, inv_range], dtype=np.float32).tobytes()
        pllu.l1.write_block(0x400, header + table.tobytes())

        prog = [
            # MAC: 单位矩阵 × inputs → 写回 0x100
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x000 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),
            encode(Instruction(Opcode.MAC_START, src1=1, src2=2, imm=1)),
            # SET_LUT: 加载 SiLU 表 @0x400
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0x400 // 16)),
            encode(Instruction(Opcode.SET_LUT, src1=5, imm=256)),
            # LUT_EXEC: mac_output(0x100) → lut_output(0x500)
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=0x500 // 16)),
            encode(Instruction(Opcode.LUT_EXEC, dst=6, src1=2, imm=8)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = np.frombuffer(pllu.l1.read_block(0x500, 16), dtype=np.float16)
        x32 = inputs.astype(np.float32)
        expected = x32 / (1.0 + np.exp(-x32))
        np.testing.assert_allclose(result.astype(float), expected,
                                   rtol=0.05, atol=0.05)

    def test_vec_all_ops_chain(self):
        """VEC ADD → SUB → MUL → SCALE 四步链

        a=[1..8], b=[2]*8, scale=0.5
        step1: t1 = a + b         = [3,4,5,6,7,8,9,10]
        step2: t2 = t1 - a        = [2,2,2,2,2,2,2,2]
        step3: t3 = t2 * b        = [4,4,4,4,4,4,4,4]
        step4: out = t3 * scale   = [2,2,2,2,2,2,2,2]
        """
        pllu = Pllu(pllu_id=0)
        a = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        b = np.full(8, 2.0, dtype=np.float16)
        scale = np.array([0.5] + [0.0] * 7, dtype=np.float16)  # SCALE 用 b[0] 广播

        # L1 布局
        pllu.l1.write_block(0x100, a.tobytes())        # a
        pllu.l1.write_block(0x200, b.tobytes())        # b
        pllu.l1.write_block(0x300, scale.tobytes())    # scale

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x100 // 16)),  # a
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x200 // 16)),  # b
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x300 // 16)),  # scale
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x400 // 16)),  # t1
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0x500 // 16)),  # t2
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=0x600 // 16)),  # t3
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=0x700 // 16)),  # out
            # ADD: t1 = a + b
            encode(Instruction(Opcode.VEC_OP, dst=4, src1=1, src2=2,
                               imm=_vec_imm(0))),
            # SUB: t2 = t1 - a
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=4, src2=1,
                               imm=_vec_imm(1))),
            # MUL: t3 = t2 * b
            encode(Instruction(Opcode.VEC_OP, dst=6, src1=5, src2=2,
                               imm=_vec_imm(2))),
            # SCALE: out = t3 * scale[0]  (opcode=14)
            encode(Instruction(Opcode.VEC_OP, dst=7, src1=6, src2=3,
                               imm=_vec_imm(14))),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = np.frombuffer(pllu.l1.read_block(0x700, 16), dtype=np.float16)
        expected = np.full(8, 2.0, dtype=np.float16)
        np.testing.assert_array_equal(result, expected)

    def test_reduce_after_mac(self):
        """MAC → REDUCE SUM: 矩阵乘输出求和

        weights=[1]*8x8 (全1矩阵), inputs=[1..8]
        MAC 输出每个元素 = sum(1..8) = 36
        REDUCE SUM = 36 * 8 = 288
        """
        pllu = Pllu(pllu_id=0)
        weights = np.ones((8, 8), dtype=np.float16)
        inputs = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)

        pllu.l1.write_block(0x000, weights.tobytes())
        pllu.l1.write_block(0x100, inputs.tobytes())

        prog = [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),  # FP16
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x000 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),
            encode(Instruction(Opcode.MAC_START, src1=1, src2=2, imm=1)),
            # REDUCE SUM: src=0x100 (MAC输出), op=0(SUM), length=8
            encode(Instruction(Opcode.REDUCE_OP, dst=3, src1=2,
                               imm=_reduce_imm(0, 8))),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        # MAC 输出: 全1矩阵 × [1..8] → 每行sum = 36 → [36,36,...,36]
        mac_output = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)
        expected_each = np.float16(np.sum(inputs.astype(np.float32)))
        np.testing.assert_allclose(mac_output[0].astype(float),
                                   float(expected_each), rtol=1e-2)

        # R3 应为 REDUCE SUM 的结果 (8个36之和=288)
        # 寄存器存的是 FP16 位模式
        r3_bits = pllu.sequencer.regs[3] & 0xFFFF
        r3_val = float(np.array([r3_bits], dtype=np.uint16).view(np.float16)[0])
        expected_sum = float(np.float16(np.sum(mac_output.astype(np.float32))))
        np.testing.assert_allclose(r3_val, expected_sum, rtol=0.05)


# ===== DMA 和内存测试 =====


class TestDmaMemory:
    """DMA 数据搬运与内存完整性"""

    def test_dma_dram_roundtrip(self):
        """DRAM→L1→计算→L1→DRAM 完整往返

        从 DRAM 读入数据到 L1 DMA侧, swap 后计算侧可见,
        做 VEC ADD 偏置, swap 回来, DMA侧读出写回 DRAM, 验证端到端正确。
        """
        dram = bytearray(1024 * 1024)
        src_data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        dram[0:16] = src_data.tobytes()

        def dram_read(addr, size):
            return bytes(dram[addr:addr + size])

        def dram_write(addr, data):
            dram[addr:addr + len(data)] = bytes(data)

        pllu = Pllu(pllu_id=0, dram_read=dram_read, dram_write=dram_write)
        pllu.dma.set_base(0, 0)  # WEIGHT base = 0

        # --- 阶段1: DRAM→L1(DMA侧) + SWAP ---
        # active_buf=0: DMA写入Buffer B @0x100
        prog1 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0)),            # DRAM offset=0
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),  # L1 DMA侧 offset
            encode(Instruction(Opcode.DMA_REQ, src1=1, src2=2,
                               imm=_dma_imm(1, base_sel=0, direction=0))),
            encode(Instruction(Opcode.SWAP_BUFFER)),  # swap: 原DMA侧(B)变计算侧
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog1)
        pllu.sequencer.run()

        # swap 后 active_buf=1, 计算侧=B, 其中 @0x100 有 src_data
        assert pllu.l1.active_buf == 1
        loaded = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)
        np.testing.assert_array_equal(loaded, src_data)

        # --- 阶段2: 计算侧 VEC ADD + SWAP + DMA写回DRAM ---
        # 往当前计算侧(B) @0x200 写入偏置
        bias = np.full(8, 100.0, dtype=np.float16)
        pllu.l1.write_block(0x200, bias.tobytes())

        pllu.sequencer.reset()
        prog2 = [
            # VEC ADD: B[0x100] + B[0x200] → B[0x300]
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x100 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x200 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0x300 // 16)),
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=4,
                               imm=_vec_imm(0))),
            # SWAP: 计算结果从计算侧(B)变成DMA侧, 可被DMA读出
            encode(Instruction(Opcode.SWAP_BUFFER)),
            # L1→DRAM: DMA侧(B) @0x300 → DRAM @0x100
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=0x300 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=0x100 // 16)),
            encode(Instruction(Opcode.DMA_REQ, src1=6, src2=7,
                               imm=_dma_imm(1, base_sel=0, direction=1))),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog2)
        pllu.sequencer.run()

        # 验证 DRAM @0x100 处有正确的结果
        result = np.frombuffer(bytes(dram[0x100:0x110]), dtype=np.float16)
        expected = src_data + bias
        np.testing.assert_array_equal(result, expected)

    def test_dma_l2_roundtrip(self):
        """L2→L1→计算→L1→L2 完整往返

        从 L2 读入, VEC NEG 取反, 写回 L2 另一个地址, 验证一致性
        """
        l2 = L2Sram()
        src_data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        l2.write_block(0x1000, src_data.tobytes())

        pllu = Pllu(pllu_id=0, l2=l2)

        prog = [
            # L2→L1(DMA侧): src=L2[0x1000], dst=L1_dma[0x100], 1 slot
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x1000 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),
            encode(Instruction(Opcode.DMA_REQ, src1=1, src2=2,
                               imm=_dma_imm(1, base_sel=0, direction=2))),
            # SWAP_BUFFER: DMA侧→计算侧
            encode(Instruction(Opcode.SWAP_BUFFER)),
            # VEC NEG: L1[0x100] → L1[0x200] (opcode=7, NEG 只用 src1)
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x100 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x200 // 16)),
            encode(Instruction(Opcode.VEC_OP, dst=4, src1=3, src2=3,
                               imm=_vec_imm(7))),
            # SWAP_BUFFER: 计算结果到DMA侧
            encode(Instruction(Opcode.SWAP_BUFFER)),
            # L1→L2: src=L1_dma[0x200], dst=L2[0x2000], 1 slot
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0x200 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=0x2000 // 16)),
            encode(Instruction(Opcode.DMA_REQ, src1=5, src2=6,
                               imm=_dma_imm(1, base_sel=0, direction=3))),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        # 验证 L2 @0x2000 处有取反结果
        result = np.frombuffer(l2.read_block(0x2000, 16), dtype=np.float16)
        expected = -src_data
        np.testing.assert_array_equal(result, expected)

    def test_l2_load_store_v_roundtrip(self):
        """L2_STORE_V → L2_LOAD_V 往返: 数据从L1写到L2再读回, 验证一致性"""
        l2 = L2Sram()
        pllu = Pllu(pllu_id=0, l2=l2)

        # 计算侧写入已知数据 @0x100
        original = np.array([3.14, 2.71, 1.41, 1.73, 0.57, 6.28, 9.81, 0.31],
                            dtype=np.float16)
        pllu.l1.write_block(0x100, original.tobytes())

        # L2_STORE_V: L1[0x100] → L2[0x500]
        pllu.sequencer._write_reg(3, 0x500 // 16)    # L2 slot
        pllu.sequencer._write_reg(4, 0x100 // 16)    # L1 slot
        insts = [
            encode(Instruction(Opcode.L2_STORE_V, src1=3, src2=4, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        for i, inst in enumerate(insts):
            pllu.sequencer.iram[i] = inst
        for _ in range(10):
            pllu.tick()
        assert pllu.sequencer.halted

        # 清除 L1 @0x200 确保不是残留数据
        pllu.l1.write_block(0x200, bytes(16))
        pllu.sequencer.reset()

        # L2_LOAD_V: L2[0x500] → L1[0x200]
        pllu.sequencer._write_reg(5, 0x200 // 16)    # L1 dst slot (R[dst])
        pllu.sequencer._write_reg(6, 0x500 // 16)    # L2 src slot (R[src1])
        insts2 = [
            encode(Instruction(Opcode.L2_LOAD_V, dst=5, src1=6, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        for i, inst in enumerate(insts2):
            pllu.sequencer.iram[i] = inst
        for _ in range(10):
            pllu.tick()
        assert pllu.sequencer.halted

        # 验证读回的数据与原始一致
        result = np.frombuffer(pllu.l1.read_block(0x200, 16), dtype=np.float16)
        np.testing.assert_array_equal(result, original)

    def test_swap_buffer_isolation(self):
        """SWAP_BUFFER 双缓冲隔离: 计算侧和DMA侧数据互不干扰

        active_buf=0 时: 计算用A(低32KB), DMA用B(高32KB)
        写入两半区不同数据, swap后角色互换, 验证各自数据完整
        """
        pllu = Pllu(pllu_id=0)
        assert pllu.l1.active_buf == 0

        # 计算侧(Buffer A)写入模式 0xAA
        compute_data = bytes([0xAA] * 16)
        pllu.l1.write_block(0x100, compute_data)

        # DMA侧(Buffer B)写入模式 0xBB
        dma_data = bytes([0xBB] * 16)
        pllu.l1.write_block(0x100, dma_data, is_dma=True)

        # swap 前: 计算侧读到 0xAA, DMA侧读到 0xBB
        assert bytes(pllu.l1.read_block(0x100, 16)) == compute_data
        assert bytes(pllu.l1.read_block(0x100, 16, is_dma=True)) == dma_data

        # SWAP_BUFFER
        pllu.l1.swap_buffer()

        # swap 后: 角色互换 — 计算侧读到原DMA侧的 0xBB, DMA侧读到原计算侧的 0xAA
        assert bytes(pllu.l1.read_block(0x100, 16)) == dma_data
        assert bytes(pllu.l1.read_block(0x100, 16, is_dma=True)) == compute_data


# ===== 精度模式测试 =====


class TestPrecisionMode:
    """SET_PREC 精度模式配置"""

    @pytest.mark.parametrize("mode", [0, 1, 2, 3])
    def test_set_prec_mode_0_1_2_3(self, mode):
        """SET_PREC 所有4种精度模式正确设置: mode={mode}"""
        pllu = Pllu(pllu_id=0)
        assert pllu.precision == 0  # 默认值

        prog = [
            encode(Instruction(Opcode.SET_PREC, imm=mode)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        assert pllu.precision == mode
        assert pllu.sequencer.halted

    def test_precision_affects_mac(self):
        """SET_PREC 后 MAC_CONFIG 可以独立设置模式, 两者不冲突

        验证: SET_PREC 设置全局精度, MAC_CONFIG 设置 MAC 专用模式,
        两个配置各自独立, 互不覆盖
        """
        pllu = Pllu(pllu_id=0)

        prog = [
            # 设置全局精度=2
            encode(Instruction(Opcode.SET_PREC, imm=2)),
            # MAC_CONFIG 设置 FP16 (imm=0b00010)
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        # 全局精度=2
        assert pllu.precision == 2
        # MAC 自身模式为 FP16 (MacMode.FP16=2)
        from sim.mac import MacMode
        assert pllu.mac.mode == MacMode.FP16


# ===== 错误处理测试 =====


class TestErrorHandling:
    """错误标志累积与清除"""

    def test_multiple_errors_accumulate(self):
        """多个错误源累积: illegal_inst + route_fail 同时设置不同位"""
        from sim.message import MessageUnit

        msg_unit = MessageUnit(pllu_id=0)
        pllu = Pllu(pllu_id=0, message_unit=msg_unit)

        # 触发非法指令错误
        pllu.sequencer.error_illegal_inst = True
        pllu.sync_error_status()
        assert pllu.error_status & 0x02  # bit1

        # 再触发路由失败
        msg_unit.error_route_fail = True
        pllu.sync_error_status()

        # 两个位都应该被设置
        assert pllu.error_status & 0x02  # bit1: illegal_inst
        assert pllu.error_status & 0x04  # bit2: route_fail
        # 至少有这两位
        assert (pllu.error_status & 0x06) == 0x06

    def test_clear_error_resets(self):
        """clear_error() 后所有错误标志归零"""
        from sim.message import MessageUnit
        from sim.barrier import BarrierUnit

        msg_unit = MessageUnit(pllu_id=0)
        barrier = BarrierUnit(num_pllus=4)
        pllu = Pllu(pllu_id=0, message_unit=msg_unit, barrier_unit=barrier)

        # 设置所有错误源
        pllu.sequencer.error_illegal_inst = True
        msg_unit.error_route_fail = True
        barrier.error_barrier_timeout = True
        pllu.sync_error_status()

        # 确认错误已设置
        assert pllu.error_status != 0

        # 清除
        pllu.clear_error()

        # 所有标志归零
        assert pllu.error_status == 0
        assert pllu.sequencer.error_illegal_inst is False
        assert msg_unit.error_route_fail is False
        assert barrier.error_barrier_timeout is False


# ===== 边界情况测试 =====


class TestEdgeCases:
    """边界情况: PLLU ID, 顺序程序独立性"""

    def test_pllu_id_register(self):
        """pllu_id 通过 LOAD_IMM 写入 R1 后可正确读出

        硬件约定 R1=pllu_id, 此处验证写入 + 读回 + 寄存器算术 正确反映 ID
        """
        for pid in [0, 7, 42, 63]:
            pllu = Pllu(pllu_id=pid)
            # 模拟 RISC-V 在启动时写入 R1=pllu_id
            prog = [
                encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=pid)),
                # 用 R1 做算术验证: R2 = R1 + R1
                encode(Instruction(Opcode.ADD_R, dst=2, src1=1, src2=1)),
                encode(Instruction(Opcode.HALT)),
            ]
            pllu.sequencer.load_program(prog)
            pllu.sequencer.run()

            assert pllu.sequencer.regs[1] == pid
            assert pllu.sequencer.regs[2] == pid * 2

    def test_sequential_programs(self):
        """顺序执行两段程序: run prog1 → reset → run prog2, 验证独立性

        prog1: R3 = 100, L1[0x100] = 0xAA*16
        prog2: R3 = 200, L1[0x200] = 0xBB*16
        reset 后 prog1 的状态不影响 prog2
        """
        pllu = Pllu(pllu_id=0)

        # === 程序 1 ===
        prog1 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=100)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.l1.write_block(0x100, bytes([0xAA] * 16))
        pllu.sequencer.load_program(prog1)
        pllu.sequencer.run()
        assert pllu.sequencer.regs[3] == 100
        assert pllu.sequencer.halted

        # === Reset ===
        pllu.sequencer.reset()
        assert pllu.sequencer.regs[3] == 0  # 寄存器已清零
        assert pllu.sequencer.pc == 0
        assert not pllu.sequencer.halted

        # === 程序 2 ===
        prog2 = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=200)),
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=42)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog2)
        pllu.sequencer.run()

        assert pllu.sequencer.regs[3] == 200
        assert pllu.sequencer.regs[4] == 42
        # L1 数据跨 reset 保留 (硬件行为: SRAM 不清零)
        assert bytes(pllu.l1.read_block(0x100, 16)) == bytes([0xAA] * 16)


class TestVecFp32Pipeline:
    """VEC FP32 PLLU 级集成测试 — SCALE(0,1) → ADD(1,1) → MAX(1,0) 完整路径

    RT-FULL-13 回归测试: 验证 FP32 累加路径在 PLLU 级正确工作。
    """

    def test_scale_fp32_output(self):
        """SCALE (input_fp32=0, output_fp32=1): FP16 输入 → FP32 输出到 L1"""
        pllu = Pllu(pllu_id=0)
        a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
        b = np.array([0.5, 0, 0, 0, 0, 0, 0, 0], dtype=np.float16)  # SCALE 用 b[0]
        pllu.l1.write_block(0x100, a.tobytes())
        pllu.l1.write_block(0x200, b.tobytes())

        # SCALE: R3_addr = SCALE(R1_addr, R2_addr), output_fp32=1
        imm = _vec_imm(14, output_fp32=True)  # SCALE=14
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x100 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x200 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x300 // 16)),
            encode(Instruction(Opcode.VEC_OP, dst=3, src1=1, src2=2, imm=imm)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        # FP32 输出占 32 bytes (2 个 L1 word)
        result = np.frombuffer(pllu.l1.read_block(0x300, 32), dtype=np.float32)[:8]
        expected = (a.astype(np.float32) * float(b[0]))
        np.testing.assert_allclose(result, expected, rtol=1e-3)

    def test_add_fp32_inout(self):
        """ADD (input_fp32=1, output_fp32=1): FP32 输入 → FP32 输出"""
        pllu = Pllu(pllu_id=0)
        a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float32)
        b = np.array([10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], dtype=np.float32)
        pllu.l1.write_block(0x100, a.tobytes())
        pllu.l1.write_block(0x200, b.tobytes())

        # ADD: R3_addr = ADD(R1_addr, R2_addr), input_fp32=1, output_fp32=1
        imm = _vec_imm(0, input_fp32=True, output_fp32=True)  # ADD=0
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x100 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x200 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x300 // 16)),
            encode(Instruction(Opcode.VEC_OP, dst=3, src1=1, src2=2, imm=imm)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = np.frombuffer(pllu.l1.read_block(0x300, 32), dtype=np.float32)[:8]
        expected = a + b
        np.testing.assert_array_equal(result, expected)

    def test_scale_add_max_attention_pipeline(self):
        """完整 attention V×weight 流程: SCALE(0,1) → ADD(1,1) → MAX(1,0)

        模拟 seq_len=2 的 attention value 计算:
          acc = V0 * weight[0]              // SCALE (0,1)
          temp = V1 * weight[1]             // SCALE (0,1)
          acc = acc + temp                  // ADD (1,1)
          output = max(acc, acc)            // MAX (1,0) → FP16 downcast
        """
        pllu = Pllu(pllu_id=0)
        rng = np.random.default_rng(42)

        v0 = rng.standard_normal(8).astype(np.float16)
        v1 = rng.standard_normal(8).astype(np.float16)
        w0 = np.float16(0.7)
        w1 = np.float16(0.3)

        # 地址布局:
        # 0x100: V0 (FP16, 16B)
        # 0x200: V1 (FP16, 16B)
        # 0x300: w0 scalar (FP16, 16B) — weight0 放 lane0
        # 0x310: w1 scalar (FP16, 16B) — weight1 放 lane0
        # 0x400: FP32 acc slot (FP32, 32B = 2 words)
        # 0x500: FP32 temp slot (FP32, 32B = 2 words)
        # 0x600: FP16 output (FP16, 16B)

        pllu.l1.write_block(0x100, v0.tobytes())
        pllu.l1.write_block(0x200, v1.tobytes())
        w0_vec = np.zeros(8, dtype=np.float16); w0_vec[0] = w0
        w1_vec = np.zeros(8, dtype=np.float16); w1_vec[0] = w1
        pllu.l1.write_block(0x300, w0_vec.tobytes())
        pllu.l1.write_block(0x310, w1_vec.tobytes())

        scale_imm = _vec_imm(14, output_fp32=True)       # SCALE (0,1)
        add_imm = _vec_imm(0, input_fp32=True, output_fp32=True)  # ADD (1,1)
        max_imm = _vec_imm(4, input_fp32=True, output_fp32=False) # MAX (1,0)

        prog = [
            # Reg setup
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x400 // 16)),   # R3 = FP32 acc
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=0x500 // 16)),   # R4 = FP32 temp
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0x600 // 16)),   # R5 = output

            # Step 1: acc = SCALE(V0, w0) → FP32
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x100 // 16)),   # R1 = V0
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x300 // 16)),   # R2 = w0 scalar
            encode(Instruction(Opcode.VEC_OP, dst=3, src1=1, src2=2, imm=scale_imm)),

            # Step 2: temp = SCALE(V1, w1) → FP32
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x200 // 16)),   # R1 = V1
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x310 // 16)),   # R2 = w1 scalar
            encode(Instruction(Opcode.VEC_OP, dst=4, src1=1, src2=2, imm=scale_imm)),

            # Step 3: acc = ADD(acc, temp) → FP32
            encode(Instruction(Opcode.VEC_OP, dst=3, src1=3, src2=4, imm=add_imm)),

            # Step 4: output = MAX(acc, acc) → FP16 downcast
            encode(Instruction(Opcode.VEC_OP, dst=5, src1=3, src2=3, imm=max_imm)),

            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        # 验证 FP32 累加器非零
        acc_fp32 = np.frombuffer(pllu.l1.read_block(0x400, 32), dtype=np.float32)[:8]
        assert np.count_nonzero(acc_fp32) > 0, f"FP32 accumulator should be non-zero: {acc_fp32}"

        # 验证最终 FP16 输出
        result = np.frombuffer(pllu.l1.read_block(0x600, 16), dtype=np.float16)
        expected = (v0.astype(np.float32) * float(w0) + v1.astype(np.float32) * float(w1)).astype(np.float16)
        np.testing.assert_allclose(result.astype(np.float32), expected.astype(np.float32), rtol=1e-2)
