#!/usr/bin/env python3
"""离线编译脚本: 将模型编译为 .pllu + 权重 + 嵌入表，供推理驱动使用。

支持两种模型来源:
  --model tiny          内置微型模型 (hidden=64, 2层, 验证编译管线)
  --model Qwen/Qwen2.5-0.5B  HuggingFace 真实模型

输出文件:
  output_dir/
    model.pllu          ← 组装后的多层循环微程序
    weights.bin         ← 所有层权重拼接 (FP16)
    embed.npy           ← embedding 表 [vocab, hidden] FP16
    lm_head.npy         ← LM Head 权重 [vocab, hidden] FP16
    layer_params.bin    ← L1 层参数表 (256B)
    metadata.json       ← 模型配置

用法:
    unset PYTHONPATH && source compiler/.venv311/bin/activate
    python scripts/compile_model.py --model tiny --output /tmp/tiny_compiled/
    python scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output /tmp/qwen_compiled/
"""

import argparse
import json
import math
import sys
import tempfile
from pathlib import Path

# 确保项目根目录在 sys.path 中 (sim 包需要)
_PROJECT_ROOT = str(Path(__file__).resolve().parent.parent)
if _PROJECT_ROOT not in sys.path:
    sys.path.insert(0, _PROJECT_ROOT)

import numpy as np
import torch

# 编译器组件（延迟导入中的依赖关系由 venv 保证）
from pllu_compiler.frontend.torch_mlir_importer import TorchMlirImporter
from pllu_compiler.passes.compile_pipeline import compile_high_module_to_pllu
from pllu_compiler.backend.program_assembler import assemble_inference_program
from pllu_compiler.backend.rope_gen import generate_rope_tables
from pllu_compiler.core.l1_layout import L1Layout, ParamTableLayout, _WEIGHT_BYTES_PER_K, aligned_slice_bytes
from pllu_compiler.common.model import (
    CompilerModel,
    CompilerHeader,
    CompilerProgram,
)
from pllu_compiler.backend.pllu_writer import PlluWriter
from pllu_compiler.passes.overlay_split import overlay_split_pass

# 项目根目录
ROOT = Path(__file__).resolve().parent.parent


# ============================================================
# Tiny 模型定义
# ============================================================

class TinyTransformerLayer(torch.nn.Module):
    """极简 Transformer 层: RMSNorm → Linear → SiLU → Linear。

    不包含完整 attention (避免 GQA pattern 未覆盖的问题)，
    目的是验证编译管线: torch-mlir → PlluHigh → PlluLow → ISA → .pllu。
    """

    def __init__(self, hidden_dim: int, ffn_dim: int):
        super().__init__()
        self.norm = torch.nn.RMSNorm(hidden_dim)
        self.gate_proj = torch.nn.Linear(hidden_dim, ffn_dim, bias=False)
        self.down_proj = torch.nn.Linear(ffn_dim, hidden_dim, bias=False)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        h = self.norm(x)
        h = torch.nn.functional.silu(self.gate_proj(h))
        return x + self.down_proj(h)


class TinyModel(torch.nn.Module):
    """微型模型: embedding + 若干 TinyTransformerLayer + lm_head。

    仅用于验证编译管线，不追求真实推理能力。
    config 参数通过属性暴露，模拟 HuggingFace 模型结构。
    """

    def __init__(
        self,
        hidden_dim: int = 64,
        num_heads: int = 4,
        num_kv_heads: int = 2,
        head_dim: int = 16,
        ffn_dim: int = 128,
        num_layers: int = 2,
        vocab_size: int = 256,
        max_seq_len: int = 512,
    ):
        super().__init__()
        self.hidden_dim = hidden_dim
        self.num_heads = num_heads
        self.num_kv_heads = num_kv_heads
        self.head_dim = head_dim
        self.ffn_dim = ffn_dim
        self.num_layers = num_layers
        self.vocab_size = vocab_size
        self.max_seq_len = max_seq_len

        self.embed_tokens = torch.nn.Embedding(vocab_size, hidden_dim)
        self.layers = torch.nn.ModuleList([
            TinyTransformerLayer(hidden_dim, ffn_dim)
            for _ in range(num_layers)
        ])
        self.lm_head = torch.nn.Linear(hidden_dim, vocab_size, bias=False)

    def get_single_layer(self) -> TinyTransformerLayer:
        """返回第一层（供 torch-mlir 编译单层）。"""
        return self.layers[0]

    def make_header(self) -> CompilerHeader:
        """构造 CompilerHeader。"""
        return CompilerHeader(
            model_name="tiny",
            num_layers=self.num_layers,
            hidden_dim=self.hidden_dim,
            num_heads=self.num_heads,
            num_kv_heads=self.num_kv_heads,
            head_dim=self.head_dim,
            ffn_dim=self.ffn_dim,
            vocab_size=self.vocab_size,
            quant_type=2,  # FP16
            rope_dim=self.head_dim,
            max_seq_len=self.max_seq_len,
        )


# ============================================================
# 编译核心流程
# ============================================================

def _compile_single_layer(layer: torch.nn.Module, hidden_dim: int,
                          verify_target: str = "sim") -> list[int]:
    """编译单层: torch-mlir → PlluHigh → PlluLow → ISA 指令列表。

    参数:
        layer:      torch.nn.Module (单层)
        hidden_dim: 隐藏维度，用于构造示例输入

    返回:
        32-bit ISA 指令列表
    """
    layer = layer.eval()
    x = torch.randn(1, hidden_dim)

    importer = TorchMlirImporter(layer, x)
    high_module, _ = importer.import_model()

    with tempfile.TemporaryDirectory() as tmp:
        out_path = Path(tmp) / "layer.pllu"
        result = compile_high_module_to_pllu(
            high_module, out_path,
            verify_target=verify_target,
        )

    return result.programs[0].instructions


def _export_weights_fp16(
    model: torch.nn.Module,
    layer_prefix: str = "layers",
) -> tuple[bytes, dict]:
    """导出所有层权重为拼接的 FP16 二进制，同时追踪 gamma 偏移和权重 manifest。

    按层序号排列，层内按 state_dict sorted key 顺序。
    仅包含 decoder 层权重（匹配 layer_prefix.N.* 的参数）。

    返回:
        (权重字节流, info) 其中 info 为:
          {
            "gamma_offsets": [offset_bytes, ...],
            "weight_manifest": [{"name": str, "shape": [int, ...]}, ...]
          }
        weight_manifest 记录第 0 层的层内短名（不含 layer_prefix.N. 前缀）
        及形状，顺序与 weights.bin 实际排列一致（sorted by key）。
        gamma_offsets 按 sorted key 顺序记录每层的 layernorm gamma DRAM 偏移。
    """
    buf = bytearray()
    state = model.state_dict()

    gamma_offsets: list[int] = []
    weight_manifest: list[dict] = []
    _GAMMA_SUFFIXES = ("layernorm.weight", "norm.weight")

    import re
    layer_pattern = re.compile(
        rf'^(.*\.)?{re.escape(layer_prefix)}\.(\d+)\.(.+)$')

    layer_keys: dict[int, list[str]] = {}
    for name in state.keys():
        m = layer_pattern.match(name)
        if m:
            layer_idx = int(m.group(2))
            layer_keys.setdefault(layer_idx, []).append(name)

    for layer_idx in sorted(layer_keys.keys()):
        for name in sorted(layer_keys[layer_idx]):
            current_offset = len(buf)
            tensor = state[name].detach().cpu().to(torch.float16).numpy()
            buf.extend(tensor.tobytes())

            if layer_idx == 0:
                # 提取层内短名（去掉 "model.layers.0." 或 "layers.0." 前缀）
                m = layer_pattern.match(name)
                short_name = m.group(3) if m else name
                weight_manifest.append({
                    "name": short_name,
                    "shape": list(tensor.shape),
                })
                if name.endswith(_GAMMA_SUFFIXES):
                    gamma_offsets.append(current_offset)

    return bytes(buf), {
        "gamma_offsets": gamma_offsets,
        "weight_manifest": weight_manifest,
    }


def _export_embedding(model: torch.nn.Module) -> np.ndarray:
    """导出 embedding 表为 [vocab, hidden] FP16 ndarray。"""
    embed = model.embed_tokens.weight.detach().cpu().to(torch.float16).numpy()
    return embed


def _export_lm_head(model: torch.nn.Module) -> np.ndarray:
    """导出 LM Head 权重为 [vocab, hidden] FP16 ndarray。"""
    lm_head = model.lm_head.weight.detach().cpu().to(torch.float16).numpy()
    return lm_head


# _aligned_slice_bytes → 已迁移到 pllu_compiler.core.l1_layout.aligned_slice_bytes
_aligned_slice_bytes = aligned_slice_bytes


def _build_metadata(header: CompilerHeader, num_instructions: int,
                    verify_target: str = "asic",
                    num_pllus: int | None = None,
                    has_attention: bool | None = None,
                    weight_manifest: list | None = None,
                    dma_projection_order: list[str] | None = None,
                    dma_bias_order: list[str] | None = None,
                    dma_gamma_order: list[str] | None = None,
                    projection_dma_base_sel: list[int] | None = None,
                    weight_window_starts: list[int] | None = None) -> dict:
    """构造 metadata.json 字典。

    参数:
        weight_manifest:       层内权重的 [{"name": str, "shape": [...]}] 列表，
                               顺序与 weights.bin 实际排列一致（sorted key）。
                               由 _export_weights_fp16 返回的 info["weight_manifest"] 提供。
        dma_projection_order:  DMA 读取投影矩阵的顺序（层内短名列表）。
        dma_bias_order:        DMA 读取 bias 的顺序（层内短名列表）。
        dma_gamma_order:       DMA 读取 gamma（RMSNorm 权重）的顺序（层内短名列表）。
    """
    meta = {
        "model_name": header.model_name,
        "num_layers": header.num_layers,
        "hidden_dim": header.hidden_dim,
        "num_heads": header.num_heads,
        "num_kv_heads": header.num_kv_heads,
        "head_dim": header.head_dim,
        "ffn_dim": header.ffn_dim,
        "vocab_size": header.vocab_size,
        "quant_type": header.quant_type,
        "rope_dim": header.rope_dim,
        "max_seq_len": header.max_seq_len,
        "num_instructions_per_layer": num_instructions,
        "verify_target": verify_target,
        "lowering": "new",
    }
    if num_pllus is not None:
        meta["num_pllus"] = int(num_pllus)
    if has_attention is not None:
        meta["has_attention"] = bool(has_attention)
    if weight_manifest is not None:
        meta["weight_manifest"] = weight_manifest
    if dma_projection_order is not None:
        meta["dma_projection_order"] = dma_projection_order
    if dma_bias_order is not None:
        meta["dma_bias_order"] = dma_bias_order
    if dma_gamma_order is not None:
        meta["dma_gamma_order"] = dma_gamma_order
    if projection_dma_base_sel is not None:
        meta["projection_dma_base_sel"] = projection_dma_base_sel
    if weight_window_starts is not None:
        meta["weight_window_starts"] = weight_window_starts
    return meta


def _compute_projection_prefix_bytes(projections: list[tuple[int, int]],
                                     gamma_offsets: list[int] | None,
                                     bias_dims: list[int] | None,
                                     num_pllus: int) -> int:
    hidden_dim = projections[0][0] if projections else 0
    local_dim = hidden_dim // max(num_pllus, 1) if hidden_dim > 0 else 0
    gamma_slice_bytes = _aligned_slice_bytes(local_dim) if local_dim > 0 else 0
    gamma_total_bytes = len(gamma_offsets or []) * gamma_slice_bytes

    bias_total_bytes = 0
    for bias_dim in (bias_dims or []):
        if bias_dim <= 0:
            continue
        assert bias_dim % max(num_pllus, 1) == 0, (
            f"bias_dim={bias_dim} 不能被 num_pllus={num_pllus} 整除"
        )
        local_bias = bias_dim // max(num_pllus, 1)
        bias_total_bytes += _aligned_slice_bytes(local_bias)

    return gamma_total_bytes + bias_total_bytes


def _compute_projection_offsets(projections: list[tuple[int, int]],
                                precision: int,
                                num_pllus: int,
                                gamma_offsets: list[int] | None = None,
                                bias_dims: list[int] | None = None) -> list[int]:
    wbpk = _WEIGHT_BYTES_PER_K[precision]
    offset = _compute_projection_prefix_bytes(
        projections, gamma_offsets, bias_dims, num_pllus)
    dram_offsets: list[int] = []
    for k, m in projections:
        dram_offsets.append(offset)
        local_out = m // num_pllus
        m_tiles = math.ceil(local_out / 8)
        offset += m_tiles * k * wbpk
    return dram_offsets


def _plan_projection_weight_windows(projections: list[tuple[int, int]],
                                    precision: int,
                                    num_pllus: int,
                                    gamma_offsets: list[int] | None = None,
                                    bias_dims: list[int] | None = None
                                    ) -> tuple[list[int], list[int]]:
    """为静态投影分配 DMA weight base window。

    约束来自参数表 16-bit offset × 16B，可表达的窗口大小约为 1MB。
    当前运行时保留 base_sel=1 给 KV cache，故静态权重最多可使用两个窗口：
    - base_sel=0
    - base_sel=2
    """
    layout = L1Layout()
    wbpk = _WEIGHT_BYTES_PER_K[precision]
    max_window_bytes = 0x10000 * 16
    dram_offsets = _compute_projection_offsets(
        projections, precision, num_pllus, gamma_offsets, bias_dims)

    projection_base_sel: list[int] = []
    weight_window_starts = [0, 0, 0]
    current_sel = 0

    for i, (k, _m) in enumerate(projections):
        kt = layout.compute_k_tiling(k, precision)
        step_bytes = kt.k_tile * wbpk
        max_read_offset = dram_offsets[i] + step_bytes * max(kt.k_tiles - 1, 0)
        rel_end = max_read_offset - weight_window_starts[current_sel]
        if rel_end >= max_window_bytes:
            if weight_window_starts[2] != 0:
                raise ValueError(
                    "单层 per-PLLU 权重超过两个 16-bit DMA window；"
                    "当前运行时仅支持 base_sel=0/2 双窗口。"
                )
            current_sel = 2
            weight_window_starts[current_sel] = dram_offsets[i]
            rel_end = max_read_offset - weight_window_starts[current_sel]
            if rel_end >= max_window_bytes:
                raise ValueError(
                    f"投影 {i} (k={k}) 单独也超出 16-bit DMA window: "
                    f"需要 {rel_end} bytes"
                )
        projection_base_sel.append(current_sel)

    return projection_base_sel, weight_window_starts


def _walk_high_ops(module):
    for op in module.body.operations:
        op_kind = str(op.operation.name) if hasattr(op, "operation") else str(op.name)
        if op_kind == "func.func" and len(op.regions) > 0:
            yield from op.regions[0].blocks[0].operations
        else:
            yield op


def _annotate_projection_dma_bases(high_module, projection_base_sel: list[int]) -> None:
    """按静态投影顺序给 high-level GemmOp 打上 dma_base_sel。"""
    from mlir import ir
    from pllu.dialects.pllu_high import GemmOp

    with high_module.context:
        proj_idx = 0
        for op in _walk_high_ops(high_module):
            if not GemmOp.isa(op):
                continue
            if GemmOp.dma_direction(op) > 0:
                continue
            if proj_idx >= len(projection_base_sel):
                raise ValueError("静态投影 GemmOp 数量超出 projection_base_sel 规划")
            base_sel = projection_base_sel[proj_idx]
            if base_sel != 0:
                op.attributes["dma_base_sel"] = ir.IntegerAttr.get(
                    ir.IntegerType.get_signless(32), int(base_sel))
            proj_idx += 1

        if proj_idx != len(projection_base_sel):
            raise ValueError(
                f"静态投影 GemmOp 数量 {proj_idx} 与 projection_base_sel "
                f"长度 {len(projection_base_sel)} 不一致"
            )


def _generate_new_param_table(projections: list[tuple[int, int]],
                              precision: int = 2,
                              num_pllus: int = 8,
                              gamma_offsets: list[int] | None = None,
                              bias_dims: list[int] | None = None,
                              model_config: dict | None = None,
                              projection_dma_base_sel: list[int] | None = None,
                              weight_window_starts: list[int] | None = None) -> bytes:
    """为新 lowering pipeline 生成 ParamTableLayout 格式的参数表。

    每个投影存储:
      - weight_offset[i]: 投影自身的 DRAM 起始偏移 (×16B 单位)
      - step_units[i]: 一个 K tile 的 DMA 单位数
      - m_tile_stride[i]: M tile 间的 DRAM 步进 (×16B 单位)

    gamma 偏移存储:
      - gamma_offset[0]: input_layernorm gamma 在 per-PLLU packed layer 中的偏移
      - gamma_offset[1]: post_attention_layernorm gamma 在 per-PLLU packed layer 中的偏移
    bias 偏移存储:
      - bias_offset[i]: q/k/v bias 在 per-PLLU packed layer 中的偏移

    Args:
        projections:    [(K, M), ...] 投影列表 (M 为全局输出维度)
        precision:      量化类型 (0=W4A4, 1=W4A8, 2=FP16)
        num_pllus:      PLLU 数量 (用于计算 M-tiling)
        gamma_offsets:  gamma 权重列表（此处只使用数量，不使用原始 sorted
                        weights.bin 偏移值）。None 或空列表表示无 gamma。
        bias_dims:      bias 全局长度列表（按 q/k/v 顺序）。仅用于生成 per-PLLU
                        packed layer 前缀偏移；None 或空列表表示无 bias。
        model_config:   模型配置字典 (可选)，包含 num_kv_heads, head_dim,
                        max_seq_len, num_layers。用于计算 KV cache 参数表条目。
                        None 或 num_kv_heads=0 时跳过 KV 参数。

    Returns:
        256 字节的参数表二进制数据
    """
    import struct as st
    import math

    layout = L1Layout()
    wbpk = _WEIGHT_BYTES_PER_K[precision]
    table = bytearray(ParamTableLayout.TOTAL_SIZE)

    # gamma 切片放在 per-PLLU packed layer 开头，避免 offset 超出 16-bit 寄存器正范围。
    hidden_dim = projections[0][0] if projections else 0
    local_dim = hidden_dim // max(num_pllus, 1) if hidden_dim > 0 else 0
    gamma_slice_bytes = _aligned_slice_bytes(local_dim) if local_dim > 0 else 0
    # 参数表 slot 容量上限 (由 ParamTableLayout 地址空间决定)
    MAX_GAMMA_SLOTS = 2   # GAMMA_OFFSET_BASE 分配了 6B (3 × 2B)
    MAX_BIAS_SLOTS = 8    # BIAS_OFFSET_BASE 只分配了 16B (8 × 2B)
    gamma_list = gamma_offsets or []
    bias_list = bias_dims or []
    if len(gamma_list) > MAX_GAMMA_SLOTS:
        raise ValueError(
            f"gamma 数量 {len(gamma_list)} 超出参数表容量 {MAX_GAMMA_SLOTS}")
    if len(bias_list) > MAX_BIAS_SLOTS:
        raise ValueError(
            f"bias 数量 {len(bias_list)} 超出参数表容量 {MAX_BIAS_SLOTS}")
    gamma_count = len(gamma_list)
    gamma_total_bytes = gamma_count * gamma_slice_bytes
    bias_slice_bytes: list[int] = []
    for bias_dim in bias_list:
        if bias_dim <= 0:
            continue
        assert bias_dim % max(num_pllus, 1) == 0, (
            f"bias_dim={bias_dim} 不能被 num_pllus={num_pllus} 整除"
        )
        local_bias = bias_dim // max(num_pllus, 1)
        bias_slice_bytes.append(_aligned_slice_bytes(local_bias))
    prefix_total_bytes = gamma_total_bytes + sum(bias_slice_bytes)

    # 计算每个投影的 DRAM 偏移 (累加, 含 M-tiling)
    dram_offsets = _compute_projection_offsets(
        projections, precision, num_pllus, gamma_offsets, bias_dims)
    if projection_dma_base_sel is None:
        projection_dma_base_sel = [0] * len(projections)
    if weight_window_starts is None:
        weight_window_starts = [0, 0, 0]

    for i, (k, m) in enumerate(projections):
        kt = layout.compute_k_tiling(k, precision)

        # weight_offset[i] = 投影 i 自身的 DRAM 起始偏移 (×16B 单位)
        base_sel = projection_dma_base_sel[i]
        self_offset = (dram_offsets[i] - weight_window_starts[base_sel]) // 16
        st.pack_into("<H", table,
                      ParamTableLayout.WEIGHT_OFFSET_BASE + i * 2,
                      self_offset & 0xFFFF)

        # k_tile
        st.pack_into("<H", table,
                      ParamTableLayout.K_TILE_BASE + i * 2,
                      kt.k_tile)

        # k_tiles_count
        st.pack_into("<H", table,
                      ParamTableLayout.K_TILES_COUNT_BASE + i * 2,
                      kt.k_tiles)

        # k_remainder
        st.pack_into("<H", table,
                      ParamTableLayout.K_REMAINDER_BASE + i * 2,
                      kt.k_remainder)

        # step_units = K_tile * wbpk / 16 (一个 K tile 的 DMA 单位数)
        step = (kt.k_tile * wbpk) // 16
        st.pack_into("<H", table,
                      ParamTableLayout.STEP_UNITS_BASE + i * 2,
                      step)

        # m_tile_stride = 单个 M tile 的全 K 维 DRAM 大小 (×16B 单位)
        m_stride = (k * wbpk) // 16
        st.pack_into("<H", table,
                      ParamTableLayout.M_TILE_STRIDE_BASE + i * 2,
                      m_stride & 0xFFFF)

    # 写入 gamma DRAM 偏移 (×16B 单位)
    if gamma_offsets:
        for i, _goff in enumerate(gamma_offsets):
            if i >= MAX_GAMMA_SLOTS:
                break
            val = (i * gamma_slice_bytes) // 16
            st.pack_into("<H", table,
                          ParamTableLayout.GAMMA_OFFSET_BASE + i * 2,
                          val & 0xFFFF)

    bias_prefix = gamma_total_bytes
    for i, slice_bytes in enumerate(bias_slice_bytes):
        val = bias_prefix // 16
        st.pack_into("<H", table,
                      ParamTableLayout.BIAS_OFFSET_BASE + i * 2,
                      val & 0xFFFF)
        bias_prefix += slice_bytes

    # KV cache 参数 (attention 模型)
    if model_config and model_config.get("num_kv_heads", 0) > 0:
        from pllu_compiler.core.l2_layout import L2Layout
        l2 = L2Layout()
        kv = l2.kv_cache_layout(
            num_kv_heads=model_config["num_kv_heads"],
            head_dim=model_config["head_dim"],
            max_seq_len=model_config["max_seq_len"],
            num_layers=model_config["num_layers"])

        # Per-PLLU head offset (简化：所有 PLLU 用 head 0)
        # 实际应根据 pllu_id 分配 head，但首版 E2E 用 head 0
        k_offset = 0  # head 0 的 K offset (×16B)
        v_offset = kv["v_offset_units"]  # head 0 的 V offset (×16B)
        st.pack_into("<H", table, ParamTableLayout.KV_K_HEAD_OFFSET,
                      k_offset & 0xFFFF)
        st.pack_into("<H", table, ParamTableLayout.KV_V_HEAD_OFFSET,
                      v_offset & 0xFFFF)

        # write_size = head_dim * 2 / 16 (DMA units, 一个 token 的 KV 数据)
        write_size = model_config["head_dim"] * 2 // 16
        st.pack_into("<H", table, ParamTableLayout.KV_WRITE_SIZE,
                      write_size & 0xFFFF)

    return bytes(table)


def _get_projections_for_model(model_name: str, hidden_dim: int,
                               ffn_dim: int, num_kv_heads: int = 0,
                               head_dim: int = 0) -> list[tuple[int, int]]:
    """返回单层的投影列表 [(K, M), ...]，按层内 GemmOp 顺序。

    注意力投影 + FFN 投影:
      - tiny: gate_proj + down_proj (无 attention)
      - gpt_neox: q/k/v/o + up/down (6 个, fused QKV 拆分为 3 个)
      - qwen2 等: q/k/v/o + gate/up/down (7 个, SwiGLU)
    """
    if model_name == "tiny":
        return [(hidden_dim, ffn_dim), (ffn_dim, hidden_dim)]
    kv_dim = num_kv_heads * head_dim if num_kv_heads > 0 else hidden_dim
    if model_name == "gpt_neox":
        # GPTNeoX: 标准 MLP (无 gate_proj), fused QKV 拆分后
        return [
            (hidden_dim, hidden_dim),  # q (from fused QKV)
            (hidden_dim, kv_dim),      # k (from fused QKV)
            (hidden_dim, kv_dim),      # v (from fused QKV)
            (hidden_dim, hidden_dim),  # dense (output proj)
            (hidden_dim, ffn_dim),     # dense_h_to_4h (up)
            (ffn_dim, hidden_dim),     # dense_4h_to_h (down)
        ]
    else:
        return [
            (hidden_dim, hidden_dim),  # q_proj
            (hidden_dim, kv_dim),      # k_proj
            (hidden_dim, kv_dim),      # v_proj
            (hidden_dim, hidden_dim),  # o_proj
            (hidden_dim, ffn_dim),     # gate_proj
            (hidden_dim, ffn_dim),     # up_proj
            (ffn_dim, hidden_dim),     # down_proj
        ]


def _get_bias_dims_for_model(model_name: str, hidden_dim: int,
                             num_kv_heads: int = 0,
                             head_dim: int = 0) -> list[int]:
    """返回需要单独 DMA 的 bias 全局长度列表（按 lowering 顺序）。

    tiny 模型 (TinyModel) 使用 nn.Linear(bias=False)，无 bias 参数。
    HF 模型 (如 Qwen2) 有 q/k/v bias，按投影顺序排列。
    """
    if model_name == "tiny":
        return []  # TinyModel 的 Linear 层均无 bias
    kv_dim = num_kv_heads * head_dim if num_kv_heads > 0 else hidden_dim
    return [
        hidden_dim,  # q_proj.bias
        kv_dim,      # k_proj.bias
        kv_dim,      # v_proj.bias
    ]


def _projection_names_for_model(meta: dict) -> list[str]:
    """返回新 lowering 运行时实际 DMA 读取的投影顺序（层内短名）。

    顺序与 _get_projections_for_model 中投影列表一一对应，
    用于写入 metadata.json 的 dma_projection_order 字段。
    GPTNeoX 的 fused QKV 拆分为虚拟条目 (切片标记 :q/:k/:v)。
    """
    model_name = meta.get("model_name", "")
    if model_name == "tiny":
        return ["gate_proj.weight", "down_proj.weight"]
    if model_name == "gpt_neox":
        return [
            "attention.query_key_value.weight:q",
            "attention.query_key_value.weight:k",
            "attention.query_key_value.weight:v",
            "attention.dense.weight",
            "mlp.dense_h_to_4h.weight",
            "mlp.dense_4h_to_h.weight",
        ]
    return [
        "self_attn.q_proj.weight",
        "self_attn.k_proj.weight",
        "self_attn.v_proj.weight",
        "self_attn.o_proj.weight",
        "mlp.gate_proj.weight",
        "mlp.up_proj.weight",
        "mlp.down_proj.weight",
    ]


def _gamma_names_for_model(meta: dict) -> list[str]:
    """返回新 lowering 运行时需要单独 DMA 的 gamma 顺序（层内短名）。

    顺序与参数表 GAMMA_OFFSET_BASE 槽位一一对应，写入 metadata.json 的
    dma_gamma_order 字段。
    """
    model_name = meta.get("model_name", "")
    if model_name == "tiny":
        return ["norm.weight"]
    return [
        "input_layernorm.weight",
        "post_attention_layernorm.weight",
    ]


def _bias_names_for_model(meta: dict) -> list[str]:
    """返回新 lowering 运行时需要单独 DMA 的 bias 顺序（层内短名）。

    顺序与参数表 BIAS_OFFSET_BASE 槽位一一对应，写入 metadata.json 的
    dma_bias_order 字段。
    """
    model_name = meta.get("model_name", "")
    if model_name == "tiny":
        return []
    if model_name == "gpt_neox":
        # GPTNeoX: 顺序必须与 op_lowering_pass 的 bias_counter 一致
        # LN1 beta → QKV bias × 3 → O proj bias → LN2 beta → MLP up → MLP down
        return [
            "input_layernorm.bias",
            "attention.query_key_value.bias:q",
            "attention.query_key_value.bias:k",
            "attention.query_key_value.bias:v",
            "attention.dense.bias",
            "post_attention_layernorm.bias",
            "mlp.dense_h_to_4h.bias",
            "mlp.dense_4h_to_h.bias",
        ]
    # Qwen: 按 q/k/v 投影顺序（由编译器参数表决定）
    return [
        "self_attn.q_proj.bias",
        "self_attn.k_proj.bias",
        "self_attn.v_proj.bias",
    ]


# ============================================================
# Tiny 模型编译
# ============================================================

def compile_tiny(output_dir: Path,
                 verify_target: str = "sim",
                 num_pllus: int | None = None) -> None:
    """编译内置微型模型。"""
    print("[compile] 构建 tiny 模型 (hidden=64, heads=4, kv_heads=2, "
          "head_dim=16, ffn=128, layers=2, vocab=256)")

    model = TinyModel().eval()
    header = model.make_header()

    # 1. 编译单层
    print("[compile] 编译单层 (torch-mlir → PlluHigh → PlluLow → ISA)...")
    single_layer_insts = _compile_single_layer(
        model.get_single_layer(), model.hidden_dim,
        verify_target=verify_target,
    )
    print(f"[compile] 单层产出 {len(single_layer_insts)} 条指令")

    # 2. 组装多层循环微程序
    print(f"[compile] 组装 {model.num_layers} 层循环微程序...")
    program_insts = assemble_inference_program(single_layer_insts, model.num_layers)
    print(f"[compile] 微程序共 {len(program_insts)} 条指令 "
          f"(含 LOOP_START/END, BARRIER, SWAP_BUFFER, HALT)")

    # 3. 生成 RoPE 表
    print("[compile] 生成 RoPE cos/sin 预计算表...")
    cos_table, sin_table = generate_rope_tables(
        max_seq_len=model.max_seq_len,
        head_dim=model.head_dim,
        rope_dim=model.head_dim,
    )

    # 4. 写出 model.pllu
    compiler_model = CompilerModel(
        header=header,
        programs=[CompilerProgram(prog_type=0, instructions=program_insts)],
        cos_table=cos_table,
        sin_table=sin_table,
    )
    pllu_path = output_dir / "model.pllu"
    PlluWriter.write(compiler_model, pllu_path)
    print(f"[compile] 写出 {pllu_path} ({pllu_path.stat().st_size} bytes)")

    # 5. 导出权重
    weights_bin, gamma_info = _export_weights_fp16(model)
    weights_path = output_dir / "weights.bin"
    weights_path.write_bytes(weights_bin)
    print(f"[compile] 写出 {weights_path} ({len(weights_bin)} bytes)")
    if gamma_info["gamma_offsets"]:
        print(f"[compile] gamma 偏移: {gamma_info['gamma_offsets']}")

    # 6. 导出 embedding 表
    embed = _export_embedding(model)
    embed_path = output_dir / "embed.npy"
    np.save(embed_path, embed)
    print(f"[compile] 写出 {embed_path} ({embed.shape}, {embed.dtype})")

    # 7. 导出 LM Head
    lm_head = _export_lm_head(model)
    lm_head_path = output_dir / "lm_head.npy"
    np.save(lm_head_path, lm_head)
    print(f"[compile] 写出 {lm_head_path} ({lm_head.shape}, {lm_head.dtype})")

    # 8. 生成层参数表
    projections = _get_projections_for_model(
        "tiny", model.hidden_dim, model.ffn_dim)
    bias_dims = _get_bias_dims_for_model("tiny", model.hidden_dim)
    if num_pllus is None:
        num_pllus = 8 if model.hidden_dim <= 128 else 64
    if model.hidden_dim % num_pllus != 0:
        raise ValueError(
            f"tiny hidden_dim={model.hidden_dim} 不能被 num_pllus={num_pllus} 整除"
        )
    projection_dma_base_sel, weight_window_starts = _plan_projection_weight_windows(
        projections,
        precision=header.quant_type,
        num_pllus=num_pllus,
        gamma_offsets=gamma_info["gamma_offsets"],
        bias_dims=bias_dims,
    )
    layer_params = _generate_new_param_table(
        projections, precision=header.quant_type,
        num_pllus=num_pllus,
        gamma_offsets=gamma_info["gamma_offsets"],
        bias_dims=bias_dims,
        projection_dma_base_sel=projection_dma_base_sel,
        weight_window_starts=weight_window_starts)
    print(f"[compile] 参数表: {len(projections)} 个投影, "
          f"{len(gamma_info['gamma_offsets'])} 个 gamma, {len(bias_dims)} 个 bias")
    params_path = output_dir / "layer_params.bin"
    params_path.write_bytes(layer_params)
    print(f"[compile] 写出 {params_path} ({len(layer_params)} bytes)")

    # 9. 写出 metadata.json
    _meta_hint = {"model_name": "tiny"}
    dma_projection_order = _projection_names_for_model(_meta_hint)
    dma_gamma_order = _gamma_names_for_model(_meta_hint)
    dma_bias_order = _bias_names_for_model(_meta_hint)
    metadata = _build_metadata(
        header, len(single_layer_insts),
        verify_target=verify_target,
        num_pllus=num_pllus,
        has_attention=False,
        weight_manifest=gamma_info.get("weight_manifest"),
        dma_projection_order=dma_projection_order,
        dma_gamma_order=dma_gamma_order,
        dma_bias_order=dma_bias_order,
        projection_dma_base_sel=projection_dma_base_sel,
        weight_window_starts=weight_window_starts)
    meta_path = output_dir / "metadata.json"
    meta_path.write_text(json.dumps(metadata, indent=2, ensure_ascii=False) + "\n")
    print(f"[compile] 写出 {meta_path}")

    print(f"\n[compile] 完成! 输出目录: {output_dir}")


# ============================================================
# HuggingFace 模型编译
# ============================================================

def _resolve_model_paths(hf_model) -> dict:
    """根据 HuggingFace 模型架构解析关键组件路径。

    支持: Llama/Qwen/SmolLM (model.layers), GPTNeoX/Pythia (gpt_neox.layers),
          StableLM (model.layers), Phi (model.layers)
    """
    # GPTNeoX (Pythia)
    if hasattr(hf_model, "gpt_neox"):
        backbone = hf_model.gpt_neox
        return {
            "layers": backbone.layers,
            "rotary_emb": backbone.rotary_emb,
            "embed_tokens": backbone.embed_in,
            "final_norm": backbone.final_layer_norm,
            "lm_head": hf_model.embed_out,
            "layer_prefix": "gpt_neox.layers",
        }
    # Llama/Qwen/SmolLM/StableLM/Phi (model.layers)
    if hasattr(hf_model, "model") and hasattr(hf_model.model, "layers"):
        backbone = hf_model.model
        norm_attr = "norm"
        if hasattr(backbone, "final_layernorm"):
            norm_attr = "final_layernorm"
        return {
            "layers": backbone.layers,
            "rotary_emb": getattr(backbone, "rotary_emb", None),
            "embed_tokens": backbone.embed_tokens,
            "final_norm": getattr(backbone, norm_attr),
            "lm_head": hf_model.lm_head,
            "layer_prefix": "model.layers",
        }
    raise ValueError(
        f"不支持的模型架构: {type(hf_model).__name__}。"
        f"顶层子模块: {[n for n, _ in hf_model.named_children()]}"
    )


def _extract_rope_base(config) -> float:
    """提取模型配置中的 RoPE base(theta)。"""
    rope_params = getattr(config, "rope_parameters", None)
    if isinstance(rope_params, dict) and "rope_theta" in rope_params:
        return float(rope_params["rope_theta"])

    rope_theta = getattr(config, "rope_theta", None)
    if rope_theta is not None:
        return float(rope_theta)

    rope_scaling = getattr(config, "rope_scaling", None)
    if isinstance(rope_scaling, dict) and "rope_theta" in rope_scaling:
        return float(rope_scaling["rope_theta"])

    return 10000.0


def _generate_model_rope_tables(config, max_seq_len: int,
                                head_dim: int, rope_dim: int):
    """按模型配置生成 RoPE 表。"""
    return generate_rope_tables(
        max_seq_len=max_seq_len,
        head_dim=head_dim,
        rope_dim=rope_dim,
        base=_extract_rope_base(config),
    )


def compile_hf(model_id: str, output_dir: Path,
               verify_target: str = "sim") -> None:
    """编译 HuggingFace 模型 (Llama/Qwen/SmolLM/Pythia/StableLM/Phi 等)。"""
    from transformers import AutoModelForCausalLM

    print(f"[compile] 加载 HuggingFace 模型: {model_id}")
    hf_model = AutoModelForCausalLM.from_pretrained(
        model_id,
        torch_dtype=torch.float16,
        attn_implementation="eager",
    )
    hf_model.eval()

    # 解析架构特定路径
    paths = _resolve_model_paths(hf_model)

    config = hf_model.config
    num_heads = config.num_attention_heads
    hidden_size = config.hidden_size
    safe_heads = max(num_heads, 1)
    head_dim = hidden_size // safe_heads
    num_kv_heads = getattr(config, "num_key_value_heads", num_heads)
    ffn_dim = getattr(config, "intermediate_size", 0)
    num_layers = config.num_hidden_layers
    vocab_size = config.vocab_size
    max_seq_len = getattr(config, "max_position_embeddings", 2048)
    # 部分 RoPE 支持:
    # 1. 优先读取真实模块属性 `attention.rotary_ndims`（GPT-NeoX/Pythia）
    # 2. 否则回退到 config.rotary_pct
    # 3. 最后默认 full head_dim
    rope_dim = None
    try:
        sample_layer = paths["layers"][0]
        attn = getattr(sample_layer, "attention", None)
        rotary_ndims = getattr(attn, "rotary_ndims", None)
        if rotary_ndims is not None and int(rotary_ndims) > 0:
            rope_dim = int(rotary_ndims)
    except Exception:
        rope_dim = None
    if rope_dim is None:
        rotary_pct = getattr(config, "rotary_pct", 1.0)
        rope_dim = int(head_dim * rotary_pct) if rotary_pct < 1.0 else head_dim
    # 限制 max_seq_len 以适应 L2 RoPE 区域 (512KB = 262144B)
    # RoPE 表大小 = 2 * max_seq_len * rope_dim * 2B
    max_rope_bytes = 512 * 1024  # L2 RoPE 区域 512KB
    max_seq_for_l2 = max_rope_bytes // (2 * rope_dim * 2)
    if max_seq_len > max_seq_for_l2:
        print(f"[compile] 限制 max_seq_len: {max_seq_len} → {max_seq_for_l2} (L2 RoPE 区域 512KB)")
        max_seq_len = max_seq_for_l2
    model_type = getattr(config, "model_type", "unknown")

    header = CompilerHeader(
        model_name=model_type,
        num_layers=num_layers,
        hidden_dim=hidden_size,
        num_heads=num_heads,
        num_kv_heads=num_kv_heads,
        head_dim=head_dim,
        ffn_dim=ffn_dim,
        vocab_size=vocab_size,
        quant_type=2,  # FP16
        rope_dim=rope_dim,
        max_seq_len=max_seq_len,
    )

    print(f"[compile] 模型配置: hidden={hidden_size}, heads={num_heads}, "
          f"kv_heads={num_kv_heads}, head_dim={head_dim}, ffn={ffn_dim}, "
          f"layers={num_layers}, vocab={vocab_size}, arch={model_type}")

    # 包装单层 + rotary_emb 供 torch-mlir trace
    layer = paths["layers"][0].eval()
    rotary_emb = paths["rotary_emb"]

    class DecoderLayerWrapper(torch.nn.Module):
        """通用包装: 只接受 hidden_states，内部计算 position_embeddings。"""
        def __init__(self, decoder_layer, rotary):
            super().__init__()
            self.decoder_layer = decoder_layer
            self.rotary = rotary

        def forward(self, hidden_states):
            position_ids = torch.zeros(
                1, hidden_states.shape[1],
                dtype=torch.long, device=hidden_states.device,
            )
            cos_sin = self.rotary(hidden_states, position_ids)
            return self.decoder_layer(
                hidden_states,
                position_embeddings=cos_sin,
            )

    class GPTNeoXParallelResidualWrapper(torch.nn.Module):
        """显式展开 GPT-NeoX parallel residual 语义。

        HuggingFace 默认 `use_parallel_residual=True` 时，`torch.export` / torch-mlir
        容易把两次 LayerNorm 的统计子图做 CSE 合并，导致下游 pattern matcher
        只能识别到 1 个 LayerNorm。这里在前端显式展开：

          x_out = x + attn(ln1(x)) + mlp(ln2(x))

        并对第二个 LN 输入做一次 `clone()`，作为稳定的导出边界，确保两个
        LayerNorm 在图中保持独立。
        """
        def __init__(self, decoder_layer, rotary):
            super().__init__()
            self.input_layernorm = decoder_layer.input_layernorm
            self.post_attention_layernorm = decoder_layer.post_attention_layernorm
            self.post_attention_dropout = decoder_layer.post_attention_dropout
            self.post_mlp_dropout = decoder_layer.post_mlp_dropout
            self.attention = decoder_layer.attention
            self.mlp = decoder_layer.mlp
            self.rotary = rotary

        def forward(self, hidden_states):
            position_ids = torch.zeros(
                1, hidden_states.shape[1],
                dtype=torch.long, device=hidden_states.device,
            )
            cos_sin = self.rotary(hidden_states, position_ids)

            residual = hidden_states
            ln1 = self.input_layernorm(hidden_states)
            # `x + zeros_like(x)` 作为稳定导出边界，避免两次 LN 的统计子图被 CSE 合并，
            # 同时保持与 `x` 数学等价。
            ln2 = self.post_attention_layernorm(hidden_states + torch.zeros_like(hidden_states))

            attn_output = self.attention(
                ln1,
                attention_mask=None,
                position_embeddings=cos_sin,
            )[0]
            attn_output = self.post_attention_dropout(attn_output)

            mlp_output = self.mlp(ln2)
            mlp_output = self.post_mlp_dropout(mlp_output)

            # 顺序写成两次二元 add，避免导出成难处理的 n-ary operator
            hidden_states = residual + attn_output
            hidden_states = hidden_states + mlp_output
            return hidden_states

    if model_type == "gpt_neox":
        wrapper = GPTNeoXParallelResidualWrapper(layer, rotary_emb).eval()
    else:
        wrapper = DecoderLayerWrapper(layer, rotary_emb).eval()

    # 1. 编译单层
    print("[compile] 编译单层 (torch-mlir → PlluHigh → PlluLow → ISA)...")
    x = torch.randn(1, 1, hidden_size, dtype=torch.float16)

    num_pllus = 8 if hidden_size <= 128 else 64
    projections = _get_projections_for_model(
        model_type, hidden_size, ffn_dim,
        num_kv_heads=num_kv_heads, head_dim=head_dim)
    bias_dims = _get_bias_dims_for_model(
        model_type, hidden_size,
        num_kv_heads=num_kv_heads, head_dim=head_dim)
    projection_dma_base_sel, weight_window_starts = _plan_projection_weight_windows(
        projections,
        precision=header.quant_type,
        num_pllus=num_pllus,
        gamma_offsets=[],
        bias_dims=bias_dims,
    )
    model_config = {
        "model_name": model_type,
        "parallel_residual": bool(getattr(layer, "use_parallel_residual", False)),
        "num_heads": num_heads,
        "num_kv_heads": num_kv_heads,
        "head_dim": head_dim,
        "rope_dim": rope_dim,
        "max_seq_len": max_seq_len,
        "hidden_dim": hidden_size,
        "ffn_dim": ffn_dim,
        "num_pllus": num_pllus,
        "num_layers": num_layers,
        "projection_dma_base_sel": projection_dma_base_sel,
    }

    importer = TorchMlirImporter(wrapper, x, model_config=model_config)
    high_module, _ = importer.import_model()
    _annotate_projection_dma_bases(high_module, projection_dma_base_sel)

    with tempfile.TemporaryDirectory() as tmp:
        out_path = Path(tmp) / "layer.pllu"
        result = compile_high_module_to_pllu(
            high_module, out_path,
            num_pllus=num_pllus,
            verify_target=verify_target)

    single_layer_insts = result.programs[0].instructions
    print(f"[compile] 单层产出 {len(single_layer_insts)} 条指令")

    # 2. 组装微程序: Qwen/attention 模型不包裹层循环，由 RISC-V 驱动层循环
    if num_kv_heads > 0:
        print(f"[compile] Attention 模型: 单层程序 (RISC-V 驱动 {num_layers} 层循环)")
        program_insts = single_layer_insts  # 不包裹层循环
    else:
        print(f"[compile] 组装 {num_layers} 层循环微程序...")
        program_insts = assemble_inference_program(single_layer_insts, num_layers)
    print(f"[compile] 微程序共 {len(program_insts)} 条指令")

    # 2b. Overlay split: 超过 IRAM 容量时切分为多段动态加载
    IRAM_LIMIT = 4096
    overlay_result = overlay_split_pass(program_insts, max_phase_size=IRAM_LIMIT)
    if overlay_result["needs_overlay"]:
        n_segs = 1 + len(overlay_result["overlays"])
        boot_len = len(overlay_result["bootstrap"])
        ov_lens = [len(o["instructions"]) for o in overlay_result["overlays"]]
        print(f"[compile] Overlay split: {len(program_insts)} 条 → {n_segs} 段 "
              f"(bootstrap={boot_len}, overlays={ov_lens})")
        # 写出 overlay 段数据（供推理驱动加载到 L2）
        import struct as _st
        overlay_dir = output_dir / "overlays"
        overlay_dir.mkdir(exist_ok=True)
        for ov in overlay_result["overlays"]:
            ov_path = overlay_dir / f"overlay_{ov['overlay_id']}.bin"
            ov_data = _st.pack(f"<{len(ov['instructions'])}I", *ov['instructions'])
            ov_path.write_bytes(ov_data)
            print(f"[compile] 写出 {ov_path} ({len(ov['instructions'])} 条指令)")
        # bootstrap 作为主程序写入 .pllu
        program_insts = overlay_result["bootstrap"]
    else:
        print(f"[compile] 无需 overlay (指令数 {len(program_insts)} ≤ {IRAM_LIMIT})")

    # 3. 生成 RoPE 表
    print("[compile] 生成 RoPE cos/sin 预计算表...")
    cos_table, sin_table = _generate_model_rope_tables(
        config, max_seq_len=max_seq_len, head_dim=head_dim, rope_dim=rope_dim)

    # 4. 写出 model.pllu
    compiler_model = CompilerModel(
        header=header,
        programs=[CompilerProgram(prog_type=0, instructions=program_insts)],
        cos_table=cos_table,
        sin_table=sin_table,
    )
    pllu_path = output_dir / "model.pllu"
    PlluWriter.write(compiler_model, pllu_path)
    print(f"[compile] 写出 {pllu_path} ({pllu_path.stat().st_size} bytes)")

    # 5. 导出层权重
    weights_bin, gamma_info = _export_weights_fp16(hf_model, layer_prefix=paths["layer_prefix"])
    weights_path = output_dir / "weights.bin"
    weights_path.write_bytes(weights_bin)
    print(f"[compile] 写出 {weights_path} ({len(weights_bin)} bytes)")
    if gamma_info["gamma_offsets"]:
        print(f"[compile] gamma 偏移: {gamma_info['gamma_offsets']}")

    # 6. 导出 embedding 表
    embed = paths["embed_tokens"].weight.detach().cpu().to(torch.float16).numpy()
    embed_path = output_dir / "embed.npy"
    np.save(embed_path, embed)
    print(f"[compile] 写出 {embed_path} ({embed.shape}, {embed.dtype})")

    # 7. 导出 LM Head
    lm_head = paths["lm_head"].weight.detach().cpu().to(torch.float16).numpy()
    lm_head_path = output_dir / "lm_head.npy"
    np.save(lm_head_path, lm_head)
    print(f"[compile] 写出 {lm_head_path} ({lm_head.shape}, {lm_head.dtype})")

    # 7b. 导出 final norm 权重
    final_norm_module = paths["final_norm"]
    final_norm = final_norm_module.weight.detach().cpu().to(torch.float16).numpy()
    final_norm_path = output_dir / "final_norm.npy"
    np.save(final_norm_path, final_norm)
    print(f"[compile] 写出 {final_norm_path} ({final_norm.shape}, {final_norm.dtype})")
    # LayerNorm 有 bias，一并导出
    if hasattr(final_norm_module, "bias") and final_norm_module.bias is not None:
        final_norm_bias = final_norm_module.bias.detach().cpu().to(torch.float16).numpy()
        final_norm_bias_path = output_dir / "final_norm_bias.npy"
        np.save(final_norm_bias_path, final_norm_bias)
        print(f"[compile] 写出 {final_norm_bias_path} ({final_norm_bias.shape})")

    # 8. 生成层参数表 (含 KV cache 参数)
    projections = _get_projections_for_model(
        model_type, hidden_size, ffn_dim,
        num_kv_heads=num_kv_heads, head_dim=head_dim)
    # 从 weight_manifest 动态推断 bias_dims（有些模型无 bias，如 llama/SmolLM2）
    manifest = gamma_info.get("weight_manifest", [])
    manifest_map = {e["name"]: e["shape"] for e in manifest}
    # 按 dma_bias_order 检查实际是否存在；带 :q/:k/:v 后缀的名字匹配基名
    _candidate_bias_names = _bias_names_for_model({"model_name": model_type})

    def _bias_exists(name: str) -> bool:
        if name in manifest_map:
            return True
        base = name.split(":")[0]
        return base in manifest_map

    def _bias_dim(name: str) -> int:
        if name in manifest_map:
            return manifest_map[name][0]
        base = name.split(":")[0]
        if base in manifest_map:
            total = manifest_map[base][0]
            suffix = name.split(":")[-1] if ":" in name else ""
            if suffix in ("q", "k", "v"):
                n_heads = {"q": num_heads, "k": num_kv_heads, "v": num_kv_heads}
                return n_heads[suffix] * head_dim
            return total
        return 0

    _actual_bias_names = [n for n in _candidate_bias_names if _bias_exists(n)]
    bias_dims = [_bias_dim(n) for n in _actual_bias_names]
    num_pllus_for_param = 64  # HF 模型使用 64 PLLU
    # KV cache max_seq_len 受 L2 容量限制 (6MB)
    # total_bytes = num_layers * num_kv_heads * 2 * kv_max_seq * head_dim * 2
    from pllu_compiler.core.l2_layout import L2Layout as _L2Compile
    _l2c = _L2Compile()
    per_token_bytes = num_layers * num_kv_heads * 2 * head_dim * 2
    kv_max_seq = max_seq_len
    if per_token_bytes > 0:
        kv_max_seq = min(max_seq_len, _l2c.kv_cache_size // per_token_bytes)
    if kv_max_seq < max_seq_len:
        print(f"[compile] KV cache max_seq_len: {max_seq_len} → {kv_max_seq} "
              f"(L2 KV cache {_l2c.kv_cache_size // 1024}KB)")
    kv_model_config = {
        "num_kv_heads": num_kv_heads,
        "head_dim": head_dim,
        "max_seq_len": kv_max_seq,
        "num_layers": num_layers,
    }
    layer_params = _generate_new_param_table(
        projections, precision=header.quant_type,
        num_pllus=num_pllus_for_param,
        gamma_offsets=gamma_info["gamma_offsets"],
        bias_dims=bias_dims,
        model_config=kv_model_config,
        projection_dma_base_sel=projection_dma_base_sel,
        weight_window_starts=weight_window_starts)
    print(f"[compile] 参数表: {len(projections)} 个投影, "
          f"{len(bias_dims)} 个 bias, KV heads={num_kv_heads}, head_dim={head_dim}")
    params_path = output_dir / "layer_params.bin"
    params_path.write_bytes(layer_params)
    print(f"[compile] 写出 {params_path} ({len(layer_params)} bytes)")

    # 9. 写出 metadata.json
    # 构造 dma_projection_order：从 _projection_names_for_model 推断
    _meta_tmp = {
        "model_name": model_type,
        "hidden_dim": hidden_size,
        "ffn_dim": ffn_dim,
        "num_kv_heads": num_kv_heads,
        "head_dim": head_dim,
    }
    dma_projection_order = _projection_names_for_model(_meta_tmp)
    dma_gamma_order = _gamma_names_for_model(_meta_tmp)
    # dma_bias_order 使用实际存在于 manifest 的 bias 名字（过滤掉模型无 bias 的情况）
    # 注意: 必须始终写入（即使是空列表），以区分「新编译无 bias」和「旧编译无此字段」
    dma_bias_order = _actual_bias_names
    metadata = _build_metadata(header, len(single_layer_insts),
                               verify_target=verify_target,
                               num_pllus=num_pllus,
                               has_attention=(num_kv_heads > 0),
                               weight_manifest=gamma_info.get("weight_manifest"),
                               dma_projection_order=dma_projection_order,
                               dma_gamma_order=dma_gamma_order,
                               dma_bias_order=dma_bias_order,
                               projection_dma_base_sel=projection_dma_base_sel,
                               weight_window_starts=weight_window_starts)
    if model_type == "gpt_neox":
        metadata["parallel_residual"] = bool(getattr(layer, "use_parallel_residual", False))
    # 记录 KV cache 有效 max_seq_len (可能被 L2 容量截断)
    if kv_max_seq != max_seq_len:
        metadata["kv_max_seq_len"] = kv_max_seq
    # 记录 overlay 信息
    if overlay_result["needs_overlay"]:
        metadata["overlay"] = {
            "bootstrap_size": len(overlay_result["bootstrap"]),
            "segments": [
                {"overlay_id": o["overlay_id"], "size": len(o["instructions"])}
                for o in overlay_result["overlays"]
            ],
        }
    # 记录 norm eps (不同模型不同: Qwen=1e-6, Llama/SmolLM2=1e-5, GPT-NeoX=1e-5)
    norm_eps = getattr(config, "rms_norm_eps",
                       getattr(config, "layer_norm_eps",
                               getattr(config, "layer_norm_epsilon", 1e-6)))
    metadata["norm_eps"] = float(norm_eps)

    # 记录 RoPE base theta (不同模型可能不同，Qwen2.5 用 1e6)
    metadata["rope_theta"] = _extract_rope_base(config)
    meta_path = output_dir / "metadata.json"
    meta_path.write_text(json.dumps(metadata, indent=2, ensure_ascii=False) + "\n")
    print(f"[compile] 写出 {meta_path}")

    print(f"\n[compile] 完成! 输出目录: {output_dir}")


# ============================================================
# CLI 入口
# ============================================================

def main():
    parser = argparse.ArgumentParser(
        description="PLLU-T1 离线模型编译器: 将模型编译为 .pllu + 权重文件",
    )
    parser.add_argument(
        "--model", required=True,
        help="模型来源: 'tiny' (内置微型模型) 或 HuggingFace model ID (如 Qwen/Qwen2.5-0.5B)",
    )
    parser.add_argument(
        "--output", required=True, type=Path,
        help="输出目录路径",
    )
    parser.add_argument(
        "--target", choices=["asic", "fpga", "sim"], default="sim",
        help="静态验证目标平台（默认: sim，允许先放宽 IRAM 约束做功能验证）",
    )
    parser.add_argument(
        "--num-pllus", type=int, default=None,
        help="仅 tiny 模型使用：指定编译时的 PLLU 数量（如 RTL sim 用 4，默认按模型规模自动选择）",
    )
    args = parser.parse_args()

    output_dir = args.output.resolve()
    output_dir.mkdir(parents=True, exist_ok=True)

    if args.model == "tiny":
        compile_tiny(
            output_dir,
            verify_target=args.target,
            num_pllus=args.num_pllus,
        )
    else:
        if args.num_pllus is not None:
            raise ValueError("--num-pllus 当前仅支持 --model tiny")
        compile_hf(args.model, output_dir, verify_target=args.target)


if __name__ == "__main__":
    main()
