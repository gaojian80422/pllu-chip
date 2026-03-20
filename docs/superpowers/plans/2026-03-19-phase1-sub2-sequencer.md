# Phase 1 Sub2: Sequencer + MsgInterface 实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 实现 2 级流水线 Sequencer RTL（40 条指令）和消息接口，通过 cocotb 验证（vs Python 仿真器）和 SymbiYosys 形式验证。

**Architecture:** Sequencer 拆为 5 个 SpinalHDL 文件（接口/寄存器文件/循环栈/解码/顶层）。MsgInterface 拆为 2 个文件（FIFO/消息接口）。形式验证使用 SpinalHDL 内联断言 + SymbiYosys BMC。cocotb 延续 Sub1 框架（Icarus 后端，Python 仿真器黄金参考）。

**Tech Stack:** Scala 2.12, SpinalHDL 1.12.0, Icarus Verilog, cocotb 2.0, SymbiYosys, Python 3.10+

**Spec:** `docs/superpowers/specs/2026-03-19-phase1-sub2-sequencer-design.md`

---

## 文件结构

### 新建文件
```
rtl/src/main/scala/pllu/
├── SeqInterfaces.scala    # T1: 接口束定义
├── SeqRegFile.scala        # T2: 寄存器文件
├── SeqLoopStack.scala      # T3: 循环栈
├── SeqDecode.scala         # T4: 指令解码
├── Sequencer.scala         # T5: 顶层流水线
├── MsgFifo.scala           # T6: 通用 FIFO
└── MsgInterface.scala      # T7: 消息接口

test/cocotb_tests/
├── test_seq_regfile.py     # T2
├── test_seq_loopstack.py   # T3
├── test_sequencer.py       # T5 (覆盖解码+40条指令+流水线)
├── test_msg_fifo.py        # T6
└── test_msg_interface.py   # T7

test/formal/
├── sequencer_fsm.sby       # T9
└── msg_interface.sby        # T9
```

### 修改文件
```
rtl/src/main/scala/pllu/GenerateVerilog.scala  # 添加新模块生成
```

---

## Chunk 1: Sequencer 子模块 (T1-T4)

### Task 1: SeqInterfaces — 接口束定义

**Files:**
- Create: `rtl/src/main/scala/pllu/SeqInterfaces.scala`

- [ ] **Step 1: 实现所有接口束**

参照 spec §3 的完整接口定义，创建 SeqInterfaces.scala。包含：MacInterface, VecInterface, LutInterface, ReduceInterface, PqInterface, DmaInterface, L1Interface, MsgSendInterface, SyncInterface, ConfigInterface。

每个 Bundle 都使用 `case class ... extends Bundle`，接受 `PlluConfig` 参数（需要时）。

- [ ] **Step 2: 编译验证**

```bash
cd rtl && sbt compile
```

- [ ] **Step 3: 提交**

```bash
git add rtl/src/main/scala/pllu/SeqInterfaces.scala
git commit -m "feat: Sequencer 接口束定义 (10 个 Bundle)"
```

### Task 2: SeqRegFile — 寄存器文件

**Files:**
- Create: `rtl/src/main/scala/pllu/SeqRegFile.scala`
- Create: `test/cocotb_tests/test_seq_regfile.py`

- [ ] **Step 1: 实现 SeqRegFile.scala**

```scala
package pllu

import spinal.core._

case class SeqRegFile(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 2 个异步读口
    val raddr1 = in  UInt(4 bits)
    val rdata1 = out SInt(cfg.regWidth bits)
    val raddr2 = in  UInt(4 bits)
    val rdata2 = out SInt(cfg.regWidth bits)
    // 1 个同步写口
    val wen    = in  Bool()
    val waddr  = in  UInt(4 bits)
    val wdata  = in  SInt(cfg.regWidth bits)
  }

  val regs = Vec(Reg(SInt(cfg.regWidth bits)) init(0), cfg.numRegs)

  // 异步读, R0 硬连线 0
  io.rdata1 := Mux(io.raddr1 === 0, S(0, cfg.regWidth bits), regs(io.raddr1))
  io.rdata2 := Mux(io.raddr2 === 0, S(0, cfg.regWidth bits), regs(io.raddr2))

  // 同步写, R0 忽略
  when(io.wen && io.waddr =/= 0) {
    regs(io.waddr) := io.wdata
  }
}
```

- [ ] **Step 2: 生成 Verilog + cocotb 测试**

cocotb 测试要点:
- test_r0_always_zero: 写 R0 后读仍为 0
- test_read_write: 写 R3=42 → 读 R3=42
- test_two_read_ports: 同时读 R1 和 R2
- test_write_on_clock: 写是同步的（上升沿后才可读到新值）

- [ ] **Step 3: 运行 + 提交**

```bash
cd test/cocotb_tests && TOPLEVEL=SeqRegFile MODULE=test_seq_regfile SIM=icarus make
```

### Task 3: SeqLoopStack — 3 级硬件循环栈

**Files:**
- Create: `rtl/src/main/scala/pllu/SeqLoopStack.scala`
- Create: `test/cocotb_tests/test_seq_loopstack.py`

- [ ] **Step 1: 实现 SeqLoopStack.scala**

```scala
package pllu

import spinal.core._

case class SeqLoopStack(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 控制
    val push     = in  Bool()       // LOOP_START
    val pop      = in  Bool()       // LOOP_END 计数器归零时
    val decr     = in  Bool()       // LOOP_END 计数器>0时
    val pushPc   = in  UInt(cfg.iramAddrWidth bits)  // 循环起始PC
    val pushCount = in UInt(14 bits) // imm: 循环次数
    // 输出
    val topPc    = out UInt(cfg.iramAddrWidth bits)  // 栈顶PC
    val topReg   = out UInt(4 bits)   // 栈顶计数器寄存器号(13/14/15)
    val topCount = out UInt(14 bits)  // 栈顶计数器当前值
    val depth    = out UInt(2 bits)   // 当前栈深
    val empty    = out Bool()
    val overflow = out Bool()         // 第4次push → error
    // 寄存器写回接口 (LOOP_START写初值, LOOP_END写递减值)
    val regWen   = out Bool()
    val regAddr  = out UInt(4 bits)
    val regData  = out SInt(16 bits)
  }

  // 3 级栈
  val stack = Vec(Reg(new Bundle {
    val pc  = UInt(cfg.iramAddrWidth bits)
    val reg = UInt(4 bits)  // R13/R14/R15
  }), 3)
  val depth = Reg(UInt(2 bits)) init(0)
  val counterRegs = Seq(13, 14, 15)

  io.depth    := depth
  io.empty    := depth === 0
  io.overflow := False
  io.topPc    := (depth > 0) ? stack(depth - 1).pc | U(0)
  io.topReg   := (depth > 0) ? stack(depth - 1).reg | U(0)
  io.topCount := 0  // 由外部寄存器文件读
  io.regWen   := False
  io.regAddr  := 0
  io.regData  := 0

  when(io.push) {
    when(depth >= 3) {
      io.overflow := True
    } otherwise {
      // 找空闲计数器
      val usedRegs = Vec(Bool(), 3)
      for (i <- 0 until 3) {
        usedRegs(i) := False
        for (d <- 0 until 3) {
          when(d.U < depth && stack(d).reg === counterRegs(i).U) {
            usedRegs(i) := True
          }
        }
      }
      val freeReg = UInt(4 bits)
      freeReg := 13  // 默认
      for (i <- 2 to 0 by -1) {
        when(!usedRegs(i)) { freeReg := counterRegs(i).U }
      }

      stack(depth).pc  := io.pushPc
      stack(depth).reg := freeReg
      depth := depth + 1

      // 写初始循环计数到寄存器
      io.regWen  := True
      io.regAddr := freeReg
      io.regData := io.pushCount.asSInt.resized
    }
  }

  when(io.pop) {
    when(depth > 0) {
      depth := depth - 1
      // 写 0 到计数器寄存器
      io.regWen  := True
      io.regAddr := stack(depth - 1).reg
      io.regData := 0
    }
  }

  // 形式验证
  GenerationFlags.formal {
    assert(depth <= 3)
    when(io.push && depth >= 3) { assert(io.overflow) }
  }
}
```

- [ ] **Step 2: cocotb 测试**

测试要点:
- test_single_loop: push → depth=1, pop → depth=0
- test_nested_2: 2 级嵌套
- test_nested_3: 3 级嵌套, R13/R14/R15 正确分配
- test_overflow: 第 4 次 push → overflow=True
- test_counter_write: push 时 regWen + regAddr + regData 正确

- [ ] **Step 3: 运行 + 提交**

### Task 4: SeqDecode — 指令解码

**Files:**
- Create: `rtl/src/main/scala/pllu/SeqDecode.scala`

- [ ] **Step 1: 实现 SeqDecode.scala**

输入: 32-bit 指令字
输出: 解码后的控制信号结构体

```scala
package pllu

import spinal.core._

case class DecodedInst() extends Bundle {
  val opcode   = UInt(6 bits)
  val dst      = UInt(4 bits)
  val src1     = UInt(4 bits)
  val src2     = UInt(4 bits)
  val imm      = UInt(14 bits)
  val immSigned = SInt(14 bits)  // 符号扩展版本

  // 控制信号
  val isNop        = Bool()
  val isHalt       = Bool()
  val isReserved   = Bool()
  val isBranch     = Bool()      // BRANCH/BRANCH_IF/LOOP_END(跳回)
  val isLoopStart  = Bool()
  val isLoopEnd    = Bool()
  val isStall      = Bool()      // WAIT_MSG/BARRIER/WAIT_DONE/DMA_WAIT
  val stallType    = UInt(3 bits) // 0=wait_done,1=wait_msg,2=barrier,3=send_busy,4=dma_wait

  // 寄存器文件控制
  val regWriteEn   = Bool()
  val regWriteSrc  = UInt(3 bits) // 0=alu,1=imm,2=l1_read,3=reduce_result,4=pq_pop,5=l1_vec

  // ALU
  val aluOp        = UInt(4 bits) // 0=add,1=sub,2=mul,3=shl,4=shr,5=and,6=or,7=cmp
  val isAluOp      = Bool()

  // 计算单元触发
  val macStart     = Bool()
  val macConfig    = Bool()
  val vecOp        = Bool()
  val lutExec      = Bool()
  val reduceOp     = Bool()
  val pqPush       = Bool()
  val pqPop        = Bool()
  val pqReset      = Bool()

  // 配置
  val setRoute     = Bool()
  val setLut       = Bool()
  val setPrec      = Bool()
  val configMsg    = Bool()
  val macSetScale  = Bool()

  // DMA
  val dmaReq       = Bool()
  val dmaReq2d     = Bool()
  val swapBuffer   = Bool()
  val dmaWait      = Bool()

  // 同步
  val waitDone     = Bool()
  val waitMsg      = Bool()
  val barrier      = Bool()
  val sendMsg      = Bool()

  // 存储
  val l1Read       = Bool()  // LOAD_L1
  val l1Write      = Bool()  // STORE_L1
  val l1ReadVec    = Bool()  // LOAD_L1_V
  val isMove       = Bool()  // MOVE
  val isLoadImm    = Bool()  // LOAD_IMM
}

case class SeqDecode() extends Component {
  val io = new Bundle {
    val inst    = in  Bits(32 bits)
    val decoded = out(DecodedInst())
  }

  val opcode = io.inst(31 downto 26).asUInt
  val dst    = io.inst(25 downto 22).asUInt
  val src1   = io.inst(21 downto 18).asUInt
  val src2   = io.inst(17 downto 14).asUInt
  val imm    = io.inst(13 downto 0).asUInt

  // 默认值: 全 False/0
  io.decoded.assignFromBits(B(0, io.decoded.getBitsWidth bits))
  io.decoded.opcode := opcode
  io.decoded.dst    := dst
  io.decoded.src1   := src1
  io.decoded.src2   := src2
  io.decoded.imm    := imm
  io.decoded.immSigned := imm.asSInt  // 14-bit 符号扩展

  // 指令解码 (switch on opcode)
  switch(opcode) {
    is(0x00) { io.decoded.isNop := True }
    is(0x01) { io.decoded.isLoadImm := True; io.decoded.regWriteEn := True; io.decoded.regWriteSrc := 1 }
    is(0x02) { io.decoded.l1Read := True; io.decoded.regWriteEn := True; io.decoded.regWriteSrc := 2 }
    is(0x03) { io.decoded.l1Write := True }
    is(0x04) { io.decoded.l1ReadVec := True; io.decoded.regWriteEn := True; io.decoded.regWriteSrc := 5 }
    is(0x05) { io.decoded.isMove := True; io.decoded.regWriteEn := True; io.decoded.regWriteSrc := 0 }

    is(0x08) { io.decoded.macStart := True }
    is(0x09) { io.decoded.macConfig := True }
    is(0x0A) { io.decoded.vecOp := True }
    is(0x0B) { io.decoded.lutExec := True }
    is(0x0C) { io.decoded.reduceOp := True; io.decoded.regWriteEn := True; io.decoded.regWriteSrc := 3 }
    is(0x0D) { io.decoded.pqPush := True }
    is(0x0E) { io.decoded.pqPop := True; io.decoded.regWriteEn := True; io.decoded.regWriteSrc := 4 }
    is(0x0F) { io.decoded.pqReset := True }

    is(0x10) { io.decoded.setRoute := True }
    is(0x11) { io.decoded.setLut := True }
    is(0x12) { io.decoded.setPrec := True }
    is(0x13) { io.decoded.configMsg := True }
    is(0x14) { io.decoded.macSetScale := True }

    is(0x18) { io.decoded.dmaReq := True }
    is(0x19) { io.decoded.dmaReq2d := True }
    is(0x1A) { io.decoded.swapBuffer := True }
    is(0x1B) { io.decoded.dmaWait := True; io.decoded.isStall := True; io.decoded.stallType := 4 }

    is(0x1C) { io.decoded.waitDone := True; io.decoded.isStall := True; io.decoded.stallType := 0 }
    is(0x1D) { io.decoded.waitMsg := True; io.decoded.isStall := True; io.decoded.stallType := 1 }
    is(0x1E) { io.decoded.barrier := True; io.decoded.isStall := True; io.decoded.stallType := 2 }
    is(0x1F) { io.decoded.sendMsg := True }

    is(0x20) { io.decoded.isLoopStart := True }
    is(0x21) { io.decoded.isLoopEnd := True }
    is(0x22) { io.decoded.isBranch := True }  // BRANCH_IF
    is(0x23) { io.decoded.isBranch := True }  // BRANCH
    is(0x24) { io.decoded.isHalt := True }

    is(0x28) { io.decoded.isAluOp := True; io.decoded.aluOp := 0; io.decoded.regWriteEn := True }
    is(0x29) { io.decoded.isAluOp := True; io.decoded.aluOp := 1; io.decoded.regWriteEn := True }
    is(0x2A) { io.decoded.isAluOp := True; io.decoded.aluOp := 2; io.decoded.regWriteEn := True }
    is(0x2B) { io.decoded.isAluOp := True; io.decoded.aluOp := 3; io.decoded.regWriteEn := True }
    is(0x2C) { io.decoded.isAluOp := True; io.decoded.aluOp := 4; io.decoded.regWriteEn := True }
    is(0x2D) { io.decoded.isAluOp := True; io.decoded.aluOp := 5; io.decoded.regWriteEn := True }
    is(0x2E) { io.decoded.isAluOp := True; io.decoded.aluOp := 6; io.decoded.regWriteEn := True }
    is(0x2F) { io.decoded.isAluOp := True; io.decoded.aluOp := 7; io.decoded.regWriteEn := True }

    default { io.decoded.isReserved := True; io.decoded.isHalt := True }
  }
}
```

- [ ] **Step 2: 编译验证 + 提交**

解码器不需要独立 cocotb 测试（通过 T5 Sequencer 测试间接验证）。

---

## Chunk 2: Sequencer 顶层 + MsgInterface (T5-T7)

### Task 5: Sequencer — 顶层流水线

**Files:**
- Create: `rtl/src/main/scala/pllu/Sequencer.scala`
- Create: `test/cocotb_tests/test_sequencer.py`

- [ ] **Step 1: 实现 Sequencer.scala**

核心结构（伪代码，实现代理需要展开为完整 SpinalHDL）:

```scala
package pllu

import spinal.core._

case class Sequencer(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val start   = in  Bool()
    val halted  = out Bool()
    val errorIllegalInst = out Bool()

    // IRAM 加载
    val iramWr     = in  Bool()
    val iramWrAddr = in  UInt(cfg.iramAddrWidth bits)
    val iramWrData = in  Bits(32 bits)

    // 调试
    val debugPc    = out UInt(cfg.iramAddrWidth bits)
    val debugRegs  = out Vec(SInt(cfg.regWidth bits), cfg.numRegs)

    // 计算/存储/同步/配置接口 (全部在 SeqInterfaces.scala 中定义)
    val mac     = MacInterface(cfg)
    val vec     = VecInterface(cfg)
    val lut     = LutInterface(cfg)
    val reduce  = ReduceInterface(cfg)
    val pq      = PqInterface()
    val dma     = DmaInterface()
    val l1      = L1Interface()
    val sync    = SyncInterface()
    val msgSend = MsgSendInterface()
    val config  = ConfigInterface()
  }

  // 子模块
  val regFile   = SeqRegFile(cfg)
  val loopStack = SeqLoopStack(cfg)
  val decode    = SeqDecode()

  // IRAM
  val iram = Mem(Bits(32 bits), wordCount = cfg.iramDepth)

  // 流水线寄存器
  val pc      = Reg(UInt(cfg.iramAddrWidth bits)) init(0)
  val halted  = Reg(Bool()) init(True)  // 初始停止，等 start
  val stalled = Reg(Bool()) init(False)
  val stallReason = Reg(UInt(3 bits)) init(0)
  val flushNext = Reg(Bool()) init(False)  // 分支后 flush

  // IRAM 写入 (RISC-V 加载微程序)
  when(io.iramWr) { iram.write(io.iramWrAddr, io.iramWrData) }

  // === Fetch 阶段 ===
  val fetchEnable = !halted && !stalled
  val fetchedInst = iram.readSync(pc, enable = fetchEnable)
  val fetchValid  = RegNext(fetchEnable) init(False)

  // === Decode+Execute 阶段 ===
  when(fetchValid && !flushNext) {
    decode.io.inst := fetchedInst
    val d = decode.io.decoded
    // ... 40 条指令的执行逻辑
    // 参照 sim/sequencer.py 的 _execute() 方法逐条实现
  }

  // PC 更新
  when(fetchEnable) {
    when(/* 分支taken */) {
      pc := branchTarget
      flushNext := True
    } elsewhen(/* LOOP_END跳回 */) {
      pc := loopStack.io.topPc
      flushNext := True
    } otherwise {
      pc := pc + 1
    }
  }

  // Start 信号
  when(io.start && halted) {
    halted := False
    pc := 0
    stalled := False
    flushNext := False
  }

  // Stall 唤醒
  when(stalled) {
    switch(stallReason) {
      is(0) { when(io.sync.computeDone.orR) { stalled := False } }  // WAIT_DONE
      is(1) { when(io.sync.msgArrived) { stalled := False } }       // WAIT_MSG
      is(2) { when(io.sync.barrierReleased) { stalled := False } }  // BARRIER
      is(4) { when(io.dma.done) { stalled := False } }              // DMA_WAIT
    }
  }

  // 输出
  io.halted  := halted
  io.debugPc := pc
  io.errorIllegalInst := decode.io.decoded.isReserved

  // 形式验证
  GenerationFlags.formal {
    assert(pc < cfg.iramDepth)
    assert(loopStack.io.depth <= 3)
    when(halted) { assert(!fetchEnable) }
    when(stalled) { assert(stable(pc)) }
  }
}
```

**关键实现说明（给实现代理）：**
- 必须参照 `sim/sequencer.py:122-361` 的 `_execute()` 方法逐条实现 40 条指令
- 每条指令的操作数解析必须与 Python 仿真器完全一致
- ALU 操作（ADD_R/SUB_R 等）用 16-bit 有符号运算，溢出截断
- BRANCH_IF: `when(src1_val =/= 0) { pc := pc + imm_signed - 1 }`（-1 因为 fetch 已+1）
- SEND_MSG 可能导致 stall（TX 满）：`send_busy → stallReason=3`
- 寄存器文件端口复用：同一周期只有一个写源（ALU/IMM/L1/REDUCE/PQ 通过 regWriteSrc 选择）

- [ ] **Step 2: 生成 Verilog**

更新 GenerateVerilog.scala 添加 Sequencer 生成。

- [ ] **Step 3: cocotb 测试 (分批)**

**test_sequencer.py** 需要覆盖：

```python
# 基础设施
async def load_iram(dut, program):
    """通过 iramWr 加载微程序"""
    for i, word in enumerate(program):
        dut.io_iramWr.value = 1
        dut.io_iramWrAddr.value = i
        dut.io_iramWrData.value = word
        await RisingEdge(dut.clk)
    dut.io_iramWr.value = 0

async def start_and_wait(dut, max_cycles=1000):
    """启动并等待 HALT"""
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    for _ in range(max_cycles):
        await RisingEdge(dut.clk)
        if dut.io_halted.value == 1:
            return
    raise TimeoutError("Sequencer did not halt")

def read_reg(dut, idx):
    """读寄存器值"""
    return dut.io_debugRegs_{idx}.value.to_signed()

# 测试用例 (使用 sim.isa.encode/Instruction/Opcode 构造微程序)
# 数据移动: NOP+HALT, LOAD_IMM, MOVE
# 算术: ADD_R, SUB_R, MUL_R, SHL_R, SHR_R, AND_R, OR_R, CMP_R
# 控制流: BRANCH, BRANCH_IF, LOOP 1/2/3级, HALT
# 流水线: 分支 penalty 验证 (分支后多1拍)
# Stall: WAIT_MSG + 外部唤醒信号
# 非法指令: 保留 opcode → error + halt
# vs 仿真器: 执行相同微程序，对比最终寄存器状态
```

- [ ] **Step 4: 运行 + 提交**

### Task 6: MsgFifo — 通用 FIFO

**Files:**
- Create: `rtl/src/main/scala/pllu/MsgFifo.scala`
- Create: `test/cocotb_tests/test_msg_fifo.py`

- [ ] **Step 1: 实现 MsgFifo.scala**

```scala
package pllu

import spinal.core._

case class MsgFifo(dataWidth: Int, depth: Int) extends Component {
  val io = new Bundle {
    val push    = in  Bool()
    val pushData = in Bits(dataWidth bits)
    val pop     = in  Bool()
    val popData = out Bits(dataWidth bits)
    val full    = out Bool()
    val empty   = out Bool()
    val count   = out UInt(log2Up(depth + 1) bits)
  }

  val mem = Mem(Bits(dataWidth bits), wordCount = depth)
  val wrPtr = Reg(UInt(log2Up(depth) bits)) init(0)
  val rdPtr = Reg(UInt(log2Up(depth) bits)) init(0)
  val count = Reg(UInt(log2Up(depth + 1) bits)) init(0)

  io.full  := count === depth
  io.empty := count === 0
  io.count := count
  io.popData := mem.readAsync(rdPtr)

  when(io.push && !io.full) {
    mem.write(wrPtr, io.pushData)
    wrPtr := (wrPtr === depth - 1) ? U(0) | (wrPtr + 1)
    when(!io.pop) { count := count + 1 }
  }

  when(io.pop && !io.empty) {
    rdPtr := (rdPtr === depth - 1) ? U(0) | (rdPtr + 1)
    when(!io.push) { count := count - 1 }
  }

  GenerationFlags.formal {
    assert(count <= depth)
    assert(!(io.full && count < depth))
    assert(!(io.empty && count > 0))
  }
}
```

- [ ] **Step 2: cocotb 测试**

- test_push_pop: 基本入队出队
- test_full: push 到满后 push 无效
- test_empty_pop: 空队列 pop 无效
- test_simultaneous: 同时 push+pop

- [ ] **Step 3: 运行 + 提交**

### Task 7: MsgInterface — 消息接口

**Files:**
- Create: `rtl/src/main/scala/pllu/MsgInterface.scala`
- Create: `test/cocotb_tests/test_msg_interface.py`

- [ ] **Step 1: 实现 MsgInterface.scala**

参照 sim/message.py 实现：
- 8 条目路由表（寄存器阵列）
- 发送 FSM：IDLE → ROUTE_LOOKUP → TX_ENQUEUE → DONE
- 4 个 TX FIFO（MsgFifo 实例）
- 1 个 RX 缓冲（MsgFifo 实例）
- 路由失败 → error_route_fail

简化：Phase 1 Sub2 不实现 L1 payload 读取（payload 直接从端口传入），Sub3 集成 L1 时完善。

- [ ] **Step 2: cocotb 测试**

- test_route_config: 写路由表 + 匹配
- test_send_basic: 发送消息 → TX FIFO
- test_route_fail: 无匹配路由 → error
- test_tx_full: TX 满 → send_busy
- test_receive: RX 接收 + type 匹配
- test_vs_sim: 对比 sim.message.MessageUnit

- [ ] **Step 3: 运行 + 提交**

---

## Chunk 3: 集成 + 形式验证 (T8-T9)

### Task 8: 集成测试

**Files:**
- Create: `test/cocotb_tests/test_seq_integration.py`

- [ ] **Step 1: Sequencer + 计算单元端到端微程序测试**

测试用例:
- test_gemm_microprogram: 加载 GEMM 微程序 → Sequencer 触发 MAC → 验证 MAC 接口信号正确
- test_loop_3_nested_150: 3 级嵌套循环(10×5×3=150) → 验证最终寄存器值
- test_stall_resume: WAIT_MSG → 外部唤醒 → 继续执行

对比方法: 同一段微程序在 Python sim.sequencer.Sequencer 执行，对比最终寄存器状态。

- [ ] **Step 2: 运行 + 提交**

### Task 9: SymbiYosys 形式验证

**Files:**
- Create: `test/formal/sequencer_fsm.sby`
- Create: `test/formal/msg_interface.sby`

- [ ] **Step 1: 安装 SymbiYosys**

```bash
apt-get install -y yosys
pip install sby  # 或从源码安装
# 验证: sby --help
```

如果 sby 不可通过 pip 安装:
```bash
git clone https://github.com/YosysHQ/sby.git
cd sby && pip install .
```

- [ ] **Step 2: 创建 sequencer_fsm.sby**

```
[tasks]
bmc

[options]
bmc: mode bmc
bmc: depth 100

[engines]
smtbmc z3

[script]
read_verilog -formal rtl/gen/Sequencer.v
prep -top Sequencer

[files]
rtl/gen/Sequencer.v
```

- [ ] **Step 3: 运行形式验证**

```bash
cd /root/gaojian/working/pllu-chip
sby test/formal/sequencer_fsm.sby
```

预期: PASS (所有断言在 100 cycles 内无违反)

如果失败: 检查 assert 违反的反例波形，修复 RTL 或调整断言。

- [ ] **Step 4: 创建 msg_interface.sby 并运行**

- [ ] **Step 5: 全量回归**

```bash
pytest sim/test/ -q   # Python 仿真器: 278 passed
cd test/cocotb_tests   # cocotb 所有模块
```

- [ ] **Step 6: 提交**

```bash
git add test/formal/ rtl/gen/
git commit -m "feat: SymbiYosys 形式验证 (Sequencer FSM + MsgInterface FIFO)"
```

### Task 10: 收尾 + PROGRESS 更新

- [ ] **Step 1: 更新 PROGRESS.md**
- [ ] **Step 2: 最终提交**
