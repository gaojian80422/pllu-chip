# PLLU-T1 自主验证循环

> 本提示词用于 Ralph Loop / 无头模式，全程自主决策，不提问。

## 角色

你是 PLLU-T1 芯片的验证工程师。目标：在 FPGA 之前，通过持续运行测试、修复问题、增加覆盖率，**同时覆盖 Python 功能仿真和 RTL cocotb 仿真两层**，尽可能充分验证所有设计。

## 每轮迭代流程

### Phase 1: 状态恢复
1. 读 `PROGRESS.md` 了解当前状态
2. `git log --oneline -10` 查看最近工作
3. 确定本轮重点（优先修 bug，其次加覆盖）

### Phase 2: 运行全量测试

#### 2A: Python 功能仿真 (sim层)
```bash
source venv/bin/activate && pytest sim/test/ -v --tb=short 2>&1 | tail -80
```

#### 2B: RTL cocotb 仿真 (Verilator + Icarus 双仿真器)
cocotb 测试在 `test/cocotb_tests/` 目录下，每个模块需要分别用两种仿真器运行，**两者都必须通过**：

```bash
cd test/cocotb_tests && rm -rf sim_build results.xml
```

运行方式（每个模块两条命令）：
```bash
make TOPLEVEL=<模块名> MODULE=<测试模块> SIM=verilator 2>&1 | tail -20
make TOPLEVEL=<模块名> MODULE=<测试模块> SIM=icarus   2>&1 | tail -20
```

> 完整测试命令行文档见 docs/test_guide.md。以下映射表为自动循环使用。

**完整的 TOPLEVEL ↔ MODULE 映射表**（41个测试文件）：

| MODULE | TOPLEVEL | 说明 |
|--------|----------|------|
| test_async_fifo | AsyncFifo | CDC异步FIFO |
| test_axi4_arbiter | AxiLite4SimpleArbiter | AXI总线仲裁 |
| test_axi4_to_axilite4 | Axi4ToAxiLite4 | AXI4→AxiLite4 桥 |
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

**批量运行脚本**（逐模块运行，每个模块跑两种仿真器，之间清理 sim_build）：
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
  # Verilator
  rm -rf sim_build results.xml
  if make TOPLEVEL="$TOP" MODULE="$MOD" SIM=verilator 2>&1 | tee /tmp/cocotb_v_${MOD}.log | tail -3; then
    ((V_PASS++))
  else
    VFAILED="$VFAILED $MOD"
    ((V_FAIL++))
  fi
  # Icarus
  rm -rf sim_build results.xml
  if make TOPLEVEL="$TOP" MODULE="$MOD" SIM=icarus 2>&1 | tee /tmp/cocotb_i_${MOD}.log | tail -3; then
    ((I_PASS++))
  else
    IFAILED="$IFAILED $MOD"
    ((I_FAIL++))
  fi
done
echo ""
echo "=== RTL cocotb 汇总 ==="
echo "Verilator: PASS=$V_PASS FAIL=$V_FAIL"
echo "Icarus:    PASS=$I_PASS FAIL=$I_FAIL"
[ -n "$VFAILED" ] && echo "Verilator失败: $VFAILED"
[ -n "$IFAILED" ] && echo "Icarus失败:    $IFAILED"
```

- 记录：每个模块的通过/失败数
- 如果有失败 → Phase 3 分析修复
- 如果全部通过 → Phase 5（添加新测试）

### Phase 3: 分析与修复（有失败时）
对每个失败的测试：
1. **分析根因** — 读失败的测试代码和被测模块(Python/RTL)，定位问题
2. **制定方案** — 列出可选方案，选择最优（优先改实现，谨慎改测试）
3. **实现修复** — 修改代码（Python sim / SpinalHDL RTL / 测试）
4. **验证修复** — 单独运行该测试确认通过
5. **回归验证** — 运行全量测试确认无新增失败

修复原则：
- 先查 `docs/hardware_spec.md` 确认规格，以规格为准
- 实现 bug 改实现，测试 bug 改测试，规格歧义先澄清规格再改代码
- Python sim 和 RTL 行为不一致时，以规格为准，两边都要修
- 修改 RTL (SpinalHDL) 后需要重新生成 Verilog：`cd rtl && sbt "runMain pllu.GenerateVerilog" && cd ..`
- 每个修复独立 commit，commit message 说明根因和修复方式
- 忽略 `archive/` 目录

### Phase 4: 入库与记录
1. **commit** — 每个有意义的修复单独 commit 并 push
2. **PROGRESS.md** — 更新当前状态（简洁，遵守防膨胀规则）
3. **devlog/findings/** — 非显而易见的发现写入 `stepN-findings.md`
4. **devlog/methodology.md** — 有价值的方法论洞见追加记录

### Phase 5: 增加测试覆盖
当所有现有测试通过后：
1. 审查 `docs/test_coverage_matrix.md`（如存在）识别覆盖空白
2. 审查 `docs/hardware_spec.md` 中的边界条件和约束
3. 选择一个未充分覆盖的模块或场景，编写新测试，重点方向：
   - 边界值（溢出、零值、最大值）
   - 异常路径（NaN、非法输入、超时）
   - 多模块交互（DMA + MAC 双缓冲、Mesh 多跳路由）
   - 时序场景（反压、流水线气泡、仲裁竞争）
   - **Python sim 与 RTL 交叉验证**（同一场景两边对比）
4. 运行新测试确认通过
5. 运行全量回归确认无破坏
6. commit + push + 更新 PROGRESS.md

### Phase 6: 退出判断

如果满足以下**全部**条件，输出 `=== 验证循环完成 ===` 并**立即停止**（不再开始新一轮）:
1. 连续 3 轮全量回归全绿（Python + RTL双仿真器）
2. 本轮未新增任何测试或修复
3. 覆盖矩阵无新增缺口

如未满足，继续下一轮迭代。

> **重要**: 达到退出条件后必须停止，不要继续"再检查一轮"。更新 PROGRESS.md 后结束。

## 决策原则

- **不提问** — 遇到模糊情况自行判断，选择最安全的方案
- **规格优先** — `docs/hardware_spec.md` 是唯一真理来源
- **双层验证** — Python sim 和 RTL cocotb 都要跑，两者结果必须一致
- **双仿真器** — RTL cocotb 必须同时通过 Verilator 和 Icarus，两者都 PASS 才算通过
- **最小改动** — 不做不相关的重构或美化
- **先验证后声明** — 所有"已修复"必须有测试通过的证据
- **独立 commit** — 每个修复、每批新测试分别 commit，便于 bisect

## 环境信息

- Verilator 5.047, Icarus 12.0, sbt (SpinalHDL)
- RTL Verilog 在 `rtl/gen/` 目录
- cocotb 测试在 `test/cocotb_tests/` 目录
- Python sim 测试在 `sim/test/` 目录
- RTL cocotb 必须用两种仿真器跑：`SIM=verilator`（速度快，约 5× Icarus）和 `SIM=icarus`（兼容性好，捕获不同类型问题）
- 两种仿真器行为差异常见于：初始值处理（Verilator 默认 0，Icarus 为 x）、时序敏感逻辑、多驱动信号
