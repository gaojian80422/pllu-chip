"""
Transformer 层纯 numpy 参考实现。

用于 E2E 验证：仿真器输出与本模块输出的余弦相似度 > 0.99。

设计约束（对齐硬件规格）：
- 内部用 FP32 计算，输入/输出转 FP16（与硬件行为一致）
- GQA decode 模式（seq_len=1，无 KV cache 历史）
- RoPE 使用旋转矩阵形式
"""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import Optional

import numpy as np


# ---------------------------------------------------------------------------
# 配置与权重
# ---------------------------------------------------------------------------


@dataclass
class TransformerConfig:
    """单层 Transformer 超参数。"""
    hidden_dim: int
    num_heads: int
    num_kv_heads: int
    head_dim: int
    ffn_dim: int
    eps: float = 1e-5
    max_seq_len: int = 2048


@dataclass
class TransformerWeights:
    """单层 Transformer 权重（FP16 存储，运算时提升 FP32）。"""
    # 注意力归一化
    attn_norm: np.ndarray                    # [hidden_dim]

    # 注意力投影
    q_proj: np.ndarray                       # [num_heads * head_dim, hidden_dim]
    k_proj: np.ndarray                       # [num_kv_heads * head_dim, hidden_dim]
    v_proj: np.ndarray                       # [num_kv_heads * head_dim, hidden_dim]
    o_proj: np.ndarray                       # [hidden_dim, num_heads * head_dim]

    # FFN 归一化
    ffn_norm: np.ndarray                     # [hidden_dim]

    # SwiGLU FFN 投影
    gate_proj: np.ndarray                    # [ffn_dim, hidden_dim]
    up_proj: np.ndarray                      # [ffn_dim, hidden_dim]
    down_proj: np.ndarray                    # [hidden_dim, ffn_dim]


# ---------------------------------------------------------------------------
# 基础算子
# ---------------------------------------------------------------------------


def rms_norm_ref(x: np.ndarray, gamma: np.ndarray, eps: float = 1e-5) -> np.ndarray:
    """RMSNorm：FP32 内部计算，FP16 输出。

    公式：x / rms(x) * gamma，其中 rms(x) = sqrt(mean(x^2) + eps)

    Args:
        x:      输入，形状 [..., hidden_dim]，任意精度
        gamma:  可学习缩放参数，形状 [hidden_dim]
        eps:    数值稳定项

    Returns:
        FP16 归一化输出，形状与 x 相同
    """
    x_f32 = x.astype(np.float32)
    gamma_f32 = gamma.astype(np.float32)
    rms = np.sqrt(np.mean(x_f32 ** 2, axis=-1, keepdims=True) + eps)
    out = x_f32 / rms * gamma_f32
    return out.astype(np.float16)


def silu_ref(x: np.ndarray) -> np.ndarray:
    """SiLU 激活：x * sigmoid(x)，FP32 计算，保持输入精度输出。

    Args:
        x: 任意形状数组

    Returns:
        与 x 相同形状和精度的激活输出
    """
    x_f32 = x.astype(np.float32)
    out = x_f32 * (1.0 / (1.0 + np.exp(-x_f32)))
    return out.astype(x.dtype)


def softmax_ref(x: np.ndarray, axis: int = -1) -> np.ndarray:
    """数值稳定 softmax，FP32 内部，保持输入精度输出。

    Args:
        x:    输入数组
        axis: 计算 softmax 的轴，默认最后一轴

    Returns:
        与 x 相同形状和精度的概率分布
    """
    x_f32 = x.astype(np.float32)
    x_shifted = x_f32 - np.max(x_f32, axis=axis, keepdims=True)
    exp_x = np.exp(x_shifted)
    out = exp_x / np.sum(exp_x, axis=axis, keepdims=True)
    return out.astype(x.dtype)


def apply_rope_ref(
    q: np.ndarray,
    k: np.ndarray,
    position: int,
    head_dim: int,
) -> tuple[np.ndarray, np.ndarray]:
    """旋转位置编码（RoPE）。

    按 head_dim 维度对 Q/K 进行旋转，使用标准旋转矩阵形式。
    内部 FP32 计算，输出保持输入精度。

    Args:
        q:        Query，形状 [num_heads, head_dim]
        k:        Key，形状 [num_kv_heads, head_dim]
        position: 当前 token 位置（0-based）
        head_dim: 每个 head 的维度

    Returns:
        (q_rot, k_rot) 旋转后的 Q、K，形状与输入相同
    """
    dtype = q.dtype

    # 生成旋转角度：theta_i = position / 10000^(2i/head_dim)
    half_dim = head_dim // 2
    indices = np.arange(half_dim, dtype=np.float32)
    theta = position / (10000.0 ** (2.0 * indices / head_dim))  # [half_dim]

    cos_t = np.cos(theta)  # [half_dim]
    sin_t = np.sin(theta)  # [half_dim]

    def _rotate(vec: np.ndarray) -> np.ndarray:
        # vec: [..., head_dim]
        v_f32 = vec.astype(np.float32)
        x1 = v_f32[..., :half_dim]   # 前半
        x2 = v_f32[..., half_dim:]   # 后半
        rot1 = x1 * cos_t - x2 * sin_t
        rot2 = x1 * sin_t + x2 * cos_t
        return np.concatenate([rot1, rot2], axis=-1).astype(dtype)

    return _rotate(q), _rotate(k)


def cosine_similarity(a: np.ndarray, b: np.ndarray) -> float:
    """计算两个向量（或展平后）的余弦相似度。

    Args:
        a, b: 任意形状数组，会被展平

    Returns:
        余弦相似度标量，范围 [-1, 1]
    """
    a_f32 = a.flatten().astype(np.float32)
    b_f32 = b.flatten().astype(np.float32)
    dot = float(np.dot(a_f32, b_f32))
    norm_a = float(np.linalg.norm(a_f32))
    norm_b = float(np.linalg.norm(b_f32))
    if norm_a < 1e-12 or norm_b < 1e-12:
        return 1.0 if (norm_a < 1e-12 and norm_b < 1e-12) else 0.0
    return dot / (norm_a * norm_b)


# ---------------------------------------------------------------------------
# 完整 Transformer 层前向
# ---------------------------------------------------------------------------


def transformer_layer_ref(
    x: np.ndarray,
    weights: TransformerWeights,
    config: TransformerConfig,
    position: int,
    kv_cache: Optional[tuple[np.ndarray, np.ndarray]] = None,
) -> np.ndarray:
    """单层 Transformer 前向（decode 模式，seq_len=1）。

    结构：
      1. Attention 子层：RMSNorm → QKV proj → RoPE → GQA attention → O proj → 残差
      2. FFN 子层（SwiGLU）：RMSNorm → gate/up proj → SiLU(gate) * up → down proj → 残差

    所有矩阵乘法在 FP32 执行；残差加法后转回 FP16。
    kv_cache 用于 prefill/decode 跨 token 的 KV 历史，decode 模式下可传 None。

    Args:
        x:        输入 hidden state，形状 [hidden_dim]，FP16
        weights:  层权重
        config:   模型超参数
        position: 当前 token 位置（decode 时 = 已生成 token 数）
        kv_cache: 可选 (K_history, V_history)，形状 [seq_len, num_kv_heads, head_dim]

    Returns:
        输出 hidden state，形状 [hidden_dim]，FP16
    """
    H = config.hidden_dim
    nh = config.num_heads
    nkv = config.num_kv_heads
    hd = config.head_dim

    # --- 1. Attention 子层 ---

    # 1a. RMSNorm
    x_norm = rms_norm_ref(x, weights.attn_norm, config.eps)  # [H], fp16

    # 1b. QKV 投影（FP32）
    x_f32 = x_norm.astype(np.float32)
    q = (weights.q_proj.astype(np.float32) @ x_f32)          # [nh*hd]
    k = (weights.k_proj.astype(np.float32) @ x_f32)          # [nkv*hd]
    v = (weights.v_proj.astype(np.float32) @ x_f32)          # [nkv*hd]

    # reshape 为 [num_heads, head_dim]
    q = q.reshape(nh, hd).astype(np.float16)
    k = k.reshape(nkv, hd).astype(np.float16)
    v = v.reshape(nkv, hd).astype(np.float16)

    # 1c. RoPE
    q, k = apply_rope_ref(q, k, position, hd)

    # 1d. GQA 注意力（decode：seq_len=1，kv_cache 可扩展历史）
    #     当前 token 无历史时：attn_out = v（权重全为1）
    if kv_cache is not None:
        K_hist, V_hist = kv_cache  # [past_len, nkv, hd]
        # 追加当前 K/V
        K_all = np.concatenate([K_hist, k[None, :, :]], axis=0)  # [past_len+1, nkv, hd]
        V_all = np.concatenate([V_hist, v[None, :, :]], axis=0)
    else:
        K_all = k[None, :, :]  # [1, nkv, hd]
        V_all = v[None, :, :]

    seq_len = K_all.shape[0]
    scale = 1.0 / np.sqrt(float(hd))

    # GQA：每个 Q head 与对应的 KV head（组内共享）计算注意力
    kv_groups = nh // nkv
    attn_out_heads = []
    for h in range(nh):
        kv_h = h // kv_groups
        q_h = q[h].astype(np.float32)                         # [hd]
        K_h = K_all[:, kv_h, :].astype(np.float32)           # [seq_len, hd]
        V_h = V_all[:, kv_h, :].astype(np.float32)           # [seq_len, hd]

        scores = (K_h @ q_h) * scale                          # [seq_len]
        attn_w = softmax_ref(scores.astype(np.float16))       # [seq_len], fp16
        attn_w_f32 = attn_w.astype(np.float32)
        head_out = attn_w_f32 @ V_h                           # [hd]
        attn_out_heads.append(head_out)

    attn_concat = np.concatenate(attn_out_heads).astype(np.float16)  # [nh*hd]

    # 1e. O 投影
    o_f32 = weights.o_proj.astype(np.float32) @ attn_concat.astype(np.float32)  # [H]

    # 1f. 残差连接
    x_attn = (x.astype(np.float32) + o_f32).astype(np.float16)  # [H]

    # --- 2. FFN 子层（SwiGLU）---

    # 2a. RMSNorm
    x_norm2 = rms_norm_ref(x_attn, weights.ffn_norm, config.eps)  # [H], fp16

    # 2b. gate/up 投影（FP32）
    x2_f32 = x_norm2.astype(np.float32)
    gate = (weights.gate_proj.astype(np.float32) @ x2_f32).astype(np.float16)  # [ffn_dim]
    up   = (weights.up_proj.astype(np.float32) @ x2_f32).astype(np.float16)    # [ffn_dim]

    # 2c. SiLU(gate) * up
    swiglu = silu_ref(gate) * up  # [ffn_dim], fp16

    # 2d. down 投影
    down = (weights.down_proj.astype(np.float32) @ swiglu.astype(np.float32))  # [H]

    # 2e. 残差连接
    out = (x_attn.astype(np.float32) + down).astype(np.float16)  # [H]

    return out
