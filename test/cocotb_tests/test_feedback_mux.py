"""FeedbackMux cocotb 验证测试

RTL 端口（来自 FeedbackMux.v）:
  输入: io_config[7:0], io_mac_out[127:0], io_vec_out[127:0],
         io_lut_out[127:0], io_reduce_out[127:0]
  输出: io_mac_in[127:0], io_vec_in[127:0],
         io_lut_in[127:0], io_reduce_in[127:0]

config 编码（每2bit选一个源）:
  [1:0] = MAC_in 源，[3:2] = VEC_in 源，[5:4] = LUT_in 源，[7:6] = Reduce_in 源
  00=MAC_out, 01=VEC_out, 10=LUT_out, 11=Reduce_out
"""
import os
import sys

import cocotb
import numpy as np
from cocotb.triggers import Timer

# 将项目根目录加入路径
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.feedback import FeedbackBus


# ---------------------------------------------------------------------------
# 辅助函数
# ---------------------------------------------------------------------------

def np_to_int128(arr: np.ndarray) -> int:
    """将 8 个 float16 组成的 numpy 数组转换为 128-bit 整数（小端）"""
    data = np.asarray(arr, dtype=np.float16)[:8]
    return int.from_bytes(data.tobytes(), 'little')


def int128_to_np(val: int) -> np.ndarray:
    """将 128-bit 整数转换为 8 个 float16 的 numpy 数组（小端）"""
    raw = val.to_bytes(16, 'little')
    return np.frombuffer(raw, dtype=np.float16).copy()


def set_sources(dut, mac_out, vec_out, lut_out, reduce_out):
    """设置 4 个源输入信号"""
    dut.io_mac_out.value    = np_to_int128(mac_out)
    dut.io_vec_out.value    = np_to_int128(vec_out)
    dut.io_lut_out.value    = np_to_int128(lut_out)
    dut.io_reduce_out.value = np_to_int128(reduce_out)


def read_outputs(dut):
    """读取 4 个目标输出信号，返回 (mac_in, vec_in, lut_in, reduce_in)"""
    mac_in    = int128_to_np(dut.io_mac_in.value.to_unsigned())
    vec_in    = int128_to_np(dut.io_vec_in.value.to_unsigned())
    lut_in    = int128_to_np(dut.io_lut_in.value.to_unsigned())
    reduce_in = int128_to_np(dut.io_reduce_in.value.to_unsigned())
    return mac_in, vec_in, lut_in, reduce_in


# ---------------------------------------------------------------------------
# 测试用例
# ---------------------------------------------------------------------------

@cocotb.test()
async def test_default_passthrough(dut):
    """config=0x00: 所有目标选 source[0]=MAC_out（直通验证）"""
    # 4 个不同的数据源
    mac_data    = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0],    dtype=np.float16)
    vec_data    = np.array([10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], dtype=np.float16)
    lut_data    = np.array([0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8],    dtype=np.float16)
    reduce_data = np.array([100.0, 200.0, 300.0, 400.0, 500.0, 600.0, 700.0, 800.0], dtype=np.float16)

    dut.io_config.value = 0x00  # 全部选 MAC_out (00 00 00 00)
    set_sources(dut, mac_data, vec_data, lut_data, reduce_data)
    await Timer(1, unit="ns")

    mac_in, vec_in, lut_in, reduce_in = read_outputs(dut)

    # config=0x00: 所有目标都选 MAC_out
    assert np.array_equal(mac_in, mac_data),    f"mac_in 不匹配: {mac_in} != {mac_data}"
    assert np.array_equal(vec_in, mac_data),    f"vec_in 不匹配: {vec_in} != {mac_data}"
    assert np.array_equal(lut_in, mac_data),    f"lut_in 不匹配: {lut_in} != {mac_data}"
    assert np.array_equal(reduce_in, mac_data), f"reduce_in 不匹配: {reduce_in} != {mac_data}"

    dut._log.info("test_default_passthrough PASSED")


@cocotb.test()
async def test_cross_route(dut):
    """config=0b11100100: 每个目标选自己对应的源（MAC→MAC, VEC→VEC, LUT→LUT, Reduce→Reduce）

    config 编码:
      [1:0]=00 → MAC_in 选 MAC_out
      [3:2]=01 → VEC_in 选 VEC_out
      [5:4]=10 → LUT_in 选 LUT_out
      [7:6]=11 → Reduce_in 选 Reduce_out
    => 0b11_10_01_00 = 0xE4
    """
    mac_data    = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0],    dtype=np.float16)
    vec_data    = np.array([10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], dtype=np.float16)
    lut_data    = np.array([0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8],    dtype=np.float16)
    reduce_data = np.array([100.0, 200.0, 300.0, 400.0, 500.0, 600.0, 700.0, 800.0], dtype=np.float16)

    # 0b11100100 = 0xE4
    dut.io_config.value = 0b11100100
    set_sources(dut, mac_data, vec_data, lut_data, reduce_data)
    await Timer(1, unit="ns")

    mac_in, vec_in, lut_in, reduce_in = read_outputs(dut)

    assert np.array_equal(mac_in, mac_data),       f"mac_in 不匹配"
    assert np.array_equal(vec_in, vec_data),       f"vec_in 不匹配"
    assert np.array_equal(lut_in, lut_data),       f"lut_in 不匹配"
    assert np.array_equal(reduce_in, reduce_data), f"reduce_in 不匹配"

    dut._log.info("test_cross_route PASSED")


@cocotb.test()
async def test_all_from_lut(dut):
    """config=0b10101010: 所有目标选 LUT_out (10 10 10 10 = 0xAA)"""
    mac_data    = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0],    dtype=np.float16)
    vec_data    = np.array([10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], dtype=np.float16)
    lut_data    = np.array([0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8],    dtype=np.float16)
    reduce_data = np.array([100.0, 200.0, 300.0, 400.0, 500.0, 600.0, 700.0, 800.0], dtype=np.float16)

    # 0b10101010 = 0xAA, 每2bit=10, 全选 LUT_out
    dut.io_config.value = 0b10101010
    set_sources(dut, mac_data, vec_data, lut_data, reduce_data)
    await Timer(1, unit="ns")

    mac_in, vec_in, lut_in, reduce_in = read_outputs(dut)

    assert np.array_equal(mac_in, lut_data),    f"mac_in 应等于 lut_data"
    assert np.array_equal(vec_in, lut_data),    f"vec_in 应等于 lut_data"
    assert np.array_equal(lut_in, lut_data),    f"lut_in 应等于 lut_data"
    assert np.array_equal(reduce_in, lut_data), f"reduce_in 应等于 lut_data"

    dut._log.info("test_all_from_lut PASSED")


@cocotb.test()
async def test_vs_python_sim(dut):
    """随机数据对比 sim.feedback.FeedbackBus Python 参考实现"""
    rng = np.random.default_rng(42)
    fb = FeedbackBus()

    for trial in range(20):
        # 随机 config
        config = rng.integers(0, 256, dtype=int)

        # 随机 4 个源数据 (float16)
        sources = [
            rng.standard_normal(8).astype(np.float16),
            rng.standard_normal(8).astype(np.float16),
            rng.standard_normal(8).astype(np.float16),
            rng.standard_normal(8).astype(np.float16),
        ]
        mac_data, vec_data, lut_data, reduce_data = sources

        # 设置 Python 仿真器
        fb.configure(int(config))
        for i, src in enumerate(sources):
            fb.set_output(i, src)

        # 设置 RTL
        dut.io_config.value = int(config)
        set_sources(dut, mac_data, vec_data, lut_data, reduce_data)
        await Timer(1, unit="ns")

        # 读取 RTL 输出
        rtl_mac_in, rtl_vec_in, rtl_lut_in, rtl_reduce_in = read_outputs(dut)

        # Python 参考
        ref_mac_in    = fb.get_input(0)
        ref_vec_in    = fb.get_input(1)
        ref_lut_in    = fb.get_input(2)
        ref_reduce_in = fb.get_input(3)

        assert np.array_equal(rtl_mac_in,    ref_mac_in),    \
            f"trial={trial} config=0x{config:02X}: mac_in RTL={rtl_mac_in} ref={ref_mac_in}"
        assert np.array_equal(rtl_vec_in,    ref_vec_in),    \
            f"trial={trial} config=0x{config:02X}: vec_in RTL={rtl_vec_in} ref={ref_vec_in}"
        assert np.array_equal(rtl_lut_in,    ref_lut_in),    \
            f"trial={trial} config=0x{config:02X}: lut_in RTL={rtl_lut_in} ref={ref_lut_in}"
        assert np.array_equal(rtl_reduce_in, ref_reduce_in), \
            f"trial={trial} config=0x{config:02X}: reduce_in RTL={rtl_reduce_in} ref={ref_reduce_in}"

    dut._log.info("test_vs_python_sim PASSED (20 random trials)")


# ---------------------------------------------------------------------------
# T38: 全 4 种路由配置组合 (每个目标的 4 种源选择)
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_all_route_combinations(dut):
    """T38: 遍历所有 256 种 config 配置, 验证每种路由结果正确

    config 8-bit: 每 2 bit 选一个源 (00=MAC, 01=VEC, 10=LUT, 11=Reduce)。
    [1:0]=MAC_in源, [3:2]=VEC_in源, [5:4]=LUT_in源, [7:6]=Reduce_in源。
    共 4^4 = 256 种组合。
    """
    # 4 个不同的数据源
    mac_data    = np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0],    dtype=np.float16)
    vec_data    = np.array([10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], dtype=np.float16)
    lut_data    = np.array([0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8],    dtype=np.float16)
    reduce_data = np.array([100.0, 200.0, 300.0, 400.0, 500.0, 600.0, 700.0, 800.0], dtype=np.float16)

    sources = [mac_data, vec_data, lut_data, reduce_data]

    for config_val in range(256):
        dut.io_config.value = config_val
        set_sources(dut, mac_data, vec_data, lut_data, reduce_data)
        await Timer(1, unit="ns")

        mac_in, vec_in, lut_in, reduce_in = read_outputs(dut)
        outputs = [mac_in, vec_in, lut_in, reduce_in]

        # 验证每个目标的源选择
        for dest_idx in range(4):
            sel = (config_val >> (dest_idx * 2)) & 0x3
            expected = sources[sel]
            actual = outputs[dest_idx]
            dest_names = ["MAC_in", "VEC_in", "LUT_in", "Reduce_in"]
            assert np.array_equal(actual, expected), (
                f"config=0x{config_val:02X}, {dest_names[dest_idx]}: "
                f"sel={sel}, 期望源={sel}, 数据不匹配"
            )

    dut._log.info("test_all_route_combinations PASSED (256 种配置)")


# ---------------------------------------------------------------------------
# T39: 路由切换期间数据不丢失
# ---------------------------------------------------------------------------
@cocotb.test()
async def test_route_switch_no_data_loss(dut):
    """T39: 快速切换路由配置, 验证每次切换后数据立即正确 (纯组合逻辑, 无流水)

    FeedbackMux 是纯组合逻辑, 切换 config 后无延迟, 输出应立即反映新路由。
    """
    rng = np.random.default_rng(99)

    sources = [
        np.array([1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0],    dtype=np.float16),
        np.array([10.0, 20.0, 30.0, 40.0, 50.0, 60.0, 70.0, 80.0], dtype=np.float16),
        np.array([0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8],    dtype=np.float16),
        np.array([100.0, 200.0, 300.0, 400.0, 500.0, 600.0, 700.0, 800.0], dtype=np.float16),
    ]

    # 设置固定源数据
    set_sources(dut, sources[0], sources[1], sources[2], sources[3])

    # 快速切换 50 种不同配置
    configs = rng.integers(0, 256, size=50, dtype=int)

    for i, config_val in enumerate(configs):
        dut.io_config.value = int(config_val)
        await Timer(1, unit="ns")

        mac_in, vec_in, lut_in, reduce_in = read_outputs(dut)
        outputs = [mac_in, vec_in, lut_in, reduce_in]

        for dest_idx in range(4):
            sel = (int(config_val) >> (dest_idx * 2)) & 0x3
            expected = sources[sel]
            actual = outputs[dest_idx]
            assert np.array_equal(actual, expected), (
                f"切换 {i}: config=0x{int(config_val):02X}, dest={dest_idx}, "
                f"sel={sel} 数据不匹配"
            )

    dut._log.info("test_route_switch_no_data_loss PASSED (50 次快速切换)")
