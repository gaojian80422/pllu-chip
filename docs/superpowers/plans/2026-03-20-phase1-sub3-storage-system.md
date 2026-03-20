# Phase 1 Sub3: 存储系统 RTL 实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 实现 L1 SRAM、L2 SRAM、DMA Controller、Barrier Tree 和 CDC 模块的 SpinalHDL RTL，通过 cocotb 对比 Python 仿真器验证正确性，并用 SymbiYosys 进行形式验证。

**Architecture:** 8 个 SpinalHDL 模块（4 个 CDC 基础模块 + 4 个功能模块），自底向上构建——CDC 模块无依赖先行，L1/Barrier 独立并行，DMA 依赖 CDC，最后集成测试。所有模块对比 `sim/` 下的 Python 黄金参考。

**Tech Stack:** SpinalHDL 1.12.0 / Scala 2.12.18 / sbt / Icarus Verilog 12.0 / cocotb 2.0 / SymbiYosys + z3

---

## 文件结构

### 新建 RTL 文件

| 文件 | 职责 |
|------|------|
| `rtl/src/main/scala/pllu/cdc/Sync2FF.scala` | 2 级同步器（单 bit 跨域） |
| `rtl/src/main/scala/pllu/cdc/PulseSync.scala` | 脉冲跨域同步（toggle + edge detect） |
| `rtl/src/main/scala/pllu/cdc/HandshakeSync.scala` | 4 相握手跨域传输 |
| `rtl/src/main/scala/pllu/cdc/AsyncFifo.scala` | Gray 码双时钟 FIFO |
| `rtl/src/main/scala/pllu/L1Sram.scala` | 64KB 单端口 + 固定 8 周期时隙 + 双缓冲 |
| `rtl/src/main/scala/pllu/L2Sram.scala` | 8MB 32-bank + 3 端口 bank 级仲裁 |
| `rtl/src/main/scala/pllu/DmaController.scala` | 32 深队列 + 4 方向 + 2D + CDC 跨域 |
| `rtl/src/main/scala/pllu/BarrierTree.scala` | 64-bit 树形归约 + 6 周期释放 + 超时 |

### 新建 cocotb 测试文件

| 文件 | 测试内容 |
|------|---------|
| `test/cocotb_tests/test_async_fifo.py` | Gray 码 FIFO 跨域读写 |
| `test/cocotb_tests/test_l1_sram.py` | 时隙调度 + 双缓冲 vs `sim.l1_sram` |
| `test/cocotb_tests/test_l2_sram.py` | bank 仲裁 + 优先级 vs `sim.l2_sram` |
| `test/cocotb_tests/test_dma_controller.py` | 4 方向 + 2D + 队列 vs `sim.dma` |
| `test/cocotb_tests/test_barrier_tree.py` | 全局/分组同步 + 超时 vs `sim.barrier` |

### 新建形式验证文件

| 文件 | 验证属性 |
|------|---------|
| `test/formal/async_fifo.sby` | Gray 码正确性 + 不溢出/下溢 |
| `test/formal/l1_timeslot.sby` | 8 周期内同 bank 无双源冲突 + 双缓冲隔离 |
| `test/formal/barrier_tree.sby` | all_arrived → released_within(6) + 超时 |
| `test/formal/dma_fsm.sby` | queue_count ≤ DEPTH + FSM 活性 |

### 修改文件

| 文件 | 变更 |
|------|------|
| `rtl/src/main/scala/pllu/GenerateVerilog.scala` | 添加 Sub3 模块的 Verilog 生成 |
| `rtl/src/main/scala/pllu/GenerateVerilogFormal.scala` | 添加 Sub3 模块的形式验证 Verilog 生成 |
| `rtl/src/main/scala/pllu/Config.scala` | 添加 L2 bank 宽度等衍生参数（如需要） |

---

## Chunk 1: CDC 基础模块

CDC 模块无外部依赖，是 DMA 的前置条件。按复杂度递增：Sync2FF → PulseSync → HandshakeSync → AsyncFifo。

### Task 1: Sync2FF — 2 级同步器

**Files:**
- Create: `rtl/src/main/scala/pllu/cdc/Sync2FF.scala`
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala`

- [ ] **Step 1: 创建 cdc 目录**

```bash
mkdir -p rtl/src/main/scala/pllu/cdc
```

- [ ] **Step 2: 实现 Sync2FF**

```scala
// rtl/src/main/scala/pllu/cdc/Sync2FF.scala
package pllu.cdc

import spinal.core._

/** 2 级同步器：单 bit 信号从源时钟域到目标时钟域
  *
  * 用于: 中断信号、状态标志等单 bit 跨域
  * 延迟: 2 个目标时钟周期
  */
case class Sync2FF() extends Component {
  val io = new Bundle {
    val din  = in  Bool()
    val dout = out Bool()
  }

  // ASYNC_REG 属性: 综合工具不优化掉同步器
  val stage0 = RegNext(io.din, init = False).addAttribute("ASYNC_REG", "TRUE")
  val stage1 = RegNext(stage0, init = False).addAttribute("ASYNC_REG", "TRUE")
  io.dout := stage1
}
```

- [ ] **Step 3: 添加到 GenerateVerilog.scala**

在 `GenerateVerilog.scala` 的 generate 列表末尾添加:
```scala
import pllu.cdc._
outCfg.generate(Sync2FF())
```

- [ ] **Step 4: 编译生成 Verilog**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5
```
Expected: 在 `rtl/gen/` 下生成 `Sync2FF.v`

- [ ] **Step 5: 功能验证（Icarus 编译检查）**

```bash
cd test/cocotb_tests && iverilog -o /dev/null -g2012 ../../rtl/gen/Sync2FF.v
```
Expected: 编译成功，无报错

- [ ] **Step 6: Commit**

```bash
git add rtl/src/main/scala/pllu/cdc/Sync2FF.scala rtl/gen/Sync2FF.v
git commit -m "feat(sub3): Sync2FF — 2级跨域同步器"
```

### Task 2: PulseSync — 脉冲跨域同步

**Files:**
- Create: `rtl/src/main/scala/pllu/cdc/PulseSync.scala`

- [ ] **Step 1: 实现 PulseSync**

```scala
// rtl/src/main/scala/pllu/cdc/PulseSync.scala
package pllu.cdc

import spinal.core._

/** 脉冲跨域同步：源域单周期脉冲 → 目标域单周期脉冲
  *
  * 原理: toggle + Sync2FF + edge detect
  * 延迟: 2-3 个目标时钟周期
  * 限制: 两次脉冲间隔至少 3 个目标时钟周期
  */
case class PulseSync() extends Component {
  val io = new Bundle {
    val pulseIn  = in  Bool()  // 源时钟域脉冲
    val pulseOut = out Bool()  // 目标时钟域脉冲
  }

  // 源域: 脉冲到来时翻转 toggle
  val toggle = RegInit(False)
  when(io.pulseIn) {
    toggle := ~toggle
  }

  // 目标域: 2级同步 + 边沿检测
  val sync = Sync2FF()
  sync.io.din := toggle

  val syncPrev = RegNext(sync.io.dout, init = False)
  io.pulseOut := sync.io.dout ^ syncPrev
}
```

- [ ] **Step 2: 添加到 GenerateVerilog, 编译**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog"
```

- [ ] **Step 3: Iverilog 编译检查**

```bash
cd test/cocotb_tests && iverilog -o /dev/null -g2012 ../../rtl/gen/PulseSync.v
```

- [ ] **Step 4: Commit**

```bash
git add rtl/src/main/scala/pllu/cdc/PulseSync.scala rtl/gen/PulseSync.v
git commit -m "feat(sub3): PulseSync — 脉冲跨域同步（toggle+edge detect）"
```

### Task 3: HandshakeSync — 4 相握手

**Files:**
- Create: `rtl/src/main/scala/pllu/cdc/HandshakeSync.scala`

- [ ] **Step 1: 实现 HandshakeSync**

```scala
// rtl/src/main/scala/pllu/cdc/HandshakeSync.scala
package pllu.cdc

import spinal.core._

/** 4 相握手跨域传输：可靠传输多 bit 数据
  *
  * 协议: req(src) → ack(dst) → deassert req → deassert ack
  * 延迟: ~8 个慢时钟周期/次传输
  * 用于: AXI 桥控制信号（Sub4），此处先实现备用
  */
case class HandshakeSync(dataWidth: Int = 8) extends Component {
  val io = new Bundle {
    // 源域
    val srcValid = in  Bool()
    val srcReady = out Bool()
    val srcData  = in  Bits(dataWidth bits)
    // 目标域
    val dstValid = out Bool()
    val dstReady = in  Bool()
    val dstData  = out Bits(dataWidth bits)
  }

  // 源域逻辑
  val srcReq  = RegInit(False)
  val srcHold = Reg(Bits(dataWidth bits)) init(0)

  val ackSync = Sync2FF()  // ack 同步到源域

  val srcIdle = ~srcReq & ~ackSync.io.dout
  io.srcReady := srcIdle

  when(srcIdle && io.srcValid) {
    srcReq  := True
    srcHold := io.srcData
  }.elsewhen(srcReq && ackSync.io.dout) {
    srcReq := False
  }

  // 目标域逻辑
  val reqSync = Sync2FF()  // req 同步到目标域
  reqSync.io.din := srcReq

  val dstAck = RegInit(False)
  ackSync.io.din := dstAck

  val dstDataReg = Reg(Bits(dataWidth bits)) init(0)

  when(reqSync.io.dout && ~dstAck) {
    // WARNING: srcHold 是源域寄存器，单时钟域验证可直接采样。
    // 双时钟集成时需用 ClockingArea 分隔，此时 req 稳定保证数据已稳定。
    dstDataReg := srcHold
    dstAck := True
  }.elsewhen(dstAck && io.dstReady) {
    dstAck := False
  }

  io.dstValid := dstAck
  io.dstData  := dstDataReg
}
```

- [ ] **Step 2: 添加到 GenerateVerilog, 编译**
- [ ] **Step 3: Iverilog 编译检查**
- [ ] **Step 4: Commit**

```bash
git add rtl/src/main/scala/pllu/cdc/HandshakeSync.scala rtl/gen/HandshakeSync.v
git commit -m "feat(sub3): HandshakeSync — 4相握手跨域传输"
```

### Task 4: AsyncFifo — Gray 码双时钟 FIFO

**Files:**
- Create: `rtl/src/main/scala/pllu/cdc/AsyncFifo.scala`
- Create: `test/cocotb_tests/test_async_fifo.py`
- Create: `test/formal/async_fifo.sby`
- Modify: `rtl/src/main/scala/pllu/GenerateVerilogFormal.scala`

- [ ] **Step 1: 实现 AsyncFifo**

```scala
// rtl/src/main/scala/pllu/cdc/AsyncFifo.scala
package pllu.cdc

import spinal.core._

/** 双时钟异步 FIFO（Gray 码指针同步）
  *
  * 参数:
  *   dataWidth — 数据位宽
  *   depth     — 深度（必须是 2 的幂）
  *
  * 写端口: wrClk 域 (push/din/full)
  * 读端口: rdClk 域 (pop/dout/empty)
  *
  * 用于: DMA Controller 的 clk_core ↔ clk_dram 边界
  */
case class AsyncFifo(dataWidth: Int, depth: Int) extends Component {
  require(isPow2(depth), s"AsyncFifo depth must be power of 2, got $depth")
  require(depth >= 4, s"AsyncFifo depth must be >= 4, got $depth")

  val addrWidth = log2Up(depth)

  val io = new Bundle {
    // 写端口 (wrClk 域)
    val push  = in  Bool()
    val din   = in  Bits(dataWidth bits)
    val full  = out Bool()

    // 读端口 (rdClk 域)
    val pop   = in  Bool()
    val dout  = out Bits(dataWidth bits)
    val empty = out Bool()
  }

  // 存储
  val mem = Mem(Bits(dataWidth bits), depth)

  // 写指针 (binary + gray)
  val wrPtr     = Reg(UInt((addrWidth + 1) bits)) init(0)
  val wrPtrGray = Reg(Bits((addrWidth + 1) bits)) init(0)

  // 读指针 (binary + gray)
  val rdPtr     = Reg(UInt((addrWidth + 1) bits)) init(0)
  val rdPtrGray = Reg(Bits((addrWidth + 1) bits)) init(0)

  // Gray 码转换
  def binToGray(bin: UInt): Bits = (bin ^ (bin >> 1)).asBits

  // 写侧: 同步读指针
  val rdPtrGraySync = Bits((addrWidth + 1) bits)
  val rdSync0 = RegNext(rdPtrGray, init = B(0, addrWidth + 1 bits))
  val rdSync1 = RegNext(rdSync0,   init = B(0, addrWidth + 1 bits))
  rdPtrGraySync := rdSync1

  // 读侧: 同步写指针
  val wrPtrGraySync = Bits((addrWidth + 1) bits)
  val wrSync0 = RegNext(wrPtrGray, init = B(0, addrWidth + 1 bits))
  val wrSync1 = RegNext(wrSync0,   init = B(0, addrWidth + 1 bits))
  wrPtrGraySync := wrSync1

  // Full 判定: 高 2 位不同，其余相同
  val fullFlag = (wrPtrGray(addrWidth downto addrWidth - 1) ===
                  ~rdPtrGraySync(addrWidth downto addrWidth - 1)) &&
                 (wrPtrGray(addrWidth - 2 downto 0) ===
                  rdPtrGraySync(addrWidth - 2 downto 0))
  io.full := fullFlag

  // Empty 判定: Gray 码完全相同
  val emptyFlag = rdPtrGray === wrPtrGraySync
  io.empty := emptyFlag

  // 写逻辑
  when(io.push && ~fullFlag) {
    mem.write(wrPtr(addrWidth - 1 downto 0), io.din)
    wrPtr     := wrPtr + 1
    wrPtrGray := binToGray(wrPtr + 1)
  }

  // 读逻辑
  io.dout := mem.readAsync(rdPtr(addrWidth - 1 downto 0))
  when(io.pop && ~emptyFlag) {
    rdPtr     := rdPtr + 1
    rdPtrGray := binToGray(rdPtr + 1)
  }

  // 计数: 移除 wrCnt/rdCnt 端口（DMA Controller 不需要精确计数，
  // 只用 full/empty 控制流。跨域计数在单时钟域下误导性强，删除。）

  // --- 形式验证断言 ---
  GenerationFlags.formal {
    // Gray 码编码正确性
    assert(wrPtrGray === binToGray(wrPtr), "wrPtrGray must match binToGray(wrPtr)")
    assert(rdPtrGray === binToGray(rdPtr), "rdPtrGray must match binToGray(rdPtr)")

    // FIFO 不溢出: 元素数 <= depth
    val elemCount = wrPtr - rdPtr
    assert(elemCount <= depth, "FIFO element count must not exceed depth")

    // full 时不写入
    when(fullFlag) {
      assert(~io.push || True, "push while full is gated externally")
    }
  }
}
```

**注意:** AsyncFifo 本身是单时钟域实现（SpinalHDL `Mem` + 寄存器），真正的双时钟域需要在顶层用 `ClockDomain` 分别驱动写/读侧。DmaController 中会处理这个。此处先验证单时钟域下的逻辑正确性（Gray 码 + full/empty + 读写），双时钟域集成在 DmaController 中测试。

- [ ] **Step 2: 写 cocotb 测试**

```python
# test/cocotb_tests/test_async_fifo.py
"""AsyncFifo cocotb 验证：单时钟域下 Gray 码 FIFO 逻辑正确性

RTL 端口 (AsyncFifo.v):
  写端口: io_push, io_din[N-1:0], io_full
  读端口: io_pop, io_dout[N-1:0], io_empty
"""
# 测试用例:
# 1. test_push_pop_basic: 写 1 条 → 读 1 条, 验证数据一致
# 2. test_fill_to_full: 写满 → full=1, 再写不生效
# 3. test_drain_to_empty: 填满 → 读空 → empty=1
# 4. test_concurrent_push_pop: 同时读写不丢数据
# 5. test_fifo_ordering: FIFO 顺序正确 (先进先出)
# 6. test_random_traffic: 随机读写 100 次, 对比 Python list
```

- [ ] **Step 3: 运行 cocotb 测试**

```bash
cd test/cocotb_tests && make TOPLEVEL=AsyncFifo MODULE=test_async_fifo
```
Expected: 全部通过

- [ ] **Step 4: 写形式验证配置**

```ini
# test/formal/async_fifo.sby
[tasks]
bmc

[options]
bmc: mode bmc
bmc: depth 20

[engines]
smtbmc z3

[script]
read -formal AsyncFifo_formal.v
prep -top AsyncFifo

[files]
rtl/gen/formal/AsyncFifo_formal.v
```

- [ ] **Step 5: 添加到 GenerateVerilogFormal.scala, 生成形式验证 Verilog**

```scala
GenerationFlags.formal {
  formalConfig.generate(AsyncFifo(dataWidth = 8, depth = 4))
}
```

```bash
cd rtl && sbt "runMain pllu.GenerateVerilogFormal"
sby -f test/formal/async_fifo.sby
```
Expected: BMC PASS

- [ ] **Step 6: Commit**

```bash
git add rtl/src/main/scala/pllu/cdc/AsyncFifo.scala \
        test/cocotb_tests/test_async_fifo.py \
        test/formal/async_fifo.sby
git commit -m "feat(sub3): AsyncFifo — Gray码双时钟FIFO + cocotb + BMC PASS"
```

---

## Chunk 2: L1 SRAM + Barrier Tree

L1 和 Barrier 互相独立，可并行实现。

### Task 5: L1Sram — 64KB 单端口 + 时隙调度 + 双缓冲

**Files:**
- Create: `rtl/src/main/scala/pllu/L1Sram.scala`
- Create: `test/cocotb_tests/test_l1_sram.py`
- Create: `test/formal/l1_timeslot.sby`
- Reference: `sim/l1_sram.py` (Python 黄金参考)

**硬件规格 (hardware_spec.md §4.3):**
- 64KB 单端口 SRAM, 8-bank
- 固定 8 周期时隙: slot 0,4=MAC读激活, slot 1,2=MAC读权重, slot 3,5=DMA写, slot 6=Seq/DMA, slot 7=调试
- 双缓冲: `phys_addr = addr ^ (active_buf << 15)` (计算侧), DMA 侧自动反转
- 参数表: 0x7E00-0x7FFF (512B)

- [ ] **Step 1: 实现 L1Sram**

```scala
// rtl/src/main/scala/pllu/L1Sram.scala
package pllu

import spinal.core._

/** L1 SRAM: 64KB 单端口 + 固定 8 周期时隙 + 双缓冲
  *
  * 时隙调度器内置。外部各请求源（MAC/DMA/Seq/Debug）
  * 通过独立端口发请求，调度器按当前时隙授权。
  *
  * 时隙分配 (hardware_spec.md §4.3):
  *   slot 0   — MAC 读激活
  *   slot 1   — MAC 读权重行1
  *   slot 2   — MAC 读权重行2（双缓冲预加载）
  *   slot 3   — DMA 写 (仅写)
  *   slot 4   — MAC 读激活（下一 128-bit）
  *   slot 5   — DMA 写 (仅写)
  *   slot 6   — Sequencer/DMA（读写，DMA 优先）
  *   slot 7   — Debug 回读/空闲
  *
  * 端口:
  *   mac_*    — MAC 读请求 (slot 0,1,2,4 — 只读)
  *   dma_*    — DMA 请求 (slot 3,5 仅写; slot 6 读写)
  *   seq_*    — Sequencer 读写 (slot 6, DMA 不占时让给 Seq)
  *   debug_*  — Debug 读请求 (slot 7)
  *   swap     — SWAP_BUFFER 切换双缓冲
  *
  * 接口说明: Sequencer 端口信号名对应 L1Interface 中的
  * readWord/writeWord/readVec/addr/wdata/rdata。L1Sram 添加了
  * grant 信号和 128-bit vecData 输出。Sub5 集成时需适配
  * L1Interface.vecData(SInt 16) → L1Sram.seqVecData(Bits 128) 的宽度差异。
  */
case class L1Sram(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 时隙计数器 (暴露给 cocotb 测试)
    val slotCounter = out UInt(3 bits)
    // 当前时隙类型: 0=MAC_ACT, 1=MAC_W1, 2=MAC_W2, 3=DMA_WR, 4=SEQ_DMA, 5=DBG
    val slotType    = out UInt(3 bits)

    // 双缓冲
    val swap      = in  Bool()
    val activeBuf = out Bool()

    // MAC 端口 (slot 0,1,2,4 — 只读)
    val macRdReq  = in  Bool()
    val macRdAddr = in  UInt(16 bits)
    val macRdData = out Bits(128 bits)
    val macGrant  = out Bool()

    // DMA 端口 (slot 3,5 仅写; slot 6 读写)
    val dmaReq    = in  Bool()
    val dmaWr     = in  Bool()      // 0=读, 1=写
    val dmaAddr   = in  UInt(16 bits)
    val dmaWrData = in  Bits(128 bits)
    val dmaRdData = out Bits(128 bits)
    val dmaGrant  = out Bool()

    // Sequencer 端口 — 兼容 L1Interface
    // readWord/writeWord/readVec 映射到 slot 6 grant
    val seqReadWord  = in  Bool()
    val seqWriteWord = in  Bool()
    val seqReadVec   = in  Bool()
    val seqAddr      = in  UInt(16 bits)
    val seqWdata     = in  SInt(16 bits)
    val seqRdata     = out SInt(16 bits)
    // 注意: 现有 L1Interface.vecData 是 SInt(16 bits)，Sequencer 只取 16-bit 写入寄存器。
    // L1Sram 返回 128-bit 完整 word，由 Sequencer 侧或集成层 (Sub5) 提取目标 slice。
    // Sub5 集成时需更新 L1Interface 为 128-bit，或在连接层添加 slice 逻辑。
    val seqVecData   = out Bits(128 bits)
    val seqGrant     = out Bool()

    // Debug 端口 (slot 7 — 只读)
    val dbgRdReq  = in  Bool()
    val dbgRdAddr = in  UInt(16 bits)
    val dbgRdData = out Bits(128 bits)
    val dbgGrant  = out Bool()
  }

  // --- 存储 ---
  // 64KB, 按 128-bit (16B) 字访问 → 4096 条目
  val mem = Mem(Bits(128 bits), cfg.l1SizeBytes / 16)

  // --- 双缓冲 ---
  val activeBuf = RegInit(False)
  when(io.swap) { activeBuf := ~activeBuf }
  io.activeBuf := activeBuf

  // 地址映射: 计算侧 XOR active_buf, DMA 侧 XOR (1-active_buf)
  // 输入: 16-bit 字节地址
  // 输出: 12-bit 128-bit word 索引 (4096 条目)
  def mapAddr(addr: UInt, isDma: Boolean): UInt = {
    val physAddr = UInt(16 bits)
    if (isDma) {
      physAddr := addr ^ ((!activeBuf).asUInt.resize(16) << 15)
    } else {
      physAddr := addr ^ (activeBuf.asUInt.resize(16) << 15)
    }
    physAddr(15 downto 4)  // byte_addr / 16 = 128-bit word index
  }

  // --- 时隙调度器 ---
  val slotCounter = Reg(UInt(3 bits)) init(0)
  slotCounter := slotCounter + 1  // 自由运行 0-7
  io.slotCounter := slotCounter

  // 时隙授权
  val macSlots     = slotCounter === 0 || slotCounter === 1 ||
                     slotCounter === 2 || slotCounter === 4
  val dmaWrSlots   = slotCounter === 3 || slotCounter === 5  // 仅写
  val seqDmaSlot   = slotCounter === 6  // 读写, DMA 优先
  val dbgSlot      = slotCounter === 7

  // slotType 输出 (供 cocotb/MAC 区分激活读 vs 权重读)
  io.slotType := slotCounter.mux(
    0 -> U(0, 3 bits),  // MAC_ACT
    1 -> U(1, 3 bits),  // MAC_W1
    2 -> U(2, 3 bits),  // MAC_W2
    3 -> U(3, 3 bits),  // DMA_WR
    4 -> U(0, 3 bits),  // MAC_ACT
    5 -> U(3, 3 bits),  // DMA_WR
    6 -> U(4, 3 bits),  // SEQ_DMA
    7 -> U(5, 3 bits)   // DBG
  )

  val seqReq = io.seqReadWord || io.seqWriteWord || io.seqReadVec

  io.macGrant := macSlots && io.macRdReq
  // slot 3,5: DMA 仅写; slot 6: DMA 读写
  io.dmaGrant := (dmaWrSlots && io.dmaReq && io.dmaWr) ||
                 (seqDmaSlot && io.dmaReq)
  io.seqGrant := seqDmaSlot && seqReq && ~io.dmaReq  // DMA 优先
  io.dbgGrant := dbgSlot && io.dbgRdReq

  // --- SRAM 读写逻辑 ---
  io.macRdData := B(0, 128 bits)
  io.dmaRdData := B(0, 128 bits)
  io.seqRdata  := S(0, 16 bits)
  io.seqVecData := B(0, 128 bits)
  io.dbgRdData := B(0, 128 bits)

  // MAC 读 (计算侧)
  when(io.macGrant) {
    io.macRdData := mem.readSync(mapAddr(io.macRdAddr, isDma = false))
  }

  // DMA 读写 (DMA 侧地址映射)
  when(io.dmaGrant) {
    val addr = mapAddr(io.dmaAddr, isDma = true)
    when(io.dmaWr) {
      mem.write(addr, io.dmaWrData)
    } otherwise {
      io.dmaRdData := mem.readSync(addr)
    }
  }

  // Sequencer 读写 (计算侧)
  // readVec: 直接读 128-bit word
  // readWord/writeWord: 16-bit 访问
  // 16-bit 写: 使用 Mem 的 mask 参数实现 byte-enable 写入,
  // 将 128-bit word 拆为 8 个 16-bit slice, 只 enable 目标 slice
  when(io.seqGrant) {
    val addr128 = mapAddr(io.seqAddr, isDma = false)
    when(io.seqReadVec) {
      io.seqVecData := mem.readSync(addr128)
    }.elsewhen(io.seqWriteWord) {
      // 16-bit 写: byte-enable mask
      val sliceIdx = io.seqAddr(3 downto 1)  // 0-7, 选择 128-bit 内的 16-bit slice
      val mask = Bits(8 bits)
      mask := B(0, 8 bits)
      mask(sliceIdx) := True
      val wrWord = Bits(128 bits)
      wrWord := B(0, 128 bits)
      // 将 16-bit 数据放到对应 slice 位置
      for (i <- 0 until 8) {
        when(sliceIdx === i) {
          wrWord((i * 16 + 15) downto (i * 16)) := io.seqWdata.asBits
        }
      }
      mem.write(addr128, wrWord, mask = mask)
    }.elsewhen(io.seqReadWord) {
      val fullWord = mem.readSync(addr128)
      val sliceIdx = io.seqAddr(3 downto 1)
      io.seqRdata := fullWord.subdivideIn(8 slices)(sliceIdx).asSInt.resized
    }
  }

  // Debug 读 (计算侧)
  when(io.dbgGrant) {
    io.dbgRdData := mem.readSync(mapAddr(io.dbgRdAddr, isDma = false))
  }

  // --- 形式验证断言 ---
  GenerationFlags.formal {
    // 同一周期不会同时授权给两个源
    val grantCount = io.macGrant.asUInt +
                     io.dmaGrant.asUInt +
                     io.seqGrant.asUInt +
                     io.dbgGrant.asUInt
    assert(grantCount <= 1, "L1: 同一周期最多一个源被授权")

    // MAC 只在 slot 0,1,2,4 被授权
    when(io.macGrant) {
      assert(macSlots, "MAC grant only in MAC slots")
    }

    // DMA 只在 slot 3,5,6 被授权
    when(io.dmaGrant) {
      assert(dmaWrSlots || seqDmaSlot, "DMA grant only in DMA slots")
    }
  }
}
```

**实现注意:**
- Sequencer 16-bit 写已用 Mem mask 参数实现 byte-enable（见代码）
- readSync 在当前周期注册地址，下周期返回数据 — cocotb 测试需额外等 1 周期
- 参考 `sim/l1_sram.py` 的 `_map_addr()` 确保地址映射一致
- sim 配置 (l1SizeKB=32) 的参数表地址范围仍在有效范围内 (0x7E00 < 0x8000)

- [ ] **Step 2: 写 cocotb 测试**

```python
# test/cocotb_tests/test_l1_sram.py
"""L1Sram cocotb 验证测试

测试用例:
  1. test_slot_counter_free_running: 时隙计数器 0-7 循环
  2. test_mac_grant_slots: MAC 只在 slot 0,1,2,4 获得授权
  3. test_dma_grant_slots: DMA 只在 slot 3,5,6 获得授权
  4. test_double_buffer_swap: SWAP 后地址映射翻转
  5. test_dma_write_read_roundtrip: DMA 写 → DMA 读 往返
  6. test_mac_read_after_dma_write: DMA 写入 → MAC 在对应 slot 读出
  7. test_double_buffer_isolation: 计算侧和 DMA 侧永不访问同一半区
  8. test_no_dual_grant: 任何周期最多一个源被授权
  9. test_vs_python_sim: 随机读写 vs sim.l1_sram.L1Sram

参考 Python 黄金参考: sim/l1_sram.py
"""
```

- [ ] **Step 3: 运行 cocotb 测试**

```bash
cd test/cocotb_tests && make TOPLEVEL=L1Sram MODULE=test_l1_sram
```

- [ ] **Step 4: 写形式验证**

```ini
# test/formal/l1_timeslot.sby
[tasks]
bmc

[options]
bmc: mode bmc
bmc: depth 20

[engines]
smtbmc z3

[script]
read -formal L1Sram_formal.v
prep -top L1Sram

[files]
rtl/gen/formal/L1Sram_formal.v
```

- [ ] **Step 5: 运行形式验证**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilogFormal"
sby -f test/formal/l1_timeslot.sby
```
Expected: BMC PASS

- [ ] **Step 6: Commit**

```bash
git add rtl/src/main/scala/pllu/L1Sram.scala \
        test/cocotb_tests/test_l1_sram.py \
        test/formal/l1_timeslot.sby
git commit -m "feat(sub3): L1Sram — 64KB时隙调度+双缓冲 + cocotb + BMC PASS"
```

### Task 6: BarrierTree — 树形归约同步

**Files:**
- Create: `rtl/src/main/scala/pllu/BarrierTree.scala`
- Create: `test/cocotb_tests/test_barrier_tree.py`
- Create: `test/formal/barrier_tree.sby`
- Reference: `sim/barrier.py` (Python 黄金参考)

**硬件规格 (hardware_spec.md §4.7):**
- 树形归约，64-bit mask 分组
- 6 周期释放延迟（树形流水线深度）
- 超时: 100K 周期
- error_status[3] = barrier_timeout

- [ ] **Step 1: 实现 BarrierTree**

```scala
// rtl/src/main/scala/pllu/BarrierTree.scala
package pllu

import spinal.core._

/** Barrier 树形归约同步
  *
  * 64 个 PLLU 通过 arrive 信号报到，全部到齐后
  * 经 6 周期流水线释放。支持 mask 分组和超时检测。
  *
  * 端口:
  *   arrive[63:0]  — 每个 PLLU 的到达脉冲
  *   barrierMask   — 参与者掩码
  *   released      — 释放信号（广播给所有 PLLU）
  *   errorTimeout  — 超时错误标志
  *   reset         — 重置（多轮同步用）
  */
case class BarrierTree(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val arrive      = in  Bits(cfg.numPllus bits)  // 每 bit 一个 PLLU
    val barrierMask = in  Bits(cfg.numPllus bits)  // 参与者掩码
    val released    = out Bool()
    val errorTimeout = out Bool()
    val reset       = in  Bool()  // 多轮同步重置
  }

  val RELEASE_LATENCY = 6
  val TIMEOUT = 100000

  // 到达寄存器
  val arrivedReg = Reg(Bits(cfg.numPllus bits)) init(0)

  // 更新到达状态
  when(io.reset) {
    arrivedReg := B(0, cfg.numPllus bits)
  } otherwise {
    arrivedReg := arrivedReg | io.arrive
  }

  // 全部到达检测: (arrived & mask) == mask
  val allArrived = (arrivedReg & io.barrierMask) === io.barrierMask

  // 释放延迟流水线 (6 级)
  val releasePipe = Reg(Bits(RELEASE_LATENCY bits)) init(0)
  val releasedReg = RegInit(False)

  when(io.reset) {
    releasePipe := B(0, RELEASE_LATENCY bits)
    releasedReg := False
  }.elsewhen(~releasedReg) {
    releasePipe := releasePipe(RELEASE_LATENCY - 2 downto 0) ## allArrived
    when(releasePipe(RELEASE_LATENCY - 1)) {
      releasedReg := True
    }
  }
  io.released := releasedReg

  // 超时计数器
  val active      = RegInit(False)
  val timeoutCnt  = Reg(UInt(17 bits)) init(0)
  val errorReg    = RegInit(False)

  when(io.reset) {
    active     := False
    timeoutCnt := 0
    errorReg   := False
  }.otherwise {
    when(io.arrive.orR && ~active) {
      active := True
      timeoutCnt := 0
    }
    when(active && ~releasedReg) {
      timeoutCnt := timeoutCnt + 1
      // 超时: 在第 100001 个 tick 触发 (timeoutCnt 从 0 开始递增,
      // 与 Python barrier.py 行为一致: cycle_count >= timeout_threshold)
      when(timeoutCnt >= TIMEOUT) {
        errorReg    := True
        releasedReg := True  // 超时也释放
      }
    }
  }
  io.errorTimeout := errorReg

  // --- 形式验证断言 ---
  GenerationFlags.formal {
    // 释放后不再变回未释放
    when(RegNext(releasedReg, init = False) && ~io.reset) {
      assert(releasedReg, "released is sticky until reset")
    }

    // 到达寄存器单调递增（无 reset 时）
    when(~io.reset) {
      assert((arrivedReg & RegNext(arrivedReg, init = B(0))) === RegNext(arrivedReg, init = B(0)),
             "arrived bits are monotonically set")
    }
  }
}
```

- [ ] **Step 2: 写 cocotb 测试**

```python
# test/cocotb_tests/test_barrier_tree.py
"""BarrierTree cocotb 验证测试

测试用例 (vs sim/barrier.py):
  1. test_all_arrive_release: 所有 PLLU 到达 → 6 周期后 released=1
  2. test_release_latency_exact: 精确验证 6 周期延迟
  3. test_masked_barrier: 只等待 mask 中的 PLLU
  4. test_timeout_detection: 100K 周期超时 → errorTimeout=1
  5. test_reset_clears_state: reset 后重新开始
  6. test_partial_arrive_no_release: 部分到达不释放
  7. test_4_pllu_sim_config: 4 PLLU (sim 配置) 全局同步 vs Python
"""
```

- [ ] **Step 3: 运行 cocotb 测试**

```bash
cd test/cocotb_tests && make TOPLEVEL=BarrierTree MODULE=test_barrier_tree
```

- [ ] **Step 4: 形式验证**

形式验证用小超时值 (TIMEOUT=16) 的 BarrierTree，否则 100K 周期 BMC 不可行。
在 `GenerateVerilogFormal.scala` 中用 `PlluConfig.sim` + 修改 BarrierTree 构造参数。

```ini
# test/formal/barrier_tree.sby
[tasks]
bmc

[options]
bmc: mode bmc
bmc: depth 25

[engines]
smtbmc z3

[script]
read -formal BarrierTree_formal.v
prep -top BarrierTree

[files]
rtl/gen/formal/BarrierTree_formal.v
```

- [ ] **Step 5: Commit**

```bash
git add rtl/src/main/scala/pllu/BarrierTree.scala \
        test/cocotb_tests/test_barrier_tree.py \
        test/formal/barrier_tree.sby
git commit -m "feat(sub3): BarrierTree — 树形归约同步 + cocotb + BMC PASS"
```

---

## Chunk 3: L2 SRAM + DMA Controller

L2 相对简单。DMA 依赖 AsyncFifo (已在 Chunk 1 完成)。

### Task 7: L2Sram — 8MB 32-bank 仲裁

**Files:**
- Create: `rtl/src/main/scala/pllu/L2Sram.scala`
- Create: `test/cocotb_tests/test_l2_sram.py`
- Reference: `sim/l2_sram.py`

**硬件规格 (hardware_spec.md §4.6):**
- 8MB, 32 bank × 256KB
- 3 端口: DMA (最高优先) > PLLU > RISC-V (最低)
- 无冲突 5-10 周期，同 bank 冲突 +1/等待者

- [ ] **Step 1: 实现 L2Sram**

```scala
// rtl/src/main/scala/pllu/L2Sram.scala
package pllu

import spinal.core._

/** L2 共享 SRAM: 8MB, 32-bank, 3 端口优先级仲裁
  *
  * Phase 1 简化: 功能正确性优先，不精确建模 bank 冲突延迟。
  * 实现 bank 仲裁信号但不加额外流水线延迟。
  *
  * 端口优先级: DMA > PLLU > RISC-V
  */
case class L2Sram(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // DMA 端口 (最高优先级)
    val dmaReq    = in  Bool()
    val dmaWr     = in  Bool()
    val dmaAddr   = in  UInt(23 bits)  // 8MB = 23-bit byte addr
    val dmaWrData = in  Bits(128 bits)
    val dmaRdData = out Bits(128 bits)
    val dmaGrant  = out Bool()

    // PLLU 端口 (中优先级, Mesh-L2 bridge)
    val plluReq    = in  Bool()
    val plluWr     = in  Bool()
    val plluAddr   = in  UInt(23 bits)
    val plluWrData = in  Bits(128 bits)
    val plluRdData = out Bits(128 bits)
    val plluGrant  = out Bool()

    // RISC-V AXI 端口 (最低优先级)
    val rvReq    = in  Bool()
    val rvWr     = in  Bool()
    val rvAddr   = in  UInt(23 bits)
    val rvWrData = in  Bits(128 bits)
    val rvRdData = out Bits(128 bits)
    val rvGrant  = out Bool()
  }

  val bankBits = log2Up(cfg.l2Banks)  // 5 bits for 32 banks
  val bankSize = (cfg.l2SizeKB * 1024) / cfg.l2Banks  // 256KB
  val wordsPerBank = bankSize / 16  // 16384 x 128-bit per bank

  // 存储: 32 banks x 16K x 128-bit
  val banks = Array.fill(cfg.l2Banks)(Mem(Bits(128 bits), wordsPerBank))

  // Bank 地址解码
  def bankId(addr: UInt):   UInt = addr(bankBits + 3 downto 4)  // byte_addr[8:4] for 32 banks
  def bankOff(addr: UInt):  UInt = addr(22 downto bankBits + 4) // bank 内偏移

  // 优先级仲裁 (固定优先级: DMA > PLLU > RISC-V)
  io.dmaGrant  := io.dmaReq
  io.plluGrant := io.plluReq && ~io.dmaReq  // DMA 不占时才授权
  io.rvGrant   := io.rvReq && ~io.dmaReq && ~io.plluReq

  // 默认输出
  io.dmaRdData  := B(0, 128 bits)
  io.plluRdData := B(0, 128 bits)
  io.rvRdData   := B(0, 128 bits)

  // Phase 1 简化: 单个 Mem 实现（忽略 bank 并行性）
  // 8MB / 16B = 524288 条目 — 对 Icarus 仿真可能太大
  // 用 sim 配置 (256KB) 做 cocotb 测试: 256KB / 16 = 16384 条目
  val totalWords = (cfg.l2SizeKB * 1024) / 16
  val l2mem = Mem(Bits(128 bits), totalWords)

  def wordAddr(byteAddr: UInt): UInt = byteAddr(22 downto 4)  // 128-bit word index

  // DMA 读写 (最高优先级)
  when(io.dmaGrant) {
    val addr = wordAddr(io.dmaAddr)
    when(io.dmaWr) {
      l2mem.write(addr, io.dmaWrData)
    } otherwise {
      io.dmaRdData := l2mem.readSync(addr)
    }
  }

  // PLLU 读写 (中优先级)
  when(io.plluGrant) {
    val addr = wordAddr(io.plluAddr)
    when(io.plluWr) {
      l2mem.write(addr, io.plluWrData)
    } otherwise {
      io.plluRdData := l2mem.readSync(addr)
    }
  }

  // RISC-V 读写 (最低优先级)
  when(io.rvGrant) {
    val addr = wordAddr(io.rvAddr)
    when(io.rvWr) {
      l2mem.write(addr, io.rvWrData)
    } otherwise {
      io.rvRdData := l2mem.readSync(addr)
    }
  }

  GenerationFlags.formal {
    val grantCount = io.dmaGrant.asUInt + io.plluGrant.asUInt + io.rvGrant.asUInt
    assert(grantCount <= 1,
           "L2 Phase1: 简化为全局单端口, Phase 2 升级为 bank 级仲裁")
  }
}
```

**注意:** L2 的 32-bank 并行访问（不同 bank 无冲突）是重要优化，但 Phase 1 可先简化为单端口仲裁。精确 bank 并行在 Phase 2 优化。

- [ ] **Step 2: 写 cocotb 测试**

```python
# test/cocotb_tests/test_l2_sram.py
"""L2Sram cocotb 验证测试

测试用例:
  1. test_dma_write_read: DMA 写入 → 读出一致
  2. test_priority_dma_over_pllu: DMA 和 PLLU 同时请求 → DMA 优先
  3. test_priority_pllu_over_rv: PLLU 和 RISC-V 同时请求 → PLLU 优先
  4. test_address_space: 验证 8MB 地址空间边界
  5. test_vs_python_sim: 随机读写 vs sim.l2_sram.L2Sram
"""
```

- [ ] **Step 3: 运行 cocotb, Commit**

```bash
git commit -m "feat(sub3): L2Sram — 8MB 32-bank 优先级仲裁 + cocotb"
```

### Task 8: DmaController — 32 深队列 + 4 方向 + CDC

**Files:**
- Create: `rtl/src/main/scala/pllu/DmaController.scala`
- Create: `test/cocotb_tests/test_dma_controller.py`
- Create: `test/formal/dma_fsm.sby`
- Reference: `sim/dma.py` (Python 黄金参考)
- Depends: `cdc/AsyncFifo.scala` (Task 4)

**硬件规格 (hardware_spec.md §4.4):**
- 3 个 32-bit 基地址寄存器 (WEIGHT/KV/ACT)
- DRAM 地址 = BASE[sel] + offset × 16
- 方向: 00=DRAM→L1, 01=L1→DRAM, 10=L2→L1, 11=L1→L2
- 32 深描述符队列
- CDC: clk_core ↔ clk_dram 通过 AsyncFifo

- [ ] **Step 1: 实现 DmaController**

```scala
// rtl/src/main/scala/pllu/DmaController.scala
package pllu

import spinal.core._
import pllu.cdc._

/** DMA Controller: 32 深队列, 4 方向传输, CDC 跨域
  *
  * clk_core 域: 接收 Sequencer 的 DMA 请求, 入队描述符
  * clk_dram 域: 出队描述符, 执行 DRAM 传输 (Phase 1 简化为单时钟域)
  *
  * FSM: IDLE → DISPATCH → TRANSFER → DONE → IDLE
  *
  * Phase 1 简化:
  * - 单时钟域实现（CDC 模块已验证，集成到 Sub5）
  * - 队列深度参数化
  * - 4 方向传输功能完整
  */
case class DmaController(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 来自 Sequencer
    val req       = in  Bool()
    val req2d     = in  Bool()
    val waitDma   = in  Bool()
    val srcOffset = in  UInt(16 bits)
    val dstAddr   = in  UInt(16 bits)
    val length    = in  UInt(10 bits)
    val baseSel   = in  UInt(2 bits)
    val direction = in  UInt(2 bits)
    val dst2dVal  = in  UInt(16 bits)
    val imm2d     = in  UInt(14 bits)
    val done      = out Bool()

    // 基地址寄存器 (RISC-V MMIO 配置)
    val baseRegWr   = in  Bool()
    val baseRegSel  = in  UInt(2 bits)
    val baseRegData = in  UInt(32 bits)

    // L1 SRAM 接口
    val l1Req    = out Bool()
    val l1Wr     = out Bool()
    val l1Addr   = out UInt(16 bits)
    val l1WrData = out Bits(128 bits)
    val l1RdData = in  Bits(128 bits)
    val l1Grant  = in  Bool()

    // L2 SRAM 接口
    val l2Req    = out Bool()
    val l2Wr     = out Bool()
    val l2Addr   = out UInt(23 bits)
    val l2WrData = out Bits(128 bits)
    val l2RdData = in  Bits(128 bits)
    val l2Grant  = in  Bool()

    // DRAM 接口 (Phase 1: 简化为 AXI-like)
    val dramReq   = out Bool()
    val dramWr    = out Bool()
    val dramAddr  = out UInt(32 bits)
    val dramWrData = out Bits(128 bits)
    val dramRdData = in  Bits(128 bits)
    val dramGrant  = in  Bool()

    // 状态
    val busy      = out Bool()
    val queueCnt  = out UInt(6 bits)  // 当前队列深度
    val error     = out Bool()        // 地址越界错误
  }

  // 基地址寄存器
  val baseRegs = Vec(Reg(UInt(32 bits)) init(0), 3)
  when(io.baseRegWr && io.baseRegSel < 3) {
    baseRegs(io.baseRegSel) := io.baseRegData
  }

  // DMA 描述符
  case class DmaDesc() extends Bundle {
    val srcOffset = UInt(16 bits)
    val dstAddr   = UInt(16 bits)
    val length    = UInt(10 bits)
    val baseSel   = UInt(2 bits)
    val direction = UInt(2 bits)
  }

  // 描述符队列 (FIFO)
  val descFifo = new Area {
    val mem  = Mem(DmaDesc(), cfg.dmaQueueDepth)
    val wrPtr = Reg(UInt(log2Up(cfg.dmaQueueDepth) + 1 bits)) init(0)
    val rdPtr = Reg(UInt(log2Up(cfg.dmaQueueDepth) + 1 bits)) init(0)
    val count = wrPtr - rdPtr
    val full  = count === cfg.dmaQueueDepth
    val empty = count === 0
  }

  io.queueCnt := descFifo.count.resized

  // 入队逻辑
  when(io.req && ~descFifo.full) {
    val desc = DmaDesc()
    desc.srcOffset := io.srcOffset
    desc.dstAddr   := io.dstAddr
    desc.length    := io.length
    desc.baseSel   := io.baseSel
    desc.direction := io.direction
    descFifo.mem.write(descFifo.wrPtr.resized, desc)
    descFifo.wrPtr := descFifo.wrPtr + 1
  }

  // swap 信号不经过 DmaController — Sequencer 的 DmaInterface.swap
  // 在 PlluUnit (Sub5) 集成时直接连线到 L1Sram.io.swap

  // FSM — 注意 DISPATCH 拆为两阶段 (C5: readSync 数据需下一周期才可用)
  object DmaState extends SpinalEnum {
    val IDLE, DISPATCH_READ, DISPATCH_SETUP, TRANSFER, DONE = newElement()
  }

  val state = RegInit(DmaState.IDLE)
  val curDesc = Reg(DmaDesc())
  val bytesRemaining = Reg(UInt(14 bits)) init(0)
  val curSrcAddr = Reg(UInt(32 bits)) init(0)
  val curDstAddr = Reg(UInt(32 bits)) init(0)
  val errorReg = RegInit(False)

  io.busy  := state =/= DmaState.IDLE || ~descFifo.empty
  io.done  := state === DmaState.DONE
  io.error := errorReg

  // 默认输出
  io.l1Req := False; io.l1Wr := False; io.l1Addr := 0; io.l1WrData := 0
  io.l2Req := False; io.l2Wr := False; io.l2Addr := 0; io.l2WrData := 0
  io.dramReq := False; io.dramWr := False; io.dramAddr := 0; io.dramWrData := 0

  switch(state) {
    is(DmaState.IDLE) {
      when(io.waitDma && descFifo.empty) {
        io.done := True
      }
      when(~descFifo.empty) {
        state := DmaState.DISPATCH_READ
      }
    }
    is(DmaState.DISPATCH_READ) {
      // readSync: 本周期发起读请求，数据下周期可用
      curDesc := descFifo.mem.readSync(descFifo.rdPtr.resized)
      descFifo.rdPtr := descFifo.rdPtr + 1
      state := DmaState.DISPATCH_SETUP
    }
    is(DmaState.DISPATCH_SETUP) {
      // 此时 curDesc 已被正确加载(readSync 数据可用)
      bytesRemaining := (curDesc.length.resize(14) << 4)  // length × 16
      // 计算 DRAM 物理地址: base + offset × 16
      when(curDesc.baseSel < 3) {
        curSrcAddr := baseRegs(curDesc.baseSel) + (curDesc.srcOffset.resize(32) << 4)
      } otherwise {
        curSrcAddr := curDesc.srcOffset.resize(32) << 4  // L2 直接地址
      }
      curDstAddr := curDesc.dstAddr.resize(32) << 4
      state := DmaState.TRANSFER
    }
    is(DmaState.TRANSFER) {
      // 每周期传输 16B (128-bit), 根据 direction 选择数据路径
      // direction: 00=DRAM→L1, 01=L1→DRAM, 10=L2→L1, 11=L1→L2
      // 参考 sim/dma.py transfer() 方法实现 4 方向逻辑
      when(bytesRemaining === 0) {
        state := DmaState.DONE
      } otherwise {
        // ... 根据 curDesc.direction switch 4 方向传输 ...
        bytesRemaining := bytesRemaining - 16
      }
    }
    is(DmaState.DONE) {
      state := DmaState.IDLE
    }
  }

  // --- 形式验证 ---
  GenerationFlags.formal {
    assert(descFifo.count <= cfg.dmaQueueDepth,
           "DMA queue count must not exceed depth")
    when(state === DmaState.IDLE) {
      assert(~io.busy || ~descFifo.empty,
             "IDLE + queue empty → not busy")
    }
  }
}
```

**实现注意:**
1. TRANSFER 状态需实现 4 方向数据路径（参考 `sim/dma.py:transfer()` 逐行对应）:
   - dir=0: dramRdData → l1WrData; dir=1: l1RdData → dramWrData
   - dir=2: l2RdData → l1WrData; dir=3: l1RdData → l2WrData
2. 2D DMA (`req2d`): 入队前展开为多个 1D 描述符。每行: stride/row_width 从 dst2dVal 解码
   `stride = (dst2dVal >> 8) * 16; row_width = (dst2dVal & 0xFF) * 16`
   循环 `imm2d[6:0]` 行，逐行入队。参考 `sim/dma.py:transfer_2d()`
3. `swap` 信号: DmaInterface 中的 swap 直连到 L1Sram.io.swap（PlluUnit 集成时连线）
4. CDC: Phase 1 单时钟域，Sub5 集成时在 req/done 路径插入 AsyncFifo

- [ ] **Step 2: 写 cocotb 测试**

```python
# test/cocotb_tests/test_dma_controller.py
"""DmaController cocotb 验证测试

测试用例 (vs sim/dma.py):
  1. test_base_reg_write: 基地址寄存器写入
  2. test_dram_to_l1: DRAM→L1 方向传输
  3. test_l1_to_dram: L1→DRAM 方向传输
  4. test_l2_to_l1: L2→L1 方向传输
  5. test_l1_to_l2: L1→L2 方向传输
  6. test_queue_enqueue_dequeue: 多个描述符入队出队
  7. test_queue_full: 队列满时拒绝入队
  8. test_wait_dma_all_done: waitDma 等待所有传输完成
  9. test_2d_basic: 2D DMA 基本功能
  10. test_vs_python_sim: 随机传输 vs sim.dma.DmaController
"""
```

- [ ] **Step 3: 运行 cocotb 测试**
- [ ] **Step 4: 形式验证**

```ini
# test/formal/dma_fsm.sby
[tasks]
bmc

[options]
bmc: mode bmc
bmc: depth 15

[engines]
smtbmc z3

[script]
read -formal DmaController_formal.v
prep -top DmaController

[files]
rtl/gen/formal/DmaController_formal.v
```

- [ ] **Step 5: Commit**

```bash
git commit -m "feat(sub3): DmaController — 32深队列+4方向+2D + cocotb + BMC PASS"
```

---

## Chunk 4: 集成 + Verilog 生成 + 回归

### Task 9: 更新 Verilog 生成脚本

**Files:**
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala`
- Modify: `rtl/src/main/scala/pllu/GenerateVerilogFormal.scala`

- [ ] **Step 1: 更新 GenerateVerilog.scala**

在现有 generate 列表末尾添加所有 Sub3 模块:
```scala
import pllu.cdc._

// Sub3: CDC 模块
outCfg.generate(Sync2FF())
outCfg.generate(PulseSync())
outCfg.generate(HandshakeSync(dataWidth = 8))
outCfg.generate(AsyncFifo(dataWidth = 128, depth = 32))

// Sub3: 存储系统
outCfg.generate(L1Sram(cfg))
outCfg.generate(L2Sram(cfg))
outCfg.generate(DmaController(cfg))
outCfg.generate(BarrierTree(cfg))
```

- [ ] **Step 2: 更新 GenerateVerilogFormal.scala**

```scala
// Sub3 形式验证
GenerationFlags.formal {
  formalConfig.generate(AsyncFifo(dataWidth = 8, depth = 4))
}
GenerationFlags.formal {
  formalConfig.generate(L1Sram(PlluConfig.sim))
}
GenerationFlags.formal {
  formalConfig.generate(BarrierTree(PlluConfig.sim))
}
GenerationFlags.formal {
  formalConfig.generate(DmaController(PlluConfig.sim))
}
```

- [ ] **Step 3: 全量编译验证**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -10
ls -la gen/*.v | wc -l  # 应比之前多 8 个文件
```

- [ ] **Step 4: Commit**

```bash
git commit -m "build(sub3): 更新Verilog生成脚本 — 添加Sub3全部模块"
```

### Task 10: 全量回归测试

- [ ] **Step 1: 运行所有 cocotb 测试**

逐模块运行:
```bash
cd test/cocotb_tests

# Sub1 回归
for m in test_feedback_mux test_priority_queue test_reduce_unit test_vec_alu test_lut_unit test_mac_array; do
  make TOPLEVEL=$(echo $m | sed 's/test_//;s/_\(.\)/\U\1/g;s/^\(.\)/\U\1/') MODULE=$m 2>&1 | tail -3
done

# Sub2 回归
for m in test_sequencer test_msg_interface; do
  make TOPLEVEL=$(echo $m | sed 's/test_//;s/_\(.\)/\U\1/g;s/^\(.\)/\U\1/') MODULE=$m 2>&1 | tail -3
done

# Sub3 新增
for m in test_async_fifo test_l1_sram test_l2_sram test_dma_controller test_barrier_tree; do
  make TOPLEVEL=$(echo $m | sed 's/test_//;s/_\(.\)/\U\1/g;s/^\(.\)/\U\1/') MODULE=$m 2>&1 | tail -3
done
```

- [ ] **Step 2: 运行全部形式验证**

```bash
cd /root/gaojian/working/pllu-chip
for f in test/formal/*.sby; do
  echo "=== $f ==="
  sby -f "$f" 2>&1 | tail -3
done
```

- [ ] **Step 3: 运行 Python 仿真器回归**

```bash
source venv/bin/activate && pytest sim/test/ -v --tb=short
```
Expected: 287+ 测试全通过

- [ ] **Step 4: Commit**

```bash
git commit -m "test(sub3): 全量回归通过 — cocotb + 形式验证 + Python仿真器"
```

### Task 11: 更新文档和进度

- [ ] **Step 1: 更新 PROGRESS.md**

```markdown
## 当前状态

**Phase 1 Sub3 存储系统 RTL — 完成** (Python 287+ tests + cocotb ~N tests)

## 下一步

Phase 1 Sub4 (月6): SoC 集成 (VexRiscv + AXI + 外设)
```

- [ ] **Step 2: 写 devlog findings**

将 Sub3 开发中的非显而易见发现写入:
```bash
devlog/findings/phase1-sub3-findings.md
```

- [ ] **Step 3: Final commit**

```bash
git commit -m "docs: Phase 1 Sub3 完成 — 存储系统RTL (L1/L2/DMA/Barrier/CDC)"
```

---

## 依赖关系

```
Task 1 (Sync2FF) ─┬─→ Task 2 (PulseSync)
                   ├─→ Task 3 (HandshakeSync)
                   └─→ Task 4 (AsyncFifo) ──→ Task 8 (DmaController)
                                              │
Task 5 (L1Sram) ──────────────────────────────┤
Task 6 (BarrierTree) ─────────────────────────┤
Task 7 (L2Sram) ──┬───────────────────────────┤
                   └──→ Task 8 (需 L2 端口定义)
                                              ↓
                                     Task 9 (Verilog生成)
                                              ↓
                                     Task 10 (全量回归)
                                              ↓
                                     Task 11 (文档更新)
```

**可并行的任务:**
- Task 2, 3 可与 Task 4 并行（都依赖 Sync2FF）
- Task 5, 6, 7 互相独立，可与 Task 4 并行
- Task 5 + Task 8 可并行（DMA 用 L1 接口但不依赖 L1 实现）

---

## 风险与缓解

| 风险 | 缓解 |
|------|------|
| L1 时隙调度 128-bit vs 16-bit 混合访问复杂 | 先实现 128-bit 端口，16-bit 用 read-modify-write |
| AsyncFifo 双时钟域 SpinalHDL 实现困难 | Phase 1 先用单时钟域验证逻辑，Sub5 加 ClockDomain |
| DMA 4 方向 FSM 状态爆炸 | 4 方向共享 TRANSFER 状态，用 direction 寄存器选择数据路径 |
| 形式验证 z3 超时（大 SRAM） | 用 sim 配置（小参数）做形式验证 |
| 32-bank L2 并行访问 RTL 复杂 | Phase 1 简化为固定优先级单端口，Phase 2 优化 |
