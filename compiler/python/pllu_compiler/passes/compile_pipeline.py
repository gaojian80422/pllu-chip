"""完整编译管线: PlluHigh IR → .pllu 文件

流程：
  PlluHigh IR
  → 算子融合（OperatorFusionPass，PlluHigh → PlluHigh）
  → Prefill/Decode 特化（PrefillDecodeSpecPass，选择 decode 变体）
  → lowering（PlluHigh op → PlluLow 指令）
  → ISA 编码（PlluLow IR → 32-bit 机器码）
  → CompilerModel 封装
  → PlluWriter 写出 .pllu 文件
"""

from pathlib import Path

from pllu_compiler.passes.operator_fusion import fuse_operators
from pllu_compiler.passes.prefill_decode import specialize_prefill_decode
from pllu_compiler.passes.lowering import lower_high_to_low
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

    # step2: PlluLow → 32-bit 机器码列表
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
