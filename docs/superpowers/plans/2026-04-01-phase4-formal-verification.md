# Phase 4: 形式验证扩展 实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 从现有 12 模块 BMC 基础扩展到系统化属性集，建立属性登记表，对高优先级模块补齐 safety/liveness/protocol/data integrity 四类属性。

**Architecture:** 属性通过 SpinalHDL `GenerateVerilogFormal.scala` 生成嵌入 Verilog（现有模式）或通过独立 SVA bind 文件补充。SymbiYosys 作为验证引擎，z3/boolector 双 solver。新增属性优先使用 BMC，关键 safety 属性尝试 induction。

**Tech Stack:** SymbiYosys, z3, boolector, SpinalHDL (Scala 2.12), SystemVerilog Assertions (SVA)

**Spec 文档:** `docs/superpowers/specs/2026-04-01-verification-compiler-roadmap-design.md` Phase 4 章节

---

## 现有基础（实现前必读）

### 已验证的 12 模块

| 模块 | .sby 路径 | 深度 | Solver | 已有属性 |
|------|----------|------|--------|---------|
| Watchdog | test/formal/watchdog.sby | 20 | boolector | counter ≤ max, timeout 条件 |
| SeqLoopStack | test/formal/seq_loop_stack.sby | 20 | z3 | depth ≤ 3, overflow 检测 |
| MsgFifo | test/formal/msg_fifo.sby | 15 | z3 | count ≤ 4, full/empty 一致 |
| AsyncFifo | test/formal/async_fifo.sby | 20 | z3 | gray-code 一致, count ≤ 4 |
| BarrierTree | test/formal/barrier_tree.sby | 30 | z3 | released sticky, arrived 单调 |
| InterruptCtrl | test/formal/interrupt_ctrl.sby | 20 | boolector | IRQ ↔ (pending & enable) |
| L1Timeslot | test/formal/l1_timeslot.sby | 20 | z3 | 时隙调度, grant 互斥 |
| DmaFsm | test/formal/dma_fsm.sby | 25 | z3 | queue ≤ depth, IDLE+empty → !busy |
| AxiInterconnect | test/formal/axi_interconnect.sby | 20 | boolector | FSM 状态互斥 |
| SequencerFsm | test/formal/sequencer_fsm.sby | 25 | boolector | FSM 属性 |
| PlluUnit | test/formal/pllu_unit.sby | 10 | boolector | L1 grant 互斥, 双缓冲, PC 范围 |
| PlluCluster | test/formal/pllu_cluster.sby | 10 | boolector | 调试地址解码互斥 |

### 关键文件

| 文件 | 职责 |
|------|------|
| `test/formal/*.sby` | SymbiYosys 配置（12 个） |
| `rtl/gen/formal/*.v` | 生成的带属性 Verilog（18 个） |
| `rtl/src/main/scala/pllu/GenerateVerilogFormal.scala` | SpinalHDL 形式验证生成器 |
| `docs/test_guide.md:160-173` | 形式验证运行指南 |

### 属性生成模式

属性嵌入在 SpinalHDL 生成的 Verilog 中（`ifdef FORMAL` 块）：
```verilog
`ifdef FORMAL
  reg f_past_valid;
  initial f_past_valid = 0;
  always @(posedge clk) f_past_valid <= 1;
  always @(*) if (!f_past_valid) assume(reset);
  always @(posedge clk) if (f_past_valid && !reset) assert(property);
`endif
```

### Spec 要求的属性（vs 已有）

| 模块 | Spec 要求 | 已有 | 缺口 |
|------|----------|------|------|
| Sequencer | PC 范围, loop stack, stall 释放, 寄存器一致 | PC, loop stack, FSM | stall liveness, 寄存器一致 |
| DMA | 队列不溢出, 请求不丢, 完成 1:1, AXI 合规 | 队列, idle | 请求不丢, 完成匹配 |
| L1/L2 | 无双写, 双缓冲隔离, 仲裁无饥饿 | grant 互斥, 时隙, 双缓冲 | 显式双缓冲隔离恒等 |
| Barrier | mask 正确, timeout 触发 | released sticky, arrived 单调 | mask 验证, timeout 精确 |
| MMIO/AXI | handshake 完整, 无悬挂 | FSM 互斥 | valid/ready 不悬挂 |
| ReduceUnit | 数据完整 | 无 | **全部缺失** |
| CDC | pulse 不丢, FIFO 正确 | AsyncFifo 有 | pulse sync 缺失 |

---

## 文件结构

| 操作 | 路径 | 职责 |
|------|------|------|
| 新建 | `formal/coverage_matrix.md` | 属性登记表（全部模块×属性×状态） |
| 新建 | `test/formal/props/sequencer_liveness.sv` | Sequencer stall 释放 liveness |
| 新建 | `test/formal/props/dma_completion.sv` | DMA 请求-完成 1:1 匹配 |
| 新建 | `test/formal/props/l1_double_buffer.sv` | L1 双缓冲隔离恒等式 |
| 新建 | `test/formal/props/barrier_timeout.sv` | Barrier timeout 精确触发 |
| 新建 | `test/formal/reduce_unit.sby` | ReduceUnit BMC 配置 |
| 修改 | `test/formal/sequencer_fsm.sby` | 增加 liveness 任务 |
| 修改 | `test/formal/dma_fsm.sby` | 增加 completion 属性 |
| 新建 | `scripts/run_formal_all.py` | 形式验证批量运行 + 报告 |

---

## Chunk 1: 属性登记表 + 批量运行脚本

### Task 1: 创建属性登记表

**Files:**
- Create: `formal/coverage_matrix.md`

- [ ] **Step 1: 创建属性登记表**

Create `formal/coverage_matrix.md`:

```markdown
# PLLU-T1 形式验证属性登记表

## 属性分类

| 类别 | 含义 | 缩写 |
|------|------|------|
| Safety | 坏事永远不会发生 | S |
| Liveness | 好事最终会发生 | L |
| Protocol | 接口协议合规 | P |
| Data Integrity | 数据路径正确 | D |

## 属性清单

### Sequencer（高优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| SEQ-S1 | PC ∈ [0, IRAM_SIZE) | S | BMC | 10 | proven | pllu_unit.sby |
| SEQ-S2 | loop stack depth ≤ 3 | S | BMC | 20 | proven | seq_loop_stack.sby |
| SEQ-S3 | loop stack overflow 检测 | S | BMC | 20 | proven | seq_loop_stack.sby |
| SEQ-S4 | FSM 状态互斥 | S | BMC | 25 | proven | sequencer_fsm.sby |
| SEQ-L1 | stall 在有限周期内释放 | L | BMC | - | TODO | — |
| SEQ-D1 | 寄存器写入值与指令语义一致 | D | — | — | deferred | — |

### DMA Controller（高优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| DMA-S1 | 队列不溢出 (count ≤ depth) | S | BMC | 25 | proven | dma_fsm.sby |
| DMA-S2 | IDLE + empty → !busy | S | BMC | 25 | proven | dma_fsm.sby |
| DMA-L1 | 每个请求在有限周期内完成 | L | BMC | - | TODO | — |
| DMA-P1 | 完成脉冲与请求 1:1 对应 | P | BMC | - | TODO | — |

### L1/L2 SRAM（高优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| L1-S1 | grant 互斥 (1-hot) | S | BMC | 20 | proven | l1_timeslot.sby |
| L1-S2 | 时隙调度正确 | S | BMC | 20 | proven | l1_timeslot.sby |
| L1-S3 | 双缓冲 addr[15] XOR active_buf 隔离 | S | BMC | 10 | proven | pllu_unit.sby |
| L1-S4 | 双缓冲隔离恒等（显式） | S | BMC | - | TODO | — |

### Barrier（中优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| BAR-S1 | released 信号 sticky | S | BMC | 30 | proven | barrier_tree.sby |
| BAR-S2 | arrived 单调递增 | S | BMC | 30 | proven | barrier_tree.sby |
| BAR-L1 | timeout 在配置周期数内触发 | L | BMC | - | TODO | — |
| BAR-S3 | 未参与 PLLU (mask=0) 不被阻塞 | S | BMC | - | TODO | — |

### MMIO/AXI 互联（中优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| AXI-S1 | FSM 状态互斥 | S | BMC | 20 | proven | axi_interconnect.sby |
| AXI-P1 | valid/ready handshake 不悬挂 | P | BMC | - | TODO | — |

### AsyncFifo / CDC（中优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| CDC-S1 | gray-code 指针一致 | S | BMC | 20 | proven | async_fifo.sby |
| CDC-S2 | element count ≤ depth | S | BMC | 20 | proven | async_fifo.sby |
| CDC-D1 | 读出顺序 == 写入顺序 | D | BMC | - | TODO | — |

### MsgFifo（中优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| MSG-S1 | count ≤ depth | S | BMC | 15 | proven | msg_fifo.sby |
| MSG-S2 | full/empty 标志一致 | S | BMC | 15 | proven | msg_fifo.sby |

### ReduceUnit（中优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| RED-D1 | SUM/PREFIX_SUM 数据完整 | D | BMC | - | TODO | — |
| RED-S1 | CUSTOM opcode 不产生未定义状态 | S | BMC | - | TODO | — |

### 其他已验证

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| WDG-S1 | counter ≤ max | S | BMC | 20 | proven | watchdog.sby |
| INT-S1 | IRQ ↔ (pending & enable) | S | BMC | 20 | proven | interrupt_ctrl.sby |
| CLU-S1 | 调试地址解码互斥 | S | BMC | 10 | proven | pllu_cluster.sby |

## Assume 清单

所有 .sby 配置共享以下 assume：
- 初始 reset 有效（f_past_valid 第一拍）
- 时钟单调递增
- 输入信号在 reset 解除后才有效

## 统计

- **Total properties**: XX proven + YY TODO
- **High priority modules**: Sequencer, DMA, L1/L2
- **Last updated**: 2026-04-01
```

- [ ] **Step 2: Commit**

```bash
mkdir -p formal
git add formal/coverage_matrix.md
git commit -m "docs: 形式验证属性登记表——12 模块已有属性 + TODO 缺口清单"
```

### Task 2: 形式验证批量运行脚本

**Files:**
- Create: `scripts/run_formal_all.py`

- [ ] **Step 1: 创建批量运行脚本**

```python
#!/usr/bin/env python3
"""形式验证批量运行 + 报告生成。

Usage:
    python scripts/run_formal_all.py              # 运行全部
    python scripts/run_formal_all.py --module dma  # 运行单个模块
"""
import argparse
import json
import subprocess
import sys
import time
from pathlib import Path

FORMAL_DIR = Path(__file__).resolve().parent.parent / "test" / "formal"


def find_sby_files(module_filter: str = "") -> list[Path]:
    """查找 .sby 配置文件"""
    files = sorted(FORMAL_DIR.glob("*.sby"))
    if module_filter:
        files = [f for f in files if module_filter in f.stem]
    return files


def run_sby(sby_path: Path) -> dict:
    """运行单个 SymbiYosys 任务"""
    cmd = ["sby", "-f", str(sby_path)]
    start = time.time()
    result = subprocess.run(cmd, cwd=FORMAL_DIR, capture_output=True, text=True)
    elapsed = time.time() - start

    # 解析结果
    passed = result.returncode == 0
    return {
        "module": sby_path.stem,
        "passed": passed,
        "elapsed_s": round(elapsed, 1),
        "returncode": result.returncode,
    }


def main():
    parser = argparse.ArgumentParser(description="形式验证批量运行")
    parser.add_argument("--module", default="", help="过滤模块名")
    parser.add_argument("--report", default="regression_results/formal_report.json",
                        help="报告输出路径")
    args = parser.parse_args()

    sby_files = find_sby_files(args.module)
    if not sby_files:
        print("未找到 .sby 文件")
        sys.exit(1)

    print(f"找到 {len(sby_files)} 个形式验证任务")
    results = []

    for sby in sby_files:
        print(f"  运行 {sby.stem}...", end=" ", flush=True)
        r = run_sby(sby)
        results.append(r)
        status = "PASS" if r["passed"] else "FAIL"
        print(f"{status} ({r['elapsed_s']}s)")

    # 汇总
    passed = sum(1 for r in results if r["passed"])
    failed = sum(1 for r in results if not r["passed"])
    total_time = sum(r["elapsed_s"] for r in results)

    print(f"\n{'='*40}")
    print(f"  PASS: {passed}  FAIL: {failed}  总耗时: {total_time:.1f}s")

    if failed > 0:
        print("  失败模块:")
        for r in results:
            if not r["passed"]:
                print(f"    - {r['module']}")

    # 保存报告
    report_path = Path(args.report)
    report_path.parent.mkdir(parents=True, exist_ok=True)
    report_path.write_text(json.dumps({
        "timestamp": time.strftime("%Y-%m-%dT%H:%M:%S"),
        "total": len(results),
        "passed": passed,
        "failed": failed,
        "total_elapsed_s": total_time,
        "results": results,
    }, indent=2, ensure_ascii=False))
    print(f"  报告: {report_path}")

    sys.exit(0 if failed == 0 else 1)


if __name__ == "__main__":
    main()
```

- [ ] **Step 2: 验证脚本可运行（需要 sby 已安装）**

Run: `python scripts/run_formal_all.py --module watchdog 2>&1 | tail -5`
Expected: PASS（或提示 sby 未找到，取决于环境）

如果 sby 不可用，验证脚本至少不崩溃（graceful error）。

- [ ] **Step 3: Commit**

```bash
git add scripts/run_formal_all.py
git commit -m "feat: 形式验证批量运行脚本——自动运行全部 .sby + 生成 JSON 报告"
```

---

## Chunk 2: 扩展高优先级模块属性

### Task 3: Sequencer stall liveness 属性

**Files:**
- Create: `test/formal/props/sequencer_liveness.sv`
- Modify: `test/formal/sequencer_fsm.sby`（添加 bind 文件）

- [ ] **Step 1: 读取 Sequencer 生成的 Verilog 了解信号名**

Read: `rtl/gen/formal/SequencerFsm.v`（或对应文件）

找到：
- stall 信号名
- PC 信号名
- FSM 状态信号名
- 时钟和复位信号名

- [ ] **Step 2: 创建 liveness 属性文件**

Create `test/formal/props/sequencer_liveness.sv`:

```systemverilog
// Sequencer stall liveness: stall 在有限周期内释放
// 属性 ID: SEQ-L1
//
// 策略: BMC 验证。如果 stall 被断言，在 MAX_STALL_CYCLES 内必须释放。
// MAX_STALL_CYCLES 需根据最慢路径（DMA 完成、MAC 多周期）设定。

module sequencer_liveness_props (
    input wire clk,
    input wire reset,
    input wire stall,           // 需要替换为实际信号名
    input wire [15:0] pc        // 需要替换为实际信号名
);

`ifdef FORMAL
    parameter MAX_STALL_CYCLES = 100;  // 根据硬件最大延迟设定

    reg [7:0] stall_counter;

    initial stall_counter = 0;

    always @(posedge clk) begin
        if (reset) begin
            stall_counter <= 0;
        end else if (stall) begin
            stall_counter <= stall_counter + 1;
            // Liveness: stall 不超过 MAX_STALL_CYCLES
            assert (stall_counter < MAX_STALL_CYCLES);
        end else begin
            stall_counter <= 0;
        end
    end
`endif

endmodule
```

注意：实际信号名需要实现者从 Verilog 确认后替换。

- [ ] **Step 3: 修改 sequencer_fsm.sby 添加属性文件**

在 .sby 的 `[files]` 段添加属性文件引用，在 `[script]` 段添加 bind 语句。

- [ ] **Step 4: 运行验证**

Run: `cd test/formal && sby -f sequencer_fsm.sby`

- [ ] **Step 5: 更新 coverage_matrix.md**

将 SEQ-L1 状态从 TODO 更新为 proven/bounded。

- [ ] **Step 6: Commit**

```bash
git add test/formal/props/sequencer_liveness.sv test/formal/sequencer_fsm.sby formal/coverage_matrix.md
git commit -m "formal: Sequencer stall liveness 属性 (SEQ-L1) — BMC 验证"
```

### Task 4: DMA 请求-完成匹配属性

**Files:**
- Create: `test/formal/props/dma_completion.sv`
- Modify: `test/formal/dma_fsm.sby`

- [ ] **Step 1: 读取 DMA 生成的 Verilog 了解信号**

Read: `rtl/gen/formal/DmaController.v`

找到：请求信号、完成信号、队列计数器。

- [ ] **Step 2: 创建 DMA completion 属性**

```systemverilog
// DMA 请求-完成 1:1 匹配
// 属性 ID: DMA-P1
//
// 策略: 跟踪 pending 请求计数。每次请求 +1，每次完成 -1。
// 计数永远 ≥ 0（不多完成），且有限周期内回到 0（不漏完成）。

module dma_completion_props (
    input wire clk,
    input wire reset,
    input wire req_valid,      // 请求有效信号
    input wire req_ready,      // 请求就绪信号
    input wire done_pulse      // 完成脉冲信号
);

`ifdef FORMAL
    reg [3:0] pending_count;

    initial pending_count = 0;

    always @(posedge clk) begin
        if (reset) begin
            pending_count <= 0;
        end else begin
            case ({req_valid & req_ready, done_pulse})
                2'b10: pending_count <= pending_count + 1;  // 新请求
                2'b01: pending_count <= pending_count - 1;  // 完成
                default: pending_count <= pending_count;     // 无变化或同时
            endcase
        end
    end

    // Safety: pending 不为负（不多完成）
    always @(posedge clk) begin
        if (!reset) assert (pending_count < 8);  // 不超过队列深度
    end

    // Safety: done_pulse 不在 pending=0 时断言
    always @(posedge clk) begin
        if (!reset && done_pulse) assert (pending_count > 0);
    end
`endif

endmodule
```

- [ ] **Step 3: 集成到 dma_fsm.sby**

- [ ] **Step 4: 运行验证 + 更新 coverage_matrix.md**

- [ ] **Step 5: Commit**

```bash
git add test/formal/props/dma_completion.sv test/formal/dma_fsm.sby formal/coverage_matrix.md
git commit -m "formal: DMA 请求-完成 1:1 匹配属性 (DMA-P1) — BMC 验证"
```

### Task 5: L1 双缓冲隔离显式属性

**Files:**
- Create: `test/formal/props/l1_double_buffer.sv`

- [ ] **Step 1: 读取 PlluUnit formal Verilog**

Read: `rtl/gen/formal/PlluUnitFormal.v` — 找到双缓冲相关信号（active_buf, addr[15]）

- [ ] **Step 2: 创建双缓冲隔离属性**

核心属性: 当 active_buf=0 时，计算读 addr[15]=0，DMA 写 addr[15]=1（反之亦然）。

- [ ] **Step 3: 集成到 pllu_unit.sby + 验证**

- [ ] **Step 4: Commit**

```bash
git add test/formal/props/l1_double_buffer.sv test/formal/pllu_unit.sby formal/coverage_matrix.md
git commit -m "formal: L1 双缓冲隔离恒等属性 (L1-S4) — BMC 验证"
```

---

## Chunk 3: 中优先级模块 + 集成

### Task 6: Barrier timeout 精确触发属性

**Files:**
- Create: `test/formal/props/barrier_timeout.sv`

- [ ] **Step 1: 读取 BarrierTree formal Verilog**

- [ ] **Step 2: 创建 timeout 属性**

核心: 当未全部到达且经过 timeout_threshold 周期后，timeout 错误信号断言。

- [ ] **Step 3: 集成 + 验证 + 更新 coverage_matrix.md**

- [ ] **Step 4: Commit**

```bash
git add test/formal/props/barrier_timeout.sv test/formal/barrier_tree.sby formal/coverage_matrix.md
git commit -m "formal: Barrier timeout 精确触发属性 (BAR-L1) — BMC 验证"
```

### Task 7: Induction 尝试——关键 safety 属性

**目标**: 对已有的 BMC-proven safety 属性尝试 induction 证明（无界证明）。

- [ ] **Step 1: 选择候选属性**

优先选择状态空间小的模块：
- SEQ-S2: loop stack depth ≤ 3 (SeqLoopStack)
- MSG-S1: MsgFifo count ≤ depth
- WDG-S1: Watchdog counter ≤ max

- [ ] **Step 2: 修改 .sby 添加 prove 任务**

在 .sby 中添加 `[tasks]` 段，包含 `bmc` 和 `prove` 两个任务：

```
[tasks]
bmc
prove

[options]
bmc: mode bmc
bmc: depth 20
prove: mode prove
prove: depth 20
```

- [ ] **Step 3: 运行 prove 任务**

Run: `cd test/formal && sby -f seq_loop_stack.sby prove`

如果 prove 通过 → 无界证明成功！
如果 prove 失败 → 记录原因，保留 BMC 结果。

- [ ] **Step 4: 更新 coverage_matrix.md（BMC → proven-induction 或保留 BMC）**

- [ ] **Step 5: Commit**

```bash
git add test/formal/*.sby formal/coverage_matrix.md
git commit -m "formal: safety 属性 induction 尝试——loop stack + MsgFifo + Watchdog"
```

### Task 8: 最终集成 + PROGRESS.md

- [ ] **Step 1: 运行全部形式验证**

Run: `python scripts/run_formal_all.py`
Expected: 全部 PASS

- [ ] **Step 2: 统计属性覆盖**

从 coverage_matrix.md 统计：
- proven 属性数量
- TODO 属性数量
- induction 成功数量

- [ ] **Step 3: 更新 PROGRESS.md**

在 Phase 3 状态行之后添加：
```
- **Phase 4 形式验证扩展**: 属性登记表(XX proven + YY TODO)、Sequencer liveness + DMA completion + L1 双缓冲 + Barrier timeout 新属性、induction 尝试、批量运行脚本
```

- [ ] **Step 4: 运行全量测试无回退**

Run: `python -m pytest sim/test/ compiler/tests/pytest/ -v --tb=short -q | tail -5`

- [ ] **Step 5: Commit**

```bash
git add PROGRESS.md formal/coverage_matrix.md
git commit -m "chore: 更新 PROGRESS.md — Phase 4 形式验证扩展完成"
```

---

## 注意事项

### SVA bind 模式

独立属性文件通过 SymbiYosys 的 `[files]` 段引入，然后在 `[script]` 段用 `bind` 或 `hierarchy -check` 关联。具体语法：

```
[files]
props/sequencer_liveness.sv

[script]
read -formal props/sequencer_liveness.sv
...
```

### 信号名适配

所有 SVA 属性文件中的信号名是示例。实现者必须：
1. 读取对应模块的 `rtl/gen/formal/*.v` 文件
2. 找到实际信号名（可能有 SpinalHDL 前缀如 `io_` 或 `_zz_`）
3. 替换属性文件中的信号名

### SymbiYosys 可用性

如果 `sby` 命令不可用，Task 3-7 的验证步骤会失败。在这种情况下：
- 仍然创建属性文件和 .sby 配置
- 在 coverage_matrix.md 中标注为 "pending verification"
- 脚本能 graceful 处理 sby 不可用的情况

### BMC 深度设定

- Safety 属性：20-50 cycles
- Liveness 属性：根据理论上界设定（如 MAX_STALL_CYCLES=100）
- 如果深度不够 → 增加深度重跑
- 如果深度过大导致超时 → 降低深度，标注为 bounded
