"""FeedbackMux 扩展 cocotb 测试

覆盖:
  - 特殊 FP16 值透传 (NaN, Inf, 负零, subnormal)
  - 128-bit 全位完整性 (全1/全0/棋盘格)
  - 数据源与 config 同时变化
  - 反向路由 (所有目标选 reduce_out)
  - 单目标切换 (其余固定)
  - 交叉路由独立性验证
  - 大量随机源数据 + 随机 config
  - 128-bit 边界位验证 (MSB/LSB)
"""
import cocotb
import numpy as np
from cocotb.triggers import Timer


# ---------------------------------------------------------------------------
# 辅助函数 (复用基础测试的逻辑)
# ---------------------------------------------------------------------------

def np_to_int128(arr: np.ndarray) -> int:
    data = np.asarray(arr, dtype=np.float16)[:8]
    return int.from_bytes(data.tobytes(), 'little')


def int128_to_np(val: int) -> np.ndarray:
    raw = val.to_bytes(16, 'little')
    return np.frombuffer(raw, dtype=np.float16).copy()


def set_sources(dut, mac_out, vec_out, lut_out, reduce_out):
    dut.io_mac_out.value = np_to_int128(mac_out)
    dut.io_vec_out.value = np_to_int128(vec_out)
    dut.io_lut_out.value = np_to_int128(lut_out)
    dut.io_reduce_out.value = np_to_int128(reduce_out)


def set_sources_raw(dut, mac_val, vec_val, lut_val, reduce_val):
    """直接设置 128-bit 整数值"""
    dut.io_mac_out.value = mac_val
    dut.io_vec_out.value = vec_val
    dut.io_lut_out.value = lut_val
    dut.io_reduce_out.value = reduce_val


def read_outputs(dut):
    mac_in = int128_to_np(dut.io_mac_in.value.to_unsigned())
    vec_in = int128_to_np(dut.io_vec_in.value.to_unsigned())
    lut_in = int128_to_np(dut.io_lut_in.value.to_unsigned())
    reduce_in = int128_to_np(dut.io_reduce_in.value.to_unsigned())
    return mac_in, vec_in, lut_in, reduce_in


def read_outputs_raw(dut):
    """读取 128-bit 原始整数值"""
    return (
        dut.io_mac_in.value.to_unsigned(),
        dut.io_vec_in.value.to_unsigned(),
        dut.io_lut_in.value.to_unsigned(),
        dut.io_reduce_in.value.to_unsigned(),
    )


SOURCES_MAP = ["mac_out", "vec_out", "lut_out", "reduce_out"]
TARGETS_MAP = ["mac_in", "vec_in", "lut_in", "reduce_in"]


# ===========================================================================
# 特殊 FP16 值透传
# ===========================================================================

@cocotb.test()
async def test_special_fp16_passthrough(dut):
    """特殊 FP16 值 (NaN, +Inf, -Inf, -0, subnormal) 在路由后 bit-exact 保留"""
    # 构造含特殊值的数据
    nan_val = np.float16('nan')
    inf_val = np.float16('inf')
    ninf_val = np.float16('-inf')
    nzero = np.float16('-0.0')
    # 最小 subnormal: 0x0001
    subnorm = np.frombuffer(b'\x01\x00', dtype=np.float16)[0]

    mac_data = np.array([nan_val, inf_val, ninf_val, nzero, subnorm, 1.0, -1.0, 0.0],
                        dtype=np.float16)
    vec_data = np.array([0.0, nan_val, inf_val, ninf_val, nzero, subnorm, 1.0, -1.0],
                        dtype=np.float16)
    lut_data = np.array([-1.0, 0.0, nan_val, inf_val, ninf_val, nzero, subnorm, 1.0],
                        dtype=np.float16)
    reduce_data = np.array([1.0, -1.0, 0.0, nan_val, inf_val, ninf_val, nzero, subnorm],
                           dtype=np.float16)

    sources_np = [mac_data, vec_data, lut_data, reduce_data]
    sources_int = [np_to_int128(s) for s in sources_np]

    # 测试 4 种单源路由: 全选 MAC(0x00), 全选 VEC(0x55), 全选 LUT(0xAA), 全选 Reduce(0xFF)
    for sel_idx, config in enumerate([0x00, 0x55, 0xAA, 0xFF]):
        dut.io_config.value = config
        set_sources(dut, mac_data, vec_data, lut_data, reduce_data)
        await Timer(1, unit="ns")

        for target_idx in range(4):
            out_raw = read_outputs_raw(dut)[target_idx]
            expected_raw = sources_int[sel_idx]
            assert out_raw == expected_raw, (
                f"config=0x{config:02X} target={TARGETS_MAP[target_idx]}: "
                f"raw=0x{out_raw:032X} != expected=0x{expected_raw:032X}")

    dut._log.info("test_special_fp16_passthrough PASSED")


# ===========================================================================
# 128-bit 全位完整性
# ===========================================================================

@cocotb.test()
async def test_128bit_patterns(dut):
    """128-bit 特殊位模式: 全0, 全1, 棋盘格, 交替字节"""
    patterns = [
        0x00000000000000000000000000000000,
        0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF,
        0xAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA,
        0x55555555555555555555555555555555,
        0xFF00FF00FF00FF00FF00FF00FF00FF00,
        0x00FF00FF00FF00FF00FF00FF00FF00FF,
        0x80000000000000000000000000000001,  # MSB + LSB
        0x00000000000000010000000000000000,  # 单bit在中间
    ]

    # 对每种模式, 设置为 mac_out, config=0x00 全选 mac_out
    dut.io_config.value = 0x00
    for pat in patterns:
        set_sources_raw(dut, pat, ~pat & ((1 << 128) - 1), pat, ~pat & ((1 << 128) - 1))
        await Timer(1, unit="ns")

        mac_in, vec_in, lut_in, reduce_in = read_outputs_raw(dut)
        assert mac_in == pat, f"mac_in: 0x{mac_in:032X} != 0x{pat:032X}"
        assert vec_in == pat, f"vec_in: 0x{vec_in:032X} != 0x{pat:032X}"
        assert lut_in == pat, f"lut_in: 0x{lut_in:032X} != 0x{pat:032X}"
        assert reduce_in == pat, f"reduce_in: 0x{reduce_in:032X} != 0x{pat:032X}"

    dut._log.info("test_128bit_patterns PASSED (8 patterns)")


# ===========================================================================
# 数据源与 config 同时变化
# ===========================================================================

@cocotb.test()
async def test_simultaneous_data_and_config_change(dut):
    """数据源和 config 在同一时刻同时变化, 输出应立即正确 (纯组合逻辑)"""
    rng = np.random.default_rng(77)

    for trial in range(30):
        config = rng.integers(0, 256)
        sources = [rng.standard_normal(8).astype(np.float16) for _ in range(4)]
        sources_int = [np_to_int128(s) for s in sources]

        # 同时设置 config 和数据
        dut.io_config.value = int(config)
        set_sources(dut, sources[0], sources[1], sources[2], sources[3])
        await Timer(1, unit="ns")

        for dest_idx in range(4):
            sel = (int(config) >> (dest_idx * 2)) & 0x3
            out_raw = read_outputs_raw(dut)[dest_idx]
            expected_raw = sources_int[sel]
            assert out_raw == expected_raw, (
                f"trial={trial} config=0x{int(config):02X} "
                f"{TARGETS_MAP[dest_idx]}: sel={sel} mismatch")

    dut._log.info("test_simultaneous_data_and_config_change PASSED (30 trials)")


# ===========================================================================
# 全选 reduce_out (0xFF)
# ===========================================================================

@cocotb.test()
async def test_all_from_reduce(dut):
    """config=0xFF: 所有目标选 reduce_out (11 11 11 11)"""
    mac_data = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    vec_data = np.array([10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], dtype=np.float16)
    lut_data = np.array([0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8], dtype=np.float16)
    reduce_data = np.array([100.0, 200.0, 300.0, 400.0, 500.0, 600.0, 700.0, 800.0],
                           dtype=np.float16)

    dut.io_config.value = 0xFF
    set_sources(dut, mac_data, vec_data, lut_data, reduce_data)
    await Timer(1, unit="ns")

    mac_in, vec_in, lut_in, reduce_in = read_outputs(dut)
    assert np.array_equal(mac_in, reduce_data), "mac_in 应等于 reduce_data"
    assert np.array_equal(vec_in, reduce_data), "vec_in 应等于 reduce_data"
    assert np.array_equal(lut_in, reduce_data), "lut_in 应等于 reduce_data"
    assert np.array_equal(reduce_in, reduce_data), "reduce_in 应等于 reduce_data"

    dut._log.info("test_all_from_reduce PASSED")


# ===========================================================================
# 单目标切换, 其余固定
# ===========================================================================

@cocotb.test()
async def test_single_target_sweep(dut):
    """逐个目标遍历 4 种源选择, 其余目标固定选 MAC_out"""
    sources = [
        np.array([1.0, 0, 0, 0, 0, 0, 0, 0], dtype=np.float16),
        np.array([0, 2.0, 0, 0, 0, 0, 0, 0], dtype=np.float16),
        np.array([0, 0, 3.0, 0, 0, 0, 0, 0], dtype=np.float16),
        np.array([0, 0, 0, 4.0, 0, 0, 0, 0], dtype=np.float16),
    ]
    set_sources(dut, sources[0], sources[1], sources[2], sources[3])

    for target_idx in range(4):
        for src_sel in range(4):
            # 基础 config: 所有目标选 MAC_out (00)
            config = 0x00
            # 覆盖 target_idx 的选择
            config |= (src_sel << (target_idx * 2))

            dut.io_config.value = config
            await Timer(1, unit="ns")

            outputs = read_outputs(dut)
            actual = outputs[target_idx]
            expected = sources[src_sel]
            assert np.array_equal(actual, expected), (
                f"target={TARGETS_MAP[target_idx]} sel={src_sel}: "
                f"actual={actual} != expected={expected}")

    dut._log.info("test_single_target_sweep PASSED (16 combinations)")


# ===========================================================================
# 交叉路由独立性
# ===========================================================================

@cocotb.test()
async def test_cross_route_independence(dut):
    """每个目标选不同的非自身源, 验证路由独立不干扰

    MAC_in←VEC(01), VEC_in←LUT(10), LUT_in←Reduce(11), Reduce_in←MAC(00)
    config = 00_11_10_01 = 0x39
    """
    mac_data = np.arange(1, 9, dtype=np.float16)
    vec_data = np.arange(11, 19, dtype=np.float16)
    lut_data = np.arange(21, 29, dtype=np.float16)
    reduce_data = np.arange(31, 39, dtype=np.float16)

    dut.io_config.value = 0x39  # 00_11_10_01
    set_sources(dut, mac_data, vec_data, lut_data, reduce_data)
    await Timer(1, unit="ns")

    mac_in, vec_in, lut_in, reduce_in = read_outputs(dut)

    assert np.array_equal(mac_in, vec_data), "MAC_in 应选 VEC_out"
    assert np.array_equal(vec_in, lut_data), "VEC_in 应选 LUT_out"
    assert np.array_equal(lut_in, reduce_data), "LUT_in 应选 Reduce_out"
    assert np.array_equal(reduce_in, mac_data), "Reduce_in 应选 MAC_out"

    dut._log.info("test_cross_route_independence PASSED")


# ===========================================================================
# 大量随机源数据 + 随机 config (压力测试)
# ===========================================================================

@cocotb.test()
async def test_random_stress_100_rounds(dut):
    """100 轮随机数据 + 随机 config, 验证 bit-exact 正确"""
    import random as stdlib_random
    rng_std = stdlib_random.Random(2024)

    for trial in range(100):
        config = rng_std.randint(0, 255)
        # 生成 4 个随机 128-bit 值
        raw_vals = [rng_std.getrandbits(128) for _ in range(4)]

        set_sources_raw(dut, raw_vals[0], raw_vals[1],
                        raw_vals[2], raw_vals[3])
        dut.io_config.value = config
        await Timer(1, unit="ns")

        outputs = read_outputs_raw(dut)
        for dest_idx in range(4):
            sel = (int(config) >> (dest_idx * 2)) & 0x3
            assert outputs[dest_idx] == int(raw_vals[sel]), (
                f"trial={trial} config=0x{int(config):02X} "
                f"{TARGETS_MAP[dest_idx]}: sel={sel} mismatch")

    dut._log.info("test_random_stress_100_rounds PASSED")


# ===========================================================================
# MSB/LSB 边界位验证
# ===========================================================================

@cocotb.test()
async def test_msb_lsb_isolation(dut):
    """验证 128-bit 路径的 MSB 和 LSB 独立传播, 无串扰"""
    # 只有 bit 0 为 1
    lsb_only = 1
    # 只有 bit 127 为 1
    msb_only = 1 << 127
    # 交替: 偶数位为 1
    even_bits = sum(1 << i for i in range(0, 128, 2))
    # 交替: 奇数位为 1
    odd_bits = sum(1 << i for i in range(1, 128, 2))

    test_cases = [
        (lsb_only, "LSB_only"),
        (msb_only, "MSB_only"),
        (even_bits, "even_bits"),
        (odd_bits, "odd_bits"),
    ]

    for val, name in test_cases:
        # 每个源放不同的位模式
        set_sources_raw(dut, val, val << 1 if val < (1 << 127) else val >> 1,
                        val, val)

        # 逐个选择源验证
        for sel in range(4):
            config = sel | (sel << 2) | (sel << 4) | (sel << 6)
            dut.io_config.value = config
            await Timer(1, unit="ns")

            outputs = read_outputs_raw(dut)
            # 所有输出应相同 (全选同一源)
            for target_idx in range(4):
                assert outputs[target_idx] == outputs[0], (
                    f"{name} sel={sel}: {TARGETS_MAP[target_idx]} "
                    f"!= {TARGETS_MAP[0]}")

    dut._log.info("test_msb_lsb_isolation PASSED")
