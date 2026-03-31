"""TempAlert 扩展 cocotb 测试

覆盖:
  - 动态阈值切换: 固定 temp, 改变 threshold, alert 跟随
  - 动态温度变化: 固定 threshold, 改变 temp, alert 跟随
  - 单 bit 边界: threshold=N, temp=N-1/N/N+1
  - 全范围扫描: 多个阈值和温度对
  - 全1/全0 组合
  - 快速交替: alert 在 0/1 间快速切换
  - 16-bit 最高位敏感
  - 随机 100 轮模型对比
"""
import random
import cocotb
from cocotb.triggers import Timer


# ===========================================================================
# 动态阈值切换
# ===========================================================================

@cocotb.test()
async def test_dynamic_threshold_change(dut):
    """固定 temp=500, 动态改变 threshold, alert 跟随"""
    dut.io_temp_adc.value = 500

    # threshold > temp → alert=0
    dut.io_threshold.value = 1000
    await Timer(1, unit="ns")
    assert int(dut.io_alert.value) == 0, "threshold=1000 > temp=500: alert 应为 0"

    # threshold = temp → alert=1
    dut.io_threshold.value = 500
    await Timer(1, unit="ns")
    assert int(dut.io_alert.value) == 1, "threshold=500 == temp=500: alert 应为 1"

    # threshold < temp → alert=1
    dut.io_threshold.value = 100
    await Timer(1, unit="ns")
    assert int(dut.io_alert.value) == 1, "threshold=100 < temp=500: alert 应为 1"

    # 回到高阈值 → alert=0
    dut.io_threshold.value = 60000
    await Timer(1, unit="ns")
    assert int(dut.io_alert.value) == 0, "threshold=60000 > temp=500: alert 应为 0"

    dut._log.info("test_dynamic_threshold_change PASSED")


# ===========================================================================
# 动态温度变化
# ===========================================================================

@cocotb.test()
async def test_dynamic_temp_change(dut):
    """固定 threshold=1000, 动态改变 temp, alert 跟随"""
    dut.io_threshold.value = 1000

    temps_expected = [
        (0, 0), (500, 0), (999, 0),
        (1000, 1), (1001, 1), (5000, 1), (0xFFFF, 1),
        (500, 0),  # 回到低温
    ]

    for temp, expected_alert in temps_expected:
        dut.io_temp_adc.value = temp
        await Timer(1, unit="ns")
        assert int(dut.io_alert.value) == expected_alert, (
            f"threshold=1000 temp={temp}: alert 应为 {expected_alert}")

    dut._log.info("test_dynamic_temp_change PASSED")


# ===========================================================================
# 单 bit 边界
# ===========================================================================

@cocotb.test()
async def test_single_bit_boundary(dut):
    """threshold=N 时: temp=N-1 → 0, temp=N → 1, temp=N+1 → 1"""
    thresholds = [1, 100, 1000, 0x7FFF, 0x8000, 0xFFFE]

    for thr in thresholds:
        dut.io_threshold.value = thr

        # temp = thr - 1 → alert=0
        if thr > 0:
            dut.io_temp_adc.value = thr - 1
            await Timer(1, unit="ns")
            assert int(dut.io_alert.value) == 0, (
                f"thr={thr} temp={thr-1}: alert 应为 0")

        # temp = thr → alert=1
        dut.io_temp_adc.value = thr
        await Timer(1, unit="ns")
        assert int(dut.io_alert.value) == 1, (
            f"thr={thr} temp={thr}: alert 应为 1")

        # temp = thr + 1 → alert=1
        if thr < 0xFFFF:
            dut.io_temp_adc.value = thr + 1
            await Timer(1, unit="ns")
            assert int(dut.io_alert.value) == 1, (
                f"thr={thr} temp={thr+1}: alert 应为 1")

    dut._log.info("test_single_bit_boundary PASSED")


# ===========================================================================
# 全 1/全 0 组合
# ===========================================================================

@cocotb.test()
async def test_all_ones_all_zeros(dut):
    """全 0 和全 1 的组合"""
    combos = [
        (0x0000, 0x0000, 1),  # threshold=0 ≤ temp=0
        (0xFFFF, 0xFFFF, 1),  # threshold=0xFFFF ≤ temp=0xFFFF
        (0xFFFF, 0x0000, 0),  # threshold=0xFFFF > temp=0
        (0x0000, 0xFFFF, 1),  # threshold=0 ≤ temp=0xFFFF
    ]

    for thr, temp, expected in combos:
        dut.io_threshold.value = thr
        dut.io_temp_adc.value = temp
        await Timer(1, unit="ns")
        assert int(dut.io_alert.value) == expected, (
            f"thr=0x{thr:04X} temp=0x{temp:04X}: alert={int(dut.io_alert.value)} != {expected}")

    dut._log.info("test_all_ones_all_zeros PASSED")


# ===========================================================================
# 快速 alert 交替
# ===========================================================================

@cocotb.test()
async def test_rapid_alert_toggle(dut):
    """alert 在 0/1 间快速切换 20 次"""
    dut.io_threshold.value = 1000

    for i in range(20):
        if i % 2 == 0:
            dut.io_temp_adc.value = 500   # below → alert=0
            expected = 0
        else:
            dut.io_temp_adc.value = 1500  # above → alert=1
            expected = 1

        await Timer(1, unit="ns")
        assert int(dut.io_alert.value) == expected, (
            f"toggle {i}: alert={int(dut.io_alert.value)} != {expected}")

    dut._log.info("test_rapid_alert_toggle PASSED (20 toggles)")


# ===========================================================================
# 16-bit 最高位敏感
# ===========================================================================

@cocotb.test()
async def test_msb_sensitivity(dut):
    """验证 16-bit 比较器的 MSB (bit15) 影响"""
    # threshold = 0x8000, temp = 0x7FFF → alert=0 (0x8000 > 0x7FFF)
    dut.io_threshold.value = 0x8000
    dut.io_temp_adc.value = 0x7FFF
    await Timer(1, unit="ns")
    assert int(dut.io_alert.value) == 0, "0x7FFF < 0x8000: alert 应为 0"

    # temp = 0x8000 → alert=1
    dut.io_temp_adc.value = 0x8000
    await Timer(1, unit="ns")
    assert int(dut.io_alert.value) == 1, "0x8000 == 0x8000: alert 应为 1"

    # temp = 0x8001 → alert=1
    dut.io_temp_adc.value = 0x8001
    await Timer(1, unit="ns")
    assert int(dut.io_alert.value) == 1, "0x8001 > 0x8000: alert 应为 1"

    dut._log.info("test_msb_sensitivity PASSED")


# ===========================================================================
# 2的幂阈值
# ===========================================================================

@cocotb.test()
async def test_power_of_two_thresholds(dut):
    """2 的幂阈值: 1, 2, 4, ... 32768, 验证边界"""
    for shift in range(16):
        thr = 1 << shift
        dut.io_threshold.value = thr

        dut.io_temp_adc.value = thr - 1
        await Timer(1, unit="ns")
        if thr > 0:
            assert int(dut.io_alert.value) == 0, (
                f"thr=2^{shift}={thr} temp={thr-1}: alert 应为 0")

        dut.io_temp_adc.value = thr
        await Timer(1, unit="ns")
        assert int(dut.io_alert.value) == 1, (
            f"thr=2^{shift}={thr} temp={thr}: alert 应为 1")

    dut._log.info("test_power_of_two_thresholds PASSED (16 powers)")


# ===========================================================================
# 100 轮随机模型对比
# ===========================================================================

@cocotb.test()
async def test_random_model_100(dut):
    """100 轮随机 threshold/temp, 与 Python 模型对比"""
    rng = random.Random(9876)

    for i in range(100):
        thr = rng.randint(0, 0xFFFF)
        temp = rng.randint(0, 0xFFFF)
        expected = 1 if thr <= temp else 0

        dut.io_threshold.value = thr
        dut.io_temp_adc.value = temp
        await Timer(1, unit="ns")
        assert int(dut.io_alert.value) == expected, (
            f"round {i}: thr=0x{thr:04X} temp=0x{temp:04X} "
            f"alert={int(dut.io_alert.value)} != {expected}")

    dut._log.info("test_random_model_100 PASSED")
