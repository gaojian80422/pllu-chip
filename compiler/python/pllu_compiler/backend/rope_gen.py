"""RoPE sin/cos 预计算表生成

公式：
  theta_j = 1 / base^(2j / head_dim)
  angle(pos, j) = pos * theta_j
  cos_table[pos, j] = cos(angle)
  sin_table[pos, j] = sin(angle)

输出 shape: (max_seq_len, rope_dim)，dtype: float16
运行时由 RISC-V DMA 加载到 L2 SRAM (0x2000_0000 区域)。
"""
import numpy as np


def generate_rope_tables(
    max_seq_len: int,
    head_dim: int,
    rope_dim: int | None = None,
    base: float = 10000.0,
) -> tuple[np.ndarray, np.ndarray]:
    """生成 RoPE cos/sin 预计算表。

    参数
    ----
    max_seq_len : int
        最大序列长度，即表的行数。
    head_dim : int
        注意力头的维度，用于计算频率指数。
    rope_dim : int | None
        参与旋转的维度数，默认为 head_dim // 2。
        某些模型（如 Llama）全部维度参与旋转，可设为 head_dim。
    base : float
        频率基数，默认 10000.0。

    返回
    ----
    cos_table : np.ndarray, shape (max_seq_len, rope_dim), dtype float16
    sin_table : np.ndarray, shape (max_seq_len, rope_dim), dtype float16
    """
    if rope_dim is None:
        rope_dim = head_dim // 2

    if rope_dim % 2 != 0:
        raise ValueError(f"rope_dim={rope_dim} 必须为偶数")

    # 频率向量遵循标准 RoPE / GPT-NeoX 语义：
    # 仅前半维生成独立频率，后半维重复一遍，对应 rotate_half(x) 的前/后半配对。
    # 例如 rope_dim=16 时使用 8 个频率，最终 cos/sin 表 shape 仍为 (max_seq_len, 16)。
    half_dim = rope_dim // 2
    # 对 partial RoPE，频率指数使用参与旋转的维度数 rope_dim，
    # 与 HuggingFace GPT-NeoX 的 rotary_ndims 语义保持一致。
    freqs = 1.0 / (base ** (np.arange(0, half_dim, dtype=np.float64) * 2.0 / rope_dim))

    # 位置向量：[0, 1, ..., max_seq_len-1]
    positions = np.arange(max_seq_len, dtype=np.float64)

    # 外积得到每个 (position, j) 组合的角度，后半维重复频率
    angles_half = np.outer(positions, freqs)  # shape: (max_seq_len, rope_dim/2)
    angles = np.concatenate([angles_half, angles_half], axis=1)

    # 计算 cos/sin 并转为 float16 存储到 .pllu 文件
    cos_table = np.cos(angles).astype(np.float16)
    sin_table = np.sin(angles).astype(np.float16)

    return cos_table, sin_table
