"""ReduceUnit RTL cocotb 验证测试

RTL 端口 (来自 ReduceUnit.v, SpinalHDL 生成, 纯组合逻辑):
  输入:
    io_start      [0]      脉冲触发
    io_op         [2:0]    0=SUM,1=MAX,2=MIN,3=ARGMAX,4=ARGMIN,5=PREFIX_SUM
    io_length     [3:0]    有效元素数 1~8
    io_in_data    [127:0]  8×FP16 小端排列
  输出:
    io_done       [0]      完成信号 (纯组合=直通 start)
    io_result     [31:0]   [15:0]=value, [31:16]=index
    io_prefix_out [127:0]  PREFIX_SUM 输出

注意:
  - 所有操作均使用 Fp16Ops.fp16_add（完整 FP16 加法），与 Python 参考验证
  - MAX/MIN/ARGMAX/ARGMIN 使用 FP16 比较逻辑
  - SUM/PREFIX_SUM 使用 FP16 树形归约加法
"""
import os
import sys
import struct
import numpy as np
import cocotb
from cocotb.triggers import Timer

# 将项目根目录加入路径
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.reduce import reduce_execute, ReduceOp


# ---------------------------------------------------------------------------
# 工具函数
# ---------------------------------------------------------------------------

def fp16_to_bits(f) -> int:
    """float → FP16 bit pattern (uint16)"""
    return struct.unpack('H', struct.pack('e', float(f)))[0]


def bits_to_fp16(b: int) -> float:
    """FP16 bit pattern → float"""
    return struct.unpack('e', struct.pack('H', b & 0xFFFF))[0]


def array_to_int128(arr) -> int:
    """8个 float16 数组 → 128-bit 整数（小端）"""
    data = np.asarray(arr, dtype=np.float16)
    # 补齐到8个元素
    if len(data) < 8:
        data = np.concatenate([data, np.zeros(8 - len(data), dtype=np.float16)])
    return int.from_bytes(data[:8].tobytes(), 'little')


def int128_to_array(val: int) -> np.ndarray:
    """128-bit 整数 → 8个 float16 数组（小端）"""
    raw = val.to_bytes(16, 'little')
    return np.frombuffer(raw, dtype=np.float16).copy()


def set_inputs(dut, op: int, length, data):
    """设置 DUT 输入"""
    dut.io_start.value   = 1
    dut.io_op.value      = int(op)
    dut.io_length.value  = int(length)  # 确保是 Python int，避免 numpy.int64 类型错误
    dut.io_in_data.value = array_to_int128(data)


def get_result(dut):
    """读取 result 输出，返回 (value_bits, index)"""
    raw = dut.io_result.value.to_unsigned()
    value_bits = raw & 0xFFFF
    index      = (raw >> 16) & 0xFFFF
    return value_bits, index


def get_prefix_out(dut) -> np.ndarray:
    """读取 prefix_out 输出为 8个 float16 数组"""
    raw = dut.io_prefix_out.value.to_unsigned()
    return int128_to_array(raw)


# ---------------------------------------------------------------------------
# 测试用例
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_max_basic(dut):
    """8个正数，验证 MAX 返回最大值"""
    data = np.array([1.0, 5.0, 3.0, 7.0, 2.0, 6.0, 4.0, 8.0], dtype=np.float16)

    set_inputs(dut, op=ReduceOp.MAX, length=8, data=data)
    await Timer(1, unit="ns")

    value_bits, _ = get_result(dut)
    got_val = bits_to_fp16(value_bits)

    expected = float(np.max(data))
    assert abs(got_val - expected) < 1e-3, (
        f"MAX 失败: got={got_val}, expected={expected}, bits=0x{value_bits:04X}"
    )
    assert dut.io_done.value == 1, "done 应为 1"
    dut._log.info(f"test_max_basic PASSED: max={got_val}")


@cocotb.test()
async def test_min_basic(dut):
    """含负值，验证 MIN 返回最小值"""
    data = np.array([-1.0, 2.0, -3.5, 4.0, 0.5, -2.0, 1.5, 3.0], dtype=np.float16)

    set_inputs(dut, op=ReduceOp.MIN, length=8, data=data)
    await Timer(1, unit="ns")

    value_bits, _ = get_result(dut)
    got_val = bits_to_fp16(value_bits)

    expected = float(np.min(data))
    assert abs(got_val - expected) < 1e-3, (
        f"MIN 失败: got={got_val}, expected={expected}"
    )
    dut._log.info(f"test_min_basic PASSED: min={got_val}")


@cocotb.test()
async def test_argmax(dut):
    """验证 ARGMAX 返回正确的值和索引"""
    data = np.array([1.0, 2.0, 9.0, 4.0, 5.0, 3.0, 7.0, 6.0], dtype=np.float16)
    # 最大值 9.0 在索引 2

    set_inputs(dut, op=ReduceOp.ARGMAX, length=8, data=data)
    await Timer(1, unit="ns")

    value_bits, got_idx = get_result(dut)
    got_val = bits_to_fp16(value_bits)

    expected_idx = int(np.argmax(data))
    expected_val = float(data[expected_idx])

    assert got_idx == expected_idx, (
        f"ARGMAX 索引错误: got={got_idx}, expected={expected_idx}"
    )
    assert abs(got_val - expected_val) < 1e-3, (
        f"ARGMAX 值错误: got={got_val}, expected={expected_val}"
    )
    dut._log.info(f"test_argmax PASSED: idx={got_idx}, val={got_val}")


@cocotb.test()
async def test_argmin(dut):
    """验证 ARGMIN 返回正确的值和索引"""
    data = np.array([3.0, -5.0, 2.0, -1.0, 0.0, 4.0, -2.0, 1.0], dtype=np.float16)
    # 最小值 -5.0 在索引 1

    set_inputs(dut, op=ReduceOp.ARGMIN, length=8, data=data)
    await Timer(1, unit="ns")

    value_bits, got_idx = get_result(dut)
    got_val = bits_to_fp16(value_bits)

    expected_idx = int(np.argmin(data))
    expected_val = float(data[expected_idx])

    assert got_idx == expected_idx, (
        f"ARGMIN 索引错误: got={got_idx}, expected={expected_idx}"
    )
    assert abs(got_val - expected_val) < 1e-3, (
        f"ARGMIN 值错误: got={got_val}, expected={expected_val}"
    )
    dut._log.info(f"test_argmin PASSED: idx={got_idx}, val={got_val}")


@cocotb.test()
async def test_max_partial_length(dut):
    """测试 length < 8，只取前 N 个元素"""
    # 前4个元素中最大值是 4.0，但索引5处有更大值 10.0 (无效)
    data = np.array([1.0, 4.0, 2.0, 3.0, 10.0, 9.0, 8.0, 7.0], dtype=np.float16)

    set_inputs(dut, op=ReduceOp.MAX, length=4, data=data)
    await Timer(1, unit="ns")

    value_bits, _ = get_result(dut)
    got_val = bits_to_fp16(value_bits)

    expected = float(np.max(data[:4]))
    assert abs(got_val - expected) < 1e-3, (
        f"MAX(length=4) 失败: got={got_val}, expected={expected}"
    )
    dut._log.info(f"test_max_partial_length PASSED: max(first 4)={got_val}")


@cocotb.test()
async def test_argmax_partial_length(dut):
    """length=4 时 ARGMAX 只在前4个元素中找"""
    data = np.array([1.0, 4.0, 2.0, 3.0, 10.0, 9.0, 8.0, 7.0], dtype=np.float16)
    # 前4中最大是 data[1]=4.0

    set_inputs(dut, op=ReduceOp.ARGMAX, length=4, data=data)
    await Timer(1, unit="ns")

    value_bits, got_idx = get_result(dut)
    got_val = bits_to_fp16(value_bits)

    expected_idx = int(np.argmax(data[:4]))
    expected_val = float(data[expected_idx])

    assert got_idx == expected_idx, (
        f"ARGMAX(length=4) 索引错误: got={got_idx}, expected={expected_idx}"
    )
    assert abs(got_val - expected_val) < 1e-3, (
        f"ARGMAX(length=4) 值错误: got={got_val}, expected={expected_val}"
    )
    dut._log.info(f"test_argmax_partial_length PASSED: idx={got_idx}, val={got_val}")


@cocotb.test()
async def test_min_all_negative(dut):
    """全负数 MIN 测试"""
    data = np.array([-1.0, -5.0, -2.0, -8.0, -3.0, -4.0, -6.0, -7.0], dtype=np.float16)

    set_inputs(dut, op=ReduceOp.MIN, length=8, data=data)
    await Timer(1, unit="ns")

    value_bits, _ = get_result(dut)
    got_val = bits_to_fp16(value_bits)

    expected = float(np.min(data))
    assert abs(got_val - expected) < 1e-3, (
        f"MIN(全负数) 失败: got={got_val}, expected={expected}"
    )
    dut._log.info(f"test_min_all_negative PASSED: min={got_val}")


@cocotb.test()
async def test_max_all_negative(dut):
    """全负数 MAX 测试"""
    data = np.array([-1.0, -5.0, -2.0, -8.0, -3.0, -4.0, -6.0, -7.0], dtype=np.float16)

    set_inputs(dut, op=ReduceOp.MAX, length=8, data=data)
    await Timer(1, unit="ns")

    value_bits, _ = get_result(dut)
    got_val = bits_to_fp16(value_bits)

    expected = float(np.max(data))
    assert abs(got_val - expected) < 1e-3, (
        f"MAX(全负数) 失败: got={got_val}, expected={expected}"
    )
    dut._log.info(f"test_max_all_negative PASSED: max={got_val}")


@cocotb.test()
async def test_prefix_sum_structure(dut):
    """PREFIX_SUM: 验证输出长度和非零性（不验证FP16精确值）"""
    data = np.array([1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0], dtype=np.float16)

    set_inputs(dut, op=ReduceOp.PREFIX_SUM, length=8, data=data)
    await Timer(1, unit="ns")

    prefix = get_prefix_out(dut)
    # 验证输出是128-bit（8个元素）
    assert len(prefix) == 8, f"prefix_out 应有 8 个元素，got {len(prefix)}"
    # 验证 prefix[0] 等于 elem[0] (1.0)
    expected_p0_bits = fp16_to_bits(1.0)
    actual_p0_bits   = int(np.frombuffer(np.float16(prefix[0]).tobytes(), dtype=np.uint16)[0])
    assert actual_p0_bits == expected_p0_bits, (
        f"prefix[0] 应等于 elem[0]=1.0, got={prefix[0]}"
    )
    dut._log.info(f"test_prefix_sum_structure PASSED: prefix={prefix}")


@cocotb.test()
async def test_vs_python_sim(dut):
    """随机数据对比 sim.reduce.reduce_execute Python 参考实现（仅 MAX/MIN/ARGMAX/ARGMIN）"""
    rng = np.random.default_rng(12345)

    for trial in range(30):
        # 随机 length 1~8
        length = rng.integers(1, 9)
        # 随机 float16 值，避免 NaN/Inf，范围 [-100, 100]
        raw_vals = rng.uniform(-100.0, 100.0, size=8).astype(np.float16)
        data_full = raw_vals.copy()
        data_used = data_full[:length]

        for op in [ReduceOp.SUM, ReduceOp.MAX, ReduceOp.MIN, ReduceOp.ARGMAX, ReduceOp.ARGMIN, ReduceOp.PREFIX_SUM]:
            set_inputs(dut, op=int(op), length=length, data=data_full)
            await Timer(1, unit="ns")

            value_bits, got_idx = get_result(dut)
            got_val = bits_to_fp16(value_bits)

            # Python 参考
            ref = reduce_execute(int(op), data_used)

            if op == ReduceOp.SUM:
                ref_val = float(ref[0])
                # 树形归约 vs numpy 线性归约因加法顺序不同，可能有多个 ULP 差异
                if not (np.isnan(got_val) and np.isnan(ref_val)):
                    err = abs(got_val - ref_val)
                    tol = max(abs(float(ref_val)) * 1e-2, 0.1)
                    assert err <= tol, (
                        f"trial={trial} op=SUM length={length}: "
                        f"RTL={got_val} ref={ref_val} err={err}\ndata={data_used}"
                    )
                continue

            if op == ReduceOp.PREFIX_SUM:
                prefix = get_prefix_out(dut)
                ref_prefix = ref[0]
                for j in range(length):
                    err = abs(float(prefix[j]) - float(ref_prefix[j]))
                    tol = max(abs(float(ref_prefix[j])) * 1e-2, 0.1)
                    assert err <= tol, (
                        f"trial={trial} op=PREFIX_SUM length={length} idx={j}: "
                        f"RTL={prefix[j]} ref={ref_prefix[j]}\ndata={data_used}"
                    )
                continue

            if op in (ReduceOp.MAX, ReduceOp.MIN):
                ref_val = float(ref[0])
                assert abs(got_val - ref_val) < 0.1 or (
                    np.isnan(got_val) and np.isnan(ref_val)
                ), (
                    f"trial={trial} op={op.name} length={length}: "
                    f"RTL={got_val:.4f} ref={ref_val:.4f}\ndata={data_used}"
                )
            elif op in (ReduceOp.ARGMAX, ReduceOp.ARGMIN):
                ref_idx, ref_val = ref
                # 验证索引
                assert got_idx == ref_idx, (
                    f"trial={trial} op={op.name} length={length}: "
                    f"RTL idx={got_idx} ref idx={ref_idx}\ndata={data_used}"
                )
                # 验证值
                assert abs(got_val - float(ref_val)) < 0.1, (
                    f"trial={trial} op={op.name} length={length}: "
                    f"RTL val={got_val:.4f} ref val={float(ref_val):.4f}\ndata={data_used}"
                )

    dut._log.info("test_vs_python_sim PASSED (30 random trials × 4 ops)")
