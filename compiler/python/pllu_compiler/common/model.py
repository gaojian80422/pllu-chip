"""编译器内部模型表示 — 与 sim/loader.py 的 PlluModel 对标但独立"""
import dataclasses
import numpy as np


@dataclasses.dataclass
class CompilerHeader:
    model_name: str = ""
    num_layers: int = 0
    hidden_dim: int = 0
    num_heads: int = 0
    num_kv_heads: int = 0
    head_dim: int = 0
    ffn_dim: int = 0
    vocab_size: int = 0
    quant_type: int = 0       # 0=W4A4, 1=W4A8, 2=FP16
    num_experts: int = 0
    top_k_experts: int = 0
    rope_dim: int = 0
    max_seq_len: int = 0


@dataclasses.dataclass
class OverlaySegment:
    overlay_id: int
    instructions: list[int]   # 32-bit 编码指令列表


@dataclasses.dataclass
class CompilerProgram:
    prog_type: int            # 0=dense_decode, 1=moe, 2=embedding, 3=lm_head, 4=dense_prefill
    instructions: list[int]   # 32-bit 编码指令列表 (bootstrap 段或完整程序)
    overlays: list[OverlaySegment] = dataclasses.field(default_factory=list)


@dataclasses.dataclass
class CompilerWeightBlock:
    name: str
    shape: tuple[int, ...]
    scale_type: int           # 0=per-tensor, 1=per-channel, 2=per-block-32
    scales: np.ndarray        # FP16 scale 数组
    data: np.ndarray          # 原始字节数据 (uint8)


@dataclasses.dataclass
class CompilerLayerWeights:
    layer_type: int
    blocks: list[CompilerWeightBlock]


@dataclasses.dataclass
class CompilerModel:
    header: CompilerHeader
    programs: list[CompilerProgram]
    cos_table: np.ndarray | None = None   # [max_seq_len, rope_dim] FP16
    sin_table: np.ndarray | None = None
    layers: list[CompilerLayerWeights] = dataclasses.field(default_factory=list)
