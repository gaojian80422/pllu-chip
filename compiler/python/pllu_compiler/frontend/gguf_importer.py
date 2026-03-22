"""GGUF 模型导入器骨架 — Phase 1 占位实现

Phase 1 只做：
  1. 架构名标准化
  2. 返回最小占位微程序模板
  3. 验证文件 magic 并返回带默认参数的 CompilerModel

真实 GGUF 元数据解析（张量名映射、量化转换等）留给后续 Phase。
"""
from pathlib import Path

import numpy as np

from ..common.model import (
    CompilerHeader,
    CompilerLayerWeights,
    CompilerModel,
    CompilerProgram,
)

# 导入 ISA 编解码（使用 sim.isa，conftest 已配置 sys.path）
try:
    from sim.isa import Instruction, Opcode, encode as isa_encode
except ImportError:  # 允许在没有 sim 路径时仍能导入模块（仅 _select_template 失效）
    isa_encode = None  # type: ignore
    Opcode = None      # type: ignore
    Instruction = None  # type: ignore

# GGUF 文件 magic（ASCII "GGUF"）
_GGUF_MAGIC = b"GGUF"

# 已知架构名到标准名的映射表
_ARCH_MAP: dict[str, str] = {
    "LlamaForCausalLM": "llama",
    "Qwen2ForCausalLM": "qwen",
    "PhiForCausalLM": "phi",
    "MistralForCausalLM": "mistral",
    "MixtralForCausalLM": "mixtral",
}


class GgufImporter:
    """GGUF 格式模型导入器（Phase 1 骨架）"""

    @staticmethod
    def _normalize_arch(arch_string: str) -> str:
        """将 HuggingFace 架构类名标准化为内部架构标识符。

        参数:
            arch_string: 如 "LlamaForCausalLM"

        返回:
            标准化架构名，如 "llama"

        抛出:
            ValueError: 不支持的架构名
        """
        if arch_string in _ARCH_MAP:
            return _ARCH_MAP[arch_string]
        raise ValueError(
            f"不支持的架构: {arch_string!r}。"
            f"已知架构: {list(_ARCH_MAP.keys())}"
        )

    @staticmethod
    def _select_template(arch: str, num_layers: int, hidden_dim: int) -> list[int]:
        """根据架构和模型参数返回占位微程序指令列表。

        Phase 1 模板：仅 LOAD_IMM R1,0 + HALT，用于验证流水线可工作。
        后续 Phase 将根据 arch/hidden_dim 生成真实的 Transformer 微程序。

        参数:
            arch:       标准化架构名（如 "llama"）
            num_layers: 模型层数（预留给后续扩展）
            hidden_dim: 隐层维度（预留给后续扩展）

        返回:
            编码后的 32-bit 指令列表，长度 ≤ 256
        """
        if isa_encode is None or Opcode is None or Instruction is None:
            raise RuntimeError("无法导入 sim.isa，请检查 sys.path 配置")

        # 占位模板：将 R1 清零（R1 在运行时会被 RISC-V 写入 pllu_id，此处仅占位）
        # 然后 HALT 结束程序
        instructions_raw = [
            Instruction(opcode=Opcode.LOAD_IMM, dst=1, imm=0),  # LOAD_IMM R1, 0
            Instruction(opcode=Opcode.HALT),                     # HALT
        ]
        encoded = [isa_encode(inst) for inst in instructions_raw]

        # 安全检查：模板不能超过 IRAM 容量（256 条）
        assert len(encoded) <= 256, (
            f"微程序模板超出 IRAM 容量：{len(encoded)} > 256"
        )
        return encoded

    @classmethod
    def import_model(cls, gguf_path: Path) -> CompilerModel:
        """从 GGUF 文件导入模型（Phase 1 骨架实现）。

        Phase 1 行为：
          - 检查文件存在性
          - 验证文件前 4 字节为 "GGUF" magic
          - 返回带默认参数的 CompilerModel（不做真实元数据解析）

        参数:
            gguf_path: .gguf 文件路径

        返回:
            CompilerModel（带占位模板和默认参数）

        抛出:
            ValueError: 文件不存在或 magic 不匹配
        """
        gguf_path = Path(gguf_path)

        # 检查文件存在
        if not gguf_path.exists():
            raise ValueError(f"GGUF 文件不存在: {gguf_path}")

        # 读取并验证 magic（前 4 字节）
        with gguf_path.open("rb") as f:
            magic = f.read(4)
        if magic != _GGUF_MAGIC:
            raise ValueError(
                f"文件 magic 不匹配：期望 {_GGUF_MAGIC!r}，"
                f"实际 {magic!r}（文件: {gguf_path}）"
            )

        # Phase 1 默认参数（真实解析留给后续 Phase）
        # 使用 llama-7B 规格作为占位默认值
        default_arch = "llama"
        default_num_layers = 32
        default_hidden_dim = 4096
        default_num_heads = 32
        default_num_kv_heads = 32
        default_head_dim = 128
        default_ffn_dim = 11008
        default_vocab_size = 32000
        default_rope_dim = 64
        default_max_seq_len = 4096

        header = CompilerHeader(
            model_name=gguf_path.stem,
            num_layers=default_num_layers,
            hidden_dim=default_hidden_dim,
            num_heads=default_num_heads,
            num_kv_heads=default_num_kv_heads,
            head_dim=default_head_dim,
            ffn_dim=default_ffn_dim,
            vocab_size=default_vocab_size,
            quant_type=0,           # 默认 W4A4
            num_experts=0,
            top_k_experts=0,
            rope_dim=default_rope_dim,
            max_seq_len=default_max_seq_len,
        )

        # 生成占位微程序模板
        template_instrs = cls._select_template(
            default_arch, default_num_layers, default_hidden_dim
        )
        program = CompilerProgram(
            prog_type=0,            # dense_decode
            instructions=template_instrs,
        )

        return CompilerModel(
            header=header,
            programs=[program],
            cos_table=None,
            sin_table=None,
            layers=[],
        )
