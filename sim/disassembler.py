"""PLLU-T1 反汇编器: 32-bit编码 → 助记符文本

See docs/hardware_spec.md §3.2 for instruction encoding.
"""
from sim.isa import decode, INST_META, sign_extend_14


def disassemble(word: int) -> str:
    """32-bit编码 → 助记符文本

    示例: disassemble(0x04400002A) → "LOAD_IMM R1, 42"
    """
    inst = decode(word)
    meta = INST_META[inst.opcode]

    if not meta.operands:
        return meta.mnemonic

    parts = []
    for field in meta.operands:
        if field == "dst":
            parts.append(f"R{inst.dst}")
        elif field == "src1":
            parts.append(f"R{inst.src1}")
        elif field == "src2":
            parts.append(f"R{inst.src2}")
        elif field == "imm16":
            parts.append(str(inst.imm16))
        elif field == "imm":
            if meta.signed_imm:
                parts.append(str(sign_extend_14(inst.imm)))
            else:
                parts.append(str(inst.imm))

    return meta.mnemonic + " " + ", ".join(parts)
