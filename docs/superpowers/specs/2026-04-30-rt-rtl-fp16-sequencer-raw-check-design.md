# RT-RTL-FP16 — Sequencer 端 RAW Dependency Check (方案 E)

- 日期: 2026-04-30
- 任务: RT-RTL-FP16 (P1 长期任务)
- 关联 finding: step148-rt-rtl-fp16-investigation.md, step152-step151-revert-rt-rtl-fp16-deadlock.md
- master 起点: acf2e1c3 (Step 152 revert 后 stable)

## 1. 背景与 root cause

Step 146 fullsim PASS, RTL 与 sim 参考 `cos=0.5298, max_diff=3.50` 仍残留. Step 148 锁定首发散在 `pc=234 LN1 bias ADD VEC_OP R5,R5,R12,0`:

- `pc=225-226` DMA_REQ + DMA_WAIT 加载 γ 到 `L1[2320]` (word).
- `pc=228` VEC_OP MUL: `R5 = (x-μ)/σ × γ`.
- `pc=231-232` DMA_REQ + DMA_WAIT 加载 β 到 `L1[2320]` (覆盖 γ).
- `pc=233` MOVE R12,R12 (NOP).
- `pc=234` VEC_OP ADD: `R5 += L1[2320]`. **RTL 此处读到 stale γ, 而非 β**.

Trace 直接证据 (Step 148): `[trace pc=233] raw_phys_word_2320 = γ; [trace pc=234] raw_phys_word_2320 = β`. ref - RTL ≡ β bit-exact, 表明 RTL 计算了 `R5 += γ` 而非 `R5 += β`.

机理: DmaController.io.done 在 DMA write 完成后立即 fire, Sequencer 在同 cycle dmaOutstanding-1 → 解 DMA_WAIT stall → 下一 cycle 取 VEC_OP. VEC_OP READ 阶段 macRdReq=True, mem.readSync 1-cycle latency → 锁存 vecBLo. **但 mem.write 与 mem.readSync 之间存在 1 cycle race window**, vecBLo 锁存的是 stale γ.

## 2. 修复方向 vs 死锁循环

Step 149/151/152 三次尝试在 io.done 端加 1-cycle pad (DmaController.DONE→WAIT_COMMIT) 或调整 L1Sram seqStarveCnt 阈值 (4→16), **全部触发 fullsim hang at PC 958-965**. 原因: Step 146 starvation guard (阈值 4) 与 sharedSlot DMA 抢占形成的精细 slot-6 dance, **任何无条件 1-cycle pad 都改变 grant pattern**, 致 sequencer 永远拿不到 slot 6 grant 死锁.

结论: 修复必须**不改 io.done 时序、不调 starvation 阈值、不改 L1Sram 仲裁**.

## 3. 方案 E1: Sequencer 端精准 RAW check (推荐)

### 3.1 核心思路

仅在**真正有 RAW 风险**时插入 1-cycle bubble:

1. Sequencer 锁存最近 1 个**写方向 DMA** 的 dst addr range (start word, end word, valid).
2. DMA_WAIT 解 stall 的下一 cycle, 即将 fetch 第一条指令时, 判断该指令是否会读 L1, 若读 addr range 与 lastDmaWrite range 有 overlap → 强制 1-cycle bubble.
3. Bubble 后清 lastDmaWriteValid, 后续指令不再触发 (避免错误 stall).

99% 的 DMA_WAIT 后续指令 (LOAD_IMM, MAC_CONFIG, ADD/SUB) 不读 L1 或读不同 addr, 不触发 bubble. 只有 LN bias ADD 这类立即 consume 同 addr 的 pattern 触发 1 cycle pad. 因此 slot pattern 几乎不变, 不会触发 starvation guard 死锁.

### 3.2 RTL 改动 (Sequencer.scala 内, 单文件)

#### 3.2.1 新增 state regs

```scala
// RT-RTL-FP16 RAW check (Step 155)
// 锁存最近写方向 DMA 的 dst word range.
// 写方向 = direction(0) DRAM→L1 或 direction(2) L2→L1.
val lastDmaWriteValid    = Reg(Bool()) init(False)
val lastDmaWriteWordLo   = Reg(UInt(16 bits)) init(0)  // start word index (incl)
val lastDmaWriteWordHi   = Reg(UInt(16 bits)) init(0)  // end   word index (incl)

// RAW hazard stall — 1 cycle bubble
val stallRawHazard = Reg(Bool()) init(False)
```

#### 3.2.2 DMA_REQ 入队时锁存 dst range

在 `when(d.isDmaReq)` 块尾追加:

```scala
// 仅写方向 (DRAM→L1: dir==0; L2→L1: dir==2) 才锁存
val dirIsWrite = d.imm(13 downto 12) === U"2'b00" || d.imm(13 downto 12) === U"2'b10"
when(dirIsWrite) {
  // dstAddr 是 byte addr (src2Val << 4), word index = >> 4 → 即 src2Val 本身
  val dstWord = src2Val.asUInt.resize(16)
  val lenWord = d.imm(9 downto 0).resize(16)
  lastDmaWriteValid  := True
  lastDmaWriteWordLo := dstWord
  lastDmaWriteWordHi := (dstWord + lenWord - 1).resize(16)
}
```

DMA_REQ_2D 同理处理 (基于 dst2dVal + imm2d 长度).

#### 3.2.3 DMA_WAIT 解 stall 后下一 cycle hazard check

不能直接在 stall 退出 cycle 加 bubble (stallWait 转移 是组合状态). 改为: 在 `running && !haltedReg && deValid && !flushNext && !isStalled` (新指令执行 cycle), 判断当前指令是否读 L1 + addr 是否 overlap lastDmaWrite range:

```scala
// 当前指令读 L1 的 word addr (若读 L1)
val readsL1 = d.isVecOp || d.isLoadL1 || d.isLoadL1R || d.isLoadL1V ||
              d.isMacStart || d.isLutExec || d.isReduceOp || d.isPop
// 读地址 (word index). 不同 op 读不同寄存器组合, 取最严格的 overlap 估算 (覆盖 src1/src2/dst).
// VEC_OP 读 src1Val/src2Val (aAddr/bAddr); MAC_START 读 src1Val/src2Val.
// 这里粗粒度: 取 src1Val 与 src2Val 各自 word, 都做 overlap check.
val readWord1 = src1Val.asUInt.resize(16)
val readWord2 = src2Val.asUInt.resize(16)
def inRange(w: UInt) = lastDmaWriteValid &&
  w >= lastDmaWriteWordLo && w <= lastDmaWriteWordHi

val hazardHit = readsL1 && (inRange(readWord1) || inRange(readWord2))

when(running && !haltedReg && deValid && !flushNext && !isStalled && hazardHit) {
  stallRawHazard := True
  lastDmaWriteValid := False  // 清, 防止后续重复 stall
}

// 1 cycle 后自动清 stallRawHazard
when(stallRawHazard) {
  stallRawHazard := False
}
```

`isStalled` 加上 `|| stallRawHazard`:

```scala
val isStalled = stallWait =/= 0 || l1LoadPending || l1StorePending || stallRawHazard
```

#### 3.2.4 lastDmaWriteValid 清空时机

- DMA_REQ 入队 (新 desc) → 覆盖 (上面已实现).
- hazardHit fire → 清 (上面已实现).
- SwapBuffer (双缓冲翻转, 旧 phys 不再有效) → 清 (保险). 在 `when(d.isSwapBuffer)` 加 `lastDmaWriteValid := False`.
- 复位 → 清 (init).

不必清的场景: 第二条 DMA_WAIT (lastDmaWriteValid 仍指向最近 1 desc, 即第二 desc 的 range; first desc 已被覆盖, 不再 track, 可接受).

### 3.3 不动的部分

- DmaController.scala: 不动 (io.done 时序保持).
- L1Sram.scala: 不动 (starvation 阈值 4 保持, slot 仲裁不变).
- L1SramDualPort.scala: 不动.
- 其他模块: 不动.

### 3.4 风险评估

| 风险 | 评估 | 缓解 |
|------|------|------|
| stallRawHazard 误触发, 性能下降 | 仅 LN bias 类 pattern 命中 (<1% 指令) | trace 验证命中频次 |
| 漏检, 仍有 stale read | readsL1 op 列表覆盖 RAW 高危场景 (VEC_OP/LOAD_L1_V/MAC_START) | trace 验证 pc=234 修复 |
| 与 starvation guard 交互 hang | bubble 仅 1-2 cycle, 不持续 stall slot 6 | fullsim 验证 |
| sim/test 回归 | sim 层不走 RTL 路径, 不受影响 | pytest 回归 |
| cocotb 单模块回归 | 加新 reg 不改原有接口/行为, 默认值 0 | cocotb 单模块 PASS |

### 3.5 验证计划

1. **sim/test/ + compiler/tests/pytest/**: 不应受影响 (1825+ tests pass).
2. **cocotb 单模块**: Sequencer, DmaController, L1Sram, L1SramDualPort, MacArrayV2, VecAlu — 各 PASS (默认行为不变).
3. **RTL fullsim** (test_model_rtl):
   - cos vs sim ref > 0.99 (从 0.5298 提升)
   - max_diff < 0.5 (从 3.50 降低)
   - PC trace pc=234 LN1 bias ADD: RTL L1[0] ≡ ref L1[0] bit-exact
   - 无 hang (50min 完整 layer 0)
4. **失败 → 立即 revert**: 若 fullsim hang or cos 不改善, 立即 git checkout -- rtl/, 转方案 F.

## 4. 备用方案 F (若 E 失败)

L1Sram readSync 端 forward DMA write data:

```scala
// 上一拍的 sram 写状态
val prevWrEn   = RegNext(sramWrEn) init(False)
val prevWrAddr = RegNext(sramAddr) init(0)
val prevWrData = RegNext(sramWrData) init(B(0, 128 bits))

// readSync 输出: 若读 addr 命中上拍写, forward 写数据
val rawForward = prevWrEn && (prevWrAddr === sramAddrReg)  // sramAddrReg 是 readSync 的 addr 寄存
sramRdData := Mux(rawForward, prevWrData, mem.readSync(sramAddr))
```

劣势: ASIC mem macro 不一定让通过 (timing closure), 改 L1Sram 内部影响 cocotb 多模块.

## 5. 实施顺序

1. 在 `Sequencer.scala` 加 lastDmaWriteValid/Lo/Hi/stallRawHazard regs (init 0/False).
2. DMA_REQ 入队 + 写方向 (dir==0 || dir==2) 锁存 word range.
3. DMA_REQ_2D 同理 (基于 imm2d 计算 length).
4. SwapBuffer 清 lastDmaWriteValid.
5. 在 normal exec path 加 hazardHit 计算 + stallRawHazard set.
6. isStalled 加 stallRawHazard.
7. sbt run 重生成 Verilog (~6.7min).
8. Verilator rebuild (~30min).
9. cocotb 单模块回归 (Sequencer 加新 reg, 默认值 0 不影响行为).
10. fullsim 跑 ~50min, 验证 cos > 0.99 + max_diff < 0.5 + 无 hang.
11. 若 PASS: commit + push, 写 finding step155-rt-rtl-fp16-sequencer-raw-check.md.
12. 若 FAIL: revert + 转方案 F.

## 6. 不变量

- ISA 编解码不变 (44 条指令).
- sim 层 RT-SIM-1 闭环不破 (1825 tests).
- RT-FULLSIM-HANG fix (Step 146 starvation 阈值 4) 不动.
- DmaController.io.done 时序不动.
- L1Sram slot 仲裁不动.
- 修必须**实际**让 PC 247 LN1 bit-exact + max_diff < 0.5.
- 修必须**不引入新 hang** (fullsim 必须 PASS).
