# RT-RTL-FP16 Sequencer RAW Check Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在 Sequencer.scala 加 RAW dependency check, 让 DMA write 后立即读同 addr 的 VEC_OP 等待 1 cycle, 解决 RT-RTL-FP16 LN1 bias ADD stale γ 问题, 让 RTL fullsim cos>0.99 + max_diff<0.5.

**Architecture:** Sequencer 锁存最近 1 个写方向 DMA (DRAM→L1 dir==0, L2→L1 dir==2) 的 dst word range (lastDmaWriteWordLo/Hi/Valid). 在 normal exec path 检查当前指令是否读 L1 (VEC_OP/LOAD_L1*/MAC_START/LUT/REDUCE/POP) 且 src1/src2 word 是否落在 range, 若是 → set stallRawHazard 1 cycle 强制 bubble. 不动 DmaController.io.done, 不动 L1Sram starvation 阈值 4.

**Tech Stack:** SpinalHDL 1.10 (Scala 2.12, sbt), Verilator 5.x, cocotb 1.8, pytest, numpy.

---

## File Structure

| 文件 | 改动 | 责任 |
|---|---|---|
| `rtl/src/main/scala/pllu/Sequencer.scala` | Modify | 加 lastDmaWriteValid/Lo/Hi + stallRawHazard regs + hazardHit 计算 |
| `rtl/gen/Sequencer.v` | Generated | sbt 重生成 |
| `rtl/gen/PlluFullSimTop.v` | Generated | sbt 重生成 (Sequencer 是 sub-component) |
| `test/cocotb_tests/test_sequencer.py` | (回归) | 默认行为不应 break |
| `devlog/findings/step155-rt-rtl-fp16-sequencer-raw-check.md` | Create | finding 记录结果 |

不改: DmaController.scala, L1Sram.scala, L1SramDualPort.scala, MacArrayV2.scala, VecAlu.scala.

---

## Chunk 1: RTL 改动

### Task 1: 在 Sequencer.scala state regs 段加 RAW check 寄存器

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala:88-94` (dmaOutstanding 之后追加)

- [ ] **Step 1: 在 `dmaOutstanding` 寄存器声明之后追加 RAW check regs**

定位 `Sequencer.scala:94` (`val dmaOutstanding = Reg(UInt(4 bits)) init(0)`), 在其后追加:

```scala
// RT-RTL-FP16 (Step 155) RAW dependency check.
// 锁存最近 1 个写方向 DMA 的 dst word range. 仅 DRAM→L1 (dir==0) 和 L2→L1 (dir==2) track.
// DMA_WAIT 解 stall 后下一 cycle 若执行的指令读 L1 + word overlap, 强制 1-cycle bubble,
// 让 mem.write commit 完全可见, 避免 mem.readSync 拿 stale data (Step 148 root cause).
val lastDmaWriteValid  = Reg(Bool()) init(False)
val lastDmaWriteWordLo = Reg(UInt(16 bits)) init(0)
val lastDmaWriteWordHi = Reg(UInt(16 bits)) init(0)
val stallRawHazard     = Reg(Bool()) init(False)
```

- [ ] **Step 2: 修改 `isStalled` 包含 stallRawHazard**

定位 `Sequencer.scala:81`:
```scala
val isStalled     = stallWait =/= 0 || l1LoadPending || l1StorePending
```

改为:
```scala
val isStalled     = stallWait =/= 0 || l1LoadPending || l1StorePending || stallRawHazard
```

- [ ] **Step 3: 在 `start` 复位块加初始化**

定位 `Sequencer.scala:311` (`dmaOutstanding := 0`), 之后追加:
```scala
    lastDmaWriteValid := False
    stallRawHazard    := False
```

### Task 2: DMA_REQ 入队时锁存 dst word range

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala:858-865` (DMA_REQ 块尾追加)

- [ ] **Step 1: 在 `when(d.isDmaReq)` 块尾追加 lastDmaWrite 锁存**

定位 `Sequencer.scala:858-865`:
```scala
    when(d.isDmaReq) {
      io.dma.req       := True
      io.dma.srcOffset := (src1Val.asUInt.resize(16) << 4).resize(20)
      io.dma.dstAddr   := (src2Val.asUInt.resize(16) << 4).resize(20)
      io.dma.length    := d.imm(9 downto 0)
      io.dma.baseSel   := d.imm(11 downto 10)
      io.dma.direction := d.imm(13 downto 12)
    }
```

改为:
```scala
    when(d.isDmaReq) {
      io.dma.req       := True
      io.dma.srcOffset := (src1Val.asUInt.resize(16) << 4).resize(20)
      io.dma.dstAddr   := (src2Val.asUInt.resize(16) << 4).resize(20)
      io.dma.length    := d.imm(9 downto 0)
      io.dma.baseSel   := d.imm(11 downto 10)
      io.dma.direction := d.imm(13 downto 12)
      // RT-RTL-FP16 (Step 155): 写方向 DMA 锁存 dst word range
      // dir == 0 (DRAM→L1) 或 dir == 2 (L2→L1) 是写 L1
      val dirIsWriteToL1 = (d.imm(13 downto 12) === U"2'b00") ||
                           (d.imm(13 downto 12) === U"2'b10")
      when(dirIsWriteToL1) {
        val dstWord = src2Val.asUInt.resize(16)            // src2Val 已是 word index
        val lenWord = d.imm(9 downto 0).resize(16)
        lastDmaWriteValid  := True
        lastDmaWriteWordLo := dstWord
        lastDmaWriteWordHi := (dstWord + lenWord - 1).resize(16)
      }
    }
```

- [ ] **Step 2: DMA_REQ_2D 同理处理**

定位 `Sequencer.scala:868-874`:
```scala
    when(d.isDmaReq2d) {
      io.dma.req2d     := True
      io.dma.dst2dVal  := dstVal.asUInt.resize(16)
      io.dma.srcOffset := (src1Val.asUInt.resize(16) << 4).resize(20)
      io.dma.dstAddr   := (src2Val.asUInt.resize(16) << 4).resize(20)
      io.dma.imm2d     := d.imm
    }
```

追加 (块尾):
```scala
    when(d.isDmaReq2d) {
      io.dma.req2d     := True
      io.dma.dst2dVal  := dstVal.asUInt.resize(16)
      io.dma.srcOffset := (src1Val.asUInt.resize(16) << 4).resize(20)
      io.dma.dstAddr   := (src2Val.asUInt.resize(16) << 4).resize(20)
      io.dma.imm2d     := d.imm
      // RT-RTL-FP16 (Step 155): 2D DMA 写方向锁存 dst word range (粗粒度: 用 dst2dVal 单行长度)
      // direction 在 DmaController 内继承 latchedDir, 这里用 imm2d 高位估算
      // 保守: 仅当 imm2d(13 downto 12) 直接编码 dir 时才锁存
      val dir2d = d.imm(13 downto 12)
      val dirIsWriteToL1 = (dir2d === U"2'b00") || (dir2d === U"2'b10")
      when(dirIsWriteToL1) {
        val dstWord = src2Val.asUInt.resize(16)
        val lenWord = d.imm(9 downto 0).resize(16)  // 单行 word 数
        lastDmaWriteValid  := True
        lastDmaWriteWordLo := dstWord
        lastDmaWriteWordHi := (dstWord + lenWord - 1).resize(16)
      }
    }
```

**注**: DMA_REQ_2D direction encoding 与 1D 一致 (imm[13:12]), 但 RT-RTL-FP16 主要 hit 在 1D LN bias 加载, 2D 路径覆盖是保险.

### Task 3: SwapBuffer 清 lastDmaWriteValid

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala:877-879`

- [ ] **Step 1: 在 `when(d.isSwapBuffer)` 块尾追加清 valid**

定位 `Sequencer.scala:877-879`:
```scala
    when(d.isSwapBuffer) {
      io.dma.swap := True
    }
```

改为:
```scala
    when(d.isSwapBuffer) {
      io.dma.swap := True
      // RT-RTL-FP16 (Step 155): swap 后旧 phys 不再有效, 清 RAW track
      lastDmaWriteValid := False
    }
```

### Task 4: hazardHit 计算 + stallRawHazard 触发

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala` (新逻辑插入位置: `dmaOutstanding 增减` 之后, 即 line 332 附近)

- [ ] **Step 1: 在 dmaOutstanding 增减块之后追加 RAW hazard 计算**

定位 `Sequencer.scala:331` (`dmaOutstanding := dmaOutstanding - 1` 的 `}` 之后, line 332 之前). 追加:

```scala
  // ==================== RT-RTL-FP16 (Step 155) RAW Hazard Check ====================
  // 当前 deValid 指令若读 L1 + 读 word 落在最近 DMA 写 range, 强制 1-cycle bubble.
  // readsL1: 对 L1 发起读的 op (排除已经走两阶段 pipeline 的 LOAD_L1* 因为它们用 stallWait
  //   且数据 latch 在 l1LoadGrantPend, 不会 race; 但 VEC_OP/MAC_START/LUT_EXEC/REDUCE_OP
  //   通过 macRdReq 立即触发 mem.readSync, 这才是 race source).
  val readsL1Direct = d.isVecOp || d.isMacStart || d.isLutExec || d.isReduceOp ||
                      d.isLoadL1 || d.isLoadL1R || d.isLoadL1V || d.isPop
  // 读 word index. VEC_OP/MAC_START 用 src1Val/src2Val 作为 aAddr/bAddr (word).
  // LOAD_L1* 用 src1Val + imm 或 src1Val + src2Val (16-bit aligned).
  // 取 src1Val/src2Val 各自做 overlap, 粗粒度但安全.
  val rawReadWord1 = src1Val.asUInt.resize(16)
  val rawReadWord2 = src2Val.asUInt.resize(16)
  val rawInRange1 = lastDmaWriteValid &&
                    rawReadWord1 >= lastDmaWriteWordLo &&
                    rawReadWord1 <= lastDmaWriteWordHi
  val rawInRange2 = lastDmaWriteValid &&
                    rawReadWord2 >= lastDmaWriteWordLo &&
                    rawReadWord2 <= lastDmaWriteWordHi
  val rawHazardHit = readsL1Direct && (rawInRange1 || rawInRange2)

  // 默认 stallRawHazard 1 cycle 后自清
  when(stallRawHazard) {
    stallRawHazard := False
  }

  // 在 normal exec path 触发 (deValid + 非 stall + hazard hit)
  when(running && !haltedReg && deValid && !flushNext && !isStalled && rawHazardHit) {
    stallRawHazard    := True
    lastDmaWriteValid := False  // 清, 防止后续重复 stall
  }
```

**注**: 这块逻辑放在 `// ==================== 14-bit 符号扩展 ====================` (line 333) 之前. SpinalHDL `when` 后赋值是 last-assignment-wins, `stallRawHazard` 在 self-clear 之后被 set 覆盖 → 仍是 1 cycle bubble.

### Task 5: 编译生成 Verilog

- [ ] **Step 1: 运行 sbt 重生成 Verilog**

```bash
cd /root/gaojian/working/pllu-chip/rtl
sbt "runMain pllu.GenerateVerilog"
```

预期: ~6-7 min, 输出 `rtl/gen/Sequencer.v`, `rtl/gen/PlluFullSimTop.v` 等.

- [ ] **Step 2: 验证 Sequencer.v 包含新 reg**

```bash
grep -c "lastDmaWriteValid\|stallRawHazard\|rawHazardHit" /root/gaojian/working/pllu-chip/rtl/gen/Sequencer.v
```

预期: > 0 (新 signal 出现在 Verilog).

- [ ] **Step 3: Commit RTL + 生成 Verilog**

```bash
cd /root/gaojian/working/pllu-chip
git add rtl/src/main/scala/pllu/Sequencer.scala rtl/gen/
git commit -m "$(cat <<'EOF'
fix(rtl): RT-RTL-FP16 Step 155 — Sequencer RAW check 方案 E 实施

锁存最近 1 个写方向 DMA (dir==0/2) 的 dst word range, deValid 时若读 L1
+ src1/src2 word overlap → set stallRawHazard 1 cycle bubble.
不改 DmaController.io.done, 不动 L1Sram starvation 阈值 4.

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

---

## Chunk 2: 验证 — 单模块回归 + fullsim

### Task 6: cocotb Sequencer 单模块回归

**Files:**
- Run: `test/cocotb_tests/test_sequencer.py`, `test_sequencer_extended.py`

- [ ] **Step 1: 重 build verilator (Sequencer top)**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
make SIM=verilator TOPLEVEL=Sequencer MODULE=test_sequencer 2>&1 | tail -50
```

预期: tests pass (默认行为不变, lastDmaWriteValid init=False, stallRawHazard init=False, rawHazardHit 不触发因为没 DMA → 空 range).

- [ ] **Step 2: 跑 extended**

```bash
make SIM=verilator TOPLEVEL=Sequencer MODULE=test_sequencer_extended 2>&1 | tail -50
```

预期: PASS.

### Task 7: cocotb DmaController + L1Sram 单模块回归

- [ ] **Step 1: DmaController**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
make SIM=verilator TOPLEVEL=DmaController MODULE=test_dma_controller 2>&1 | tail -30
```

预期: PASS (不改 DmaController, 行为不变).

- [ ] **Step 2: L1Sram**

```bash
make SIM=verilator TOPLEVEL=L1Sram MODULE=test_l1_sram 2>&1 | tail -30
```

预期: PASS (不改 L1Sram).

- [ ] **Step 3: L1SramDualPort**

```bash
make SIM=verilator TOPLEVEL=L1SramDualPort MODULE=test_l1_sram 2>&1 | tail -30
```

(若 module 名/test 名映射不同, 跳过. 主要是 L1Sram dual port 用 L1SramDualPort.scala, 默认 fullsim 不用.)

### Task 8: sim/test/ 全套回归

- [ ] **Step 1: 跑 sim/test + compiler/tests**

```bash
cd /root/gaojian/working/pllu-chip
unset PYTHONPATH
source compiler/.venv311/bin/activate
python -m pytest sim/test/ compiler/tests/pytest/ -x --tb=short 2>&1 | tail -30
```

预期: 1825+ pass (sim 层不走 RTL, 不应受影响).

### Task 9: RTL fullsim 验证

**Files:**
- Run: `test/cocotb_tests/test_model_rtl.py`

- [ ] **Step 1: build PlluFullSimTop verilator**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
rm -rf sim_build_PlluFullSimTop
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl 2>&1 | tee /tmp/step155-fullsim.txt | tail -100
```

预期: build ~30min, fullsim ~50min. 输出包含 `cos_vs_sim_ref` 与 `max_diff`.

- [ ] **Step 2: 验收标准**

检查 `/tmp/step155-fullsim.txt`:

| 指标 | Step 146 | Step 155 期望 |
|---|---|---|
| RTL fullsim cos vs sim ref | 0.5298 | **> 0.99** |
| max_diff | 3.50 | **< 0.5** |
| Hang | None | None (fullsim 完整跑完 layer 0) |
| pc=234 LN1 ADD bit-exact | DIFF (β missed) | OK |

```bash
grep -E "cos_vs|max_diff|hang|HANG|FAIL|PASS" /tmp/step155-fullsim.txt | tail -20
```

- [ ] **Step 3: 失败 → 立即 revert + 转方案 F**

若 cos < 0.95 或 hang:
```bash
cd /root/gaojian/working/pllu-chip
git revert HEAD --no-edit
# 重生 Verilog + rebuild
cd rtl && sbt "runMain pllu.GenerateVerilog"
cd ../test/cocotb_tests && rm -rf sim_build_PlluFullSimTop
# 转方案 F: L1Sram readSync forward DMA write data (见 design doc Section 4)
```

---

## Chunk 3: finding + commit

### Task 10: 写 finding step155

**Files:**
- Create: `devlog/findings/step155-rt-rtl-fp16-sequencer-raw-check.md`

- [ ] **Step 1: finding 模板**

```markdown
---
name: Step 155 RT-RTL-FP16 ★ 闭环 — Sequencer 端精准 RAW dependency check 实施 PASS
description: 方案 E 实施 (Sequencer.scala 加 lastDmaWriteValid + stallRawHazard 1-cycle bubble), fullsim cos > 0.99 + max_diff < 0.5, RT-RTL-FP16 / RT-FFN-2/3/4 全部关闭. Step 148 锁定的 pc=234 LN1 bias ADD stale γ 修复.
type: project
---

# Step 155 / RT-RTL-FP16 ★ 闭环 — 方案 E Sequencer RAW check 实施 PASS

## 实施摘要

- Sequencer.scala 加 lastDmaWriteValid/Lo/Hi (16-bit word range) + stallRawHazard reg
- DMA_REQ/REQ_2D 写方向 (dir==0 DRAM→L1, dir==2 L2→L1) 入队时锁存 dst word range
- normal exec path: deValid 时若 readsL1Direct (VEC_OP/MAC_START/LUT/REDUCE/LOAD_L1*) + src1/src2 word overlap → set stallRawHazard 1 cycle bubble, 然后清 valid
- SwapBuffer 清 lastDmaWriteValid (旧 phys 不再有效)
- 不改 DmaController.io.done, 不改 L1Sram starvation 阈值 4

## 验证结果

| 测试 | Step 146 | Step 155 |
|---|---|---|
| RTL fullsim cos vs sim ref | 0.5298 | <填实际> |
| max_diff | 3.50 | <填实际> |
| Hang | None | None |
| sim/test/ + compiler/tests | PASS | PASS |
| cocotb Sequencer | PASS | PASS |
| cocotb DmaController | PASS | PASS |
| cocotb L1Sram | PASS | PASS |

## P0/P1 状态更新

| 阻塞 | 状态 |
|---|---|
| RT-SIM-1 | ✅ Step 142 闭环 |
| RT-FULLSIM-HANG | ✅ Step 146 关闭 |
| **RT-RTL-FP16** | **✅ Step 155 关闭** |
| **RT-FFN-2/3/4** | **✅ Step 155 关闭** |
```

(文档跑完 fullsim 后填实际数据.)

- [ ] **Step 2: 更新 PROGRESS.md**

把 RT-RTL-FP16 / RT-FFN-2/3/4 从 P1 改为 ✅, 移到 DONE.md.

### Task 11: 终 commit + push

- [ ] **Step 1: commit finding + PROGRESS**

```bash
cd /root/gaojian/working/pllu-chip
git add devlog/findings/step155-rt-rtl-fp16-sequencer-raw-check.md PROGRESS.md DONE.md 2>/dev/null
git commit -m "$(cat <<'EOF'
docs(findings): RT-RTL-FP16 ★ Step 155 闭环 — Sequencer RAW check 方案 E PASS

fullsim cos > 0.99, max_diff < 0.5, pc=234 LN1 bias ADD bit-exact.
RT-RTL-FP16 / RT-FFN-2/3/4 全部关闭.

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

- [ ] **Step 2: push**

```bash
git push origin master
```

---

## Notes

- **不允许 trial-and-error**: 若 fullsim 跑出来 cos<0.95 或 hang, 立即 revert HEAD, 不再尝试调参. 转方案 F (L1Sram readSync forward DMA write data, 见 design doc Section 4).
- **不允许动 starvation 阈值 4**: Step 146 sweet spot, 任何调整都触发 PC 958-965 hang (Step 149/151/152 已验证三次).
- **不允许动 DmaController.io.done 时序**: 同上.
- **每 commit 必须可独立测试**: RTL 改 + Verilog 重生 共 1 commit; finding + PROGRESS 1 commit.
