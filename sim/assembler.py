"""PLLU-T1 汇编器: 助记符文本 → 32-bit编码

See docs/hardware_spec.md §3.2 for instruction encoding.
"""
from sim.isa import Opcode, Instruction, InstMeta, INST_META, encode, sign_extend_14

# 助记符 → (Opcode, InstMeta) 查找表
_MNEMONIC_MAP: dict[str, tuple[Opcode, InstMeta]] = {
    meta.mnemonic: (op, meta) for op, meta in INST_META.items()
}


def _parse_operand(token: str, field: str) -> int:
    """解析单个操作数token"""
    if field in ("dst", "src1", "src2"):
        # 寄存器: R0-R15
        token = token.upper()
        if not token.startswith("R"):
            raise ValueError(f"寄存器操作数必须以R开头: '{token}'")
        reg = int(token[1:])
        if not (0 <= reg <= 15):
            raise ValueError(f"寄存器号必须在0-15范围: '{token}'")
        return reg
    elif field == "imm16":
        # 16-bit无符号立即数
        val = int(token, 0)
        if val < 0 or val > 0xFFFF:
            raise ValueError(f"立即数超出16-bit范围: {val}")
        return val & 0xFFFF
    else:
        # 立即数: 支持十进制/十六进制/负数
        val = int(token, 0)
        # 范围检查: 有符号14-bit [-8192, 8191] 或无符号 [0, 16383]
        if val < -8192 or val > 16383:
            raise ValueError(f"立即数超出14-bit范围: {val}")
        return val & 0x3FFF


def assemble_line(text: str) -> int:
    """单行汇编: 助记符文本 → 32-bit编码

    示例: assemble_line("LOAD_IMM R1, 42") → 0x04400002A
    """
    text = text.strip()
    if not text:
        raise ValueError("空行")

    # 分割助记符和操作数
    parts = text.replace(",", " ").split()
    mnemonic = parts[0].upper()
    tokens = parts[1:]

    if mnemonic not in _MNEMONIC_MAP:
        raise ValueError(f"未知助记符: '{mnemonic}'")

    op, meta = _MNEMONIC_MAP[mnemonic]

    if len(tokens) != len(meta.operands):
        raise ValueError(
            f"{mnemonic} 需要 {len(meta.operands)} 个操作数, 实际 {len(tokens)} 个"
        )

    # 按INST_META中的operands顺序映射
    fields = {"dst": 0, "src1": 0, "src2": 0, "imm": 0, "imm16": 0}
    for token, field in zip(tokens, meta.operands):
        fields[field] = _parse_operand(token, field)

    return encode(Instruction(opcode=op, **fields))


def assemble(text: str) -> list[int]:
    """多行汇编: 跳过空行和注释(;或#开头)"""
    words = []
    for line in text.splitlines():
        line = line.strip()
        if not line or line.startswith(";") or line.startswith("#"):
            continue
        words.append(assemble_line(line))
    return words
