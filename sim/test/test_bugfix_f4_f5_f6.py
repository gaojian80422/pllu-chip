"""Bug 修复测试: F4(DMA_REQ_2D继承语义), F5(CAST_F16_I4写回类型), F6(REDUCE_OP length上界)

F4: DMA_REQ_2D 应从 DMA 控制器继承 last_direction/last_base_sel, 而非从 imm 保留位提取
F5: CAST_F16_I4 返回 int8, Pllu._on_vec_op 不应强制转 float16
F6: REDUCE_OP length > 8 时应截断为 8
"""
import numpy as np
import pytest
from sim.dma import DmaController, DmaDirection, DmaBaseSel
from sim.l1_sram import L1Sram
from sim.l2_sram import L2Sram
from sim.pllu import Pllu
from sim.vec import vec_execute, VecOp
from sim.isa import Opcode, Instruction, encode

pytestmark = pytest.mark.smoke


# ========== F4: DMA_REQ_2D 继承语义 ==========

class TestF4DmaReq2dInheritance:
    """DMA_REQ_2D 应从最近一次 DMA_REQ (transfer) 继承 direction/base_sel"""

    def test_dma_controller_has_last_direction_and_base_sel(self):
        """DmaController 应有 last_direction 和 last_base_sel 属性, 初始为 0"""
        dma = DmaController()
        assert hasattr(dma, 'last_direction'), "缺少 last_direction 属性"
        assert hasattr(dma, 'last_base_sel'), "缺少 last_base_sel 属性"
        assert dma.last_direction == 0
        assert dma.last_base_sel == 0

    def test_transfer_saves_last_direction_and_base_sel(self):
        """transfer() 应保存 direction 和 base_sel 到 last_direction/last_base_sel"""
        l1 = L1Sram()
        l2 = L2Sram()
        dma = DmaController(l1=l1, l2=l2)

        # 执行 L2→L1 传输, base_sel=L2_DIRECT(3)
        dma.transfer(read_offset=0, write_offset=0, length=16,
                     base_sel=DmaBaseSel.L2_DIRECT, direction=DmaDirection.L2_TO_L1)
        assert dma.last_direction == DmaDirection.L2_TO_L1
        assert dma.last_base_sel == DmaBaseSel.L2_DIRECT

        # 再执行一次 DRAM→L1, base_sel=WEIGHT(0)
        dram = bytearray(1024)
        dma._dram_read = lambda addr, size: bytes(dram[addr:addr+size])
        dma.set_base(DmaBaseSel.WEIGHT, 0)
        dma.transfer(read_offset=0, write_offset=0, length=16,
                     base_sel=DmaBaseSel.WEIGHT, direction=DmaDirection.DRAM_TO_L1)
        assert dma.last_direction == DmaDirection.DRAM_TO_L1
        assert dma.last_base_sel == DmaBaseSel.WEIGHT

    def test_pllu_dma_req_2d_inherits_from_last_dma_req(self):
        """Pllu._on_dma_req_2d 应从 dma.last_direction/last_base_sel/last_addr 继承

        新语义: R[src1]=行宽, R[src2]=源步长, R[dst]=目标步长 (均为×16单位)
        起始地址继承上次 DMA_REQ 的 src/dst。
        """
        l2 = L2Sram()
        # 在 L2 中准备 2 行数据, src_stride=32B, row_width=16B
        for row in range(2):
            data = np.full(16, row + 1, dtype=np.uint8)
            l2.write_block(0x1000 + row * 32, data)

        pllu = Pllu(pllu_id=0, l2=l2)

        # 先发一个 DMA_REQ 设置 direction=L2_TO_L1, base_sel=L2_DIRECT
        # 同时设置起始地址: src=0x1000(L2), dst=0x600(L1)
        # imm 编码 = length_units | (base_sel<<10) | (direction<<12)
        # L2_TO_L1=2, L2_DIRECT=3 → imm = 1 | (3<<10) | (2<<12) = 1 + 3072 + 8192 = 11265
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x1000 // 16)),  # src: L2 addr
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x600 // 16)),   # dst: L1 addr
            encode(Instruction(Opcode.DMA_REQ, src1=1, src2=2,
                               imm=1 | (3 << 10) | (2 << 12))),  # 1 unit=16B, L2_DIRECT, L2→L1
            # DMA_REQ_2D: R[dst]=dst_stride, R[src1]=row_width, R[src2]=src_stride
            # row_width=1(×16=16B), src_stride=2(×16=32B), dst_stride=1(×16=16B)
            # 起始地址继承: src=0x1000, dst=0x600
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=1)),   # dst_stride=1(×16=16B)
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=1)),   # row_width=1(×16=16B)
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=2)),   # src_stride=2(×16=32B)
            encode(Instruction(Opcode.DMA_REQ_2D, dst=3, src1=4, src2=5, imm=2)),  # 2 rows
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        # 验证 2D DMA 使用了继承的 direction(L2→L1) 和 base_sel(L2_DIRECT)
        # 数据写入 L1 at dst=0x600, 每行16B
        pllu.l1.swap_buffer()
        row0 = pllu.l1.read_block(0x600, 16)
        row1 = pllu.l1.read_block(0x600 + 16, 16)
        np.testing.assert_array_equal(row0, np.full(16, 1, dtype=np.uint8))
        np.testing.assert_array_equal(row1, np.full(16, 2, dtype=np.uint8))


# ========== F5: CAST_F16_I4 写回类型 ==========

class TestF5CastF16I4WriteBack:
    """CAST_F16_I4 结果是 int8, 写回 L1 时不应强制转 float16"""

    def test_vec_execute_cast_f16_i4_returns_int8(self):
        """vec_execute(CAST_F16_I4, ...) 应返回 int8 dtype"""
        a = np.array([0, 1, -1, 7, -8, 3, -3, 5], dtype=np.float16)
        b = np.zeros(8, dtype=np.float16)
        result = vec_execute(VecOp.CAST_F16_I4, a, b)
        assert result.dtype == np.int8, f"Expected int8, got {result.dtype}"

    def test_pllu_vec_op_cast_f16_i4_writes_int8_bytes(self):
        """Pllu._on_vec_op(CAST_F16_I4) 应将 packed INT4 写回 L1 (4字节, 每字节2个INT4)"""
        pllu = Pllu(pllu_id=0)

        # 输入: 8 个 FP16 值 [0, 1, -1, 7, -8, 3, -3, 5]
        input_vals = np.array([0, 1, -1, 7, -8, 3, -3, 5], dtype=np.float16)
        pllu.l1.write_block(0x100, input_vals.tobytes())
        pllu.l1.write_block(0x200, np.zeros(8, dtype=np.float16).tobytes())

        # VEC_OP imm 编码: opcode(4bit) | lane_mask(8bit)<<4
        # CAST_F16_I4 = 13, lane_mask = 0xFF
        vec_imm = 13 | (0xFF << 4)

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x100 // 16)),  # A addr
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x200 // 16)),  # B addr
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x300 // 16)),  # out addr
            encode(Instruction(Opcode.VEC_OP, dst=3, src1=1, src2=2, imm=vec_imm)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        # 读回 4 字节 packed INT4 (每字节: lo=偶数元素, hi=奇数元素)
        raw = pllu.l1.read_block(0x300, 4)
        packed = np.frombuffer(bytes(raw), dtype=np.uint8)

        # 解包验证: [0,1,-1,7,-8,3,-3,5]
        # packed[0] = (0 & 0xF) | (1 << 4) = 0x10
        # packed[1] = ((-1) & 0xF) | (7 << 4) = 0x7F
        # packed[2] = ((-8) & 0xF) | (3 << 4) = 0x38
        # packed[3] = ((-3) & 0xF) | (5 << 4) = 0x5D
        expected = np.array([0x10, 0x7F, 0x38, 0x5D], dtype=np.uint8)
        np.testing.assert_array_equal(packed, expected)


# ========== F6: REDUCE_OP length 上界 ==========

class TestF6ReduceOpLengthCap:
    """REDUCE_OP length > 8 时应截断为 8, 防止读取超出 8-lane 的数据"""

    def test_reduce_op_length_capped_at_8(self):
        """通过 Pllu._on_reduce_op 验证 length > 8 被截断

        关键: 在 8 元素之后放置额外数据(全是 100), 如果 length 未截断到 8,
        SUM 结果会包含这些额外值而不等于 36。
        """
        pllu = Pllu(pllu_id=0)

        # 在 L1 写入 8 个 FP16 值 [1,2,3,4,5,6,7,8]
        data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        pllu.l1.write_block(0x100, data.tobytes())
        # 紧接着写入"污染数据", 如果 length 不截断会读到这些
        poison = np.full(8, 100.0, dtype=np.float16)
        pllu.l1.write_block(0x100 + 16, poison.tobytes())

        # 直接调用 _on_reduce_op, length=15 (超过 8)
        # 如果不截断, 会读取 15 个 FP16 值, SUM 会大于 36
        # 截断到 8 后, 应只读 8 个值, SUM(1..8)=36
        result = pllu._on_reduce_op(dst_reg=1, src_addr=0x100, op=0, length=15)
        assert result is not None
        assert result[0] == np.float16(36), f"Expected 36, got {result[0]}"

    def test_reduce_op_length_0_defaults_to_8(self):
        """length=0 应默认为 8"""
        pllu = Pllu(pllu_id=0)
        data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        pllu.l1.write_block(0x100, data.tobytes())

        result = pllu._on_reduce_op(dst_reg=1, src_addr=0x100, op=0, length=0)
        assert result[0] == np.float16(36)

    def test_reduce_op_length_normal(self):
        """length=4 应只读取前 4 个值"""
        pllu = Pllu(pllu_id=0)
        data = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        pllu.l1.write_block(0x100, data.tobytes())

        result = pllu._on_reduce_op(dst_reg=1, src_addr=0x100, op=0, length=4)
        assert result[0] == np.float16(10), f"Expected 10, got {result[0]}"
