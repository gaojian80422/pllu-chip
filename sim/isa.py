"""PLLU-T1 ISA定义: opcode枚举, 指令元信息, 编解码

See docs/hardware_spec.md §3.1-3.4 for specification.
"""
import enum
import dataclasses


class Opcode(enum.IntEnum):
    """44条PLLU指令opcode, 值与hardware_spec.md §3.2一致"""
    # 数据移动 (0x00-0x07)
    NOP = 0x00
    LOAD_IMM = 0x01
    LOAD_L1 = 0x02
    STORE_L1 = 0x03
    LOAD_L1_V = 0x04
    MOVE = 0x05
    L2_LOAD_V = 0x06   # L1[R[dst]*16] <- L2[(R[src1]+sext(imm))*16]
    L2_STORE_V = 0x07  # L2[(R[src1]+sext(imm))*16] <- L1[R[src2]*16]
    # 计算触发 (0x08-0x0F)
    MAC_START = 0x08
    MAC_CONFIG = 0x09
    VEC_OP = 0x0A
    LUT_EXEC = 0x0B
    REDUCE_OP = 0x0C
    PQ_PUSH = 0x0D
    PQ_POP = 0x0E
    PQ_RESET = 0x0F
    # 配置 (0x10-0x14)
    SET_ROUTE = 0x10
    SET_LUT = 0x11
    SET_PREC = 0x12
    CONFIG_MSG = 0x13
    MAC_SET_SCALE = 0x14
    # 间接寻址 + 16-bit立即数 (0x15-0x17)
    LOAD_L1_R = 0x15     # R[dst] = L1[(R[src1]+R[src2])*2] 寄存器间接读
    STORE_L1_R = 0x16    # L1[(R[src1]+R[src2])*2] = R[dst] 寄存器间接写
    LOAD_IMM16 = 0x17    # R[dst] = imm16 完整16-bit立即数加载
    # DMA (0x18-0x1B)
    DMA_REQ = 0x18
    DMA_REQ_2D = 0x19
    SWAP_BUFFER = 0x1A
    DMA_WAIT = 0x1B
    # 同步 (0x1C-0x1F)
    WAIT_DONE = 0x1C
    WAIT_MSG = 0x1D
    BARRIER = 0x1E
    SEND_MSG = 0x1F
    # 控制流 (0x20-0x24)
    LOOP_START = 0x20
    LOOP_END = 0x21
    BRANCH_IF = 0x22
    BRANCH = 0x23
    HALT = 0x24
    # 子程序 + 栈 (0x25-0x27)
    CALL = 0x25
    RET = 0x26
    PUSH = 0x27      # L1[SP*2] = R[dst]; SP++
    # 寄存器算术 (0x28-0x2F)
    ADD_R = 0x28
    SUB_R = 0x29
    MUL_R = 0x2A
    SHL_R = 0x2B
    SHR_R = 0x2C
    AND_R = 0x2D
    OR_R = 0x2E
    CMP_R = 0x2F
    # Overlay + 栈 (0x30-0x31)
    OVERLAY_LOAD = 0x30  # L2→IRAM 代码段加载
    POP = 0x31           # SP--; R[dst] = L1[SP*2]
    # 哨兵值(非真实指令)
    RESERVED = 0x3F  # decode() 遇到无效 opcode 时返回此值


@dataclasses.dataclass(frozen=True)
class Instruction:
    """32-bit PLLU指令, 字段存储原始无符号值"""
    opcode: Opcode
    dst: int = 0     # 4-bit [25:22]
    src1: int = 0    # 4-bit [21:18]
    src2: int = 0    # 4-bit [17:14]
    imm: int = 0     # 14-bit [13:0], 归一化为无符号
    imm16: int = 0   # 16-bit [21:6], 仅 LOAD_IMM16 使用

    def __post_init__(self):
        # 归一化imm为无符号14-bit, 允许传入负数
        object.__setattr__(self, 'imm', self.imm & 0x3FFF)
        object.__setattr__(self, 'imm16', self.imm16 & 0xFFFF)


def encode(inst: Instruction) -> int:
    """Instruction → 32-bit uint"""
    if not (0 <= inst.dst <= 15 and 0 <= inst.src1 <= 15 and 0 <= inst.src2 <= 15):
        raise ValueError(f"寄存器号必须在0-15范围: dst={inst.dst}, src1={inst.src1}, src2={inst.src2}")
    if inst.opcode == Opcode.LOAD_IMM16:
        # 特殊编码: imm16 在 bit[21:6]
        return ((inst.opcode & 0x3F) << 26 |
                (inst.dst & 0xF) << 22 |
                (inst.imm16 & 0xFFFF) << 6)
    return ((inst.opcode & 0x3F) << 26 |
            (inst.dst & 0xF) << 22 |
            (inst.src1 & 0xF) << 18 |
            (inst.src2 & 0xF) << 14 |
            (inst.imm & 0x3FFF))


_decode_cache: dict[int, Instruction] = {}


def decode(word: int) -> Instruction:
    """32-bit uint → Instruction (带缓存, 同一 word 只解码一次)"""
    cached = _decode_cache.get(word)
    if cached is not None:
        return cached
    raw_opcode = (word >> 26) & 0x3F
    try:
        opcode = Opcode(raw_opcode)
    except ValueError:
        opcode = Opcode.RESERVED
    if opcode == Opcode.LOAD_IMM16:
        # 特殊解码: imm16 在 bit[21:6]
        inst = Instruction(
            opcode=opcode,
            dst=(word >> 22) & 0xF,
            imm16=(word >> 6) & 0xFFFF,
        )
    else:
        inst = Instruction(
            opcode=opcode,
            dst=(word >> 22) & 0xF,
            src1=(word >> 18) & 0xF,
            src2=(word >> 14) & 0xF,
            imm=word & 0x3FFF,
        )
    _decode_cache[word] = inst
    return inst


def sign_extend_14(val: int) -> int:
    """14-bit值符号扩展为Python int"""
    val &= 0x3FFF
    return val - 0x4000 if val & 0x2000 else val


# --- 指令元信息 ---

@dataclasses.dataclass(frozen=True)
class InstMeta:
    mnemonic: str
    operands: tuple  # 使用的字段子集, 决定汇编/反汇编的操作数格式
    signed_imm: bool = False  # imm字段是否为有符号(反汇编时符号扩展显示)

INST_META: dict = {
    # 数据移动
    Opcode.NOP:           InstMeta("NOP", ()),
    Opcode.LOAD_IMM:      InstMeta("LOAD_IMM", ("dst", "imm"), signed_imm=True),
    Opcode.LOAD_L1:       InstMeta("LOAD_L1", ("dst", "src1", "imm")),
    Opcode.STORE_L1:      InstMeta("STORE_L1", ("src2", "src1", "imm")),
    Opcode.LOAD_L1_V:     InstMeta("LOAD_L1_V", ("dst", "src1")),
    Opcode.MOVE:          InstMeta("MOVE", ("dst", "src1")),
    Opcode.L2_LOAD_V:     InstMeta("L2_LOAD_V", ("dst", "src1", "imm"), signed_imm=True),
    Opcode.L2_STORE_V:    InstMeta("L2_STORE_V", ("src2", "src1", "imm"), signed_imm=True),
    # 计算触发
    Opcode.MAC_START:     InstMeta("MAC_START", ("src1", "src2", "imm")),
    Opcode.MAC_CONFIG:    InstMeta("MAC_CONFIG", ("imm",)),
    Opcode.VEC_OP:        InstMeta("VEC_OP", ("dst", "src1", "src2", "imm")),
    Opcode.LUT_EXEC:      InstMeta("LUT_EXEC", ("dst", "src1", "imm")),
    Opcode.REDUCE_OP:     InstMeta("REDUCE_OP", ("dst", "src1", "imm")),
    Opcode.PQ_PUSH:       InstMeta("PQ_PUSH", ("src1",)),
    Opcode.PQ_POP:        InstMeta("PQ_POP", ("dst",)),
    Opcode.PQ_RESET:      InstMeta("PQ_RESET", ("imm",)),
    # 配置
    Opcode.SET_ROUTE:     InstMeta("SET_ROUTE", ("src1",)),
    Opcode.SET_LUT:       InstMeta("SET_LUT", ("src1", "imm")),
    Opcode.SET_PREC:      InstMeta("SET_PREC", ("imm",)),
    Opcode.CONFIG_MSG:    InstMeta("CONFIG_MSG", ("src1", "imm")),
    Opcode.MAC_SET_SCALE: InstMeta("MAC_SET_SCALE", ("src1",)),
    # 间接寻址 + 16-bit立即数
    Opcode.LOAD_L1_R:    InstMeta("LOAD_L1_R", ("dst", "src1", "src2")),
    Opcode.STORE_L1_R:   InstMeta("STORE_L1_R", ("dst", "src1", "src2")),
    Opcode.LOAD_IMM16:   InstMeta("LOAD_IMM16", ("dst", "imm16")),
    # DMA
    Opcode.DMA_REQ:       InstMeta("DMA_REQ", ("src1", "src2", "imm")),
    Opcode.DMA_REQ_2D:    InstMeta("DMA_REQ_2D", ("dst", "src1", "src2", "imm")),
    Opcode.SWAP_BUFFER:   InstMeta("SWAP_BUFFER", ()),
    Opcode.DMA_WAIT:      InstMeta("DMA_WAIT", ()),
    # 同步
    Opcode.WAIT_DONE:     InstMeta("WAIT_DONE", ("imm",)),
    Opcode.WAIT_MSG:      InstMeta("WAIT_MSG", ("imm",)),
    Opcode.BARRIER:       InstMeta("BARRIER", ("imm",)),
    Opcode.SEND_MSG:      InstMeta("SEND_MSG", ("src1", "src2", "imm")),
    # 控制流
    Opcode.LOOP_START:    InstMeta("LOOP_START", ("imm",)),
    Opcode.LOOP_END:      InstMeta("LOOP_END", ()),
    Opcode.BRANCH_IF:     InstMeta("BRANCH_IF", ("src1", "imm"), signed_imm=True),
    Opcode.BRANCH:        InstMeta("BRANCH", ("imm",), signed_imm=True),
    Opcode.HALT:          InstMeta("HALT", ()),
    # 子程序
    Opcode.CALL:          InstMeta("CALL", ("imm",)),
    Opcode.RET:           InstMeta("RET", ()),
    Opcode.PUSH:          InstMeta("PUSH", ("dst",)),
    # 寄存器算术
    Opcode.ADD_R:         InstMeta("ADD_R", ("dst", "src1", "src2")),
    Opcode.SUB_R:         InstMeta("SUB_R", ("dst", "src1", "src2")),
    Opcode.MUL_R:         InstMeta("MUL_R", ("dst", "src1", "src2")),
    Opcode.SHL_R:         InstMeta("SHL_R", ("dst", "src1", "imm")),
    Opcode.SHR_R:         InstMeta("SHR_R", ("dst", "src1", "imm")),
    Opcode.AND_R:         InstMeta("AND_R", ("dst", "src1", "src2")),
    Opcode.OR_R:          InstMeta("OR_R", ("dst", "src1", "src2")),
    Opcode.CMP_R:         InstMeta("CMP_R", ("dst", "src1", "src2", "imm")),
    # Overlay
    Opcode.OVERLAY_LOAD:  InstMeta("OVERLAY_LOAD", ("imm",)),
    Opcode.POP:           InstMeta("POP", ("dst",)),
    Opcode.RESERVED:      InstMeta("RESERVED", ()),
}
