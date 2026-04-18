"""PLLU-T1 编译器后端 — LUT 激活函数表生成

根据 hardware_spec.md §4.1b，SET_LUT 指令格式:
  range_min(4B FP32) + range_max(4B FP32) + inv_range(4B FP32) + 256 个 FP16 条目

本模块在编译期生成这些表，供 pllu_writer 嵌入 .pllu 文件。
查表逻辑与 sim/lut.py 保持一致。
"""

import numpy as np
from typing import Tuple


# 各激活函数的输入范围配置 (xmin, xmax)
# reciprocal 使用对数间距，其余均匀间距
_FUNC_RANGES = {
    "gelu":        (-8.0,   8.0),
    "silu":        (-12.0, 12.0),
    "sigmoid":     (-12.0, 12.0),
    "exp":         (-17.0, 11.0),
    "tanh":        (-4.0,   4.0),
    "reciprocal":  (0.001, 1000.0),  # 对数间距
}


def _gelu(x: np.ndarray) -> np.ndarray:
    """GELU: 0.5 * x * (1 + erf(x / sqrt(2)))"""
    return 0.5 * x * (1.0 + np.tanh(np.sqrt(2.0 / np.pi) * (x + 0.044715 * x ** 3)))


def _silu(x: np.ndarray) -> np.ndarray:
    """SiLU / Swish: x * sigmoid(x)"""
    return x / (1.0 + np.exp(-x))


def _sigmoid(x: np.ndarray) -> np.ndarray:
    return 1.0 / (1.0 + np.exp(-x))


def _reciprocal(x: np.ndarray) -> np.ndarray:
    return 1.0 / x


# 函数名 → 可调用对象
_FUNC_MAP = {
    "gelu":       _gelu,
    "silu":       _silu,
    "sigmoid":    _sigmoid,
    "exp":        np.exp,
    "tanh":       np.tanh,
    "reciprocal": _reciprocal,
}


def generate_lut_table(
    func_name: str,
    num_entries: int = 256,
) -> Tuple[np.ndarray, np.float32, np.float32]:
    """生成 LUT 查找表

    Parameters
    ----------
    func_name : str
        激活函数名，支持 gelu/silu/sigmoid/exp/tanh/reciprocal
    num_entries : int
        表条目数，默认 256（硬件固定值）

    Returns
    -------
    table : ndarray[float16], shape=(num_entries,)
        FP16 函数值表
    xmin : float32
        输入范围下界
    xmax : float32
        输入范围上界
    """
    func_name = func_name.lower()
    if func_name not in _FUNC_MAP:
        raise ValueError(
            f"不支持的激活函数: {func_name!r}，"
            f"支持列表: {list(_FUNC_MAP.keys())}"
        )

    xmin_f, xmax_f = _FUNC_RANGES[func_name]
    fn = _FUNC_MAP[func_name]

    # reciprocal 使用对数间距，其余均匀间距
    if func_name == "reciprocal":
        # x = 10^linspace(log10(xmin), log10(xmax), N)
        xs = np.logspace(np.log10(xmin_f), np.log10(xmax_f), num_entries, dtype=np.float64)
    else:
        xs = np.linspace(xmin_f, xmax_f, num_entries, dtype=np.float64)

    # 以 float64 计算后转 float16，减小截断误差
    ys = fn(xs).astype(np.float16)

    xmin = np.float32(xmin_f)
    xmax = np.float32(xmax_f)
    return ys, xmin, xmax


def lut_lookup(
    x: np.ndarray,
    table: np.ndarray,
    xmin: float,
    xmax: float,
) -> np.ndarray:
    """LUT 线性插值查表

    与硬件行为（sim/lut.py LutUnit.lookup）完全一致：
      normalized = clamp((x - xmin) / (xmax - xmin), 0, 1)
      index      = normalized * (N - 1)
      output     = lerp(table[floor(index)], table[ceil(index)], frac(index))

    Parameters
    ----------
    x : ndarray
        输入数组（任意形状），超出范围自动 clamp 到边界
    table : ndarray[float16]
        LUT 表，shape=(N,)
    xmin, xmax : float
        输入范围
    Returns
    -------
    ndarray[float16]
        插值结果，形状与 x 相同
    """
    x = np.asarray(x, dtype=np.float32)
    n = len(table)

    # inv_range 用 float32 计算，与硬件保持一致
    inv_range = np.float32(1.0 / (float(xmax) - float(xmin)))

    # 归一化到 [0, 1]，然后 clamp
    normalized = (x - float(xmin)) * inv_range
    normalized = np.clip(normalized, 0.0, 1.0)

    # 连续索引
    idx = normalized * (n - 1)
    idx_floor = np.floor(idx).astype(np.int32)
    idx_ceil  = np.ceil(idx).astype(np.int32)

    # 边界保护（避免 ceil 越界）
    idx_floor = np.clip(idx_floor, 0, n - 1)
    idx_ceil  = np.clip(idx_ceil,  0, n - 1)

    frac = (idx - idx_floor).astype(np.float32)

    # 线性插值
    t0 = table[idx_floor].astype(np.float32)
    t1 = table[idx_ceil].astype(np.float32)
    result = t0 + frac * (t1 - t0)

    return result.astype(np.float16)
