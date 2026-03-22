"""PLLU-T1 编译器后端 — 权重打包器

支持三种量化模式（对应 hardware_spec.md 中 quant_type 字段）：
  quant_type=0  W4A4  — INT4 权重，激活 INT4
  quant_type=1  W4A8  — INT4 权重，激活 INT8（权重侧处理相同）
  quant_type=2  FP16  — 不量化，直接存 FP16

INT4 打包格式（每字节存两个 INT4）：
  byte = (q_high & 0xF) << 4 | (q_low & 0xF)
  元素按行主序排列，相邻两个元素配对：[elem0, elem1, elem2, elem3, ...]
  → 打包后字节 [(elem1<<4|elem0), (elem3<<4|elem2), ...]

scale_type：
  0 = per-tensor  — 整个张量共用一个 scale
  1 = per-channel — 每行（输出通道）一个 scale
"""

import numpy as np
from typing import Tuple


def pack_weights(
    w: np.ndarray,
    quant_type: int,
    scale_type: int = 0,
) -> Tuple[np.ndarray, np.ndarray]:
    """打包权重张量

    Parameters
    ----------
    w : ndarray
        原始权重，任意形状，float32 或 float16
    quant_type : int
        2=FP16（透传）, 0=W4A4, 1=W4A8
    scale_type : int
        0=per-tensor, 1=per-channel（每行一个 scale）

    Returns
    -------
    data : ndarray[uint8]
        打包后的字节流
        FP16：  len = w.size * 2
        INT4：  len = ceil(w.size / 2)
    scales : ndarray[float16]
        FP16 模式下为空数组 shape=(0,)
        per-tensor: shape=(1,)
        per-channel: shape=(num_rows,)
    """
    w = np.asarray(w, dtype=np.float32)

    if quant_type == 2:
        # FP16 直通，不做量化
        data = w.astype(np.float16).view(np.uint8).flatten()
        scales = np.empty(0, dtype=np.float16)
        return data, scales

    if quant_type in (0, 1):
        return _pack_int4(w, scale_type)

    raise ValueError(f"不支持的 quant_type={quant_type}，合法值: 0=W4A4, 1=W4A8, 2=FP16")


def _pack_int4(
    w: np.ndarray,
    scale_type: int,
) -> Tuple[np.ndarray, np.ndarray]:
    """INT4 量化 + 打包

    量化范围: [-8, 7]（4 位有符号）
    打包: 低元素在低 4 位，高元素在高 4 位
    """
    w_flat = w.flatten()  # (N,)，行主序展平

    # ---- 计算 scale ----
    if scale_type == 0:
        # per-tensor: 整个张量一个 scale
        scale = np.float16(np.max(np.abs(w_flat)) / 7.0)
        scales = np.array([scale], dtype=np.float16)
        # 用统一 scale 量化所有元素
        q = _quantize_int4(w_flat, float(scale))

    elif scale_type == 1:
        # per-channel: 每行一个 scale（w 必须至少是 2D，第 0 维为输出通道）
        if w.ndim < 2:
            raise ValueError("per-channel scale 要求权重至少为 2D，第 0 维为输出通道")
        num_rows = w.shape[0]
        # 逐行计算 scale
        w_2d = w.reshape(num_rows, -1)  # (num_rows, K)
        scales = np.array(
            [np.max(np.abs(row)) / 7.0 for row in w_2d],
            dtype=np.float16,
        )
        # 逐行量化后拼接
        q_rows = []
        for i in range(num_rows):
            q_rows.append(_quantize_int4(w_2d[i], float(scales[i])))
        q = np.concatenate(q_rows)  # (N,)

    else:
        raise ValueError(f"不支持的 scale_type={scale_type}，合法值: 0=per-tensor, 1=per-channel")

    # ---- INT4 打包：两个元素合并为一字节 ----
    # 若元素总数为奇数，填充一个 0
    if len(q) % 2 != 0:
        q = np.append(q, np.int8(0))

    q_u4 = (q.astype(np.int8) & np.int8(0xF)).astype(np.uint8)  # 取低 4 位
    low  = q_u4[0::2]  # 偶数索引：占低 4 位
    high = q_u4[1::2]  # 奇数索引：占高 4 位
    data = ((high << 4) | low).astype(np.uint8)

    return data, scales


def _quantize_int4(w: np.ndarray, scale: float) -> np.ndarray:
    """将 float 权重量化为 INT4 [-8, 7]"""
    if scale == 0.0:
        return np.zeros(len(w), dtype=np.int8)
    q = np.round(w / scale).astype(np.int32)
    q = np.clip(q, -8, 7).astype(np.int8)
    return q


def unpack_int4(
    data: np.ndarray,
    scales: np.ndarray,
    shape: tuple,
    scale_type: int,
) -> np.ndarray:
    """INT4 解包 + 反量化，得到 FP16 近似权重

    Parameters
    ----------
    data : ndarray[uint8]
        pack_weights 返回的字节流
    scales : ndarray[float16]
        对应的 scale 数组
    shape : tuple
        原始权重形状
    scale_type : int
        0=per-tensor, 1=per-channel

    Returns
    -------
    ndarray[float16]
        反量化后的权重，形状与原始 shape 相同
    """
    data = np.asarray(data, dtype=np.uint8)

    # ---- 解包：一字节拆成两个 INT4 ----
    low  = (data & np.uint8(0xF)).astype(np.uint8)   # 低 4 位
    high = ((data >> 4) & np.uint8(0xF)).astype(np.uint8)  # 高 4 位

    # 交错拼成原始顺序 [low0, high0, low1, high1, ...]
    q_u4 = np.empty(len(data) * 2, dtype=np.uint8)
    q_u4[0::2] = low
    q_u4[1::2] = high

    # 有符号扩展：INT4 [-8, 7]
    # 值 >= 8 表示负数（补码）
    q = q_u4.astype(np.int8)
    q[q_u4 >= 8] = q_u4[q_u4 >= 8].astype(np.int8) - 16

    # 裁剪到原始元素数
    n_elem = int(np.prod(shape))
    q = q[:n_elem]

    # ---- 反量化 ----
    if scale_type == 0:
        # per-tensor
        scale = float(scales[0])
        w = q.astype(np.float32) * scale

    elif scale_type == 1:
        # per-channel：逐行乘以对应 scale
        num_rows = shape[0]
        row_size = n_elem // num_rows
        q_2d = q.reshape(num_rows, row_size)
        w_2d = np.zeros_like(q_2d, dtype=np.float32)
        for i in range(num_rows):
            w_2d[i] = q_2d[i].astype(np.float32) * float(scales[i])
        w = w_2d.flatten()

    else:
        raise ValueError(f"不支持的 scale_type={scale_type}")

    return w.reshape(shape).astype(np.float16)
