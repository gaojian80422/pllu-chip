"""PLLU-T1 Reduce单元仿真: sum/max/min/argmax/argmin/prefix_sum

hardware_spec.md §3.4:
- 7种操作码(0-6), 输入1-8个FP16值
- SUM/MAX/MIN → 标量结果
- ARGMAX/ARGMIN → (index, value)
- PREFIX_SUM → 8个前缀和(写回L1)
"""
import numpy as np
from enum import IntEnum

_FP16_MAX = np.float32(65504.0)


def _saturate_fp16_scalar(x) -> np.float16:
    """有限值按硬件语义饱和到 FP16 范围，NaN/Inf 原样保留。"""
    xf = np.float32(x)
    if np.isfinite(xf):
        xf = np.clip(xf, -_FP16_MAX, _FP16_MAX)
    return np.float16(xf)


class ReduceOp(IntEnum):
    SUM = 0
    MAX = 1
    MIN = 2
    ARGMAX = 3
    ARGMIN = 4
    PREFIX_SUM = 5
    CUSTOM = 6


def reduce_execute(op: int, data: np.ndarray, fp32_accum: bool = False) -> tuple:
    """执行归约操作

    Args:
        op: ReduceOp操作码
        data: FP16输入数组(1-8个元素)
        fp32_accum: True=FP32累积后截断FP16(SUM/PREFIX_SUM), False=FP16累积

    Returns:
        SUM/MAX/MIN: (result_value,)
        ARGMAX/ARGMIN: (index, value)
        PREFIX_SUM: (prefix_sum_array,)
    """
    d = np.asarray(data, dtype=np.float16)
    n = len(d)

    if op == ReduceOp.SUM:
        if fp32_accum:
            return (_saturate_fp16_scalar(np.sum(d.astype(np.float32))),)
        return (_saturate_fp16_scalar(np.sum(d)),)

    elif op == ReduceOp.MAX:
        return (np.float16(np.max(d)),)

    elif op == ReduceOp.MIN:
        return (np.float16(np.min(d)),)

    elif op == ReduceOp.ARGMAX:
        idx = int(np.argmax(d))
        return (idx, d[idx])

    elif op == ReduceOp.ARGMIN:
        idx = int(np.argmin(d))
        return (idx, d[idx])

    elif op == ReduceOp.PREFIX_SUM:
        if fp32_accum:
            result = np.cumsum(d.astype(np.float32))
            clamped = np.where(np.isfinite(result), np.clip(result, -65504.0, 65504.0), result)
            return (clamped.astype(np.float16),)
        result = np.cumsum(d).astype(np.float32)
        clamped = np.where(np.isfinite(result), np.clip(result, -65504.0, 65504.0), result)
        return (clamped.astype(np.float16),)

    elif op == ReduceOp.CUSTOM:
        if fp32_accum:
            return (_saturate_fp16_scalar(np.sum(d.astype(np.float32))),)
        return (_saturate_fp16_scalar(np.sum(d)),)

    else:
        raise ValueError(f"未知Reduce操作码: {op}")
