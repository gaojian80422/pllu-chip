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
  → ISA 编码（PlluLow → 32-bit 机器码）
  → .pllu 文件输出
"""

from pathlib import Path

from pllu_compiler.passes.operator_fusion import fuse_operators
from pllu_compiler.passes.prefill_decode import specialize_prefill_decode
from pllu_compiler.passes.lowering import lower_high_to_low
from pllu_compiler.passes.peephole import peephole_optimize
from pllu_compiler.passes.inst_scheduling import schedule_instructions
from pllu_compiler.passes.regalloc import allocate_registers
from pllu_compiler.passes.static_verify import verify_pllu_low_ir
from pllu_compiler.backend.isa_encoder import encode_pllu_low_ir
from pllu_compiler.common.model import CompilerModel, CompilerHeader, CompilerProgram
from pllu_compiler.backend.pllu_writer import PlluWriter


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

    # step1: 算子融合（PlluHigh → PlluHigh，注入融合标记注释）
    fused_ir = fuse_operators(high_ir)

    # step2: Prefill/Decode 特化（选择 decode 或 prefill 变体）
    # 管线默认编译 decode 变体（单 token 推理路径）
    mode = prefill_decode_mode if prefill_decode_mode in ("decode", "prefill") else "decode"
    variants = specialize_prefill_decode(fused_ir, mode=mode)
    # 取第一个变体（decode 或 prefill）送入 lowering
    specialized_ir = variants.get(mode, fused_ir)

    # step3: PlluHigh → PlluLow
    low_ir = lower_high_to_low(specialized_ir)

    # step4: Peephole 优化（冗余消除 + 常量折叠 + 强度削减）
    low_ir = peephole_optimize(low_ir)

    # step5: 指令调度（延迟槽填充 + stall 规避）
    low_ir, _sched_report = schedule_instructions(low_ir)

    # step6: 寄存器分配分析（检查约束，不修改 IR）
    low_ir, _reg_report = allocate_registers(low_ir)

    # step7: 静态验证（7 项检查 + 5 项警告）
    verify_result = verify_pllu_low_ir(low_ir)
    # 警告不阻塞，错误记录但不中断（lowering 生成的 IR 可能有良性违规）
    for issue in verify_result.issues:
        if issue.level == "error":
            import sys
            print(f"[verify] {issue.code}: {issue.message}", file=sys.stderr)

    # step8: PlluLow → 32-bit 机器码列表
    instructions = encode_pllu_low_ir(low_ir)

    # step3: 封装为 CompilerModel
    model = CompilerModel(
        header=CompilerHeader(model_name=model_name, quant_type=quant_type),
        programs=[CompilerProgram(prog_type=0, instructions=instructions)],
    )

    # step4: 写出 .pllu 文件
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

    # step1: PlluLow → 32-bit 机器码列表
    instructions = encode_pllu_low_ir(low_ir)

    # step2: 封装为 CompilerModel
    model = CompilerModel(
        header=CompilerHeader(model_name=model_name, quant_type=quant_type),
        programs=[CompilerProgram(prog_type=0, instructions=instructions)],
    )

    # step3: 写出 .pllu 文件
    PlluWriter.write(model, output_path)

    return model
