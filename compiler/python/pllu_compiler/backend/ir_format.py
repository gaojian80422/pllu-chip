"""PlluLow IR 格式转换器

在简单文本格式（pllu_low.load_imm 3, 42）和 MLIR Module 之间双向转换。
用于 Pipeline shim 模式：旧 Pass 使用简单格式，新管线内部使用 Module。
"""

import re
from mlir.ir import Context, Module, IntegerAttr, StringAttr

from pllu_compiler.backend.isa_encoder import _OP_FIELDS


def simple_ir_to_module(ctx, ir_text):
    """将简单格式 IR 文本转为 MLIR Module

    将每行 'pllu_low.<op> arg1, arg2, ...' 转为通用汇编格式
    '"pllu_low.<op>"() {field1 = val1 : i32, ...} : () -> ()'
    然后用 Module.parse 解析。

    Args:
        ctx: MLIR Context（需 allow_unregistered_dialects = True）
        ir_text: 简单格式 IR 文本

    Returns:
        MLIR Module 对象
    """
    lines = ir_text.splitlines()
    output = []
    for line in lines:
        converted = _simple_line_to_generic(line)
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
