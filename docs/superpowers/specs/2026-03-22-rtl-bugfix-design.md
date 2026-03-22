# RTL Pre-existing Bug 修复设计

## 概述

修复测试覆盖增强中发现的 3 个 pre-existing RTL 问题。

### 问题清单

| # | 问题 | 根因 | 严重度 | 修复复杂度 |
|---|------|------|--------|-----------|
| 1 | FP16 比较器 NaN/Inf 产生 X 位 | `Fp16Ops.fp16_gt` 未处理特殊值 | P1 | 低 |
| 2 | AxiLite4SimpleArbiter FSM 时序 | 仲裁与握手耦合，反压时状态不同步 | P1 | 中 |
| 3 | 2D DMA rowLength 单位不一致 | 规格未显式说明，测试单位错误 | P2 | 低 |

---

## 修复 1: Fp16Ops.fp16_gt NaN 处理

### 文件
- 修改: `rtl/src/main/scala/pllu/Fp16Ops.scala` — fp16_gt + fp16_ge 函数

### 根因
`fp16_gt(a, b)` 未检测 NaN（exp=31, mantissa≠0），导致：
- VecAlu CLAMP 操作：NaN 输入时 Mux 选择路径不确定，输出 X
- LutUnit 归一化：NaN 输入时边界检测为 X，exec_done 不拉高

> 注：Inf 在当前逻辑下已正确处理（`+Inf > +Inf` = False, `+Inf > normal` = True）。
> X 位的根因是 NaN，非 Inf。

### 修复方案
在 `fp16_gt` 开头添加 NaN 守卫。IEEE 754 规定 NaN 参与的比较结果为 False：

```scala
def fp16_gt(a: Bits, b: Bits): Bool = {
  val a_nan = isNaN(a)
  val b_nan = isNaN(b)
  Mux(a_nan || b_nan, False,
    // 原有比较逻辑（符号+magnitude）不变
    {
      val sa = sign(a); val sb = sign(b)
      val ma = a(14 downto 0).asUInt; val mb = b(14 downto 0).asUInt
      ((!sa) && sb && !(isZero(a) && isZero(b))) ||
      ((!sa) && (!sb) && (ma > mb)) ||
      (sa && sb && (ma < mb))
    }
  )
}
```

`isNaN` 已存在于 `Fp16Ops.scala:31`，直接复用。

同时修复 `fp16_ge`（当前定义为 `!fp16_gt(b, a)`，NaN 时错误返回 True）：
```scala
def fp16_ge(a: Bits, b: Bits): Bool = {
  Mux(isNaN(a) || isNaN(b), False, !fp16_gt(b, a))
}
```
> 当前 fp16_ge 无外部调用者，但应防患于未然。

### 受益模块（无需额外修改）
- VecAlu: CLAMP/MAX/MIN 操作对 NaN/Inf 输入产生确定输出
- LutUnit: NaN/Inf 输入被 clamp 到表边界，exec_done 正常拉高

### 验证
- cocotb: test_vec_alu.py T04(Inf传播)、T11(超范围clamp) 应 PASS
- cocotb: test_lut_unit.py T06(NaN/Inf clamp) 应 PASS
- 现有全部 VecAlu/LutUnit 测试无回归

---

## 修复 2: AxiLite4SimpleArbiter FSM 重构

### 文件
- 修改: `rtl/src/main/scala/pllu/soc/AxiLite4SimpleArbiter.scala` — IDLE 状态逻辑

### 根因
IDLE 状态的 `when(io.dbus.aw.valid && io.out.aw.ready)` 同时检查上游 valid 和下游 ready。当下游反压（ready=0）时：
- 条件不满足，仲裁器停留在 IDLE 不做任何转发
- 上游 valid 保持有效但请求被"悬空"
- 如果此时另一端口发起请求，优先级可能导致先到请求被跳过

### 修复方案
分离仲裁决策和 AXI 握手为两个阶段：

**IDLE 状态**：只做仲裁，不检查下游 ready
```scala
is(State.IDLE) {
  when(forceFair && ibusWantRead) {
    io.ibus.ar.ready := True
    state := State.IBUS_RD
    fairCnt := 0
  }.elsewhen(dbusWantWrite) {
    io.dbus.aw.ready := True
    state := State.DBUS_WR
    fairCnt := fairCnt + 1
  }.elsewhen(dbusWantRead) {
    io.dbus.ar.ready := True
    state := State.DBUS_RD
    fairCnt := fairCnt + 1
  }.elsewhen(ibusWantRead) {
    io.ibus.ar.ready := True
    state := State.IBUS_RD
    fairCnt := 0
  }
}
```

**转移后状态**：transparent forwarding，处理反压
```scala
is(State.DBUS_WR) {
  // 转发 AW 通道
  io.out.aw.valid := True
  io.out.aw.payload := savedAwPayload  // IDLE→DBUS_WR 转移时锁存
  // 等待下游 ready
  when(io.out.aw.ready) {
    // AW 握手完成，继续 W 通道处理
    ...
  }
}
```

### 关键改动点
1. IDLE 状态去掉所有 `&& io.out.xx.ready` 条件
2. IDLE→转移状态的同一周期锁存 payload 到寄存器（AXI 协议保证 valid 期间 payload 稳定）
3. 转移后状态负责驱动 `io.out.xx.valid` 并等待 `io.out.xx.ready`
4. AW/AR/R/W/B 各通道均需在对应状态实现 transparent forwarding
5. 修复后同步移除 test_axi4_arbiter.py T57 中的 workaround 代码

### 验证
- cocotb: test_axi4_arbiter.py 现有 4 个测试 + T57(反压) 应全部 PASS
- 无 RISC-V 子系统回归

---

## 修复 3: 2D DMA rowLength 单位澄清

### 文件
- 修改: `docs/hardware_spec.md` — 2D DMA 指令说明
- 修改: `rtl/src/main/scala/pllu/DmaController.scala` — 添加对齐断言（可选）
- 修改: `test/cocotb_tests/test_dma_controller.py` — 修复 test_2d_dma_basic

### 根因
- RTL 中 `rowLength` 直接作为字节数使用（每次传输减 16）
- 规格未显式标注单位
- 现有测试 `test_2d_dma_basic` 传入 `rowLength=2`（作为 word 数），但 RTL 按字节数解释，导致只传输 1 个 16B word 而非 2 个

### 修复方案

**1. 规格文档**：在 DMA_REQ_2D 指令说明中添加：
```
注: rowLength/srcStride/dstStride 到达 DmaController 时已被 Sequencer 乘以 16
(Sequencer.scala:629 对 R[src1] 做 |<< 4)，单位为字节数（应为16的倍数）。
cocotb 测试直接驱动 DmaController 端口时，必须自行完成 x16 转换。
```

**2. 修复测试**：`test_2d_dma_basic` 中 rowLength 从 `2` 改为 `32`（2 words × 16 bytes）

**3. RTL 断言**（可选）：在 SETUP_2D 状态添加 `assert(rowLength(3 downto 0) === 0, "rowLength must be 16-byte aligned")`

### 验证
- cocotb: test_dma_controller.py::test_2d_dma_basic 应从 FAIL 变为 PASS
- cocotb: T14(2D随机) 无回归

---

## 验收标准

1. SpinalHDL 编译通过，`rtl/gen/` 下 Verilog 重新生成
2. `pytest sim/test/ -v` — 所有现有测试 PASS（无回归）
3. cocotb 修复相关测试全部 PASS：
   - VecAlu: T04, T11 + 现有测试（T04/T11 中的宽松断言改为严格断言）
   - LutUnit: T06 + 现有测试（T06 的 warning-only 改为严格断言）
   - AxiLite4SimpleArbiter: T57 + 现有 4 个测试（T57 的 workaround 移除）
   - DmaController: test_2d_dma_basic + T14 + 现有测试
4. `docs/hardware_spec.md` 更新 2D DMA 单位说明
