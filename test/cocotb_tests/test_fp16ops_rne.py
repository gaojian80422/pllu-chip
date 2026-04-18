"""Fp16Ops IEEE 754 RNE bit-exact 验证 (vs numpy).

分层覆盖:
  - fp32_to_fp16 / fp32_add / fp32_mul / fp32_sub / fp32_gt
  - fp16_add / fp16_mul (通过 fp32 自动受益验证)
  - 随机 + 定向 tie + 边界

注意: harness 用 noIoPrefix(), Verilog 端口无 io_ 前缀.
cocotb 访问: dut.a32 / dut.sum32 / dut.a32_to_fp16 等.
"""
import os
import sys

import cocotb
from cocotb.triggers import Timer

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..', 'test', 'cocotb_tests'))
from test_fp16ops_helpers import (
    fp32_to_bits, bits_to_fp32, make_fp32, CANONICAL_QNAN_FP32,
    is_fp32_nan,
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
