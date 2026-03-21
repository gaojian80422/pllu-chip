"""TempAlert RTL cocotb 验证测试

RTL 端口 (来自 TempAlert.v):
  输入:
    io_temp_adc   [15:0]   温度 ADC 值
    io_threshold  [15:0]   告警阈值
  输出:
    io_alert      [0]      temp_adc >= threshold 时拉高
"""
import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def test_below_threshold(dut):
    """温度低于阈值 → alert=0"""
    dut.io_threshold.value = 1000
    dut.io_temp_adc.value = 500
    await Timer(1, unit="ns")
    assert int(dut.io_alert.value) == 0, "alert should be 0 when temp < threshold"
    dut._log.info("test_below_threshold PASSED")


@cocotb.test()
async def test_at_threshold(dut):
    """温度等于阈值 → alert=1"""
    dut.io_threshold.value = 1000
    dut.io_temp_adc.value = 1000
    await Timer(1, unit="ns")
    assert int(dut.io_alert.value) == 1, "alert should be 1 when temp == threshold"
    dut._log.info("test_at_threshold PASSED")


@cocotb.test()
async def test_above_threshold(dut):
    """温度高于阈值 → alert=1"""
    dut.io_threshold.value = 1000
    dut.io_temp_adc.value = 2000
    await Timer(1, unit="ns")
    assert int(dut.io_alert.value) == 1, "alert should be 1 when temp > threshold"
    dut._log.info("test_above_threshold PASSED")


@cocotb.test()
async def test_max_threshold_no_alert(dut):
    """阈值=0xFFFF，任何温度都不告警（除 0xFFFF 自身）"""
    dut.io_threshold.value = 0xFFFF
    dut.io_temp_adc.value = 0xFFFE
    await Timer(1, unit="ns")
    assert int(dut.io_alert.value) == 0, "alert should be 0 when threshold=max"
    dut._log.info("test_max_threshold_no_alert PASSED")


@cocotb.test()
async def test_zero_threshold_always_alert(dut):
    """阈值=0，任何温度都告警"""
    dut.io_threshold.value = 0
    dut.io_temp_adc.value = 0
    await Timer(1, unit="ns")
    assert int(dut.io_alert.value) == 1, "alert should be 1 when threshold=0"
    dut.io_temp_adc.value = 12345
    await Timer(1, unit="ns")
    assert int(dut.io_alert.value) == 1, "alert should be 1 for any temp when threshold=0"
    dut._log.info("test_zero_threshold_always_alert PASSED")
