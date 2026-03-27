"""PlluLow IR → ISA 32-bit 机器码编码器

将 PlluLow MLIR IR 中的 op 提取并编码为 32-bit 指令字列表。
每个 pllu_low.* op 1:1 映射到一条 ISA 指令。

实现策略：
  基于正则文本解析 IR，而不是依赖 pllu_mlir_ext 属性 API。
  原因：get_i32_attr 按 op 名称返回第一个匹配项，无法区分多个同名 op。
  文本解析可以按行顺序逐条处理，准确提取每条指令的操作数。
"""

import re
from typing import Optional


# ============================================================
# op 名称 → Opcode 映射表
# ============================================================

def _build_op_map():
    """延迟导入 sim.isa，构造映射表"""
    # 这里做延迟导入，避免在 compiler 包安装时 sim 未在 sys.path 中
    from sim.isa import Opcode
    return {
        "pllu_low.nop":          Opcode.NOP,
        "pllu_low.load_imm":     Opcode.LOAD_IMM,
        "pllu_low.load_l1":      Opcode.LOAD_L1,
        "pllu_low.store_l1":     Opcode.STORE_L1,
        "pllu_low.load_l1_v":    Opcode.LOAD_L1_V,
        "pllu_low.move":         Opcode.MOVE,
        "pllu_low.l2_load_v":    Opcode.L2_LOAD_V,
        "pllu_low.l2_store_v":   Opcode.L2_STORE_V,
        "pllu_low.mac_start":    Opcode.MAC_START,
        "pllu_low.mac_config":   Opcode.MAC_CONFIG,
        "pllu_low.vec_op":       Opcode.VEC_OP,
        "pllu_low.lut_exec":     Opcode.LUT_EXEC,
        "pllu_low.reduce_op":    Opcode.REDUCE_OP,
        "pllu_low.pq_push":      Opcode.PQ_PUSH,
        "pllu_low.pq_pop":       Opcode.PQ_POP,
        "pllu_low.pq_reset":     Opcode.PQ_RESET,
        "pllu_low.set_route":    Opcode.SET_ROUTE,
        "pllu_low.set_lut":      Opcode.SET_LUT,
        "pllu_low.set_prec":     Opcode.SET_PREC,
        "pllu_low.config_msg":   Opcode.CONFIG_MSG,
        "pllu_low.mac_set_scale": Opcode.MAC_SET_SCALE,
        "pllu_low.dma_req":      Opcode.DMA_REQ,
        "pllu_low.dma_req_2d":   Opcode.DMA_REQ_2D,
        "pllu_low.swap_buffer":  Opcode.SWAP_BUFFER,
        "pllu_low.dma_wait":     Opcode.DMA_WAIT,
        "pllu_low.wait_done":    Opcode.WAIT_DONE,
        "pllu_low.wait_msg":     Opcode.WAIT_MSG,
        "pllu_low.barrier":      Opcode.BARRIER,
        "pllu_low.send_msg":     Opcode.SEND_MSG,
        "pllu_low.loop_start":   Opcode.LOOP_START,
        "pllu_low.loop_end":     Opcode.LOOP_END,
        "pllu_low.branch_if":    Opcode.BRANCH_IF,
        "pllu_low.branch":       Opcode.BRANCH,
        "pllu_low.halt":         Opcode.HALT,
        "pllu_low.call":         Opcode.CALL,
        "pllu_low.ret":          Opcode.RET,
        "pllu_low.add_r":        Opcode.ADD_R,
        "pllu_low.sub_r":        Opcode.SUB_R,
        "pllu_low.mul_r":        Opcode.MUL_R,
        "pllu_low.shl_r":        Opcode.SHL_R,
        "pllu_low.shr_r":        Opcode.SHR_R,
        "pllu_low.and_r":        Opcode.AND_R,
        "pllu_low.or_r":         Opcode.OR_R,
        "pllu_low.cmp_r":        Opcode.CMP_R,
        # 间接寻址 + 16-bit 立即数 + Overlay
        "pllu_low.load_l1_r":    Opcode.LOAD_L1_R,
        "pllu_low.store_l1_r":   Opcode.STORE_L1_R,
        "pllu_low.load_imm16":   Opcode.LOAD_IMM16,
        "pllu_low.overlay_load": Opcode.OVERLAY_LOAD,
        "pllu_low.push":         Opcode.PUSH,
        "pllu_low.pop":          Opcode.POP,
    }


# ============================================================
# 每种 op 使用的操作数字段（与 sim/isa.py INST_META 对应）
# 格式: op_name → (字段列表)
# 字段顺序与 IR 文本中参数顺序一致
# ============================================================

# 每个 op 的参数映射：列出 IR 文本中各位置参数映射到的指令字段
# 格式: op_name → list of field_name
# field_name 取 "dst" / "src1" / "src2" / "imm"
_OP_FIELDS = {
    # 无操作数
    "pllu_low.nop":          [],
    "pllu_low.swap_buffer":  [],
    "pllu_low.dma_wait":     [],
    "pllu_low.loop_end":     [],
    "pllu_low.halt":         [],
    "pllu_low.ret":          [],

    # 单操作数
    "pllu_low.load_imm":     ["dst", "imm"],
    "pllu_low.mac_config":   ["imm"],
    "pllu_low.pq_push":      ["src1"],
    "pllu_low.pq_pop":       ["dst"],
    "pllu_low.pq_reset":     ["imm"],
    "pllu_low.set_prec":     ["imm"],
    "pllu_low.wait_done":    ["imm"],
    "pllu_low.wait_msg":     ["imm"],
    "pllu_low.barrier":      ["imm"],
    "pllu_low.loop_start":   ["imm"],
    "pllu_low.branch":       ["imm"],
    "pllu_low.call":         ["imm"],

    # 双操作数
    "pllu_low.load_l1":      ["dst", "src1", "imm"],
    "pllu_low.store_l1":     ["src2", "src1", "imm"],
    "pllu_low.load_l1_v":    ["dst", "src1"],
    "pllu_low.move":         ["dst", "src1"],
    "pllu_low.l2_load_v":    ["dst", "src1", "imm"],
    "pllu_low.l2_store_v":   ["src2", "src1", "imm"],
    "pllu_low.mac_start":    ["src1", "src2", "imm"],
    "pllu_low.lut_exec":     ["dst", "src1", "imm"],
    "pllu_low.reduce_op":    ["dst", "src1", "imm"],
    "pllu_low.set_route":    ["src1"],
    "pllu_low.set_lut":      ["src1", "imm"],
    "pllu_low.config_msg":   ["src1", "imm"],
    "pllu_low.mac_set_scale": ["src1"],
    "pllu_low.dma_req":      ["src1", "src2", "imm"],
    "pllu_low.branch_if":    ["src1", "imm"],
    "pllu_low.send_msg":     ["src1", "src2", "imm"],
    "pllu_low.add_r":        ["dst", "src1", "src2"],
    "pllu_low.sub_r":        ["dst", "src1", "src2"],
    "pllu_low.mul_r":        ["dst", "src1", "src2"],
    "pllu_low.shl_r":        ["dst", "src1", "imm"],
    "pllu_low.shr_r":        ["dst", "src1", "imm"],
    "pllu_low.and_r":        ["dst", "src1", "src2"],
    "pllu_low.or_r":         ["dst", "src1", "src2"],
    "pllu_low.cmp_r":        ["dst", "src1", "src2", "imm"],

    # 4操作数
    "pllu_low.vec_op":       ["dst", "src1", "src2", "imm"],
    "pllu_low.dma_req_2d":   ["dst", "src1", "src2", "imm"],

    # 间接寻址 + 16-bit 立即数 + Overlay
    "pllu_low.load_l1_r":    ["dst", "src1", "src2"],
    "pllu_low.store_l1_r":   ["dst", "src1", "src2"],
    "pllu_low.load_imm16":   ["dst", "imm16"],
    "pllu_low.overlay_load": ["imm"],
    "pllu_low.push":         ["dst"],
    "pllu_low.pop":          ["dst"],
}


# ============================================================
# IR 文本解析工具
# ============================================================

def _extract_pllu_low_ops(ir_text: str) -> list[tuple[str, list[int]]]:
    """从 IR 文本中按行顺序提取所有 pllu_low.* op 及其参数

    返回：[(op_name, [arg0, arg1, ...]), ...]
    args 中只含整数（已过滤掉字符串属性，适用于所有 pllu_low op）

    支持格式：
      - 每 op 独占一行（MLIR 规范格式）
      - 多 op 写在一行（测试中常见）
    """
    results = []
    # 按行拆分，先展开单行多 op 的情况
    lines = []
    for raw_line in ir_text.splitlines():
        # 去掉行内注释
        line = re.sub(r'//.*$', '', raw_line).strip()
        if not line:
            continue
        # 将一行中连续的多个 pllu_low. op 拆分
        tokens = re.split(r'(?=pllu_low\.)', line)
        for tok in tokens:
            tok = tok.strip()
            if tok:
                lines.append(tok)

    for line in lines:
        # 匹配 pllu_low.<op_name> [可选参数]
        m = re.match(r'^(pllu_low\.\w+)\s*(.*?)\s*$', line)
        if not m:
            continue
        op_name = m.group(1)
        args_str = m.group(2).strip()

        # 提取操作数：逗号分隔的整数，忽略字符串
        args = []
        if args_str:
            for part in args_str.split(','):
                part = part.strip()
                # 只保留整数（可以是负数）
                try:
                    args.append(int(part))
                except ValueError:
                    # 跳过字符串属性（pllu_low op 通常没有，兼容性处理）
                    pass

        results.append((op_name, args))

    return results


def _build_instruction(op_name: str, args: list[int], op_map: dict):
    """根据 op_name 和参数列表构造 Instruction 对象

    Args:
        op_name: 形如 "pllu_low.load_imm"
        args:    IR 文本中的参数整数列表（顺序与 _OP_FIELDS 对应）
        op_map:  op_name → Opcode 映射

    Returns:
        sim.isa.Instruction 实例，或 None（op 不在映射表中）
    """
    from sim.isa import Instruction

    if op_name not in op_map:
        return None

    opcode = op_map[op_name]
    fields = _OP_FIELDS.get(op_name, [])

    # 将参数值填入对应字段（不足则用 0）
    kwargs = {"dst": 0, "src1": 0, "src2": 0, "imm": 0, "imm16": 0}
    for i, field_name in enumerate(fields):
        if i < len(args):
            kwargs[field_name] = args[i]

    return Instruction(opcode=opcode, **kwargs)


# ============================================================
# 主编码函数
# ============================================================

def encode_pllu_low_ir(low_ir: str) -> list[int]:
    """将 PlluLow IR 文本编码为 32-bit 机器码列表

    Args:
        low_ir: 包含 pllu_low.* ops 的 MLIR 文本

    Returns:
        list[int]：每条指令对应一个 32-bit 无符号整数

    实现流程：
      1. 可选：用 pllu_mlir_ext 规范化 IR（每 op 单独一行）
      2. 正则解析每行，提取 op_name 和整数参数
      3. 查映射表构造 sim.isa.Instruction
      4. 调用 sim.isa.encode 得到 32-bit 编码
    """
    from sim.isa import encode

    # step1: 构造 op 映射表（延迟导入）
    op_map = _build_op_map()

    # step2: 提取所有 pllu_low.* op 及参数
    ops = _extract_pllu_low_ops(low_ir)

    # step3: 逐条构造 Instruction 并编码
    words = []
    for op_name, args in ops:
        inst = _build_instruction(op_name, args, op_map)
        if inst is None:
            # 未知 op：发出警告但继续（使用 NOP 占位）
            from sim.isa import Instruction, Opcode
            inst = Instruction(opcode=Opcode.NOP)
        words.append(encode(inst))

    return words


# ============================================================
# Module 对象编码函数
# ============================================================

def encode_module(module) -> list[int]:
    """将 MLIR Module 中的 PlluLow ops 编码为 32-bit 机器码列表

    与 encode_pllu_low_ir（文本版）功能相同，但直接读取 MLIR Operation 属性，
    无需正则解析。每个 pllu_low.* op 读取 dst/src1/src2/imm 四个可选 i32 属性。

    Args:
        module: 包含 pllu_low.* ops 的 MLIR Module 对象

    Returns:
        list[int]：每条指令对应一个 32-bit 无符号整数
    """
    from sim.isa import Instruction, encode as isa_encode
    from mlir.ir import IntegerAttr

    op_map = _build_op_map()
    words = []

    for func_op in module.body.operations:
        for block in func_op.regions[0].blocks:
            for op in block.operations:
                op_name = str(op.name)
                if op_name not in op_map:
                    continue

                opcode = op_map[op_name]
                kwargs = {"dst": 0, "src1": 0, "src2": 0, "imm": 0, "imm16": 0}
                for field in ("dst", "src1", "src2", "imm", "imm16"):
                    try:
                        kwargs[field] = IntegerAttr(op.attributes[field]).value
                    except (KeyError, IndexError):
                        pass

                inst = Instruction(opcode=opcode, **kwargs)
                words.append(isa_encode(inst))

    return words
