"""完整编译管线: PlluHigh IR → .pllu 文件

15 Pass 管线:
  PlluHigh IR
  → 算子融合（OperatorFusionPass）
  → Prefill/Decode 特化（PrefillDecodeSpecPass）
  → lowering（PlluHigh → PlluLow）
  → Peephole 优化（冗余消除）          ← shim
  → 指令调度（延迟槽 + stall 规避）    ← shim
  → 寄存器分配分析                     ← shim
  → 静态验证（7 项检查 + 5 项警告）
  → ISA 编码（Module → 32-bit 机器码）
  → .pllu 文件输出
"""

from pathlib import Path

from mlir.ir import Context
from pllu import register_pllu_dialects
from pllu_compiler.passes.operator_fusion import fuse_operators
from pllu_compiler.passes.prefill_decode import specialize_prefill_decode
from pllu_compiler.passes.lowering import lower_high_to_low
from pllu_compiler.passes.peephole import peephole_optimize
from pllu_compiler.passes.inst_scheduling import schedule_instructions
from pllu_compiler.passes.regalloc import allocate_registers
from pllu_compiler.passes.static_verify import verify_pllu_low_ir
from pllu_compiler.backend.isa_encoder import encode_module
from pllu_compiler.backend.ir_format import simple_ir_to_module, module_to_simple_ir
from pllu_compiler.common.model import CompilerModel, CompilerHeader, CompilerProgram
from pllu_compiler.backend.pllu_writer import PlluWriter


# ============================================================
# Shim 辅助函数
# ============================================================

def _make_ctx():
    """创建允许未注册 dialect 的 MLIR Context"""
    ctx = Context()
    register_pllu_dialects(ctx)
    return ctx


def _shim_pass(pass_fn, module, ctx):
    """将 str→str 旧 Pass 包装为 Module→Module

    Module → simple text → pass_fn → simple text → Module
    """
    ir_text = module_to_simple_ir(module)
    result_text = pass_fn(ir_text)
    return simple_ir_to_module(ctx, result_text)


def _shim_pass_with_report(pass_fn, module, ctx):
    """将 str→(str, Report) 旧 Pass 包装为 Module→(Module, Report)"""
    ir_text = module_to_simple_ir(module)
    result_text, report = pass_fn(ir_text)
    return simple_ir_to_module(ctx, result_text), report


# ============================================================
# 编译管线入口
# ============================================================

def compile_high_ir_to_pllu(
    high_ir: str,
    output_path: Path,
    model_name: str = "compiled",
    quant_type: int = 2,
    prefill_decode_mode: str = "decode",
) -> CompilerModel:
    """PlluHigh IR → 融合 → 特化 → lower → encode → .pllu

    Args:
        high_ir:              包含 pllu_high.* ops 的 MLIR 文本
        output_path:          输出 .pllu 文件路径
        model_name:           写入 header 的模型名称
        quant_type:           量化类型（0=W4A4, 1=W4A8, 2=FP16）
        prefill_decode_mode:  特化模式（"decode"/"prefill"/"both"），默认 "decode"
                              "both" 时编译 decode 变体（prefill 需单独调用）

    Returns:
        写出的 CompilerModel（包含编码后的指令列表）
    """
    output_path = Path(output_path)

    # --- PlluHigh 文本 Pass（保持不变）---
    fused_ir = fuse_operators(high_ir)
    mode = prefill_decode_mode if prefill_decode_mode in ("decode", "prefill") else "decode"
    variants = specialize_prefill_decode(fused_ir, mode=mode)
    specialized_ir = variants.get(mode, fused_ir)
    low_ir = lower_high_to_low(specialized_ir)

    # --- PlluLow Module 流转（shim 模式）---
    ctx = _make_ctx()
    module = simple_ir_to_module(ctx, low_ir)

    module = _shim_pass(peephole_optimize, module, ctx)
    module, _sched_report = _shim_pass_with_report(schedule_instructions, module, ctx)
    module, _reg_report = _shim_pass_with_report(allocate_registers, module, ctx)

    # 验证（只读分析，不修改 Module，直接用文本版）
    verify_ir = module_to_simple_ir(module)
    verify_result = verify_pllu_low_ir(verify_ir)
    for issue in verify_result.issues:
        if issue.level == "error":
            import sys
            print(f"[verify] {issue.code}: {issue.message}", file=sys.stderr)

    # Module → 机器码
    instructions = encode_module(module)

    model = CompilerModel(
        header=CompilerHeader(model_name=model_name, quant_type=quant_type),
        programs=[CompilerProgram(prog_type=0, instructions=instructions)],
    )
    PlluWriter.write(model, output_path)
    return model


def compile_low_ir_to_pllu(
    low_ir: str,
    output_path: Path,
    model_name: str = "compiled",
    quant_type: int = 2,
) -> CompilerModel:
    """PlluLow IR → encode → .pllu（跳过 lowering 阶段）

    用于直接测试 ISA 编码器或手写 PlluLow 程序的场景。

    Args:
        low_ir:      包含 pllu_low.* ops 的 MLIR 文本
        output_path: 输出 .pllu 文件路径
        model_name:  写入 header 的模型名称
        quant_type:  量化类型

    Returns:
        写出的 CompilerModel
    """
    output_path = Path(output_path)

    ctx = _make_ctx()
    module = simple_ir_to_module(ctx, low_ir)
    instructions = encode_module(module)

    model = CompilerModel(
        header=CompilerHeader(model_name=model_name, quant_type=quant_type),
        programs=[CompilerProgram(prog_type=0, instructions=instructions)],
    )
    PlluWriter.write(model, output_path)
    return model
