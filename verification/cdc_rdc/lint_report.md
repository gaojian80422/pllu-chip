# Lint 检查报告

**运行时间**: 2026-04-01  
**工具**: Verilator 5.047  
**脚本**: `test/lint/run_lint.sh`  
**RTL 目录**: `rtl/gen/*.v`

---

## 汇总

| 类别 | 数量 |
|------|------|
| PASS | 35 |
| FAIL (waived) | 11 |
| SKIP | 9 |
| 总计扫描 | 55 |

**实际 Lint 违例**: 0（所有 11 个 FAIL 均为 DECLFILENAME waiver，见下文）

---

## PASS 模块列表（35个）

AsyncFifo, Axi4ToAxiLite4, AxiCdcBridge, AxiInterconnect, AxiLite4SimpleArbiter,
BarrierTree, DmaController, FeedbackMux, GlobalCtrl, GpioCtrl, InterruptCtrl,
L1Sram, L2Sram, LutUnit, MacArray, MacArrayV1, MacArrayV2, MeshInterconnect,
MmioDecoder, MsgFifo, PlluDebugBridge, PriorityQueue, ReduceUnit, RiscvSram,
SdController, SeqDecode, SeqLoopStack, SeqRegFile, SpiFlashCtrl, Sync2FF,
TempAlert, TimerCtrl, UartCtrl, VecAlu, Watchdog

---

## SKIP 模块列表（9个）

以下模块被 `run_lint.sh` 明确跳过：

| 模块 | 跳过原因 |
|------|---------|
| `*Sim` 变体（AxiInterconnectSim, BarrierTreeSim, DmaControllerSim, GlobalCtrlSim, L2SramSim, RiscvSramSim, WatchdogSim） | 仿真专用封装，含非综合构造 |
| `litedram*` | 第三方 LiteDRAM IP，不做 lint |
| `HandshakeSync` | 第三方/特殊模块，单独豁免 |

---

## FAIL 模块及 Waiver 说明（11个）

所有 11 个失败模块的错误类型均为：

```
%Warning-DECLFILENAME: 文件名与 MODULE 名不匹配
```

### 根因分析

SpinalHDL 生成多文件时，将共享子模块（如 `RoundRobinArbiter`、`BarrierTree`、`MsgFifo_4` 等）**内联写入**顶层文件，导致一个 `.v` 文件中包含多个 module 定义，且顶层名之外的 module 名与文件名不一致。

这是 SpinalHDL 代码生成的**已知行为**，不是设计错误。

### 详细 Waiver 表

| 模块文件 | 报错 module 名 | Waiver 理由 |
|---------|--------------|------------|
| `DmaRequestArbiter.v` | `RoundRobinArbiter` | SpinalHDL 内联子模块 |
| `MsgInterface.v` | `MsgFifo_4` | SpinalHDL 参数化实例内联 |
| `PlluAsicTop.v` | `PlluSocCore` | SoC 顶层含内联子模块 |
| `PlluCluster.v` | `BarrierTree` | 集群级内联 |
| `PlluFpgaTop.v` | `PlluSocCore` | FPGA 顶层含内联子模块 |
| `PlluL2Bridge.v` | `RoundRobinArbiter` | L2 桥含仲裁器内联 |
| `PlluSimTop.v` | `PlluSocCore` | 仿真顶层含内联子模块 |
| `PlluUnit.v` | `MsgInterface` | PLLU 单元含消息接口内联 |
| `PulseSync.v` | `Sync2FF` | PulseSync 依赖 Sync2FF，SpinalHDL 将依赖模块内联 |
| `RiscvSubsystem.v` | `AxiLite4SimpleArbiter` | RISC-V 子系统含仲裁器内联 |
| `Sequencer.v` | `SeqDecode` | 序列器含解码器内联 |

### Waiver 决策

**结论**: 全部 11 个 DECLFILENAME 警告予以豁免（WAIVED）。

**依据**:
1. 所有报错均为 SpinalHDL 代码生成的结构性特征，与设计逻辑无关
2. 受影响模块的功能正确性已由 RTL cocotb 测试验证（362 tests PASS）
3. 实际综合工具（Synopsys DC / Cadence Genus）不依赖文件名与 module 名一致性
4. 如需商业 lint 工具（SpyGlass/Questa Lint），可通过 `waive -rule DECLFILENAME` 统一豁免

---

## CDC 检查结果

**工具**: `test/lint/check_cdc.py`  
**结果**: 1 个警告（已分析为误报，WAIVED）

```
WARN: PlluFpgaTop.v: multi-clock(clk_core, clk_dram, clk_io) without sync module
```

### 分析

`PlluFpgaTop.v` 是 81933 行的完全展开文件，包含 `DmaController` 和 `AxiCdcBridge` 的实例化。
CDC 同步模块（AsyncFifo、HandshakeSync）以**模块实例**形式存在于 DmaController 和 AxiCdcBridge 内部，
而 `check_cdc.py` 脚本在文件顶层扫描同步模块**名称字符串**，
DmaController/AxiCdcBridge 实例名中不包含 `AsyncFifo` 等字符串，导致误报。

**Waiver**: PlluFpgaTop.v 的多时钟域信号确实通过 DmaController（AsyncFifo）和 AxiCdcBridge（HandshakeSync）进行正确同步，脚本局限性导致误判。

---

## RDC 检查结果

**工具**: `test/lint/check_rdc.py`  
**结果**: PASS（无违例）

```
RDC check: OK
```

---

## Signoff 结论

| 检查项 | 工具 | 结果 | 说明 |
|--------|------|------|------|
| Lint (DECLFILENAME) | Verilator 5.047 | WAIVED × 11 | SpinalHDL 生成特性，非设计错误 |
| Lint (其他 Warning) | Verilator 5.047 | PASS | 35 模块无其他警告 |
| CDC 直连检测 | check_cdc.py | WAIVED × 1 | 脚本误报，已人工确认同步策略正确 |
| RDC 异步复位 | check_rdc.py | PASS | 无多复位域混用问题 |

**最终状态**: Lint/CDC/RDC Signoff PASS（含合理 waiver）
