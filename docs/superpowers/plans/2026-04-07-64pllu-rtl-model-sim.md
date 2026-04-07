# 64-PLLU 全 RTL 模型级仿真 实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在 64-PLLU 全配置 RTL (PlluFullSimTop) 上跑通所有 6 个已验证模型，实现与 Python sim token 级一致。

**Architecture:** 新增 `PlluConfig.fullSim = asic` + `SimDram` 仿真 DRAM 模型，PlluSimTop 内部闭合 DRAM 路径。cocotb 通过 Verilator 内部信号直接预加载 DRAM/L2/L1/IRAM，然后启动 64 个 PLLU 执行模型前向。

**Tech Stack:** SpinalHDL (Scala 2.12), Verilator, cocotb, Python 3.11, numpy, pytest

**Spec:** `docs/superpowers/specs/2026-04-07-64pllu-rtl-model-sim-design.md`

---

## Chunk 1: RTL 基础设施

### Task 1: 新增 PlluConfig.fullSim

**Files:**
- Modify: `rtl/src/main/scala/pllu/Config.scala:36-45`

- [ ] **Step 1: 添加 fullSim 配置**

在 `PlluConfig` companion object 中添加 `fullSim`，直接继承 `asic`：

```scala
// Config.scala, 在 object PlluConfig 内 modelSim 后面追加:
  def fullSim = asic  // 与 asic 完全一致，差异仅在平台层
```

- [ ] **Step 2: 验证编译**

```bash
cd /root/gaojian/working/pllu-chip/rtl
sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5
```

Expected: 编译成功，无新错误（fullSim 暂未被引用）。

- [ ] **Step 3: Commit**

```bash
git add rtl/src/main/scala/pllu/Config.scala
git commit -m "feat(rtl): 新增 PlluConfig.fullSim = asic 配置"
```

---

### Task 2: 新增 SimDram 仿真 DRAM 模型

**Files:**
- Create: `rtl/src/main/scala/pllu/SimDram.scala`

**背景:** 替代现有 `LiteDramBlackBox`（1KB AXI Lite4），为 DMA 提供 128-bit req/grant 端口，为 RISC-V 提供 AXI Lite4 端口。DMA 优先仲裁。容量参数化。

- [ ] **Step 1: 创建 SimDram.scala**

```scala
package pllu

import spinal.core._
import spinal.lib.bus.amba4.axilite._

/**
 * 仿真用 DRAM 模型。
 *
 * 两个访问端口共享一块内存：
 *   1. DMA 端口 (128-bit, req/grant 握手) — 优先级高
 *   2. RISC-V AXI Lite4 端口 (32-bit) — 优先级低
 *
 * 仿真专用，FPGA/ASIC 阶段由真实 DDR 控制器替代。
 * Verilator 编译后 Mem 映射为主机内存。
 *
 * @param sizeBytes DRAM 容量（字节），默认 16MB（小模型），真实模型需更大
 */
case class SimDram(sizeBytes: Long = 16L * 1024 * 1024) extends Component {
  val wordCount = (sizeBytes / 16).toInt
  val addrWidth = log2Up(sizeBytes.toInt)

  val io = new Bundle {
    // DMA 端口 (与 DmaController.io.dram / PhysicalPorts.DramPort 一致)
    val dmaReq    = in  Bool()
    val dmaWr     = in  Bool()
    val dmaAddr   = in  UInt(32 bits)
    val dmaWrData = in  Bits(128 bits)
    val dmaRdData = out Bits(128 bits)
    val dmaGrant  = out Bool()

    // RISC-V AXI Lite4 端口 (32-bit 数据, 32-bit 地址)
    val rvAxi = slave(AxiLite4(
      addressWidth = 32,
      dataWidth    = 32
    ))
  }

  // 共享存储
  val mem = Mem(Bits(128 bits), wordCount = wordCount)

  // ── DMA 端口逻辑 ──
  val dmaWordAddr = io.dmaAddr(addrWidth - 1 downto 4).resize(log2Up(wordCount))
  val dmaReqReg = RegNext(io.dmaReq, False)
  io.dmaGrant := dmaReqReg

  // 读: req 后 1 拍返回数据
  io.dmaRdData := mem.readSync(dmaWordAddr, io.dmaReq && !io.dmaWr)

  // 写: req && wr 同拍写入
  when(io.dmaReq && io.dmaWr) {
    mem.write(dmaWordAddr, io.dmaWrData)
  }

  // ── RISC-V AXI Lite4 端口逻辑 ──
  // 简化实现：同一时钟域，单拍应答
  // 地址对齐到 128-bit word，通过 byte offset 选择 32-bit lane

  val rvWordAddr = io.rvAxi.aw.payload.addr(addrWidth - 1 downto 4).resize(log2Up(wordCount))
  val rvRdWordAddr = io.rvAxi.ar.payload.addr(addrWidth - 1 downto 4).resize(log2Up(wordCount))
  val rvByteLane = io.rvAxi.ar.payload.addr(3 downto 2)  // 选择 128-bit 中的 32-bit

  // AXI 写通道 (AW + W → B)
  val awFired = RegInit(False)
  val wFired  = RegInit(False)

  io.rvAxi.aw.ready := !awFired
  io.rvAxi.w.ready  := !wFired

  when(io.rvAxi.aw.valid && io.rvAxi.aw.ready) { awFired := True }
  when(io.rvAxi.w.valid && io.rvAxi.w.ready)   { wFired := True }

  // 当 DMA 不占用时执行 AXI 写
  val rvWriteExecute = awFired && wFired && !io.dmaReq
  val awAddrLatch = RegNextWhen(io.rvAxi.aw.payload.addr, io.rvAxi.aw.fire)
  val wDataLatch  = RegNextWhen(io.rvAxi.w.payload.data, io.rvAxi.w.fire)
  val wStrbLatch  = RegNextWhen(io.rvAxi.w.payload.strb, io.rvAxi.w.fire)

  when(rvWriteExecute) {
    // 读-改-写 128-bit word
    val existing = mem.readSync(awAddrLatch(addrWidth - 1 downto 4).resize(log2Up(wordCount)))
    val laneIdx  = awAddrLatch(3 downto 2)
    val newWord  = Bits(128 bits)
    newWord := existing
    for (lane <- 0 until 4) {
      when(laneIdx === lane) {
        for (b <- 0 until 4) {
          when(wStrbLatch(b)) {
            newWord(lane * 32 + b * 8 + 7 downto lane * 32 + b * 8) :=
              wDataLatch(b * 8 + 7 downto b * 8)
          }
        }
      }
    }
    mem.write(awAddrLatch(addrWidth - 1 downto 4).resize(log2Up(wordCount)), newWord)
  }

  io.rvAxi.b.valid := rvWriteExecute
  io.rvAxi.b.payload.resp := 0  // OKAY
  when(io.rvAxi.b.fire) {
    awFired := False
    wFired  := False
  }

  // AXI 读通道 (AR → R)
  val arPending = RegInit(False)
  io.rvAxi.ar.ready := !arPending && !io.dmaReq
  when(io.rvAxi.ar.fire) { arPending := True }

  val rvRdRaw = mem.readSync(rvRdWordAddr, io.rvAxi.ar.fire)
  val rvByteLaneReg = RegNextWhen(rvByteLane, io.rvAxi.ar.fire)

  io.rvAxi.r.valid := arPending
  io.rvAxi.r.payload.resp := 0
  io.rvAxi.r.payload.data := rvRdRaw.subdivideIn(32 bits)(rvByteLaneReg)
  when(io.rvAxi.r.fire) { arPending := False }
}
```

- [ ] **Step 2: 验证编译**

```bash
cd /root/gaojian/working/pllu-chip/rtl
sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5
```

Expected: 编译成功（SimDram 暂未被例化，但包需要能编译过）。

- [ ] **Step 3: Commit**

```bash
git add rtl/src/main/scala/pllu/SimDram.scala
git commit -m "feat(rtl): 新增 SimDram 仿真 DRAM 模型 (DMA+AXI 双端口)"
```

---

### Task 3: PlluSimTop 接入 SimDram

**Files:**
- Modify: `rtl/src/main/scala/pllu/platform/PlluSimTop.scala`

**背景:** 现有 PlluSimTop 将 DMA DRAM 端口引出为 IO（cocotb 外部驱动），RISC-V DRAM 用 LiteDramBlackBox。fullSim 配置需要将两者都接入内部 SimDram。但现有 sim 配置的 IO 不能改（向后兼容）。

策略：根据 `cfg.numPllus >= 64` 条件化生成 IO 和内部连接。

- [ ] **Step 1: 修改 PlluSimTop，fullSim 使用 SimDram**

将现有 `PlluSimTop.scala` 修改如下：

```scala
package pllu.platform

import spinal.core._
import spinal.lib.bus.amba4.axilite._
import pllu.{PlluConfig, SimDram}
import pllu.soc._
import pllu.soc.AxiStubs

case class PlluSimTop(cfg: PlluConfig) extends Component {
  // fullSim 模式: DRAM 完全内化，不暴露外部 DRAM IO
  val useInternalDram = cfg.numPllus >= 64

  val io = new Bundle {
    // DRAM 外部接口 — 仅 sim/modelSim 配置暴露
    val dramReq    = if (!useInternalDram) out Bool() else null
    val dramWr     = if (!useInternalDram) out Bool() else null
    val dramAddr   = if (!useInternalDram) out UInt(32 bits) else null
    val dramWrData = if (!useInternalDram) out Bits(128 bits) else null
    val dramRdData = if (!useInternalDram) in  Bits(128 bits) else null
    val dramGrant  = if (!useInternalDram) in  Bool() else null
    // UART
    val uartTx = out Bool()
    val uartRx = in  Bool()
    // LED
    val led = out Bits(3 bits)
    // GPIO
    val gpioIn  = in  Bits(8 bits)
    val gpioOut = out Bits(8 bits)
  }

  val socCore = PlluSocCore(cfg)
  val inReset = ClockDomain.current.readResetWire

  socCore.io.clk_io   := ClockDomain.current.readClockWire
  socCore.io.rst_io_n := !ClockDomain.current.readResetWire

  if (useInternalDram) {
    // ── fullSim: SimDram 内部闭合 ──
    val simDram = SimDram(sizeBytes = 128L * 1024 * 1024)  // 128MB 起步，按需调整

    // DMA DRAM 端口
    simDram.io.dmaReq    := Mux(inReset, False, socCore.io.dram.req)
    simDram.io.dmaWr     := Mux(inReset, False, socCore.io.dram.wr)
    simDram.io.dmaAddr   := Mux(inReset, U(0, 32 bits), socCore.io.dram.addr)
    simDram.io.dmaWrData := Mux(inReset, B(0, 128 bits), socCore.io.dram.wrData)
    socCore.io.dram.rdData := simDram.io.dmaRdData
    socCore.io.dram.grant  := simDram.io.dmaGrant

    // RISC-V DRAM AXI
    simDram.io.rvAxi <> socCore.io.rvDramAxi

  } else {
    // ── sim/modelSim: 保留现有行为 ──
    // LiteDRAM BlackBox (RISC-V DRAM)
    val litedram = LiteDramBlackBox()
    litedram.io.axi_awvalid := socCore.io.rvDramAxi.aw.valid
    socCore.io.rvDramAxi.aw.ready := litedram.io.axi_awready
    litedram.io.axi_awaddr  := socCore.io.rvDramAxi.aw.payload.addr.asBits
    litedram.io.axi_wvalid  := socCore.io.rvDramAxi.w.valid
    socCore.io.rvDramAxi.w.ready := litedram.io.axi_wready
    litedram.io.axi_wdata   := socCore.io.rvDramAxi.w.payload.data
    litedram.io.axi_wstrb   := socCore.io.rvDramAxi.w.payload.strb
    socCore.io.rvDramAxi.b.valid        := litedram.io.axi_bvalid
    litedram.io.axi_bready              := socCore.io.rvDramAxi.b.ready
    socCore.io.rvDramAxi.b.payload.resp := 0
    litedram.io.axi_arvalid := socCore.io.rvDramAxi.ar.valid
    socCore.io.rvDramAxi.ar.ready := litedram.io.axi_arready
    litedram.io.axi_araddr  := socCore.io.rvDramAxi.ar.payload.addr.asBits
    socCore.io.rvDramAxi.r.valid        := litedram.io.axi_rvalid
    litedram.io.axi_rready              := socCore.io.rvDramAxi.r.ready
    socCore.io.rvDramAxi.r.payload.data := litedram.io.axi_rdata
    socCore.io.rvDramAxi.r.payload.resp := 0

    // DRAM 直通
    io.dramReq    := Mux(inReset, False, socCore.io.dram.req)
    io.dramWr     := Mux(inReset, False, socCore.io.dram.wr)
    io.dramAddr   := Mux(inReset, U(0, 32 bits), socCore.io.dram.addr)
    io.dramWrData := Mux(inReset, B(0, 128 bits), socCore.io.dram.wrData)
    socCore.io.dram.rdData := io.dramRdData
    socCore.io.dram.grant  := io.dramGrant
  }

  // UART 直通
  io.uartTx := Mux(inReset, True, socCore.io.uartTx)
  socCore.io.uartRx := io.uartRx

  // GPIO / LED 直通
  io.led := Mux(inReset, B(0, 3 bits), socCore.io.led)
  io.gpioOut := Mux(inReset, B(0, 8 bits), socCore.io.gpioOut)
  socCore.io.gpioIn := io.gpioIn

  // GbE stub
  AxiStubs.gbeAxiStub(socCore.io.gbe_axi)
  socCore.io.gbe_irq_rx := False
  socCore.io.gbe_irq_tx := False

  // SPI stub
  socCore.io.spi.miso := False
}
```

**注意**: SpinalHDL 的条件化 IO 用 `null` 和 `if` 可能不被支持。如果编译失败，改为用 `ifGen` 或分成两个 case class。实现时验证并调整。

- [ ] **Step 2: 验证编译**

```bash
cd /root/gaojian/working/pllu-chip/rtl
sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -20
```

Expected: 编译成功，现有 PlluSimTop (sim 配置) 和 PlluSimTopModelSim 行为不变。

如果 SpinalHDL 不支持条件化 IO `null`，改为使用 `ifGen`：
```scala
val dramReq = ifGen(!useInternalDram)(out Bool())
```

- [ ] **Step 3: Commit**

```bash
git add rtl/src/main/scala/pllu/platform/PlluSimTop.scala
git commit -m "feat(rtl): PlluSimTop 支持 fullSim 配置，内部 SimDram 闭合"
```

---

### Task 4: GenerateVerilog 新增 PlluFullSimTop

**Files:**
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala:74-80`

- [ ] **Step 1: 添加 PlluFullSimTop 生成行**

在 `PlluSimTopModelSim` 之后、`PlluFpgaTop` 之前插入：

```scala
  // PlluFullSimTop (fullSim配置, 64 PLLUs, 8×8 mesh, 内部 SimDram)
  outCfg.generate(PlluSimTop(PlluConfig.fullSim).setDefinitionName("PlluFullSimTop"))
```

- [ ] **Step 2: 生成 Verilog**

```bash
cd /root/gaojian/working/pllu-chip/rtl
sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -10
```

Expected: `gen/PlluFullSimTop.v` 生成成功。验证文件存在和大小：

```bash
ls -lh rtl/gen/PlluFullSimTop.v
wc -l rtl/gen/PlluFullSimTop.v
```

Expected: 文件 ~600K-800K 行。

- [ ] **Step 3: 验证现有生成物不受影响**

```bash
md5sum rtl/gen/PlluSimTop.v rtl/gen/PlluClusterModelSim.v
```

记录 hash，与修改前对比确认不变（现有 cocotb 测试不受影响）。

- [ ] **Step 4: Commit**

```bash
git add rtl/src/main/scala/pllu/GenerateVerilog.scala rtl/gen/PlluFullSimTop.v
git commit -m "feat(rtl): 生成 PlluFullSimTop (64-PLLU fullSim)"
```

---

### Task 5: Makefile 支持 PlluFullSimTop

**Files:**
- Modify: `test/cocotb_tests/Makefile`

- [ ] **Step 1: 添加 Verilator 优化参数和依赖**

在 `include` 行之前添加：

```makefile
# PlluFullSimTop: 64-PLLU fullSim 配置 (内部 SimDram, 不需要 LiteDRAM)
ifeq ($(TOPLEVEL),PlluFullSimTop)
ifeq ($(SIM),verilator)
EXTRA_ARGS += --threads 4 -O2 --unroll-count 256
EXTRA_ARGS += --public-flat-rw
COMPILE_ARGS += -j8
endif
endif

# PlluSimTopModelSim 也需要 LiteDRAM
ifeq ($(TOPLEVEL),PlluSimTopModelSim)
VERILOG_SOURCES += $(PWD)/../../external/litedram/build/litedram_core.v
endif
```

- [ ] **Step 2: Commit**

```bash
git add test/cocotb_tests/Makefile
git commit -m "build: Makefile 支持 PlluFullSimTop Verilator 优化参数"
```

---

## Chunk 2: Verilator 编译验证与 Smoke Test

### Task 6: Verilator 编译 PlluFullSimTop

**Files:** (无新文件，验证编译流程)

- [ ] **Step 1: 尝试 Verilator 编译**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl \
     SIM_BUILD=sim_build_fullsim 2>&1 | tee /tmp/verilator_fullsim_build.log | tail -30
```

这一步会因为 `test_model_rtl.py` 不存在而失败，但 Verilator 编译阶段应该能完成。如果编译本身就失败，需要先解决 RTL 编译问题。

Expected:
- Verilator C++ 生成成功
- 可能出现 warning（SpinalHDL 代码常见），但不应有 error
- 编译耗时 30-90 分钟

**如果 `--public-flat-rw` 导致编译失败或超时**，改用 fallback 方案（后门端口），在 Task 3 的 PlluSimTop 中为 `L1Sram`/`Sequencer`/`L2Sram`/`SimDram` 添加 `GenerationFlags.simulation` 条件端口。

- [ ] **Step 2: 记录编译时间和二进制大小**

```bash
ls -lh /root/gaojian/working/pllu-chip/test/cocotb_tests/sim_build_fullsim/
```

记录到 devlog。

---

### Task 7: Smoke Test — 基本信号访问

**Files:**
- Create: `test/cocotb_tests/test_model_rtl.py` (初始骨架)

- [ ] **Step 1: 创建最小测试骨架**

```python
"""PlluFullSimTop 64-PLLU 模型级 RTL 回归

目标:
  在 64-PLLU 全配置 RTL (PlluFullSimTop) 上跑通所有已验证模型，
  实现与 Python sim 的 hidden state + token 输出 + 多 token 自回归完全一致。

DUT: PlluFullSimTop — 完整 SoC（64 PLLU + L2 + DMA + SimDram + RISC-V + 外设）
DRAM: 内部 SimDram，cocotb 通过 Verilator 内部数组直接预加载权重。
"""
from __future__ import annotations

import sys
from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

NUM_PLLUS = 64


async def reset_dut(dut):
    """复位 PlluFullSimTop"""
    cocotb.start_soon(Clock(dut.clk, 2, unit="ns").start())
    dut.reset.value = 1
    dut.io_uartRx.value = 1
    dut.io_gpioIn.value = 0
    for _ in range(10):
        await RisingEdge(dut.clk)
    dut.reset.value = 0
    for _ in range(5):
        await RisingEdge(dut.clk)


@cocotb.test(timeout_time=120, timeout_unit="sec")
async def test_smoke_reset(dut):
    """Smoke: PlluFullSimTop 能正常复位"""
    await reset_dut(dut)
    # 复位后 LED 应为 0
    assert int(dut.io_led.value) == 0, "LED should be 0 after reset"
    cocotb.log.info("smoke reset PASS")


@cocotb.test(timeout_time=120, timeout_unit="sec")
async def test_smoke_signal_access(dut):
    """Smoke: 验证 Verilator 内部信号路径可达"""
    await reset_dut(dut)

    # 尝试访问 SimDram 内部存储
    # SpinalHDL 展平命名: socCore.simDram.mem → socCore_simDram_mem
    # 具体命名需要实际验证
    try:
        sim_dram_mem = dut.socCore_simDram_mem
        cocotb.log.info(f"SimDram mem accessible, type={type(sim_dram_mem)}")
    except AttributeError as e:
        cocotb.log.warning(f"SimDram mem not accessible via socCore_simDram_mem: {e}")
        # 尝试其他可能的命名
        for attr in dir(dut):
            if "simDram" in attr.lower() or "simdram" in attr.lower():
                cocotb.log.info(f"  found: {attr}")

    # 尝试访问 PLLU 0 的 L1
    try:
        # PlluCluster 内部: plluUnits_0.l1Sram.mem
        # 通过 SocCore: socCore_plluCluster_plluUnits_0_...
        for attr in dir(dut):
            if "plluUnits_0" in attr and "l1" in attr.lower() and "mem" in attr.lower():
                cocotb.log.info(f"  L1 mem candidate: {attr}")
                break
    except Exception as e:
        cocotb.log.warning(f"L1 mem exploration failed: {e}")

    cocotb.log.info("signal access exploration DONE")
```

- [ ] **Step 2: 运行 smoke test**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl \
     TESTCASE=test_smoke_reset SIM_BUILD=sim_build_fullsim 2>&1 | tail -20
```

Expected: `test_smoke_reset` PASS。如果失败，根据错误调整信号名。

- [ ] **Step 3: 运行信号探索测试**

```bash
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl \
     TESTCASE=test_smoke_signal_access SIM_BUILD=sim_build_fullsim 2>&1 | tail -40
```

记录发现的信号路径，更新后续代码中的信号名。

- [ ] **Step 4: Commit**

```bash
git add test/cocotb_tests/test_model_rtl.py
git commit -m "test(rtl): PlluFullSimTop smoke test 骨架"
```

---

### Task 8: 确认信号路径并实现直接内存访问

**Files:**
- Modify: `test/cocotb_tests/test_model_rtl.py`

基于 Task 7 的信号探索结果，实现直接内存读写工具函数。

- [ ] **Step 1: 实现内存访问工具函数**

根据 Task 7 发现的实际信号路径，编写：

```python
# ── 信号路径常量（根据 Task 7 探索结果填写）──
# 这些路径在 Step 2 验证后固定下来
SIMDRAM_MEM_PATH = "socCore_simDram_mem"  # 待确认
L1_MEM_PATH_FMT = "socCore_plluCluster_plluUnits_{}_l1Sram_mem"  # 待确认
IRAM_MEM_PATH_FMT = "socCore_plluCluster_plluUnits_{}_sequencer_iram"  # 待确认
L2_MEM_PATH_FMT = "socCore_l2Sram_mem"  # 待确认


def _get_mem(dut, path: str):
    """通过展平路径获取 Verilator 内部 Mem 数组"""
    obj = dut
    for part in path.split("."):
        obj = getattr(obj, part)
    return obj


def write_mem_block(dut, mem_path: str, word_offset: int, data: bytes):
    """直接写入 Verilator 内部存储，零仿真时钟"""
    mem = _get_mem(dut, mem_path)
    for i in range(0, len(data), 16):
        chunk = data[i:i + 16].ljust(16, b"\x00")
        mem[word_offset + i // 16].value = int.from_bytes(chunk, "little")


def read_mem_block(dut, mem_path: str, word_offset: int, size: int) -> bytes:
    """直接读取 Verilator 内部存储"""
    mem = _get_mem(dut, mem_path)
    raw = bytearray()
    for w in range(word_offset, word_offset + (size + 15) // 16):
        raw.extend(int(mem[w].value).to_bytes(16, "little"))
    return bytes(raw[:size])
```

- [ ] **Step 2: 编写验证测试**

```python
@cocotb.test(timeout_time=120, timeout_unit="sec")
async def test_smoke_mem_readwrite(dut):
    """Smoke: 直接写入/读回 SimDram 和 L1 内存"""
    await reset_dut(dut)

    # 写入 SimDram 一个 128-bit word
    test_data = b"\xDE\xAD\xBE\xEF" + b"\x00" * 12
    write_mem_block(dut, SIMDRAM_MEM_PATH, 0, test_data)
    readback = read_mem_block(dut, SIMDRAM_MEM_PATH, 0, 16)
    assert readback == test_data, f"SimDram readback mismatch: {readback.hex()}"

    # 写入 PLLU 0 L1
    write_mem_block(dut, L1_MEM_PATH_FMT.format(0), 0, test_data)
    readback = read_mem_block(dut, L1_MEM_PATH_FMT.format(0), 0, 16)
    assert readback == test_data, f"L1 readback mismatch: {readback.hex()}"

    cocotb.log.info("mem readwrite smoke PASS")
```

- [ ] **Step 3: 运行验证**

```bash
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl \
     TESTCASE=test_smoke_mem_readwrite SIM_BUILD=sim_build_fullsim 2>&1 | tail -20
```

Expected: PASS。如果信号路径不对，根据错误修正常量。

- [ ] **Step 4: Commit**

```bash
git add test/cocotb_tests/test_model_rtl.py
git commit -m "test(rtl): 直接内存访问工具函数 + smoke 验证"
```

---

## Chunk 3: RTL Fixture 生成

### Task 9: prepare_rtl_fixture.py

**Files:**
- Create: `scripts/prepare_rtl_fixture.py`

**背景:** 复用 `run_inference.py` 的 `setup_tile`/`prepare_pllu_l1`，从 Python sim Tile 对象导出 RTL 初始化数据 + 参考结果。

- [ ] **Step 1: 创建 prepare_rtl_fixture.py**

```python
"""为 PlluFullSimTop RTL 仿真生成初始化数据和 Python sim 参考结果。

用法（需在 compiler/.venv311 环境下）:
    python scripts/prepare_rtl_fixture.py --model-id Qwen/Qwen2.5-0.5B \\
        --prompt "1+1=" --max-tokens 3 --output-dir /tmp/rtl_fixture

输出文件:
    dram.bin          - DRAM 初始映像（权重）
    l2.bin            - L2 初始映像（RoPE 表等）
    l1_{0..63}.bin    - 各 PLLU L1 初始映像
    iram.bin          - 微程序（所有 PLLU 共享）
    regs_{0..63}.npy  - 各 PLLU 寄存器初始值
    dma_bases_{0..63}.npy - 各 PLLU DMA 基址
    meta.json         - 模型元数据 + Python sim 参考 tokens
    ref_hidden_{pos}.npy - 每个 position 的参考 hidden state
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "compiler" / "python"))


def prepare_fixture(model_id: str, output_dir: Path, prompt: str,
                    max_tokens: int, chat: bool = False) -> dict:
    """编译模型 + 运行 Python sim + 导出 RTL 初始化文件。"""
    from scripts.compile_model import compile_hf
    from scripts.run_inference import (
        load_compiled_model, setup_tile, prepare_pllu_l1,
        run_single_token,
    )

    output_dir.mkdir(parents=True, exist_ok=True)
    compiled_dir = output_dir / "compiled"
    compiled_dir.mkdir(parents=True, exist_ok=True)

    # 1. 编译
    compile_hf(model_id, compiled_dir, verify_target="sim")
    model = load_compiled_model(compiled_dir)
    meta = model["meta"]
    num_pllus = meta.get("num_pllus", 64)

    # 2. Tokenize
    from transformers import AutoTokenizer
    tokenizer = AutoTokenizer.from_pretrained(model_id)
    if chat and hasattr(tokenizer, "apply_chat_template"):
        messages = [
            {"role": "system", "content": "You are a helpful assistant."},
            {"role": "user", "content": prompt},
        ]
        token_ids = tokenizer.apply_chat_template(
            messages, add_generation_prompt=True, tokenize=True)
    else:
        token_ids = tokenizer.encode(prompt)

    # 3. 逐 token 运行 Python sim，记录参考结果
    tile = setup_tile(model)
    ref_tokens = []
    all_hidden_refs = []

    for pos_idx in range(len(token_ids) + max_tokens - 1):
        if pos_idx < len(token_ids):
            tok = token_ids[pos_idx]
        else:
            tok = ref_tokens[-1]

        embedding = model["embed"][tok].astype(np.float16)
        hidden, cycles, elapsed = run_single_token(
            tile, model, embedding, pos_idx)
        all_hidden_refs.append(hidden.astype(np.float16))

        # LM Head
        logits = hidden.astype(np.float32) @ model["lm_head"].T.astype(np.float32)
        next_token = int(np.argmax(logits))

        if pos_idx >= len(token_ids) - 1:
            ref_tokens.append(next_token)

    # 4. 导出初始化文件（第一个 token 的状态）
    init_tile = setup_tile(model)
    first_tok = token_ids[0]
    first_embed = model["embed"][first_tok].astype(np.float16)
    prepare_pllu_l1(init_tile, model, first_embed, 0)

    # DRAM
    (output_dir / "dram.bin").write_bytes(init_tile.dram.tobytes())
    # L2
    (output_dir / "l2.bin").write_bytes(init_tile.l2.data.tobytes())
    # IRAM (共享)
    iram = np.array(init_tile.pllus[0].sequencer.iram, dtype=np.uint32)
    (output_dir / "iram.bin").write_bytes(iram.tobytes())

    # per-PLLU
    for i, pllu in enumerate(init_tile.pllus):
        (output_dir / f"l1_{i}.bin").write_bytes(pllu.l1.data.tobytes())
        np.save(
            output_dir / f"regs_{i}.npy",
            np.array([int(v) & 0xFFFF for v in pllu.sequencer.regs], dtype=np.uint16))
        np.save(
            output_dir / f"dma_bases_{i}.npy",
            np.array(pllu.dma.base_regs, dtype=np.uint32))

    # 参考 hidden states
    for pos, h in enumerate(all_hidden_refs):
        np.save(output_dir / f"ref_hidden_{pos}.npy", h)

    # Meta
    fixture_meta = {
        "model_id": model_id,
        "num_pllus": num_pllus,
        "hidden_dim": int(meta["hidden_dim"]),
        "num_layers": int(meta["num_layers"]),
        "prompt": prompt,
        "token_ids": token_ids,
        "max_tokens": max_tokens,
        "ref_tokens": ref_tokens,
        "chat": chat,
    }
    (output_dir / "meta.json").write_text(json.dumps(fixture_meta, indent=2))

    return fixture_meta


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--model-id", required=True)
    parser.add_argument("--prompt", required=True)
    parser.add_argument("--max-tokens", type=int, default=3)
    parser.add_argument("--output-dir", type=Path, required=True)
    parser.add_argument("--chat", action="store_true")
    args = parser.parse_args()
    prepare_fixture(args.model_id, args.output_dir, args.prompt,
                    args.max_tokens, args.chat)
```

**注意:** 这是初始版本。实现时需要根据 `run_inference.py` 的实际 API（`setup_tile` 返回类型、`dram` 属性名等）调整细节。核心逻辑：复用现有函数，不重写。

- [ ] **Step 2: 用 tiny 模型验证 fixture 生成**

```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python scripts/prepare_rtl_fixture.py \
    --model-id tiny --prompt "test" --max-tokens 1 \
    --output-dir /tmp/rtl_fixture_tiny 2>&1 | tail -10
ls -la /tmp/rtl_fixture_tiny/
```

Expected: 所有文件生成成功。

如果 `--model-id tiny` 不被 `compile_hf` 支持（tiny 用 `compile_tiny`），需要在 `prepare_rtl_fixture.py` 中添加 tiny 分支。

- [ ] **Step 3: Commit**

```bash
git add scripts/prepare_rtl_fixture.py
git commit -m "feat: prepare_rtl_fixture 导出 RTL 初始化数据"
```

---

## Chunk 4: 第一个模型 RTL 验证

### Task 10: test_model_rtl.py 完整框架

**Files:**
- Modify: `test/cocotb_tests/test_model_rtl.py`

在 smoke test 基础上，添加完整的模型加载 → 预加载 → 执行 → 验证流程。先用最小的 Pythia-70m（6层）验证。

- [ ] **Step 1: 添加 fixture 加载和预加载逻辑**

在 `test_model_rtl.py` 中添加：

```python
import json
import os
import subprocess
import tempfile
import numpy as np

VENV_PYTHON = ROOT / "compiler" / ".venv311" / "bin" / "python"

# ── GlobalCtrl MMIO 地址 ──
# 参考 PlluSocCore / GlobalCtrl 中的地址映射
GLOBALCTRL_BASE = 0x8000_0000
GLOBALCTRL_PLLU_START = GLOBALCTRL_BASE + 0x04
GLOBALCTRL_PLLU_STOP  = GLOBALCTRL_BASE + 0x08

# ── Debug Bridge MMIO ──
DEBUG_BRIDGE_BASE = 0x8001_0000
DBG_REG_BASE = 0x10
DBG_IRAM_ADDR = 0x80
DBG_IRAM_DATA = 0x84


def generate_fixture(model_id: str, prompt: str, max_tokens: int,
                     output_dir: Path, chat: bool = False):
    """在 venv 子进程中生成 RTL fixture"""
    cmd = [
        str(VENV_PYTHON), str(ROOT / "scripts" / "prepare_rtl_fixture.py"),
        "--model-id", model_id,
        "--prompt", prompt,
        "--max-tokens", str(max_tokens),
        "--output-dir", str(output_dir),
    ]
    if chat:
        cmd.append("--chat")
    env = os.environ.copy()
    env.pop("PYTHONPATH", None)
    subprocess.run(cmd, check=True, cwd=str(ROOT), env=env)


def load_fixture(fixture_dir: Path) -> dict:
    """加载已生成的 fixture 文件"""
    meta = json.loads((fixture_dir / "meta.json").read_text())
    num_pllus = meta["num_pllus"]
    return {
        "meta": meta,
        "dram": (fixture_dir / "dram.bin").read_bytes(),
        "l2": (fixture_dir / "l2.bin").read_bytes(),
        "iram": np.fromfile(fixture_dir / "iram.bin", dtype=np.uint32).tolist(),
        "l1_images": [
            (fixture_dir / f"l1_{i}.bin").read_bytes()
            for i in range(num_pllus)
        ],
        "regs": [
            np.load(fixture_dir / f"regs_{i}.npy").tolist()
            for i in range(num_pllus)
        ],
        "dma_bases": [
            np.load(fixture_dir / f"dma_bases_{i}.npy").tolist()
            for i in range(num_pllus)
        ],
        "ref_tokens": meta["ref_tokens"],
    }


async def preload_all(dut, fixture: dict):
    """零时钟预加载所有内存"""
    # DRAM
    write_mem_block(dut, SIMDRAM_MEM_PATH, 0, fixture["dram"])
    # L2
    write_mem_block(dut, L2_MEM_PATH, 0, fixture["l2"])
    # IRAM + L1 per PLLU
    for i in range(fixture["meta"]["num_pllus"]):
        # IRAM
        iram_path = IRAM_MEM_PATH_FMT.format(i)
        for idx, word in enumerate(fixture["iram"]):
            _get_mem(dut, iram_path)[idx].value = int(word)
        # L1
        write_mem_block(dut, L1_MEM_PATH_FMT.format(i), 0, fixture["l1_images"][i])


async def configure_regs_via_debug(dut, fixture: dict):
    """通过 debug bridge 设置寄存器和 DMA 基址"""
    # 实现取决于 PlluFullSimTop 的 debug bridge 信号名
    # 需要与 PlluSocCore 的 debugBridge MMIO 接口对接
    # 这部分在实现时根据实际信号名调整
    pass


async def start_pllus(dut):
    """通过 GlobalCtrl 启动所有 PLLU"""
    # 需要通过 RISC-V AXI 接口或直接信号访问
    # 实现时根据实际信号名调整
    pass


async def wait_all_halted(dut, max_cycles: int = 2_000_000):
    """等待所有 64 个 PLLU HALT"""
    for cycle in range(max_cycles):
        await RisingEdge(dut.clk)
        # 检查 GlobalCtrl 的 plluHalted 信号
        # 实现时根据实际信号名调整
        # 如 dut.socCore_globalCtrl_plluHaltedAll 或类似
        halted = True  # placeholder
        if halted:
            cocotb.log.info(f"All PLLUs halted after {cycle + 1} cycles")
            return cycle + 1
    raise TimeoutError(f"PLLUs did not halt within {max_cycles} cycles")


async def read_hidden_state(dut, num_pllus: int, local_dim: int) -> np.ndarray:
    """从各 PLLU L1 读回 hidden state 并拼接"""
    hidden = np.zeros(num_pllus * local_dim, dtype=np.float16)
    for i in range(num_pllus):
        data = read_mem_block(dut, L1_MEM_PATH_FMT.format(i), 0, local_dim * 2)
        hidden[i * local_dim:(i + 1) * local_dim] = np.frombuffer(data, dtype=np.float16)
    return hidden
```

- [ ] **Step 2: 添加 Pythia-70m 单 token 测试**

```python
@cocotb.test(timeout_time=3600, timeout_unit="sec")
async def test_pythia_70m_single_token(dut):
    """Pythia-70m: 单 token RTL vs Python sim 对齐"""
    await reset_dut(dut)

    with tempfile.TemporaryDirectory() as tmp:
        fixture_dir = Path(tmp) / "fixture"
        generate_fixture(
            "EleutherAI/pythia-70m",
            prompt="The capital of France is",
            max_tokens=1,
            output_dir=fixture_dir)
        fixture = load_fixture(fixture_dir)

    await preload_all(dut, fixture)
    await configure_regs_via_debug(dut, fixture)
    await start_pllus(dut)
    cycles = await wait_all_halted(dut)

    meta = fixture["meta"]
    local_dim = meta["hidden_dim"] // meta["num_pllus"]
    hidden = await read_hidden_state(dut, meta["num_pllus"], local_dim)

    ref_hidden = np.load(fixture_dir / "ref_hidden_0.npy")
    np.testing.assert_array_equal(
        hidden, ref_hidden,
        err_msg="RTL hidden state != Python sim reference")

    cocotb.log.info(f"Pythia-70m single token PASS ({cycles} cycles)")
```

- [ ] **Step 3: 运行测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl \
     TESTCASE=test_pythia_70m_single_token SIM_BUILD=sim_build_fullsim 2>&1 | tail -30
```

Expected: PASS。如果失败，逐步调试（信号路径、预加载逻辑、启动/HALT 检测）。

- [ ] **Step 4: Commit**

```bash
git add test/cocotb_tests/test_model_rtl.py
git commit -m "test(rtl): Pythia-70m 单 token RTL 对齐验证"
```

---

### Task 11: 多 token 自回归验证

**Files:**
- Modify: `test/cocotb_tests/test_model_rtl.py`

- [ ] **Step 1: 添加多 token 自回归驱动函数**

```python
async def run_multi_token_rtl(dut, fixture_dir: Path, fixture: dict) -> list[int]:
    """完整自回归循环: 逐 token RTL 前向 → LM Head → 下一 token"""
    meta = fixture["meta"]
    num_pllus = meta["num_pllus"]
    local_dim = meta["hidden_dim"] // num_pllus

    # 加载 LM Head 权重和 embedding 表
    lm_head = np.load(fixture_dir / "compiled" / "lm_head.npy").astype(np.float32)
    embed = np.load(fixture_dir / "compiled" / "embed.npy")

    generated = []
    token_ids = meta["token_ids"]

    for pos_idx in range(len(token_ids) + meta["max_tokens"] - 1):
        if pos_idx < len(token_ids):
            tok = token_ids[pos_idx]
        else:
            tok = generated[-1]

        if pos_idx == 0:
            # 首 token: 全量预加载 (已在 preload_all 中完成)
            pass
        else:
            # 后续 token: 增量更新 embedding + position + PC 重置
            embedding = embed[tok].astype(np.float16)
            await update_for_next_token(dut, fixture, embedding, pos_idx)

        await start_pllus(dut)
        cycles = await wait_all_halted(dut)
        hidden = await read_hidden_state(dut, num_pllus, local_dim)

        # LM Head (cocotb 侧, 模拟 RISC-V)
        logits = hidden.astype(np.float32) @ lm_head.T
        next_token = int(np.argmax(logits))

        if pos_idx >= len(token_ids) - 1:
            generated.append(next_token)
            cocotb.log.info(f"pos={pos_idx}: token={next_token} ({cycles} cycles)")

    return generated


async def update_for_next_token(dut, fixture: dict, embedding: np.ndarray, position: int):
    """更新 L1 embedding 分片 + position 寄存器 + PC 重置"""
    meta = fixture["meta"]
    num_pllus = meta["num_pllus"]
    local_dim = meta["hidden_dim"] // num_pllus

    for i in range(num_pllus):
        shard = embedding[i * local_dim:(i + 1) * local_dim]
        shard_bytes = shard.astype(np.float16).tobytes()
        # 写入 L1 offset 0 (input buffer)
        write_mem_block(dut, L1_MEM_PATH_FMT.format(i), 0, shard_bytes)

        # 更新 R2 (position) — 直接写寄存器存储
        # 信号路径待确认
        # _get_mem(dut, REG_PATH_FMT.format(i))[2].value = position

        # PC 重置
        # _get_mem(dut, PC_PATH_FMT.format(i)).value = 0
        # halted 重置
        # _get_mem(dut, HALTED_PATH_FMT.format(i)).value = 0
```

- [ ] **Step 2: 添加 Pythia-70m 多 token 测试**

```python
@cocotb.test(timeout_time=3600, timeout_unit="sec")
async def test_pythia_70m_multi_token(dut):
    """Pythia-70m: 多 token 自回归 RTL vs Python sim"""
    await reset_dut(dut)

    with tempfile.TemporaryDirectory() as tmp:
        fixture_dir = Path(tmp) / "fixture"
        generate_fixture(
            "EleutherAI/pythia-70m",
            prompt="The capital of France is",
            max_tokens=3,
            output_dir=fixture_dir)
        fixture = load_fixture(fixture_dir)

        await preload_all(dut, fixture)
        await configure_regs_via_debug(dut, fixture)

        rtl_tokens = await run_multi_token_rtl(dut, fixture_dir, fixture)

    ref_tokens = fixture["ref_tokens"]
    assert rtl_tokens == ref_tokens, (
        f"Token mismatch: RTL={rtl_tokens}, ref={ref_tokens}")
    cocotb.log.info(f"Pythia-70m multi-token PASS: {rtl_tokens}")
```

- [ ] **Step 3: 运行测试**

```bash
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl \
     TESTCASE=test_pythia_70m_multi_token SIM_BUILD=sim_build_fullsim
```

- [ ] **Step 4: Commit**

```bash
git add test/cocotb_tests/test_model_rtl.py
git commit -m "test(rtl): Pythia-70m 多 token 自回归 RTL 验证"
```

---

## Chunk 5: 全模型矩阵

### Task 12: 剩余 5 个模型测试用例

**Files:**
- Modify: `test/cocotb_tests/test_model_rtl.py`

- [ ] **Step 1: 添加通用模型测试函数**

```python
async def _run_model_rtl_test(dut, model_id: str, prompt: str,
                               max_tokens: int, chat: bool = False,
                               min_match_ratio: float = 1.0):
    """通用模型 RTL 测试: 编译 → fixture → RTL 自回归 → 验证"""
    await reset_dut(dut)

    with tempfile.TemporaryDirectory() as tmp:
        fixture_dir = Path(tmp) / "fixture"
        generate_fixture(model_id, prompt, max_tokens, fixture_dir, chat=chat)
        fixture = load_fixture(fixture_dir)

        await preload_all(dut, fixture)
        await configure_regs_via_debug(dut, fixture)
        rtl_tokens = await run_multi_token_rtl(dut, fixture_dir, fixture)

    ref_tokens = fixture["ref_tokens"]
    total = max(len(ref_tokens), len(rtl_tokens))
    match_count = sum(1 for i in range(min(len(ref_tokens), len(rtl_tokens)))
                      if ref_tokens[i] == rtl_tokens[i])
    match_ratio = match_count / total if total else 0

    cocotb.log.info(f"{model_id}: RTL={rtl_tokens}, ref={ref_tokens}, "
                    f"match={match_count}/{total} ({match_ratio:.0%})")

    assert match_ratio >= min_match_ratio, (
        f"{model_id} match ratio {match_ratio:.0%} < {min_match_ratio:.0%}")
```

- [ ] **Step 2: 添加各模型测试用例**

```python
@cocotb.test(timeout_time=3600, timeout_unit="sec")
async def test_qwen25_05b_rtl(dut):
    await _run_model_rtl_test(dut, "Qwen/Qwen2.5-0.5B", "1+1=", 3)

@cocotb.test(timeout_time=3600, timeout_unit="sec")
async def test_qwen25_05b_instruct_rtl(dut):
    await _run_model_rtl_test(dut, "Qwen/Qwen2.5-0.5B-Instruct", "1+1=", 3)

@cocotb.test(timeout_time=3600, timeout_unit="sec")
async def test_smollm2_135m_rtl(dut):
    await _run_model_rtl_test(
        dut, "HuggingFaceTB/SmolLM2-135M-Instruct",
        "The capital of France is", 3)

@cocotb.test(timeout_time=3600, timeout_unit="sec")
async def test_smollm2_360m_rtl(dut):
    await _run_model_rtl_test(
        dut, "HuggingFaceTB/SmolLM2-360M-Instruct",
        "Hello, my name is", 3)

@cocotb.test(timeout_time=3600, timeout_unit="sec")
async def test_tinyllama_1b_rtl(dut):
    await _run_model_rtl_test(
        dut, "TinyLlama/TinyLlama-1.1B-Chat-v1.0",
        "What is the meaning of life?", 3,
        chat=True, min_match_ratio=0.5)
```

- [ ] **Step 3: 逐模型验证**

从最小的模型开始，逐个验证：

```bash
# 1. SmolLM2-135M (576 hidden, 30层)
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl \
     TESTCASE=test_smollm2_135m_rtl SIM_BUILD=sim_build_fullsim

# 2. Qwen2.5-0.5B (896 hidden, 24层)
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl \
     TESTCASE=test_qwen25_05b_rtl SIM_BUILD=sim_build_fullsim

# 3. 其余模型...
```

- [ ] **Step 4: 全矩阵一次性跑**

```bash
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl \
     SIM_BUILD=sim_build_fullsim 2>&1 | tee /tmp/fullsim_all.log
```

- [ ] **Step 5: Commit**

```bash
git add test/cocotb_tests/test_model_rtl.py
git commit -m "test(rtl): 全模型矩阵 64-PLLU RTL 回归 (6 models × 3 tokens)"
```

---

### Task 13: 验证现有测试不受影响

**Files:** (无修改，纯验证)

- [ ] **Step 1: 运行现有 4-PLLU 测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
make SIM=verilator TOPLEVEL=PlluClusterModelSim MODULE=test_pllu_cluster_model
```

Expected: 全部 PASS，与修改前行为一致。

- [ ] **Step 2: 运行现有 cocotb 全量测试**

```bash
python /root/gaojian/working/pllu-chip/scripts/run_cocotb_all.py 2>&1 | tail -20
```

Expected: Verilator 81/81, Icarus 81/81。

- [ ] **Step 3: 运行 Python sim + 编译器测试**

```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -m pytest sim/test/ compiler/tests/pytest/ -x -q 2>&1 | tail -10
```

Expected: 全部通过。

---

### Task 14: 更新 PROGRESS.md

**Files:**
- Modify: `PROGRESS.md`

- [ ] **Step 1: 更新进度**

添加新的 Step 记录，记录 64-PLLU RTL 验证的结果。

- [ ] **Step 2: Commit**

```bash
git add PROGRESS.md
git commit -m "docs: 64-PLLU 全 RTL 模型回归完成"
```

---

## 实现注意事项

### 信号路径（关键不确定性）

SpinalHDL 展平命名规则是 `parent_child_field`，但具体信号名需要在 Task 7-8 中实际验证。以下路径是**推测**，实现时必须根据实际生成的 Verilog 确认：

- SimDram 内存: `socCore_simDram_mem` → 实际可能是 `socCore_simDram_mem_...`
- L1 内存: `socCore_plluCluster_plluUnits_0_l1Sram_mem` → 需确认 l1Sram 实例名后缀
- IRAM: `socCore_plluCluster_plluUnits_0_sequencer_iram` → 需确认
- 寄存器: `socCore_plluCluster_plluUnits_0_sequencer_regFile_regs_0` → 需确认
- HALT 状态: `socCore_plluCluster_plluUnits_0_sequencer_halted` → 需确认

**策略**: Task 7 的 `test_smoke_signal_access` 通过 `dir(dut)` 枚举所有信号，找到实际路径后回填到常量中。

### SpinalHDL 条件化 IO

Task 3 中 `if (!useInternalDram) out Bool() else null` 可能不被 SpinalHDL 支持。替代方案：

1. 使用 `ifGen`: `val dramReq = ifGen(!useInternalDram)(out Bool())`
2. 始终暴露 IO 但 fullSim 时内部连接 SimDram，不连接外部（IO 信号悬空但仍存在）
3. 拆分为两个 case class: `PlluSimTop` 和 `PlluFullSimTop`

实现时优先尝试方案 1，失败则用方案 2（最保守）。

### SimDram 容量

初始版本用 128MB（`sizeBytes = 128L * 1024 * 1024`）。如果 TinyLlama-1.1B 权重超出，需要增大。`compile_hf` 输出的 `weights.bin` 大小决定实际需要。可在 `prepare_rtl_fixture.py` 中动态计算。
