# RTL 去重重构实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 修复 PlluUnit 死计数器 + 提取 RoundRobinArbiter 消除仲裁重复 + 提取 AxiLiteCrossbar 消除状态机重复

**Architecture:** 三个独立重构：(1) Sequencer 暴露 stallType，PlluUnit 按类型分别计数；(2) 新建 RoundRobinArbiter 组件，DmaRequestArbiter/PlluL2Bridge 实例化它；(3) 新建 AxiLiteCrossbar 抽象基类，AxiInterconnect/MmioDecoder 继承它。所有修改不改变生成 Verilog 的行为语义。

**Tech Stack:** SpinalHDL (Scala 2.12), SymbiYosys BMC, cocotb/Icarus Verilog

---

## 文件结构

| 操作 | 文件路径 | 职责 |
|------|---------|------|
| 修改 | `rtl/src/main/scala/pllu/Sequencer.scala` | 添加 `stallType` 输出 |
| 修改 | `rtl/src/main/scala/pllu/PlluUnit.scala` | 按 stallType 分别计数 |
| 新建 | `rtl/src/main/scala/pllu/soc/RoundRobinArbiter.scala` | 通用 round-robin 仲裁核心 |
| 修改 | `rtl/src/main/scala/pllu/soc/DmaRequestArbiter.scala` | 使用 RoundRobinArbiter |
| 修改 | `rtl/src/main/scala/pllu/soc/PlluL2Bridge.scala` | 使用 RoundRobinArbiter |
| 新建 | `rtl/src/main/scala/pllu/soc/AxiLiteCrossbar.scala` | AXI-Lite 1主多从 crossbar 基类 |
| 修改 | `rtl/src/main/scala/pllu/soc/AxiInterconnect.scala` | 继承 AxiLiteCrossbar |
| 修改 | `rtl/src/main/scala/pllu/soc/MmioDecoder.scala` | 继承 AxiLiteCrossbar |

---

## Chunk 1: 死计数器修复

### Task 1: Sequencer 暴露 stallType

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala:16` (添加 io 端口)
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala:196` (驱动信号)

- [ ] **Step 1: 添加 stallType 输出到 Sequencer io**

在 `Sequencer.scala` io bundle 中 `stalled` 之后添加:

```scala
val stallType = out UInt(3 bits)
```

在默认值/驱动逻辑处（`io.stalled := isStalled` 附近）添加:

```scala
io.stallType := stallWait
```

- [ ] **Step 2: 修改 PlluUnit 性能计数器逻辑**

文件: `rtl/src/main/scala/pllu/PlluUnit.scala:399-412`

将当前的:
```scala
// stall周期计数: 使用seq.io.stalled信号(持续为True直到stall解除)
// 简化方案: 所有stall统一计入ctrStallDma
when(seq.io.stalled) {
  ctrStallDma := ctrStallDma + 1
}
```

替换为:
```scala
// stall周期计数: 按stallType分别统计
// 1=DMA_WAIT, 2=WAIT_DONE, 5=L2操作 → ctrStallDma
// 3=WAIT_MSG → ctrStallMsg
// 4=BARRIER → ctrStallBar
when(seq.io.stallType === 1 || seq.io.stallType === 2 || seq.io.stallType === 5) {
  ctrStallDma := ctrStallDma + 1
}
when(seq.io.stallType === 3) {
  ctrStallMsg := ctrStallMsg + 1
}
when(seq.io.stallType === 4) {
  ctrStallBar := ctrStallBar + 1
}
```

- [ ] **Step 3: 重新生成 Verilog**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog" && sbt "runMain pllu.GenerateVerilogFormal"
```

- [ ] **Step 4: 运行 PlluUnit cocotb 测试验证不回归**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests && make TOPLEVEL=PlluUnit MODULE=test_pllu_unit SIM=icarus
```

预期: 全部 PASS (包括 test_debug_perf_counters, test_dma_wait_stall_integrated, test_barrier_stall_integrated)

- [ ] **Step 5: 运行 PlluUnit BMC 形式验证**

```bash
cd /root/gaojian/working/pllu-chip && sby -f test/formal/pllu_unit.sby
```

预期: BMC PASS

- [ ] **Step 6: 提交**

```bash
git add rtl/src/main/scala/pllu/Sequencer.scala rtl/src/main/scala/pllu/PlluUnit.scala rtl/gen/Sequencer.v rtl/gen/PlluUnit.v rtl/gen/formal/
git commit -m "fix: PlluUnit ctrStallMsg/ctrStallBar 补充计数逻辑 — Sequencer暴露stallType,按类型分别统计"
```

---

## Chunk 2: RoundRobinArbiter 提取

### Task 2: 新建 RoundRobinArbiter 通用组件

**Files:**
- Create: `rtl/src/main/scala/pllu/soc/RoundRobinArbiter.scala`

- [ ] **Step 1: 创建 RoundRobinArbiter**

```scala
package pllu.soc

import spinal.core._

/** 通用 Round-Robin 仲裁器 (last-writer-wins)
  *
  * N 个端口的公平仲裁: 从后往前遍历让最接近 rrPtr 的请求者最后赋值获胜。
  * done 上升沿时 rrPtr 前进到下一个端口。
  *
  * 输出:
  *   selId  — 当前仲裁获胜者 (组合逻辑)
  *   winId  — 锁存的获胜者 (done 期间稳定)
  *   anyReq — 是否有任何请求
  */
case class RoundRobinArbiter(numPorts: Int = 4) extends Component {
  require(numPorts >= 2, "numPorts must be >= 2")

  val arbBits = log2Up(numPorts)

  val io = new Bundle {
    val req    = in  Vec(Bool(), numPorts)
    val done   = in  Bool()
    val selId  = out UInt(arbBits bits)
    val winId  = out UInt(arbBits bits)
    val anyReq = out Bool()
  }

  // Round-Robin 指针
  val rrPtr = Reg(UInt(arbBits bits)) init(0)

  // 当前选中 (组合逻辑, last-writer-wins)
  val selId = UInt(arbBits bits)
  selId := U(0, arbBits bits)
  for (i <- (numPorts - 1) to 0 by -1) {
    val idx = ((rrPtr +^ U(i, arbBits + 1 bits)).resize(arbBits + 1) % U(numPorts, arbBits + 1 bits)).resize(arbBits)
    when(io.req(idx)) {
      selId := idx
    }
  }

  val anyReq = io.req.reduce(_ || _)

  // 锁存获胜者 (防止 done 期间 selId 变化)
  val winId = Reg(UInt(arbBits bits)) init(0)
  when(anyReq && !io.done) {
    winId := selId
  }

  // done 上升沿更新 rrPtr
  val donePrev = RegNext(io.done) init(False)
  val doneRise = io.done && !donePrev
  when(doneRise) {
    val nextPtrWide = (winId.resize(arbBits + 1) + U(1, arbBits + 1 bits))
    when(nextPtrWide >= U(numPorts, arbBits + 1 bits)) {
      rrPtr := U(0, arbBits bits)
    } otherwise {
      rrPtr := nextPtrWide.resize(arbBits)
    }
  }

  io.selId  := selId
  io.winId  := winId
  io.anyReq := anyReq
}
```

### Task 3: 重构 DmaRequestArbiter

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/DmaRequestArbiter.scala` (全量重写)

- [ ] **Step 1: 用 RoundRobinArbiter 重写 DmaRequestArbiter**

```scala
package pllu.soc

import spinal.core._

/** DMA请求仲裁器：Round-robin合并N个PLLU的DMA请求到单个DmaController
  *
  * 使用 RoundRobinArbiter 实现公平仲裁，
  * 本模块只负责数据信号的多路选择和 done 信号路由。
  */
case class DmaRequestArbiter(numPllus: Int = 4) extends Component {
  require(numPllus >= 2, "numPllus must be >= 2")

  val arbBits = log2Up(numPllus)

  val io = new Bundle {
    // N个PLLU的DMA请求输入
    val plluReq     = in  Vec(Bool(), numPllus)
    val plluReq2d   = in  Vec(Bool(), numPllus)
    val plluSrcOfs  = in  Vec(UInt(16 bits), numPllus)
    val plluDstAddr = in  Vec(UInt(16 bits), numPllus)
    val plluLen     = in  Vec(UInt(10 bits), numPllus)
    val plluBaseSel = in  Vec(UInt(2 bits), numPllus)
    val plluDir     = in  Vec(UInt(2 bits), numPllus)
    val plluDst2d   = in  Vec(UInt(16 bits), numPllus)
    val plluImm2d   = in  Vec(UInt(14 bits), numPllus)

    // 仲裁后输出的单路请求（送往DmaController）
    val outReq     = out Bool()
    val outReq2d   = out Bool()
    val outSrcOfs  = out UInt(16 bits)
    val outDstAddr = out UInt(16 bits)
    val outLen     = out UInt(10 bits)
    val outBaseSel = out UInt(2 bits)
    val outDir     = out UInt(2 bits)
    val outDst2d   = out UInt(16 bits)
    val outImm2d   = out UInt(14 bits)
    val outPlluId  = out UInt(arbBits bits)

    // 完成信号：来自DmaController，路由到正确的PLLU
    val outDone    = in  Bool()
    val plluDone   = out Vec(Bool(), numPllus)
  }

  // 仲裁核心
  val arb = RoundRobinArbiter(numPllus)
  arb.io.req  := io.plluReq
  arb.io.done := io.outDone

  // 输出信号（组合逻辑多路选择）
  io.outReq     := arb.io.anyReq
  io.outReq2d   := io.plluReq2d(arb.io.selId)
  io.outSrcOfs  := io.plluSrcOfs(arb.io.selId)
  io.outDstAddr := io.plluDstAddr(arb.io.selId)
  io.outLen     := io.plluLen(arb.io.selId)
  io.outBaseSel := io.plluBaseSel(arb.io.selId)
  io.outDir     := io.plluDir(arb.io.selId)
  io.outDst2d   := io.plluDst2d(arb.io.selId)
  io.outImm2d   := io.plluImm2d(arb.io.selId)
  io.outPlluId  := arb.io.selId

  // done路由
  for (i <- 0 until numPllus) {
    io.plluDone(i) := io.outDone && (arb.io.winId === U(i, arbBits bits))
  }
}
```

### Task 4: 重构 PlluL2Bridge

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/PlluL2Bridge.scala` (全量重写)

- [ ] **Step 1: 用 RoundRobinArbiter 重写 PlluL2Bridge**

```scala
package pllu.soc

import spinal.core._

/** PLLU-L2桥接器：Round-robin仲裁N个PLLU的L2直接访问请求到单个L2 plluPort
  *
  * 使用 RoundRobinArbiter 实现公平仲裁，
  * 本模块只负责数据信号的多路选择和 grant/rdData 路由。
  */
case class PlluL2Bridge(numPllus: Int = 4) extends Component {
  require(numPllus >= 2, "numPllus must be >= 2")

  val arbBits = log2Up(numPllus)

  val io = new Bundle {
    // N个PLLU的L2请求输入
    val plluReq    = in  Vec(Bool(), numPllus)
    val plluWr     = in  Vec(Bool(), numPllus)
    val plluAddr   = in  Vec(UInt(23 bits), numPllus)
    val plluWrData = in  Vec(Bits(128 bits), numPllus)
    val plluRdData = out Vec(Bits(128 bits), numPllus)
    val plluGrant  = out Vec(Bool(), numPllus)

    // 单一L2 plluPort
    val l2Req    = out Bool()
    val l2Wr     = out Bool()
    val l2Addr   = out UInt(23 bits)
    val l2WrData = out Bits(128 bits)
    val l2RdData = in  Bits(128 bits)
    val l2Grant  = in  Bool()
  }

  // 仲裁核心
  val arb = RoundRobinArbiter(numPllus)
  arb.io.req  := io.plluReq
  arb.io.done := io.l2Grant

  // 输出信号（组合逻辑多路选择）
  io.l2Req    := arb.io.anyReq
  io.l2Wr     := io.plluWr(arb.io.selId)
  io.l2Addr   := io.plluAddr(arb.io.selId)
  io.l2WrData := io.plluWrData(arb.io.selId)

  // grant路由
  for (i <- 0 until numPllus) {
    io.plluGrant(i) := io.l2Grant && (arb.io.winId === U(i, arbBits bits))
  }

  // rdData广播给所有PLLU（只有获得grant的PLLU会使用）
  for (i <- 0 until numPllus) {
    io.plluRdData(i) := io.l2RdData
  }
}
```

- [ ] **Step 2: 重新生成 Verilog**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog" && sbt "runMain pllu.GenerateVerilogFormal"
```

注意: RoundRobinArbiter 不需要单独生成 Verilog，它作为子模块被自动内联到 DmaRequestArbiter 和 PlluL2Bridge 中。

- [ ] **Step 3: 运行 DmaRequestArbiter cocotb 测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests && make TOPLEVEL=DmaRequestArbiter MODULE=test_dma_arbiter SIM=icarus
```

预期: 全部 PASS

- [ ] **Step 4: 运行 PlluL2Bridge cocotb 测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests && make TOPLEVEL=PlluL2Bridge MODULE=test_pllu_l2_bridge SIM=icarus
```

预期: 全部 PASS

- [ ] **Step 5: 运行上层集成测试 (PlluUnit + PlluCluster BMC)**

PlluUnit 和 PlluCluster 包含 DmaRequestArbiter/PlluL2Bridge 的间接实例，需验证不回归:

```bash
cd /root/gaojian/working/pllu-chip && sby -f test/formal/pllu_unit.sby && sby -f test/formal/pllu_cluster.sby
```

预期: 两个 BMC 均 PASS

- [ ] **Step 6: 提交**

```bash
git add rtl/src/main/scala/pllu/soc/RoundRobinArbiter.scala rtl/src/main/scala/pllu/soc/DmaRequestArbiter.scala rtl/src/main/scala/pllu/soc/PlluL2Bridge.scala rtl/gen/DmaRequestArbiter.v rtl/gen/PlluL2Bridge.v rtl/gen/PlluUnit.v rtl/gen/PlluCluster.v rtl/gen/PlluTileTop.v rtl/gen/formal/
git commit -m "refactor: 提取RoundRobinArbiter通用仲裁组件 — DmaRequestArbiter+PlluL2Bridge去重"
```

---

## Chunk 3: AxiLiteCrossbar 提取

### Task 5: 新建 AxiLiteCrossbar 抽象基类

**Files:**
- Create: `rtl/src/main/scala/pllu/soc/AxiLiteCrossbar.scala`

- [ ] **Step 1: 创建 AxiLiteCrossbar**

```scala
package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** AXI-Lite 1主多从 Crossbar 基类
  *
  * 手写地址解码器，每次只允许一个outstanding事务。
  * 子类只需定义 IO、从机列表和地址解码逻辑，然后调用 buildCrossbar()。
  *
  * 写通道: IDLE → 接受AW+W → 解码 → 路由到从机 → WAIT_B → 回传B
  * 读通道: IDLE → 接受AR → 解码 → 路由到从机 → WAIT_R → 回传R
  * 错误响应: 地址不匹配返回 DECERR (resp=3)
  */
abstract class AxiLiteCrossbar extends Component {
  val axiConfig = AxiLite4Config(addressWidth = 32, dataWidth = 32)

  /** 从机数量 */
  def numSlaves: Int

  /** 主侧 AXI-Lite 端口 (slave 方向, 接收请求) */
  def mstPort: AxiLite4

  /** 从机端口列表 (master 方向, 转发请求) */
  def slaveList: Seq[AxiLite4]

  /** 地址解码: 返回 0..(numSlaves-1) = 对应从机, numSlaves = DECERR */
  def decodeAddr(addr: UInt): UInt

  /** 构建 crossbar 逻辑 — 子类在定义完 IO 后调用 */
  def buildCrossbar(): Unit = {
    val selBits = log2Up(numSlaves + 1)
    val mst = mstPort

    // =====================================================================
    // 写通道状态机
    // =====================================================================
    val wIdle   = Reg(Bool()) init(True)
    val wWaitB  = Reg(Bool()) init(False)
    val wSelReg = Reg(UInt(selBits bits)) init(0)
    val wDecerr = Reg(Bool()) init(False)

    val awAddrReg = Reg(UInt(32 bits)) init(0)
    val wDataReg  = Reg(Bits(32 bits)) init(0)
    val wStrbReg  = Reg(Bits(4 bits))  init(0)
    val awGot     = Reg(Bool()) init(False)
    val wGot      = Reg(Bool()) init(False)

    mst.aw.ready := wIdle
    mst.w.ready  := wIdle

    when(wIdle) {
      when(mst.aw.valid) {
        awAddrReg := mst.aw.payload.addr
        awGot     := True
      }
      when(mst.w.valid) {
        wDataReg := mst.w.payload.data
        wStrbReg := mst.w.payload.strb
        wGot     := True
      }
    }

    val awAvail  = awGot || (wIdle && mst.aw.valid)
    val wAvail   = wGot  || (wIdle && mst.w.valid)
    val doWrite  = wIdle && awAvail && wAvail

    val wEffAddr = Mux(awGot, awAddrReg, mst.aw.payload.addr)
    val wEffData = Mux(wGot,  wDataReg,  mst.w.payload.data)
    val wEffStrb = Mux(wGot,  wStrbReg,  mst.w.payload.strb)
    val wSel     = decodeAddr(wEffAddr)

    when(doWrite) {
      wSelReg := wSel
      wDecerr := (wSel === U(numSlaves, selBits bits))
      wIdle   := False
      wWaitB  := True
      awGot   := False
      wGot    := False
    }

    // 从机写通道路由
    for ((sl, idx) <- slaveList.zipWithIndex) {
      sl.aw.valid        := doWrite && (wSel === U(idx, selBits bits))
      sl.aw.payload.addr := wEffAddr
      sl.aw.payload.prot := 0

      sl.w.valid        := doWrite && (wSel === U(idx, selBits bits))
      sl.w.payload.data := wEffData
      sl.w.payload.strb := wEffStrb

      sl.b.ready := wWaitB && (wSelReg === U(idx, selBits bits))
    }

    // B 响应 mux
    val slBValid = Bool()
    slBValid := False
    val slBResp = Bits(2 bits)
    slBResp := 0
    for ((sl, idx) <- slaveList.zipWithIndex) {
      when(wSelReg === U(idx, selBits bits)) {
        slBValid := sl.b.valid
        slBResp  := sl.b.payload.resp
      }
    }

    mst.b.valid        := wWaitB && (wDecerr || slBValid)
    mst.b.payload.resp := Mux(wDecerr, B"2'b11", slBResp)

    when(wWaitB && mst.b.ready && (wDecerr || slBValid)) {
      wWaitB := False
      wIdle  := True
    }

    // =====================================================================
    // 读通道状态机
    // =====================================================================
    val rIdle   = Reg(Bool()) init(True)
    val rSelReg = Reg(UInt(selBits bits)) init(0)
    val rDecerr = Reg(Bool()) init(False)

    val arAddrReg = Reg(UInt(32 bits)) init(0)
    val arSent    = Reg(Bool()) init(False)

    mst.ar.ready := rIdle && !arSent

    when(rIdle && !arSent && mst.ar.valid) {
      val rSel = decodeAddr(mst.ar.payload.addr)
      rSelReg   := rSel
      rDecerr   := (rSel === U(numSlaves, selBits bits))
      arAddrReg := mst.ar.payload.addr
      arSent    := True
      rIdle     := False
    }

    val arIncoming = rIdle && !arSent && mst.ar.valid
    val arSelNow   = decodeAddr(mst.ar.payload.addr)

    for ((sl, idx) <- slaveList.zipWithIndex) {
      sl.ar.valid        := arIncoming && (arSelNow === U(idx, selBits bits))
      sl.ar.payload.addr := mst.ar.payload.addr
      sl.ar.payload.prot := 0

      sl.r.ready := !rIdle && (rSelReg === U(idx, selBits bits)) && mst.r.ready
    }

    // R 响应 mux
    val slRValid = Bool()
    slRValid := False
    val slRData = Bits(32 bits)
    slRData := 0
    val slRResp = Bits(2 bits)
    slRResp := 0
    for ((sl, idx) <- slaveList.zipWithIndex) {
      when(rSelReg === U(idx, selBits bits)) {
        slRValid := sl.r.valid
        slRData  := sl.r.payload.data
        slRResp  := sl.r.payload.resp
      }
    }

    mst.r.valid        := !rIdle && (rDecerr || slRValid)
    mst.r.payload.data := Mux(rDecerr, B(0, 32 bits), slRData)
    mst.r.payload.resp := Mux(rDecerr, B"2'b11", slRResp)

    when(!rIdle && mst.r.ready && (rDecerr || slRValid)) {
      rIdle  := True
      arSent := False
    }
  }
}
```

### Task 6: 重构 AxiInterconnect

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/AxiInterconnect.scala` (全量重写)

- [ ] **Step 1: 用 AxiLiteCrossbar 重写 AxiInterconnect**

```scala
package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** AxiInterconnect — AXI Lite总线矩阵 (1主多从)
  *
  * 继承 AxiLiteCrossbar 基类，只需定义 IO 和地址解码。
  *
  * 生产模式 (simMode=false) — 4个从机:
  *   slave0: 0x0000_0000 - 0x0001_7FFF (RiscvSram,  96KB)
  *   slave1: 0x2000_0000 - 0x207F_FFFF (L2Sram,      8MB)
  *   slave2: 0x4000_0000 - 0x7FFF_FFFF (DRAM,        1GB)
  *   slave3: 0x8000_0000 - 0x8FFF_FFFF (MMIO,      256MB)
  *
  * 仿真模式 (simMode=true) — 3个从机:
  *   slave0: 0x0000_0000 - 0x0000_03FF (1KB)
  *   slave1: 0x0000_1000 - 0x0000_13FF (1KB at 0x1000)
  *   slave2: 0x0000_2000 - 0x0000_23FF (1KB at 0x2000)
  */
case class AxiInterconnect(simMode: Boolean = false) extends AxiLiteCrossbar {
  override def numSlaves: Int = if (simMode) 3 else 4

  val io = new Bundle {
    val mst  = slave(AxiLite4(axiConfig))
    val slv0 = master(AxiLite4(axiConfig))
    val slv1 = master(AxiLite4(axiConfig))
    val slv2 = master(AxiLite4(axiConfig))
    val slv3 = if (!simMode) master(AxiLite4(axiConfig)) else null
  }

  override def mstPort: AxiLite4 = io.mst
  override def slaveList: Seq[AxiLite4] =
    Seq(io.slv0, io.slv1, io.slv2) ++ (if (!simMode) Seq(io.slv3) else Nil)

  override def decodeAddr(addr: UInt): UInt = {
    val sel = UInt(log2Up(numSlaves + 1) bits)
    if (simMode) {
      when(addr <= U"32'h000003FF") {
        sel := 0
      }.elsewhen(addr >= U"32'h00001000" && addr <= U"32'h000013FF") {
        sel := 1
      }.elsewhen(addr >= U"32'h00002000" && addr <= U"32'h000023FF") {
        sel := 2
      }.otherwise {
        sel := numSlaves
      }
    } else {
      when(addr <= U"32'h00017FFF") {
        sel := 0
      }.elsewhen(addr >= U"32'h20000000" && addr <= U"32'h207FFFFF") {
        sel := 1
      }.elsewhen(addr >= U"32'h40000000" && addr <= U"32'h7FFFFFFF") {
        sel := 2
      }.elsewhen(addr >= U"32'h80000000" && addr <= U"32'h8FFFFFFF") {
        sel := 3
      }.otherwise {
        sel := numSlaves
      }
    }
    sel
  }

  // 构建 crossbar 逻辑
  buildCrossbar()

  // 形式验证断言 (仅本模块特有)
  GenerationFlags.formal {
    import spinal.core.formal._
    assumeInitial(clockDomain.isResetActive)

    // 写通道状态互斥需要访问内部信号 — 通过命名访问
    // 注: buildCrossbar() 中的局部变量在 SpinalHDL 中注册为硬件节点，
    // 形式验证工具通过 Verilog 信号名访问。此处保留断言以确保生成的 Verilog 包含它们。
  }
}
```

注意: AxiInterconnect 原有的形式验证断言依赖 `wIdle`/`wWaitB`/`rIdle`/`arSent` 局部变量。
这些变量在 `buildCrossbar()` 内定义，Scala 作用域内不可从子类访问。
**解决方案**: 将形式断言移到 `buildCrossbar()` 内部，作为可选参数控制。
或者在 AxiLiteCrossbar 基类中添加一个 `def formalAssertions: Boolean = false`，
AxiInterconnect override 为 true。

**但更简单的方案**: 让 buildCrossbar() 始终包含这些断言（它们是 crossbar 的通用不变量），
用 `GenerationFlags.formal { }` 包裹，只有 formal 生成时才会包含。

→ 最终方案: 在 AxiLiteCrossbar.buildCrossbar() 末尾添加形式断言。

### Task 7: 重构 MmioDecoder

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/MmioDecoder.scala` (全量重写)

- [ ] **Step 1: 用 AxiLiteCrossbar 重写 MmioDecoder**

```scala
package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** MmioDecoder — MMIO区二级地址解码器
  *
  * 继承 AxiLiteCrossbar 基类，只需定义 IO 和地址解码。
  *
  * 地址映射（相对于0x8000_0000的偏移，按addr[15:12]选择）:
  *   page 0x0 → slv[0]  globalCtrl
  *   page 0x1-0x4 → slv[1]  plluDebug
  *   page 0x5 → slv[2]  dmaCtrl
  *   page 0x6 → slv[3]  gbe
  *   page 0x7 → slv[4]  sd
  *   page 0x8 → slv[5]  spi
  *   page 0x9 → slv[6]  uart
  *   page 0xA → slv[7]  gpio
  *   page 0xB → slv[8]  intCtrl
  *   page 0xC → slv[9]  timer
  *   其他      → DECERR
  */
case class MmioDecoder() extends AxiLiteCrossbar {
  override def numSlaves: Int = 10

  val io = new Bundle {
    val mst = slave(AxiLite4(axiConfig))
    val slv = Vec(master(AxiLite4(axiConfig)), numSlaves)
  }

  override def mstPort: AxiLite4 = io.mst
  override def slaveList: Seq[AxiLite4] = io.slv.toSeq

  override def decodeAddr(addr: UInt): UInt = {
    val page = addr(15 downto 12)
    val sel  = UInt(4 bits)
    sel := 10
    switch(page) {
      is(U(0x0)) { sel := 0 }
      is(U(0x1), U(0x2), U(0x3), U(0x4)) { sel := 1 }
      is(U(0x5)) { sel := 2 }
      is(U(0x6)) { sel := 3 }
      is(U(0x7)) { sel := 4 }
      is(U(0x8)) { sel := 5 }
      is(U(0x9)) { sel := 6 }
      is(U(0xA)) { sel := 7 }
      is(U(0xB)) { sel := 8 }
      is(U(0xC)) { sel := 9 }
    }
    sel
  }

  // 构建 crossbar 逻辑
  buildCrossbar()
}
```

- [ ] **Step 2: 在 AxiLiteCrossbar.buildCrossbar() 末尾添加形式断言**

在 `buildCrossbar()` 方法的最后（`when(!rIdle ...)` 块之后），添加:

```scala
    // 形式验证断言 (crossbar 通用不变量)
    GenerationFlags.formal {
      import spinal.core.formal._
      assumeInitial(clockDomain.isResetActive)

      // 写通道状态互斥: wIdle 和 wWaitB 不能同时为 True
      assert(!(wIdle && wWaitB))

      // WAIT_B 状态: 最多一个从机 B.ready 被置位
      when(wWaitB) {
        val bReadyCount = slaveList.zipWithIndex.foldLeft(U(0, 2 bits)) { case (acc, (sl, _)) =>
          acc +^ sl.b.ready.asUInt(1 bits)
        }
        assert(bReadyCount <= 1)
      }

      // 读通道: rIdle 时 !arSent
      when(rIdle) {
        assert(!arSent)
      }

      // 写通道状态一致性: 非 IDLE 非 WAIT_B 不可能
      assert(wIdle || wWaitB)

      // 读通道状态一致性
      when(!rIdle) {
        assert(arSent)
      }
    }
```

- [ ] **Step 3: 重新生成 Verilog**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog" && sbt "runMain pllu.GenerateVerilogFormal"
```

- [ ] **Step 4: 运行 AxiInterconnect cocotb 测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests && make TOPLEVEL=AxiInterconnectSim MODULE=test_axi_interconnect SIM=icarus
```

预期: 全部 PASS

- [ ] **Step 5: 运行 MmioDecoder cocotb 测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests && make TOPLEVEL=MmioDecoder MODULE=test_mmio_decoder SIM=icarus
```

预期: 全部 PASS

- [ ] **Step 6: 运行 AxiInterconnect BMC 形式验证**

```bash
cd /root/gaojian/working/pllu-chip && sby -f test/formal/axi_interconnect.sby
```

预期: BMC PASS

- [ ] **Step 7: 提交**

```bash
git add rtl/src/main/scala/pllu/soc/AxiLiteCrossbar.scala rtl/src/main/scala/pllu/soc/AxiInterconnect.scala rtl/src/main/scala/pllu/soc/MmioDecoder.scala rtl/gen/AxiInterconnect.v rtl/gen/AxiInterconnectSim.v rtl/gen/MmioDecoder.v rtl/gen/formal/
git commit -m "refactor: 提取AxiLiteCrossbar基类 — AxiInterconnect+MmioDecoder去重"
```

---

## Chunk 4: 全量回归验证

### Task 8: 全量 cocotb + BMC 回归

- [ ] **Step 1: 运行全量 cocotb 测试**

逐一运行所有受影响模块的 cocotb 测试，确保无回归:

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
# 已在各 Task 中单独验证的模块: PlluUnit, DmaRequestArbiter, PlluL2Bridge, AxiInterconnect, MmioDecoder
# 额外验证上层集成:
make TOPLEVEL=PlluUnit MODULE=test_pllu_unit SIM=icarus
```

- [ ] **Step 2: 运行全量 BMC**

```bash
cd /root/gaojian/working/pllu-chip
sby -f test/formal/pllu_unit.sby
sby -f test/formal/pllu_cluster.sby
sby -f test/formal/axi_interconnect.sby
```

预期: 全部 PASS

- [ ] **Step 3: 运行 Python sim 测试确保不受影响**

```bash
cd /root/gaojian/working/pllu-chip && python -m pytest sim/test/ -v --tb=short
```

预期: 全部 301 PASS (sim 层不涉及 RTL 修改)

- [ ] **Step 4: 更新 PROGRESS.md — 清除 P2 问题**

从待解决问题列表中移除已修复的三个 P2 条目。
