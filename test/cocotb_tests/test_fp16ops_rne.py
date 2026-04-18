"""Fp16Ops IEEE 754 RNE bit-exact 验证 (vs numpy).

分层覆盖:
  - fp32_to_fp16 / fp32_add / fp32_mul / fp32_sub / fp32_gt
  - fp16_add / fp16_mul (通过 fp32 自动受益验证)
  - 随机 + 定向 tie + 边界

注意: harness 用 noIoPrefix(), Verilog 端口无 io_ 前缀.
cocotb 访问: dut.a32 / dut.sum32 / dut.a32_to_fp16 等.
"""
import os
import random
import sys

import cocotb
import numpy as np
from cocotb.triggers import Timer

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'test', 'cocotb_tests'))
from test_fp16ops_helpers import (
    fp32_to_bits, bits_to_fp32, make_fp32, CANONICAL_QNAN_FP32,
    is_fp32_nan,
    fp16_to_bits, bits_to_fp16, is_fp16_nan, CANONICAL_QNAN_FP16,
    random_normal_fp32, random_subnormal_fp32, tie_vectors_fp32_to_fp16,
    tie_vectors_fp32_add, tie_vectors_fp32_mul,
)


@cocotb.test()
async def test_smoke_fp32_add_one_plus_one(dut):
    """最小 smoke: 1.0 + 1.0 = 2.0, 验证 harness 联通."""
    dut.a32.value = fp32_to_bits(1.0)
    dut.b32.value = fp32_to_bits(1.0)
    dut.a16.value = 0
    dut.b16.value = 0
    await Timer(1, unit='ns')
    result = int(dut.sum32.value)
    assert result == fp32_to_bits(2.0), f"1.0 + 1.0 got {result:#x}, expected {fp32_to_bits(2.0):#x}"


# ---------------------------------------------------------------------------
# fp32_to_fp16 bit-exact 验证 (testing-first: 旧实现有 RNE + subnormal FTZ bug)
# ---------------------------------------------------------------------------

def _expected_fp32_to_fp16(fp32_raw: int) -> int:
    """numpy 参考: fp32 raw → fp16 raw (IEEE 754 RNE)."""
    as_f = bits_to_fp32(fp32_raw)
    if np.isnan(as_f):
        return CANONICAL_QNAN_FP16
    return fp16_to_bits(np.float16(as_f))


async def _check_fp32_to_fp16(dut, fp32_raw: int, label: str = ""):
    dut.a32.value = fp32_raw
    dut.b32.value = 0
    dut.a16.value = 0
    dut.b16.value = 0
    await Timer(1, unit='ns')
    rtl = int(dut.a32_to_fp16.value)
    exp = _expected_fp32_to_fp16(fp32_raw)
    if is_fp16_nan(exp):
        assert is_fp16_nan(rtl), f"{label} a={fp32_raw:#010x}: expected NaN, got {rtl:#06x}"
    else:
        assert rtl == exp, f"{label} a={fp32_raw:#010x}: RTL={rtl:#06x} ref={exp:#06x}"


@cocotb.test()
async def test_fp32_to_fp16_random_normal(dut):
    rng = random.Random(0xBEEF0001)
    for _ in range(2000):
        a = random_normal_fp32(rng)
        await _check_fp32_to_fp16(dut, a, "rand_normal")


@cocotb.test()
async def test_fp32_to_fp16_random_subnormal(dut):
    rng = random.Random(0xBEEF0002)
    for _ in range(500):
        a = random_subnormal_fp32(rng)
        await _check_fp32_to_fp16(dut, a, "rand_subnormal")


@cocotb.test()
async def test_fp32_to_fp16_ties(dut):
    for a in tie_vectors_fp32_to_fp16():
        await _check_fp32_to_fp16(dut, a, "tie")


@cocotb.test()
async def test_fp32_to_fp16_boundary(dut):
    """边界扫描 fp16_exp_raw ∈ {-16..32}."""
    cases = []
    for fp16_exp in range(-16, 33):
        fp32_exp = fp16_exp + 112
        if 0 <= fp32_exp <= 255:
            for man in (0, 1, 0x400000, 0x7FFFFF):
                cases.append(make_fp32(0, fp32_exp, man))
                cases.append(make_fp32(1, fp32_exp, man))
    for a in cases:
        await _check_fp32_to_fp16(dut, a, "boundary")


@cocotb.test()
async def test_fp32_to_fp16_special(dut):
    specials = [
        0x00000000,  # +0
        0x80000000,  # -0
        0x7F800000,  # +Inf
        0xFF800000,  # -Inf
        0x7FC00000,  # qNaN
        0x7FA00000,  # sNaN
        0x7F7FFFFF,  # max normal
        0x00800000,  # min normal
        0x007FFFFF,  # max subnormal
        0x00000001,  # min subnormal
    ]
    for a in specials:
        await _check_fp32_to_fp16(dut, a, "special")


# ---------------------------------------------------------------------------
# fp32_add bit-exact 验证 (testing-first: 旧实现有 G-only round + subnormal FTZ bug)
# ---------------------------------------------------------------------------

def _expected_fp32_add(a: int, b: int) -> int:
    a_f = np.float32(bits_to_fp32(a))
    b_f = np.float32(bits_to_fp32(b))
    result = a_f + b_f
    if np.isnan(result):
        return CANONICAL_QNAN_FP32
    return fp32_to_bits(float(result))


async def _check_fp32_add(dut, a: int, b: int, label: str = ""):
    dut.a32.value = a
    dut.b32.value = b
    dut.a16.value = 0
    dut.b16.value = 0
    await Timer(1, unit='ns')
    rtl = int(dut.sum32.value)
    exp = _expected_fp32_add(a, b)
    if is_fp32_nan(exp):
        assert is_fp32_nan(rtl), f"{label} a={a:#x} b={b:#x}: expected NaN, got {rtl:#x}"
    else:
        assert rtl == exp, f"{label} a={a:#x} b={b:#x}: RTL={rtl:#x} ref={exp:#x}"


@cocotb.test()
async def test_fp32_add_random_normal(dut):
    rng = random.Random(0xADD00001)
    for _ in range(5000):
        a = random_normal_fp32(rng)
        b = random_normal_fp32(rng)
        await _check_fp32_add(dut, a, b, "rand")


@cocotb.test()
async def test_fp32_add_random_subnormal(dut):
    rng = random.Random(0xADD00002)
    for _ in range(500):
        a = random_subnormal_fp32(rng)
        b = random_subnormal_fp32(rng)
        await _check_fp32_add(dut, a, b, "rand_sub")


@cocotb.test()
async def test_fp32_add_ties(dut):
    for (a, b) in tie_vectors_fp32_add():
        await _check_fp32_add(dut, a, b, "tie")


@cocotb.test()
async def test_fp32_add_cancellation(dut):
    """cancellation: 1.0 + 负数接近 -1 的 k ulp 微偏, 测 sticky 丢失."""
    base = make_fp32(0, 127, 0)  # 1.0
    for k in range(1, 500):
        b = make_fp32(1, 127, k & 0x7FFFFF)
        await _check_fp32_add(dut, base, b, f"cancel_{k}")


@cocotb.test()
async def test_fp32_add_exp_diff_boundary(dut):
    """exp_diff ∈ {0, 1, 2, 23, 24, 25, 26, 27, 254} 扫描."""
    rng = random.Random(0xEDB00001)
    for diff in (0, 1, 2, 23, 24, 25, 26, 27, 254):
        for _ in range(50):
            exp_large = rng.randint(max(1, diff), 254)
            exp_small = max(0, exp_large - diff)
            a = make_fp32(0, exp_large, rng.randint(0, 0x7FFFFF))
            b = make_fp32(0, exp_small, rng.randint(0, 0x7FFFFF))
            await _check_fp32_add(dut, a, b, f"diff_{diff}")


@cocotb.test()
async def test_fp32_add_special(dut):
    specials = [0x00000000, 0x80000000, 0x7F800000, 0xFF800000, 0x7FC00000]
    for a in specials:
        for b in specials:
            await _check_fp32_add(dut, a, b, "special")


# ---------------------------------------------------------------------------
# fp32_sub bit-exact 验证 (sub = add + 翻转 b 符号)
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_fp32_sub_random(dut):
    """2000 随机 normal 对, bit-exact vs numpy fp32 减法."""
    rng = random.Random(0x50B0001)
    for _ in range(2000):
        a = random_normal_fp32(rng)
        b = random_normal_fp32(rng)
        dut.a32.value = a
        dut.b32.value = b
        dut.a16.value = 0
        dut.b16.value = 0
        await Timer(1, unit='ns')
        rtl = int(dut.sub32.value)
        exp_f = np.float32(bits_to_fp32(a)) - np.float32(bits_to_fp32(b))
        exp = CANONICAL_QNAN_FP32 if np.isnan(exp_f) else fp32_to_bits(float(exp_f))
        if is_fp32_nan(exp):
            assert is_fp32_nan(rtl), f"sub a={a:#x} b={b:#x}: expected NaN, got {rtl:#x}"
        else:
            assert rtl == exp, f"sub a={a:#x} b={b:#x}: RTL={rtl:#x} ref={exp:#x}"


# ---------------------------------------------------------------------------
# fp32_mul bit-exact 验证 (testing-first: 旧实现 G-only round + FTZ subnormal bug)
# ---------------------------------------------------------------------------

def _expected_fp32_mul(a: int, b: int) -> int:
    result = np.float32(bits_to_fp32(a)) * np.float32(bits_to_fp32(b))
    if np.isnan(result):
        return CANONICAL_QNAN_FP32
    return fp32_to_bits(float(result))


async def _check_fp32_mul(dut, a: int, b: int, label: str = ""):
    dut.a32.value = a
    dut.b32.value = b
    dut.a16.value = 0
    dut.b16.value = 0
    await Timer(1, unit='ns')
    rtl = int(dut.prod32.value)
    exp = _expected_fp32_mul(a, b)
    if is_fp32_nan(exp):
        assert is_fp32_nan(rtl), f"{label} a={a:#x} b={b:#x}: expected NaN, got {rtl:#x}"
    else:
        assert rtl == exp, f"{label} a={a:#x} b={b:#x}: RTL={rtl:#x} ref={exp:#x}"


@cocotb.test()
async def test_fp32_mul_random_normal(dut):
    rng = random.Random(0xEA100001)
    for _ in range(5000):
        a = random_normal_fp32(rng)
        b = random_normal_fp32(rng)
        await _check_fp32_mul(dut, a, b, "rand")


@cocotb.test()
async def test_fp32_mul_random_subnormal(dut):
    rng = random.Random(0xEA100002)
    for _ in range(500):
        a = random_subnormal_fp32(rng)
        b = random_subnormal_fp32(rng)
        await _check_fp32_mul(dut, a, b, "rand_sub")


@cocotb.test()
async def test_fp32_mul_ties(dut):
    for (a, b) in tie_vectors_fp32_mul():
        await _check_fp32_mul(dut, a, b, "tie")


@cocotb.test()
async def test_fp32_mul_subnormal_output(dut):
    """构造 a*b 产出 subnormal (final_exp ∈ [-149, 0])."""
    rng = random.Random(0xEA100003)
    tried = 0
    yielded = 0
    while tried < 2000 and yielded < 500:
        tried += 1
        exp_a = rng.randint(1, 50)
        exp_b = rng.randint(1, 50)
        if exp_a + exp_b >= 127:
            continue
        a = make_fp32(0, exp_a, rng.randint(0, 0x7FFFFF))
        b = make_fp32(0, exp_b, rng.randint(0, 0x7FFFFF))
        await _check_fp32_mul(dut, a, b, "sub_out")
        yielded += 1


@cocotb.test()
async def test_fp32_mul_special(dut):
    specials = [0x00000000, 0x80000000, 0x7F800000, 0xFF800000, 0x7FC00000,
                0x3F800000, 0xBF800000]
    for a in specials:
        for b in specials:
            await _check_fp32_mul(dut, a, b, "special")


# ---------------------------------------------------------------------------
# Task 10: fp16_add / fp16_mul 交叉验证 (通过 fp32_* 自动受益)
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_fp16_add_random(dut):
    rng = random.Random(0xF1600001)
    for _ in range(3000):
        a16 = rng.randint(0, 0xFFFF)
        b16 = rng.randint(0, 0xFFFF)
        dut.a32.value = 0
        dut.b32.value = 0
        dut.a16.value = a16
        dut.b16.value = b16
        await Timer(1, unit='ns')
        rtl = int(dut.sum16.value)
        a_f = np.float16(bits_to_fp16(a16))
        b_f = np.float16(bits_to_fp16(b16))
        result = a_f + b_f
        if np.isnan(result):
            assert is_fp16_nan(rtl), f"fp16_add a={a16:#x} b={b16:#x} → NaN, got {rtl:#x}"
        else:
            exp = fp16_to_bits(result)
            assert rtl == exp, f"fp16_add a={a16:#x} b={b16:#x}: RTL={rtl:#x} ref={exp:#x}"


@cocotb.test()
async def test_fp16_mul_random(dut):
    rng = random.Random(0xF1600002)
    for _ in range(3000):
        a16 = rng.randint(0, 0xFFFF)
        b16 = rng.randint(0, 0xFFFF)
        dut.a32.value = 0
        dut.b32.value = 0
        dut.a16.value = a16
        dut.b16.value = b16
        await Timer(1, unit='ns')
        rtl = int(dut.prod16.value)
        a_f = np.float16(bits_to_fp16(a16))
        b_f = np.float16(bits_to_fp16(b16))
        result = a_f * b_f
        if np.isnan(result):
            assert is_fp16_nan(rtl)
        else:
            exp = fp16_to_bits(result)
            assert rtl == exp, f"fp16_mul a={a16:#x} b={b16:#x}: RTL={rtl:#x} ref={exp:#x}"
