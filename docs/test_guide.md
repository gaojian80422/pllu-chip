# PLLU-T1 测试命令行指南

本文档是测试命令的完整参考，涵盖 Python 功能仿真、RTL cocotb 双仿真器、形式验证、静态检查和覆盖率收集。

## 快速参考

| 命令 | 用途 | 预估耗时 |
|------|------|---------|
| `pytest sim/test/` | 全量 Python 功能仿真 | ~30s |
| `pytest sim/test/ -m smoke` | 快速回归(CI) | <10s |
| `pytest sim/test/ -m nightly` | 含随机大轮数 | <5min |
| `pytest sim/test/ -m slow` | 长稳定性测试 | >5min |

## Python 功能仿真

### 基本命令

```bash
# 激活虚拟环境
source venv/bin/activate

# 全量运行
pytest sim/test/ -v

# 运行指定测试文件
pytest sim/test/test_mac_array.py -v

# 运行指定测试函数
pytest sim/test/test_mac_array.py::test_w4a4_basic -v

# 只运行某个 marker
pytest sim/test/ -m smoke -v
pytest sim/test/ -m "not slow" -v
```

### 测试标记 (markers)

| Marker | 含义 | CI策略 |
|--------|------|--------|
| `smoke` | 快速回归, <10s | CI 每次提交必跑 |
| `nightly` | 含随机大轮数, <5min | 每日定时跑 |
| `slow` | 长稳定性测试, >5min | 手动触发或周末跑 |
| `pre-release` | 流片前全量检查 | 流片前手动跑 |

### 随机种子控制

测试中的随机数由环境变量控制，确保可复现：

```bash
# 默认种子 2026, 默认 20 轮
pytest sim/test/ -v

# 指定种子(复现失败)
PLLU_RANDOM_SEED=12345 pytest sim/test/ -v

# 增加随机轮数(nightly 模式)
PLLU_RANDOM_ROUNDS=200 pytest sim/test/ -m nightly -v

# 组合使用
PLLU_RANDOM_SEED=42 PLLU_RANDOM_ROUNDS=100 pytest sim/test/ -v
```

**失败复现**: 测试失败时会打印使用的种子值(通过 `request.node.user_properties`)，用该种子重跑即可精确复现。

## RTL cocotb 双仿真器

RTL cocotb 测试位于 `test/cocotb_tests/` 目录。每个模块必须同时通过 Verilator 和 Icarus 两种仿真器。

### 单模块运行

```bash
cd test/cocotb_tests && rm -rf sim_build results.xml

# Verilator (速度快, ~5x Icarus)
make TOPLEVEL=MacArray MODULE=test_mac_array SIM=verilator

# Icarus (兼容性好, 捕获不同类型问题)
make TOPLEVEL=MacArray MODULE=test_mac_array SIM=icarus
```

### TOPLEVEL - MODULE 映射表 (38个模块)

> 完整测试命令行文档见 docs/test_guide.md。以下映射表为自动循环使用。

| MODULE | TOPLEVEL | 说明 |
|--------|----------|------|
| test_async_fifo | AsyncFifo | CDC异步FIFO |
| test_axi4_arbiter | AxiLite4SimpleArbiter | AXI总线仲裁 |
| test_axi4_to_axilite4 | Axi4ToAxiLite4 | AXI4->AxiLite4 桥 |
| test_axi_cdc_bridge | AxiCdcBridge | AXI跨时钟域 |
| test_axi_interconnect | AxiInterconnectSim | AXI互联(Sim版) |
| test_barrier_tree | BarrierTreeSim | Barrier树(Sim版) |
| test_dma_arbiter | DmaRequestArbiter | DMA请求仲裁 |
| test_dma_controller | DmaControllerSim | DMA控制器(Sim版) |
| test_feedback_mux | FeedbackMux | 反馈总线MUX |
| test_global_ctrl | GlobalCtrlSim | 全局控制(Sim版) |
| test_gpio_ctrl | GpioCtrl | GPIO |
| test_interrupt_ctrl | InterruptCtrl | 中断控制器 |
| test_l1_sram | L1Sram | L1 SRAM |
| test_l2_sram | L2SramSim | L2 SRAM(Sim版) |
| test_lut_unit | LutUnit | LUT查找表 |
| test_mac_array | MacArray | MAC阵列 |
| test_mesh_interconnect | MeshInterconnect | Mesh网络互联 |
| test_mmio_decoder | MmioDecoder | MMIO地址解码 |
| test_msg_fifo | MsgFifo | 消息FIFO |
| test_msg_interface | MsgInterface | 消息接口 |
| test_pllu_cluster | PlluCluster | PLLU集群 |
| test_pllu_debug_bridge | PlluDebugBridgeSim | 调试桥(Sim版) |
| test_pllu_l2_bridge | PlluL2Bridge | PLLU-L2桥 |
| test_pllu_unit | PlluUnit | 单PLLU单元 |
| test_priority_queue | PriorityQueue | 优先队列 |
| test_reduce_unit | ReduceUnit | Reduce单元 |
| test_riscv_sram | RiscvSramSim | RISC-V SRAM(Sim版) |
| test_riscv_subsystem | RiscvSubsystem | RISC-V子系统 |
| test_seq_integration | Sequencer | Sequencer集成 |
| test_seq_loopstack | SeqLoopStack | Seq循环栈 |
| test_seq_regfile | SeqRegFile | Seq寄存器文件 |
| test_sequencer | Sequencer | Sequencer |
| test_sim_top | PlluSimTop | 仿真顶层(需LiteDRAM) |
| test_spi_flash_ctrl | SpiFlashCtrl | SPI Flash |
| test_temp_alert | TempAlert | 温度告警 |
| test_timer_ctrl | TimerCtrl | 定时器 |
| test_uart_ctrl | UartCtrl | UART |
| test_vec_alu | VecAlu | VEC ALU |
| test_watchdog | WatchdogSim | 看门狗(Sim版) |

**跳过的模块**（无对应 .v 文件）：
- test_litedram, test_liteeth — 外部IP行为模型，需额外依赖

### 批量运行脚本

```bash
cd test/cocotb_tests
RTL_TESTS=(
  "BarrierTreeSim:test_barrier_tree"
  "MacArray:test_mac_array"
  "VecAlu:test_vec_alu"
  "ReduceUnit:test_reduce_unit"
  "LutUnit:test_lut_unit"
  "PriorityQueue:test_priority_queue"
  "Sequencer:test_sequencer"
  "Sequencer:test_seq_integration"
  "SeqLoopStack:test_seq_loopstack"
  "SeqRegFile:test_seq_regfile"
  "FeedbackMux:test_feedback_mux"
  "L1Sram:test_l1_sram"
  "L2SramSim:test_l2_sram"
  "DmaControllerSim:test_dma_controller"
  "DmaRequestArbiter:test_dma_arbiter"
  "MsgFifo:test_msg_fifo"
  "MsgInterface:test_msg_interface"
  "MeshInterconnect:test_mesh_interconnect"
  "AsyncFifo:test_async_fifo"
  "MmioDecoder:test_mmio_decoder"
  "AxiLite4SimpleArbiter:test_axi4_arbiter"
  "Axi4ToAxiLite4:test_axi4_to_axilite4"
  "AxiCdcBridge:test_axi_cdc_bridge"
  "AxiInterconnectSim:test_axi_interconnect"
  "PlluL2Bridge:test_pllu_l2_bridge"
  "PlluUnit:test_pllu_unit"
  "PlluCluster:test_pllu_cluster"
  "PlluDebugBridgeSim:test_pllu_debug_bridge"
  "RiscvSramSim:test_riscv_sram"
  "RiscvSubsystem:test_riscv_subsystem"
  "GlobalCtrlSim:test_global_ctrl"
  "GpioCtrl:test_gpio_ctrl"
  "InterruptCtrl:test_interrupt_ctrl"
  "SpiFlashCtrl:test_spi_flash_ctrl"
  "TimerCtrl:test_timer_ctrl"
  "UartCtrl:test_uart_ctrl"
  "TempAlert:test_temp_alert"
  "WatchdogSim:test_watchdog"
)

V_PASS=0; V_FAIL=0; I_PASS=0; I_FAIL=0
VFAILED=""; IFAILED=""
for entry in "${RTL_TESTS[@]}"; do
  TOP="${entry%%:*}"; MOD="${entry##*:}"
  rm -rf sim_build results.xml
  if make TOPLEVEL="$TOP" MODULE="$MOD" SIM=verilator 2>&1 | tail -3; then
    ((V_PASS++))
  else
    VFAILED="$VFAILED $MOD"; ((V_FAIL++))
  fi
  rm -rf sim_build results.xml
  if make TOPLEVEL="$TOP" MODULE="$MOD" SIM=icarus 2>&1 | tail -3; then
    ((I_PASS++))
  else
    IFAILED="$IFAILED $MOD"; ((I_FAIL++))
  fi
done
echo "=== RTL cocotb 汇总 ==="
echo "Verilator: PASS=$V_PASS FAIL=$V_FAIL"
echo "Icarus:    PASS=$I_PASS FAIL=$I_FAIL"
[ -n "$VFAILED" ] && echo "Verilator失败: $VFAILED"
[ -n "$IFAILED" ] && echo "Icarus失败:    $IFAILED"
```

### 两种仿真器的差异

| 特性 | Verilator | Icarus |
|------|-----------|--------|
| 速度 | ~5x 快 | 基准 |
| 初始值 | 默认 0 | 默认 x |
| 适用场景 | 日常开发快速迭代 | 捕获初始化/多驱动问题 |
| 版本 | 5.047 | 12.0 |

## 形式验证 (SymbiYosys)

使用 SymbiYosys 进行有界模型检查 (BMC)：

```bash
# 运行所有形式验证任务
cd formal && sby -f *.sby

# 运行单个验证任务
sby -f l1_sram_arbiter.sby

# 查看反例波形 (失败时)
gtkwave formal/*/engine_0/trace.vcd
```

形式验证覆盖的属性包括：
- L1 SRAM 仲裁互斥
- DMA 地址边界检查
- Barrier 同步正确性

## 静态检查

```bash
# Verilator lint (RTL语法和风格检查)
make lint

# CDC 检查 (跨时钟域)
make check-cdc

# RDC 检查 (复位域)
make check-rdc

# 综合检查 (检测不可综合结构)
make synth-check
```

## 覆盖率收集

### Python 代码覆盖率 (pytest-cov)

```bash
# 生成覆盖率报告
pytest sim/test/ --cov=sim --cov-report=html --cov-report=term

# 查看 HTML 报告
open htmlcov/index.html

# 设定覆盖率阈值
pytest sim/test/ --cov=sim --cov-fail-under=80
```

### 功能覆盖率

测试框架内置功能覆盖收集器，运行测试后自动生成 `test_coverage_report.json`：

```bash
pytest sim/test/ -v
cat test_coverage_report.json
```

覆盖组定义：

| 覆盖组 | 目标数 | 说明 |
|--------|--------|------|
| isa_opcode | 42 | ISA指令操作码 |
| mac_mode | 3 | MAC计算模式(W4A4/W4A8/FP16) |
| vec_op | 16 | VEC ALU操作类型 |
| lut_func | 6 | LUT激活函数 |
| reduce_op | 6 | Reduce操作类型 |
| dma_direction | 12 | DMA传输方向 |
| dma_size | 4 | DMA传输大小 |
| stall_type | 4 | 流水线停顿类型 |
| interrupt_src | 8 | 中断源 |
| fp16_edge | 6 | FP16边界值 |
| barrier_mask | 3 | Barrier掩码 |
| error_path | 5 | 错误路径 |

### Makefile 覆盖率

```bash
# RTL 行覆盖率 (Verilator)
make coverage
```
