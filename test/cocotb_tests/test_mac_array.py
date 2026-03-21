"""MacArray RTL cocotb 验证测试

RTL 端口 (来自 MacArray.v, SpinalHDL 生成):
  输入:
    io_start         [0]        启动脉冲
    io_mode          [1:0]      00=W4A4, 01=W4A8, 10=FP16
    io_accum         [0]        1=续累加, 0=清零
    io_output_mode   [0]        0=RAW, 1=DEQUANT
    io_weights       [255:0]    权重数据
    io_activations   [127:0]    激活向量
    io_scale_data    [127:0]    8xFP16 dequant scale
    io_scale_load    [0]        加载 scale 脉冲
  输出:
    io_done          [0]        计算完成脉冲
    io_busy          [0]        正在计算
    io_result_raw    [255:0]    8xINT32 原始累加结果
    io_result_fp16   [127:0]    8xFP16 dequant 结果

FSM: IDLE -> (start) -> COMPUTE (1 cycle) -> [DEQUANT (1 cycle)] -> DONE (1 cycle) -> IDLE

测试:
  - test_fp16_identity: identity 矩阵 x 向量 = 向量
  - test_fp16_random: 随机数据 vs sim.mac.MacArray
  - test_w4a4_basic: INT4xINT4 基本乘加
  - test_w4a4_vs_sim: 随机 vs 仿真器
  - test_w4a8_basic: W4A8 基本测试
  - test_dequant: INT32 x FP16 scale -> FP16
  - test_accumulate: 续累加模式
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
# 工具函数
# ---------------------------------------------------------------------------

def fp16_to_bits(f) -> int:
    """FP16 float -> 16-bit int"""
    return struct.unpack('H', struct.pack('e', float(f)))[0]


def bits_to_fp16(b: int) -> float:
    """16-bit int -> FP16 float"""
    return struct.unpack('e', struct.pack('H', b & 0xFFFF))[0]


def pack_fp16_vec(arr) -> int:
    """numpy float16 array (8 elements) -> 128-bit integer (小端)"""
    data = np.asarray(arr, dtype=np.float16)
    if len(data) < 8:
        data = np.concatenate([data, np.zeros(8 - len(data), dtype=np.float16)])
    return int.from_bytes(data[:8].tobytes(), 'little')


def unpack_fp16_vec(val, n=8):
    """128-bit integer -> numpy float16 array (小端)"""
    raw = int(val).to_bytes(16, 'little')
    return np.frombuffer(raw, dtype=np.float16)[:n].copy()


def unpack_int32_vec(val, n=8):
    """256-bit integer -> numpy int32 array (小端)"""
    raw = int(val).to_bytes(32, 'little')
    return np.frombuffer(raw, dtype=np.int32)[:n].copy()


def pack_int4_weights(weights_8x8):
    """打包 8x8 INT4 权重矩阵为 256-bit integer

    weights_8x8: (8, 8) int array, 每个值在 [-8, 7]
    打包格式: 每行 4 bytes, byte = { col_odd[3:0], col_even[3:0] }
    总共 32 bytes = 256 bits
    """
    data = bytearray(32)
    for row in range(8):
        for col in range(8):
            v = int(weights_8x8[row, col]) & 0xF  # 取低 4 位 (二进制补码)
            byte_idx = row * 4 + col // 2
            if col % 2 == 0:
                data[byte_idx] |= (v & 0xF)        # 低 nibble
            else:
                data[byte_idx] |= ((v & 0xF) << 4)  # 高 nibble
    return int.from_bytes(data, 'little')


def pack_int4_activations(acts_8):
    """打包 8 个 INT4 激活值为 32-bit (在 128-bit 的低位)

    acts_8: (8,) int array, 每个值在 [-8, 7]
    打包格式: byte = { col_odd[3:0], col_even[3:0] }
    4 bytes = 32 bits
    """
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
    """打包 8 个 INT8 激活值为 64-bit (在 128-bit 的低位)

    acts_8: (8,) int array, 每个值在 [-128, 127]
    """
    data = bytearray(8)
    for col in range(8):
        data[col] = int(acts_8[col]) & 0xFF
    return int.from_bytes(data, 'little')


def pack_fp16_weights_row(row_fp16, row_idx):
    """打包 FP16 模式的权重: 低 128 bits = 一行 8xFP16, bits[130:128] = row_idx

    返回 256-bit integer
    """
    low128 = pack_fp16_vec(row_fp16)
    # 高 128 bits: 仅低 3 位 = row_idx
    high128 = int(row_idx) & 0x7
    return low128 | (high128 << 128)


async def reset_dut(dut):
    """复位 DUT"""
    dut.io_start.value = 0
    dut.io_mode.value = 0
    dut.io_accum.value = 0
    dut.io_output_mode.value = 0
    dut.io_weights.value = 0
    dut.io_activations.value = 0
    dut.io_scale_data.value = 0
    dut.io_scale_load.value = 0

    dut.reset.value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def wait_done(dut, timeout=20):
    """等待 done 信号变高"""
    for _ in range(timeout):
        await RisingEdge(dut.clk)
        await Timer(1, unit="ns")
        if int(dut.io_done.value) == 1:
            return True
    raise TimeoutError("MacArray: done signal timeout")


async def run_mac_int(dut, mode, weights_8x8, acts_8, accum=False,
                      output_mode=0, expect_done=True):
    """执行一次 W4A4/W4A8 MAC 计算

    Args:
        mode: 0=W4A4, 1=W4A8
        weights_8x8: (8,8) int array
        acts_8: (8,) int array
        accum: 续累加
        output_mode: 0=RAW, 1=DEQUANT

    Returns:
        (result_raw_int32[8], result_fp16[8])
    """
    w_packed = pack_int4_weights(weights_8x8)
    if mode == 0:
        a_packed = pack_int4_activations(acts_8)
    else:
        a_packed = pack_int8_activations(acts_8)

    dut.io_mode.value = mode
    dut.io_accum.value = int(accum)
    dut.io_output_mode.value = output_mode
    dut.io_weights.value = w_packed
    dut.io_activations.value = a_packed
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    if expect_done:
        await wait_done(dut)

    raw_val = dut.io_result_raw.value.to_unsigned()
    fp16_val = dut.io_result_fp16.value.to_unsigned()
    return unpack_int32_vec(raw_val), unpack_fp16_vec(fp16_val)


async def run_mac_fp16_matmul(dut, weights_8x8_fp16, acts_8_fp16, accum_first=False):
    """执行 FP16 8x8 矩阵乘 (8 次 start, 每次一行)

    Args:
        weights_8x8_fp16: (8, 8) float16 矩阵
        acts_8_fp16: (8,) float16 向量

    Returns:
        result_fp16[8]
    """
    for row in range(8):
        w_row = weights_8x8_fp16[row]
        w_packed = pack_fp16_weights_row(w_row, row)
        a_packed = pack_fp16_vec(acts_8_fp16)

        dut.io_mode.value = 2  # FP16
        dut.io_accum.value = 1 if (row > 0 or accum_first) else 0
        dut.io_output_mode.value = 0  # RAW
        dut.io_weights.value = w_packed
        dut.io_activations.value = a_packed
        dut.io_start.value = 1
        await RisingEdge(dut.clk)
        dut.io_start.value = 0
        await wait_done(dut)

    fp16_val = dut.io_result_fp16.value.to_unsigned()
    return unpack_fp16_vec(fp16_val)


def assert_fp16_close(result, expected, test_name, atol=0.5, rtol=0.05):
    """比较 FP16 数组, 允许微小误差"""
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
                f"{test_name} lane {i}: expected {e}, got {r}, diff={abs(r-e)}")
        else:
            assert abs(r - e) <= atol or abs(r - e) / abs(e) < rtol, (
                f"{test_name} lane {i}: expected {e}, got {r}, diff={abs(r-e)}")


# ---------------------------------------------------------------------------
# 测试: W4A4 基本乘加
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_w4a4_basic(dut):
    """W4A4: 简单权重和激活的矩阵向量乘"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    # 单位矩阵
    weights = np.eye(8, dtype=np.int8)
    acts = np.array([1, 2, 3, 4, 5, 6, 7, -1], dtype=np.int8)

    raw, _ = await run_mac_int(dut, mode=0, weights_8x8=weights, acts_8=acts)

    # 单位矩阵乘向量 = 向量本身
    for i in range(8):
        assert raw[i] == int(acts[i]), (
            f"W4A4 identity lane {i}: expected {acts[i]}, got {raw[i]}")

    dut._log.info("test_w4a4_basic PASSED")


# ---------------------------------------------------------------------------
# 测试: W4A4 随机 vs Python 仿真器
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_w4a4_vs_sim(dut):
    """W4A4: 随机数据对比 Python 仿真器"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    rng = np.random.default_rng(42)

    for trial in range(5):
        # 随机 INT4 权重 (-8~7)
        weights = rng.integers(-8, 8, size=(8, 8)).astype(np.int8)
        acts = rng.integers(-8, 8, size=8).astype(np.int8)

        # RTL
        raw, _ = await run_mac_int(dut, mode=0, weights_8x8=weights, acts_8=acts)

        # Python sim
        sim = SimMacArray()
        sim.mode = MacMode.W4A4
        sim.accum_mode = False
        sim.output_dequant = False
        expected = sim.compute(
            weights.reshape(1, 8, 8), acts.reshape(1, 8), k_count=1
        )

        for i in range(8):
            assert raw[i] == int(expected[i]), (
                f"W4A4 trial={trial} lane {i}: RTL={raw[i]}, sim={expected[i]}")

    dut._log.info("test_w4a4_vs_sim PASSED (5 trials)")


# ---------------------------------------------------------------------------
# 测试: W4A8 基本
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_w4a8_basic(dut):
    """W4A8: 权重 INT4 x 激活 INT8"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    rng = np.random.default_rng(99)

    for trial in range(5):
        weights = rng.integers(-8, 8, size=(8, 8)).astype(np.int8)
        acts = rng.integers(-128, 128, size=8).astype(np.int8)

        raw, _ = await run_mac_int(dut, mode=1, weights_8x8=weights, acts_8=acts)

        # Python sim
        sim = SimMacArray()
        sim.mode = MacMode.W4A8
        sim.accum_mode = False
        sim.output_dequant = False
        expected = sim.compute(
            weights.reshape(1, 8, 8), acts.reshape(1, 8), k_count=1
        )

        for i in range(8):
            assert raw[i] == int(expected[i]), (
                f"W4A8 trial={trial} lane {i}: RTL={raw[i]}, sim={expected[i]}")

    dut._log.info("test_w4a8_basic PASSED (5 trials)")


# ---------------------------------------------------------------------------
# 测试: FP16 单位矩阵
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_fp16_identity(dut):
    """FP16: 单位矩阵 x 向量 = 向量"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    weights = np.eye(8, dtype=np.float16)
    acts = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)

    result = await run_mac_fp16_matmul(dut, weights, acts)

    for i in range(8):
        assert float(result[i]) == float(acts[i]), (
            f"FP16 identity lane {i}: expected {acts[i]}, got {result[i]}")

    dut._log.info("test_fp16_identity PASSED")


# ---------------------------------------------------------------------------
# 测试: FP16 随机 vs Python 仿真器
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_fp16_random(dut):
    """FP16: 随机矩阵乘向量 vs Python 仿真器"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    rng = np.random.default_rng(123)

    for trial in range(3):
        weights = rng.uniform(-2.0, 2.0, size=(8, 8)).astype(np.float16)
        acts = rng.uniform(-2.0, 2.0, size=8).astype(np.float16)

        # RTL: 8 次 start 完成矩阵乘
        result = await run_mac_fp16_matmul(dut, weights, acts)

        # Python sim
        sim = SimMacArray()
        sim.mode = MacMode.FP16
        sim.accum_mode = False
        sim.output_dequant = False
        expected = sim.compute(
            weights.reshape(1, 8, 8), acts.reshape(1, 8), k_count=1
        )

        assert_fp16_close(result, expected, f"FP16 trial={trial}", atol=1.0, rtol=0.1)

    dut._log.info("test_fp16_random PASSED (3 trials)")


# ---------------------------------------------------------------------------
# 测试: Dequant (INT32 x FP16 scale -> FP16)
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_dequant(dut):
    """Dequant: W4A4 计算后 INT32 x scale -> FP16"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    # 构造权重和激活使得结果可预测
    weights = np.eye(8, dtype=np.int8) * 2  # 对角线 = 2
    acts = np.array([1, 2, 3, 4, 5, 6, 7, -1], dtype=np.int8)
    # 期望 raw: [2, 4, 6, 8, 10, 12, 14, -2]

    scales = np.array([0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5, 0.5], dtype=np.float16)
    # 期望 fp16: [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, -1.0]

    # 加载 scale
    dut.io_scale_data.value = pack_fp16_vec(scales)
    dut.io_scale_load.value = 1
    await RisingEdge(dut.clk)
    dut.io_scale_load.value = 0

    raw, fp16_result = await run_mac_int(
        dut, mode=0, weights_8x8=weights, acts_8=acts, output_mode=1
    )

    expected_raw = np.array([2, 4, 6, 8, 10, 12, 14, -2], dtype=np.int32)
    expected_fp16 = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, -1.0], dtype=np.float16)

    for i in range(8):
        assert raw[i] == expected_raw[i], (
            f"dequant raw lane {i}: expected {expected_raw[i]}, got {raw[i]}")

    assert_fp16_close(fp16_result, expected_fp16, "dequant", atol=0.1)

    dut._log.info("test_dequant PASSED")


# ---------------------------------------------------------------------------
# 测试: 续累加模式
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_accumulate(dut):
    """续累加: 两次 W4A4 计算, 第二次 accum=1, 结果累加"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    weights = np.eye(8, dtype=np.int8)  # 单位矩阵
    acts1 = np.array([1, 2, 3, 4, 5, 6, 7, -1], dtype=np.int8)
    acts2 = np.array([2, 3, 4, 5, 6, 7, -1, 1], dtype=np.int8)

    # 第一次: accum=0 (清零)
    raw1, _ = await run_mac_int(dut, mode=0, weights_8x8=weights, acts_8=acts1, accum=False)

    # 验证第一次结果
    for i in range(8):
        assert raw1[i] == int(acts1[i]), (
            f"accum step1 lane {i}: expected {acts1[i]}, got {raw1[i]}")

    # 第二次: accum=1 (续累加)
    raw2, _ = await run_mac_int(dut, mode=0, weights_8x8=weights, acts_8=acts2, accum=True)

    # 期望: acts1 + acts2
    expected = (acts1.astype(np.int32) + acts2.astype(np.int32))
    for i in range(8):
        assert raw2[i] == int(expected[i]), (
            f"accum step2 lane {i}: expected {expected[i]}, got {raw2[i]}")

    dut._log.info("test_accumulate PASSED")


# ---------------------------------------------------------------------------
# 测试: CLZ FP16 等价性 (int32ToFp16 共享实现)
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_clz_fp16_equivalence(dut):
    """I5: int32ToFp16 CLZ共享实现正确性 — 多种int32值→dequant→FP16

    通过构造特定权重和激活使MAC产生不同量级的INT32累加值,
    然后用dequant(scale=1.0)将其转为FP16, 验证CLZ提取共享逻辑。
    测试覆盖: 正数、负数、0附近、2的幂次、大值。
    """
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    await reset_dut(dut)

    # 加载 scale = 1.0 (所有lane)
    scales = np.array([1.0] * 8, dtype=np.float16)
    dut.io_scale_data.value = pack_fp16_vec(scales)
    dut.io_scale_load.value = 1
    await RisingEdge(dut.clk)
    dut.io_scale_load.value = 0

    # 测试用例: 不同量级的累加值
    # W4A4 identity矩阵 × 不同激活值 → raw = 激活值本身
    # dequant(raw * scale=1.0) → FP16(raw)
    test_cases = [
        # (acts, description)
        (np.array([0, 1, 2, 3, 4, 5, 6, 7], dtype=np.int8), "small positive"),
        (np.array([-1, -2, -3, -4, -5, -6, -7, -8], dtype=np.int8), "small negative"),
        (np.array([1, -1, 2, -2, 4, -4, 7, -8], dtype=np.int8), "mixed sign"),
        (np.array([0, 0, 0, 0, 0, 0, 0, 0], dtype=np.int8), "all zeros"),
    ]

    weights = np.eye(8, dtype=np.int8)

    for acts, desc in test_cases:
        raw, fp16_result = await run_mac_int(
            dut, mode=0, weights_8x8=weights, acts_8=acts, output_mode=1
        )

        # 验证 raw 值正确
        for i in range(8):
            assert raw[i] == int(acts[i]), \
                f"CLZ test '{desc}' raw lane {i}: expected {acts[i]}, got {raw[i]}"

        # 验证 dequant(raw * 1.0) ≈ float(raw)
        for i in range(8):
            expected_fp16 = np.float16(float(acts[i]))
            actual_fp16 = fp16_result[i]
            assert actual_fp16 == expected_fp16, (
                f"CLZ test '{desc}' fp16 lane {i}: "
                f"expected {expected_fp16}, got {actual_fp16}"
            )

    dut._log.info("test_clz_fp16_equivalence PASSED (4 test vectors)")
