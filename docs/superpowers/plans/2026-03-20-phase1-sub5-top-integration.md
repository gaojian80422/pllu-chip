# Phase 1 Sub5: 顶层集成 实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将Sub1-Sub4的30个RTL模块组装成完整芯片：PlluUnit → MeshInterconnect → PlluCluster → PlluTileTop

**Architecture:** 自底向上集成。PlluUnit将13个子模块连接（Sequencer直出控制信号驱动计算/存储单元）。MeshInterconnect为纯连线。PlluCluster例化N个PlluUnit+Mesh+Barrier。PlluTileTop在Cluster上接SoC外设。新增DmaRequestArbiter（round-robin）和MmioDecoder（二级地址解码）。

**Tech Stack:** Scala 2.12, SpinalHDL 1.10+, cocotb, Icarus Verilog, Python 3.10+

**Spec:** `docs/superpowers/specs/2026-03-20-phase1-sub5-top-integration-design.md`

---

## 文件结构

### 新建文件
| 文件 | 职责 |
|------|------|
| `rtl/src/main/scala/pllu/PlluUnit.scala` | 单PLLU集成（13子模块+AXI MMIO+连线） |
| `rtl/src/main/scala/pllu/MeshInterconnect.scala` | 2D网格连线（邻居端口对接） |
| `rtl/src/main/scala/pllu/PlluCluster.scala` | N个PlluUnit+Mesh+Barrier+AXI解码 |
| `rtl/src/main/scala/pllu/soc/DmaRequestArbiter.scala` | Round-robin DMA请求仲裁 |
| `rtl/src/main/scala/pllu/soc/MmioDecoder.scala` | MMIO区二级地址解码 |
| `rtl/src/main/scala/pllu/soc/PlluTileTop.scala` | 芯片顶层集成 |
| `test/cocotb_tests/test_pllu_unit.py` | PlluUnit cocotb测试 |
| `test/cocotb_tests/test_mesh_interconnect.py` | MeshInterconnect cocotb测试 |
| `test/cocotb_tests/test_pllu_cluster.py` | PlluCluster cocotb测试 |
| `test/cocotb_tests/test_dma_arbiter.py` | DmaRequestArbiter cocotb测试 |
| `test/cocotb_tests/test_mmio_decoder.py` | MmioDecoder cocotb测试 |
| `test/cocotb_tests/test_tile_top.py` | PlluTileTop cocotb测试 |

### 修改文件
| 文件 | 变更 |
|------|------|
| `rtl/src/main/scala/pllu/GenerateVerilog.scala` | 添加新模块的Verilog生成 |
| `rtl/src/main/scala/pllu/DmaController.scala` | 接口Stream化+pllu_id支持 |

---

## Chunk 1: PlluUnit RTL + 冒烟测试

### Task 1: PlluUnit RTL — 子模块例化与控制信号连线

**Files:**
- Create: `rtl/src/main/scala/pllu/PlluUnit.scala`

- [ ] **Step 1: 创建PlluUnit骨架 — 例化所有子模块**

```scala
// rtl/src/main/scala/pllu/PlluUnit.scala
package pllu

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._
import pllu.soc.PlluDebugBridge

case class PlluUnit(cfg: PlluConfig, plluId: Int) extends Component {
  val io = new Bundle {
    // DMA
    val dmaReq      = out Bool()
    val dmaReq2d    = out Bool()
    val dmaSrcOfs   = out UInt(16 bits)
    val dmaDstAddr  = out UInt(16 bits)
    val dmaLen      = out UInt(10 bits)
    val dmaBaseSel  = out UInt(2 bits)
    val dmaDir      = out UInt(2 bits)
    val dmaDst2d    = out UInt(16 bits)
    val dmaImm2d    = out UInt(14 bits)
    val dmaDone     = in Bool()
    // DMA L1端口
    val dmaL1Req    = in Bool()
    val dmaL1Wr     = in Bool()
    val dmaL1Addr   = in UInt(cfg.l1AddrWidth bits)
    val dmaL1WrData = in Bits(128 bits)
    val dmaL1RdData = out Bits(128 bits)
    val dmaL1Grant  = out Bool()
    // 消息端口 4方向
    val txValid  = out Vec(Bool(), 4)
    val txData   = out Vec(Bits(144 bits), 4)
    val txReady  = in Vec(Bool(), 4)
    val rxValid  = in Vec(Bool(), 4)
    val rxData   = in Vec(Bits(144 bits), 4)
    val rxReady  = out Vec(Bool(), 4)
    // Barrier
    val barrierReq  = out Bool()
    val barrierDone = in Bool()
    // 调试桥AXI (PlluDebugBridge通过此端口访问)
    val debugAddr   = in UInt(8 bits)
    val debugWrData = in Bits(32 bits)
    val debugWrEn   = in Bool()
    val debugRdData = out Bits(32 bits)
    // 状态
    val busy   = out Bool()
    val halted = out Bool()
    val error  = out UInt(8 bits)
    // GlobalCtrl
    val start  = in Bool()
    val stop   = in Bool()
  }

  // ===== 子模块例化 =====
  val sequencer     = Sequencer(cfg)
  val macArray      = MacArray(cfg)
  val vecAlu        = VecAlu(cfg)
  val lutUnit       = LutUnit(cfg)
  val reduceUnit    = ReduceUnit(cfg)
  val feedbackMux   = FeedbackMux(cfg)
  val priorityQueue = PriorityQueue(cfg)
  val l1Sram        = L1Sram(cfg)
  val msgInterface  = MsgInterface()

  // ===== Sequencer 控制 =====
  sequencer.io.start := io.start
  io.halted := sequencer.io.halted
  io.busy   := !sequencer.io.halted
  io.error  := sequencer.io.errorIllegalInst.asUInt.resize(8)

  // ===== MAC 连线 =====
  macArray.io.start       := sequencer.io.mac.start
  macArray.io.mode        := sequencer.io.mac.mode
  macArray.io.accum       := sequencer.io.mac.accum
  macArray.io.output_mode := sequencer.io.mac.outputMode
  macArray.io.scale_load  := sequencer.io.mac.scaleLoad
  sequencer.io.mac.done   := macArray.io.done
  sequencer.io.mac.busy   := macArray.io.busy

  // MAC ← L1: 权重和激活数据通过L1 mac端口读取
  l1Sram.io.macRdReq  := sequencer.io.mac.start || macArray.io.busy
  l1Sram.io.macRdAddr := sequencer.io.mac.weightAddr  // Sequencer提供地址
  macArray.io.weights    := l1Sram.io.macRdData.resize(256)
  macArray.io.activations := l1Sram.io.macRdData

  // MAC scale ← L1 (通过Sequencer端口读L1，再灌给MAC)
  macArray.io.scale_data := B(0, 128 bits)  // 简化: scale通过L1 seq端口读后设置

  // ===== VEC 连线 =====
  vecAlu.io.start     := sequencer.io.vec.start
  vecAlu.io.opcode    := sequencer.io.vec.opcode
  vecAlu.io.lane_mask := sequencer.io.vec.laneMask
  sequencer.io.vec.done := vecAlu.io.done
  // VEC数据通过反馈总线或L1
  vecAlu.io.a_data := feedbackMux.io.vec_in
  vecAlu.io.b_data := B(0, 128 bits)  // 从L1 seq端口读

  // ===== LUT 连线 =====
  lutUnit.io.exec_en  := sequencer.io.lut.exec
  lutUnit.io.load_en  := sequencer.io.lut.load
  sequencer.io.lut.done := lutUnit.io.exec_done

  // ===== Reduce 连线 =====
  reduceUnit.io.start  := sequencer.io.reduce.start
  reduceUnit.io.op     := sequencer.io.reduce.op
  reduceUnit.io.length := sequencer.io.reduce.length
  sequencer.io.reduce.done   := reduceUnit.io.done
  sequencer.io.reduce.result := reduceUnit.io.result

  // ===== PQ 连线 =====
  priorityQueue.io.push      := sequencer.io.pq.push
  priorityQueue.io.pop       := sequencer.io.pq.pop
  priorityQueue.io.reset_k   := sequencer.io.pq.reset
  priorityQueue.io.k         := sequencer.io.pq.resetK
  priorityQueue.io.push_value := B(0, 16 bits) // 从L1读
  priorityQueue.io.push_index := sequencer.io.pq.pushIndex
  sequencer.io.pq.popValue := priorityQueue.io.pop_value
  sequencer.io.pq.popIndex := priorityQueue.io.pop_index
  sequencer.io.pq.done     := priorityQueue.io.done

  // ===== 反馈总线 =====
  feedbackMux.io.config     := sequencer.io.config.routeVal
  feedbackMux.io.mac_out    := macArray.io.result_fp16.resize(128)
  feedbackMux.io.vec_out    := vecAlu.io.result
  feedbackMux.io.lut_out    := B(0, 128 bits)  // LUT单值输出需要扩展
  feedbackMux.io.reduce_out := reduceUnit.io.prefix_out

  // ===== L1 SRAM =====
  l1Sram.io.swap := sequencer.io.dma.swap
  // DMA端口 ← 外部DmaController
  l1Sram.io.dmaReq    := io.dmaL1Req
  l1Sram.io.dmaWr     := io.dmaL1Wr
  l1Sram.io.dmaAddr   := io.dmaL1Addr
  l1Sram.io.dmaWrData := io.dmaL1WrData
  io.dmaL1RdData := l1Sram.io.dmaRdData
  io.dmaL1Grant  := l1Sram.io.dmaGrant
  // Sequencer L1端口
  l1Sram.io.seqRdReq  := sequencer.io.l1.readWord || sequencer.io.l1.readVec
  l1Sram.io.seqWrReq  := sequencer.io.l1.writeWord
  l1Sram.io.seqAddr   := sequencer.io.l1.addr
  l1Sram.io.seqWrData := sequencer.io.l1.wdata
  sequencer.io.l1.rdata   := l1Sram.io.seqRdData
  sequencer.io.l1.vecData := l1Sram.io.macRdData  // 128-bit向量数据复用MAC读端口
  // Debug端口
  l1Sram.io.dbgRdReq  := False
  l1Sram.io.dbgRdAddr := U(0)

  // ===== 消息接口 =====
  msgInterface.io.pllu_id     := U(plluId, 6 bits)
  msgInterface.io.send_req    := sequencer.io.msgSend.send
  msgInterface.io.send_target := sequencer.io.msgSend.target
  msgInterface.io.send_type   := sequencer.io.msgSend.msgType
  msgInterface.io.send_payload := B(0, 128 bits) // payload从L1读
  sequencer.io.msgSend.success := msgInterface.io.send_ack
  sequencer.io.msgSend.done   := msgInterface.io.send_ack
  // 接收 → Sequencer sync
  sequencer.io.sync.msgArrived := msgInterface.io.rx_msg_valid
  msgInterface.io.rx_msg_ack  := True  // 自动确认
  // 路由表
  msgInterface.io.route_wr     := sequencer.io.config.configMsg
  msgInterface.io.route_entry  := sequencer.io.config.msgEntry
  msgInterface.io.route_config := sequencer.io.config.msgConfig
  // Mesh端口
  for (i <- 0 until 4) {
    io.txValid(i) := msgInterface.io.tx_valid(i)
    io.txData(i)  := msgInterface.io.tx_data(i)
    msgInterface.io.tx_ready(i) := io.txReady(i)
    msgInterface.io.rx_valid(i) := io.rxValid(i)
    msgInterface.io.rx_data(i)  := io.rxData(i)
    io.rxReady(i) := msgInterface.io.rx_ready(i)
  }

  // ===== DMA 信号透传 =====
  io.dmaReq    := sequencer.io.dma.req
  io.dmaReq2d  := sequencer.io.dma.req2d
  io.dmaSrcOfs := sequencer.io.dma.srcOffset
  io.dmaDstAddr := sequencer.io.dma.dstAddr
  io.dmaLen    := sequencer.io.dma.length
  io.dmaBaseSel := sequencer.io.dma.baseSel
  io.dmaDir    := sequencer.io.dma.direction
  io.dmaDst2d  := sequencer.io.dma.dst2dVal
  io.dmaImm2d  := sequencer.io.dma.imm2d
  sequencer.io.dma.done := io.dmaDone

  // ===== Barrier =====
  io.barrierReq := sequencer.io.sync.barrier
  sequencer.io.sync.barrierReleased := io.barrierDone

  // ===== WAIT_DONE 同步 =====
  sequencer.io.sync.computeDone := macArray.io.done | vecAlu.io.done |
    lutUnit.io.exec_done | reduceUnit.io.done

  // ===== 调试寄存器映射 =====
  // PlluDebugBridge通过debugAddr/debugWrData/debugWrEn/debugRdData访问
  // 地址映射遵循hardware_spec §5: PLLUn寄存器(0x00-0x9E)
  val debugRdMux = Bits(32 bits)
  debugRdMux := B(0)
  switch(io.debugAddr) {
    is(U(0x00, 8 bits)) { // DEBUG_CTRL — halt/step/run
      debugRdMux := B(0) // TODO: halt/step实现
    }
    is(U(0x08, 8 bits)) { // PC
      debugRdMux := sequencer.io.debugPc.asBits.resize(32)
    }
    is(U(0x0C, 8 bits)) { // STATUS
      debugRdMux := (sequencer.io.halted ## sequencer.io.stalled ##
        sequencer.io.errorIllegalInst ## B(0, 29 bits))
    }
    is(U(0x30, 8 bits)) { // ERROR_STATUS
      debugRdMux := sequencer.io.errorIllegalInst.asBits.resize(32)
    }
  }
  // 寄存器文件读: 0x10-0x2E (16个寄存器 × 2B = 0x20范围)
  when(io.debugAddr >= U(0x10, 8 bits) && io.debugAddr < U(0x30, 8 bits)) {
    val regIdx = ((io.debugAddr - U(0x10, 8 bits)) >> 1).resize(4)
    debugRdMux := sequencer.io.debugRegs(regIdx.asUInt).asBits.resize(32)
  }
  io.debugRdData := debugRdMux

  // IRAM写: addr 0x80=IRAM_ADDR, 0x84=IRAM_DATA
  val iramAddrReg = Reg(UInt(cfg.iramAddrWidth bits)) init(0)
  when(io.debugWrEn) {
    switch(io.debugAddr) {
      is(U(0x80, 8 bits)) { iramAddrReg := io.debugWrData.asUInt.resize(cfg.iramAddrWidth) }
      is(U(0x84, 8 bits)) {
        sequencer.io.iramWr     := True
        sequencer.io.iramWrAddr := iramAddrReg
        sequencer.io.iramWrData := io.debugWrData
        iramAddrReg := iramAddrReg + 1  // 自动递增
      }
    }
  }
  // 默认IRAM不写
  sequencer.io.iramWr     := False
  sequencer.io.iramWrData := B(0, 32 bits)
  sequencer.io.iramWrAddr := U(0)
}
```

**重要：以上骨架代码展示核心架构和数据流方向，但存在已知简化：**
1. **信号类型/位宽**：骨架中部分信号类型不精确（如SInt/UInt/Bits转换、位宽resize）。实现时必须对照各子模块的实际IO逐一核实，用`.asBits`/`.asSInt`/`.resize()`做类型适配
2. **默认值顺序**：SpinalHDL是last-writer-wins。所有端口的默认值（如`sequencer.io.iramWr := False`）必须写在`when`块之前，让`when`块能覆盖默认值
3. **MAC-L1数据路径**：MAC需要读权重(256-bit=2×128-bit)和激活(128-bit)两个不同地址。骨架简化为单地址，实际需要在PlluUnit内增加一个小型状态机，在slot 0/1/2/4时分复用读取权重和激活，拼接后灌给MacArray
4. **VEC/LUT/Reduce输入数据**：这些计算单元的输入数据来自反馈总线或L1 seq端口，骨架中用`B(0)`占位。实际需要根据Sequencer decode的地址信号，从L1读取数据后转发
5. **消息payload**：MsgInterface的send_payload需要从L1读取（由Sequencer的srcAddr指定），骨架中为0占位
6. **SyncInterface.computeDone是Bits(4 bits)不是Bool**：需要逐位赋值 — (0)=mac.done, (1)=vec.done, (2)=lut.done, (3)=reduce.done
7. **Sequencer `stop`**：骨架中未使用io.stop，需要在Sequencer层或PlluUnit层实现停止逻辑（如halt强制）

实现时以SpinalHDL编译报错为指引，逐一修正上述问题。

- [ ] **Step 2: 添加Verilog生成**

在 `GenerateVerilog.scala` 的生成列表末尾添加：

```scala
// PlluUnit (sim配置, plluId=0)
SpinalConfig(targetDirectory = genDir)
  .generateVerilog(PlluUnit(PlluConfig.sim, 0))
  .printPruned()
```

- [ ] **Step 3: 编译生成Verilog**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`
Expected: 无错误，`rtl/gen/PlluUnit.v` 生成

- [ ] **Step 4: 修复编译错误迭代**

根据SpinalHDL编译报错逐一修复信号类型不匹配、端口未连接等问题。
常见问题：
- Bits/UInt类型不匹配 → 用 `.asBits` / `.asUInt`
- 位宽不匹配 → 用 `.resize(N)`
- 未驱动信号 → 补默认值

- [ ] **Step 5: 提交**

```bash
git add rtl/src/main/scala/pllu/PlluUnit.scala rtl/src/main/scala/pllu/GenerateVerilog.scala rtl/gen/PlluUnit.v
git commit -m "feat(rtl): PlluUnit骨架 — 13子模块例化+控制信号连线"
```

---

### Task 2: PlluUnit cocotb冒烟测试

**Files:**
- Create: `test/cocotb_tests/test_pllu_unit.py`

- [ ] **Step 1: 编写冒烟测试骨架**

```python
# test/cocotb_tests/test_pllu_unit.py
"""PlluUnit cocotb 集成测试"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer
import sys, os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.isa import Opcode, Instruction, encode


async def reset_pllu(dut):
    """复位PlluUnit"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    # 驱动所有输入为安全值
    dut.io_start.value = 0
    dut.io_stop.value = 0
    dut.io_dmaDone.value = 0
    dut.io_dmaL1Req.value = 0
    dut.io_dmaL1Wr.value = 0
    dut.io_dmaL1Addr.value = 0
    dut.io_dmaL1WrData.value = 0
    dut.io_barrierDone.value = 0
    dut.io_debugAddr.value = 0
    dut.io_debugWrData.value = 0
    dut.io_debugWrEn.value = 0
    for i in range(4):
        getattr(dut, f"io_txReady_{i}").value = 1
        getattr(dut, f"io_rxValid_{i}").value = 0
        getattr(dut, f"io_rxData_{i}").value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def write_iram(dut, addr, instr_word):
    """通过debug端口写一条指令到IRAM"""
    # 写IRAM_ADDR (0x80)
    dut.io_debugAddr.value = 0x80
    dut.io_debugWrData.value = addr
    dut.io_debugWrEn.value = 1
    await RisingEdge(dut.clk)
    # 写IRAM_DATA (0x84) — 触发写入并自动递增
    dut.io_debugAddr.value = 0x84
    dut.io_debugWrData.value = instr_word
    await RisingEdge(dut.clk)
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)


async def load_program(dut, instructions):
    """加载一段微程序（编码后的32-bit列表）"""
    for i, word in enumerate(instructions):
        await write_iram(dut, i, word)


async def read_debug(dut, addr):
    """通过debug端口读寄存器"""
    dut.io_debugAddr.value = addr
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    return int(dut.io_debugRdData.value)


@cocotb.test()
async def test_reset_state(dut):
    """复位后: busy=0, halted=1, error=0"""
    await reset_pllu(dut)
    assert int(dut.io_halted.value) == 1, "复位后应halted"
    assert int(dut.io_error.value) == 0, "复位后无错误"


@cocotb.test()
async def test_nop_halt(dut):
    """加载NOP+HALT，启动后halted"""
    await reset_pllu(dut)
    nop  = encode(Instruction(Opcode.NOP))
    halt = encode(Instruction(Opcode.HALT))
    await load_program(dut, [nop, halt])
    # 启动
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    # 等待halted
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value):
            break
    assert int(dut.io_halted.value) == 1, "NOP+HALT后应halted"


@cocotb.test()
async def test_load_imm_read_reg(dut):
    """LOAD_IMM R3, 42 → debug读R3=42"""
    await reset_pllu(dut)
    load_imm = encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=42))
    halt = encode(Instruction(Opcode.HALT))
    await load_program(dut, [load_imm, halt])
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value):
            break
    # 读R3: 地址 0x10 + 3*2 = 0x16
    r3_val = await read_debug(dut, 0x16)
    assert (r3_val & 0xFFFF) == 42, f"R3应为42, 实际={r3_val & 0xFFFF}"


@cocotb.test()
async def test_load_program_iram(dut):
    """写入IRAM多条指令，验证PC递进"""
    await reset_pllu(dut)
    nop  = encode(Instruction(Opcode.NOP))
    halt = encode(Instruction(Opcode.HALT))
    await load_program(dut, [nop, nop, nop, halt])
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    for _ in range(30):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value):
            break
    assert int(dut.io_halted.value) == 1
```

- [ ] **Step 2: 运行冒烟测试**

Run: `cd /root/gaojian/working/pllu-chip/test/cocotb_tests && make TOPLEVEL=PlluUnit MODULE=test_pllu_unit`
Expected: 4个测试PASS

- [ ] **Step 3: 修复失败的测试并迭代**

根据信号名不匹配（SpinalHDL生成的Verilog信号名可能与cocotb中的不同），调整测试代码。
常见问题：信号名 `io_xxx` vs `io_xxx_yyy`，需查看生成的Verilog确认。

- [ ] **Step 4: 提交**

```bash
git add test/cocotb_tests/test_pllu_unit.py
git commit -m "test(cocotb): PlluUnit冒烟测试 — reset/NOP+HALT/LOAD_IMM/IRAM写入"
```

---

### Task 3: PlluUnit 微程序驱动测试（计算数据流）

**Files:**
- Modify: `test/cocotb_tests/test_pllu_unit.py`

- [ ] **Step 1: 添加MAC基础测试**

```python
@cocotb.test()
async def test_mac_basic(dut):
    """微程序: 加载权重/激活到L1 → MAC_CONFIG(W4A4) → MAC_START → 读结果"""
    await reset_pllu(dut)
    # 1. 通过DMA L1端口预填权重和激活数据
    # 在slot 3/5/6时写入L1
    # ... (使用dmaL1端口写入测试数据)

    # 2. 加载微程序
    program = [
        encode(Instruction(Opcode.MAC_CONFIG, imm=0b00000)),  # W4A4, 清零, RAW
        encode(Instruction(Opcode.MAC_START, src1=0, src2=1, imm=1)),  # K=1
        encode(Instruction(Opcode.HALT)),
    ]
    await load_program(dut, program)

    # 3. 启动并等待
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value):
            break
    assert int(dut.io_halted.value) == 1
    # 验证MAC结果（通过L1读取输出区域）
```

注意：完整的MAC测试需要通过DMA L1端口预填测试数据，然后对比Python仿真器结果。具体的数据填充和结果校验逻辑参照 `test/cocotb_tests/test_mac_array.py` 中已有的模式。

- [ ] **Step 2: 添加VEC_OP测试**

```python
@cocotb.test()
async def test_vec_add(dut):
    """微程序: VEC_OP ADD"""
    await reset_pllu(dut)
    # 预填L1数据(两个FP16向量)
    # 加载微程序: LOAD_IMM设置地址 → VEC_OP(ADD) → HALT
    # 启动，等halted，读L1结果区，对比仿真器
    pass  # 具体实现参照test_vec_alu.py模式
```

- [ ] **Step 3: 添加反馈总线测试**

```python
@cocotb.test()
async def test_feedback_mac_to_vec(dut):
    """SET_ROUTE(MAC→VEC) → MAC_START → VEC_OP(使用MAC输出)"""
    await reset_pllu(dut)
    program = [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0b0001)),  # route: VEC_in=MAC_out
        encode(Instruction(Opcode.SET_ROUTE, src1=3)),
        encode(Instruction(Opcode.MAC_CONFIG, imm=0b10001)),  # W4A4, DEQUANT
        encode(Instruction(Opcode.MAC_START, src1=0, src2=1, imm=1)),
        # WAIT_DONE等MAC完成
        encode(Instruction(Opcode.WAIT_DONE, imm=0b0001)),
        # VEC_OP使用反馈总线输入
        encode(Instruction(Opcode.VEC_OP, dst=4, src1=0, src2=0, imm=0)),  # ADD
        encode(Instruction(Opcode.HALT)),
    ]
    await load_program(dut, program)
    # ... 启动并验证
```

- [ ] **Step 4: 添加DMA集成和双缓冲测试**

```python
@cocotb.test()
async def test_dma_load_l1(dut):
    """微程序: DMA_REQ从外部加载到L1, 验证io.dmaReq信号输出"""
    await reset_pllu(dut)
    program = [
        encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x100)),
        encode(Instruction(Opcode.DMA_REQ, src1=3, src2=0, imm=16)),  # 16×16B
        encode(Instruction(Opcode.DMA_WAIT)),
        encode(Instruction(Opcode.HALT)),
    ]
    await load_program(dut, program)
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    # 等待dmaReq输出
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_dmaReq.value):
            break
    assert int(dut.io_dmaReq.value) == 1, "应输出DMA请求"
    # 模拟DMA完成
    dut.io_dmaDone.value = 1
    await RisingEdge(dut.clk)
    dut.io_dmaDone.value = 0
    # 等halted
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value):
            break
    assert int(dut.io_halted.value) == 1


@cocotb.test()
async def test_barrier_req(dut):
    """BARRIER指令 → io.barrierReq拉高 → 注入barrierDone → 继续"""
    await reset_pllu(dut)
    program = [
        encode(Instruction(Opcode.BARRIER)),
        encode(Instruction(Opcode.HALT)),
    ]
    await load_program(dut, program)
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0
    # 等待barrierReq
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_barrierReq.value):
            break
    assert int(dut.io_barrierReq.value) == 1
    # 注入barrierDone
    dut.io_barrierDone.value = 1
    await RisingEdge(dut.clk)
    dut.io_barrierDone.value = 0
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value):
            break
    assert int(dut.io_halted.value) == 1
```

- [ ] **Step 5: 运行全部PlluUnit测试**

Run: `cd /root/gaojian/working/pllu-chip/test/cocotb_tests && make TOPLEVEL=PlluUnit MODULE=test_pllu_unit`
Expected: ~10个测试PASS

- [ ] **Step 6: 提交**

```bash
git add test/cocotb_tests/test_pllu_unit.py
git commit -m "test(cocotb): PlluUnit微程序驱动测试 — MAC/VEC/反馈/DMA/Barrier"
```

---

## Chunk 2: MeshInterconnect + PlluCluster

### Task 4: MeshInterconnect RTL

**Files:**
- Create: `rtl/src/main/scala/pllu/MeshInterconnect.scala`

- [ ] **Step 1: 实现MeshInterconnect**

```scala
// rtl/src/main/scala/pllu/MeshInterconnect.scala
package pllu

import spinal.core._
import spinal.lib._

/** 2D Mesh连线: 把N个PLLU的4方向消息端口按网格拓扑对接
  * 无路由逻辑、无仲裁、无缓冲。路由全在MsgInterface内部完成。
  */
case class MeshInterconnect(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 每个PLLU的4方向端口: 0=North, 1=South, 2=East, 3=West
    // TX: PLLU → Mesh (PLLU输出)
    val txValid = in Vec(Vec(Bool(), 4), cfg.numPllus)
    val txData  = in Vec(Vec(Bits(144 bits), 4), cfg.numPllus)
    val txReady = out Vec(Vec(Bool(), 4), cfg.numPllus)
    // RX: Mesh → PLLU (PLLU输入)
    val rxValid = out Vec(Vec(Bool(), 4), cfg.numPllus)
    val rxData  = out Vec(Vec(Bits(144 bits), 4), cfg.numPllus)
    val rxReady = in Vec(Vec(Bool(), 4), cfg.numPllus)
  }

  val North = 0; val South = 1; val East = 2; val West = 3

  // 初始化: 所有端口默认tie-off
  for (i <- 0 until cfg.numPllus; d <- 0 until 4) {
    io.rxValid(i)(d) := False
    io.rxData(i)(d)  := B(0, 144 bits)
    io.txReady(i)(d) := True  // 边界吸收
  }

  // 连线: 邻居对接
  for (row <- 0 until cfg.meshRows; col <- 0 until cfg.meshCols) {
    val id = row * cfg.meshCols + col

    // 南北: pllu[row][col].south ↔ pllu[row+1][col].north
    if (row < cfg.meshRows - 1) {
      val southId = (row + 1) * cfg.meshCols + col
      // id的south TX → southId的north RX
      io.rxValid(southId)(North) := io.txValid(id)(South)
      io.rxData(southId)(North)  := io.txData(id)(South)
      io.txReady(id)(South)      := io.rxReady(southId)(North)
      // southId的north TX → id的south RX
      io.rxValid(id)(South)      := io.txValid(southId)(North)
      io.rxData(id)(South)       := io.txData(southId)(North)
      io.txReady(southId)(North) := io.rxReady(id)(South)
    }

    // 东西: pllu[row][col].east ↔ pllu[row][col+1].west
    if (col < cfg.meshCols - 1) {
      val eastId = row * cfg.meshCols + (col + 1)
      io.rxValid(eastId)(West) := io.txValid(id)(East)
      io.rxData(eastId)(West)  := io.txData(id)(East)
      io.txReady(id)(East)     := io.rxReady(eastId)(West)
      io.rxValid(id)(East)     := io.txValid(eastId)(West)
      io.rxData(id)(East)      := io.txData(eastId)(West)
      io.txReady(eastId)(West) := io.rxReady(id)(East)
    }
  }
}
```

- [ ] **Step 2: 添加Verilog生成并编译**

GenerateVerilog.scala追加:
```scala
SpinalConfig(targetDirectory = genDir)
  .generateVerilog(MeshInterconnect(PlluConfig.sim))
  .printPruned()
```

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 3: 提交**

```bash
git add rtl/src/main/scala/pllu/MeshInterconnect.scala rtl/src/main/scala/pllu/GenerateVerilog.scala rtl/gen/MeshInterconnect.v
git commit -m "feat(rtl): MeshInterconnect — 2D网格纯连线模块"
```

---

### Task 5: MeshInterconnect cocotb测试

**Files:**
- Create: `test/cocotb_tests/test_mesh_interconnect.py`

- [ ] **Step 1: 编写Mesh测试**

```python
# test/cocotb_tests/test_mesh_interconnect.py
"""MeshInterconnect cocotb测试 (2×2 mesh, sim配置)"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


async def reset_mesh(dut):
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    # 所有TX valid = 0, RX ready = 1
    for i in range(4):  # 4 PLLUs in sim config
        for d in range(4):  # 4 directions
            getattr(dut, f"io_txValid_{i}_{d}").value = 0
            getattr(dut, f"io_txData_{i}_{d}").value = 0
            getattr(dut, f"io_rxReady_{i}_{d}").value = 1
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


@cocotb.test()
async def test_east_west(dut):
    """PLLU[0](0,0) east TX → PLLU[1](0,1) west RX"""
    await reset_mesh(dut)
    # PLLU[0] 发east
    dut.io_txValid_0_2.value = 1  # East=2
    dut.io_txData_0_2.value = 0xDEADBEEF
    await RisingEdge(dut.clk)
    # PLLU[1] 的west RX应收到
    assert int(dut.io_rxValid_1_3.value) == 1, "PLLU[1] west应收到"
    assert int(dut.io_rxData_1_3.value) == 0xDEADBEEF


@cocotb.test()
async def test_north_south(dut):
    """PLLU[0](0,0) south TX → PLLU[2](1,0) north RX (2×2 mesh)"""
    await reset_mesh(dut)
    dut.io_txValid_0_1.value = 1  # South=1
    dut.io_txData_0_1.value = 0xCAFE
    await RisingEdge(dut.clk)
    # PLLU[2] = row1,col0 = index 2
    assert int(dut.io_rxValid_2_0.value) == 1, "PLLU[2] north应收到"


@cocotb.test()
async def test_boundary_tieoff(dut):
    """边界端口: PLLU[0] north TX → 被吸收(txReady=1), 不产生rxValid"""
    await reset_mesh(dut)
    dut.io_txValid_0_0.value = 1  # North=0, PLLU[0]在row=0北边界
    dut.io_txData_0_0.value = 0x1234
    await RisingEdge(dut.clk)
    # txReady应为1(吸收)
    assert int(dut.io_txReady_0_0.value) == 1, "边界应吸收"
    # 不应有任何PLLU的north RX收到
    # (无PLLU在PLLU[0]北边)


@cocotb.test()
async def test_bidirectional(dut):
    """同一链路双向同时传输"""
    await reset_mesh(dut)
    # PLLU[0] east → PLLU[1], 同时 PLLU[1] west → PLLU[0]
    dut.io_txValid_0_2.value = 1
    dut.io_txData_0_2.value = 0xAAAA
    dut.io_txValid_1_3.value = 1
    dut.io_txData_1_3.value = 0xBBBB
    await RisingEdge(dut.clk)
    assert int(dut.io_rxValid_1_3.value) == 1
    assert int(dut.io_rxData_1_3.value) == 0xAAAA
    assert int(dut.io_rxValid_0_2.value) == 1
    assert int(dut.io_rxData_0_2.value) == 0xBBBB
```

- [ ] **Step 2: 运行测试**

Run: `cd /root/gaojian/working/pllu-chip/test/cocotb_tests && make TOPLEVEL=MeshInterconnect MODULE=test_mesh_interconnect`
Expected: PASS

- [ ] **Step 3: 提交**

```bash
git add test/cocotb_tests/test_mesh_interconnect.py
git commit -m "test(cocotb): MeshInterconnect — 东西/南北/边界/双向测试"
```

---

### Task 6: PlluCluster RTL

**Files:**
- Create: `rtl/src/main/scala/pllu/PlluCluster.scala`

- [ ] **Step 1: 实现PlluCluster**

```scala
// rtl/src/main/scala/pllu/PlluCluster.scala
package pllu

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

case class PlluCluster(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 来自PlluDebugBridge的调试总线
    val debugAddr   = in UInt(log2Up(cfg.numPllus * 256) bits)
    val debugWrData = in Bits(32 bits)
    val debugWrEn   = in Bool()
    val debugRdData = out Bits(32 bits)
    // 每个PLLU的DMA端口（透传到外部）
    val dmaReq    = out Vec(Bool(), cfg.numPllus)
    val dmaReq2d  = out Vec(Bool(), cfg.numPllus)
    val dmaDone   = in Vec(Bool(), cfg.numPllus)
    val dmaL1Req  = in Vec(Bool(), cfg.numPllus)
    val dmaL1Wr   = in Vec(Bool(), cfg.numPllus)
    val dmaL1Addr = in Vec(UInt(cfg.l1AddrWidth bits), cfg.numPllus)
    val dmaL1WrData = in Vec(Bits(128 bits), cfg.numPllus)
    val dmaL1RdData = out Vec(Bits(128 bits), cfg.numPllus)
    val dmaL1Grant  = out Vec(Bool(), cfg.numPllus)
    // Barrier控制
    val barrierMask  = in Bits(cfg.numPllus bits)
    val barrierReset = in Bool()
    // GlobalCtrl启停
    val plluStart = in Bits(cfg.numPllus bits)
    val plluStop  = in Bits(cfg.numPllus bits)
    // 状态
    val plluBusy   = out Bits(cfg.numPllus bits)
    val plluHalted = out Bits(cfg.numPllus bits)
    val plluError  = out Vec(UInt(8 bits), cfg.numPllus)
  }

  // ===== PlluUnit 例化 =====
  val plluUnits = (0 until cfg.numPllus).map(i => PlluUnit(cfg, i))

  // ===== MeshInterconnect =====
  val mesh = MeshInterconnect(cfg)

  // ===== BarrierTree =====
  val barrier = BarrierTree(cfg)
  barrier.io.barrierMask  := io.barrierMask
  barrier.io.barrierReset := io.barrierReset

  // ===== 连线 =====
  for (i <- 0 until cfg.numPllus) {
    val pu = plluUnits(i)

    // GlobalCtrl启停
    pu.io.start := io.plluStart(i)
    pu.io.stop  := io.plluStop(i)

    // Mesh连线
    for (d <- 0 until 4) {
      mesh.io.txValid(i)(d) := pu.io.txValid(d)
      mesh.io.txData(i)(d)  := pu.io.txData(d)
      pu.io.txReady(d) := mesh.io.txReady(i)(d)
      pu.io.rxValid(d) := mesh.io.rxValid(i)(d)
      pu.io.rxData(d)  := mesh.io.rxData(i)(d)
      mesh.io.rxReady(i)(d) := pu.io.rxReady(d)
    }

    // Barrier done
    pu.io.barrierDone := barrier.io.released

    // DMA透传
    io.dmaReq(i)      := pu.io.dmaReq
    io.dmaReq2d(i)    := pu.io.dmaReq2d
    pu.io.dmaDone      := io.dmaDone(i)
    pu.io.dmaL1Req     := io.dmaL1Req(i)
    pu.io.dmaL1Wr      := io.dmaL1Wr(i)
    pu.io.dmaL1Addr    := io.dmaL1Addr(i)
    pu.io.dmaL1WrData  := io.dmaL1WrData(i)
    io.dmaL1RdData(i)  := pu.io.dmaL1RdData
    io.dmaL1Grant(i)   := pu.io.dmaL1Grant

    // 状态
    io.plluBusy(i)   := pu.io.busy
    io.plluHalted(i) := pu.io.halted
    io.plluError(i)  := pu.io.error
  }

  // ===== Barrier arrive 组装 =====
  // BarrierTree.io.arrive 是 Bits(N bits) 输入，需要整体驱动
  val barrierArriveVec = Bits(cfg.numPllus bits)
  for (i <- 0 until cfg.numPllus) {
    barrierArriveVec(i) := plluUnits(i).io.barrierReq
  }
  barrier.io.arrive := barrierArriveVec

  // ===== Debug总线地址解码 =====
  // 高位选PLLU, 低8位为PLLU内部偏移
  val debugPlluId = io.debugAddr(log2Up(cfg.numPllus * 256) - 1 downto 8)
  val debugOffset = io.debugAddr(7 downto 0)

  for (i <- 0 until cfg.numPllus) {
    plluUnits(i).io.debugAddr   := debugOffset
    plluUnits(i).io.debugWrData := io.debugWrData
    plluUnits(i).io.debugWrEn  := io.debugWrEn && (debugPlluId === U(i))
  }

  // 读mux
  io.debugRdData := B(0, 32 bits)
  for (i <- 0 until cfg.numPllus) {
    when(debugPlluId === U(i)) {
      io.debugRdData := plluUnits(i).io.debugRdData
    }
  }
}
```

- [ ] **Step 2: 添加Verilog生成并编译**

```scala
SpinalConfig(targetDirectory = genDir)
  .generateVerilog(PlluCluster(PlluConfig.sim))
  .printPruned()
```

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 3: 提交**

```bash
git add rtl/src/main/scala/pllu/PlluCluster.scala rtl/src/main/scala/pllu/GenerateVerilog.scala rtl/gen/PlluCluster.v
git commit -m "feat(rtl): PlluCluster — N个PlluUnit+Mesh+Barrier集成"
```

---

### Task 7: PlluCluster cocotb测试

**Files:**
- Create: `test/cocotb_tests/test_pllu_cluster.py`

- [ ] **Step 1: 编写Cluster基础测试**

```python
# test/cocotb_tests/test_pllu_cluster.py
"""PlluCluster cocotb测试 (sim配置: 4 PLLU, 2×2 mesh)"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
import sys, os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from sim.isa import Opcode, Instruction, encode

NUM_PLLUS = 4  # sim配置


async def reset_cluster(dut):
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    # 初始化所有输入
    dut.io_debugAddr.value = 0
    dut.io_debugWrData.value = 0
    dut.io_debugWrEn.value = 0
    dut.io_barrierMask.value = 0xF  # 4个PLLU都参与
    dut.io_barrierReset.value = 0
    dut.io_plluStart.value = 0
    dut.io_plluStop.value = 0
    for i in range(NUM_PLLUS):
        getattr(dut, f"io_dmaDone_{i}").value = 0
        getattr(dut, f"io_dmaL1Req_{i}").value = 0
        getattr(dut, f"io_dmaL1Wr_{i}").value = 0
        getattr(dut, f"io_dmaL1Addr_{i}").value = 0
        getattr(dut, f"io_dmaL1WrData_{i}").value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


async def write_iram_cluster(dut, pllu_id, addr, word):
    """通过debug总线写指定PLLU的IRAM"""
    base = pllu_id * 256
    # 写IRAM_ADDR
    dut.io_debugAddr.value = base + 0x80
    dut.io_debugWrData.value = addr
    dut.io_debugWrEn.value = 1
    await RisingEdge(dut.clk)
    # 写IRAM_DATA
    dut.io_debugAddr.value = base + 0x84
    dut.io_debugWrData.value = word
    await RisingEdge(dut.clk)
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)


@cocotb.test()
async def test_cluster_reset(dut):
    """复位后所有PLLU halted"""
    await reset_cluster(dut)
    halted = int(dut.io_plluHalted.value)
    assert halted == 0xF, f"4个PLLU应全部halted, got {halted:#x}"


@cocotb.test()
async def test_all_run_halt(dut):
    """所有PLLU加载NOP+HALT → 批量启动 → 全部halted"""
    await reset_cluster(dut)
    nop  = encode(Instruction(Opcode.NOP))
    halt = encode(Instruction(Opcode.HALT))
    for pid in range(NUM_PLLUS):
        await write_iram_cluster(dut, pid, 0, nop)
        await write_iram_cluster(dut, pid, 1, halt)
    # 批量启动
    dut.io_plluStart.value = 0xF
    await RisingEdge(dut.clk)
    dut.io_plluStart.value = 0
    # 等待全部halted
    for _ in range(50):
        await RisingEdge(dut.clk)
        if int(dut.io_plluHalted.value) == 0xF:
            break
    assert int(dut.io_plluHalted.value) == 0xF


@cocotb.test()
async def test_barrier_sync(dut):
    """所有PLLU执行BARRIER → 等全部到达 → 统一释放 → HALT"""
    await reset_cluster(dut)
    barrier_inst = encode(Instruction(Opcode.BARRIER))
    halt = encode(Instruction(Opcode.HALT))
    for pid in range(NUM_PLLUS):
        await write_iram_cluster(dut, pid, 0, barrier_inst)
        await write_iram_cluster(dut, pid, 1, halt)
    dut.io_plluStart.value = 0xF
    await RisingEdge(dut.clk)
    dut.io_plluStart.value = 0
    # Barrier应该自动同步释放
    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.io_plluHalted.value) == 0xF:
            break
    assert int(dut.io_plluHalted.value) == 0xF, "Barrier同步后应全halted"


@cocotb.test()
async def test_axi_pllu_select(dut):
    """通过debug总线选择不同PLLU"""
    await reset_cluster(dut)
    # 写PLLU[0] R3=10, PLLU[1] R3=20
    load_10 = encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=10))
    load_20 = encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=20))
    halt = encode(Instruction(Opcode.HALT))
    await write_iram_cluster(dut, 0, 0, load_10)
    await write_iram_cluster(dut, 0, 1, halt)
    await write_iram_cluster(dut, 1, 0, load_20)
    await write_iram_cluster(dut, 1, 1, halt)
    # 启动
    dut.io_plluStart.value = 0x3  # PLLU 0和1
    await RisingEdge(dut.clk)
    dut.io_plluStart.value = 0
    for _ in range(30):
        await RisingEdge(dut.clk)
        if int(dut.io_plluHalted.value) & 0x3 == 0x3:
            break
    # 读PLLU[0].R3 (offset 0x16)
    dut.io_debugAddr.value = 0 * 256 + 0x16
    dut.io_debugWrEn.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    r3_0 = int(dut.io_debugRdData.value) & 0xFFFF
    # 读PLLU[1].R3
    dut.io_debugAddr.value = 1 * 256 + 0x16
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    r3_1 = int(dut.io_debugRdData.value) & 0xFFFF
    assert r3_0 == 10, f"PLLU[0].R3 应为10, got {r3_0}"
    assert r3_1 == 20, f"PLLU[1].R3 应为20, got {r3_1}"
```

- [ ] **Step 2: 运行测试**

Run: `cd /root/gaojian/working/pllu-chip/test/cocotb_tests && make TOPLEVEL=PlluCluster MODULE=test_pllu_cluster`

- [ ] **Step 3: 提交**

```bash
git add test/cocotb_tests/test_pllu_cluster.py
git commit -m "test(cocotb): PlluCluster — reset/批量运行/Barrier同步/调试选择"
```

---

## Chunk 3: DmaRequestArbiter + MmioDecoder + DmaController改造

### Task 8: DmaRequestArbiter RTL + 测试

**Files:**
- Create: `rtl/src/main/scala/pllu/soc/DmaRequestArbiter.scala`
- Create: `test/cocotb_tests/test_dma_arbiter.py`

- [ ] **Step 1: 实现DmaRequestArbiter**

```scala
// rtl/src/main/scala/pllu/soc/DmaRequestArbiter.scala
package pllu.soc

import spinal.core._
import spinal.lib._

/** DMA请求仲裁器: round-robin合并N个PLLU的DMA请求
  * 输入: N个req信号 + 对应的请求字段
  * 输出: 1个req信号 + 仲裁后的请求字段 + plluId
  */
case class DmaRequestArbiter(numPllus: Int) extends Component {
  val io = new Bundle {
    // N个PLLU输入
    val plluReq    = in Vec(Bool(), numPllus)
    val plluReq2d  = in Vec(Bool(), numPllus)
    val plluSrcOfs = in Vec(UInt(16 bits), numPllus)
    val plluDstAddr = in Vec(UInt(16 bits), numPllus)
    val plluLen    = in Vec(UInt(10 bits), numPllus)
    val plluBaseSel = in Vec(UInt(2 bits), numPllus)
    val plluDir    = in Vec(UInt(2 bits), numPllus)
    val plluDone   = out Vec(Bool(), numPllus)
    // 仲裁输出 → DmaController
    val outReq     = out Bool()
    val outReq2d   = out Bool()
    val outSrcOfs  = out UInt(16 bits)
    val outDstAddr = out UInt(16 bits)
    val outLen     = out UInt(10 bits)
    val outBaseSel = out UInt(2 bits)
    val outDir     = out UInt(2 bits)
    val outPlluId  = out UInt(log2Up(numPllus) bits)
    val outDone    = in Bool()
  }

  val arbBits = log2Up(numPllus)
  val rrPtr = Reg(UInt(arbBits bits)) init(0)

  // Round-robin: 从rrPtr开始找第一个有请求的
  // SpinalHDL last-writer-wins: 从后往前遍历，让最接近rrPtr的请求者最后赋值获胜
  val anyReq = io.plluReq.asBits.orR
  val selId = UInt(arbBits bits)
  selId := rrPtr
  for (i <- (numPllus - 1) to 0 by -1) {
    val idx = ((rrPtr + U(i)) % U(numPllus)).resize(arbBits)
    when(io.plluReq(idx)) {
      selId := idx
    }
  }

  // 输出
  io.outReq     := anyReq
  io.outReq2d   := io.plluReq2d(selId)
  io.outSrcOfs  := io.plluSrcOfs(selId)
  io.outDstAddr := io.plluDstAddr(selId)
  io.outLen     := io.plluLen(selId)
  io.outBaseSel := io.plluBaseSel(selId)
  io.outDir     := io.plluDir(selId)
  io.outPlluId  := selId

  // done路由: 只给发出请求的PLLU
  for (i <- 0 until numPllus) {
    io.plluDone(i) := io.outDone && (selId === U(i))
  }

  // 更新round-robin指针
  when(anyReq && io.outDone) {
    rrPtr := (selId + 1) % U(numPllus)
  }
}
```

- [ ] **Step 2: 编写cocotb测试**

```python
# test/cocotb_tests/test_dma_arbiter.py
"""DmaRequestArbiter cocotb测试"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

NUM_PLLUS = 4

async def reset_arb(dut):
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    for i in range(NUM_PLLUS):
        getattr(dut, f"io_plluReq_{i}").value = 0
    dut.io_outDone.value = 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


@cocotb.test()
async def test_single_req(dut):
    """单个PLLU请求正常输出"""
    await reset_arb(dut)
    dut.io_plluReq_0.value = 1
    dut.io_plluSrcOfs_0.value = 0x100
    dut.io_plluLen_0.value = 16
    await RisingEdge(dut.clk)
    assert int(dut.io_outReq.value) == 1
    assert int(dut.io_outPlluId.value) == 0
    assert int(dut.io_outSrcOfs.value) == 0x100


@cocotb.test()
async def test_round_robin(dut):
    """多个PLLU同时请求: round-robin公平"""
    await reset_arb(dut)
    # PLLU 0和1同时请求
    dut.io_plluReq_0.value = 1
    dut.io_plluReq_1.value = 1
    await RisingEdge(dut.clk)
    first = int(dut.io_outPlluId.value)
    # 完成第一个
    dut.io_outDone.value = 1
    await RisingEdge(dut.clk)
    dut.io_outDone.value = 0
    await RisingEdge(dut.clk)
    second = int(dut.io_outPlluId.value)
    assert first != second, "Round-robin应选不同PLLU"
```

- [ ] **Step 3: 生成Verilog + 运行测试**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`
Run: `cd /root/gaojian/working/pllu-chip/test/cocotb_tests && make TOPLEVEL=DmaRequestArbiter MODULE=test_dma_arbiter`

- [ ] **Step 4: 提交**

```bash
git add rtl/src/main/scala/pllu/soc/DmaRequestArbiter.scala test/cocotb_tests/test_dma_arbiter.py
git commit -m "feat(rtl): DmaRequestArbiter — round-robin DMA请求仲裁 + cocotb测试"
```

---

### Task 9: MmioDecoder RTL + 测试

**Files:**
- Create: `rtl/src/main/scala/pllu/soc/MmioDecoder.scala`
- Create: `test/cocotb_tests/test_mmio_decoder.py`

- [ ] **Step 1: 实现MmioDecoder**

MmioDecoder是一个类似AxiInterconnect的二级地址解码器，将0x8000_0000-0x8FFF_FFFF的MMIO区段分发到各外设。

```scala
// rtl/src/main/scala/pllu/soc/MmioDecoder.scala
package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._

/** MMIO二级地址解码器
  * 输入: AxiLite4 slave (从AxiInterconnect slave3)
  * 输出: 10个AxiLite4 master (各外设)
  *
  * 地址映射 (offset from 0x8000_0000):
  *   0x0000 → GlobalCtrl
  *   0x1000-0x4FFF → PlluDebugBridge (64×0x100)
  *   0x5000 → DmaController
  *   0x6000 → GbE/LiteEth (通过CDC)
  *   0x7000 → SdController (通过CDC)
  *   0x8000 → SpiFlashCtrl (通过CDC)
  *   0x9000 → UartCtrl (通过CDC)
  *   0xA000 → GpioCtrl
  *   0xB000 → InterruptCtrl
  *   0xC000 → TimerCtrl
  */
case class MmioDecoder(simMode: Boolean = false) extends Component {
  val axiConfig = AxiLite4Config(addressWidth = 32, dataWidth = 32)

  val numSlaves = 10

  val io = new Bundle {
    val mst  = slave(AxiLite4(axiConfig))
    val globalCtrl    = master(AxiLite4(axiConfig))  // 0
    val plluDebug     = master(AxiLite4(axiConfig))  // 1
    val dmaCtrl       = master(AxiLite4(axiConfig))  // 2
    val gbe           = master(AxiLite4(axiConfig))  // 3
    val sd            = master(AxiLite4(axiConfig))  // 4
    val spi           = master(AxiLite4(axiConfig))  // 5
    val uart          = master(AxiLite4(axiConfig))  // 6
    val gpio          = master(AxiLite4(axiConfig))  // 7
    val intCtrl       = master(AxiLite4(axiConfig))  // 8
    val timer         = master(AxiLite4(axiConfig))  // 9
  }

  // 实现参照AxiInterconnect的手写解码器模式
  // 地址解码: 使用addr[15:12]做粗粒度选择
  // ...（约150行，复用AxiInterconnect的状态机模式）
}
```

具体实现复用AxiInterconnect.scala的写/读通道状态机模式，只更换地址解码逻辑。

- [ ] **Step 2: 编写cocotb测试**

测试各地址范围是否正确路由到对应外设端口。

- [ ] **Step 3: 生成Verilog + 运行测试 + 提交**

```bash
git add rtl/src/main/scala/pllu/soc/MmioDecoder.scala test/cocotb_tests/test_mmio_decoder.py
git commit -m "feat(rtl): MmioDecoder — MMIO区二级地址解码 + cocotb测试"
```

---

### Task 10: DmaController接口适配

**Files:**
- Modify: `rtl/src/main/scala/pllu/DmaController.scala`

- [ ] **Step 1: 添加plluId到DmaController IO**

在DmaController的IO中添加:
```scala
val plluId = in UInt(log2Up(cfg.numPllus) bits)  // 当前DMA请求的PLLU ID
```

无需修改内部逻辑——DmaController仍然处理单个请求，plluId只是透传给外部用于L1端口路由。

- [ ] **Step 2: 运行DmaController现有测试回归**

Run: `cd /root/gaojian/working/pllu-chip/test/cocotb_tests && make TOPLEVEL=DmaControllerSim MODULE=test_dma_controller`
Expected: 所有现有测试PASS

- [ ] **Step 3: 提交**

```bash
git add rtl/src/main/scala/pllu/DmaController.scala
git commit -m "feat(rtl): DmaController添加plluId透传信号"
```

---

## Chunk 4: PlluTileTop + 顶层测试

### Task 11: PlluTileTop RTL

**Files:**
- Create: `rtl/src/main/scala/pllu/soc/PlluTileTop.scala`

- [ ] **Step 1: 实现PlluTileTop**

```scala
// rtl/src/main/scala/pllu/soc/PlluTileTop.scala
package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axilite._
import pllu._

case class PlluTileTop(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    // 外部时钟由SpinalHDL ClockDomain管理，不显式暴露
    // DRAM
    val dramReq    = out Bool()
    val dramWr     = out Bool()
    val dramAddr   = out UInt(32 bits)
    val dramWrData = out Bits(128 bits)
    val dramRdData = in Bits(128 bits)
    val dramGrant  = in Bool()
    // UART
    val uartTx = out Bool()
    val uartRx = in Bool()
    // LED
    val led = out Bits(3 bits)
    // GbE (简化: 黑盒接口)
    // SD (简化: 黑盒接口)
    // SPI (简化: 黑盒接口)
  }

  // ===== 模块例化 =====
  val plluCluster    = PlluCluster(cfg)
  val l2Sram         = L2Sram(cfg)
  val dmaController  = DmaController(cfg)
  val dmaArbiter     = DmaRequestArbiter(cfg.numPllus)
  val riscvSubsystem = RiscvSubsystem()
  val axiInterconnect = AxiInterconnect(simMode = false)
  val mmioDecoder    = MmioDecoder()
  val globalCtrl     = GlobalCtrl(cfg.numPllus)
  val interruptCtrl  = InterruptCtrl()
  val watchdog       = Watchdog(cfg.wdtWidth)
  val plluDebugBridge = PlluDebugBridge(cfg.numPllus)
  // ... 其他外设例化

  // ===== AXI互联 =====
  axiInterconnect.io.mst <> riscvSubsystem.io.axiMaster
  // slave0 → RiscvSram, slave1 → L2, slave2 → DRAM, slave3 → MMIO
  // ...（详细连线参照spec）

  // ===== MMIO解码 =====
  mmioDecoder.io.mst <> axiInterconnect.io.slv3
  mmioDecoder.io.globalCtrl <> globalCtrl.io.axi
  mmioDecoder.io.plluDebug <> plluDebugBridge.io.axi
  mmioDecoder.io.intCtrl <> interruptCtrl.io.axi
  // ...

  // ===== PlluDebugBridge → Cluster =====
  plluCluster.io.debugAddr   := plluDebugBridge.io.debugAddr
  plluCluster.io.debugWrData := plluDebugBridge.io.debugWrData
  plluCluster.io.debugWrEn   := plluDebugBridge.io.debugWrEn
  plluDebugBridge.io.debugRdData := plluCluster.io.debugRdData

  // ===== GlobalCtrl → Cluster =====
  plluCluster.io.plluStart   := globalCtrl.io.plluStart
  plluCluster.io.plluStop    := globalCtrl.io.plluStop
  plluCluster.io.barrierMask := globalCtrl.io.barrierMask
  plluCluster.io.barrierReset := False  // TODO: 从GlobalCtrl扩展
  globalCtrl.io.errorMap     := plluCluster.io.plluError.map(_.orR).asBits

  // ===== DMA仲裁 =====
  for (i <- 0 until cfg.numPllus) {
    dmaArbiter.io.plluReq(i)    := plluCluster.io.dmaReq(i)
    dmaArbiter.io.plluReq2d(i)  := plluCluster.io.dmaReq2d(i)
    plluCluster.io.dmaDone(i)   := dmaArbiter.io.plluDone(i)
  }
  dmaController.io.req       := dmaArbiter.io.outReq
  dmaController.io.req2d     := dmaArbiter.io.outReq2d
  dmaController.io.srcOffset := dmaArbiter.io.outSrcOfs
  dmaController.io.dstAddr   := dmaArbiter.io.outDstAddr
  dmaController.io.length    := dmaArbiter.io.outLen
  dmaController.io.baseSel   := dmaArbiter.io.outBaseSel
  dmaController.io.direction := dmaArbiter.io.outDir
  dmaController.io.plluId    := dmaArbiter.io.outPlluId
  dmaArbiter.io.outDone      := dmaController.io.done

  // DMA L1 demux: 根据plluId路由到正确PLLU
  val activePlluId = dmaArbiter.io.outPlluId
  for (i <- 0 until cfg.numPllus) {
    plluCluster.io.dmaL1Req(i) := dmaController.io.l1Req && (activePlluId === U(i))
    plluCluster.io.dmaL1Wr(i)  := dmaController.io.l1Wr
    plluCluster.io.dmaL1Addr(i) := dmaController.io.l1Addr
    plluCluster.io.dmaL1WrData(i) := dmaController.io.l1WrData
  }
  dmaController.io.l1RdData := plluCluster.io.dmaL1RdData(activePlluId)
  dmaController.io.l1Grant  := plluCluster.io.dmaL1Grant(activePlluId)

  // ===== L2 =====
  dmaController.io.l2Req    <> l2Sram.io.dmaReq
  dmaController.io.l2Wr     <> l2Sram.io.dmaWr
  dmaController.io.l2Addr   <> l2Sram.io.dmaAddr
  dmaController.io.l2WrData <> l2Sram.io.dmaWrData
  dmaController.io.l2RdData <> l2Sram.io.dmaRdData
  dmaController.io.l2Grant  <> l2Sram.io.dmaGrant
  // L2 plluPort tie-off (Phase 1简化)
  l2Sram.io.plluReq := False
  l2Sram.io.plluWr  := False
  l2Sram.io.plluAddr := U(0)
  l2Sram.io.plluWrData := B(0)

  // L2 RISC-V端口: 通过AxiInterconnect slave1连接
  // 需要AXI-to-L2适配逻辑: 把AxiLite4读写转换为l2Sram的rvReq/rvAddr/rvWrData
  // （类似RiscvSram的实现模式，用SlaveFactory或手写解码）
  // TODO: 实现AXI→L2 RV端口适配

  // ===== DRAM =====
  io.dramReq    := dmaController.io.dramReq
  io.dramWr     := dmaController.io.dramWr
  io.dramAddr   := dmaController.io.dramAddr
  io.dramWrData := dmaController.io.dramWrData
  dmaController.io.dramRdData := io.dramRdData
  dmaController.io.dramGrant  := io.dramGrant

  // ===== 中断 =====
  // hardware_spec: 0=DMA, 1=GbE_rx, 2=GbE_tx, 3=SD, 4=温度, 5=保留, 6=Timer, 7=PLLU
  val intSources = Bits(8 bits)
  intSources(0) := dmaController.io.done  // DMA完成
  intSources(1) := False  // GbE rx (TODO)
  intSources(2) := False  // GbE tx (TODO)
  intSources(3) := False  // SD (TODO)
  intSources(4) := False  // 温度告警
  intSources(5) := False  // 保留
  intSources(6) := False  // Timer (TODO: timerCtrl.io.irq)
  intSources(7) := plluCluster.io.plluError.map(_.orR).reduce(_ || _)
  // ... interruptCtrl连线
}
```

- [ ] **Step 2: 添加Verilog生成并编译**

- [ ] **Step 3: 修复编译错误迭代**

PlluTileTop是最大的集成模块，预期会有较多类型/端口适配问题。

- [ ] **Step 4: 提交**

```bash
git add rtl/src/main/scala/pllu/soc/PlluTileTop.scala rtl/src/main/scala/pllu/GenerateVerilog.scala
git commit -m "feat(rtl): PlluTileTop — 芯片顶层集成(Cluster+SoC+DMA仲裁+MMIO解码)"
```

---

### Task 12: PlluTileTop cocotb测试

**Files:**
- Create: `test/cocotb_tests/test_tile_top.py`

- [ ] **Step 1: 编写顶层启动测试**

```python
# test/cocotb_tests/test_tile_top.py
"""PlluTileTop cocotb测试"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge
from axi_helpers import axi_write, axi_read

# 地址常量 (遵循hardware_spec)
GLOBAL_CTRL = 0x80000000
PLLU_DEBUG  = 0x80001000
DMA_CTRL    = 0x80005000
INT_CTRL    = 0x8000B000


async def reset_tile(dut):
    """复位PlluTileTop"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    dut.reset.value = 1
    dut.io_dramRdData.value = 0
    dut.io_dramGrant.value = 0
    dut.io_uartRx.value = 1
    for _ in range(5):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    for _ in range(10):
        await RisingEdge(dut.clk)


@cocotb.test()
async def test_riscv_read_global_ctrl(dut):
    """RISC-V读GlobalCtrl CHIP_ID"""
    await reset_tile(dut)
    # 通过AXI读 0x8000_0000 (CHIP_ID)
    # 注意: 需要RISC-V固件配合，或直接驱动AXI信号
    # 对于cocotb集成测试，直接驱动axiInterconnect的mst端口
    pass  # 具体实现取决于PlluTileTop的信号暴露方式
```

注意：PlluTileTop的cocotb测试复杂度高，因为需要RISC-V固件配合。实际实现时可能需要：
1. 直接驱动AXI信号（绕过RISC-V）
2. 或加载简单的RISC-V固件到SRAM

- [ ] **Step 2: 添加更多顶层测试（DMA仲裁、中断等）**

- [ ] **Step 3: 运行测试 + 提交**

```bash
git add test/cocotb_tests/test_tile_top.py
git commit -m "test(cocotb): PlluTileTop — 顶层集成测试"
```

---

## Chunk 5: 收尾

### Task 13: 完善GenerateVerilog + 全量编译

**Files:**
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala`

- [ ] **Step 1: 添加所有新模块到Verilog生成列表**

确保以下模块全部生成Verilog:
- PlluUnit (sim配置)
- MeshInterconnect (sim配置)
- PlluCluster (sim配置)
- DmaRequestArbiter (sim配置)
- MmioDecoder
- PlluTileTop (sim配置)

- [ ] **Step 2: 全量编译**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`
Expected: 无报错，所有.v文件生成

- [ ] **Step 3: 提交**

```bash
git add rtl/gen/*.v rtl/src/main/scala/pllu/GenerateVerilog.scala
git commit -m "feat(rtl): 全量Verilog生成 — Sub5所有模块"
```

---

### Task 14: BMC形式验证

**Files:**
- Modify: `rtl/src/main/scala/pllu/PlluUnit.scala` (添加formal断言)
- Modify: `rtl/src/main/scala/pllu/PlluCluster.scala` (添加formal断言)

- [ ] **Step 1: PlluUnit双缓冲不变式断言**

在PlluUnit.scala的`GenerationFlags.formal`块中添加:
```scala
GenerationFlags.formal {
  import spinal.core.formal._
  assumeInitial(clockDomain.isResetActive)
  // 双缓冲: MAC读半区 ≠ DMA写半区
  when(l1Sram.io.macRdReq && l1Sram.io.dmaReq && l1Sram.io.dmaWr) {
    assert(l1Sram.io.macRdAddr(cfg.l1AddrWidth - 1) =/=
           l1Sram.io.dmaAddr(cfg.l1AddrWidth - 1),
           "MAC读和DMA写不能在同一半区")
  }
  // L1同一时刻只有一个grant
  val grantCount = l1Sram.io.macGrant.asUInt +^ l1Sram.io.dmaGrant.asUInt +^
                   l1Sram.io.seqGrant.asUInt +^ l1Sram.io.dbgGrant.asUInt
  assert(grantCount <= 1, "L1同一时刻最多一个grant")
}
```

- [ ] **Step 2: PlluCluster地址解码断言**

在PlluCluster.scala的`GenerationFlags.formal`块中添加:
```scala
GenerationFlags.formal {
  import spinal.core.formal._
  assumeInitial(clockDomain.isResetActive)
  // 地址解码: debugWrEn时恰好一个PLLU被选中
  when(io.debugWrEn) {
    val wrEnCount = plluUnits.map(_.io.debugWrEn.asUInt(1 bits)).reduce(_ +^ _)
    assert(wrEnCount === 1, "debugWrEn时恰好一个PLLU被选中")
  }
}
```

- [ ] **Step 3: 生成formal Verilog并运行BMC**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilogFormal"
# 运行SymbiYosys BMC
cd /root/gaojian/working/pllu-chip && sby -f rtl/formal/PlluUnit.sby
```

- [ ] **Step 4: 提交**

```bash
git add rtl/src/main/scala/pllu/PlluUnit.scala rtl/src/main/scala/pllu/PlluCluster.scala
git commit -m "formal(rtl): PlluUnit双缓冲+L1互斥 + PlluCluster地址解码 BMC断言"
```

---

### Task 15: 全量cocotb回归 + 更新PROGRESS.md

- [ ] **Step 1: 运行所有Sub5 cocotb测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
for mod in test_pllu_unit test_mesh_interconnect test_pllu_cluster test_dma_arbiter test_mmio_decoder test_tile_top; do
  make TOPLEVEL=$(echo $mod | sed 's/test_//;s/_\(.\)/\U\1/g;s/^./\U&/') MODULE=$mod || echo "FAIL: $mod"
done
```

- [ ] **Step 2: 运行Sub1-Sub4回归测试确保无退化**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
# 抽样运行关键模块
for mod in test_sequencer test_mac_array test_l1_sram test_dma_controller test_riscv_subsystem; do
  make TOPLEVEL=$(echo $mod | sed 's/test_//;s/_\(.\)/\U\1/g;s/^./\U&/') MODULE=$mod || echo "FAIL: $mod"
done
```

- [ ] **Step 3: 更新PROGRESS.md**

```markdown
## 当前状态

**Phase 1 Sub5 顶层集成 — 完成** (Python 299 tests + cocotb ~285 tests + BMC)

## 下一步

Phase 2: FPGA验证 (8 PLLU配置上FPGA)
```

- [ ] **Step 4: 提交**

```bash
git add PROGRESS.md
git commit -m "docs: Sub5完成 — Phase 1 RTL全部完成"
```

---

## 任务依赖关系

```
Task 1 (PlluUnit RTL)
  → Task 2 (PlluUnit冒烟测试)
  → Task 3 (PlluUnit微程序测试)

Task 4 (MeshInterconnect) — 与Task 2/3并行
  → Task 5 (Mesh测试)

Task 1 + Task 4
  → Task 6 (PlluCluster RTL)
  → Task 7 (PlluCluster测试)

Task 8 (DmaArbiter) — 与Task 6并行
Task 9 (MmioDecoder) — 与Task 6并行
Task 10 (DmaController改造) — 与Task 6并行

Task 6 + Task 8 + Task 9 + Task 10
  → Task 11 (PlluTileTop RTL)
  → Task 12 (TileTop测试)

Task 12 → Task 13 (全量编译) → Task 14 (BMC形式验证) → Task 15 (回归+收尾)
```
