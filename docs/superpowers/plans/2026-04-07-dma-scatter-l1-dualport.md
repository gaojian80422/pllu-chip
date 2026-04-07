# DMA Scatter Engine + L1 双端口 实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将 DMA 从单通道 128-bit 升级为 4 通道 scatter DMA，L1 SRAM 从单端口升级为双端口，消除 64-PLLU 竞争瓶颈。

**Architecture:** 增量实现 — 先 L1 双端口（端口 A 计算 + 端口 B DMA），再 4× DMA 引擎（各服务 16 PLLUs），最后集成到 PlluFullSimTop。先用 128-bit 验证正确性，后续 PR 再加宽到 512-bit。

**Tech Stack:** SpinalHDL (Scala 2.12), Verilator, cocotb

**Spec:** `docs/hardware_spec.md` v3.0 §4.3 (L1 双端口) 和 §4.4 (DMA Scatter Engine)

---

## 文件结构

### 新增文件

| 文件 | 职责 |
|------|------|
| `rtl/src/main/scala/pllu/L1SramDualPort.scala` | L1 双端口 SRAM（端口 A 计算时隙 + 端口 B DMA 专用） |
| `rtl/src/main/scala/pllu/DmaScatterEngine.scala` | 单通道 scatter DMA（服务 16 PLLUs，128-bit DRAM 接口） |
| `test/cocotb_tests/test_l1_dualport.py` | L1 双端口 cocotb 单元测试 |
| `test/cocotb_tests/test_dma_scatter.py` | DMA scatter cocotb 单元测试 |

### 修改文件

| 文件 | 改动 |
|------|------|
| `rtl/src/main/scala/pllu/PlluUnit.scala` | L1Sram → L1SramDualPort，新增端口 B 信号 |
| `rtl/src/main/scala/pllu/PlluCluster.scala` | 新增 64 路 L1 端口 B 向量 |
| `rtl/src/main/scala/pllu/soc/PlluSocCore.scala` | 1× DmaController → 4× DmaScatterEngine + L1 端口 B 连接 |
| `rtl/src/main/scala/pllu/platform/PlluSimTop.scala` | 1× SimDram → 4× SimDram |
| `rtl/src/main/scala/pllu/Config.scala` | 新增 numDmaChannels 参数 |
| `rtl/src/main/scala/pllu/GenerateVerilog.scala` | 生成 L1SramDualPort 和 DmaScatterEngine 单独变体 |

### 不改动

| 文件 | 原因 |
|------|------|
| `DmaController.scala` | 保留给 sim/fpga 小配置，fullSim 不再使用 |
| `DmaRequestArbiter.scala` | 复用现有轮询仲裁逻辑（每通道内 16 PLLU 仲裁） |
| `L1Sram.scala` | 保留给 sim/fpga 小配置向后兼容 |

---

## Chunk 1: L1 双端口 SRAM

### Task 1: L1SramDualPort 实现

**Files:**
- Create: `rtl/src/main/scala/pllu/L1SramDualPort.scala`

L1SramDualPort 是 L1Sram 的双端口版本。端口 A 保留现有计算时隙调度逻辑，端口 B 新增 DMA 专用端口（无时隙限制）。

- [ ] **Step 1: 创建 L1SramDualPort.scala**

基于现有 `L1Sram.scala` 复制并修改：
- 端口 A（计算）：保留现有全部逻辑（时隙调度、MAC/VEC/Reduce/Sequencer/debug）
- 端口 B（DMA）：新增独立读写端口，每 cycle 可用，无时隙限制
- SpinalHDL `Mem()` 改为 `Mem()` + 第二个 readSync/write 端口
- 双缓冲：端口 A 用 `activeBuf XOR addr[15]`，端口 B 用 `!activeBuf XOR addr[15]`

关键接口（在现有 L1Sram 基础上新增）：
```scala
// 端口 B: DMA 专用
val dmaB_req    = in  Bool()
val dmaB_wr     = in  Bool()
val dmaB_addr   = in  UInt(addrWidth bits)
val dmaB_wrData = in  Bits(128 bits)
val dmaB_rdData = out Bits(128 bits)
val dmaB_grant  = out Bool()  // 永远 = RegNext(dmaB_req)
```

端口 A 保留现有 DMA 信号（`dmaReq/dmaWr/dmaAddr/dmaWrData/dmaRdData/dmaGrant`）供向后兼容。fullSim 配置下这些端口不连接。

SpinalHDL 双端口 Mem 实现：
```scala
val mem = Mem(Bits(128 bits), wordCount = depth)
// 端口 A: 原有逻辑（时隙 mux 后的 readSync/write）
val portA_rdData = mem.readSync(portA_addr, portA_ren)
when(portA_wen) { mem.write(portA_addr, portA_wrData) }
// 端口 B: DMA 专用（每 cycle 可用）
val portB_rdData = mem.readSync(portB_addr, io.dmaB_req && !io.dmaB_wr)
when(io.dmaB_req && io.dmaB_wr) { mem.write(portB_addr, io.dmaB_wrData) }
io.dmaB_grant := RegNext(io.dmaB_req, False)
io.dmaB_rdData := portB_rdData
```

注意：SpinalHDL 的 `Mem` 支持多个 readSync/write 端口，会生成真正的双端口 SRAM。

- [ ] **Step 2: sbt 编译验证**

```bash
cd /root/gaojian/working/pllu-chip/rtl && sbt compile
```

Expected: 编译成功。

- [ ] **Step 3: GenerateVerilog 添加单独生成**

在 `GenerateVerilog.scala` 中添加：
```scala
outCfg.generate(L1SramDualPort(PlluConfig.sim).setDefinitionName("L1SramDualPort"))
```

运行 `sbt "runMain pllu.GenerateVerilog"` 生成 Verilog。

- [ ] **Step 4: Commit**

```bash
git add rtl/src/main/scala/pllu/L1SramDualPort.scala rtl/src/main/scala/pllu/GenerateVerilog.scala
git commit -m "feat(rtl): L1SramDualPort — 双端口 L1 SRAM (计算+DMA)"
```

---

### Task 2: L1 双端口 cocotb 测试

**Files:**
- Create: `test/cocotb_tests/test_l1_dualport.py`

- [ ] **Step 1: 编写 cocotb 测试**

测试内容：
1. 端口 B 独立读写：写入数据通过端口 B，端口 B 读回验证
2. 双端口并发：端口 A 读 + 端口 B 写同一地址，验证无冲突
3. 双缓冲：端口 A 和端口 B 访问不同半区
4. 端口 B grant 时序：req 后 1 拍 grant

- [ ] **Step 2: 运行 Verilator 测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
make SIM=verilator TOPLEVEL=L1SramDualPort MODULE=test_l1_dualport
```

- [ ] **Step 3: Commit**

```bash
git add test/cocotb_tests/test_l1_dualport.py
git commit -m "test(rtl): L1SramDualPort cocotb 验证 — 双端口并发+双缓冲"
```

---

### Task 3: PlluUnit 接入 L1 双端口

**Files:**
- Modify: `rtl/src/main/scala/pllu/PlluUnit.scala`

- [ ] **Step 1: PlluUnit 使用 L1SramDualPort**

根据 `cfg` 参数选择 L1 类型：
```scala
// PlluUnit.scala
val l1Sram = if (cfg.numPllus >= 64) L1SramDualPort(cfg) else L1Sram(cfg)
```

新增端口 B 信号到 PlluUnit IO：
```scala
// 端口 B: scatter DMA 专用 (仅 fullSim/asic 配置)
val dmaScatterReq    = ifGen(cfg.numPllus >= 64)(in  Bool())
val dmaScatterWr     = ifGen(cfg.numPllus >= 64)(in  Bool())
val dmaScatterAddr   = ifGen(cfg.numPllus >= 64)(in  UInt(cfg.l1AddrWidth bits))
val dmaScatterWrData = ifGen(cfg.numPllus >= 64)(in  Bits(128 bits))
val dmaScatterRdData = ifGen(cfg.numPllus >= 64)(out Bits(128 bits))
val dmaScatterGrant  = ifGen(cfg.numPllus >= 64)(out Bool())
```

连接端口 B：
```scala
if (cfg.numPllus >= 64) {
  l1Sram.asInstanceOf[L1SramDualPort].io.dmaB_req    := io.dmaScatterReq
  l1Sram.asInstanceOf[L1SramDualPort].io.dmaB_wr     := io.dmaScatterWr
  // ... etc
}
```

注意：实现时可能需要用 trait 或 abstract class 避免 asInstanceOf。根据 SpinalHDL 最佳实践调整。

- [ ] **Step 2: sbt 编译验证**

```bash
sbt compile && sbt "runMain pllu.GenerateVerilog"
```

确认现有 PlluSimTop (sim 配置, numPllus=4) 仍然正常生成。

- [ ] **Step 3: 验证现有 cocotb 测试不回退**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
make SIM=verilator TOPLEVEL=PlluClusterModelSim MODULE=test_pllu_cluster_model
```

Expected: 全部 PASS（4-PLLU 配置仍用 L1Sram 单端口）。

- [ ] **Step 4: Commit**

```bash
git add rtl/src/main/scala/pllu/PlluUnit.scala
git commit -m "feat(rtl): PlluUnit 接入 L1SramDualPort (fullSim 配置)"
```

---

### Task 4: PlluCluster 透传端口 B

**Files:**
- Modify: `rtl/src/main/scala/pllu/PlluCluster.scala`

- [ ] **Step 1: 新增 scatter DMA 端口向量**

```scala
// PlluCluster.scala IO 新增 (ifGen)
val dmaScatterReq    = ifGen(cfg.numPllus >= 64)(in  Vec(Bool(),                  cfg.numPllus))
val dmaScatterWr     = ifGen(cfg.numPllus >= 64)(in  Vec(Bool(),                  cfg.numPllus))
val dmaScatterAddr   = ifGen(cfg.numPllus >= 64)(in  Vec(UInt(cfg.l1AddrWidth bits), cfg.numPllus))
val dmaScatterWrData = ifGen(cfg.numPllus >= 64)(in  Vec(Bits(128 bits),          cfg.numPllus))
val dmaScatterRdData = ifGen(cfg.numPllus >= 64)(out Vec(Bits(128 bits),          cfg.numPllus))
val dmaScatterGrant  = ifGen(cfg.numPllus >= 64)(out Vec(Bool(),                  cfg.numPllus))
```

透传连接循环（在 `if (cfg.numPllus >= 64)` 块内）。

- [ ] **Step 2: 编译验证 + 现有测试不回退**

- [ ] **Step 3: Commit**

---

## Chunk 2: DMA Scatter Engine

### Task 5: DmaScatterEngine 实现

**Files:**
- Create: `rtl/src/main/scala/pllu/DmaScatterEngine.scala`

DmaScatterEngine 服务 16 个 PLLUs，从 1 颗 LPDDR5 读取权重并 scatter 到各 PLLU 的 L1 端口 B。

- [ ] **Step 1: 实现 DmaScatterEngine**

参数：
```scala
case class DmaScatterEngine(
  numPllus: Int = 16,     // 本通道服务的 PLLU 数量
  dmaQueueDepth: Int = 32,
) extends Component
```

端口：
```scala
val io = new Bundle {
  // 请求（来自本通道 16 个 PLLUs 的仲裁器）
  val req       = in  Bool()
  val req2d     = in  Bool()
  val srcOffset = in  UInt(16 bits)
  val dstAddr   = in  UInt(16 bits)
  val length    = in  UInt(10 bits)
  val baseSel   = in  UInt(2 bits)
  val direction = in  UInt(2 bits)  // 00=DRAM→L1, 01=L1→DRAM, 10=L2→L1, 11=L1→L2
  val plluId    = in  UInt(log2Up(numPllus) bits)  // 本通道内 PLLU ID (0-15)
  val done      = out Bool()
  val donePlluId = out UInt(log2Up(numPllus) bits)
  // 2D DMA 参数
  val dst2d     = in  UInt(16 bits)
  val imm2d     = in  UInt(14 bits)
  
  // DRAM 端口 (128-bit, 后续升级 512-bit)
  val dramReq    = out Bool()
  val dramWr     = out Bool()
  val dramAddr   = out UInt(32 bits)
  val dramWrData = out Bits(128 bits)
  val dramRdData = in  Bits(128 bits)
  val dramGrant  = in  Bool()
  
  // L1 scatter 端口 (16 路, 各 128-bit, 连到端口 B)
  val l1Req    = out Vec(Bool(), numPllus)
  val l1Wr     = out Vec(Bool(), numPllus)
  val l1Addr   = out Vec(UInt(16 bits), numPllus)
  val l1WrData = out Vec(Bits(128 bits), numPllus)
  val l1RdData = in  Vec(Bits(128 bits), numPllus)
  val l1Grant  = in  Vec(Bool(), numPllus)
  
  // L2 端口 (共享, 与现有 DmaController 相同)
  val l2Req    = out Bool()
  val l2Wr     = out Bool()
  val l2Addr   = out UInt(23 bits)
  val l2WrData = out Bits(128 bits)
  val l2RdData = in  Bits(128 bits)
  val l2Grant  = in  Bool()
  
  // 基地址寄存器 (RISC-V MMIO 配置)
  val baseRegs = in  Vec(UInt(32 bits), 3)
}
```

内部逻辑：
- FSM 与现有 DmaController 相似（IDLE → DISPATCH → TRANSFER → DONE）
- DRAM→L1 方向：读 DRAM，根据 `plluId` 选择目标 L1 端口 B 写入
- L1→DRAM 方向：根据 `plluId` 从目标 L1 端口 B 读取，写 DRAM
- L2↔L1 方向：与现有逻辑相同（L2 端口 + 目标 L1 端口 B）
- 关键区别：**L1 写入走端口 B（无时隙限制）**

注意：初始版本保持 128-bit DRAM 接口（与现有 SimDram 兼容），后续 PR 再加宽到 512-bit。

- [ ] **Step 2: sbt 编译验证**

- [ ] **Step 3: Commit**

```bash
git add rtl/src/main/scala/pllu/DmaScatterEngine.scala
git commit -m "feat(rtl): DmaScatterEngine — 单通道 scatter DMA (16 PLLUs)"
```

---

### Task 6: DmaScatterEngine cocotb 测试

**Files:**
- Create: `test/cocotb_tests/test_dma_scatter.py`
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala`

- [ ] **Step 1: 生成测试用 Verilog**

GenerateVerilog 添加：
```scala
outCfg.generate(DmaScatterEngine(numPllus = 4).setDefinitionName("DmaScatterEngineSim"))
```

- [ ] **Step 2: 编写 cocotb 测试**

测试内容：
1. DRAM→L1 scatter：从 DRAM 读数据写入指定 PLLU 的 L1 端口 B
2. L1→DRAM：从 PLLU L1 端口 B 读数据写入 DRAM
3. L2→L1：从 L2 读数据写入 L1 端口 B
4. 多 PLLU 轮转：连续请求不同 PLLU 的 DMA，验证 plluId 路由正确

- [ ] **Step 3: 运行测试**

```bash
make SIM=verilator TOPLEVEL=DmaScatterEngineSim MODULE=test_dma_scatter
```

- [ ] **Step 4: Commit**

---

## Chunk 3: SoC 集成

### Task 7: PlluSocCore 集成 4× DmaScatterEngine

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/PlluSocCore.scala`
- Modify: `rtl/src/main/scala/pllu/Config.scala`

- [ ] **Step 1: Config 新增参数**

```scala
case class PlluConfig(
  ...
  numDmaChannels: Int = 1,  // 1=旧单通道, 4=scatter
)
object PlluConfig {
  def asic    = PlluConfig(rxFifoDepth = 16, numDmaChannels = 4)
  def fullSim = asic
  def sim     = PlluConfig(numPllus = 4, ..., numDmaChannels = 1)  // 不变
}
```

- [ ] **Step 2: PlluSocCore 条件化 DMA 实例**

```scala
if (cfg.numDmaChannels >= 4) {
  // 4× DmaScatterEngine, 各服务 numPllus/4 PLLUs
  val pllus_per_ch = cfg.numPllus / cfg.numDmaChannels
  val dmaEngines = (0 until cfg.numDmaChannels).map { ch =>
    val engine = DmaScatterEngine(numPllus = pllus_per_ch)
    // 连接本通道的 PLLUs 到 engine
    val arbiter = DmaRequestArbiter(numPllus = pllus_per_ch)
    // 连接 PLLU 请求 → arbiter → engine
    // 连接 engine L1 端口 → PlluCluster 端口 B
    (engine, arbiter)
  }
  // 4 个 DRAM 端口引出到 PlluSimTop (4× SimDram)
} else {
  // 现有单 DmaController 逻辑（不变）
}
```

- [ ] **Step 3: PlluSimTop 连接 4× SimDram**

fullSim 模式下：4 个 SimDram 实例，各连接 1 个 DmaScatterEngine 的 DRAM 端口。

- [ ] **Step 4: 编译 + 生成 PlluFullSimTop Verilog**

```bash
sbt "runMain pllu.GenerateVerilog"
ls -lh rtl/gen/PlluFullSimTop.v
```

- [ ] **Step 5: 验证现有 sim 配置不受影响**

```bash
make SIM=verilator TOPLEVEL=PlluClusterModelSim MODULE=test_pllu_cluster_model
```

- [ ] **Step 6: Commit**

---

### Task 8: Verilator 重编译 + Smoke Test

**Files:**
- Modify: `test/cocotb_tests/test_model_rtl.py` (更新信号路径)

- [ ] **Step 1: Verilator 编译新 PlluFullSimTop**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
rm -rf sim_build_fullsim
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl \
     TESTCASE=test_smoke_reset SIM_BUILD=sim_build_fullsim
```

- [ ] **Step 2: 更新信号路径**

4× SimDram 和 L1 端口 B 的信号路径需要重新探索确认。

- [ ] **Step 3: 运行 smoke test (reset + signal paths)**

- [ ] **Step 4: Commit**

---

### Task 9: Pythia-70m RTL 重新验证

**Files:**
- Modify: `test/cocotb_tests/test_model_rtl.py`

- [ ] **Step 1: 运行 Pythia-70m 单 token 测试**

新 DMA scatter 架构下，64 PLLU 的 DMA 竞争应该从 64:1 降到 16:1。
预期仿真速度显著提升（cycle 数大幅减少）。

```bash
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl \
     TESTCASE=test_pythia_70m_single_token SIM_BUILD=sim_build_fullsim
```

- [ ] **Step 2: 验证 hidden state 对齐**

RTL 输出 vs Python sim 参考 bit-exact 匹配。

- [ ] **Step 3: Commit**

---

### Task 10: 全模型矩阵验证

- [ ] **Step 1: 逐模型运行（Pythia → SmolLM2 → Qwen → TinyLlama）**
- [ ] **Step 2: 记录每个模型的 cycle 数和仿真时间**
- [ ] **Step 3: 更新 PROGRESS.md**
- [ ] **Step 4: Final commit**

---

## 实现注意事项

### SpinalHDL 双端口 Mem

SpinalHDL 的 `Mem` 原生支持多读写端口：
```scala
val mem = Mem(Bits(128 bits), wordCount)
// 端口 A
val rdA = mem.readSync(addrA, enA)
when(wenA) { mem.write(addrA, wdataA) }
// 端口 B
val rdB = mem.readSync(addrB, enB)
when(wenB) { mem.write(addrB, wdataB) }
```
SpinalHDL 会生成 Verilog 真双端口 SRAM（两个独立的 always 块）。

### 向后兼容

sim/modelSim 配置（numPllus=4, numDmaChannels=1）保持使用现有 L1Sram + DmaController，不受任何影响。所有条件化通过 `cfg.numDmaChannels >= 4` 或 `cfg.numPllus >= 64` 控制。

### 512-bit 升级路径

本计划使用 128-bit DRAM 接口（与现有 SimDram 兼容）。后续 PR 加宽到 512-bit 只需：
1. SimDram 数据宽度改为 512-bit
2. DmaScatterEngine DRAM 端口改为 512-bit
3. 内部 scatter 逻辑从 1→1 改为 1→4（每个 512-bit 拆分写 4 个 L1）
4. LPDDR5 PHY 适配（ASIC 阶段）

这是纯数据通路加宽，不影响控制逻辑和 FSM。
