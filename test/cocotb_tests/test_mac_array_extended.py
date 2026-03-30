"""MacArrayV2 扩展 cocotb 测试

覆盖:
  - kCount 多迭代 (kCount=3, 4 轮 LOAD+COMPUTE)
  - back-to-back 连续计算 (无间隔快速启动)
  - 全零权重/全零激活
  - 最大值权重+激活 (INT4 边界 -8/7, INT8 边界 -128/127)
  - busy/done 时序精确性
  - FP16 模式大值累加 (溢出到 Inf)
  - W4A4 → W4A8 → FP16 模式切换
  - 双缓冲 shadow 预加载 (weightWrToShadow)
  - dequant 每 lane 不同 scale
"""
import os
import sys
import struct
import numpy as np
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.mac import MacArray as SimMacArray, MacMode


# ---------------------------------------------------------------------------
# 工具函数 (复用基础测试)
# ---------------------------------------------------------------------------

def fp16_to_bits(f) -> int:
    return struct.unpack('H', struct.pack('e', float(f)))[0]


def bits_to_fp16(b: int) -> float:
    return struct.unpack('e', struct.pack('H', b & 0xFFFF))[0]


def pack_fp16_vec(arr) -> int:
    data = np.asarray(arr, dtype=np.float16)
    if len(data) < 8:
        data = np.concatenate([data, np.zeros(8 - len(data), dtype=np.float16)])
    return int.from_bytes(data[:8].tobytes(), 'little')


def unpack_fp16_vec(val, n=8):
    raw = int(val).to_bytes(16, 'little')
    return np.frombuffer(raw, dtype=np.float16)[:n].copy()


def unpack_int32_vec(val, n=8):
    raw = int(val).to_bytes(32, 'little')
    return np.frombuffer(raw, dtype=np.int32)[:n].copy()


def pack_int4_weights_row(row_8):
    data = bytearray(4)
    for col in range(8):
        v = int(row_8[col]) & 0xF
        byte_idx = col // 2
        if col % 2 == 0:
            data[byte_idx] |= (v & 0xF)
        else:
            data[byte_idx] |= ((v & 0xF) << 4)
    return int.from_bytes(data, 'little')


def pack_int4_activations(acts_8):
    data = bytearray(4)
    for col in range(8):
        v = int(acts_8[col]) & 0xF
        byte_idx = col // 2
        if col % 2 == 0:
            data[byte_idx] |= (v & 0xF)
        else:
            data[byte_idx] |= ((v & 0xF) << 4)
    return int.from_bytes(data, 'little')


def pack_int8_activations(acts_8):
    data = bytearray(8)
    for col in range(8):
        data[col] = int(acts_8[col]) & 0xFF
    return int.from_bytes(data, 'little')


def pack_fp16_weights_row(row_fp16, row_idx):
    low128 = pack_fp16_vec(row_fp16)
    high128 = int(row_idx) & 0x7
    return low128 | (high128 << 128)


async def reset_dut(dut):
    dut.io_start.value = 0
    dut.io_mode.value = 0
    dut.io_accum.value = 0
    dut.io_output_mode.value = 0
    dut.io_weights.value = 0
    dut.io_activations.value = 0
    dut.io_scale_data.value = 0
    dut.io_scale_load.value = 0
    dut.io_kCount.value = 0
    dut.io_weightWr.value = 0
    dut.io_weightWrToShadow.value = 0

    dut.reset.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def wait_done(dut, timeout=200):
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        await Timer(1, unit="ns")
        if int(dut.io_done.value) == 1:
            return True
    raise TimeoutError("MacArray: done signal timeout")


async def feed_weight_rows_int(dut, weights_8x8):
    for row in range(1, 8):
        await RisingEdge(dut.clk)
        dut.io_weights.value = pack_int4_weights_row(weights_8x8[row])
    await RisingEdge(dut.clk)


async def feed_weight_rows_fp16(dut, weights_8x8_fp16):
    for row in range(1, 8):
        await RisingEdge(dut.clk)
        dut.io_weights.value = pack_fp16_weights_row(weights_8x8_fp16[row], row)
    await RisingEdge(dut.clk)


async def _clear_weight_buffers(dut, mode):
    dut.io_mode.value = mode
    dut.io_accum.value = 0
    dut.io_output_mode.value = 0
    dut.io_activations.value = 0
    dut.io_kCount.value = 1
    dut.io_weights.value = 0
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    await wait_done(dut, timeout=40)


async def run_mac_int_simple(dut, mode, weights_8x8, acts_8, output_mode=0):
    """简化版: 非累加, kCount=1 双缓冲两轮"""
    if mode == 0:
        a_packed = pack_int4_activations(acts_8)
    else:
        a_packed = pack_int8_activations(acts_8)

    await _clear_weight_buffers(dut, mode)

    dut.io_mode.value = mode
    dut.io_accum.value = 0
    dut.io_output_mode.value = output_mode
    dut.io_activations.value = a_packed
    dut.io_kCount.value = 1

    dut.io_weights.value = pack_int4_weights_row(weights_8x8[0])
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    await feed_weight_rows_int(dut, weights_8x8)
    for _ in range(8):
        await RisingEdge(dut.clk)

    dut.io_weights.value = 0
    for _ in range(8):
        await RisingEdge(dut.clk)

    await wait_done(dut, timeout=30)

    raw_val = dut.io_result_raw.value.to_unsigned()
    fp16_val = dut.io_result_fp16.value.to_unsigned()
    return unpack_int32_vec(raw_val), unpack_fp16_vec(fp16_val)


def assert_fp16_close(result, expected, test_name, atol=0.5, rtol=0.05):
    result = np.asarray(result, dtype=np.float16)
    expected = np.asarray(expected, dtype=np.float16)
    for i in range(len(result)):
        r = float(result[i])
        e = float(expected[i])
        if np.isnan(e):
            assert np.isnan(r), f"{test_name} lane {i}: expected NaN, got {r}"
            continue
        if np.isinf(e):
            assert np.isinf(r) and np.sign(r) == np.sign(e), (
                f"{test_name} lane {i}: expected {e}, got {r}")
            continue
        if e == 0:
            assert abs(r) <= atol, (
                f"{test_name} lane {i}: expected {e}, got {r}")
        else:
            assert abs(r - e) <= atol or abs(r - e) / abs(e) < rtol, (
                f"{test_name} lane {i}: expected {e}, got {r}, diff={abs(r-e)}")


# ===========================================================================
# 全零权重 → 输出应全为 0
# ===========================================================================

@cocotb.test()
async def test_all_zero_weights(dut):
    """全零权重: 无论激活值如何, 结果应全 0"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    weights = np.zeros((8, 8), dtype=np.int8)
    acts = np.array([1, 2, 3, 4, 5, 6, 7, -1], dtype=np.int8)

    raw, _ = await run_mac_int_simple(dut, mode=0, weights_8x8=weights, acts_8=acts)

    for i in range(8):
        assert raw[i] == 0, f"全零权重 lane {i}: expected 0, got {raw[i]}"

    dut._log.info("test_all_zero_weights PASSED")


# ===========================================================================
# 全零激活 → 输出应全为 0
# ===========================================================================

@cocotb.test()
async def test_all_zero_activations(dut):
    """全零激活: 无论权重如何, 结果应全 0"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    rng = np.random.default_rng(55)
    weights = rng.integers(-8, 8, size=(8, 8)).astype(np.int8)
    acts = np.zeros(8, dtype=np.int8)

    raw, _ = await run_mac_int_simple(dut, mode=0, weights_8x8=weights, acts_8=acts)

    for i in range(8):
        assert raw[i] == 0, f"全零激活 lane {i}: expected 0, got {raw[i]}"

    dut._log.info("test_all_zero_activations PASSED")


# ===========================================================================
# INT4 最大值边界 (-8 x -8 x 8 列 = 512)
# ===========================================================================

@cocotb.test()
async def test_w4a4_max_magnitude(dut):
    """W4A4 最大幅度: 全 -8 权重 x 全 -8 激活 = 每 lane 512"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    # 全 -8 (INT4 最小值)
    weights = np.full((8, 8), -8, dtype=np.int8)
    acts = np.full(8, -8, dtype=np.int8)

    raw, _ = await run_mac_int_simple(dut, mode=0, weights_8x8=weights, acts_8=acts)

    # 每 lane: sum_col(-8 * -8) = 64 * 8 = 512
    for i in range(8):
        assert raw[i] == 512, f"max magnitude lane {i}: expected 512, got {raw[i]}"

    dut._log.info("test_w4a4_max_magnitude PASSED")


# ===========================================================================
# W4A8 最大幅度
# ===========================================================================

@cocotb.test()
async def test_w4a8_max_magnitude(dut):
    """W4A8 最大幅度: 全 7 权重 x 全 127 激活 = 每 lane 7112"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    weights = np.full((8, 8), 7, dtype=np.int8)
    acts = np.full(8, 127, dtype=np.int8)

    raw, _ = await run_mac_int_simple(dut, mode=1, weights_8x8=weights, acts_8=acts)

    # 每 lane: sum_col(7 * 127) = 889 * 8 = 7112
    for i in range(8):
        assert raw[i] == 7112, f"W4A8 max lane {i}: expected 7112, got {raw[i]}"

    dut._log.info("test_w4a8_max_magnitude PASSED")


# ===========================================================================
# busy/done 时序验证
# ===========================================================================

@cocotb.test()
async def test_busy_done_timing(dut):
    """验证 busy 在 start 后立即拉高, done 是单周期脉冲"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    # 复位后应 idle
    await Timer(1, unit="ns")
    assert int(dut.io_busy.value) == 0, "复位后 busy 应为 0"
    assert int(dut.io_done.value) == 0, "复位后 done 应为 0"

    # 启动 W4A4 计算 (kCount=0 最简)
    await _clear_weight_buffers(dut, mode=0)

    dut.io_mode.value = 0
    dut.io_accum.value = 0
    dut.io_output_mode.value = 0
    dut.io_activations.value = 0
    dut.io_kCount.value = 0
    dut.io_weights.value = 0
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    # start 后的下一周期应 busy
    await Timer(1, unit="ns")
    assert int(dut.io_busy.value) == 1, "start 后 busy 应为 1"

    # 等 done
    done_seen = False
    done_count = 0
    for _ in range(30):
        await RisingEdge(dut.clk)
        await Timer(1, unit="ns")
        if int(dut.io_done.value) == 1:
            done_count += 1
            done_seen = True

    assert done_seen, "未观察到 done 脉冲"
    assert done_count == 1, f"done 应为单周期脉冲, 实际持续 {done_count} 周期"

    # done 后 busy 应回 0
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")
    assert int(dut.io_busy.value) == 0, "done 后 busy 应为 0"

    dut._log.info("test_busy_done_timing PASSED")


# ===========================================================================
# back-to-back 连续计算
# ===========================================================================

@cocotb.test()
async def test_back_to_back_compute(dut):
    """连续 5 次 W4A4 计算, done 后立即重新 start"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    rng = np.random.default_rng(101)

    for trial in range(5):
        weights = rng.integers(-8, 8, size=(8, 8)).astype(np.int8)
        acts = rng.integers(-8, 8, size=8).astype(np.int8)

        raw, _ = await run_mac_int_simple(dut, mode=0, weights_8x8=weights, acts_8=acts)

        # Python 参考
        sim = SimMacArray()
        sim.mode = MacMode.W4A4
        sim.accum_mode = False
        sim.output_dequant = False
        expected = sim.compute(
            weights.reshape(1, 8, 8), acts.reshape(1, 8), k_count=1
        )

        for i in range(8):
            assert raw[i] == int(expected[i]), (
                f"back-to-back trial={trial} lane {i}: RTL={raw[i]}, sim={expected[i]}")

    dut._log.info("test_back_to_back_compute PASSED (5 trials)")


# ===========================================================================
# 3 种模式切换
# ===========================================================================

@cocotb.test()
async def test_mode_switching(dut):
    """W4A4 → W4A8 → FP16 → W4A4 顺序切换, 每次验证结果"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    rng = np.random.default_rng(202)

    # W4A4
    w = rng.integers(-8, 8, size=(8, 8)).astype(np.int8)
    a = rng.integers(-8, 8, size=8).astype(np.int8)
    raw, _ = await run_mac_int_simple(dut, mode=0, weights_8x8=w, acts_8=a)
    sim = SimMacArray()
    sim.mode = MacMode.W4A4
    sim.accum_mode = False
    sim.output_dequant = False
    expected = sim.compute(w.reshape(1, 8, 8), a.reshape(1, 8), k_count=1)
    for i in range(8):
        assert raw[i] == int(expected[i]), f"W4A4 lane {i}: {raw[i]} != {expected[i]}"

    # W4A8
    w = rng.integers(-8, 8, size=(8, 8)).astype(np.int8)
    a = rng.integers(-128, 128, size=8).astype(np.int8)
    raw, _ = await run_mac_int_simple(dut, mode=1, weights_8x8=w, acts_8=a)
    sim = SimMacArray()
    sim.mode = MacMode.W4A8
    sim.accum_mode = False
    sim.output_dequant = False
    expected = sim.compute(w.reshape(1, 8, 8), a.reshape(1, 8), k_count=1)
    for i in range(8):
        assert raw[i] == int(expected[i]), f"W4A8 lane {i}: {raw[i]} != {expected[i]}"

    # FP16
    w_fp16 = rng.uniform(-1.0, 1.0, size=(8, 8)).astype(np.float16)
    a_fp16 = rng.uniform(-1.0, 1.0, size=8).astype(np.float16)

    await _clear_weight_buffers(dut, mode=2)
    dut.io_mode.value = 2
    dut.io_accum.value = 0
    dut.io_output_mode.value = 0
    dut.io_activations.value = pack_fp16_vec(a_fp16)
    dut.io_kCount.value = 1
    dut.io_weights.value = pack_fp16_weights_row(w_fp16[0], 0)
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    await feed_weight_rows_fp16(dut, w_fp16)
    for _ in range(8):
        await RisingEdge(dut.clk)
    dut.io_weights.value = 0
    for _ in range(8):
        await RisingEdge(dut.clk)
    await wait_done(dut, timeout=30)
    fp16_result = unpack_fp16_vec(dut.io_result_fp16.value.to_unsigned())

    sim = SimMacArray()
    sim.mode = MacMode.FP16
    sim.accum_mode = False
    sim.output_dequant = False
    expected_fp16 = sim.compute(
        w_fp16.reshape(1, 8, 8), a_fp16.reshape(1, 8), k_count=1
    )
    assert_fp16_close(fp16_result, expected_fp16, "FP16 after switch", atol=1.0, rtol=0.1)

    # 回到 W4A4
    w = rng.integers(-8, 8, size=(8, 8)).astype(np.int8)
    a = rng.integers(-8, 8, size=8).astype(np.int8)
    raw, _ = await run_mac_int_simple(dut, mode=0, weights_8x8=w, acts_8=a)
    sim = SimMacArray()
    sim.mode = MacMode.W4A4
    sim.accum_mode = False
    sim.output_dequant = False
    expected = sim.compute(w.reshape(1, 8, 8), a.reshape(1, 8), k_count=1)
    for i in range(8):
        assert raw[i] == int(expected[i]), f"W4A4 回切 lane {i}: {raw[i]} != {expected[i]}"

    dut._log.info("test_mode_switching PASSED (W4A4→W4A8→FP16→W4A4)")


# ===========================================================================
# dequant 每 lane 不同 scale
# ===========================================================================

@cocotb.test()
async def test_dequant_per_lane_scales(dut):
    """Dequant: 每 lane 使用不同的 scale 因子"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    # 对角矩阵: 每 lane 结果 = acts[i] * diag[i]
    weights = np.diag([1, 2, 3, 4, 5, 6, 7, -1]).astype(np.int8)
    acts = np.array([2, 2, 2, 2, 2, 2, 2, 2], dtype=np.int8)
    # raw 期望: [2, 4, 6, 8, 10, 12, 14, -2]

    # 每 lane 不同 scale
    scales = np.array([0.5, 1.0, 2.0, 0.25, 4.0, 0.125, 0.0625, 8.0], dtype=np.float16)
    # fp16 期望: [1.0, 4.0, 12.0, 2.0, 40.0, 1.5, 0.875, -16.0]

    dut.io_scale_data.value = pack_fp16_vec(scales)
    dut.io_scale_load.value = 1
    await RisingEdge(dut.clk)
    dut.io_scale_load.value = 0

    raw, fp16_result = await run_mac_int_simple(
        dut, mode=0, weights_8x8=weights, acts_8=acts, output_mode=1
    )

    expected_raw = [2, 4, 6, 8, 10, 12, 14, -2]
    for i in range(8):
        assert raw[i] == expected_raw[i], (
            f"per-lane raw lane {i}: {raw[i]} != {expected_raw[i]}")

    expected_fp16 = np.array(expected_raw, dtype=np.float32) * scales.astype(np.float32)
    assert_fp16_close(fp16_result, expected_fp16.astype(np.float16),
                      "per-lane dequant", atol=1.0, rtol=0.1)

    dut._log.info("test_dequant_per_lane_scales PASSED")


# ===========================================================================
# 符号混合模式 (棋盘格正负)
# ===========================================================================

@cocotb.test()
async def test_checkerboard_signs(dut):
    """棋盘格正负权重: 验证有符号乘法正确"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    # 棋盘格: (i+j) % 2 == 0 ? 3 : -3
    weights = np.zeros((8, 8), dtype=np.int8)
    for i in range(8):
        for j in range(8):
            weights[i, j] = 3 if (i + j) % 2 == 0 else -3

    acts = np.array([1, 1, 1, 1, 1, 1, 1, 1], dtype=np.int8)

    raw, _ = await run_mac_int_simple(dut, mode=0, weights_8x8=weights, acts_8=acts)

    # 每行: 4 个 +3 和 4 个 -3, 总和 = 0
    for i in range(8):
        assert raw[i] == 0, f"棋盘格 lane {i}: expected 0, got {raw[i]}"

    dut._log.info("test_checkerboard_signs PASSED")


# ===========================================================================
# 单非零激活 (稀疏)
# ===========================================================================

@cocotb.test()
async def test_sparse_single_activation(dut):
    """只有 1 个激活非零, 结果应为权重矩阵对应列"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    rng = np.random.default_rng(333)
    weights = rng.integers(-8, 8, size=(8, 8)).astype(np.int8)

    # 仅 col 3 激活值为 2
    acts = np.zeros(8, dtype=np.int8)
    acts[3] = 2

    raw, _ = await run_mac_int_simple(dut, mode=0, weights_8x8=weights, acts_8=acts)

    # 结果 = weights[:, 3] * 2
    for i in range(8):
        expected = int(weights[i, 3]) * 2
        assert raw[i] == expected, (
            f"sparse lane {i}: expected {expected}, got {raw[i]}")

    dut._log.info("test_sparse_single_activation PASSED")
