# Spec 2: RTL 计算+控制层修复 Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 修复 RTL 计算单元和 Sequencer 的 9 个问题（2×P0 + VecAlu/LUT流水线 + MAC脉动阵列重构 + 性能计数器/FIFO/stop机制 + ReduceUnit评估）

**Architecture:** SpinalHDL (Scala) 修改 → sbt run 生成 Verilog → cocotb 测试验证。大项（MAC重构）使用 V1/V2 双版本策略确保可回退。

**Tech Stack:** SpinalHDL (Scala/sbt), Verilog, cocotb, SymbiYosys

**Spec:** `docs/superpowers/specs/2026-03-21-full-repo-review-fixes-design.md` (Spec 2 部分)

---

## Chunk 1: P0 修复 + 小改进 (R1, R2, R6, R7, R8)

### Task 1: R1 — VEC_OP lane_mask 8-bit 修复

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala:527`

- [ ] **Step 1: 修复**

找到 VEC_OP 处理中的 lane_mask 赋值（约第 527 行）：
```scala
// 原: io.vec.laneMask := d.imm(7 downto 4).asBits.resize(8)
// 改为:
io.vec.laneMask := d.imm(11 downto 4).asBits
```

- [ ] **Step 2: 生成 Verilog 确认编译**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"
```

Expected: 无错误

- [ ] **Step 3: 提交**

```bash
git add rtl/src/main/scala/pllu/Sequencer.scala
git commit -m "fix(rtl): VEC_OP lane_mask extract full 8-bit from imm[11:4]"
```

### Task 2: R2 — ARGMAX/ARGMIN bubble 写冲突

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala:464-476`
- Test: `test/cocotb_tests/test_sequencer.py` (新增测试)

- [ ] **Step 1: 定位 argWritePending 处理逻辑**

读 `Sequencer.scala` 找到 `argWritePending` 的设置和使用位置（约第 464-476 行和第 550-554 行）。

- [ ] **Step 2: 重构 argWritePending 到 execute 块外部**

将 `when(argWritePending)` 块移到 execute 块（`when(running && !haltedReg && deValid && !flushNext && !isStalled)`）的外部，使其在 flush 周期就能执行：

```scala
// 放在 execute 块之后，独立处理
when(argWritePending) {
  regFile.io.writeEn   := True
  regFile.io.writeAddr := argWriteDst
  regFile.io.writeData := argWriteData
  argWritePending      := False
}
```

同时确保 execute 块内部不再处理 argWritePending。

- [ ] **Step 3: 生成 Verilog + 现有 cocotb 测试**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"
```

- [ ] **Step 4: 新增 cocotb 测试 — ARGMAX后紧接LOAD_IMM**

在 `test/cocotb_tests/test_sequencer.py` 添加测试：加载微程序 `REDUCE_OP(ARGMAX) → LOAD_IMM(R5, 42)`，验证 R5 最终为 42（不被吞掉）。

- [ ] **Step 5: 提交**

```bash
git add rtl/src/main/scala/pllu/Sequencer.scala test/cocotb_tests/test_sequencer.py
git commit -m "fix(rtl): ARGMAX/ARGMIN argWritePending no longer steals next instruction's register write"
```

### Task 3: R6 — 性能计数器区分

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala` (导出 io.stalled)
- Modify: `rtl/src/main/scala/pllu/PlluUnit.scala:405-426`

- [ ] **Step 1: Sequencer 导出 stalled 信号**

在 `Sequencer.scala` 的 `io` bundle 中添加：
```scala
val stalled = out Bool()
```

在逻辑中连接：
```scala
io.stalled := isStalled
```

- [ ] **Step 2: PlluUnit 修改 ctrAlive**

`PlluUnit.scala` 约第 424-426 行：
```scala
// 原: when(!seq.io.halted) { ctrAlive := ctrAlive + 1 }
// 改为:
when(!seq.io.halted && !seq.io.stalled) { ctrAlive := ctrAlive + 1 }
```

- [ ] **Step 3: 生成 Verilog + 提交**

```bash
git add rtl/src/main/scala/pllu/Sequencer.scala rtl/src/main/scala/pllu/PlluUnit.scala
git commit -m "fix(rtl): distinguish ctrAlive (active cycles only) from ctrCycles (all non-halt)"
```

### Task 4: R7 — MsgInterface RX FIFO 可配

**Files:**
- Modify: `rtl/src/main/scala/pllu/Config.scala` (新增 rxFifoDepth)
- Modify: `rtl/src/main/scala/pllu/MsgInterface.scala` (参数化 FIFO 深度)

- [ ] **Step 1: Config 新增参数**

`Config.scala` 的 `PlluConfig` case class 中添加 `rxFifoDepth: Int = 8`。ASIC 配置设为 16。

- [ ] **Step 2: MsgInterface 使用参数**

替换硬编码的 FIFO 深度为 `cfg.rxFifoDepth`。新增 `io.rxFifoAlmostFull` 输出。

- [ ] **Step 3: 生成 Verilog + 提交**

```bash
git add rtl/src/main/scala/pllu/Config.scala rtl/src/main/scala/pllu/MsgInterface.scala
git commit -m "feat(rtl): parameterize MsgInterface RX FIFO depth + almostFull signal"
```

### Task 5: R8 — PlluUnit stop 机制

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala` (新增 io.stop)
- Modify: `rtl/src/main/scala/pllu/PlluUnit.scala:577-581`

- [ ] **Step 1: Sequencer 新增 stop 端口和 STOPPED 状态**

```scala
val stop = in Bool()
```

当 `io.stop` 拉高且当前指令完成后，设置 `haltedReg := True`。通过 `io.start` 恢复。

- [ ] **Step 2: PlluUnit 连接 stop，清除 debugHalt workaround**

```scala
seq.io.stop := io.stop
// 删除: when(io.stop) { debugHalt := True }
```

- [ ] **Step 3: 生成 Verilog + 提交**

```bash
git add rtl/src/main/scala/pllu/Sequencer.scala rtl/src/main/scala/pllu/PlluUnit.scala
git commit -m "feat(rtl): clean stop mechanism for Sequencer, remove debugHalt workaround"
```

---

## Chunk 2: 时序优化 (R3, R4)

### Task 6: R3 — VecAlu 2 级流水线

**Files:**
- Modify: `rtl/src/main/scala/pllu/VecAlu.scala` (重构为 2 级)
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala` (VEC_OP stall 适配)
- Test: `test/cocotb_tests/test_vec_alu.py` (适配 2 周期延迟)

- [ ] **Step 1: 备份现有 VecAlu 逻辑**

理解当前纯组合逻辑结构（io.done := io.start）。

- [ ] **Step 2: 重构为 FSM**

```scala
val sIdle :: sS0 :: sS1 :: Nil = SpinalEnum()
val state = RegInit(sIdle)

// S0: 锁存输入，执行运算
when(state === sIdle && io.start) {
  // 锁存 opcode, inputA, inputB, laneMask
  state := sS0
}
when(state === sS0) {
  // s0_result 由组合逻辑计算（所有 FP16 运算在此周期）
  // 锁存到 s1 寄存器
  state := sS1
}
when(state === sS1) {
  // 应用 lane_mask, NaN 处理, 输出结果
  io.done := True
  state := sIdle
}
io.busy := state =/= sIdle
```

- [ ] **Step 3: Sequencer VEC_OP 适配**

确保 Sequencer 在 VEC_OP 执行后设置 `stallWait` 等待 `io.vec.done`，而非假设单周期完成。检查当前 Sequencer 是否已经有 `waitVec` stall 类型。

- [ ] **Step 4: 生成 Verilog**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"
```

- [ ] **Step 5: 适配 cocotb 测试**

`test/cocotb_tests/test_vec_alu.py` 中所有测试需要适配 2 周期延迟（等待 done 信号而非同周期读取结果）。

- [ ] **Step 6: 运行 cocotb 测试**

- [ ] **Step 7: 提交**

```bash
git add rtl/src/main/scala/pllu/VecAlu.scala rtl/src/main/scala/pllu/Sequencer.scala test/cocotb_tests/test_vec_alu.py
git commit -m "perf(rtl): VecAlu 2-stage pipeline for 500MHz timing closure"
```

### Task 7: R4 — LutUnit 3 级流水线

**Files:**
- Modify: `rtl/src/main/scala/pllu/LutUnit.scala`
- Test: `test/cocotb_tests/test_lut_unit.py`

- [ ] **Step 1: 重构为 3 级 FSM**

```
IDLE → CYC0(fp16_sub) → CYC1(fp16_mul×2 + readSync) → CYC2(interpolation + output) → IDLE
```

在 CYC0 和 CYC1 之间插入寄存器打断组合路径。

- [ ] **Step 2: 生成 Verilog + 适配 cocotb 测试**

- [ ] **Step 3: 提交**

```bash
git add rtl/src/main/scala/pllu/LutUnit.scala test/cocotb_tests/test_lut_unit.py
git commit -m "perf(rtl): LutUnit 3-stage pipeline for 500MHz timing closure"
```

---

## Chunk 3: MAC 脉动阵列重构 (R5 — 最大项)

### Task 8: 保留 MacArrayV1

**Files:**
- Rename: `rtl/src/main/scala/pllu/MacArray.scala` → 保留为 V1

- [ ] **Step 1: 复制现有 MacArray 为 V1**

```bash
cp rtl/src/main/scala/pllu/MacArray.scala rtl/src/main/scala/pllu/MacArrayV1.scala
```

修改 V1 文件中的类名为 `MacArrayV1`。

- [ ] **Step 2: Config 添加 macVersion 参数**

`Config.scala`:
```scala
macVersion: Int = 2  // 1=Phase1简化, 2=脉动阵列
```

- [ ] **Step 3: PlluUnit 根据 config 选择版本**

```scala
val mac = if (cfg.macVersion == 1) new MacArrayV1(cfg) else new MacArrayV2(cfg)
```

- [ ] **Step 4: 提交**

```bash
git add rtl/src/main/scala/pllu/MacArrayV1.scala rtl/src/main/scala/pllu/Config.scala
git commit -m "refactor(rtl): preserve MacArrayV1 as rollback, add macVersion config"
```

### Task 9: MacArrayV2 — PE 阵列 + 基本 FSM

**Files:**
- Create: `rtl/src/main/scala/pllu/MacArrayV2.scala`

- [ ] **Step 1: 定义 PE 模块**

```scala
class MacPe extends Component {
  val io = new Bundle {
    val weightIn  = in SInt(16 bits)
    val actIn     = in SInt(16 bits)
    val accumIn   = in SInt(32 bits)
    val accumOut  = out SInt(32 bits)
    val precision = in Bits(2 bits)
    val clearAccum = in Bool()
  }
  // 乘加逻辑
}
```

- [ ] **Step 2: 定义 MacArrayV2 顶层 + FSM**

实现 `IDLE → LOAD_WEIGHT → COMPUTE → DEQUANT → DONE` FSM。
权重缓冲：内部 8 组寄存器暂存从 L1 时隙读取的权重。

- [ ] **Step 3: 实现 int32ToFp16 CLZ 优化**

```scala
def clz32(x: UInt): UInt = { /* 分治法 */ }
def int32ToFp16(x: SInt): Bits = { /* CLZ + 桶形移位 + 舍入 */ }
```

- [ ] **Step 4: 实现权重双缓冲**

两组 8×8 权重寄存器，activeBuf 标志切换。

- [ ] **Step 5: 生成 Verilog 确认编译**

- [ ] **Step 6: 提交**

```bash
git add rtl/src/main/scala/pllu/MacArrayV2.scala
git commit -m "feat(rtl): MacArrayV2 8x8 systolic array with weight double-buffering"
```

### Task 10: MacArrayV2 — Sequencer 适配 + PlluUnit 集成

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala` (MAC_START 驱动序列)
- Modify: `rtl/src/main/scala/pllu/PlluUnit.scala` (V2 连线)

- [ ] **Step 1: Sequencer MAC_START 适配**

MAC_START 执行时发出 `mac.start` + `mac.kCount` + `mac.precision`，然后进入 stall 等待 `mac.done`。

- [ ] **Step 2: PlluUnit 连线**

将 L1 SRAM 的 MAC 时隙读数据连接到 `mac.weightData/inputData`。

- [ ] **Step 3: 生成 Verilog + 提交**

### Task 11: MacArrayV2 — cocotb 测试适配

**Files:**
- Modify: `test/cocotb_tests/test_mac_array.py`

- [ ] **Step 1: 适配现有 MAC cocotb 测试到 V2 接口**

修改测试中的信号名和时序预期（多周期 FSM 而非单周期）。

- [ ] **Step 2: 新增 k_count > 1 的脉动测试**

- [ ] **Step 3: 运行测试**

- [ ] **Step 4: V1 回退验证**

设置 `macVersion=1`，重新生成 Verilog，运行基本 MAC cocotb 测试确认 V1 仍然工作。

- [ ] **Step 5: 提交**

```bash
git add test/cocotb_tests/test_mac_array.py rtl/src/main/scala/pllu/PlluUnit.scala
git commit -m "test(rtl): adapt MAC cocotb tests for V2 systolic array + V1 regression"
```

---

## Chunk 4: ReduceUnit 评估 + 文档 (R9)

### Task 12: R9 — ReduceUnit 时序评估

**Files:**
- Read: `rtl/gen/ReduceUnit.v`
- Create: `devlog/findings/reduce-timing-eval.md`

- [ ] **Step 1: 生成 Verilog 并评估**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"
# 使用 yosys 做基本综合评估
yosys -p "read_verilog rtl/gen/ReduceUnit.v; synth; stat" 2>&1 | tail -20
```

- [ ] **Step 2: 记录评估结论到 devlog**

无论结果如何，记录到 `devlog/findings/reduce-timing-eval.md`。

- [ ] **Step 3: 如需流水线则实施（条件性）**

若关键路径超过 2ns，在树形归约第 2-3 级之间插入寄存器。

- [ ] **Step 4: 提交**

### Task 13: hardware_spec.md 更新 (Spec 2 部分)

**Files:**
- Modify: `docs/hardware_spec.md`

- [ ] **Step 1: 更新**
- VecAlu 延迟: "1周期" → "2周期"
- LutUnit 延迟: "2周期" → "3周期"
- MacArray: 更新为脉动阵列描述
- alive_counter: 更新语义为"活跃周期计数"
- 版本号: v2.0 → v2.1

- [ ] **Step 2: 提交**

```bash
git add docs/hardware_spec.md
git commit -m "docs: hardware_spec.md v2.1 — VecAlu/LUT/MAC/alive_counter spec changes"
```

### Task 14: 最终验证

- [ ] **Step 1: 全量 Verilog 生成**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"
```

- [ ] **Step 2: 形式验证**

```bash
cd /root/gaojian/working/pllu-chip/test/formal
sby -f sequencer_fsm.sby
```

Expected: PASS

- [ ] **Step 3: 更新 PROGRESS.md**
