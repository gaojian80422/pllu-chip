# cocotb测试适配+补充设计

**日期**: 2026-03-21
**前置**: 全仓库审查V2修复完成(38项), 多个RTL模块接口/时序变更
**目标**: 适配受影响的cocotb测试 + 轻量框架统一 + 补充V2变更的专项测试

## 概述

V2审查修复改动了12个RTL模块。经摸底评估，42个cocotb测试中5个受影响（1个需重写、2个需适配、2个需验证），37个无影响。

分3部分实施：
1. **框架轻量统一** — conftest.py增强 + axi_helpers补充
2. **5个受影响测试适配** — ReduceUnit重写 + DMA/Timer适配 + Sequencer/SimTop验证
3. **8个新增测试** — 覆盖V2全部RTL行为变更

## 第1部分：cocotb框架轻量统一

### conftest.py 增强

提取共享的 `setup_dut` 协程到 `test/cocotb_tests/conftest.py`：

```python
async def setup_dut(dut, clk_period=10):
    """标准化DUT初始化: 创建时钟 + 10周期复位"""
    cocotb.start_soon(Clock(dut.clk, clk_period, units="ns").start())
    dut.reset.value = 1
    for _ in range(10):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)
```

向后兼容：不自动注入，各测试显式调用 `await setup_dut(dut)`。现有37个正常测试不做任何改动。

### axi_helpers.py 补充

已有 `axi_write`/`axi_read`（含timeout），补充带验证的便捷函数：

```python
async def axi_write_check(dut, addr, data, expected_resp=0, timeout=1000):
    """写入并验证AXI响应"""
    resp = await axi_write(dut, addr, data, timeout=timeout)
    assert resp == expected_resp, f"AXI write @0x{addr:x}: resp={resp}, expected={expected_resp}"

async def axi_read_check(dut, addr, expected, mask=0xFFFFFFFF, timeout=1000):
    """读取并带掩码验证"""
    val = await axi_read(dut, addr, timeout=timeout)
    assert (val & mask) == (expected & mask), \
        f"AXI read @0x{addr:x}: got=0x{val:x}, expected=0x{expected:x} (mask=0x{mask:x})"
```

## 第2部分：5个受影响测试适配

### test_reduce_unit.py（重写）

**原因**: ReduceUnit从纯组合(io.done := io.start)改为2周期(输出寄存器)。

**改动**:
- 所有测试函数启动Clock，用 `await setup_dut(dut)` 初始化
- start脉冲后等待2个RisingEdge再采样result/done（原来用Timer(1,"ns")）
- 覆盖全部7种操作: SUM/MAX/MIN/ARGMAX/ARGMIN/PREFIX_SUM/CUSTOM
- `test_vs_python_sim()` 对比函数适配新时序

标准测试模式:
```python
async def drive_reduce(dut, op, data, length=8):
    """驱动ReduceUnit并等待结果"""
    dut.io_op.value = op
    for i in range(8):
        dut.io_data_in[i].value = data[i] if i < length else 0
    dut.io_length.value = length
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    await RisingEdge(dut.clk)  # 等待1级输出寄存器
    assert dut.io_done.value == 1
    return int(dut.io_result.value)
```

### test_dma_controller.py（适配）

**原因**: 2D DMA dstRowBase初始化从latchedL1Addr改为目标侧地址。

**改动**:
- 补充方向01(L1→DRAM)多行2D DMA测试，验证dramAddrReg逐行正确累加
- 补充方向11(L1→L2)多行2D DMA测试，验证l2AddrReg逐行正确累加
- 现有1D DMA测试无需改动

### test_sequencer.py（验证+补充）

**原因**: IRAM写入添加 `!running` guard。

**改动**:
- 验证现有load_iram()在reset期间调用（running=0）→ 不受影响
- 新增负面测试: running=1时写IRAM被忽略

### test_timer_ctrl.py（适配）

**原因**: TIMER_CTRL读回值增加matched位 + W1C机制。

**改动**:
- 读TIMER_CTRL验证格式 `{29'd0, matched, autoRld, enable}`
- 新增W1C测试: 触发matched → 写bit[2]=1 → 验证matched清除 → irq下降

### test_sim_top.py（验证）

**原因**: PlluAsicTop DRAM stub改为DECERR。

**改动**:
- 确认测试针对PlluSimTop（使用LiteDRAM行为模型，非ASIC stub）→ 大概率无影响
- 如有直接测试ASIC配置的场景，适配为预期DECERR

## 第3部分：8个新增专项测试

| 测试函数 | 文件 | 验证内容 | 关联修复 |
|----------|------|---------|---------|
| test_l2_store_v_data_guard | test_sequencer.py | L2写请求等L1数据锁存后才assert req | C3 |
| test_iram_write_protection | test_sequencer.py | running=1时iramWr被忽略 | C4 |
| test_dma_priority_unconditional | test_l2_sram.py | forceRvGrant=1时DMA仍获grant | I10 |
| test_reduce_2cycle_timing | test_reduce_unit.py | start后精确1clk done拉高 | I7 |
| test_timer_w1c_clear | test_timer_ctrl.py | 写TIMER_CTRL bit[2]清除matched | I15 |
| test_int_ctrl_9_sources | test_interrupt_ctrl.py | source[8](UART)触发pending[8] | I17 |
| test_clz_fp16_equivalence | test_mac_array.py | V1/V2对相同INT32输入dequant结果一致 | I5 |
| test_2d_dma_dir01_dir11 | test_dma_controller.py | 方向01/11多行dstRowBase正确 | I9 |

新增8个测试函数，分散在6个已有文件中，不创建新测试文件。

## 验收标准

1. `cd rtl && sbt "runMain pllu.GenerateVerilog"` Verilog全量生成通过
2. 所有cocotb测试通过（包含适配后的5个 + 新增的8个）
3. `pytest sim/test/ -v` 331 PASS不退化
4. 新增测试覆盖V2全部RTL行为变更

## 约束

- 不改动37个无影响的cocotb测试
- conftest.py增强向后兼容（显式调用，不自动注入）
- 不引入新的外部依赖（不用cocotb-bus等）
