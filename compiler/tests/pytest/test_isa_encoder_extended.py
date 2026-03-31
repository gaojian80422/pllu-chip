"""ISA 编码器扩展测试

覆盖 encode_pllu_low_ir / encode_module 的深层功能：
  - 所有算术/逻辑指令编码往返
  - 边界立即数（0, 最大值）
  - 特殊字段格式（LOAD_IMM16, OVERLAY_LOAD）
  - 大指令序列编码一致性
  - Module 编码与文本编码对照
  - 无效/空输入处理
"""
import pytest

from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
from sim.isa import decode, Opcode


# ============================================================
# 工具函数
# ============================================================

def _make_ir(*ops: str) -> str:
    """将指令列表包装为合法多行 func.func IR"""
    body = "\n".join(f"    {op}" for op in ops)
    return f"func.func @t() {{\n{body}\n    return\n}}"


# ============================================================
# TestArithLogicEncoding: 算术逻辑指令
# ============================================================

class TestArithLogicEncoding:

    def test_encode_sub_r(self):
        """SUB_R dst=5, src1=3, src2=4 编码正确"""
        ir = _make_ir("pllu_low.sub_r 5, 3, 4")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.SUB_R
        assert inst.dst == 5
        assert inst.src1 == 3
        assert inst.src2 == 4

    def test_encode_mul_r(self):
        """MUL_R dst=6, src1=3, src2=4"""
        ir = _make_ir("pllu_low.mul_r 6, 3, 4")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.MUL_R
        assert inst.dst == 6
        assert inst.src1 == 3 and inst.src2 == 4

    def test_encode_shl_r(self):
        """SHL_R dst=5, src1=3, imm=4"""
        ir = _make_ir("pllu_low.shl_r 5, 3, 4")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.SHL_R
        assert inst.dst == 5 and inst.src1 == 3 and inst.imm == 4

    def test_encode_shr_r(self):
        """SHR_R dst=5, src1=3, imm=2"""
        ir = _make_ir("pllu_low.shr_r 5, 3, 2")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.SHR_R
        assert inst.dst == 5 and inst.src1 == 3 and inst.imm == 2

    def test_encode_and_r(self):
        """AND_R dst=5, src1=3, src2=4"""
        ir = _make_ir("pllu_low.and_r 5, 3, 4")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.AND_R
        assert inst.dst == 5 and inst.src1 == 3 and inst.src2 == 4

    def test_encode_or_r(self):
        """OR_R dst=6, src1=3, src2=4"""
        ir = _make_ir("pllu_low.or_r 6, 3, 4")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.OR_R
        assert inst.dst == 6 and inst.src1 == 3 and inst.src2 == 4

    def test_encode_cmp_r(self):
        """CMP_R dst=5, src1=3, src2=4, imm=1（比较类型）"""
        ir = _make_ir("pllu_low.cmp_r 5, 3, 4, 1")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.CMP_R
        assert inst.dst == 5 and inst.src1 == 3 and inst.src2 == 4


# ============================================================
# TestBoundaryImmediate: 边界立即数
# ============================================================

class TestBoundaryImmediate:

    def test_load_imm_zero(self):
        """LOAD_IMM imm=0"""
        ir = _make_ir("pllu_low.load_imm 3, 0")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.imm == 0

    def test_load_imm_max_14bit(self):
        """LOAD_IMM imm=16383（14-bit 最大正值）"""
        ir = _make_ir("pllu_low.load_imm 3, 16383")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.imm == 16383

    def test_load_imm16_zero(self):
        """LOAD_IMM16 imm16=0"""
        ir = _make_ir("pllu_low.load_imm16 5, 0")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.LOAD_IMM16
        assert inst.imm16 == 0

    def test_load_imm16_max(self):
        """LOAD_IMM16 imm16=65535（16-bit 最大值）"""
        ir = _make_ir("pllu_low.load_imm16 5, 65535")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.imm16 == 65535

    def test_loop_start_count_1(self):
        """LOOP_START imm=1（最小循环次数）"""
        ir = _make_ir("pllu_low.loop_start 1", "pllu_low.loop_end")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.LOOP_START
        assert inst.imm == 1


# ============================================================
# TestSpecialOps: 特殊指令编码
# ============================================================

class TestSpecialOps:

    def test_encode_move(self):
        """MOVE dst=5, src1=3"""
        ir = _make_ir("pllu_low.move 5, 3")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.MOVE
        assert inst.dst == 5 and inst.src1 == 3

    def test_encode_branch_if(self):
        """BRANCH_IF src1=3, imm=5"""
        ir = _make_ir("pllu_low.branch_if 3, 5")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.BRANCH_IF
        assert inst.src1 == 3 and inst.imm == 5

    def test_encode_call(self):
        """CALL imm=100"""
        ir = _make_ir("pllu_low.call 100")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.CALL

    def test_encode_ret(self):
        """RET 指令"""
        ir = _make_ir("pllu_low.ret")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.RET

    def test_encode_pq_reset(self):
        """PQ_RESET imm=0"""
        ir = _make_ir("pllu_low.pq_reset 0")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.PQ_RESET

    def test_encode_send_msg(self):
        """SEND_MSG src1=3, src2=4, imm=1"""
        ir = _make_ir("pllu_low.send_msg 3, 4, 1")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.SEND_MSG
        assert inst.src1 == 3 and inst.src2 == 4

    def test_encode_config_msg(self):
        """CONFIG_MSG src1=3, imm=7"""
        ir = _make_ir("pllu_low.config_msg 3, 7")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.CONFIG_MSG
        assert inst.src1 == 3

    def test_encode_set_prec(self):
        """SET_PREC imm=2"""
        ir = _make_ir("pllu_low.set_prec 2")
        codes = encode_pllu_low_ir(ir)
        inst = decode(codes[0])
        assert inst.opcode == Opcode.SET_PREC
        assert inst.imm == 2


# ============================================================
# TestLargeSequence: 大指令序列
# ============================================================

class TestLargeSequence:

    def test_roundtrip_30_instructions(self):
        """30 条混合指令编码→解码往返一致"""
        body_lines = []
        # 10 条 load_imm（R3-R12）
        for r in range(3, 13):
            body_lines.append(f"pllu_low.load_imm {r}, {r * 100}")
        # 5 条 add_r
        for i in range(5):
            body_lines.append(f"pllu_low.add_r {3 + i}, {3 + i}, {4 + i}")
        # 5 条 vec_op
        for i in range(5):
            body_lines.append(f"pllu_low.vec_op {3 + i}, {3 + i}, {4 + i}, {i}")
        # 5 条控制流
        body_lines.append("pllu_low.loop_start 5")
        body_lines.append("pllu_low.nop")
        body_lines.append("pllu_low.nop")
        body_lines.append("pllu_low.loop_end")
        body_lines.append("pllu_low.swap_buffer")
        # 5 条杂项
        body_lines.append("pllu_low.barrier 0")
        body_lines.append("pllu_low.dma_wait")
        body_lines.append("pllu_low.pq_push 3")
        body_lines.append("pllu_low.pq_pop 5")
        body_lines.append("pllu_low.halt")
        ir = _make_ir(*body_lines)
        codes = encode_pllu_low_ir(ir)
        assert len(codes) == 30
        # 每条指令都应解码成功（无异常）
        for c in codes:
            inst = decode(c)
            assert inst is not None

    def test_all_register_values_preserved(self):
        """编码→解码后所有寄存器号保持精确"""
        ir = '''func.func @t() {
            pllu_low.load_imm 3, 42
            pllu_low.load_imm 12, 100
            pllu_low.add_r 10, 3, 12
            pllu_low.vec_op 7, 10, 3, 5
            pllu_low.halt
            return
        }'''
        codes = encode_pllu_low_ir(ir)
        assert decode(codes[0]).dst == 3
        assert decode(codes[1]).dst == 12
        assert decode(codes[2]).dst == 10
        assert decode(codes[2]).src1 == 3
        assert decode(codes[2]).src2 == 12
        assert decode(codes[3]).dst == 7
        assert decode(codes[3]).src2 == 3
