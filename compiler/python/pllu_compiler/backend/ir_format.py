"""PlluLow / PlluHigh IR 格式转换器

在简单文本格式（pllu_low.load_imm 3, 42 或 pllu_high.gemm 1, 64, 64, 2）
和 MLIR Module 之间双向转换。
用于 Pipeline shim 模式：旧 Pass 使用简单格式，新管线内部使用 Module。
"""

import re
from mlir.ir import Context, Module, IntegerAttr, StringAttr

from pllu_compiler.backend.isa_encoder import _OP_FIELDS


# ============================================================
# PlluHigh op 字段 schema（字段名 + 类型）
# 从 pllu/dialects/pllu_high.py 各 op 的 build() 签名提取
# 类型：_i32_attr → "i32", _str_attr → "str", _f32_attr → "f32"
# ============================================================

_HIGH_OP_FIELDS = {
    # 计算密集类
    "pllu_high.gemm": [
        ("m", "i32"), ("k", "i32"), ("n", "i32"), ("precision", "i32"),
        ("m_symbolic", "i32"), ("k_symbolic", "i32"),
        ("dma_direction", "i32"), ("dma_base_sel", "i32"),
    ],
    "pllu_high.attention": [
        ("num_heads", "i32"), ("num_kv_heads", "i32"),
        ("head_dim", "i32"), ("max_seq_len", "i32"), ("mode", "str"),
    ],
    "pllu_high.ffn": [
        ("ffn_dim", "i32"), ("activation", "str"), ("has_gate", "i32"),
    ],
    "pllu_high.moe_ffn": [
        ("num_experts", "i32"), ("top_k", "i32"),
        ("ffn_dim", "i32"), ("activation", "str"),
    ],
    # 归一化类
    "pllu_high.layer_norm": [
        ("hidden_dim", "i32"), ("eps", "f32"),
        ("num_pllus", "i32"), ("l2_temp_base", "i32"),
    ],
    "pllu_high.rms_norm": [
        ("hidden_dim", "i32"), ("eps", "f32"),
        ("num_pllus", "i32"), ("l2_temp_base", "i32"),
    ],
    # 激活类
    "pllu_high.softmax": [("length_symbolic", "i32")],
    "pllu_high.activation": [("func_name", "str")],
    # 逐元素类
    "pllu_high.elementwise": [("op", "str")],
    "pllu_high.bias_add": [("bias_dim", "i32"), ("num_pllus", "i32")],
    "pllu_high.rope": [("head_dim", "i32"), ("rope_dim", "i32")],
    # 归约类
    "pllu_high.reduce": [("op", "str"), ("length", "i32")],
    "pllu_high.topk": [("k", "i32")],
    # 数据移动类
    "pllu_high.dma_load": [("base_sel", "i32"), ("direction", "i32")],
    "pllu_high.dma_store": [("base_sel", "i32"), ("direction", "i32")],
    "pllu_high.all_gather": [("num_pllus", "i32"), ("l2_temp_base", "i32")],
    "pllu_high.dma_store_result": [
        ("src_addr", "i32"), ("dst_offset", "i32"),
        ("size", "i32"), ("base_sel", "i32"), ("kv_store", "i32"),
    ],
    "pllu_high.input_load": [("l2_offset", "i32"), ("size", "i32"), ("kv_read", "i32")],
    "pllu_high.swap_buffer": [],
    # 控制类
    "pllu_high.barrier": [("mask", "i32")],
    "pllu_high.layer_loop": [("num_layers", "i32")],
    "pllu_high.cond_branch": [("condition", "str")],
    "pllu_high.quantize": [("quant_type", "str"), ("scale_type", "str")],
    # 特殊：halt / nop 可能出现在测试中
    "pllu_high.halt": [],
    "pllu_high.nop": [],
}


def _split_high_args(args_str):
    """分割 PlluHigh 参数，正确处理引号内的逗号

    例：'11008, "silu", 1' → ['11008', '"silu"', '1']
    """
    args = []
    current = ""
    in_quotes = False
    for ch in args_str:
        if ch == '"':
            in_quotes = not in_quotes
            current += ch
        elif ch == ',' and not in_quotes:
            args.append(current.strip())
            current = ""
        else:
            current += ch
    if current.strip():
        args.append(current.strip())
    return args


def _format_high_op(op_name, args_str):
    """将 PlluHigh op 名和参数转为通用汇编格式片段

    返回: '"pllu_high.gemm"() {m = 1 : i32, ...} : () -> ()'
    """
    fields = _HIGH_OP_FIELDS.get(op_name, [])
    raw_args = _split_high_args(args_str) if args_str else []

    attrs = []
    for i, (field_name, field_type) in enumerate(fields):
        if i >= len(raw_args):
            break
        raw_val = raw_args[i].strip()
        if field_type == "i32":
            attrs.append(f'{field_name} = {int(raw_val)} : i32')
        elif field_type == "str":
            val = raw_val.strip('"').strip("'")
            attrs.append(f'{field_name} = "{val}"')
        elif field_type == "f32":
            attrs.append(f'{field_name} = {float(raw_val):.6e} : f32')

    attr_str = f' {{{", ".join(attrs)}}}' if attrs else ''
    return f'"{op_name}"(){attr_str} : () -> ()'


def _simple_high_line_to_generic(line):
    """将单行中所有 PlluHigh op 转为通用汇编格式

    支持两种情况：
    1. 独立行：'pllu_high.gemm 1, 64, 64, 2' → 直接转换
    2. 嵌入行：'func.func @t() { pllu_high.swap_buffer return }' → 替换内嵌的 op

    非 pllu_high 行原样返回。
    """
    code_part = re.sub(r'//.*$', '', line).rstrip()
    if not code_part.strip():
        return code_part

    if 'pllu_high.' not in code_part:
        return code_part

    # 独立行：整行就是一个 pllu_high op（可能有缩进）
    # 但不能是嵌入行（含 return 或 } 在 args 中）
    m = re.match(r'^(\s*)(pllu_high\.\w+)\s*(.*?)\s*$', code_part)
    if m:
        indent, op_name, args_str = m.group(1), m.group(2), m.group(3)
        # 如果 args 部分包含 return 或 }，说明是嵌入行格式
        if 'return' not in args_str and '}' not in args_str:
            return f'{indent}{_format_high_op(op_name, args_str)}'

    # 嵌入行：找出所有 pllu_high.XXX 的位置，逐个替换
    # 策略：找到所有 pllu_high. 的起始位置，提取每个 op 及其参数
    op_positions = [m.start() for m in re.finditer(r'pllu_high\.\w+', code_part)]
    if not op_positions:
        return code_part

    # 确定每个 op 的范围：从当前 op 开始到下一个 op 开始前（或 return 或 } 处）
    fragments = []
    last_end = 0
    for idx, pos in enumerate(op_positions):
        # 添加 op 前的非 pllu_high 文本（保留空格）
        between = code_part[last_end:pos]
        if not between and fragments:
            between = ' '  # 确保连续 op 之间有空格
        fragments.append(between)

        # 提取 op 名称
        op_m = re.match(r'(pllu_high\.\w+)', code_part[pos:])
        op_name = op_m.group(1)
        args_start = pos + len(op_name)

        # 确定参数结束位置
        if idx + 1 < len(op_positions):
            args_end = op_positions[idx + 1]
        else:
            # 最后一个 op：参数到 return / } / 行尾
            rest = code_part[args_start:]
            # 找 return 或 } 的位置
            end_m = re.search(r'\s+return\b|\s*}', rest)
            args_end = args_start + end_m.start() if end_m else len(code_part)

        args_str = code_part[args_start:args_end].strip().rstrip(',').strip()
        fragments.append(_format_high_op(op_name, args_str))
        last_end = args_end

    # 添加剩余文本（return } 等）
    remaining = code_part[last_end:]
    if remaining and not remaining[0].isspace() and fragments:
        fragments.append(' ')
    fragments.append(remaining)
    return ''.join(fragments)


def simple_high_ir_to_module(ctx, ir_text):
    """将 PlluHigh 简单格式 IR 文本转为 MLIR Module

    将每行 'pllu_high.<op> arg1, arg2, ...' 转为通用汇编格式
    '"pllu_high.<op>"() {field1 = val1 : i32, ...} : () -> ()'
    然后用 Module.parse 解析。

    Args:
        ctx: MLIR Context（需 allow_unregistered_dialects = True）
        ir_text: PlluHigh 简单格式 IR 文本

    Returns:
        MLIR Module 对象
    """
    lines = ir_text.splitlines()
    output = []
    for line in lines:
        converted = _simple_high_line_to_generic(line)
        output.append(converted)
    generic_ir = "\n".join(output)
    with ctx:
        return Module.parse(generic_ir, ctx)


def simple_ir_to_module(ctx, ir_text):
    """将简单格式 IR 文本转为 MLIR Module

    将每行 'pllu_low.<op> arg1, arg2, ...' 转为通用汇编格式
    '"pllu_low.<op>"() {field1 = val1 : i32, ...} : () -> ()'
    然后用 Module.parse 解析。

    支持单行多 op 格式（如 'pllu_low.nop pllu_low.halt return'），
    通过在 pllu_low. 边界处拆分为独立行。

    Args:
        ctx: MLIR Context（需 allow_unregistered_dialects = True）
        ir_text: 简单格式 IR 文本

    Returns:
        MLIR Module 对象
    """
    lines = ir_text.splitlines()
    output = []
    for line in lines:
        # 拆分单行多 op（如 "{ pllu_low.nop pllu_low.halt return }"）
        expanded = _expand_inline_ops(line)
        for sub_line in expanded:
            converted = _simple_line_to_generic(sub_line)
            output.append(converted)
    generic_ir = "\n".join(output)
    with ctx:
        return Module.parse(generic_ir, ctx)


def module_to_simple_ir(module):
    """将 MLIR Module 转为简单格式 IR 文本

    遍历 Module 中的 func ops，对每个 pllu_low.* op 按 _OP_FIELDS
    定义的字段顺序输出位置参数。

    Args:
        module: MLIR Module 对象

    Returns:
        简单格式 IR 文本字符串
    """
    lines = []
    for func_op in module.body.operations:
        func_name = StringAttr(func_op.attributes["sym_name"]).value
        lines.append(f"func.func @{func_name}() {{")
        for op in func_op.regions[0].blocks[0].operations:
            op_name = str(op.name)
            if op_name.startswith("pllu_low."):
                fields = _OP_FIELDS.get(op_name, [])
                args = []
                for field in fields:
                    try:
                        args.append(IntegerAttr(op.attributes[field]).value)
                    except (KeyError, IndexError):
                        args.append(0)
                if args:
                    lines.append(f"    {op_name} {', '.join(str(a) for a in args)}")
                else:
                    lines.append(f"    {op_name}")
            elif op_name == "func.return":
                lines.append("    return")
        lines.append("}")
    return "\n".join(lines)


def module_to_simple_high_ir(module) -> str:
    """将包含 PlluHigh ops 的 MLIR Module 转为简单格式文本。

    遍历 Module 中第一个 func.func 内的 PlluHigh ops，
    按 _HIGH_OP_FIELDS 定义的字段顺序输出位置参数。
    与 simple_high_ir_to_module() 构成双向转换对。

    Args:
        module: MLIR Module 对象（含 PlluHigh ops）

    Returns:
        简单格式 IR 文本字符串（每行一个 op）
    """
    lines = []
    func_op = None
    for op in module.body.operations:
        if op.operation.name == "func.func":
            func_op = op
            break
    if func_op is None:
        return ""

    block = func_op.regions[0].blocks[0]
    for op in block.operations:
        op_name = str(op.name)
        if op_name == "func.return":
            continue
        if op_name not in _HIGH_OP_FIELDS:
            lines.append(f"# unknown: {op_name}")
            continue

        fields = _HIGH_OP_FIELDS[op_name]
        parts = []
        for fname, ftype in fields:
            try:
                attr = op.attributes[fname]
            except KeyError:
                break  # 后续可选字段不存在，停止输出
            if ftype == "i32":
                # 格式如 "256 : i32"，取冒号前的值
                parts.append(str(int(str(attr).split(":")[0].strip())))
            elif ftype == "f32":
                # 格式如 "9.99999974E-6 : f32"，取冒号前的值（保留 MLIR 表示）
                parts.append(str(attr).split(":")[0].strip())
            elif ftype == "str":
                # StringAttr 格式如 '"silu"'，取不带引号的字符串值
                parts.append(StringAttr(attr).value)
            else:
                parts.append(str(attr))
        lines.append(f"{op_name} {', '.join(parts)}" if parts else op_name)

    return "\n".join(lines)


def _expand_inline_ops(line):
    """将包含多个 pllu_low op 的单行拆分为多行

    处理格式如: 'func.func @test() { pllu_low.nop pllu_low.halt return }'
    拆分为:
      'func.func @test() {'
      '    pllu_low.nop'
      '    pllu_low.halt'
      '    return'
      '}'

    若行中不含多个 pllu_low op 则直接返回原行。
    """
    # 去掉注释
    code_part = re.sub(r'//.*$', '', line).rstrip()
    stripped = code_part.strip()

    # 检测是否包含多个 pllu_low. 且在同一行内（有 { 或 return 等结构特征）
    pllu_count = len(re.findall(r'pllu_low\.', stripped))
    if pllu_count <= 1 and 'pllu_low.' not in stripped:
        return [line]

    # 处理 "func.func @name() { pllu_low.a pllu_low.b return }" 格式
    # 按 { 和 } 以及 pllu_low. 边界拆分
    func_m = re.match(r'^(.*?func\.func\s+@\w+\s*\(\s*\)\s*\{)\s*(.*?)\s*(\})\s*$', stripped)
    if func_m:
        header = func_m.group(1)
        body = func_m.group(2)
        footer = func_m.group(3)

        result = [header]
        # 拆分 body 中的 ops
        tokens = re.split(r'(?=pllu_low\.)', body)
        for tok in tokens:
            tok = tok.strip()
            if not tok:
                continue
            if tok == 'return':
                result.append('    return')
            elif tok.endswith('return'):
                # "pllu_low.halt return" 格式
                parts = tok.rsplit('return', 1)
                op_part = parts[0].strip()
                if op_part:
                    result.append(f'    {op_part}')
                result.append('    return')
            else:
                result.append(f'    {tok}')
        # 如果 body 中包含 "return" 但不在最后一个 token
        if 'return' not in body:
            result.append('    return')
        result.append(footer)
        return result

    # 如果不匹配 func 格式但有多个 pllu_low ops，按边界拆分
    if pllu_count > 1:
        indent_m = re.match(r'^(\s*)', line)
        indent = indent_m.group(1) if indent_m else '    '
        tokens = re.split(r'(?=pllu_low\.)', stripped)
        result = []
        for tok in tokens:
            tok = tok.strip()
            if tok:
                result.append(f'{indent}{tok}')
        return result if result else [line]

    return [line]


def _simple_line_to_generic(line):
    """将单行简单格式转为通用汇编格式

    'pllu_low.load_imm 3, 42' → '"pllu_low.load_imm"() {dst = 3 : i32, imm = 42 : i32} : () -> ()'
    非 pllu_low 行原样返回。
    """
    # 去掉行内注释
    code_part = re.sub(r'//.*$', '', line).rstrip()
    if not code_part.strip():
        return code_part

    m = re.match(r'^(\s*)(pllu_low\.\w+)\s*(.*?)\s*$', code_part)
    if not m:
        return code_part

    indent = m.group(1)
    op_name = m.group(2)
    args_str = m.group(3)

    fields = _OP_FIELDS.get(op_name, [])

    # 提取整数参数
    args = []
    if args_str:
        for part in args_str.split(','):
            part = part.strip()
            if part:
                try:
                    args.append(int(part))
                except ValueError:
                    pass

    # 构造属性字典
    attrs = []
    for i, field_name in enumerate(fields):
        val = args[i] if i < len(args) else 0
        attrs.append(f"{field_name} = {val} : i32")

    attr_str = ""
    if attrs:
        attr_str = f" {{{', '.join(attrs)}}}"

    return f'{indent}"{op_name}"(){attr_str} : () -> ()'
