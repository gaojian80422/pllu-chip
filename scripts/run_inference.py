#!/usr/bin/env python3
"""PLLU 推理驱动: 加载编译产物, 在仿真器中执行 token-by-token 推理。

用法:
    # 先编译 tiny 模型
    unset PYTHONPATH && source compiler/.venv311/bin/activate
    python scripts/compile_model.py --model tiny --output /tmp/tiny_compiled/

    # 执行推理
    python scripts/run_inference.py --model-dir /tmp/tiny_compiled/ --prompt "hi" --max-tokens 3

工作流:
  1. 加载 .pllu (微程序), weights.bin, embed.npy, lm_head.npy, metadata.json
  2. 初始化 Tile 仿真器 (8 PLLUs for tiny, 64 for full model)
  3. Token 循环: embed → 写入 L1 → tile.run() → 读 L1 → LM Head → 采样
  4. 输出生成文本

注意:
  编译器产出的微程序是自治的 (LOOP_START/LOOP_END 包裹多层)。
  推理驱动负责:
    - 初始化寄存器 (R1=pllu_id, R2=position, R3-R5=L1 slot 指针)
    - 预加载权重到 L1 (DMA 或直接写入)
    - 预加载 LUT 表到 L1
    - 每 token 写入 embedding 数据到 L1
    - 运行后从 L1 读取隐状态
"""

import argparse
import json
import struct
import sys
import time
from pathlib import Path

import numpy as np

# 确保项目根目录在 sys.path
_PROJECT_ROOT = Path(__file__).resolve().parent.parent
if str(_PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(_PROJECT_ROOT))

from pllu_compiler.core.l1_layout import L1Layout, _WEIGHT_BYTES_PER_K, ParamTableLayout, aligned_slice_bytes
from pllu_compiler.core.attention_layout import kv_head_for_pllu
from pllu_compiler.core.parallel_residual_layout import (
    PARALLEL_REFRESH_SLOT1_MARKER,
    PARALLEL_REFRESH_SLOT2_MARKER,
    parallel_refresh_slot_offset,
)
from sim.tile import Tile
from sim.isa import decode, Opcode
from sim.lut import make_sigmoid_table, make_gelu_gate_table


# ============================================================
# .pllu 文件解析 (仅提取微程序 + RoPE, 跳过权重段)
# ============================================================

def load_pllu_program(pllu_path: Path) -> dict:
    """解析 .pllu 文件, 提取微程序和 RoPE 表。

    不使用 PlluModelLoader (它会尝试解析权重段, 但编译产物中
    权重是独立文件 weights.bin, .pllu 中可能没有权重数据)。

    Returns:
        dict with keys:
            header: dict of model params
            instructions: list[int] (32-bit ISA words)
            cos_table: ndarray or None
            sin_table: ndarray or None
    """
    data = pllu_path.read_bytes()
    if len(data) < 256:
        raise ValueError(f".pllu 文件过小: {len(data)} < 256 bytes")

    # Header
    magic = data[0:4]
    if magic != b"PLLU":
        raise ValueError(f"无效 magic: {magic!r}")

    model_name = data[6:70].split(b"\x00", 1)[0].decode("utf-8")
    (num_layers, hidden_dim, num_heads, num_kv_heads,
     head_dim) = struct.unpack_from("<5H", data, 70)
    ffn_dim, vocab_size = struct.unpack_from("<II", data, 80)
    quant_type = data[88]
    rope_dim, = struct.unpack_from("<H", data, 92)
    max_seq_len, = struct.unpack_from("<I", data, 94)

    header = {
        "model_name": model_name,
        "num_layers": num_layers,
        "hidden_dim": hidden_dim,
        "num_heads": num_heads,
        "num_kv_heads": num_kv_heads,
        "head_dim": head_dim,
        "ffn_dim": ffn_dim,
        "vocab_size": vocab_size,
        "quant_type": quant_type,
        "rope_dim": rope_dim,
        "max_seq_len": max_seq_len,
    }

    # Microprogram
    offset = 256
    num_programs, = struct.unpack_from("<H", data, offset)
    offset += 2

    instructions = []
    for _ in range(num_programs):
        prog_type = data[offset]
        offset += 1
        length, = struct.unpack_from("<H", data, offset)
        offset += 2
        insts = list(struct.unpack_from(f"<{length}I", data, offset))
        offset += length * 4
        if not instructions:  # 取第一个程序
            instructions = insts

    # RoPE tables
    cos_table = None
    sin_table = None
    if rope_dim > 0 and max_seq_len > 0:
        table_size = max_seq_len * rope_dim
        if offset + table_size * 4 <= len(data):  # cos + sin
            cos_table = np.frombuffer(
                data, dtype=np.float16, count=table_size, offset=offset,
            ).reshape(max_seq_len, rope_dim).copy()
            offset += table_size * 2
            sin_table = np.frombuffer(
                data, dtype=np.float16, count=table_size, offset=offset,
            ).reshape(max_seq_len, rope_dim).copy()
            offset += table_size * 2

    return {
        "header": header,
        "instructions": instructions,
        "cos_table": cos_table,
        "sin_table": sin_table,
    }


# ============================================================
# 编译产物加载
# ============================================================

def load_compiled_model(model_dir: Path) -> dict:
    """加载编译输出目录中的全部产物。

    Returns:
        dict with keys: meta, instructions, cos_table, sin_table,
                       weights, embed, lm_head, layer_params
    """
    model_dir = Path(model_dir)

    meta = json.loads((model_dir / "metadata.json").read_text())
    pllu_data = load_pllu_program(model_dir / "model.pllu")
    weights = (model_dir / "weights.bin").read_bytes()
    embed = np.load(model_dir / "embed.npy")
    lm_head = np.load(model_dir / "lm_head.npy")
    layer_params = (model_dir / "layer_params.bin").read_bytes()
    final_norm_path = model_dir / "final_norm.npy"
    final_norm = np.load(final_norm_path) if final_norm_path.exists() else None
    final_norm_bias_path = model_dir / "final_norm_bias.npy"
    final_norm_bias = np.load(final_norm_bias_path) if final_norm_bias_path.exists() else None

    # 加载 overlay 段（如果存在）
    overlay_segments = []
    if "overlay" in meta:
        overlay_dir = model_dir / "overlays"
        for seg_info in meta["overlay"]["segments"]:
            ov_path = overlay_dir / f"overlay_{seg_info['overlay_id']}.bin"
            ov_data = ov_path.read_bytes()
            ov_insts = list(struct.unpack(f"<{seg_info['size']}I", ov_data))
            overlay_segments.append({
                "overlay_id": seg_info["overlay_id"],
                "instructions": ov_insts,
            })
        print(f"[inference] Overlay: bootstrap={meta['overlay']['bootstrap_size']} 条 + "
              f"{len(overlay_segments)} overlay 段")

    return {
        "meta": meta,
        "instructions": pllu_data["instructions"],
        "cos_table": pllu_data["cos_table"],
        "sin_table": pllu_data["sin_table"],
        "weights": weights,
        "embed": embed,
        "lm_head": lm_head,
        "final_norm": final_norm,
        "final_norm_bias": final_norm_bias,
        "layer_params": layer_params,
        "overlay_segments": overlay_segments,
    }


# ============================================================
# L1 布局常量 (编译器寄存器约定)
# ============================================================

# 编译器寄存器约定 (新 lowering):
#   R3 = 0x3F00  (参数表基地址, LOAD_L1 以 2B word 寻址 → L1[0x7E00])
#   R5 = 0       (输出基地址 → L1[0x0000])
#   R8 = weight L1 地址 (由 init 序列 LOAD_IMM 设定)
#   R9 = activation L1 地址 (由 init 序列 LOAD_IMM 设定)
# L1 地址 = slot * 16 bytes
#
# 注: MAC_START 使用 R8(weight_addr) 和 R9(input_addr) 的值作为 slot 号,
#     然后乘以 16 得到 L1 字节地址。

SLOT_ACT_INPUT = 16    # R9=16: MAC 激活输入地址
_LUT_LAYOUT = L1Layout()

# L1 字节地址
ADDR_LUT = _LUT_LAYOUT.lut_start        # 0x7000，具体每张表的地址由 lut_addr_for() 派生
ADDR_LAYER_PARAMS = 0x7E00              # 层参数表固定地址
ADDR_ROPE_COS = 0x7A00                  # RoPE cos[position] 预写入 (128B = 64×FP16)
ADDR_ROPE_SIN = 0x7A80                  # RoPE sin[position] 预写入 (128B = 64×FP16)

# --- 新 lowering 寄存器约定 ---
# R3 = 参数表基地址 (0x3F00 = 0x7E00 / 2，LOAD_L1 以 2B word 寻址)
# R8 = weight L1 地址 (由 init 序列设 LOAD_IMM R8, 0x200 → L1[0x2000])
# R9 = activation L1 地址 (由 init 序列设 LOAD_IMM R9, 0x100 → L1[0x1000])
# R5 = 数据/输出 (默认 0 → L1[0x0000])
NEW_R3_PARAM_BASE = 0x3F00    # 参数表基地址 (LOAD_L1 word 寻址)


# ============================================================
# LUT 表生成
# ============================================================

def make_lut_l1_data(table: np.ndarray, range_min: float,
                     range_max: float) -> bytes:
    """将 LUT 表打包为 L1 存储格式。

    格式: range_min(4B FP32) + range_max(4B FP32) + range_inv(4B FP32) +
    entries(N*2B FP16)。
    """
    range_inv = np.float32(1.0 / (range_max - range_min))
    header = np.array([range_min, range_max, range_inv], dtype=np.float32)
    full_data = table.astype(np.float16)
    return header.tobytes() + full_data.tobytes()


def make_rsqrt_lut_data(n_entries: int = 256,
                        range_min: float = 1.0,
                        range_max: float = 4.0) -> bytes:
    """生成 reciprocal sqrt LUT 的 L1 数据 (用于 RMSNorm)。

    RMSNorm lowering 会先把正 FP16 标量规范化到 [1, 4) mantissa 域，
    再用 LUT 近似 rsqrt，最后把原指数的一半补回。
    这样可以避免直接在 [1e-5, 100] 线性采样时，小值段分辨率过差。
    """
    x = np.linspace(range_min, range_max, n_entries, dtype=np.float32)
    y = (1.0 / np.sqrt(x)).astype(np.float16)
    return make_lut_l1_data(y, range_min, range_max)


def make_rsqrt_lut_tuple(n: int = 256, x_min: float = 1.0,
                          x_max: float = 4.0) -> tuple:
    """生成 normalized-rsqrt LUT 表元组 (用于预加载)。"""
    x = np.linspace(x_min, x_max, n, dtype=np.float32)
    y = (1.0 / np.sqrt(x)).astype(np.float16)
    return y, x_min, x_max


def make_exp_lut_tuple(n: int = 256, x_min: float = -17.0,
                        x_max: float = 11.0) -> tuple:
    """生成 exp LUT 表元组 (用于 softmax)。"""
    x = np.linspace(x_min, x_max, n, dtype=np.float64)
    y = np.clip(np.exp(x), 0, 65504).astype(np.float16)
    return y, x_min, x_max


def make_reciprocal_lut_tuple(n: int = 256, x_min: float = 1.0,
                               x_max: float = 2.0) -> tuple:
    """生成 reciprocal LUT 表元组。

    范围 [1.0, 2.0): 配合 FP16 指数归一化使用。
    任意 FP16 正数先归一化到 [1.0, 2.0) (提取尾数),
    在此范围上查表得到高精度 reciprocal, 再调回原指数。
    """
    x = np.linspace(x_min, x_max, n, dtype=np.float64)
    y = (1.0 / x).astype(np.float16)
    return y, x_min, x_max


def get_lut_sequence_for_model(model_name: str) -> list:
    """返回一个 decoder layer 内 SET_LUT 的调用顺序。

    编译器为每种模型生成固定顺序的 SET_LUT 指令:
      - tiny:  rsqrt, sigmoid (2 per layer)
      - qwen2: rsqrt, exp, reciprocal, rsqrt, sigmoid (5 per layer)
      - 其他:  默认与 qwen2 相同 (完整 Transformer decoder)

    返回值: [(table, range_min, range_max), ...] 列表
    """
    rsqrt = make_rsqrt_lut_tuple()
    sigmoid_table, sigmoid_min, sigmoid_max = make_sigmoid_table()
    sigmoid = (sigmoid_table, sigmoid_min, sigmoid_max)
    exp = make_exp_lut_tuple()
    recip = make_reciprocal_lut_tuple()

    gelu_gate_table, gelu_gate_min, gelu_gate_max = make_gelu_gate_table()
    gelu_gate = (gelu_gate_table, gelu_gate_min, gelu_gate_max)

    if model_name == "tiny":
        return [rsqrt, sigmoid]
    elif model_name == "gpt_neox":
        # GPTNeoX (Pythia): LayerNorm1, softmax(exp+recip), LayerNorm2, gelu_gate
        # LayerNorm 内部也用 rsqrt LUT, GELU(x) = x * gelu_gate(x)
        return [rsqrt, exp, recip, rsqrt, gelu_gate]
    else:
        # 完整 Transformer decoder: RMSNorm1, softmax(exp+recip), RMSNorm2, sigmoid
        # SiLU(x) = x * sigmoid(x)，由微程序在 LUT_EXEC 后乘法实现
        return [rsqrt, exp, recip, rsqrt, sigmoid]


def get_lut_bytes_sequence_for_model(model_name: str) -> list[bytes]:
    """返回模型对应的 LUT 字节序列，顺序与微程序中的 SET_LUT 一致。"""
    return [
        make_lut_l1_data(table, x_min, x_max)
        for table, x_min, x_max in get_lut_sequence_for_model(model_name)
    ]


# ============================================================
# 权重分片 (per-PLLU tensor parallel)
# ============================================================

def _describe_layer_weights(meta: dict) -> list:
    """返回单层权重的描述列表: [(name, shape), ...] 按 sorted key 排列。

    优先从 meta["weight_manifest"] 读取（新编译产物），
    不存在时退回硬编码逻辑（旧编译产物向后兼容）。

    Returns:
        [(param_name, (dim0, dim1, ...)), ...] 排序后列表
    """
    # 新编译产物: 从 weight_manifest 直接读取
    manifest = meta.get("weight_manifest")
    if manifest is not None:
        return [(entry["name"], tuple(entry["shape"])) for entry in manifest]

    # 旧编译产物 fallback: 硬编码模型结构
    model_name = meta["model_name"]
    hidden = meta["hidden_dim"]
    ffn = meta["ffn_dim"]
    num_kv_heads = meta.get("num_kv_heads", meta.get("num_heads", 1))
    head_dim = meta.get("head_dim", hidden // max(meta.get("num_heads", 1), 1))
    kv_dim = num_kv_heads * head_dim

    if model_name == "tiny":
        # TinyTransformerLayer: norm + gate_proj + down_proj
        # sorted keys: down_proj.weight, gate_proj.weight, norm.weight
        return [
            ("down_proj.weight", (hidden, ffn)),
            ("gate_proj.weight", (ffn, hidden)),
            ("norm.weight", (hidden,)),
        ]
    else:
        # Qwen2/通用 Transformer decoder layer (含 q/k/v bias)
        # sorted keys under layers.N.:
        return [
            ("input_layernorm.weight", (hidden,)),
            ("mlp.down_proj.weight", (hidden, ffn)),
            ("mlp.gate_proj.weight", (ffn, hidden)),
            ("mlp.up_proj.weight", (ffn, hidden)),
            ("post_attention_layernorm.weight", (hidden,)),
            ("self_attn.k_proj.bias", (kv_dim,)),
            ("self_attn.k_proj.weight", (kv_dim, hidden)),
            ("self_attn.o_proj.weight", (hidden, hidden)),
            ("self_attn.q_proj.bias", (hidden,)),
            ("self_attn.q_proj.weight", (hidden, hidden)),
            ("self_attn.v_proj.bias", (kv_dim,)),
            ("self_attn.v_proj.weight", (kv_dim, hidden)),
        ]


def _projection_names_for_model(meta: dict) -> list[str]:
    """返回新 lowering 运行时实际 DMA 读取的投影顺序。

    优先从 meta["dma_projection_order"] 读取（新编译产物），
    不存在时退回硬编码逻辑（旧编译产物向后兼容）。
    """
    # 新编译产物: 从 dma_projection_order 直接读取
    dma_order = meta.get("dma_projection_order")
    if dma_order is not None:
        return list(dma_order)

    # 旧编译产物 fallback: 硬编码投影顺序
    if meta["model_name"] == "tiny":
        return ["gate_proj.weight", "down_proj.weight"]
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
    """返回新 lowering 运行时需要单独 DMA 的 gamma 顺序。

    优先从 meta["dma_gamma_order"] 读取（新编译产物），
    不存在时退回硬编码逻辑（旧编译产物向后兼容）。
    """
    # 新编译产物: 从 dma_gamma_order 直接读取（顺序与参数表槽位对应）
    dma_gamma = meta.get("dma_gamma_order")
    if dma_gamma is not None:
        return list(dma_gamma)

    # 旧编译产物 fallback
    if meta["model_name"] == "tiny":
        return ["norm.weight"]
    return [
        "input_layernorm.weight",
        "post_attention_layernorm.weight",
    ]


def _bias_names_for_model(meta: dict) -> list[str]:
    """返回新 lowering 运行时需要单独 DMA 的 bias 顺序。

    优先从 meta["dma_bias_order"] 读取（新编译产物），
    不存在时退回硬编码逻辑（旧编译产物向后兼容）。

    注意: bias 的 DMA 顺序（q/k/v）与 sorted key 顺序（k/q/v）不同，
    因此必须从编译器写入的 dma_bias_order 读取，不能从 weight_manifest 推断。
    """
    # 新编译产物: 从 dma_bias_order 直接读取（顺序与参数表槽位对应）
    dma_bias = meta.get("dma_bias_order")
    if dma_bias is not None:
        return list(dma_bias)

    # 旧编译产物 fallback
    if meta["model_name"] == "tiny":
        return []
    return [
        "self_attn.q_proj.bias",
        "self_attn.k_proj.bias",
        "self_attn.v_proj.bias",
    ]


def _unpack_layer_weights(layer_weights: np.ndarray, meta: dict) -> dict[str, np.ndarray]:
    """按导出顺序解析单层 flat 权重为命名字典。"""
    desc = _describe_layer_weights(meta)
    offset = 0
    tensors: dict[str, np.ndarray] = {}
    for name, shape in desc:
        n_elements = 1
        for d in shape:
            n_elements *= d
        param = layer_weights[offset:offset + n_elements]
        offset += n_elements
        if len(shape) == 1:
            tensors[name] = param.copy()
        else:
            tensors[name] = param.reshape(shape).copy()
    return tensors


def _packed_matrix_bytes(shape: tuple[int, int], precision: int, num_pllus: int) -> int:
    """计算单个投影在单个 PLLU DRAM 中的打包字节数。"""
    out_dim, in_dim = shape
    assert out_dim % num_pllus == 0, (
        f"输出维度 {out_dim} 不能被 num_pllus={num_pllus} 整除"
    )
    local_out = out_dim // num_pllus
    m_tiles = (local_out + 7) // 8
    return m_tiles * in_dim * _WEIGHT_BYTES_PER_K[precision]


# _aligned_slice_bytes → 已迁移到 pllu_compiler.core.l1_layout.aligned_slice_bytes
_aligned_slice_bytes = aligned_slice_bytes


def _resolve_virtual_weight(name: str, shape_map: dict, meta: dict) -> tuple:
    """解析虚拟权重名（含 :q/:k/:v 后缀）为实际 shape。

    对于 fused QKV (如 'attention.query_key_value.weight:q')，
    从基础权重形状中切分出对应的 Q/K/V 部分。
    """
    if ":" not in name:
        return shape_map[name]
    base_name, suffix = name.rsplit(":", 1)
    base_shape = shape_map[base_name]
    hidden_dim = meta["hidden_dim"]
    num_heads = meta.get("num_heads", 1)
    num_kv_heads = meta.get("num_kv_heads", num_heads)
    head_dim = meta.get("head_dim", hidden_dim // max(num_heads, 1))
    kv_dim = num_kv_heads * head_dim
    if suffix == "q":
        return (hidden_dim, base_shape[1]) if len(base_shape) == 2 else (hidden_dim,)
    elif suffix in ("k", "v"):
        return (kv_dim, base_shape[1]) if len(base_shape) == 2 else (kv_dim,)
    return base_shape


def _packed_pllu_layer_size(meta: dict, num_pllus: int, precision: int) -> int:
    """计算单层在单个 PLLU DRAM 中的总字节数（gamma + bias + 投影）。"""
    shape_map = dict(_describe_layer_weights(meta))
    total = 0
    for _ in _gamma_names_for_model(meta):
        local_dim = meta["hidden_dim"] // num_pllus
        total += _aligned_slice_bytes(local_dim)
    for name in _bias_names_for_model(meta):
        shape = _resolve_virtual_weight(name, shape_map, meta)
        bias_dim = shape[0]
        assert bias_dim % num_pllus == 0, (
            f"{name} 长度 {bias_dim} 不能被 num_pllus={num_pllus} 整除"
        )
        total += _aligned_slice_bytes(bias_dim // num_pllus)
    for name in _projection_names_for_model(meta):
        shape = _resolve_virtual_weight(name, shape_map, meta)
        assert len(shape) == 2, f"{name} 不是 2D 权重矩阵"
        total += _packed_matrix_bytes(shape, precision, num_pllus)
    return total


def _get_virtual_tensor(name: str, tensors: dict, meta: dict) -> np.ndarray:
    """获取虚拟权重张量（处理 fused QKV 的 :q/:k/:v 后缀）。

    GPT-NeoX 的 fused QKV 权重按 per-head interleave 排列:
      [Q_h0|K_h0|V_h0|Q_h1|K_h1|V_h1|...]
    即 reshape 为 [num_heads, 3*head_dim, ...] 后，Q=[:, :hd], K=[:, hd:2hd], V=[:, 2hd:]。
    """
    if ":" not in name:
        return tensors[name]
    base_name, suffix = name.rsplit(":", 1)
    base = tensors[base_name]
    hidden_dim = meta["hidden_dim"]
    num_heads = meta.get("num_heads", 1)
    num_kv_heads = meta.get("num_kv_heads", num_heads)
    head_dim = meta.get("head_dim", hidden_dim // max(num_heads, 1))
    kv_dim = num_kv_heads * head_dim
    model_name = meta.get("model_name", "")

    if model_name == "gpt_neox":
        if base.ndim == 1:
            # bias: [3*H] → reshape [num_heads, 3*head_dim]
            reshaped = base.reshape(num_heads, 3 * head_dim)
            if suffix == "q":
                return reshaped[:, :head_dim].reshape(-1)
            elif suffix == "k":
                return reshaped[:num_kv_heads, head_dim:2*head_dim].reshape(-1)
            elif suffix == "v":
                return reshaped[:num_kv_heads, 2*head_dim:].reshape(-1)
        else:
            # weight: [3*H, K] → reshape [num_heads, 3*head_dim, K]
            reshaped = base.reshape(num_heads, 3 * head_dim, -1)
            if suffix == "q":
                return reshaped[:, :head_dim, :].reshape(hidden_dim, -1)
            elif suffix == "k":
                return reshaped[:num_kv_heads, head_dim:2*head_dim, :].reshape(kv_dim, -1)
            elif suffix == "v":
                return reshaped[:num_kv_heads, 2*head_dim:, :].reshape(kv_dim, -1)
        return base

    # 默认: 简单 stacked 拆分 [Q_all|K_all|V_all]
    if suffix == "q":
        return base[:hidden_dim] if base.ndim == 1 else base[:hidden_dim, :]
    elif suffix == "k":
        return base[hidden_dim:hidden_dim + kv_dim] if base.ndim == 1 else base[hidden_dim:hidden_dim + kv_dim, :]
    elif suffix == "v":
        return base[hidden_dim + kv_dim:hidden_dim + 2 * kv_dim] if base.ndim == 1 else base[hidden_dim + kv_dim:hidden_dim + 2 * kv_dim, :]
    return base


def _pack_pllu_dram_weights(
    layer_weights: np.ndarray,
    meta: dict,
    pllu_id: int,
    num_pllus: int,
) -> bytes:
    """为新 lowering 生成 PLLU 的 DRAM 权重数据 (MAC 格式)。

    新 lowering 通过 DMA 从 DRAM 加载权重到 L1，MAC 从 L1 读取。
    DRAM 布局必须与参数表 `weight_offset[i]` 的投影顺序一致：
      tiny: gate_proj → down_proj
      qwen: q → k → v → o → gate → up → down

    MAC 格式: (k_count, 8, 8) FP16，其中 k_count = in_dim / 8。
    mac_w[k, i, j] = W[i, k*8 + j]  (i=输出行, k=K步, j=步内列)

    实际权重切片 (local_out, in_dim) 不足 8 行的用零填充到 8 行。
    gamma/bias 切片按 per-PLLU local slice 切分后放在所有投影之前，并按 16B 对齐。

    Args:
        layer_weights: 单层全部权重 FP16 flat array
        meta: 模型元数据
        pllu_id: PLLU 编号
        num_pllus: PLLU 总数

    Returns:
        该 PLLU 的 DRAM 权重字节数据
    """
    tensors = _unpack_layer_weights(layer_weights, meta)
    buf = bytearray()
    local_dim = meta["hidden_dim"] // num_pllus

    for name in _gamma_names_for_model(meta):
        gamma = tensors[name]
        assert gamma.ndim == 1, f"{name} 不是 1D gamma"
        start = pllu_id * local_dim
        end = start + local_dim
        gamma_slice = gamma[start:end].astype(np.float16)
        padded = np.zeros(_aligned_slice_bytes(local_dim) // 2, dtype=np.float16)
        padded[:local_dim] = gamma_slice
        buf.extend(padded.tobytes())

    for name in _bias_names_for_model(meta):
        bias = _get_virtual_tensor(name, tensors, meta)
        assert bias.ndim == 1, f"{name} 不是 1D bias"
        bias_dim = bias.shape[0]
        assert bias_dim % num_pllus == 0, (
            f"{name} 长度 {bias_dim} 不能被 num_pllus={num_pllus} 整除"
        )
        local_bias = bias_dim // num_pllus
        start = pllu_id * local_bias
        end = start + local_bias
        bias_slice = bias[start:end].astype(np.float16)
        padded = np.zeros(_aligned_slice_bytes(local_bias) // 2, dtype=np.float16)
        padded[:local_bias] = bias_slice
        buf.extend(padded.tobytes())

    for name in _projection_names_for_model(meta):
        w = _get_virtual_tensor(name, tensors, meta)
        assert w.ndim == 2, f"{name} 不是 2D 权重矩阵"
        out_dim, in_dim = w.shape
        assert out_dim % num_pllus == 0, (
            f"{name} 输出维度 {out_dim} 不能被 num_pllus={num_pllus} 整除"
        )
        local_out = out_dim // num_pllus
        start_row = pllu_id * local_out
        pllu_slice = w[start_row:start_row + local_out]  # (local_out, in_dim)

        # 按 M tile (8 行一块) 打包为 MAC 格式
        # DRAM 布局: [M_tile_0 | M_tile_1 | ...], 每个 tile = (k_count, 8, 8) FP16
        k_count = in_dim // 8
        m_tiles = (local_out + 7) // 8
        for mt in range(m_tiles):
            row_start = mt * 8
            row_end = min(row_start + 8, local_out)
            padded = np.zeros((8, in_dim), dtype=np.float16)
            padded[:row_end - row_start, :] = pllu_slice[row_start:row_end].astype(np.float16)
            # 重排: (8, in_dim) → (8, k_count, 8) → (k_count, 8, 8)
            mac_weights = padded.reshape(8, k_count, 8).transpose(1, 0, 2)
            buf.extend(mac_weights.tobytes())

    return bytes(buf)


def _layer_params_for_pllu(layer_params: bytes, meta: dict, pllu_id: int) -> bytes:
    """按 PLLU 定制 layer_params（KV head 偏移 + L2 输出基址）。"""
    table = bytearray(layer_params)
    from pllu_compiler.core.l2_layout import L2Layout
    l2 = L2Layout()
    output_base_units = l2.pllu_output_offset(pllu_id) // 16
    struct.pack_into(
        "<H", table, ParamTableLayout.OUTPUT_BASE_UNITS, output_base_units & 0xFFFF)

    num_kv_heads = int(meta.get("num_kv_heads", 0))
    head_dim = int(meta.get("head_dim", 0))
    num_heads = int(meta.get("num_heads", 0))
    if num_kv_heads > 0 and head_dim > 0 and num_heads > 0:
        kv_max_seq = int(meta.get("kv_max_seq_len", meta.get("max_seq_len", 0)))
        kv = l2.kv_cache_layout(
            num_kv_heads=num_kv_heads,
            head_dim=head_dim,
            max_seq_len=kv_max_seq,
            num_layers=max(int(meta.get("num_layers", 1)), 1),
        )
        kv_head = kv_head_for_pllu(pllu_id, num_heads=num_heads, num_kv_heads=num_kv_heads)
        k_offset_units = kv_head * kv["head_stride_units"]
        v_offset_units = k_offset_units + kv["v_offset_units"]
        struct.pack_into("<H", table, ParamTableLayout.KV_K_HEAD_OFFSET, k_offset_units & 0xFFFF)
        struct.pack_into("<H", table, ParamTableLayout.KV_V_HEAD_OFFSET, v_offset_units & 0xFFFF)
    return bytes(table)


# ============================================================
# Tile 初始化
# ============================================================

def _compiled_num_pllus(meta: dict) -> int:
    """返回编译产物声明的 PLLU 数量，缺省时回退到历史推断。"""
    return int(meta.get("num_pllus", 8 if meta["model_name"] == "tiny" else 64))


def _has_attention_runtime(meta: dict) -> bool:
    """返回运行时是否需要 attention 特殊数据流。"""
    if "has_attention" in meta:
        return bool(meta["has_attention"])
    return meta["model_name"] != "tiny" and int(meta.get("num_kv_heads", 0)) > 0


def _mesh_shape_for_num_pllus(num_pllus: int) -> tuple[int, int]:
    """为给定 PLLU 数量选择一个尽量接近正方形的 mesh 形状。"""
    if num_pllus <= 0:
        raise ValueError(f"invalid num_pllus: {num_pllus}")
    best_rows, best_cols = 1, num_pllus
    rows = 1
    while rows * rows <= num_pllus:
        if num_pllus % rows == 0:
            best_rows, best_cols = rows, num_pllus // rows
        rows += 1
    return best_rows, best_cols


def setup_tile(model: dict) -> Tile:
    """初始化 Tile 仿真器并加载微程序。"""
    meta = model["meta"]
    hidden_dim = meta["hidden_dim"]

    num_pllus = _compiled_num_pllus(meta)
    rows, cols = _mesh_shape_for_num_pllus(num_pllus)
    precision = meta.get("quant_type", 2)
    packed_layer_size = _packed_pllu_layer_size(meta, num_pllus, precision)
    dram_size = max(
        packed_layer_size * num_pllus * max(meta["num_layers"], 1) + 1024 * 1024,
        4 * 1024 * 1024,
    )

    tile = Tile(rows, cols, dram_size=dram_size)
    refresh_dims = {
        int(meta.get("hidden_dim", 0)),
        int(meta.get("ffn_dim", 0)),
    }
    extra_refresh = None
    if meta.get("model_name") == "gpt_neox" and meta.get("parallel_residual"):
        extra_refresh = {
            PARALLEL_REFRESH_SLOT1_MARKER: (
                int(meta.get("hidden_dim", 0)),
                parallel_refresh_slot_offset(
                    int(meta.get("hidden_dim", 0)),
                    int(meta.get("ffn_dim", 0)),
                    1,
                ),
            ),
            PARALLEL_REFRESH_SLOT2_MARKER: (
                int(meta.get("hidden_dim", 0)),
                parallel_refresh_slot_offset(
                    int(meta.get("hidden_dim", 0)),
                    int(meta.get("ffn_dim", 0)),
                    2,
                ),
            ),
        }
    tile.configure_input_refresh(
        vector_dims=refresh_dims,
        src_addr=0x0000,
        l2_base=0x000000,
        extra_markers=extra_refresh,
    )
    if _has_attention_runtime(meta) and meta.get("num_kv_heads", 0) > 0 and meta.get("head_dim", 0) > 0:
        tile.configure_attention_phase(
            num_heads=meta["num_heads"],
            num_kv_heads=meta["num_kv_heads"],
            head_dim=meta["head_dim"],
            src_addr=0x0000,
            input_l2_base=0x000000,
        )

    # 权重按 per-PLLU/per-layer 分片写入 DRAM。
    # attention 模型逐层执行时，RISC-V 每层更新 DMA_BASE_WEIGHT。
    weights_all = np.frombuffer(model["weights"], dtype=np.float16).copy()
    num_layers = meta["num_layers"]
    weight_per_layer = (
        len(weights_all) // num_layers if num_layers > 0 else 0)
    layer_stride = _packed_pllu_layer_size(meta, num_pllus, precision)
    layer_weights = [
        weights_all[layer_idx * weight_per_layer:(layer_idx + 1) * weight_per_layer]
        for layer_idx in range(num_layers)
    ]

    pllu_weight_bases = []
    pllu_dram_offset = 0
    weight_window_starts = list(meta.get("weight_window_starts", [0, 0, 0]))
    for i, pllu in enumerate(tile.pllus):
        pllu_weight_bases.append(pllu_dram_offset)
        for layer_idx, one_layer_weights in enumerate(layer_weights):
            dram_data = _pack_pllu_dram_weights(
                one_layer_weights, meta, pllu_id=i, num_pllus=num_pllus)
            tile.dram_write_block(
                pllu_dram_offset + layer_idx * layer_stride, dram_data)
        # 默认指向 layer 0，attention 路径会在逐层执行时更新。
        pllu.dma.set_base(0, pllu_dram_offset + weight_window_starts[0])  # base_sel=0 (WEIGHT)
        pllu_dram_offset += layer_stride * max(num_layers, 1)
    tile._weight_base_per_pllu = pllu_weight_bases
    tile._weight_layer_stride = layer_stride
    tile._weight_window_starts = weight_window_starts

    # 2. 加载微程序到所有 PLLU IRAM
    # 若有 overlay 段, 先预扩展 IRAM 到完整大小, 确保 CALL 目标不被
    # IRAM_SIZE 掩码截断 (子程序可能位于 overlay 区域)
    overlay_segments = model.get("overlay_segments", [])
    if overlay_segments:
        max_addr = len(model["instructions"])
        for seg in overlay_segments:
            seg_end = seg.get("load_addr", max_addr) + len(seg["instructions"])
            max_addr = max(max_addr, seg_end)
        for pllu in tile.pllus:
            if max_addr > pllu.sequencer.IRAM_SIZE:
                new_size = 1
                while new_size < max_addr:
                    new_size <<= 1
                pllu.sequencer.iram.extend([0] * (new_size - pllu.sequencer.IRAM_SIZE))
                pllu.sequencer.IRAM_SIZE = new_size
    tile.load_program(model["instructions"])

    # 2b. Overlay 段配置: 将编译产出的 overlay 段注册到 sequencer
    if overlay_segments:
        # 构建 overlay_id → instructions 映射
        _overlay_map = {
            seg["overlay_id"]: seg["instructions"]
            for seg in overlay_segments
        }

        def _make_overlay_callback(ov_map):
            """创建 overlay_load callback 闭包。"""
            def cb(l2_addr, length):
                # l2_addr 即 overlay_id（编码在段表中）
                return ov_map.get(l2_addr, [])
            return cb

        for pllu in tile.pllus:
            # 配置段表: 用 overlay_id 作为 l2_addr（回调内部按 id 查找）
            for seg in overlay_segments:
                oid = seg["overlay_id"]
                pllu.sequencer.overlay_table[oid] = {
                    "l2_addr": oid,
                    "length": len(seg["instructions"]),
                }
            # 注册 overlay_load 回调
            pllu.sequencer.callbacks["overlay_load"] = _make_overlay_callback(_overlay_map)

    # 3. 写 R1=pllu_id
    tile.write_pllu_ids()

    # 4. 写层参数表到各 PLLU 的 L1 (0x7E00)
    # 新/旧 lowering 参数表格式不同，但都写到同一地址
    layer_params_per_pllu = [
        _layer_params_for_pllu(model["layer_params"], meta, pllu_id=i)
        for i in range(len(tile.pllus))
    ]
    tile._layer_params_per_pllu = layer_params_per_pllu
    for i, pllu in enumerate(tile.pllus):
        # 写到两个 buffer (active 和 DMA 侧) 确保 SWAP_BUFFER 后仍可访问
        layer_params = layer_params_per_pllu[i]
        pllu.l1.write_block(ADDR_LAYER_PARAMS, layer_params)
        pllu.l1.write_block(ADDR_LAYER_PARAMS, layer_params,
                            is_dma=True)

    # 5. RoPE 表写入 L2
    if model["cos_table"] is not None:
        rope_bytes = (model["cos_table"].astype(np.float16).tobytes()
                      + model["sin_table"].astype(np.float16).tobytes())
        tile.l2.write_block(0x700000, rope_bytes)

    # 6. KV cache L2 零初始化 (attention 模型)
    # KV cache 区域: L2Layout.kv_cache_base=0x100000, size=6MB
    # 仅当模型携带 attention 参数 (num_kv_heads > 0) 时初始化
    from pllu_compiler.core.l2_layout import L2Layout
    _l2 = L2Layout()
    num_kv_heads = meta.get("num_kv_heads", 0)
    head_dim = meta.get("head_dim", 0)
    # 使用编译期截断后的 kv_max_seq_len (适配 L2 容量)
    max_seq_len = meta.get("kv_max_seq_len", meta.get("max_seq_len", 0))
    if _has_attention_runtime(meta) and num_kv_heads > 0 and head_dim > 0 and max_seq_len > 0:
        # K cache + V cache × num_layers，每个 token × head_dim FP16(2 字节)
        num_layers = meta["num_layers"]
        kv_per_layer = num_kv_heads * head_dim * max_seq_len * 2  # 字节，单 K 或 V
        total_kv = kv_per_layer * 2 * num_layers  # K + V，所有层
        # 不超过 L2 KV cache 区域上限
        zero_size = min(total_kv, _l2.kv_cache_size)
        tile.l2.write_block(_l2.kv_cache_base, bytes(zero_size))

    # 7. DMA_BASE_KV: 设置 base_sel=1 为 KV cache L2 基地址 (attention 模型)
    if _has_attention_runtime(meta) and num_kv_heads > 0 and head_dim > 0 and max_seq_len > 0:
        for pllu in tile.pllus:
            pllu.dma.set_base(1, _l2.kv_cache_base)  # DMA_BASE_KV = 0x100000

    # 7b. attention head buffer 基址（低地址 L2 scratch 区）
    tile._attention_headbuf_base_per_pllu = [
        _l2.attention_headbuf_offset(i) for i in range(len(tile.pllus))
    ]

    # 7c. DMA_BASE_ACT: 旧产物仍可能依赖 base_sel=2 作为 ACT base；
    # 新产物在需要第二个 weight window 时复用 base2。
    tile._output_base_per_pllu = []
    for i, pllu in enumerate(tile.pllus):
        output_base = _l2.pllu_output_offset(i)
        tile._output_base_per_pllu.append(output_base)
        if len(weight_window_starts) > 2 and weight_window_starts[2] > 0:
            pllu.dma.set_base(2, pllu_weight_bases[i] + weight_window_starts[2])
        else:
            pllu.dma.set_base(2, output_base)

    # 8. 预加载 LUT 表到各 PLLU (解决 R9 寄存器复用导致 L1 数据被 MAC 覆盖)
    lut_sequence = get_lut_sequence_for_model(meta["model_name"])
    for pllu in tile.pllus:
        pllu.set_preloaded_luts(lut_sequence)

    return tile


def prepare_pllu_l1(tile: Tile, model: dict, embedding: np.ndarray,
                    position: int) -> None:
    """为一次 token 推理准备各 PLLU 的 L1 数据。

    布局:
      - 输入 embedding 分片 → L1[0x0000] (output_start, R5=0)
      - 参数表 → L1[0x7E00] (由 setup_tile 写入, 此处重写确保一致)
      - 权重由 DMA 指令从 DRAM 加载 (不预加载到 L1)
      - R3 = 0x3F00 (参数表基地址)
      - R8/R9 由 init 序列的 LOAD_IMM 设定 (不需要推理驱动预设)
    """
    meta = model["meta"]
    hidden_dim = meta["hidden_dim"]
    num_pllus = len(tile.pllus)
    local_dim = hidden_dim // num_pllus

    # 分布式 matmul: 全量 embedding 写到 L2 输入广播区
    from pllu_compiler.core.l2_layout import L2Layout
    l2 = L2Layout()
    full_embed_bytes = embedding.astype(np.float16).tobytes()
    tile.l2.write_block(l2.input_base, full_embed_bytes)

    # LUT 表：按微程序 SET_LUT 顺序写入 LUT 区固定槽位
    lut_bytes_sequence = get_lut_bytes_sequence_for_model(meta["model_name"])

    for i, pllu in enumerate(tile.pllus):
        # 重置 L1 状态 (清零全部 64KB)
        pllu.l1.data[:] = 0

        # --- 输入数据: 按 PLLU 分片 ---
        start = i * local_dim
        end = start + local_dim
        local_embed = embedding[start:end].astype(np.float16)
        embed_bytes = local_embed.tobytes()

        # 本地分片写到 L1[0x0000] (output_start)
        # (第一层的 RMSNorm 等 VEC 操作需要本地数据在 L1)
        # InputLoadOp 会在 MAC 前从 L2 加载全量输入
        for is_dma in (False, True):
            pllu.l1.write_block(0x0000, embed_bytes, is_dma=is_dma)

        # 参数表写到两个 buffer (SWAP_BUFFER 后仍可读)
        layer_params_per_pllu = getattr(tile, "_layer_params_per_pllu", None)
        layer_params = (
            layer_params_per_pllu[i]
            if layer_params_per_pllu is not None
            else model["layer_params"]
        )
        pllu.l1.write_block(ADDR_LAYER_PARAMS, layer_params)
        pllu.l1.write_block(ADDR_LAYER_PARAMS, layer_params,
                            is_dma=True)

        # --- LUT 表 ---
        for is_dma in (False, True):
            for lut_idx, lut_bytes in enumerate(lut_bytes_sequence):
                pllu.l1.write_block(_LUT_LAYOUT.lut_addr_for(lut_idx), lut_bytes, is_dma=is_dma)

        # 重置预加载 LUT 循环索引
        pllu.reset_lut_cycle()

        # --- RoPE cos/sin 预写入 (position-dependent) ---
        # 优先使用编译时嵌入 .pllu 的精确 RoPE 表，支持部分 RoPE (rope_dim < head_dim)。
        if model.get("cos_table") is not None:
            rope_dim = int(meta.get("rope_dim", meta.get("head_dim", 64)))
            cos_pos = model["cos_table"][position][:rope_dim].astype(np.float16)
            sin_pos = model["sin_table"][position][:rope_dim].astype(np.float16)
            cos_bytes = cos_pos.tobytes()
            sin_bytes = sin_pos.tobytes()
            for is_dma in (False, True):
                # 先清空完整 128B 区域，避免较小 rope_dim 时残留旧 token 数据
                pllu.l1.write_block(ADDR_ROPE_COS, bytes(128), is_dma=is_dma)
                pllu.l1.write_block(ADDR_ROPE_SIN, bytes(128), is_dma=is_dma)
                pllu.l1.write_block(ADDR_ROPE_COS, cos_bytes, is_dma=is_dma)
                pllu.l1.write_block(ADDR_ROPE_SIN, sin_bytes, is_dma=is_dma)

        # --- 寄存器初始化 ---
        pllu.sequencer.regs[2] = position  # R2 = current_position
        pllu.sequencer.sp = 0x3E80          # 栈指针初始化

        # 寄存器约定
        pllu.sequencer.regs[3] = NEW_R3_PARAM_BASE  # R3 = 参数表基地址
        # R4, R5 默认 0 (output_start = 0x0000)
        # R8, R9 由 init 序列的 LOAD_IMM 设定
        # per-PLLU L2 输出基址现在以参数表槽位形式提供给 lowering。
        # 这里仍保留 R13/R14 初始化，兼容旧产物/调试脚本。
        l2_output_units = l2.pllu_output_offset(i) // 16
        wrapped_signed = (l2_output_units & 0xFFFF)
        if wrapped_signed >= 0x8000:
            wrapped_signed -= 0x10000
        reconstructed = (wrapped_signed * 16) % l2.TOTAL
        assert reconstructed == l2.pllu_output_offset(i), (
            f"PLLU {i} L2 output address wrapping error: "
            f"expected {hex(l2.pllu_output_offset(i))}, "
            f"got {hex(reconstructed)}")
        pllu.sequencer.regs[13] = l2_output_units
        pllu.sequencer.regs[14] = l2_output_units

        # 重置 sequencer 状态 (PC=0, not halted)
        pllu.sequencer.pc = 0
        pllu.sequencer.halted = False
        pllu.sequencer.stalled = False
        pllu.sequencer.stall_reason = None
        pllu.sequencer._loop_stack.clear()
        pllu.sequencer.cycle_count = 0

    # 重置 barrier
    tile.barrier.reset()


# ============================================================
# 单 token 推理
# ============================================================

def _check_halt_status(tile: Tile, label: str = "") -> bool:
    """检查所有 PLLU 是否已 HALT，未 HALT 时打印诊断信息。"""
    all_halted = all(p.sequencer.halted for p in tile.pllus)
    if not all_halted:
        not_halted = [i for i, p in enumerate(tile.pllus)
                      if not p.sequencer.halted]
        stall_info = []
        for idx in not_halted[:4]:
            p = tile.pllus[idx]
            pc = p.sequencer.pc
            stall = p.sequencer.stall_reason
            stall_info.append(f"PLLU[{idx}] pc={pc} stall={stall}")
        prefix = f" ({label})" if label else ""
        print(f"  [warn] 超时{prefix}! 未 HALT 的 PLLU: {not_halted[:8]}...",
              file=sys.stderr)
        for s in stall_info:
            print(f"    {s}", file=sys.stderr)
    return all_halted


def _read_hidden_state(tile: Tile, model: dict) -> np.ndarray:
    """从各 PLLU 的 L1 读取并拼接 hidden state。"""
    meta = model["meta"]
    hidden_dim = meta["hidden_dim"]
    num_pllus = len(tile.pllus)
    local_dim = hidden_dim // num_pllus
    output_parts = []
    for i, pllu in enumerate(tile.pllus):
        raw = pllu.l1.read_block(0x0000, local_dim * 2)  # FP16 = 2B/元素
        output_parts.append(np.frombuffer(raw, dtype=np.float16).copy())
    return np.concatenate(output_parts)


def run_single_token(tile: Tile, model: dict, embedding: np.ndarray,
                     position: int, verbose: bool = False) -> tuple:
    """执行单 token 推理。

    对于 attention 模型 (num_kv_heads > 0)，RISC-V 逐层执行：
      - 每层设置 DMA_BASE_KV = kv_cache_base + layer * layer_stride
      - 执行单层程序 → HALT → 重置 PC → 下一层
      - 层间数据自动传递 (输出留在 L1[0x0000])

    对于非 attention 模型 (tiny 等)，保持原有逻辑：
      - 微程序内含 LOOP_START/END 层循环，一次 run 执行所有层

    Returns:
        (hidden_state, cycles, elapsed_seconds)
    """
    meta = model["meta"]
    is_attention_model = _has_attention_runtime(meta)

    if is_attention_model:
        return _run_single_token_attention(tile, model, embedding, position, verbose=verbose)
    else:
        return _run_single_token_simple(tile, model, embedding, position)


def _run_single_token_simple(tile: Tile, model: dict, embedding: np.ndarray,
                              position: int) -> tuple:
    """非 attention 模型的单 token 推理 (原有逻辑)。"""
    # 准备 L1
    prepare_pllu_l1(tile, model, embedding, position)

    # 执行
    t0 = time.time()
    cycles = tile.run(max_cycles=10_000_000)
    elapsed = time.time() - t0

    _check_halt_status(tile)
    hidden = _read_hidden_state(tile, model)
    return hidden, cycles, elapsed


def _run_single_token_attention(tile: Tile, model: dict, embedding: np.ndarray,
                                 position: int, verbose: bool = False,
                                 capture_per_layer: bool = False) -> tuple:
    """Attention 模型的单 token 推理: RISC-V 驱动逐层执行。

    capture_per_layer=True 时返回第 4 个元素: list[np.ndarray] 逐层 hidden state。
    """
    meta = model["meta"]
    num_layers = meta["num_layers"]
    num_kv_heads = meta["num_kv_heads"]
    head_dim = meta["head_dim"]
    # 使用编译期截断后的 kv_max_seq_len (适配 L2 容量)
    kv_max_seq = meta.get("kv_max_seq_len", meta["max_seq_len"])

    from pllu_compiler.core.l2_layout import L2Layout
    l2 = L2Layout()
    kv = l2.kv_cache_layout(
        num_kv_heads=num_kv_heads,
        head_dim=head_dim,
        max_seq_len=kv_max_seq,
        num_layers=num_layers)

    # 准备 L1 (embedding 写入, 寄存器初始化)
    if verbose:
        print(f"    [debug] prepare_pllu_l1 pos={position}...",
              file=sys.stderr, flush=True)
    prepare_pllu_l1(tile, model, embedding, position)

    # 重置 Sequencer 执行状态 (上一个 token 最后一层 HALT 后未清除)
    for pllu in tile.pllus:
        pllu.sequencer.pc = 0
        pllu.sequencer.halted = False
        pllu.sequencer.stalled = False
        pllu.sequencer.stall_reason = None
        pllu.sequencer._loop_stack.clear()
        pllu.sequencer.ras.clear()
        pllu.sequencer.sp = 0x3E80
        pllu.sequencer.cycle_count = 0
        pllu.reset_lut_cycle()
    tile.barrier.reset()
    if verbose:
        print(f"    [debug] sequencer reset done, starting layers...",
              file=sys.stderr, flush=True)

    total_cycles = 0
    t0 = time.time()
    layer_hidden_states = [] if capture_per_layer else None

    for layer in range(num_layers):
        kv_base = l2.kv_cache_base + layer * kv["layer_stride"]
        _set_attention_layer_bases(tile, layer, kv_base)

        layer_t0 = time.time()
        cycles = tile.run(max_cycles=1_000_000)
        if cycles >= 1_000_000:
            # 超时诊断
            not_halted = [(i, p.sequencer.pc, p.sequencer.stall_reason, p.sequencer.halted)
                          for i, p in enumerate(tile.pllus) if not p.sequencer.halted]
            print(f"    [TIMEOUT] layer {layer} hit max_cycles! "
                  f"not_halted={len(not_halted)} first_4={not_halted[:4]}",
                  file=sys.stderr, flush=True)
            break
        total_cycles += cycles
        layer_elapsed = time.time() - layer_t0

        if verbose:
            print(f"  layer {layer}/{num_layers}: {cycles} cycles, "
                  f"{layer_elapsed:.1f}s", file=sys.stderr, flush=True)

        _check_halt_status(tile, label=f"layer {layer}")

        if capture_per_layer:
            layer_hidden_states.append(
                _read_hidden_state(tile, model).astype(np.float16).copy())

        # 重置 PC 和状态 (为下一层准备)
        # 层间数据自动传递: 上一层输出留在 L1[0x0000]，下一层从同一位置读取
        if layer < num_layers - 1:
            for pllu in tile.pllus:
                pllu.sequencer.pc = 0
                pllu.sequencer.halted = False
                pllu.sequencer.stalled = False
                pllu.sequencer.stall_reason = None
                pllu.sequencer._loop_stack.clear()
                pllu.sequencer.ras.clear()
                pllu.sequencer.sp = 0x3E80
                pllu.sequencer.cycle_count = 0
                # 重置预加载 LUT 循环索引 (每层 LUT 序列重新开始)
                pllu.reset_lut_cycle()
            tile.barrier.reset()

    elapsed = time.time() - t0
    hidden = _read_hidden_state(tile, model)
    if capture_per_layer:
        return hidden, total_cycles, elapsed, layer_hidden_states
    return hidden, total_cycles, elapsed


def _set_attention_layer_bases(tile: Tile, layer_idx: int, kv_base: int) -> None:
    """逐层更新 attention 模型的 DMA 基地址。"""
    weight_bases = getattr(tile, "_weight_base_per_pllu", None)
    weight_stride = getattr(tile, "_weight_layer_stride", 0)
    weight_window_starts = getattr(tile, "_weight_window_starts", [0, 0, 0])
    for i, pllu in enumerate(tile.pllus):
        if weight_bases is not None:
            layer_base = weight_bases[i] + layer_idx * weight_stride
            pllu.dma.set_base(0, layer_base + weight_window_starts[0])
            if len(weight_window_starts) > 2 and weight_window_starts[2] > 0:
                pllu.dma.set_base(2, layer_base + weight_window_starts[2])
        pllu.dma.set_base(1, kv_base)


# ============================================================
# 调试工具
# ============================================================

def dump_program(instructions: list) -> None:
    """打印微程序反汇编。"""
    print(f"\n微程序 ({len(instructions)} 条指令):")
    for i, word in enumerate(instructions):
        inst = decode(word)
        print(f"  [{i:3d}] 0x{word:08X}  {inst.opcode.name:15s} "
              f"dst=R{inst.dst} src1=R{inst.src1} src2=R{inst.src2} imm={inst.imm}")
    print()


def dry_run(tile: Tile, model: dict) -> tuple:
    """空数据试运行, 验证微程序能正确执行到 HALT。

    与 prepare_pllu_l1 类似但使用零数据, 仍然加载 LUT 表 (避免除零错误)。
    预加载 LUT 表已在 setup_tile() 中配置, 此处只需重置状态。
    """
    # 仍写 LUT 到 L1。地址布局需与编译期 l1.lut_addr 分配一致。
    lut_bytes_sequence = get_lut_bytes_sequence_for_model(model["meta"]["model_name"])

    for i, pllu in enumerate(tile.pllus):
        pllu.sequencer.pc = 0
        pllu.sequencer.halted = False
        pllu.sequencer.stalled = False
        pllu.sequencer.stall_reason = None
        pllu.sequencer._loop_stack.clear()
        pllu.sequencer.cycle_count = 0
        pllu.sequencer.regs[2] = 0
        pllu.sequencer.regs[3] = NEW_R3_PARAM_BASE

        # 写 LUT 表到 L1 两个 buffer (SWAP_BUFFER 后仍可访问)
        for lut_idx, lut_bytes in enumerate(lut_bytes_sequence):
            lut_addr = _LUT_LAYOUT.lut_addr_for(lut_idx)
            pllu.l1.write_block(lut_addr, lut_bytes, is_dma=False)
            pllu.l1.write_block(lut_addr, lut_bytes, is_dma=True)

        # 重置预加载 LUT 循环索引
        pllu.reset_lut_cycle()

    tile.barrier.reset()
    cycles = tile.run(max_cycles=100_000)
    all_halted = all(p.sequencer.halted for p in tile.pllus)
    return cycles, all_halted


# ============================================================
# 生成入口
# ============================================================

def generate(model_dir: str, prompt: str, max_tokens: int,
             tokenizer_name: str = None, verbose: bool = False,
             chat: bool = False, return_logits: bool = False):
    """主推理循环。

    Args:
        model_dir: 编译产物目录路径
        prompt: 输入提示文本
        max_tokens: 最大生成 token 数
        tokenizer_name: HuggingFace tokenizer 名称 (可选)
        verbose: 是否打印详细信息
        chat: 是否使用聊天模板格式化输入
        return_logits: True 时同时返回每步 logits (fp32 ndarray list),
            供 e2e regression test 计算 cos / top-K 用; 默认 False 只返回 tokens

    Returns:
        默认: 生成的 token ID 列表 (list[int])
        return_logits=True: (token_ids, logits_per_step) 元组,
            其中 logits_per_step 是 list[np.ndarray(vocab_size,)] (fp32)
    """
    # 1. 加载
    print(f"[inference] 加载编译产物: {model_dir}")
    model = load_compiled_model(Path(model_dir))
    meta = model["meta"]

    hidden_dim = meta["hidden_dim"]
    vocab_size = meta["vocab_size"]
    num_pllus = _compiled_num_pllus(meta)

    print(f"[inference] 模型: {meta['model_name']}, "
          f"hidden={hidden_dim}, layers={meta['num_layers']}, "
          f"vocab={vocab_size}, PLLUs={num_pllus}")
    print(f"[inference] 微程序: {len(model['instructions'])} 条指令")

    if verbose:
        dump_program(model["instructions"])

    # 2. Tokenizer
    tokenizer = None
    if tokenizer_name:
        try:
            from transformers import AutoTokenizer
            tokenizer = AutoTokenizer.from_pretrained(tokenizer_name)
            if chat:
                messages = [
                    {"role": "system", "content": "You are a helpful assistant."},
                    {"role": "user", "content": prompt},
                ]
                prompt_tokens = tokenizer.apply_chat_template(
                    messages, add_generation_prompt=True,
                    return_dict=False,
                )
            else:
                prompt_tokens = tokenizer.encode(prompt)
        except ImportError:
            print("[inference] transformers 未安装, 使用字符编码", file=sys.stderr)
            prompt_tokens = [ord(c) % vocab_size for c in prompt]
    else:
        # 简单字符编码 (tiny model)
        prompt_tokens = [ord(c) % vocab_size for c in prompt]

    print(f"[inference] 提示: '{prompt}' -> tokens: {prompt_tokens}")

    # 3. 初始化 Tile
    print(f"[inference] 初始化仿真器 ({num_pllus} PLLUs, {meta['num_layers']} 层)...")
    tile = setup_tile(model)

    # 4. Dry run: 验证微程序正常执行
    print("[inference] 试运行 (验证微程序执行)...")
    dry_cycles, dry_halted = dry_run(tile, model)
    print(f"[inference]   试运行: {dry_cycles} cycles, "
          f"{'OK (HALT)' if dry_halted else 'TIMEOUT (未 HALT)'}")

    if not dry_halted:
        # 分析为什么没有 HALT
        for i, pllu in enumerate(tile.pllus[:4]):
            pc = pllu.sequencer.pc
            stall = pllu.sequencer.stall_reason
            halted = pllu.sequencer.halted
            print(f"[inference]   PLLU[{i}]: pc={pc}, halted={halted}, "
                  f"stall={stall}", file=sys.stderr)
        print("[inference]   继续推理 (可能产出无意义结果)...", file=sys.stderr)

    # 5. 重新初始化 Tile (dry run 已修改状态)
    tile = setup_tile(model)

    # 6. Token 循环
    #   Prefill: 处理 prompt 中全部 token, 最后一步产出第 1 个输出 token
    #   Decode:  自回归生成剩余 max_tokens-1 个 token
    #   因此循环总步数 = num_prompt + max_tokens - 1
    num_prompt = len(prompt_tokens)
    print(f"\n[PLLU] 开始推理 (prefill {num_prompt} tokens, "
          f"最大输出 {max_tokens} tokens)")
    generated_tokens = []
    generated_logits: list = []  # 仅 return_logits=True 时填充
    next_token = None

    total_prefill_cycles = 0
    total_decode_cycles = 0
    t_start = time.time()

    import warnings
    total_steps = num_prompt + max_tokens - 1
    for pos in range(total_steps):
        if pos < num_prompt:
            current_token = prompt_tokens[pos]
            phase = "prefill"
        else:
            if next_token is None:
                break
            current_token = next_token
            phase = "decode"

        # Embedding 查表
        embedding = model["embed"][current_token].astype(np.float16)

        # 运行一个 token
        if verbose:
            print(f"  [{phase}] pos={pos}: run_single_token...",
                  file=sys.stderr, flush=True)
        with warnings.catch_warnings():
            warnings.simplefilter("ignore")
            hidden, cycles, elapsed = run_single_token(
                tile, model, embedding, pos, verbose=verbose)

        # 统计
        if phase == "prefill":
            total_prefill_cycles += cycles
            pct = (pos + 1) * 100 // num_prompt
            elapsed_total = time.time() - t_start
            print(f"[PLLU] prefill: {pos+1}/{num_prompt} ({pct}%) "
                  f"{elapsed_total:.0f}s", flush=True)
        else:
            total_decode_cycles += cycles

        # Final Norm + LM Head
        h = hidden.astype(np.float32)
        if model.get("final_norm") is not None:
            gamma = model["final_norm"].astype(np.float32)
            norm_eps = model["meta"].get("norm_eps", 1e-6)
            if model.get("final_norm_bias") is not None:
                # LayerNorm: (x - mean) / sqrt(var + eps) * gamma + beta
                mean = np.mean(h)
                var = np.mean((h - mean) ** 2)
                h = (h - mean) / np.sqrt(var + norm_eps) * gamma + model["final_norm_bias"].astype(np.float32)
            else:
                # RMSNorm: x / sqrt(mean(x^2) + eps) * gamma
                rms = np.sqrt(np.mean(h ** 2) + norm_eps)
                h = (h / rms) * gamma
        logits = h @ model["lm_head"].astype(np.float32).T
        next_token = int(np.argmax(logits))

        if verbose:
            print(f"  [{phase}] pos={pos} token={current_token} "
                  f"cycles={cycles} time={elapsed:.2f}s next={next_token}",
                  file=sys.stderr, flush=True)

        # 输出 token: prefill 最后一步 + 每个 decode 步
        if pos >= num_prompt - 1:
            generated_tokens.append(next_token)
            if return_logits:
                # 拷贝 fp32 logits 防止后续步覆盖
                generated_logits.append(logits.astype(np.float32).copy())
            if tokenizer:
                text = tokenizer.decode([next_token], skip_special_tokens=True)
            else:
                text = chr(next_token) if 32 <= next_token < 128 else f"[{next_token}]"
            token_idx = len(generated_tokens)
            print(f"[PLLU] token {token_idx}/{max_tokens}: {text!r}  "
                  f"(id={next_token}, {elapsed:.1f}s)", flush=True)

            # EOS 检测
            if tokenizer and next_token == getattr(tokenizer, "eos_token_id", None):
                break

    # 7. 总结
    if tokenizer and generated_tokens:
        full_text = tokenizer.decode(generated_tokens, skip_special_tokens=True)
    else:
        full_text = "".join(
            chr(t) if 32 <= t < 128 else f"[{t}]" for t in generated_tokens
        )

    total_time = time.time() - t_start
    print(f"\n[PLLU] 完整输出: {full_text}")
    print(f"[PLLU] 统计: prefill {num_prompt} tokens ({total_prefill_cycles} cycles), "
          f"decode {len(generated_tokens)} tokens ({total_decode_cycles} cycles)")
    print(f"[PLLU] 总耗时: {total_time:.1f}s")

    if return_logits:
        return generated_tokens, generated_logits
    return generated_tokens


# ============================================================
# CLI
# ============================================================

def main():
    parser = argparse.ArgumentParser(
        description="PLLU-T1 推理驱动: 在仿真器中执行 token-by-token 推理",
    )
    parser.add_argument(
        "--model-dir", required=True, type=Path,
        help="编译产物目录 (含 model.pllu, weights.bin, embed.npy 等)",
    )
    parser.add_argument(
        "--tokenizer", default=None,
        help="HuggingFace tokenizer 名称 (可选, 不指定则用字符编码)",
    )
    parser.add_argument(
        "--prompt", default="hello",
        help="输入提示文本 (默认: hello)",
    )
    parser.add_argument(
        "--max-tokens", type=int, default=5,
        help="最大生成 token 数 (默认: 5)",
    )
    parser.add_argument(
        "--verbose", "-v", action="store_true",
        help="打印详细信息 (微程序反汇编等)",
    )
    parser.add_argument(
        "--chat", action="store_true",
        help="使用聊天模板格式化输入 (适用于 Instruct 模型)",
    )
    args = parser.parse_args()

    generate(
        model_dir=str(args.model_dir),
        prompt=args.prompt,
        max_tokens=args.max_tokens,
        tokenizer_name=args.tokenizer,
        verbose=args.verbose,
        chat=args.chat,
    )


if __name__ == "__main__":
    main()
