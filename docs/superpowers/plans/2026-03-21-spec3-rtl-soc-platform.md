# Spec 3: RTL SoC+平台层修复 Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 修复 SoC 集成层 11 个问题（DMA_STATUS位布局 + L2 AXI适配 + FPGA配置 + DECERR + AsyncFifo双时钟 + CDC约束 + L2 32-bank + 2D DMA + PlluFpgaTop/AsicTop）

**Architecture:** 从简单的寄存器修复开始，逐步到架构级变更（L2 bank / AsyncFifo），最后实现 PlluFpgaTop 平台层。每步生成 Verilog 确认编译。

**Tech Stack:** SpinalHDL (Scala/sbt), Verilog, cocotb, SymbiYosys

**Spec:** `docs/superpowers/specs/2026-03-21-full-repo-review-fixes-design.md` (Spec 3 部分)

---

## Chunk 1: 快速修复 (S1, S3, S4)

### Task 1: S1 — DMA_STATUS 位布局修正

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/PlluSocCore.scala:327`

- [ ] **Step 1: 修复位布局**

找到 DMA_STATUS 寄存器读取（约第 327 行），修改位拼接：

```scala
// 原: rData := dmaController.io.queueCnt.asBits.resize(16) ## B(0, 15 bits) ## dmaController.io.busy.asBits
// 改为: bit[16]=busy, bit[15:0]=pending_count
rData := B(0, 15 bits) ## dmaController.io.busy.asBits ## dmaController.io.queueCnt.asBits.resize(16)
```

- [ ] **Step 2: 生成 Verilog 确认编译**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"
```

- [ ] **Step 3: 提交**

```bash
git add rtl/src/main/scala/pllu/soc/PlluSocCore.scala
git commit -m "fix(rtl): DMA_STATUS register bit layout — bit[16]=busy, bit[15:0]=pending"
```

### Task 2: S3 — FPGA IRAM 深度配置

**Files:**
- Modify: `rtl/src/main/scala/pllu/Config.scala:36`

- [ ] **Step 1: 设置 FPGA iramDepth = 128**

在 `PlluConfig.fpga` 定义中显式设置：

```scala
def fpga = PlluConfig(
  // ... 现有参数
  iramDepth = 128,  // 新增：FPGA 验证版 IRAM 深度
  // ...
)
```

- [ ] **Step 2: 生成 Verilog + 提交**

```bash
git add rtl/src/main/scala/pllu/Config.scala
git commit -m "fix(rtl): FPGA config explicitly sets iramDepth=128 per spec"
```

### Task 3: S4 — AxiInterconnect DECERR

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/AxiLiteCrossbar.scala` 或 `AxiInterconnect.scala`

- [ ] **Step 1: 添加 default slave 逻辑**

在地址解码无匹配时（`sel === numSlaves`），内置 default slave 自动回复 DECERR：

```scala
// 当无从机匹配时
val defaultSlave = new Area {
  // AW/W 通道：接受请求，丢弃数据
  // B 通道：返回 BRESP = DECERR (2'b11)
  // AR 通道：接受请求
  // R 通道：返回 RRESP = DECERR, RDATA = 0xDEADBEEF
}
```

- [ ] **Step 2: 生成 Verilog + cocotb 测试**

新增测试：访问无效地址，验证 RESP=DECERR。

- [ ] **Step 3: 提交**

```bash
git add rtl/src/main/scala/pllu/soc/AxiLiteCrossbar.scala test/cocotb_tests/test_axi_interconnect.py
git commit -m "feat(rtl): AxiLiteCrossbar returns DECERR for unmapped addresses"
```

---

## Chunk 2: L2 AXI 适配器 + CDC (S2, S5, S6)

### Task 4: S2 — L2 AXI 适配器 128-bit 完整访问

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/PlluSocCore.scala:104-212`
- Modify: `rtl/src/main/scala/pllu/L2Sram.scala` (新增 wrMask)

- [ ] **Step 1: L2Sram 新增 wrMask 端口**

```scala
val wrMask = in Bits(16 bits)  // 每 bit 控制 1 byte
```

写逻辑改为字节级写使能：
```scala
for (i <- 0 until 16) {
  when(wrMask(i)) {
    mem.write(addr, wrData, enable = True)  // 需要 SpinalHDL 的 writeByteMask 或手动实现
  }
}
```

- [ ] **Step 2: PlluSocCore L2 AXI 适配器修改**

添加 `wordSel = rvAddr(3 downto 2)` MUX：
- 读路径：128-bit → 根据 wordSel 选择 32-bit
- 写路径：32-bit → 根据 wordSel 移位到 128-bit 对应位置 + wrMask

参考 spec 中的代码片段实现。

- [ ] **Step 3: 新增 cocotb 测试**

测试 RISC-V 对 L2 的 4 个 32-bit 片段分别读写。

- [ ] **Step 4: 生成 Verilog + 提交**

```bash
git add rtl/src/main/scala/pllu/L2Sram.scala rtl/src/main/scala/pllu/soc/PlluSocCore.scala
git commit -m "feat(rtl): L2 AXI adapter supports full 128-bit access via addr[3:2] selection"
```

### Task 5: S5 — AsyncFifo 双时钟域

**Files:**
- Modify: `rtl/src/main/scala/pllu/cdc/AsyncFifo.scala`

- [ ] **Step 1: 重构为真正双时钟域**

- 参数化 `pushCd: ClockDomain` 和 `popCd: ClockDomain`
- 写域：二进制指针 → Gray 码 → 2FF 同步到读域
- 读域：二进制指针 → Gray 码 → 2FF 同步到写域
- 满/空判断基于同步后的 Gray 码指针
- 双端口 Mem（写在 pushCd，读在 popCd）
- 所有跨域信号添加 `crossClockDomain` tag

- [ ] **Step 2: 当 pushCd === popCd 时退化为同步 FIFO**

条件编译：单时钟域时使用简化逻辑（RegNext 而非 2FF sync）。

- [ ] **Step 3: 生成 Verilog + 形式验证**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"
cd /root/gaojian/working/pllu-chip/test/formal && sby -f async_fifo.sby
```

- [ ] **Step 4: 提交**

```bash
git add rtl/src/main/scala/pllu/cdc/AsyncFifo.scala
git commit -m "feat(rtl): AsyncFifo true dual-clock domain with Gray code pointers"
```

### Task 6: S6 — CDC 约束标注 + SDC 工具

**Files:**
- Modify: `rtl/src/main/scala/pllu/cdc/HandshakeSync.scala`
- Modify: `rtl/src/main/scala/pllu/soc/AxiCdcBridge.scala`
- Create: `rtl/src/main/scala/pllu/SdcConstraints.scala`

- [ ] **Step 1: 标注完整性检查**

HandshakeSync: 确保 `srcHold → dstDataReg` 路径有 `crossClockDomain` tag。
AxiCdcBridge: 检查 AW/W/B/AR/R 所有 5 个通道。

- [ ] **Step 2: 创建 SdcConstraints 工具**

```scala
object SdcConstraints {
  def generate(report: SpinalReport[_], outputDir: String): Unit = {
    // 扫描 crossClockDomain 信号
    // 生成 constraints.sdc 和 constraints.xdc
  }
}
```

在 `GenerateVerilog.scala` 末尾调用此工具。

- [ ] **Step 3: 生成 Verilog + 验证约束文件生成**

- [ ] **Step 4: 提交**

```bash
git add rtl/src/main/scala/pllu/cdc/ rtl/src/main/scala/pllu/soc/AxiCdcBridge.scala rtl/src/main/scala/pllu/SdcConstraints.scala
git commit -m "feat(rtl): CDC constraint annotations + SDC/XDC generation tool"
```

---

## Chunk 3: L2 32-bank + 2D DMA (S7, S8)

### Task 7: S7 — L2Sram 32-bank 并行仲裁

**Files:**
- Modify: `rtl/src/main/scala/pllu/L2Sram.scala` (重构)
- Modify: `rtl/src/main/scala/pllu/Config.scala` (新增 l2Banks 参数)

- [ ] **Step 1: Config 新增 l2Banks**

```scala
l2Banks: Int = 32  // ASIC=32, FPGA=8, sim=1(退化)
```

- [ ] **Step 2: 实现 BankRouter + L2Bank 模块**

```scala
class L2Bank(cfg: PlluConfig, bankSizeBytes: Int) extends Component {
  // 单 bank: Mem + 优先级仲裁器 + wrMask 支持
}

class L2Sram(cfg: PlluConfig) extends Component {
  // BankRouter: 按 bankIdx 分发请求到各 bank
  // 当 l2Banks=1 时退化为全局单端口（回退）
  val banks = (0 until cfg.l2Banks).map(i => new L2Bank(cfg, bankSizeBytes))
}
```

- [ ] **Step 3: 先验证 l2Banks=1 退化正确性**

生成 Verilog（l2Banks=1），运行现有 L2 cocotb 测试确认功能等价。

- [ ] **Step 4: 验证 l2Banks=2**

生成 Verilog（l2Banks=2），运行测试。

- [ ] **Step 5: 设置为目标值并全量测试**

FPGA: l2Banks=8, ASIC: l2Banks=32

- [ ] **Step 6: 提交**

```bash
git add rtl/src/main/scala/pllu/L2Sram.scala rtl/src/main/scala/pllu/Config.scala
git commit -m "feat(rtl): L2Sram 32-bank parallel arbitration with parameterized bank count"
```

### Task 8: S8 — DmaController 2D DMA

**Files:**
- Modify: `rtl/src/main/scala/pllu/DmaController.scala`
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala` (DMA_REQ_2D 解码)

- [ ] **Step 1: DmaController FSM 扩展**

添加 `SETUP_2D → ROW_TRANSFER → ROW_CHECK` 状态。
参数从 `io.req2d` 接口获取（numRows, rowLength, srcStride, dstStride）。

- [ ] **Step 2: Sequencer DMA_REQ_2D 解码**

```scala
is(Opcode.DMA_REQ_2D) {
  io.dma.req2d.valid    := True
  io.dma.req2d.numRows  := d.imm(6 downto 0).asUInt
  io.dma.req2d.rowLen   := regFile.io.readData1  // R[src1]
  io.dma.req2d.srcStride := regFile.io.readData2  // R[src2]
  io.dma.req2d.dstStride := regFile.io.readDataDst // R[dst]
  // direction/base_sel 继承上次 DMA_REQ 的锁存值
}
```

- [ ] **Step 3: cocotb 测试**

新增 2D DMA 测试：配置 4×16 字节的 2D 传输，验证数据正确到达。

- [ ] **Step 4: 提交**

```bash
git add rtl/src/main/scala/pllu/DmaController.scala rtl/src/main/scala/pllu/Sequencer.scala
git commit -m "feat(rtl): DmaController 2D DMA support with row-based transfer FSM"
```

---

## Chunk 4: 平台层 (S9)

### Task 9: PlluFpgaTop 实现

**Files:**
- Create: `rtl/src/main/scala/pllu/platform/PlluFpgaTop.scala` (重写)

- [ ] **Step 1: FpgaPll BlackBox**

```scala
class FpgaPll extends BlackBox {
  val io = new Bundle {
    val clk_in   = in Bool()
    val rst_n    = in Bool()
    val clk_core = out Bool()
    val clk_io   = out Bool()
    val clk_dram = out Bool()
    val locked   = out Bool()
  }
}
```

- [ ] **Step 2: ResetSync 工具函数**

每个时钟域独立 2FF 复位同步器。

- [ ] **Step 3: PlluFpgaTop 顶层**

```scala
class PlluFpgaTop extends Component {
  val io = PlluFpgaIo()

  // PLL
  val pll = new FpgaPll()
  pll.io.clk_in := io.clk_200m
  pll.io.rst_n := io.rst_n

  // Clock domains
  val coreCd = ClockDomain(pll.io.clk_core, rstSync(pll))
  val ioCd   = ClockDomain(pll.io.clk_io, rstSync(pll))
  val dramCd = ClockDomain(pll.io.clk_dram, rstSync(pll))

  // SoC core
  val coreArea = new ClockingArea(coreCd) {
    val soc = new PlluSocCore(PlluConfig.fpga)
  }

  // UART in io domain (via AxiCdcBridge)
  // DDR4 connection
  // LED/GPIO
}
```

- [ ] **Step 4: 启用 AxiCdcBridge（取消 tie-off）**

在 PlluSocCore 中，条件化 UART CDC：FPGA/ASIC 平台启用，SimTop 保持 tie-off。

- [ ] **Step 5: GenerateVerilog 添加 FPGA 目标**

```scala
SpinalVerilog(new PlluFpgaTop)
```

- [ ] **Step 6: 生成 Verilog 确认编译**

- [ ] **Step 7: 提交**

```bash
git add rtl/src/main/scala/pllu/platform/PlluFpgaTop.scala
git commit -m "feat(rtl): PlluFpgaTop implementation — PLL/ResetSync/DDR4/UART CDC"
```

### Task 10: PlluAsicTop 骨架

**Files:**
- Create: `rtl/src/main/scala/pllu/platform/PlluAsicTop.scala` (重写)

- [ ] **Step 1: 基本骨架**

```scala
class PlluAsicTop extends Component {
  // 外部时钟: 500MHz(core) / 125MHz(io) / 800MHz(dram)
  // LPDDR5 PHY 接口
  // SoC core
  // TODO: Pad ring, DFT, 电源域
}
```

- [ ] **Step 2: 提交**

```bash
git add rtl/src/main/scala/pllu/platform/PlluAsicTop.scala
git commit -m "feat(rtl): PlluAsicTop skeleton — clock/LPDDR5 interface stubs"
```

### Task 11: hardware_spec.md 更新 (Spec 3 部分)

**Files:**
- Modify: `docs/hardware_spec.md`

- [ ] **Step 1: 更新**
- DMA_REQ_2D: 助记符 `DMA_REQ_2D dst,src1,src2,imm` + 继承语义说明
- DMA_STATUS: bit[16]=busy, bit[15:0]=pending_count
- FPGA 参数: iramDepth=128 确认

- [ ] **Step 2: 提交**

```bash
git add docs/hardware_spec.md
git commit -m "docs: hardware_spec.md v2.1 — DMA_REQ_2D/DMA_STATUS/FPGA params"
```

### Task 12: 最终验证

- [ ] **Step 1: 全量 Verilog 生成（所有平台）**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"
```

- [ ] **Step 2: 形式验证**

```bash
cd /root/gaojian/working/pllu-chip/test/formal && sby -f async_fifo.sby
```

- [ ] **Step 3: 更新 PROGRESS.md**

全部 3 个 Spec 完成记录。
