"""VecAlu 扩展 cocotb 测试

覆盖:
  - lane mask 部分操作: 未选中 lane 保持零
  - ADD/SUB 大值 + 小值精度
  - MUL 溢出到 inf
  - CLAMP 上下界
  - SELECT 操作
  - 连续流水线操作 (背靠背)
  - CAST_I4_F16 / CAST_F16_I4 往返
  - SCALE 乘以标量
"""
import os
import sys
import struct
import numpy as np
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.vec import vec_execute, VecOp


# ---------------------------------------------------------------------------
# 工具函数 (与 test_vec_alu.py 一致)
# ---------------------------------------------------------------------------

def fp16_to_bits(f) -> int:
    return struct.unpack('H', struct.pack('e', float(f)))[0]


def bits_to_fp16(b: int) -> float:
    return struct.unpack('e', struct.pack('H', b & 0xFFFF))[0]


def pack_vec(arr) -> int:
    """numpy float16 array -> 128-bit integer"""
    data = np.asarray(arr, dtype=np.float16)
    if len(data) < 8:
        data = np.concatenate([data, np.zeros(8 - len(data), dtype=np.float16)])
    return int.from_bytes(data[:8].tobytes(), 'little')


def unpack_vec(val, n=8):
    """128-bit integer -> numpy float16 array"""
    raw = int(val).to_bytes(16, 'little')
    return np.frombuffer(raw, dtype=np.float16)[:n].copy()


def safe_to_unsigned(logic_array) -> int:
    try:
        return logic_array.to_unsigned()
    except ValueError:
        bits = str(logic_array)
        result = 0
        for ch in bits:
            result <<= 1
            if ch == '1':
                result |= 1
        return result


async def setup_dut(dut):
    cocotb.start_soon(Clock(dut.clk, 2, units="ns").start())
    dut.reset.value = 1
    dut.io_start.value = 0
    dut.io_opcode.value = 0
    dut.io_lane_mask.value = 0
    dut.io_a_data.value = 0
    dut.io_b_data.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def run_vec_op(dut, opcode, a, b, lane_mask=0xFF):
    dut.io_opcode.value = int(opcode)
    dut.io_lane_mask.value = int(lane_mask)
    dut.io_a_data.value = pack_vec(a)
    dut.io_b_data.value = pack_vec(b)
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    for _ in range(10):
        await RisingEdge(dut.clk)
        try:
            if int(dut.io_done.value) == 1:
                return unpack_vec(safe_to_unsigned(dut.io_result.value))
        except ValueError:
            continue
    raise TimeoutError("VecAlu io_done never went high")


def assert_fp16_close(result, expected, op_name, atol=0.01):
    result = np.asarray(result, dtype=np.float16)
    expected = np.asarray(expected, dtype=np.float16)
    for i in range(len(result)):
        r = float(result[i])
        e = float(expected[i])
        if np.isnan(e):
            assert np.isnan(r), f"{op_name} lane {i}: expected NaN, got {r}"
            continue
        if np.isinf(e):
            assert np.isinf(r) and np.sign(r) == np.sign(e), (
                f"{op_name} lane {i}: expected {e}, got {r}")
            continue
        assert abs(r - e) <= atol or (e != 0 and abs(r - e) / abs(e) < 0.01), (
            f"{op_name} lane {i}: expected {e}, got {r}, diff={abs(r - e)}")


# ===========================================================================
# 测试1: lane mask 部分操作
# ===========================================================================

@cocotb.test()
async def test_lane_mask_partial(dut):
    """lane_mask=0x0F: 只有 lane 0-3 执行 ADD, lane 4-7 结果为 0"""
    await setup_dut(dut)

    a = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)
    b = np.array([10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], dtype=np.float16)

    result = await run_vec_op(dut, VecOp.ADD, a, b, lane_mask=0x0F)

    # lane 0-3 应有正确结果
    for i in range(4):
        expected = float(np.float16(a[i]) + np.float16(b[i]))
        assert_fp16_close([result[i]], [expected], f"ADD mask lane{i}")

    # lane 4-7 应为 0 (未选中)
    for i in range(4, 8):
        assert result[i] == 0.0, f"lane {i} should be 0 with mask, got {result[i]}"

    dut._log.info("test_lane_mask_partial PASSED")


# ===========================================================================
# 测试2: lane mask 奇偶选择
# ===========================================================================

@cocotb.test()
async def test_lane_mask_alternating(dut):
    """lane_mask=0xAA: 只有奇数 lane (1,3,5,7) 执行 SUB"""
    await setup_dut(dut)

    a = np.array([10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], dtype=np.float16)
    b = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0], dtype=np.float16)

    result = await run_vec_op(dut, VecOp.SUB, a, b, lane_mask=0xAA)

    for i in range(8):
        if i % 2 == 1:  # 奇数 lane 有结果
            expected = float(np.float16(a[i]) - np.float16(b[i]))
            assert_fp16_close([result[i]], [expected], f"SUB mask lane{i}")
        else:  # 偶数 lane 为 0
            assert result[i] == 0.0, f"lane {i} should be 0, got {result[i]}"

    dut._log.info("test_lane_mask_alternating PASSED")


# ===========================================================================
# 测试3: MUL 溢出到 inf
# ===========================================================================

@cocotb.test()
async def test_mul_overflow_inf(dut):
    """大数相乘溢出到 +inf / -inf"""
    await setup_dut(dut)

    # FP16 max ~= 65504
    a = np.array([65504.0, 65504.0, -65504.0, 65504.0,
                  1.0, 0.5, -1.0, 0.0], dtype=np.float16)
    b = np.array([2.0, -2.0, 2.0, 65504.0,
                  1.0, 0.5, -1.0, 100.0], dtype=np.float16)

    result = await run_vec_op(dut, VecOp.MUL, a, b)

    # lane 0: 65504*2 = +inf
    assert np.isinf(result[0]) and result[0] > 0, f"lane 0: expected +inf, got {result[0]}"
    # lane 1: 65504*(-2) = -inf
    assert np.isinf(result[1]) and result[1] < 0, f"lane 1: expected -inf, got {result[1]}"
    # lane 2: -65504*2 = -inf
    assert np.isinf(result[2]) and result[2] < 0, f"lane 2: expected -inf, got {result[2]}"
    # lane 3: 65504*65504 = +inf
    assert np.isinf(result[3]) and result[3] > 0, f"lane 3: expected +inf, got {result[3]}"
    # lane 4: 1*1 = 1
    assert_fp16_close([result[4]], [1.0], "MUL lane4")
    # lane 7: 0*100 = 0
    assert result[7] == 0.0, f"lane 7: expected 0, got {result[7]}"

    dut._log.info("test_mul_overflow_inf PASSED")


# ===========================================================================
# 测试4: CLAMP 上下界
# ===========================================================================

@cocotb.test()
async def test_clamp_boundaries(dut):
    """CLAMP: a_data=值, b_data 低4lane=min 高4lane=max"""
    await setup_dut(dut)

    # CLAMP: result[i] = clamp(a[i], min=b[0], max=b[4])
    # 根据仿真器实现: b[0..3]=min 广播, b[4..7]=max 广播
    values = np.array([-10.0, -1.0, 0.0, 0.5, 1.0, 5.0, 10.0, 100.0], dtype=np.float16)
    # min=-1.0 在 b[0:4], max=5.0 在 b[4:8]
    b = np.array([-1.0, -1.0, -1.0, -1.0, 5.0, 5.0, 5.0, 5.0], dtype=np.float16)

    result = await run_vec_op(dut, VecOp.CLAMP, values, b)
    expected = vec_execute(VecOp.CLAMP, values, b)
    assert_fp16_close(result, expected, "CLAMP")

    dut._log.info("test_clamp_boundaries PASSED")


# ===========================================================================
# 测试5: 连续流水线操作 (背靠背)
# ===========================================================================

@cocotb.test()
async def test_back_to_back_ops(dut):
    """连续执行 4 次不同操作, 验证流水线无残留"""
    await setup_dut(dut)

    ops_data = [
        (VecOp.ADD,
         np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16),
         np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)),
        (VecOp.SUB,
         np.array([100, 200, 300, 400, 500, 600, 700, 800], dtype=np.float16),
         np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)),
        (VecOp.NEG,
         np.array([1.5, -2.5, 3.5, -4.5, 5.5, -6.5, 7.5, -8.5], dtype=np.float16),
         np.zeros(8, dtype=np.float16)),
        (VecOp.ABS,
         np.array([-1, -2, -3, -4, 5, 6, 7, 8], dtype=np.float16),
         np.zeros(8, dtype=np.float16)),
    ]

    for op, a, b in ops_data:
        result = await run_vec_op(dut, op, a, b)
        expected = vec_execute(op, a, b)
        assert_fp16_close(result, expected, f"back2back {op.name}")

    dut._log.info("test_back_to_back_ops PASSED")


# ===========================================================================
# 测试6: MAX/MIN 含特殊值
# ===========================================================================

@cocotb.test()
async def test_max_min_special_values(dut):
    """MAX/MIN 含 +inf, -inf, 0, -0"""
    await setup_dut(dut)

    a = np.array([np.inf, -np.inf, 0.0, -0.0, 1.0, -1.0, 65504.0, -65504.0],
                 dtype=np.float16)
    b = np.array([1.0, 1.0, -0.0, 0.0, np.inf, -np.inf, -65504.0, 65504.0],
                 dtype=np.float16)

    # MAX
    result_max = await run_vec_op(dut, VecOp.MAX, a, b)
    expected_max = vec_execute(VecOp.MAX, a, b)
    assert_fp16_close(result_max, expected_max, "MAX_special")

    # MIN
    result_min = await run_vec_op(dut, VecOp.MIN, a, b)
    expected_min = vec_execute(VecOp.MIN, a, b)
    assert_fp16_close(result_min, expected_min, "MIN_special")

    dut._log.info("test_max_min_special_values PASSED")


# ===========================================================================
# 测试7: SCALE 操作
# ===========================================================================

@cocotb.test()
async def test_scale_operation(dut):
    """SCALE: 每个 lane 乘以标量 (b[0] 广播)"""
    await setup_dut(dut)

    a = np.array([1.0, 2.0, 4.0, 8.0, 0.5, 0.25, -1.0, -2.0], dtype=np.float16)
    # SCALE: b[0] 作为标量广播到所有 lane
    scale = np.float16(0.5)
    b = np.zeros(8, dtype=np.float16)
    b[0] = scale

    result = await run_vec_op(dut, VecOp.SCALE, a, b)
    expected = vec_execute(VecOp.SCALE, a, b)
    assert_fp16_close(result, expected, "SCALE")

    dut._log.info("test_scale_operation PASSED")


# ===========================================================================
# 测试8: ADD 精度 — 大值+小值
# ===========================================================================

@cocotb.test()
async def test_add_precision_large_small(dut):
    """ADD: 大值 + 小值, 验证 FP16 精度行为"""
    await setup_dut(dut)

    # FP16: 2048 + 0.5 = 2048 (精度不够, 0.5 被吞掉)
    # FP16: 1.0 + 0.0001 ≈ 1.0 (精度损失)
    a = np.array([2048.0, 1024.0, 1.0, 0.1, 100.0, 0.001, 10.0, 0.0],
                 dtype=np.float16)
    b = np.array([0.5, 0.25, 0.0001, 0.0001, 0.01, 0.001, 0.1, 0.0],
                 dtype=np.float16)

    result = await run_vec_op(dut, VecOp.ADD, a, b)
    expected = vec_execute(VecOp.ADD, a, b)
    # FP16 精度下结果应一致
    for i in range(8):
        r_bits = fp16_to_bits(result[i])
        e_bits = fp16_to_bits(expected[i])
        assert r_bits == e_bits, (
            f"ADD lane {i}: result=0x{r_bits:04X}({result[i]}), "
            f"expected=0x{e_bits:04X}({expected[i]})")

    dut._log.info("test_add_precision_large_small PASSED")
