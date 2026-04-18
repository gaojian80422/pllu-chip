"""FP32/FP16 bit-exact 验证辅助.

提供 numpy ↔ raw bit 的无损转换, 以及定向 RNE tie case 构造.
"""
import math
import random
import struct
from typing import Iterable


def fp32_to_bits(f: float) -> int:
    """float → 32-bit raw (uint32)."""
    return struct.unpack('<I', struct.pack('<f', float(f)))[0]


def bits_to_fp32(raw: int) -> float:
    """32-bit raw → float."""
    return struct.unpack('<f', struct.pack('<I', raw & 0xFFFFFFFF))[0]


def fp16_to_bits(f: float) -> int:
    return struct.unpack('<H', struct.pack('<e', float(f)))[0]


def bits_to_fp16(raw: int) -> float:
    return struct.unpack('<e', struct.pack('<H', raw & 0xFFFF))[0]


def make_fp32(sign: int, biased_exp: int, mantissa: int) -> int:
    """构造 32-bit raw. sign ∈ {0,1}, biased_exp ∈ [0, 255], mantissa ∈ [0, 2^23)."""
    return ((sign & 1) << 31) | ((biased_exp & 0xFF) << 23) | (mantissa & 0x7FFFFF)


def is_fp32_nan(raw: int) -> bool:
    return ((raw >> 23) & 0xFF) == 0xFF and (raw & 0x7FFFFF) != 0


def is_fp16_nan(raw: int) -> bool:
    return ((raw >> 10) & 0x1F) == 0x1F and (raw & 0x3FF) != 0


CANONICAL_QNAN_FP32 = 0x7FC00000
CANONICAL_QNAN_FP16 = 0x7E00


# --- 随机采样 ---

def random_normal_fp32(rng: random.Random) -> int:
    """随机 fp32 normal (包括符号), 指数 ∈ [1, 254]."""
    sign = rng.randint(0, 1)
    exp = rng.randint(1, 254)
    man = rng.randint(0, (1 << 23) - 1)
    return make_fp32(sign, exp, man)


def random_subnormal_fp32(rng: random.Random) -> int:
    """随机 fp32 subnormal (exp=0, mantissa 非零)."""
    sign = rng.randint(0, 1)
    man = rng.randint(1, (1 << 23) - 1)
    return make_fp32(sign, 0, man)


# --- 定向 tie vectors ---

def tie_vectors_fp32_to_fp16() -> Iterable[int]:
    """生成 fp32_to_fp16 RNE tie 样本 (G=1, R=0, S=0, LSB=0/1 各一)."""
    # Normal tie: mantissa = (lsb << 13) | (1 << 12)
    for fp16_exp_raw in range(1, 31):
        fp32_exp = fp16_exp_raw + 112
        for lsb in (0, 1):
            mantissa = (lsb << 13) | (1 << 12)
            yield make_fp32(0, fp32_exp, mantissa)
            yield make_fp32(1, fp32_exp, mantissa)

    # Subnormal tie: G 位在 sig24 bit[shift-1], 对应 fp32 mantissa bit[shift-2]
    for fp16_exp_raw in range(-14, 1):
        fp32_exp = fp16_exp_raw + 112
        shift = 14 - fp16_exp_raw
        g_pos = shift - 2
        if 0 <= g_pos < 23:
            for lsb in (0, 1):
                mantissa = (lsb << (g_pos + 1)) | (1 << g_pos)
                yield make_fp32(0, fp32_exp, mantissa)


def tie_vectors_fp32_add() -> Iterable[tuple[int, int]]:
    """fp32_add RNE tie: exp_diff=24, small 恰好对齐到 large 的 G 位."""
    for exp_large in range(24, 254):
        exp_small = exp_large - 24
        a = make_fp32(0, exp_large, 0)
        b = make_fp32(0, exp_small, 0)
        yield (a, b)
        a_odd = make_fp32(0, exp_large, 1)
        yield (a_odd, b)


def tie_vectors_fp32_mul() -> Iterable[tuple[int, int]]:
    """fp32_mul RNE tie: a_full * b_full 低 24 位 = 0x800000 (G=1, R=S=0)."""
    rng = random.Random(0xDEADBEEF)
    for _ in range(200):
        a_man = rng.randint(1, (1 << 23) - 1) | 1
        a_full = (1 << 23) | a_man
        if a_full % 2 == 0:
            continue
        inv_a = pow(a_full, -1, 1 << 24)
        b_full = (0x800000 * inv_a) & 0xFFFFFF
        if b_full >= (1 << 23):
            b_man = b_full & 0x7FFFFF
            yield (make_fp32(0, 127, a_man), make_fp32(0, 127, b_man))
