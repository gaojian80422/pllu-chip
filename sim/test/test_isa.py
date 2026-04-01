"""ISA编解码、汇编/反汇编测试

验收标准 (dev_guide.md §4 Step 1):
- 40条指令编码/解码往返一致
- 汇编 LOAD_IMM R1, 42 → 编码 → 反汇编回原文
"""
import pytest
from sim.isa import (
    Opcode, Instruction, encode, decode, sign_extend_14,
    INST_META,
)
from sim.assembler import assemble_line, assemble
from sim.disassembler import disassemble

pytestmark = pytest.mark.smoke


# === Opcode枚举 ===

def test_opcode_count():
    # 50条指令 + 1哨兵RESERVED
    assert len(Opcode) == 51


# === encode/decode ===

def test_encode_decode_nop():
    inst = Instruction(opcode=Opcode.NOP)
    word = encode(inst)
    assert word == 0x00000000
    assert decode(word) == inst


def test_encode_decode_load_imm():
    inst = Instruction(opcode=Opcode.LOAD_IMM, dst=1, imm=42)
    word = encode(inst)
    assert word == (0x01 << 26) | (1 << 22) | 42
    assert decode(word) == inst


def test_encode_decode_add_r():
    inst = Instruction(opcode=Opcode.ADD_R, dst=3, src1=1, src2=2)
    word = encode(inst)
    # opcode=0x28=101000, dst=0011, src1=0001, src2=0010, imm=0
    expected = (0x28 << 26) | (3 << 22) | (1 << 18) | (2 << 14)
    assert word == expected
    assert decode(word) == inst


def test_roundtrip_all_opcodes():
    """48条指令encode→decode往返, 未使用字段也保留(硬件don't-care)"""
    for op in Opcode:
        if op == Opcode.LOAD_IMM16:
            inst = Instruction(opcode=op, dst=2, imm16=0x1234)
            decoded = decode(encode(inst))
            assert decoded.opcode == op and decoded.dst == 2 and decoded.imm16 == 0x1234
        else:
            inst = Instruction(opcode=op, dst=2, src1=5, src2=7, imm=123)
            assert decode(encode(inst)) == inst, f"Roundtrip failed for {op.name}"


def test_encode_decode_l2_load_v():
    """L2_LOAD_V: L1[R[dst]*16] <- L2[(R[src1]+sext(imm))*16]"""
    inst = Instruction(opcode=Opcode.L2_LOAD_V, dst=3, src1=2, imm=64)
    word = encode(inst)
    decoded = decode(word)
    assert decoded == inst
    assert decoded.opcode == Opcode.L2_LOAD_V
    assert decoded.dst == 3
    assert decoded.src1 == 2
    assert decoded.imm == 64


def test_encode_decode_l2_store_v():
    """L2_STORE_V: L2[(R[src1]+sext(imm))*16] <- L1[R[src2]*16]; 支持负偏移"""
    inst = Instruction(opcode=Opcode.L2_STORE_V, src1=1, src2=4, imm=-8)
    word = encode(inst)
    decoded = decode(word)
    assert decoded == inst
    assert decoded.opcode == Opcode.L2_STORE_V
    assert decoded.src1 == 1
    assert decoded.src2 == 4
    assert sign_extend_14(decoded.imm) == -8


# === sign_extend_14 ===

def test_sign_extend_positive():
    assert sign_extend_14(42) == 42
    assert sign_extend_14(0x1FFF) == 8191

def test_sign_extend_negative():
    assert sign_extend_14(0x3FFF) == -1
    assert sign_extend_14(0x2000) == -8192


def test_encode_negative_imm():
    """Instruction自动归一化负imm"""
    inst = Instruction(opcode=Opcode.BRANCH, imm=-3)
    assert inst.imm == 0x3FFD  # 归一化为无符号
    word = encode(inst)
    decoded = decode(word)
    assert decoded == inst
    assert sign_extend_14(decoded.imm) == -3


def test_field_boundary():
    inst = Instruction(opcode=Opcode.CMP_R, dst=15, src1=15, src2=15, imm=0x3FFF)
    decoded = decode(encode(inst))
    assert decoded.dst == 15
    assert decoded.src1 == 15
    assert decoded.src2 == 15
    assert decoded.imm == 0x3FFF


def test_field_all_zero_non_nop():
    inst = Instruction(opcode=Opcode.ADD_R, dst=0, src1=0, src2=0, imm=0)
    assert decode(encode(inst)) == inst


# === INST_META ===

def test_all_opcodes_have_meta():
    for op in Opcode:
        assert op in INST_META, f"{op.name} missing from INST_META"


def test_meta_operand_format():
    assert INST_META[Opcode.NOP].operands == ()
    assert INST_META[Opcode.LOAD_IMM].operands == ("dst", "imm")
    assert INST_META[Opcode.LOAD_L1].operands == ("dst", "src1", "imm")
    assert INST_META[Opcode.STORE_L1].operands == ("src2", "src1", "imm")
    assert INST_META[Opcode.ADD_R].operands == ("dst", "src1", "src2")
    assert INST_META[Opcode.MAC_START].operands == ("src1", "src2", "imm")
    assert INST_META[Opcode.HALT].operands == ()
    assert INST_META[Opcode.VEC_OP].operands == ("dst", "src1", "src2", "imm")
    assert INST_META[Opcode.SEND_MSG].operands == ("src1", "src2", "imm")
    assert INST_META[Opcode.DMA_REQ_2D].operands == ("dst", "src1", "src2", "imm")


def test_meta_signed_imm():
    assert INST_META[Opcode.LOAD_IMM].signed_imm is True
    assert INST_META[Opcode.BRANCH].signed_imm is True
    assert INST_META[Opcode.BRANCH_IF].signed_imm is True
    assert INST_META[Opcode.MAC_CONFIG].signed_imm is False


# === 汇编器 ===

def test_assemble_nop():
    assert assemble_line("NOP") == 0x00000000


def test_assemble_load_imm():
    word = assemble_line("LOAD_IMM R1, 42")
    assert word == encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=42))


def test_assemble_add_r():
    word = assemble_line("ADD_R R3, R1, R2")
    assert word == encode(Instruction(Opcode.ADD_R, dst=3, src1=1, src2=2))


def test_assemble_mac_start():
    word = assemble_line("MAC_START R4, R5, 8")
    assert word == encode(Instruction(Opcode.MAC_START, src1=4, src2=5, imm=8))


def test_assemble_halt():
    assert assemble_line("HALT") == encode(Instruction(Opcode.HALT))


def test_assemble_branch_negative():
    word = assemble_line("BRANCH -3")
    decoded = decode(word)
    assert decoded.opcode == Opcode.BRANCH
    assert sign_extend_14(decoded.imm) == -3


def test_assemble_load_imm_negative():
    word = assemble_line("LOAD_IMM R1, -1")
    decoded = decode(word)
    assert decoded.opcode == Opcode.LOAD_IMM
    assert decoded.dst == 1
    assert sign_extend_14(decoded.imm) == -1


def test_assemble_multiline():
    program = """
    LOAD_IMM R1, 42
    LOAD_IMM R2, 10
    ADD_R R3, R1, R2
    HALT
    """
    words = assemble(program)
    assert len(words) == 4
    assert decode(words[0]).opcode == Opcode.LOAD_IMM
    assert decode(words[3]).opcode == Opcode.HALT


def test_assemble_ignores_comments_and_blanks():
    program = """
    ; 这是注释
    NOP
    # 这也是注释
    HALT
    """
    words = assemble(program)
    assert len(words) == 2


# === 反汇编器 ===

def test_disassemble_nop():
    assert disassemble(0x00000000) == "NOP"


def test_disassemble_load_imm():
    word = encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=42))
    assert disassemble(word) == "LOAD_IMM R1, 42"


def test_disassemble_add_r():
    word = encode(Instruction(Opcode.ADD_R, dst=3, src1=1, src2=2))
    assert disassemble(word) == "ADD_R R3, R1, R2"


def test_disassemble_halt():
    assert disassemble(encode(Instruction(Opcode.HALT))) == "HALT"


def test_disassemble_branch_negative():
    word = encode(Instruction(Opcode.BRANCH, imm=-3))
    assert disassemble(word) == "BRANCH -3"


def test_disassemble_load_imm_negative():
    word = encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=-1))
    assert disassemble(word) == "LOAD_IMM R1, -1"


# === 端到端往返 ===

def test_asm_disasm_roundtrip():
    """汇编→编码→反汇编→重新汇编, 往返一致"""
    cases = [
        "NOP",
        "LOAD_IMM R1, 42",
        "LOAD_IMM R1, -1",
        "LOAD_L1 R2, R1, 100",
        "STORE_L1 R3, R1, 50",
        "LOAD_L1_V R4, R1",
        "MOVE R5, R1",
        "L2_LOAD_V R3, R2, 64",
        "L2_STORE_V R4, R1, -8",
        "MAC_START R4, R5, 8",
        "MAC_CONFIG 19",
        "VEC_OP R6, R7, R8, 5",
        "LUT_EXEC R2, R1, 16",
        "REDUCE_OP R3, R1, 5",
        "PQ_PUSH R4",
        "PQ_POP R3",
        "PQ_RESET 4",
        "SET_ROUTE R1",
        "SET_LUT R2, 128",
        "SET_PREC 2",
        "CONFIG_MSG R1, 3",
        "MAC_SET_SCALE R5",
        "DMA_REQ R1, R2, 100",
        "DMA_REQ_2D R3, R1, R2, 64",
        "SWAP_BUFFER",
        "DMA_WAIT",
        "WAIT_DONE 15",
        "WAIT_MSG 3",
        "BARRIER 0",
        "SEND_MSG R1, R2, 7",
        "LOOP_START 32",
        "LOOP_END",
        "BRANCH_IF R1, -5",
        "BRANCH -3",
        "HALT",
        "ADD_R R3, R1, R2",
        "SUB_R R4, R2, R1",
        "MUL_R R5, R3, R4",
        "SHL_R R3, R1, 4",
        "SHR_R R3, R1, 2",
        "AND_R R3, R1, R2",
        "OR_R R3, R1, R2",
        "CMP_R R3, R1, R2, 1",
    ]
    for text in cases:
        word = assemble_line(text)
        result = disassemble(word)
        word2 = assemble_line(result)
        assert word == word2, f"Roundtrip failed: '{text}' -> '{result}'"


def test_full_35_encode_decode_roundtrip():
    """48条指令全覆盖encode→decode"""
    for op in Opcode:
        if op == Opcode.LOAD_IMM16:
            inst = Instruction(opcode=op, dst=2, imm16=0x5678)
            decoded = decode(encode(inst))
            assert decoded.opcode == op and decoded.dst == 2 and decoded.imm16 == 0x5678
        else:
            inst = Instruction(opcode=op, dst=2, src1=5, src2=7, imm=123)
            word = encode(inst)
            assert decode(word) == inst, f"Failed for {op.name}"


# === 新增4条指令编解码 ===

def test_encode_decode_load_l1_r():
    inst = Instruction(Opcode.LOAD_L1_R, dst=5, src1=3, src2=7)
    assert decode(encode(inst)) == inst

def test_encode_decode_store_l1_r():
    inst = Instruction(Opcode.STORE_L1_R, dst=5, src1=3, src2=7)
    assert decode(encode(inst)) == inst

def test_encode_decode_load_imm16():
    for val in [0, 0x7FFF, 0x8000, 0xFFFF, 42]:
        inst = Instruction(Opcode.LOAD_IMM16, dst=5, imm16=val)
        decoded = decode(encode(inst))
        assert decoded.opcode == Opcode.LOAD_IMM16
        assert decoded.dst == 5
        assert decoded.imm16 == val

def test_load_imm16_bit_layout():
    """验证 LOAD_IMM16 的 imm16 在 bit[21:6]"""
    inst = Instruction(Opcode.LOAD_IMM16, dst=0, imm16=0xABCD)
    word = encode(inst)
    # bit[21:6] = 0xABCD
    assert (word >> 6) & 0xFFFF == 0xABCD
    # bit[5:0] = 0 (reserved)
    assert word & 0x3F == 0

def test_encode_decode_overlay_load():
    inst = Instruction(Opcode.OVERLAY_LOAD, imm=3)
    assert decode(encode(inst)) == inst

def test_overlay_load_id_range():
    """overlay_id 0-7 都能正确往返"""
    for oid in range(8):
        inst = Instruction(Opcode.OVERLAY_LOAD, imm=oid)
        assert decode(encode(inst)) == inst

def test_roundtrip_all_48_opcodes():
    """48条指令(含4新指令)encode→decode往返一致"""
    for op in Opcode:
        if op == Opcode.LOAD_IMM16:
            # LOAD_IMM16 使用 imm16 而非标准字段
            inst = Instruction(opcode=op, dst=2, imm16=0x1234)
            decoded = decode(encode(inst))
            assert decoded.opcode == op
            assert decoded.dst == 2
            assert decoded.imm16 == 0x1234
        else:
            inst = Instruction(opcode=op, dst=2, src1=5, src2=7, imm=123)
            assert decode(encode(inst)) == inst, f"Roundtrip failed for {op.name}"

def test_asm_disasm_load_l1_r():
    text = "LOAD_L1_R R5, R3, R7"
    word = assemble_line(text)
    assert disassemble(word) == text

def test_asm_disasm_store_l1_r():
    text = "STORE_L1_R R5, R3, R7"
    word = assemble_line(text)
    assert disassemble(word) == text

def test_asm_disasm_load_imm16():
    text = "LOAD_IMM16 R5, 48059"  # 0xBBBB
    word = assemble_line(text)
    decoded = decode(word)
    assert decoded.opcode == Opcode.LOAD_IMM16
    assert decoded.dst == 5
    assert decoded.imm16 == 48059

def test_asm_disasm_overlay_load():
    text = "OVERLAY_LOAD 3"
    word = assemble_line(text)
    assert disassemble(word) == text


def test_encode_decode_push():
    inst = Instruction(Opcode.PUSH, dst=8)
    assert decode(encode(inst)) == inst

def test_encode_decode_pop():
    inst = Instruction(Opcode.POP, dst=8)
    assert decode(encode(inst)) == inst


# === 错误处理 ===

def test_decode_reserved_opcode():
    # 无效 opcode 不再抛异常, 而是返回带 RESERVED opcode 的指令
    # 使用 0x3E (未定义的 opcode, 0x06/0x07 已分配给 L2_LOAD_V/L2_STORE_V)
    inst = decode(0x3E << 26)
    assert inst.opcode == Opcode.RESERVED


def test_assemble_unknown_mnemonic():
    with pytest.raises(ValueError):
        assemble_line("FOOBAR R1, R2")


def test_assemble_wrong_operand_count():
    with pytest.raises(ValueError):
        assemble_line("LOAD_IMM R1")


def test_assemble_invalid_register():
    with pytest.raises(ValueError):
        assemble_line("LOAD_IMM R16, 42")


def test_assemble_imm_out_of_range():
    with pytest.raises(ValueError):
        assemble_line("LOAD_IMM R1, 99999")


# === T80: 随机编解码1000轮 ===

def test_random_encode_decode_1000rounds():
    """T80: 随机生成指令字段, encode→decode往返1000轮"""
    import random
    rng = random.Random(2026)
    all_opcodes = list(Opcode)

    for _ in range(1000):
        op = rng.choice(all_opcodes)
        dst = rng.randint(0, 15)
        src1 = rng.randint(0, 15)
        src2 = rng.randint(0, 15)
        imm = rng.randint(0, 0x3FFF)
        imm16 = rng.randint(0, 0xFFFF)

        if op == Opcode.LOAD_IMM16:
            inst = Instruction(opcode=op, dst=dst, imm16=imm16)
        else:
            inst = Instruction(opcode=op, dst=dst, src1=src1, src2=src2, imm=imm)
        word = encode(inst)
        decoded = decode(word)

        assert decoded == inst, (
            f"往返失败: {op.name} dst={dst} src1={src1} src2={src2} imm={imm} imm16={imm16}\n"
            f"  encoded=0x{word:08X}, decoded={decoded}"
        )

        # 验证编码后再编码一致
        assert encode(decoded) == word, (
            f"double encode不一致: {op.name}"
        )
