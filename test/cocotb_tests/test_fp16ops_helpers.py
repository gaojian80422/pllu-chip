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

    # Subnormal tie: G 位在 sig24[shift-1] = mantissa[shift-1] (shift<=23 时),
    #                LSB 位在 sig24[shift] = mantissa[shift] (shift<23 时).
    # 构造 mantissa[shift-1]=1, mantissa[shift]=lsb, 其余=0.
    for fp16_exp_raw in range(-14, 1):
        fp32_exp = fp16_exp_raw + 112
        shift = 14 - fp16_exp_raw
        g_pos = shift - 1
        lsb_pos = shift
        # 需要 g_pos ∈ [0, 22] 且 lsb_pos ∈ [0, 22] 才能全在 mantissa 内
        if not (0 <= g_pos < 23 and 0 <= lsb_pos < 23):
            continue
        for lsb in (0, 1):
            mantissa = (lsb << lsb_pos) | (1 << g_pos)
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
    """fp32_mul RNE tie: product[47]=1, product[23]=1, product[22:0]=0 (G=1, R=S=0).

    构造: a_full = 0xC00000 (3 × 2^22), b_full = 2 × odd_b, odd_b 奇数.
    product = 3 × 2^23 × odd_b. 低 23 位 = 0, bit[23] = odd_b mod 2 = 1.
    要 prod_msb = product[47] = 1, 即 odd_b ≥ ceil(2^24 / 3) 取奇数 ≥ 0x555557.
    """
    a_full = 0xC00000                     # 3 × 2^22
    a_man = a_full - (1 << 23)            # 0x400000
    count = 0
    for odd_b in range(0x555557, 1 << 23, 2):
        b_full = 2 * odd_b
        if not ((1 << 23) <= b_full < (1 << 24)):
            continue
        b_man = b_full - (1 << 23)
        product = a_full * b_full
        # Sanity check: tie 条件
        if ((product >> 47) & 1) != 1:
            continue
        if ((product >> 23) & 1) != 1:
            continue
        if (product & 0x7FFFFF) != 0:
            continue
        yield (make_fp32(0, 127, a_man), make_fp32(0, 127, b_man))
        count += 1
        if count >= 100:
            break
