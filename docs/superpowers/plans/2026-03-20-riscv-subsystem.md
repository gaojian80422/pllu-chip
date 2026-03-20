# RiscvSubsystem Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 集成VexRiscv CPU，通过Axi4ToAxiLite4 adapter和Axi4SimpleArbiter暴露单个AxiLite4 master端口。

**Architecture:** VexRiscv IBus/DBus各自转AXI4，经arbiter合并为单个AXI4 master，再经adapter剥离为AxiLite4。RiscvSubsystem只含3个组件（CPU+arbiter+adapter），InterruptCtrl/Watchdog/外设均在外部。

**Tech Stack:** SpinalHDL 1.12.0 / VexRiscv (commit 509b330391) / Icarus Verilog / cocotb 2.0

**Spec:** `docs/superpowers/specs/2026-03-20-riscv-subsystem-design.md`

---

## 文件结构

### 新建文件

| 文件 | 职责 |
|------|------|
| `rtl/src/main/scala/pllu/soc/Axi4ToAxiLite4.scala` | AXI4→AxiLite4纯组合适配器 |
| `rtl/src/main/scala/pllu/soc/Axi4SimpleArbiter.scala` | IBus(RO)+DBus(RW)→单AXI4仲裁器 |
| `rtl/src/main/scala/pllu/soc/RiscvSubsystem.scala` | VexRiscv+Arbiter+Adapter薄封装 |
| `test/cocotb_tests/test_axi4_to_axilite4.py` | Adapter 3个测试 |
| `test/cocotb_tests/test_axi4_arbiter.py` | Arbiter 4个测试 |
| `test/cocotb_tests/test_riscv_subsystem.py` | 集成 4个测试 |

### 修改文件

| 文件 | 变更 |
|------|------|
| `rtl/src/main/scala/pllu/GenerateVerilog.scala` | 添加3个新模块的Verilog生成 |

---

## Chunk 1: Adapter + Arbiter + RiscvSubsystem

### Task 1: Axi4ToAxiLite4 — AXI4→AxiLite4适配器

**Files:**
- Create: `rtl/src/main/scala/pllu/soc/Axi4ToAxiLite4.scala`
- Create: `test/cocotb_tests/test_axi4_to_axilite4.py`
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala`

- [ ] **Step 1: 编写cocotb测试**

```python
# test/cocotb_tests/test_axi4_to_axilite4.py
"""Axi4ToAxiLite4 adapter cocotb测试
验证AXI4信号正确透传到AxiLite4（剥离id/burst/len等）
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


async def reset_dut(dut):
    dut.reset.value = 1
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


@cocotb.test()
async def test_write_passthrough(dut):
    """AXI4写→AxiLite4写，地址/数据/strb正确透传"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut)

    # 驱动AXI4 AW通道
    dut.io_axi4_aw_valid.value = 1
    dut.io_axi4_aw_payload_addr.value = 0x80001000
    dut.io_axi4_aw_payload_id.value = 0
    dut.io_axi4_aw_payload_len.value = 0     # 单拍
    dut.io_axi4_aw_payload_size.value = 2    # 4字节
    dut.io_axi4_aw_payload_burst.value = 1   # INCR

    # 驱动AXI4 W通道
    dut.io_axi4_w_valid.value = 1
    dut.io_axi4_w_payload_data.value = 0xDEADBEEF
    dut.io_axi4_w_payload_strb.value = 0xF
    dut.io_axi4_w_payload_last.value = 1

    # AxiLite4侧接受
    dut.io_axil_aw_ready.value = 1
    dut.io_axil_w_ready.value = 1

    await RisingEdge(dut.clk)

    # 验证AxiLite4侧收到正确值
    assert int(dut.io_axil_aw_valid.value) == 1
    assert int(dut.io_axil_aw_payload_addr.value) == 0x80001000
    assert int(dut.io_axil_w_valid.value) == 1
    assert int(dut.io_axil_w_payload_data.value) == 0xDEADBEEF
    assert int(dut.io_axil_w_payload_strb.value) == 0xF

    # AXI4侧应看到ready
    assert int(dut.io_axi4_aw_ready.value) == 1
    assert int(dut.io_axi4_w_ready.value) == 1

    dut.io_axi4_aw_valid.value = 0
    dut.io_axi4_w_valid.value = 0

    # B通道回传
    dut.io_axil_b_valid.value = 1
    dut.io_axil_b_payload_resp.value = 0
    dut.io_axi4_b_ready.value = 1
    await RisingEdge(dut.clk)
    assert int(dut.io_axi4_b_valid.value) == 1
    assert int(dut.io_axi4_b_payload_resp.value) == 0


@cocotb.test()
async def test_read_passthrough(dut):
    """AXI4读→AxiLite4读，地址透传+数据回传"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut)

    # AR通道
    dut.io_axi4_ar_valid.value = 1
    dut.io_axi4_ar_payload_addr.value = 0x00000100
    dut.io_axi4_ar_payload_id.value = 0
    dut.io_axi4_ar_payload_len.value = 0
    dut.io_axi4_ar_payload_size.value = 2
    dut.io_axi4_ar_payload_burst.value = 1
    dut.io_axil_ar_ready.value = 1

    await RisingEdge(dut.clk)
    assert int(dut.io_axil_ar_valid.value) == 1
    assert int(dut.io_axil_ar_payload_addr.value) == 0x00000100

    dut.io_axi4_ar_valid.value = 0

    # R通道回传
    dut.io_axil_r_valid.value = 1
    dut.io_axil_r_payload_data.value = 0xCAFEBABE
    dut.io_axil_r_payload_resp.value = 0
    dut.io_axi4_r_ready.value = 1
    await RisingEdge(dut.clk)
    assert int(dut.io_axi4_r_valid.value) == 1
    assert int(dut.io_axi4_r_payload_data.value) == 0xCAFEBABE


@cocotb.test()
async def test_burst_assertion(dut):
    """len!=0时仿真断言应触发（或至少信号正确转发）"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut)

    # 正常单拍请求不应有问题
    dut.io_axi4_ar_valid.value = 1
    dut.io_axi4_ar_payload_addr.value = 0x00
    dut.io_axi4_ar_payload_len.value = 0  # 单拍=OK
    dut.io_axil_ar_ready.value = 1
    await RisingEdge(dut.clk)
    assert int(dut.io_axil_ar_valid.value) == 1
    dut.io_axi4_ar_valid.value = 0
    await RisingEdge(dut.clk)
    # 如果len>0，硬件断言会触发（仅仿真模式）
    # cocotb无法直接捕获assert，但至少验证正常路径
```

IMPORTANT: 信号名取决于SpinalHDL生成。上面用`io_axi4_*`和`io_axil_*`作为占位，实际需查看生成的Verilog调整。

- [ ] **Step 2: 实现Axi4ToAxiLite4**

```scala
// rtl/src/main/scala/pllu/soc/Axi4ToAxiLite4.scala
package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axi._
import spinal.lib.bus.amba4.axilite._

/** AXI4 Full → AxiLite4 纯组合适配器（0延迟）
  * 假设: 输入AXI4不发burst(len=0)
  */
case class Axi4ToAxiLite4(
  axi4Config: Axi4Config = Axi4Config(addressWidth = 32, dataWidth = 32, idWidth = 1),
  axilConfig: AxiLite4Config = AxiLite4Config(addressWidth = 32, dataWidth = 32)
) extends Component {
  val io = new Bundle {
    val axi4 = slave(Axi4(axi4Config))
    val axil = master(AxiLite4(axilConfig))
  }

  // AW通道: addr+valid/ready直连, 丢弃id/burst/len/size/qos等
  io.axil.aw.valid          := io.axi4.aw.valid
  io.axi4.aw.ready          := io.axil.aw.ready
  io.axil.aw.payload.addr   := io.axi4.aw.payload.addr

  // W通道: data/strb+valid/ready直连, 丢弃last
  io.axil.w.valid            := io.axi4.w.valid
  io.axi4.w.ready            := io.axil.w.ready
  io.axil.w.payload.data     := io.axi4.w.payload.data
  io.axil.w.payload.strb     := io.axi4.w.payload.strb

  // B通道: resp+valid/ready直连, 补id=0
  io.axi4.b.valid            := io.axil.b.valid
  io.axil.b.ready            := io.axi4.b.ready
  io.axi4.b.payload.resp     := io.axil.b.payload.resp
  io.axi4.b.payload.id       := 0

  // AR通道: addr+valid/ready直连
  io.axil.ar.valid            := io.axi4.ar.valid
  io.axi4.ar.ready            := io.axil.ar.ready
  io.axil.ar.payload.addr     := io.axi4.ar.payload.addr

  // R通道: data/resp+valid/ready直连, 补id=0/last=1
  io.axi4.r.valid             := io.axil.r.valid
  io.axil.r.ready             := io.axi4.r.ready
  io.axi4.r.payload.data      := io.axil.r.payload.data
  io.axi4.r.payload.resp      := io.axil.r.payload.resp
  io.axi4.r.payload.id        := 0
  io.axi4.r.payload.last      := True  // 单拍, 永远last

  // 仿真断言: 确认无burst
  GenerationFlags.formal {
    when(io.axi4.aw.valid) { assert(io.axi4.aw.payload.len === 0) }
    when(io.axi4.ar.valid) { assert(io.axi4.ar.payload.len === 0) }
  }
}
```

IMPORTANT: SpinalHDL的`Axi4Config`和`Axi4`的确切API需在实现时验证。关键字段：
- `Axi4Config(addressWidth, dataWidth, idWidth)` — idWidth可能必须>=1
- `Axi4`的payload字段名可能是`addr`/`data`/`strb`/`resp`/`id`/`len`/`burst`/`size`/`last`
- 如果`Axi4Config`还有`useId`/`useBurst`等开关，需要正确配置

- [ ] **Step 3: 添加到GenerateVerilog并生成**

```scala
// GenerateVerilog.scala 添加:
import spinal.lib.bus.amba4.axi._
outCfg.generate(Axi4ToAxiLite4())
```

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog"
```

- [ ] **Step 4: 检查端口名并调整测试**

```bash
head -50 rtl/gen/Axi4ToAxiLite4.v
```

根据实际端口名修正cocotb测试中的信号名。

- [ ] **Step 5: 运行cocotb测试**

```bash
cd test/cocotb_tests && make SIM=icarus TOPLEVEL=Axi4ToAxiLite4 MODULE=test_axi4_to_axilite4
```

Expected: 3/3 PASS

- [ ] **Step 6: 提交**

```bash
git add rtl/src/main/scala/pllu/soc/Axi4ToAxiLite4.scala test/cocotb_tests/test_axi4_to_axilite4.py rtl/src/main/scala/pllu/GenerateVerilog.scala
git commit -m "feat(soc): Axi4ToAxiLite4 — AXI4→AxiLite4纯组合适配器 + 3个cocotb测试"
```

---

### Task 2: Axi4SimpleArbiter — 2-to-1 AXI4仲裁器

**Files:**
- Create: `rtl/src/main/scala/pllu/soc/Axi4SimpleArbiter.scala`
- Create: `test/cocotb_tests/test_axi4_arbiter.py`
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala`

- [ ] **Step 1: 编写cocotb测试**

```python
# test/cocotb_tests/test_axi4_arbiter.py
"""Axi4SimpleArbiter cocotb测试
port0=IBus(read-only), port1=DBus(read-write)
策略: DBus优先 + 连续4次后强制IBus
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


async def reset_dut(dut):
    dut.reset.value = 1
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


@cocotb.test()
async def test_dbus_write_priority(dut):
    """DBus写请求优先于IBus读请求"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut)

    # 同时发起IBus读和DBus写
    # IBus AR
    dut.io_ibus_ar_valid.value = 1
    dut.io_ibus_ar_payload_addr.value = 0x100
    # DBus AW+W
    dut.io_dbus_aw_valid.value = 1
    dut.io_dbus_aw_payload_addr.value = 0x80000000
    dut.io_dbus_w_valid.value = 1
    dut.io_dbus_w_payload_data.value = 0x1234
    dut.io_dbus_w_payload_strb.value = 0xF
    dut.io_dbus_w_payload_last.value = 1

    # 输出侧接受
    dut.io_out_aw_ready.value = 1
    dut.io_out_w_ready.value = 1
    dut.io_out_ar_ready.value = 1

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)

    # DBus写应先被服务
    # 验证output AW有效且地址是DBus的
    # (具体信号名需查Verilog后调整)


@cocotb.test()
async def test_ibus_read_alone(dut):
    """无DBus请求时IBus正常读"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut)

    dut.io_ibus_ar_valid.value = 1
    dut.io_ibus_ar_payload_addr.value = 0x00000040
    dut.io_dbus_aw_valid.value = 0
    dut.io_dbus_ar_valid.value = 0
    dut.io_out_ar_ready.value = 1

    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    # 输出AR应有效


@cocotb.test()
async def test_alternating_access(dut):
    """交替DBus和IBus请求"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut)
    # 连续交替请求，验证都能完成


@cocotb.test()
async def test_fairness_after_4_dbus(dut):
    """连续4次DBus后，IBus获得授权"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut)
    # 同时保持IBus和DBus请求有效
    # 前4次应服务DBus
    # 第5次应强制服务IBus
```

IMPORTANT: 测试骨架需在查看生成Verilog后补全信号名和断言。实现子代理应根据实际端口名完善所有测试。

- [ ] **Step 2: 实现Axi4SimpleArbiter**

```scala
// rtl/src/main/scala/pllu/soc/Axi4SimpleArbiter.scala
package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axi._

/** 2-to-1 AXI4仲裁器: IBus(read-only) + DBus(read-write) → 单AXI4 master
  * 策略: DBus优先, 连续4次后强制IBus (防饿死)
  */
case class Axi4SimpleArbiter(axiConfig: Axi4Config = Axi4Config(32, 32, 1)) extends Component {
  val io = new Bundle {
    val ibus = slave(Axi4ReadOnly(axiConfig))   // port0: 只有AR/R
    val dbus = slave(Axi4(axiConfig))           // port1: 全部5通道
    val out  = master(Axi4(axiConfig))          // 合并输出
  }

  val fairCnt = Reg(UInt(3 bits)) init(0)  // 连续DBus授权计数
  val forceIbus = fairCnt >= 4             // 强制IBus标志

  object State extends SpinalEnum {
    val IDLE, DBUS_WR, DBUS_RD, IBUS_RD = newElement()
  }
  val state = RegInit(State.IDLE)

  // 默认: 所有ready=0, output valid=0
  io.ibus.ar.ready := False
  io.ibus.r.valid := False
  io.ibus.r.payload := io.out.r.payload  // 数据穿透

  io.dbus.aw.ready := False
  io.dbus.w.ready := False
  io.dbus.b.valid := False
  io.dbus.b.payload := io.out.b.payload
  io.dbus.ar.ready := False
  io.dbus.r.valid := False
  io.dbus.r.payload := io.out.r.payload

  io.out.aw.valid := False
  io.out.aw.payload := io.dbus.aw.payload
  io.out.w.valid := False
  io.out.w.payload := io.dbus.w.payload
  io.out.ar.valid := False
  io.out.ar.payload := io.dbus.ar.payload
  io.out.b.ready := False
  io.out.r.ready := False

  switch(state) {
    is(State.IDLE) {
      // 仲裁决策
      val dbusWant = io.dbus.aw.valid || io.dbus.ar.valid
      val ibusWant = io.ibus.ar.valid

      when(dbusWant && !(forceIbus && ibusWant)) {
        // DBus优先（除非强制IBus）
        when(io.dbus.aw.valid) {
          state := State.DBUS_WR
          fairCnt := fairCnt + 1
        }.elsewhen(io.dbus.ar.valid) {
          state := State.DBUS_RD
          fairCnt := fairCnt + 1
        }
      }.elsewhen(ibusWant) {
        state := State.IBUS_RD
        fairCnt := 0  // IBus获授权,重置计数
      }
    }

    is(State.DBUS_WR) {
      // 转发AW
      io.out.aw.valid := io.dbus.aw.valid
      io.out.aw.payload := io.dbus.aw.payload
      io.dbus.aw.ready := io.out.aw.ready
      // 转发W
      io.out.w.valid := io.dbus.w.valid
      io.out.w.payload := io.dbus.w.payload
      io.dbus.w.ready := io.out.w.ready
      // 等B
      io.dbus.b.valid := io.out.b.valid
      io.out.b.ready := io.dbus.b.ready
      when(io.out.b.fire) { state := State.IDLE }
    }

    is(State.DBUS_RD) {
      io.out.ar.valid := io.dbus.ar.valid
      io.out.ar.payload := io.dbus.ar.payload
      io.dbus.ar.ready := io.out.ar.ready
      io.dbus.r.valid := io.out.r.valid
      io.out.r.ready := io.dbus.r.ready
      when(io.out.r.fire) { state := State.IDLE }
    }

    is(State.IBUS_RD) {
      io.out.ar.valid := io.ibus.ar.valid
      io.out.ar.payload.addr := io.ibus.ar.payload.addr
      // 补全其他AR字段
      io.out.ar.payload.id := 0
      io.out.ar.payload.len := 0
      io.out.ar.payload.size := 2  // 4字节
      io.out.ar.payload.burst := 1 // INCR
      io.ibus.ar.ready := io.out.ar.ready
      io.ibus.r.valid := io.out.r.valid
      io.out.r.ready := io.ibus.r.ready
      when(io.out.r.fire) { state := State.IDLE }
    }
  }
}
```

IMPORTANT:
- `Axi4ReadOnly`可能不是SpinalHDL标准类型。如果不存在，用`Axi4`并忽略AW/W/B通道。
- `io.out.ar.payload := io.dbus.ar.payload`这种整Bundle赋值需确认SpinalHDL是否支持。如果不支持，需逐字段赋值。
- DBUS_WR状态需同时转发AW和W，可能需要在AW和W都完成后才进入等B阶段。

- [ ] **Step 3: 添加到GenerateVerilog并生成**

```scala
outCfg.generate(Axi4SimpleArbiter())
```

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog"
```

- [ ] **Step 4: 检查端口名，完善测试断言，运行**

```bash
cd test/cocotb_tests && make SIM=icarus TOPLEVEL=Axi4SimpleArbiter MODULE=test_axi4_arbiter
```

Expected: 4/4 PASS

- [ ] **Step 5: 提交**

```bash
git add rtl/src/main/scala/pllu/soc/Axi4SimpleArbiter.scala test/cocotb_tests/test_axi4_arbiter.py rtl/src/main/scala/pllu/GenerateVerilog.scala
git commit -m "feat(soc): Axi4SimpleArbiter — IBus+DBus合并仲裁器(公平性) + 4个cocotb测试"
```

---

### Task 3: RiscvSubsystem — VexRiscv薄封装

**Files:**
- Create: `rtl/src/main/scala/pllu/soc/RiscvSubsystem.scala`
- Create: `test/cocotb_tests/test_riscv_subsystem.py`
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala`

- [ ] **Step 1: 实现RiscvSubsystem**

```scala
// rtl/src/main/scala/pllu/soc/RiscvSubsystem.scala
package pllu.soc

import spinal.core._
import spinal.lib._
import spinal.lib.bus.amba4.axi._
import spinal.lib.bus.amba4.axilite._
import vexriscv._
import vexriscv.plugin._

case class RiscvSubsystem() extends Component {
  val axilConfig = AxiLite4Config(addressWidth = 32, dataWidth = 32)

  val io = new Bundle {
    val axiMaster = master(AxiLite4(axilConfig))
    val irq       = in  Bool()       // 来自外部InterruptCtrl（已同步到clk_core）
    val timerIrq  = in  Bool()       // 来自外部TimerCtrl（已同步到clk_core）
  }

  // 1. VexRiscv CPU
  val cpuConfig = VexRiscvConfig(
    plugins = List(
      new IBusSimplePlugin(
        resetVector = 0x00000000L,
        cmdForkOnSecondStage = false,
        cmdForkPersistence = true
      ),
      new DBusSimplePlugin(
        catchAddressMisaligned = false,
        catchAccessFault = false
      ),
      new CsrPlugin(CsrPluginConfig.smallest),
      new DecoderSimplePlugin(),
      new RegFilePlugin(regFileReadyKind = plugin.SYNC, zeroBoot = false),
      new IntAluPlugin,
      new SrcPlugin(separatedAddSub = false),
      new FullBarrelShifterPlugin,
      new HazardSimplePlugin(
        bypassExecute = true,
        bypassMemory = true,
        bypassWriteBack = true,
        bypassWriteBackBuffer = true
      ),
      new BranchPlugin(earlyBranch = false),
      new MulPlugin,
      new DivPlugin,
      new ExternalInterruptArrayPlugin(arrayWidth = 8)
    )
  )
  val cpu = new VexRiscv(cpuConfig)

  // 2. 总线转换
  val iBusAxi4 = cpu.iBus.toAxi4ReadOnly()
  val dBusAxi4 = cpu.dBus.toAxi4Shared().toAxi4()

  // 获取AXI4配置（从转换结果推断）
  val axi4Config = dBusAxi4.config

  // 3. 仲裁器
  val arbiter = Axi4SimpleArbiter(axi4Config)
  arbiter.io.ibus <> iBusAxi4
  arbiter.io.dbus <> dBusAxi4

  // 4. AXI4→AxiLite4适配器
  val adapter = Axi4ToAxiLite4(axi4Config, axilConfig)
  adapter.io.axi4 <> arbiter.io.out
  io.axiMaster <> adapter.io.axil

  // 5. 中断连接
  cpu.externalInterruptArray := io.irq.asBits.resize(8)
  cpu.timerInterrupt := io.timerIrq
}
```

IMPORTANT:
- `cpu.iBus`和`cpu.dBus`是VexRiscv plugin暴露的信号，需确认实际名称
- `cpu.iBus.toAxi4ReadOnly()`返回类型可能是`Axi4ReadOnly`或`Axi4`
- `cpu.externalInterruptArray`和`cpu.timerInterrupt`的实际信号名需查看VexRiscv源码
- `<>`连接操作符需确认两端类型兼容
- 如果`Axi4ReadOnly`和`Axi4`类型不兼容arbiter的slave端口，需要适配

实现子代理需要：
1. 先查看VexRiscv的实际API（iBus/dBus类型、toAxi4转换返回类型、中断信号名）
2. 适配arbiter的端口类型
3. 确保sbt编译通过

- [ ] **Step 2: 编写cocotb集成测试**

```python
# test/cocotb_tests/test_riscv_subsystem.py
"""RiscvSubsystem集成测试
验证VexRiscv通过arbiter+adapter在axiMaster端口产生请求
"""
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge


async def reset_dut(dut):
    dut.reset.value = 1
    dut.io_irq.value = 0
    dut.io_timerIrq.value = 0
    for _ in range(5):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    await RisingEdge(dut.clk)


@cocotb.test()
async def test_cpu_fetches_from_reset_vector(dut):
    """复位后CPU应从地址0取指→axiMaster产生AR请求"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut)

    # axiMaster侧始终ready
    dut.io_axiMaster_aw_ready.value = 1
    dut.io_axiMaster_w_ready.value = 1
    dut.io_axiMaster_ar_ready.value = 1
    dut.io_axiMaster_b_valid.value = 0
    dut.io_axiMaster_r_valid.value = 0

    # 等待AR请求出现
    ar_seen = False
    first_addr = None
    for _ in range(100):
        await RisingEdge(dut.clk)
        if int(dut.io_axiMaster_ar_valid.value):
            first_addr = int(dut.io_axiMaster_ar_payload_addr.value)
            ar_seen = True
            # 返回NOP指令 (addi x0, x0, 0 = 0x00000013)
            dut.io_axiMaster_r_valid.value = 1
            dut.io_axiMaster_r_payload_data.value = 0x00000013
            dut.io_axiMaster_r_payload_resp.value = 0
            await RisingEdge(dut.clk)
            dut.io_axiMaster_r_valid.value = 0
            break

    assert ar_seen, "CPU应在100周期内发出AR请求"
    assert first_addr == 0x00000000, f"首个取指地址应为0, got {first_addr:#x}"


@cocotb.test()
async def test_cpu_fetches_sequential(dut):
    """CPU连续取指→地址递增"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut)

    dut.io_axiMaster_aw_ready.value = 1
    dut.io_axiMaster_w_ready.value = 1
    dut.io_axiMaster_ar_ready.value = 1
    dut.io_axiMaster_r_valid.value = 0

    addrs = []
    nop = 0x00000013  # addi x0, x0, 0
    for _ in range(200):
        await RisingEdge(dut.clk)
        if int(dut.io_axiMaster_ar_valid.value):
            addr = int(dut.io_axiMaster_ar_payload_addr.value)
            addrs.append(addr)
            dut.io_axiMaster_r_valid.value = 1
            dut.io_axiMaster_r_payload_data.value = nop
            dut.io_axiMaster_r_payload_resp.value = 0
        else:
            dut.io_axiMaster_r_valid.value = 0

    assert len(addrs) >= 3, f"应至少取3条指令, got {len(addrs)}"
    # 地址应递增(NOP是4字节)
    for i in range(1, min(len(addrs), 5)):
        assert addrs[i] >= addrs[i-1], f"地址应递增: {addrs}"


@cocotb.test()
async def test_irq_input_active(dut):
    """irq输入不crash CPU"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())
    await reset_dut(dut)

    dut.io_axiMaster_ar_ready.value = 1
    dut.io_axiMaster_aw_ready.value = 1
    dut.io_axiMaster_w_ready.value = 1
    dut.io_axiMaster_r_valid.value = 0

    # 给CPU几条NOP
    for _ in range(50):
        await RisingEdge(dut.clk)
        if int(dut.io_axiMaster_ar_valid.value):
            dut.io_axiMaster_r_valid.value = 1
            dut.io_axiMaster_r_payload_data.value = 0x00000013
            dut.io_axiMaster_r_payload_resp.value = 0
        else:
            dut.io_axiMaster_r_valid.value = 0

    # 触发irq
    dut.io_irq.value = 1
    for _ in range(50):
        await RisingEdge(dut.clk)
        if int(dut.io_axiMaster_ar_valid.value):
            dut.io_axiMaster_r_valid.value = 1
            dut.io_axiMaster_r_payload_data.value = 0x00000013
            dut.io_axiMaster_r_payload_resp.value = 0
        else:
            dut.io_axiMaster_r_valid.value = 0
    # 不crash即可


@cocotb.test()
async def test_reset_vector_address(dut):
    """验证reset后首个请求确实是地址0"""
    clock = Clock(dut.clk, 2, units="ns")
    cocotb.start_soon(clock.start())

    # 用不同的复位时长
    dut.reset.value = 1
    dut.io_irq.value = 0
    dut.io_timerIrq.value = 0
    for _ in range(10):
        await RisingEdge(dut.clk)
    dut.reset.value = 0

    dut.io_axiMaster_ar_ready.value = 1
    dut.io_axiMaster_aw_ready.value = 1
    dut.io_axiMaster_w_ready.value = 1
    dut.io_axiMaster_r_valid.value = 0

    for _ in range(50):
        await RisingEdge(dut.clk)
        if int(dut.io_axiMaster_ar_valid.value):
            addr = int(dut.io_axiMaster_ar_payload_addr.value)
            assert addr == 0, f"复位后首地址应为0, got {addr:#x}"
            break
```

- [ ] **Step 3: 添加到GenerateVerilog并生成**

```scala
outCfg.generate(RiscvSubsystem())
```

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog"
```

IMPORTANT: RiscvSubsystem包含VexRiscv，生成的Verilog会很大（几千行）。编译时间也会更长。如果编译失败，检查VexRiscv plugin配置是否正确。

- [ ] **Step 4: 运行cocotb测试**

```bash
cd test/cocotb_tests && make SIM=icarus TOPLEVEL=RiscvSubsystem MODULE=test_riscv_subsystem
```

Expected: 4/4 PASS。如果Icarus Verilog编译RiscvSubsystem太慢或失败，可能需要调试。

- [ ] **Step 5: 提交**

```bash
git add rtl/src/main/scala/pllu/soc/RiscvSubsystem.scala test/cocotb_tests/test_riscv_subsystem.py rtl/src/main/scala/pllu/GenerateVerilog.scala
git commit -m "feat(soc): RiscvSubsystem — VexRiscv+Arbiter+Adapter薄封装 + 4个cocotb集成测试"
```
