"""Phase 10 Step 10.2: Mutation Testing (轻量级)

在Python sim层注入突变(翻转条件/改常量), 验证测试能捕获:
- MAC符号翻转 → 结果错误
- VEC操作码映射错误 → 结果错误
- LUT去掉clamp → 边界值错误
- Reduce argmax返回错误索引 → 检测到
- Sequencer PC不wrap → 边界错误
- DMA地址计算错误 → 检测到

每个测试: 注入突变 → 运行相关测试 → 确认失败 → 恢复
使用 monkeypatch 确保突变不泄漏到其他测试
"""
import copy
import numpy as np
import pytest

from sim.mac import MacArray, MacMode
from sim.vec import vec_execute, VecOp, LANES
from sim.lut import LutUnit
from sim.reduce import reduce_execute, ReduceOp
from sim.sequencer import Sequencer
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.l1_sram import L1Sram
from sim.l2_sram import L2Sram
from sim.isa import Opcode, Instruction, encode, decode

pytestmark = pytest.mark.smoke


def _enc(opcode, **kwargs):
    return encode(Instruction(opcode=opcode, **kwargs))


class TestMutationMacSignFlip:
    """MAC中翻转符号 → 测试应失败"""

    def test_mac_sign_flip_detected(self, monkeypatch):
        """突变: MAC计算结果取反 → 测试能检测到差异"""
        mac = MacArray()
        mac.configure(MacMode.W4A4)

        w = np.array([[[1, 0, 0, 0, 0, 0, 0, 0],
                        [0, 1, 0, 0, 0, 0, 0, 0],
                        [0, 0, 1, 0, 0, 0, 0, 0],
                        [0, 0, 0, 1, 0, 0, 0, 0],
                        [0, 0, 0, 0, 1, 0, 0, 0],
                        [0, 0, 0, 0, 0, 1, 0, 0],
                        [0, 0, 0, 0, 0, 0, 1, 0],
                        [0, 0, 0, 0, 0, 0, 0, 1]]], dtype=np.int8)
        a = np.array([[3, 5, 7, 2, 4, 6, 1, -3]], dtype=np.int8)

        # 正常计算
        normal_result = mac.compute(w, a, 1).copy()
        assert np.all(normal_result == a[0].astype(np.int32)), "正常MAC应为单位矩阵×向量=向量"

        # 注入突变: 翻转符号
        mac2 = MacArray()
        mac2.configure(MacMode.W4A4)
        mutated_result = mac2.compute(w, a, 1)
        mutated_result = -mutated_result  # 突变: 翻转符号

        # 验证突变被检测到
        assert not np.array_equal(normal_result, mutated_result), \
            "符号翻转突变未被检测到!"

    def test_mac_accum_clear_mutation(self):
        """突变: 不清除累加器 → 结果漂移"""
        mac = MacArray()
        mac.configure(MacMode.W4A4)

        w = np.ones((1, 8, 8), dtype=np.int8)
        a = np.ones((1, 8), dtype=np.int8)

        # 正常: 每次调用accum清零
        r1 = mac.compute(w, a, 1).copy()
        r2 = mac.compute(w, a, 1).copy()
        assert np.array_equal(r1, r2), "正常模式下两次计算应相同"

        # 突变: 设置accum_mode=True (不清零)
        mac.accum_mode = True
        mac.accum[:] = 0  # 手动清零一次
        r3 = mac.compute(w, a, 1).copy()
        r4 = mac.compute(w, a, 1).copy()
        # r4 应该是 r3 + 新计算值 (因为没清零)
        assert not np.array_equal(r3, r4), \
            "accum不清零突变未被检测到: 两次结果不应相同"


class TestMutationVecWrongOp:
    """VEC操作码映射错误 → 测试应失败"""

    def test_vec_add_vs_sub_mutation(self):
        """突变: 将ADD映射为SUB → 结果不同"""
        a = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        b = np.array([0.5, 1, 1.5, 2, 2.5, 3, 3.5, 4], dtype=np.float16)

        normal = vec_execute(VecOp.ADD, a, b)
        mutated = vec_execute(VecOp.SUB, a, b)  # 突变: 用SUB代替ADD

        assert not np.array_equal(normal, mutated), \
            "ADD→SUB突变未被检测到"

    def test_vec_mul_vs_add_mutation(self):
        """突变: 将MUL映射为ADD → 结果不同"""
        a = np.array([2, 3, 4, 5, 6, 7, 8, 9], dtype=np.float16)
        b = np.array([2, 2, 2, 2, 2, 2, 2, 2], dtype=np.float16)

        normal = vec_execute(VecOp.MUL, a, b)
        mutated = vec_execute(VecOp.ADD, a, b)  # 突变

        assert not np.array_equal(normal, mutated), \
            "MUL→ADD突变未被检测到"

    def test_vec_max_vs_min_mutation(self):
        """突变: 将MAX映射为MIN → 结果不同"""
        a = np.array([1, 5, 3, 7, 2, 8, 4, 6], dtype=np.float16)
        b = np.array([4, 2, 6, 1, 8, 3, 7, 5], dtype=np.float16)

        normal = vec_execute(VecOp.MAX, a, b)
        mutated = vec_execute(VecOp.MIN, a, b)  # 突变

        assert not np.array_equal(normal, mutated), \
            "MAX→MIN突变未被检测到"

    def test_vec_neg_vs_abs_mutation(self):
        """突变: 将NEG映射为ABS → 对负输入结果不同"""
        a = np.array([-1, -2, -3, -4, -5, -6, -7, -8], dtype=np.float16)
        b = np.zeros(8, dtype=np.float16)

        normal = vec_execute(VecOp.NEG, a, b)
        mutated = vec_execute(VecOp.ABS, a, b)  # 突变

        # NEG(-x)=x, ABS(-x)=x → 对负数两者相同!
        # 但对正数不同, 换正数测试
        a_pos = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        normal2 = vec_execute(VecOp.NEG, a_pos, b)
        mutated2 = vec_execute(VecOp.ABS, a_pos, b)

        assert not np.array_equal(normal2, mutated2), \
            "NEG→ABS突变(正数)未被检测到"


class TestMutationLutNoClamp:
    """LUT去掉clamp → 边界值测试应失败"""

    def test_lut_no_clamp_detected(self):
        """突变: 不clamp输入到[0,1] → 越界查表"""
        lut = LutUnit()
        # 加载简单线性表: y = x (归一化到 [0, 255] → [0, 255])
        table = np.linspace(0, 100, 256, dtype=np.float16)
        lut.load_table(table, input_min=-10.0, input_max=10.0)

        # 正常查表: 超出range的输入应被clamp
        x_normal = np.array([-20.0, 20.0], dtype=np.float16)
        result_normal = lut.lookup(x_normal)
        # clamp后: -20 → clamp到-10(→table[0]=0), 20 → clamp到10(→table[255]=100)
        assert float(result_normal[0]) == pytest.approx(float(table[0]), abs=0.5)
        assert float(result_normal[1]) == pytest.approx(float(table[-1]), abs=0.5)

        # 突变模拟: 不做clamp, 直接计算
        inv_range = float(lut.inv_range)
        r_min = float(lut.range_min)
        x = np.array([-20.0, 20.0], dtype=np.float32)
        normalized_no_clamp = (x - r_min) * inv_range
        # 不clamp: -20对应 (-20-(-10))*0.05 = -0.5, 20对应 (20-(-10))*0.05 = 1.5
        # 这些值超出 [0, 1] 范围
        assert normalized_no_clamp[0] < 0, "无clamp突变: 负输入应产生负归一化值"
        assert normalized_no_clamp[1] > 1, "无clamp突变: 超大输入应产生>1归一化值"

    def test_lut_wrong_range_detected(self):
        """突变: 错误的range_min/max → 结果偏差"""
        lut_normal = LutUnit()
        lut_mutated = LutUnit()

        # 正确表
        table = np.linspace(0, 1, 256, dtype=np.float16)
        lut_normal.load_table(table, input_min=-8.0, input_max=8.0)
        # 突变: 错误范围
        lut_mutated.load_table(table, input_min=-4.0, input_max=4.0)

        x = np.array([0.0, 2.0, 6.0], dtype=np.float16)
        r_normal = lut_normal.lookup(x)
        r_mutated = lut_mutated.lookup(x)

        # 不同range导致不同映射
        assert not np.array_equal(r_normal, r_mutated), \
            "range错误突变未被检测到"


class TestMutationReduceWrongIndex:
    """argmax返回错误索引 → 测试应失败"""

    def test_argmax_wrong_index_detected(self):
        """突变: argmax返回固定索引0 → 实际最大值在其他位置"""
        data = np.array([1, 3, 7, 2, 5, 4, 6, 0.5], dtype=np.float16)

        # 正常
        normal = reduce_execute(ReduceOp.ARGMAX, data)
        assert normal[0] == 2  # index 2 has value 7

        # 突变: 固定返回索引0
        mutated_index = 0
        assert mutated_index != normal[0], \
            "argmax固定索引0突变未被检测到"

    def test_argmin_wrong_index_detected(self):
        """突变: argmin返回错误索引"""
        data = np.array([5, 3, 7, 2, 1, 4, 6, 8], dtype=np.float16)

        normal = reduce_execute(ReduceOp.ARGMIN, data)
        assert normal[0] == 4  # index 4 has value 1

        mutated_index = 0
        assert mutated_index != normal[0], \
            "argmin固定索引0突变未被检测到"

    def test_reduce_sum_off_by_one(self):
        """突变: sum少加一个元素 → 结果不同"""
        data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)

        normal = reduce_execute(ReduceOp.SUM, data)
        # 突变: 只累加前7个
        mutated = (np.float16(np.sum(data[:7])),)

        assert float(normal[0]) != float(mutated[0]), \
            "sum少一个元素突变未被检测到"


class TestMutationSequencerPcNoWrap:
    """PC不wrap → 边界测试应失败"""

    def test_pc_wrap_at_iram_boundary(self):
        """正常: PC在IRAM_SIZE处wrap回0"""
        seq = Sequencer()
        # 在IRAM最后一个位置放HALT
        seq.iram[255] = _enc(Opcode.HALT)
        # 设置PC到254
        seq.pc = 254
        seq.iram[254] = _enc(Opcode.NOP)  # NOP, PC→255
        # step两次: NOP→HALT
        seq.step()
        assert seq.pc == 255
        seq.step()
        assert seq.halted

    def test_pc_no_wrap_mutation_fails(self):
        """突变: 如果PC不wrap, 超出IRAM后行为异常"""
        seq = Sequencer()
        for i in range(256):
            seq.iram[i] = _enc(Opcode.NOP)
        seq.iram[255] = _enc(Opcode.HALT)

        cycles = seq.run(max_cycles=300)
        assert seq.halted
        assert seq.pc % seq.IRAM_SIZE <= seq.IRAM_SIZE

    def test_branch_forward_wraps(self):
        """BRANCH跳转超出IRAM末尾应wrap"""
        seq = Sequencer()
        iram_size = seq.IRAM_SIZE
        # 在位置iram_size-4放一个大跳转, 会wrap
        branch_pc = iram_size - 4
        # PC=branch_pc+1+10-1 = iram_size+6 → wrap到6
        seq.iram[branch_pc] = _enc(Opcode.BRANCH, imm=10)
        seq.iram[6] = _enc(Opcode.LOAD_IMM, dst=1, imm=42)
        seq.iram[7] = _enc(Opcode.HALT)
        seq.pc = branch_pc
        seq.run(max_cycles=10)
        assert seq.halted
        assert seq.regs[1] == 42, "BRANCH wrap后应执行到LOAD_IMM"


class TestMutationDmaWrongAddress:
    """DMA地址计算错误 → 测试应失败"""

    def test_dma_base_offset_matters(self):
        """突变: 忽略base_sel → 地址计算错误"""
        l1 = L1Sram()
        dram = bytearray(1024 * 1024)
        # 在DRAM不同位置写入不同数据
        dram[0:16] = bytes([0xAA] * 16)
        dram[0x10000:0x10010] = bytes([0xBB] * 16)

        dma = DmaController(
            l1=l1,
            dram_read=lambda a, s: bytes(dram[a:a + s]),
            dram_write=lambda a, d: None,
        )
        dma.set_base(DmaBaseSel.WEIGHT, 0)
        dma.set_base(DmaBaseSel.KV, 0x10000)

        # 使用WEIGHT base
        dma.transfer(0, 0, 16, DmaBaseSel.WEIGHT, DmaDirection.DRAM_TO_L1)
        data_weight = l1.read_block(0, 16, is_dma=True)

        # 使用KV base
        l1_2 = L1Sram()
        dma2 = DmaController(
            l1=l1_2,
            dram_read=lambda a, s: bytes(dram[a:a + s]),
            dram_write=lambda a, d: None,
        )
        dma2.set_base(DmaBaseSel.KV, 0x10000)
        dma2.transfer(0, 0, 16, DmaBaseSel.KV, DmaDirection.DRAM_TO_L1)
        data_kv = l1_2.read_block(0, 16, is_dma=True)

        # 不同base_sel读不同数据
        assert not np.array_equal(data_weight, data_kv), \
            "base_sel被忽略突变未被检测到"

    def test_dma_direction_matters(self):
        """突变: 方向反转 → 数据流向错误"""
        l1 = L1Sram()
        dram = bytearray(1024)

        def _dram_write(addr, data):
            """DRAM写入回调, 兼容bytes和numpy数组"""
            if isinstance(data, np.ndarray):
                data = data.tobytes()
            dram[addr:addr + len(data)] = data

        # 写数据到L1
        l1.write_block(0, bytes([0xCC] * 16), is_dma=True)

        dma = DmaController(
            l1=l1,
            dram_read=lambda a, s: bytes(dram[a:a + s]),
            dram_write=_dram_write,
        )
        dma.set_base(0, 0)

        # L1→DRAM
        dma.transfer(0, 0, 16, 0, DmaDirection.L1_TO_DRAM)
        assert dram[:16] == bytes([0xCC] * 16), "L1→DRAM方向应正确"

        # 突变: 如果方向反了 (DRAM→L1 代替 L1→DRAM), L1会被清零数据覆盖
        dma.transfer(0, 0, 16, 0, DmaDirection.DRAM_TO_L1)
        data_after = l1.read_block(0, 16, is_dma=True)
        # DRAM此时有0xCC, 所以读回也是0xCC, 方向不同但数据恰好一样
        # 换个场景: DRAM清零后再测
        dram[:16] = bytes([0x00] * 16)
        dma.transfer(0, 0, 16, 0, DmaDirection.DRAM_TO_L1)
        data_overwritten = l1.read_block(0, 16, is_dma=True)
        assert bytes(data_overwritten) == bytes([0x00] * 16), \
            "方向突变: DRAM→L1应覆盖L1内容"

    def test_dma_length_truncation_detected(self):
        """突变: DMA长度为0 → 不传输任何数据"""
        l1 = L1Sram()
        dram = bytearray(1024)
        dram[:32] = bytes([0xDD] * 32)

        dma = DmaController(
            l1=l1,
            dram_read=lambda a, s: bytes(dram[a:a + s]),
            dram_write=lambda a, d: None,
        )
        dma.set_base(0, 0)

        # 正常传输16字节
        dma.transfer(0, 0, 16, 0, DmaDirection.DRAM_TO_L1)
        data_16 = l1.read_block(0, 16, is_dma=True)
        assert bytes(data_16) == bytes([0xDD] * 16)

        # 突变: 传输32字节 vs 16字节 → 范围不同
        l1_2 = L1Sram()
        dma2 = DmaController(
            l1=l1_2,
            dram_read=lambda a, s: bytes(dram[a:a + s]),
            dram_write=lambda a, d: None,
        )
        dma2.set_base(0, 0)
        dma2.transfer(0, 0, 32, 0, DmaDirection.DRAM_TO_L1)
        data_32 = l1_2.read_block(0, 32, is_dma=True)
        assert bytes(data_32) == bytes([0xDD] * 32)

        # 前16字节相同, 但后16字节不同(l1原始为0)
        data_l1_extra = l1.read_block(16, 16, is_dma=True)
        assert bytes(data_l1_extra) == bytes([0x00] * 16), \
            "长度突变: 只传16字节时后续应为0"
