"""PLLU-T1 VEC ALU仿真: 8-lane 16种操作

hardware_spec.md §3.3:
- 8-lane SIMD, 每lane处理FP16
- 15种操作码(0-2,4-14有效, 3和15保留; DIV通过LUT reciprocal+MUL实现)
- lane掩码: 8-bit控制哪些lane活跃, bit[i]=1表示lane i活跃
  vec_execute的lane_mask参数, 默认0xFF(全部活跃)
"""
import warnings
import numpy as np
from enum import IntEnum

# FP16 饱和截断: 真实硬件的 FP32→FP16 转换使用饱和算术,
# 超出 ±65504 的值截断到 ±65504 而非产生 inf。
_FP16_MAX = np.float32(65504.0)


def _saturate_fp16(arr: np.ndarray) -> np.ndarray:
    """FP32→FP16 饱和转换: 有限值超范围截断到 ±65504, inf/nan 保留。

    硬件 FP32→FP16 转换对有限溢出使用饱和算术, 防止 inf 雪崩;
    inf/nan 输入保持原样传播 (IEEE 754 语义)。
    """
    clipped = np.where(np.isfinite(arr), np.clip(arr, -_FP16_MAX, _FP16_MAX), arr)
    return clipped.astype(np.float16)


class VecOp(IntEnum):
    ADD = 0
    SUB = 1
    MUL = 2
    # 3 = 保留(无硬件除法器, 用LUT reciprocal + MUL替代)
    MAX = 4
    MIN = 5
    ABS = 6
    NEG = 7
    SELECT = 8
    GATHER = 9
    SCATTER = 10
    CLAMP = 11
    CAST_I4_F16 = 12
    CAST_F16_I4 = 13
    SCALE = 14


LANES = 8


def vec_execute(op: int, a: np.ndarray, b: np.ndarray, lane_mask: int = 0xFF,
                input_fp32: bool = False, output_fp32: bool = False) -> np.ndarray:
    """执行VEC ALU操作

    Args:
        op: 操作码 (VecOp枚举值)
        a: 输入A, 8×FP16 或 8×FP32 (input_fp32=True)
        b: 输入B, 8×FP16 或 8×FP32 (input_fp32=True)
        lane_mask: 8-bit lane掩码, bit[i]=1表示lane i活跃, 默认0xFF全部活跃
        input_fp32: True=输入为FP32 (从2个L1 slot读取)
        output_fp32: True=输出为FP32 (写2个L1 slot，不截断)
    Returns:
        输出, 8×FP16 或 8×FP32 (CAST_F16_I4返回int8)
    """
    # 硬件始终在 FP32 内部计算 (FP16 输入 upcast → FP32 运算 → 输出截断)
    # input_fp32/output_fp32 控制 L1 读写格式 (FP16 1slot vs FP32 2slots)
    if input_fp32:
        a = np.asarray(a, dtype=np.float32)[:LANES]
        b = np.asarray(b, dtype=np.float32)[:LANES]
    else:
        a = np.asarray(a, dtype=np.float16)[:LANES].astype(np.float32)
        b = np.asarray(b, dtype=np.float16)[:LANES].astype(np.float32)
    dtype = np.float32

    out = np.zeros(LANES, dtype=dtype)
    # 兼容旧编码: lane_mask=0 视为 0xFF (全部 lane 激活)
    effective_mask = lane_mask if lane_mask != 0 else 0xFF

    if op == VecOp.ADD:
        out = a + b
    elif op == VecOp.SUB:
        out = a - b
    elif op == VecOp.MUL:
        out = a * b
    elif op == 3:
        raise ValueError("VEC DIV(opcode 3)已保留, 使用LUT(reciprocal)+MUL替代")
    elif op == VecOp.MAX:
        out = np.maximum(a, b)
    elif op == VecOp.MIN:
        out = np.minimum(a, b)
    elif op == VecOp.ABS:
        out = np.abs(a)
    elif op == VecOp.NEG:
        out = -a
    elif op == VecOp.SELECT:
        zero = np.float32(0)
        out = np.where(b != 0, a, zero)
    elif op == VecOp.GATHER:
        indices = b.astype(np.int32) % LANES
        out = a[indices]
    elif op == VecOp.SCATTER:
        indices = b.astype(np.int32) % LANES
        unique_indices = set()
        has_conflict = False
        for i in range(LANES):
            if indices[i] in unique_indices:
                has_conflict = True
                break
            unique_indices.add(indices[i])
        if has_conflict:
            warnings.warn(
                f"SCATTER duplicate index conflict: indices={indices.tolist()}",
                RuntimeWarning,
                stacklevel=2,
            )
        out = np.zeros(LANES, dtype=np.float32)
        for i in range(LANES):
            out[indices[i]] = a[i]
        for i in range(LANES):
            if not (effective_mask & (1 << i)):
                out[i] = 0.0
        if not output_fp32:
            return _saturate_fp16(out)
        return out
    elif op == VecOp.CLAMP:
        low, high = dtype(b[0]), dtype(b[1])
        out = np.clip(a, low, high)
    elif op == VecOp.CAST_I4_F16:
        a16 = np.asarray(a, dtype=np.float16)
        raw = a16.view(np.uint16) & 0xF
        signed = np.where(raw >= 8, raw.astype(np.int16) - 16, raw.astype(np.int16))
        out = signed.astype(np.float16)
        if output_fp32:
            out = out.astype(np.float32)
    elif op == VecOp.CAST_F16_I4:
        a16 = np.asarray(a, dtype=np.float16)
        clamped = np.clip(np.round(a16).astype(np.int16), -8, 7)
        result_i4 = clamped.astype(np.int8)
        for i in range(LANES):
            if not (lane_mask & (1 << i)):
                result_i4[i] = 0
        return result_i4
    elif op == VecOp.SCALE:
        out = a * b[0]  # B[0]广播
    else:
        raise ValueError(f"未知VEC操作码: {op}")

    if not output_fp32:
        out = _saturate_fp16(out)
    else:
        out = out.astype(np.float32)
    # 应用lane_mask
    zero = np.float32(0) if output_fp32 else np.float16(0)
    for i in range(LANES):
        if not (effective_mask & (1 << i)):
            out[i] = zero
    return out
