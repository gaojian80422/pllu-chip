"""cocotb 测试公共设施"""
import os
import sys

# 将项目根目录加入 Python 路径，以便导入 sim 模块
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
# 将 cocotb_tests 目录加入路径，以便 from axi_helpers import ... 生效
sys.path.insert(0, os.path.dirname(__file__))

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


async def setup_dut(dut, clk_period=10, reset_cycles=10):
    """标准化DUT初始化: 创建时钟 + N周期复位"""
    cocotb.start_soon(Clock(dut.clk, clk_period, units="ns").start())
    dut.reset.value = 1
    for _ in range(reset_cycles):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)
