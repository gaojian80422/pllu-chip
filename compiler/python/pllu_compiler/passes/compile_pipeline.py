"""完整编译管线: PlluHigh IR → .pllu 文件

15 Pass 管线:
  PlluHigh IR
  → 算子融合（OperatorFusionPass）
  → Prefill/Decode 特化（PrefillDecodeSpecPass）
  → lowering（PlluHigh → PlluLow）
  → Peephole 优化（冗余消除）
  → 指令调度（延迟槽 + stall 规避）
  → 寄存器分配分析
  → 静态验证（7 项检查 + 5 项警告）
  → ISA 编码（Module → 32-bit 机器码）
  → .pllu 文件输出
"""

from pathlib import Path

from mlir.ir import Context
from pllu import register_pllu_dialects
from pllu_compiler.passes.operator_fusion import fuse_operators_module
from pllu_compiler.passes.prefill_decode import specialize_prefill_decode_module
from pllu_compiler.passes.lowering import lowering_module
from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
from pllu_compiler.passes.peephole import peephole_module
from pllu_compiler.passes.inst_scheduling import schedule_instructions_module
from pllu_compiler.passes.regalloc import allocate_registers_module
from pllu_compiler.passes.subroutine_extraction import call_resolution_pass
from pllu_compiler.passes.static_verify import verify_module
from pllu_compiler.backend.isa_encoder import encode_module
from pllu_compiler.backend.ir_format import (
    simple_ir_to_module, simple_high_ir_to_module,
)
from pllu_compiler.common.model import CompilerModel, CompilerHeader, CompilerProgram
from pllu_compiler.backend.pllu_writer import PlluWriter


# ============================================================
# 辅助函数
# ============================================================

def _make_ctx():
    """创建允许未注册 dialect 的 MLIR Context"""
    ctx = Context()
    register_pllu_dialects(ctx)
    return ctx


# ============================================================
# 编译管线入口
# ============================================================

def _run_high_pipeline(
    high_module,
    output_path: Path,
    model_name: str,
    quant_type: int,
    prefill_decode_mode: str,
    use_new_lowering: bool = False,
    num_pllus: int = 0,
    verify_target: str = "asic",
) -> CompilerModel:
    """PlluHigh Module → pass 管线 → .pllu（共享内部逻辑）

    Args:
        high_module:          已解析的 PlluHigh MLIR Module
        output_path:          输出 .pllu 文件路径
        model_name:           写入 header 的模型名称
        quant_type:           量化类型（0=W4A4, 1=W4A8, 2=FP16）
        prefill_decode_mode:  特化模式（"decode"/"prefill"/"both"），默认 "decode"
        use_new_lowering:     是否使用新 5 pass lowering 管线，默认 False（迁移阶段 1-2 保持旧路径）
        num_pllus:            PLLU 数量，> 0 时启用分布式 matmul M-tiling

    Returns:
        写出的 CompilerModel（包含编码后的指令列表）
    """
    output_path = Path(output_path)
    mode = prefill_decode_mode if prefill_decode_mode in ("decode", "prefill") else "decode"

    # --- PlluHigh Module Pass ---
    high_module = fuse_operators_module(high_module)
    high_module = specialize_prefill_decode_module(high_module, mode=mode)

    # --- Lowering: PlluHigh Module → PlluLow Module ---
    if use_new_lowering:
        module = run_lowering_pipeline(high_module, num_pllus=num_pllus)
    else:
        module = lowering_module(high_module)

    module = peephole_module(module)
    module, _sched_report = schedule_instructions_module(module)
    module = call_resolution_pass(module)
    _reg_report = allocate_registers_module(module)

    # 验证（只读分析）
    verify_result = verify_module(module, target=verify_target)
    for issue in verify_result.issues:
        if issue.level == "error":
            import sys
            print(f"[verify] {issue.code}: {issue.message}", file=sys.stderr)
    if not verify_result.passed:
        error_codes = [i.code for i in verify_result.issues if i.level == "error"]
        error_messages = "; ".join(
            f"{i.code}: {i.message}"
            for i in verify_result.issues
            if i.level == "error"
        )
        raise ValueError(
            f"编译后 IR 静态验证失败（{len(error_codes)} 项错误: {', '.join(error_codes)}）。"
            f"详情: {error_messages}"
        )

    # Module → 机器码
    instructions = encode_module(module)

    model = CompilerModel(
        header=CompilerHeader(model_name=model_name, quant_type=quant_type),
        programs=[CompilerProgram(prog_type=0, instructions=instructions)],
    )
    PlluWriter.write(model, output_path)
    return model


def compile_high_ir_to_pllu(
    high_ir: str,
    output_path: Path,
    model_name: str = "compiled",
    quant_type: int = 2,
    prefill_decode_mode: str = "decode",
    use_new_lowering: bool = False,
    verify_target: str = "asic",
) -> CompilerModel:
    """PlluHigh IR 文本 → 融合 → 特化 → lower → encode → .pllu

    Args:
        high_ir:              包含 pllu_high.* ops 的 MLIR 文本
        output_path:          输出 .pllu 文件路径
        model_name:           写入 header 的模型名称
        quant_type:           量化类型（0=W4A4, 1=W4A8, 2=FP16）
        prefill_decode_mode:  特化模式（"decode"/"prefill"/"both"），默认 "decode"
                              "both" 时编译 decode 变体（prefill 需单独调用）
        use_new_lowering:     是否使用新 5 pass lowering 管线，默认 False

    Returns:
        写出的 CompilerModel（包含编码后的指令列表）
    """
    ctx = _make_ctx()
    high_module = simple_high_ir_to_module(ctx, high_ir)
    return _run_high_pipeline(high_module, output_path, model_name,
                               quant_type, prefill_decode_mode, use_new_lowering,
                               verify_target=verify_target)


def compile_high_module_to_pllu(
    high_module,
    output_path: Path,
    model_name: str = "compiled",
    quant_type: int = 2,
    prefill_decode_mode: str = "decode",
    use_new_lowering: bool = False,
    num_pllus: int = 0,
    verify_target: str = "asic",
) -> CompilerModel:
    """PlluHigh MLIR Module → 融合 → 特化 → lower → encode → .pllu

    torch-mlir 路径使用此入口，跳过文本解析阶段。

    Args:
        high_module:          已构建的 PlluHigh MLIR Module（mlir.ir.Module）
        output_path:          输出 .pllu 文件路径
        model_name:           写入 header 的模型名称
        quant_type:           量化类型（0=W4A4, 1=W4A8, 2=FP16）
        prefill_decode_mode:  特化模式（"decode"/"prefill"/"both"），默认 "decode"
        use_new_lowering:     是否使用新 5 pass lowering 管线，默认 False
        num_pllus:            PLLU 数量，> 0 时启用分布式 matmul M-tiling

    Returns:
        写出的 CompilerModel（包含编码后的指令列表）
    """
    return _run_high_pipeline(high_module, output_path, model_name,
                               quant_type, prefill_decode_mode, use_new_lowering,
                               num_pllus, verify_target=verify_target)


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
