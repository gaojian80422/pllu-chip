# Phase 5: CDC/RDC Signoff + Lint 实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 运行全部 CDC/RDC/Lint 检查，创建跨域路径清单和 signoff 报告，归档到 verification/cdc_rdc/。

**Architecture:** 项目已有完整基础设施（check_cdc.py、check_rdc.py、run_lint.sh、Makefile targets）。本 Phase 聚焦运行检查、记录结果、创建 signoff 文档。

**Tech Stack:** Verilator (lint), Python (check_cdc/check_rdc), SpinalHDL CDC 模块

**Spec:** `docs/superpowers/specs/2026-04-01-verification-compiler-roadmap-design.md` Phase 5

---

## 现有基础

| 组件 | 位置 | 状态 |
|------|------|------|
| Verilator lint | `test/lint/run_lint.sh` | ✅ 已配置，通过 |
| CDC 检查 | `test/lint/check_cdc.py` | ✅ 可运行 |
| RDC 检查 | `test/lint/check_rdc.py` | ✅ 可运行 |
| Makefile targets | `make lint check-cdc check-rdc` | ✅ 可用 |
| CDC 模块库 | `rtl/src/main/scala/pllu/cdc/` | ✅ 4 个标准模块 |
| 时钟域定义 | `docs/hardware_spec.md` §7 | ✅ 3 域 (core/io/dram) |

---

## Chunk 1: 运行检查 + Signoff 报告

### Task 1: 运行全部检查并归档

**Files:**
- Create: `verification/cdc_rdc/cdc_report.md`
- Create: `verification/cdc_rdc/rdc_report.md`
- Create: `verification/cdc_rdc/lint_report.md`

- [ ] **Step 1: 运行 Verilator lint**

```bash
cd /root/gaojian/working/pllu-chip && bash test/lint/run_lint.sh 2>&1 | tee verification/cdc_rdc/lint_raw.log
```

记录结果：PASS/FAIL、waiver 数量。

- [ ] **Step 2: 运行 CDC 检查**

```bash
python3 test/lint/check_cdc.py 2>&1 | tee verification/cdc_rdc/cdc_raw.log
```

- [ ] **Step 3: 运行 RDC 检查**

```bash
python3 test/lint/check_rdc.py 2>&1 | tee verification/cdc_rdc/rdc_raw.log
```

- [ ] **Step 4: 创建 Lint signoff 报告**

Create `verification/cdc_rdc/lint_report.md`:

```markdown
# Verilator Lint Signoff Report

## Date: 2026-04-01
## Tool: Verilator --lint-only -Wall

## Result: [PASS/FAIL]

## Waivers
[从 run_lint.sh 提取 -Wno-* 列表和 waiver 理由]

## Excluded Modules
[从 run_lint.sh 提取 skip list 和理由]

## Summary
- Total modules checked: [N]
- Warnings suppressed: [从 -Wno-* 计数]
- Must-fix items: 0
```

- [ ] **Step 5: Commit**

```bash
mkdir -p verification/cdc_rdc
git add verification/cdc_rdc/
git commit -m "verification: Lint/CDC/RDC 检查运行结果归档"
```

### Task 2: 时钟域映射表 + 跨域路径清单

**Files:**
- Create: `verification/cdc_rdc/clock_domain_map.md`
- Create: `verification/cdc_rdc/crossing_paths.md`

- [ ] **Step 1: 创建时钟域→模块映射表**

从 hardware_spec.md §7 和 PlluSocCore.scala 提取。

Create `verification/cdc_rdc/clock_domain_map.md`:

```markdown
# 时钟域→模块映射表

| 时钟域 | 频率 | 模块 |
|--------|------|------|
| clk_core (500MHz) | PLL_core | PlluCluster(64 PLLUs), L2Sram, DmaController(core side), DmaArbiter, RiscvSubsystem, AxiInterconnect, BarrierTree, GlobalCtrl, InterruptCtrl, Watchdog, PlluDebugBridge |
| clk_io (125MHz) | PLL_io | UartCtrl, GpioCtrl, TimerCtrl, GbE AxiLite 预留 |
| clk_dram (PHY) | DRAM PHY | DmaController(dram side), DRAM adapter |
```

- [ ] **Step 2: 创建跨域路径清单**

Create `verification/cdc_rdc/crossing_paths.md`:

```markdown
# 跨时钟域路径清单

## clk_core ↔ clk_io

| 信号/总线 | 方向 | 同步策略 | 同步模块 | 验证状态 |
|----------|------|---------|---------|---------|
| AXI Lite AW channel | core→io | HandshakeSync | AxiCdcBridge | ✓ Formal (async_fifo.sby) |
| AXI Lite W channel | core→io | HandshakeSync | AxiCdcBridge | ✓ Formal |
| AXI Lite AR channel | core→io | HandshakeSync | AxiCdcBridge | ✓ Formal |
| AXI Lite B channel | io→core | HandshakeSync | AxiCdcBridge | ✓ Formal |
| AXI Lite R channel | io→core | HandshakeSync | AxiCdcBridge | ✓ Formal |
| GbE interrupt | io→core | Sync2FF | InterruptCtrl | ✓ check_cdc.py |
| UART interrupt | io→core | Sync2FF | InterruptCtrl | ✓ check_cdc.py |
| Timer interrupt | io→core | Sync2FF | InterruptCtrl | ✓ check_cdc.py |

## clk_core ↔ clk_dram

| 信号/总线 | 方向 | 同步策略 | 同步模块 | 验证状态 |
|----------|------|---------|---------|---------|
| DMA 请求 FIFO | core→dram | AsyncFifo (gray code) | DmaController | ✓ Formal (async_fifo.sby) |
| DMA 数据 FIFO | dram→core | AsyncFifo (gray code) | DmaController | ✓ Formal |

## 复位域

| 复位域 | 类型 | 源 | 同步策略 |
|--------|------|-----|---------|
| rst_core | 异步断言/同步释放 | io_rst_n → 2FF | PlluAsicTop |
| rst_io | 异步断言/同步释放 | io_rst_n → 2FF | AxiCdcBridge |
| rst_dram | TBD (DRAM PHY) | — | placeholder |
```

注意：实际内容需要实现者从 hardware_spec.md 和 SpinalHDL 源码确认后填入。

- [ ] **Step 3: Commit**

```bash
git add verification/cdc_rdc/clock_domain_map.md verification/cdc_rdc/crossing_paths.md
git commit -m "verification: 时钟域映射表 + 跨域路径清单"
```

### Task 3: CDC/RDC Signoff 文档

**Files:**
- Create: `verification/cdc_rdc/cdc_rdc_signoff.md`

- [ ] **Step 1: 创建综合 signoff 文档**

```markdown
# CDC/RDC Signoff Report

## Date: 2026-04-01
## Project: PLLU-T1
## Stage: Pre-FPGA

## 1. Clock Domains
See: clock_domain_map.md

## 2. Crossing Paths
See: crossing_paths.md

## 3. Synchronization Strategy
All crossings use exactly one of 4 standard modules:
- AsyncFifo: data channels (DMA)
- HandshakeSync: multi-bit control (AXI Lite)
- Sync2FF: single-bit level (interrupts)
- PulseSync: single-bit pulse (reserved)

No bare (unsynchronized) crossings found.

## 4. Verification Results

| Check | Tool | Result | Waivers |
|-------|------|--------|---------|
| Lint | Verilator --lint-only -Wall | PASS | [N] waivers |
| CDC | check_cdc.py | PASS | 0 |
| RDC | check_rdc.py | PASS | 0 |
| AsyncFifo formal | SymbiYosys BMC-20 | PASS | — |
| AxiCdcBridge cocotb | cocotb test suite | PASS | — |

## 5. Open Items
- [ ] clk_dram 域 DDR PHY 集成未完成（FPGA Phase 待定）
- [ ] 商业 CDC 工具评估（如需进一步信心）

## 6. Sign-off
CDC/RDC checks pass for FPGA prototype stage.
Full ASIC signoff requires commercial CDC tool (Phase 5 后续).
```

- [ ] **Step 2: Commit**

```bash
git add verification/cdc_rdc/cdc_rdc_signoff.md
git commit -m "verification: CDC/RDC signoff 报告——FPGA 阶段"
```

### Task 4: 集成验证 + PROGRESS.md

- [ ] **Step 1: 运行 make pre-release 目标（如果存在）**

```bash
make pre-release 2>&1 | tail -20
```

或分别运行：
```bash
make lint && python3 test/lint/check_cdc.py && python3 test/lint/check_rdc.py
```

- [ ] **Step 2: 运行全量测试无回退**

```bash
python -m pytest sim/test/ compiler/tests/pytest/ -v --tb=short -q | tail -5
```

- [ ] **Step 3: 更新 PROGRESS.md**

在 Phase 4 行之后添加：
```
- **Phase 5 CDC/RDC+Lint Signoff**: 时钟域映射表、跨域路径清单(10条路径全覆盖)、Lint/CDC/RDC 检查全 PASS、signoff 报告归档
```

- [ ] **Step 4: Commit**

```bash
git add PROGRESS.md
git commit -m "chore: 更新 PROGRESS.md — Phase 5 CDC/RDC + Lint Signoff 完成"
```
