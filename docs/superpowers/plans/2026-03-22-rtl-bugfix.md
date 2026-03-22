# RTL Pre-existing Bug 修复实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 修复 3 个 pre-existing RTL bug：FP16 NaN 比较器、AXI Arbiter FSM、2D DMA 测试单位。

**Architecture:** 3 个独立修复，每个修改不同文件。修复 1 改 Fp16Ops.scala，修复 2 改 AxiLite4SimpleArbiter.scala，修复 3 改测试+规格。每次修复后重新生成 Verilog 并运行 cocotb 验证。

**Tech Stack:** SpinalHDL (Scala), cocotb, Verilator/Icarus, Python

**Spec:** `docs/superpowers/specs/2026-03-22-rtl-bugfix-design.md`

---

## Chunk 1: 修复 1 — Fp16Ops NaN 守卫 + 修复 3 — 2D DMA 测试

### Task 1: Fp16Ops.fp16_gt/fp16_ge 添加 NaN 守卫

**Files:**
- Modify: `rtl/src/main/scala/pllu/Fp16Ops.scala:40-53`

- [ ] **Step 1: 读取当前 Fp16Ops.scala**

确认 `isNaN` 在第 31 行已存在：`def isNaN(a: Bits): Bool = (exp(a) === 31) && (man(a) =/= 0)`

- [ ] **Step 2: 修改 fp16_gt（第 40-48 行）**

将：
```scala
def fp16_gt(a: Bits, b: Bits): Bool = {
    val sa = sign(a)
    val sb = sign(b)
    val ma = a(14 downto 0).asUInt
    val mb = b(14 downto 0).asUInt
    ((!sa) && sb && !(isZero(a) && isZero(b))) ||
    ((!sa) && (!sb) && (ma > mb)) ||
    (sa && sb && (ma < mb))
  }
```

改为：
```scala
def fp16_gt(a: Bits, b: Bits): Bool = {
    // NaN 守卫: IEEE 754 规定 NaN 参与的比较结果为 False
    Mux(isNaN(a) || isNaN(b), False, {
      val sa = sign(a)
      val sb = sign(b)
      val ma = a(14 downto 0).asUInt
      val mb = b(14 downto 0).asUInt
      ((!sa) && sb && !(isZero(a) && isZero(b))) ||
      ((!sa) && (!sb) && (ma > mb)) ||
      (sa && sb && (ma < mb))
    })
  }
```

- [ ] **Step 3: 修改 fp16_ge（第 51-53 行）**

将：
```scala
def fp16_ge(a: Bits, b: Bits): Bool = {
    !fp16_gt(b, a)
  }
```

改为：
```scala
def fp16_ge(a: Bits, b: Bits): Bool = {
    // NaN 守卫: IEEE 754 规定 NaN >= x 为 False
    Mux(isNaN(a) || isNaN(b), False, !fp16_gt(b, a))
  }
```

- [ ] **Step 4: SpinalHDL 编译 + 重新生成 Verilog**

```bash
cd rtl && sbt "runMain pllu.GenerateAll" 2>&1 | tail -5
```

Expected: 编译成功，`rtl/gen/` 下 Verilog 文件更新。

- [ ] **Step 5: 运行 VecAlu cocotb 测试**

```bash
cd test/cocotb_tests && SIM=icarus TOPLEVEL=VecAlu MODULE=test_vec_alu make 2>&1 | grep -E "PASS|FAIL|tests="
```

Expected: 全部 PASS（包括 T04、T11）。如果 T04/T11 中有宽松断言（warning-only），更新为严格断言。

- [ ] **Step 6: 运行 LutUnit cocotb 测试**

```bash
cd test/cocotb_tests && SIM=icarus TOPLEVEL=LutUnit MODULE=test_lut_unit make 2>&1 | grep -E "PASS|FAIL|tests="
```

Expected: 全部 PASS（包括 T06）。如果 T06 有宽松断言，更新为严格断言。

- [ ] **Step 7: 运行 ReduceUnit cocotb 测试**

```bash
cd test/cocotb_tests && SIM=icarus TOPLEVEL=ReduceUnit MODULE=test_reduce_unit make 2>&1 | grep -E "PASS|FAIL|tests="
```

Expected: 全部 PASS（T07-T09 无回归）。

- [ ] **Step 8: 更新宽松断言为严格断言**

读取 test_vec_alu.py、test_lut_unit.py 中 T04/T06/T11 测试，找到 warning-only 或 `run_vec_op_safe` 等放宽逻辑，改为标准 assert。

- [ ] **Step 9: 提交**

```bash
git add rtl/src/main/scala/pllu/Fp16Ops.scala rtl/gen/ test/cocotb_tests/test_vec_alu.py test/cocotb_tests/test_lut_unit.py
git commit -m "fix(rtl): Fp16Ops NaN守卫 — fp16_gt/fp16_ge对NaN返回False(IEEE 754)"
```

---

### Task 2: 2D DMA 测试修复 + 规格文档更新

**Files:**
- Modify: `test/cocotb_tests/test_dma_controller.py` — test_2d_dma_basic rowLength 修复
- Modify: `docs/hardware_spec.md` — 2D DMA 单位说明

- [ ] **Step 1: 读取 test_dma_controller.py 中 test_2d_dma_basic**

找到 `row_length` 参数传入位置（约第 553 行附近），确认当前值和上下文。

- [ ] **Step 2: 修复 test_2d_dma_basic**

将 `row_length=2`（word 数）改为 `row_length=32`（2 words × 16 bytes），同步调整测试中的预期值（传输次数等）。

- [ ] **Step 3: 读取 hardware_spec.md 中 DMA_REQ_2D 说明**

找到 DMA_REQ_2D 指令描述位置。

- [ ] **Step 4: 更新规格文档**

在 DMA_REQ_2D 说明后添加注释：
```
注: rowLength/srcStride/dstStride 到达 DmaController 时已被 Sequencer 乘以 16
(R[src1] << 4)，单位为字节数（应为16的倍数）。
```

- [ ] **Step 5: 运行 DmaController cocotb 测试**

```bash
cd test/cocotb_tests && SIM=icarus TOPLEVEL=DmaControllerSim MODULE=test_dma_controller make 2>&1 | grep -E "PASS|FAIL|tests="
```

Expected: test_2d_dma_basic 从 FAIL 变为 PASS，其余测试无回归。

- [ ] **Step 6: 提交**

```bash
git add test/cocotb_tests/test_dma_controller.py docs/hardware_spec.md
git commit -m "fix: 2D DMA test rowLength单位修正(word→bytes) + 规格文档澄清"
```

---

## Chunk 2: 修复 2 — AxiLite4SimpleArbiter FSM 重构

### Task 3: AxiLite4SimpleArbiter 分离仲裁与握手

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/AxiLite4SimpleArbiter.scala:108-153`

- [ ] **Step 1: 读取当前 IDLE 状态逻辑（已读，第 108-153 行）**

当前问题：每个仲裁分支内嵌套 `when(xxx.valid && io.out.xxx.ready)`，反压时不转移。

- [ ] **Step 2: 添加 payload 锁存寄存器**

在 `val fairCnt` 下方添加：
```scala
// 锁存请求 payload（IDLE→转移状态时保存）
val savedAddr = Reg(UInt(32 bits)) init(0)
val savedProt = Reg(Bits(3 bits)) init(0)
val savedWData = Reg(Bits(32 bits)) init(0)
val savedWStrb = Reg(Bits(4 bits)) init(0)
val awPhase = Reg(Bool()) init(False)  // DBUS_WR: AW 握手是否完成
```

- [ ] **Step 3: 重写 IDLE 状态（去掉 output ready 条件）**

将第 111-153 行替换为：
```scala
is(State.IDLE) {
  when(forceFair) {
    when(io.ibus.ar.valid) {
      io.ibus.ar.ready := True
      savedAddr := io.ibus.ar.payload.addr.asUInt
      savedProt := io.ibus.ar.payload.prot
      state := State.IBUS_RD
      fairCnt := 0
    }
  }.elsewhen(dbusWantWrite) {
    when(io.dbus.aw.valid) {
      io.dbus.aw.ready := True
      savedAddr := io.dbus.aw.payload.addr.asUInt
      savedProt := io.dbus.aw.payload.prot
      awPhase := False
      state := State.DBUS_WR
      fairCnt := fairCnt + 1
    }
  }.elsewhen(dbusWantRead) {
    when(io.dbus.ar.valid) {
      io.dbus.ar.ready := True
      savedAddr := io.dbus.ar.payload.addr.asUInt
      savedProt := io.dbus.ar.payload.prot
      state := State.DBUS_RD
      fairCnt := fairCnt + 1
    }
  }.elsewhen(ibusWantRead) {
    when(io.ibus.ar.valid) {
      io.ibus.ar.ready := True
      savedAddr := io.ibus.ar.payload.addr.asUInt
      savedProt := io.ibus.ar.payload.prot
      state := State.IBUS_RD
      fairCnt := 0
    }
  }
}
```

- [ ] **Step 4: 重写 DBUS_WR 状态（先转发 AW，再转发 W，最后等 B）**

将第 158-174 行替换为：
```scala
is(State.DBUS_WR) {
  when(!awPhase) {
    // AW 通道握手
    io.out.aw.valid := True
    io.out.aw.payload.addr := savedAddr.asBits
    io.out.aw.payload.prot := savedProt
    when(io.out.aw.ready) {
      awPhase := True
    }
  }.otherwise {
    // W 通道直连
    io.out.w.valid := io.dbus.w.valid
    io.out.w.payload.data := io.dbus.w.payload.data
    io.out.w.payload.strb := io.dbus.w.payload.strb
    io.dbus.w.ready := io.out.w.ready
  }

  // B 通道反向直连（可与 W 通道并行）
  io.dbus.b.valid := io.out.b.valid
  io.dbus.b.payload.resp := io.out.b.payload.resp
  io.out.b.ready := io.dbus.b.ready

  when(io.out.b.valid && io.dbus.b.ready) {
    awPhase := False
    state := State.IDLE
  }
}
```

- [ ] **Step 5: 重写 DBUS_RD 和 IBUS_RD 状态（转发锁存的 AR）**

```scala
is(State.DBUS_RD) {
  // AR 通道：驱动锁存的地址直到握手
  io.out.ar.valid := True
  io.out.ar.payload.addr := savedAddr.asBits
  io.out.ar.payload.prot := savedProt

  // R 通道反向直连
  io.dbus.r.valid := io.out.r.valid
  io.dbus.r.payload.data := io.out.r.payload.data
  io.dbus.r.payload.resp := io.out.r.payload.resp
  io.out.r.ready := io.dbus.r.ready

  when(io.out.r.valid && io.dbus.r.ready) {
    state := State.IDLE
  }
}

is(State.IBUS_RD) {
  io.out.ar.valid := True
  io.out.ar.payload.addr := savedAddr.asBits
  io.out.ar.payload.prot := savedProt

  io.ibus.r.valid := io.out.r.valid
  io.ibus.r.payload.data := io.out.r.payload.data
  io.ibus.r.payload.resp := io.out.r.payload.resp
  io.out.r.ready := io.ibus.r.ready

  when(io.out.r.valid && io.ibus.r.ready) {
    state := State.IDLE
  }
}
```

- [ ] **Step 6: SpinalHDL 编译 + 重新生成 Verilog**

```bash
cd rtl && sbt "runMain pllu.GenerateAll" 2>&1 | tail -5
```

- [ ] **Step 7: 运行 AxiLite4SimpleArbiter cocotb 测试**

```bash
cd test/cocotb_tests && SIM=icarus TOPLEVEL=AxiLite4SimpleArbiter MODULE=test_axi4_arbiter make 2>&1 | grep -E "PASS|FAIL|tests="
```

Expected: 全部 5 个测试 PASS（包括 T57）。

- [ ] **Step 8: 移除 T57 中的 workaround**

读取 test_axi4_arbiter.py 中 `test_backpressure_handling` (T57)，移除 "已知时序问题, 跳过后续验证" 的 warning/skip 逻辑，改为标准断言。

- [ ] **Step 9: 重新运行验证**

```bash
cd test/cocotb_tests && SIM=icarus TOPLEVEL=AxiLite4SimpleArbiter MODULE=test_axi4_arbiter make 2>&1 | grep -E "PASS|FAIL|tests="
```

- [ ] **Step 10: 提交**

```bash
git add rtl/src/main/scala/pllu/soc/AxiLite4SimpleArbiter.scala rtl/gen/ test/cocotb_tests/test_axi4_arbiter.py
git commit -m "fix(rtl): AXI Arbiter FSM重构 — 分离仲裁与握手，修复反压悬空"
```

---

## Chunk 3: 最终验证

### Task 4: 全量回归验证

- [ ] **Step 1: Sim 全量回归**

```bash
pytest sim/test/ -v 2>&1 | tail -5
```

Expected: 369 tests PASS。

- [ ] **Step 2: 关键 RTL 模块回归**

逐个运行修复涉及的模块：
```bash
cd test/cocotb_tests
for mod in VecAlu LutUnit ReduceUnit DmaControllerSim AxiLite4SimpleArbiter; do
  echo "=== $mod ===" && SIM=icarus TOPLEVEL=$mod MODULE=test_$(echo $mod | sed 's/Sim$//' | sed 's/\([A-Z]\)/_\L\1/g' | sed 's/^_//') make 2>&1 | grep -E "PASS|FAIL|tests="
done
```

- [ ] **Step 3: 更新 PROGRESS.md**

- [ ] **Step 4: 提交**

```bash
git add PROGRESS.md
git commit -m "docs: PROGRESS.md — 3项RTL bug修复完成"
```

---

## 依赖关系

```
Task 1 (Fp16Ops NaN) ──────────┐
Task 2 (2D DMA 测试) ──────────┼──→ Task 4 (最终验证)
Task 3 (AXI Arbiter FSM) ──────┘
```

Task 1-3 独立可并行（修改不同文件），Task 4 依赖前 3 个。

但由于 Task 1 和 Task 3 都需要 SpinalHDL 重新编译+生成 Verilog，建议顺序执行以避免 Verilog 文件冲突。推荐顺序: Task 1 → Task 3 → Task 2 → Task 4。
