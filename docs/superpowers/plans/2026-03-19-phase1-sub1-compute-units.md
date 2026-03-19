# Phase 1 Sub1: 环境搭建 + 计算单元 RTL 实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 搭建 SpinalHDL 开发环境，实现 6 个计算单元 RTL 模块并通过 cocotb 验证（vs Python 仿真器黄金参考）。

**Architecture:** SpinalHDL 1.12.0 / Scala 2.12 编写 RTL → 生成 Verilog → Verilator 编译 → cocotb Python 测试驱动。FP16 运算使用 Bits(16 bits) 封装 + 整数运算实现（避免外部 FP16 库依赖，与仿真器逻辑一致）。每个模块按从简单到复杂的顺序开发：FeedbackMux → PriorityQueue → ReduceUnit → VecAlu → LutUnit → MacArray。

**Tech Stack:** Scala 2.12, SpinalHDL 1.12.0, sbt, Verilator 5.x, cocotb, Python 3.10+, numpy

**Spec:** `docs/superpowers/specs/2026-03-19-phase1-rtl-design.md` (Section 4)

---

## 文件结构

### 新建文件
```
rtl/
├── build.sbt
├── project/
│   └── plugins.sbt
├── src/main/scala/pllu/
│   ├── Config.scala           # 全局参数化配置
│   ├── FeedbackMux.scala      # 4:4 反馈总线 (纯组合)
│   ├── PriorityQueue.scala    # top-k 队列
│   ├── ReduceUnit.scala       # 8元素归约
│   ├── VecAlu.scala           # 8-lane 向量 ALU
│   ├── LutUnit.scala          # 256条目 LUT + 线性插值
│   ├── MacArray.scala         # 8×8 脉动阵列
│   └── GenerateVerilog.scala  # Verilog 生成入口
test/
├── cocotb_tests/
│   ├── Makefile
│   ├── conftest.py
│   ├── test_feedback_mux.py
│   ├── test_priority_queue.py
│   ├── test_reduce_unit.py
│   ├── test_vec_alu.py
│   ├── test_lut_unit.py
│   └── test_mac_array.py
```

---

## Chunk 1: 环境搭建 + 骨架 + 简单模块

### Task 1: 开发环境安装

**Files:** 无代码文件，系统级安装

- [ ] **Step 1: 安装 JDK 11**

```bash
apt-get update && apt-get install -y openjdk-11-jdk
java -version  # 预期: openjdk 11.x
```

- [ ] **Step 2: 安装 sbt**

```bash
echo "deb https://repo.scala-sbt.org/scalasbt/debian all main" | tee /etc/apt/sources.list.d/sbt.list
curl -sL "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x2EE0EA64E40A89B84B2DF73499E82A75642AC823" | apt-key add
apt-get update && apt-get install -y sbt
sbt --version  # 预期: sbt 1.x
```

如果 apt 源不可用，用手动安装:
```bash
curl -L -o sbt.tgz https://github.com/sbt/sbt/releases/download/v1.9.8/sbt-1.9.8.tgz
tar xzf sbt.tgz -C /usr/local/
ln -s /usr/local/sbt/bin/sbt /usr/local/bin/sbt
```

- [ ] **Step 3: 安装 Verilator**

```bash
apt-get install -y verilator
verilator --version  # 预期: Verilator 4.x 或 5.x
```

如果版本太旧(< 4.106)，源码编译:
```bash
apt-get install -y git autoconf flex bison libfl-dev
git clone https://github.com/verilator/verilator.git --depth 1 -b v5.024
cd verilator && autoconf && ./configure && make -j$(nproc) && make install
```

- [ ] **Step 4: 安装 cocotb**

```bash
pip install cocotb cocotb-test
python -c "import cocotb; print(cocotb.__version__)"  # 预期: 1.8+
```

- [ ] **Step 5: 验证工具链完整性**

```bash
java -version && sbt --version && verilator --version && python -c "import cocotb"
```

全部成功后提交环境配置记录（不提交代码）。

### Task 2: 项目骨架

**Files:**
- Create: `rtl/build.sbt`
- Create: `rtl/project/plugins.sbt`
- Create: `rtl/src/main/scala/pllu/Config.scala`
- Create: `rtl/src/main/scala/pllu/GenerateVerilog.scala`

- [ ] **Step 1: 创建 build.sbt**

```scala
// rtl/build.sbt
ThisBuild / version      := "0.1.0"
ThisBuild / scalaVersion := "2.12.18"
ThisBuild / organization := "com.pllu"

val spinalVersion    = "1.12.0"
val spinalCore       = "com.github.spinalhdl" %% "spinalhdl-core" % spinalVersion
val spinalLib        = "com.github.spinalhdl" %% "spinalhdl-lib"  % spinalVersion
val spinalIdslPlugin = compilerPlugin(
  "com.github.spinalhdl" %% "spinalhdl-idsl-plugin" % spinalVersion
)

lazy val plluChip = (project in file("."))
  .settings(
    name := "pllu-t1",
    libraryDependencies ++= Seq(spinalCore, spinalLib, spinalIdslPlugin),
  )

fork := true
```

- [ ] **Step 2: 创建 project/plugins.sbt**

```scala
// rtl/project/plugins.sbt
// sbt 插件(暂无额外插件)
```

- [ ] **Step 3: 创建 Config.scala**

```scala
// rtl/src/main/scala/pllu/Config.scala
package pllu

import spinal.core._

case class PlluConfig(
  numPllus:      Int = 64,
  meshRows:      Int = 8,
  meshCols:      Int = 8,
  macSize:       Int = 8,
  vecLanes:      Int = 8,
  lutEntries:    Int = 256,
  l1SizeKB:      Int = 64,
  l2SizeKB:      Int = 8192,
  l2Banks:       Int = 32,
  iramDepth:     Int = 256,
  numRegs:       Int = 16,
  regWidth:      Int = 16,
  dmaQueueDepth: Int = 32,
  hasBarrier:    Boolean = true,
  hasDebug:      Boolean = true,
  hasPerfCtr:    Boolean = true,
) {
  require(numPllus == meshRows * meshCols)
  def l1SizeBytes: Int = l1SizeKB * 1024
  def l1AddrWidth: Int = log2Up(l1SizeBytes)
  def iramAddrWidth: Int = log2Up(iramDepth)
}

object PlluConfig {
  def asic = PlluConfig()
  def fpga = PlluConfig(numPllus = 8, meshRows = 2, meshCols = 4,
    l1SizeKB = 32, l2SizeKB = 256, l2Banks = 8, dmaQueueDepth = 8, hasPerfCtr = false)
  def sim  = PlluConfig(numPllus = 4, meshRows = 2, meshCols = 2,
    l1SizeKB = 32, l2SizeKB = 256, l2Banks = 8, dmaQueueDepth = 8)
}
```

- [ ] **Step 4: 创建 GenerateVerilog.scala (占位)**

```scala
// rtl/src/main/scala/pllu/GenerateVerilog.scala
package pllu

import spinal.core._

object GenerateVerilog extends App {
  val cfg = PlluConfig.asic
  SpinalConfig(
    mode = Verilog,
    targetDirectory = "rtl/gen",
    defaultClockDomainFrequency = FixedFrequency(500 MHz)
  ).generate(new FeedbackMux(cfg))
}
```

- [ ] **Step 5: 编译验证**

```bash
cd /root/gaojian/working/pllu-chip/rtl
sbt compile
```

预期: BUILD SUCCESSFUL（首次会下载依赖，可能需要几分钟）

注意: FeedbackMux 尚未创建，此步可能编译失败。先注释掉 GenerateVerilog.scala 中的 generate 行，只验证 Config.scala 编译通过。

- [ ] **Step 6: 提交**

```bash
git add rtl/build.sbt rtl/project/plugins.sbt rtl/src/main/scala/pllu/Config.scala rtl/src/main/scala/pllu/GenerateVerilog.scala
git commit -m "feat: SpinalHDL 项目骨架 (build.sbt + Config + Verilog生成入口)"
```

### Task 3: FeedbackMux — 最简模块 (SpinalHDL 入门)

**Files:**
- Create: `rtl/src/main/scala/pllu/FeedbackMux.scala`
- Create: `test/cocotb_tests/Makefile`
- Create: `test/cocotb_tests/conftest.py`
- Create: `test/cocotb_tests/test_feedback_mux.py`

- [ ] **Step 1: 实现 FeedbackMux.scala**

```scala
// rtl/src/main/scala/pllu/FeedbackMux.scala
package pllu

import spinal.core._

// 4:4 128-bit 反馈总线，纯组合逻辑
case class FeedbackMux(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val config     = in  Bits(8 bits)  // SET_ROUTE 编码: [1:0]=MAC_in, [3:2]=VEC_in, [5:4]=LUT_in, [7:6]=Reduce_in
    val mac_out    = in  Bits(128 bits)
    val vec_out    = in  Bits(128 bits)
    val lut_out    = in  Bits(128 bits)
    val reduce_out = in  Bits(128 bits)
    val mac_in     = out Bits(128 bits)
    val vec_in     = out Bits(128 bits)
    val lut_in     = out Bits(128 bits)
    val reduce_in  = out Bits(128 bits)
  }

  // 4 个输出源
  val sources = Vec(io.mac_out, io.vec_out, io.lut_out, io.reduce_out)
  // 4 个输入目标, 每个由 config 的 2-bit 字段选择
  val targets = Vec(io.mac_in, io.vec_in, io.lut_in, io.reduce_in)

  for (i <- 0 until 4) {
    val sel = io.config((i * 2 + 1) downto (i * 2)).asUInt
    targets(i) := sources(sel)
  }
}
```

- [ ] **Step 2: 更新 GenerateVerilog.scala 并生成 Verilog**

取消 GenerateVerilog.scala 中的注释，确保 generate FeedbackMux:

```bash
cd /root/gaojian/working/pllu-chip/rtl
mkdir -p gen
sbt "runMain pllu.GenerateVerilog"
ls gen/FeedbackMux.v  # 应存在
```

- [ ] **Step 3: 创建 cocotb Makefile**

```makefile
# test/cocotb_tests/Makefile
SIM            ?= verilator
TOPLEVEL_LANG  ?= verilog
VERILOG_SOURCES = $(shell find ../../rtl/gen -name "*.v" 2>/dev/null)
EXTRA_ARGS     += -Wno-fatal
include $(shell cocotb-config --makefiles)/Makefile.sim
```

- [ ] **Step 4: 创建 conftest.py (cocotb 公共设施)**

```python
# test/cocotb_tests/conftest.py
"""cocotb 测试公共设施 — Python 仿真器黄金参考"""
import os, sys
# 将项目根目录加入 path，可以导入 sim 包
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
```

- [ ] **Step 5: 创建 test_feedback_mux.py**

```python
# test/cocotb_tests/test_feedback_mux.py
import cocotb
from cocotb.triggers import Timer
from sim.feedback import FeedbackBus
import numpy as np

@cocotb.test()
async def test_default_passthrough(dut):
    """默认config=0x00: 所有输入来自自身对应输出"""
    dut.io_config.value = 0x00  # 全0: 每个目标选择 source[0]=MAC
    dut.io_mac_out.value = 0xDEADBEEF
    dut.io_vec_out.value = 0x12345678
    dut.io_lut_out.value = 0xAAAABBBB
    dut.io_reduce_out.value = 0xCCCCDDDD
    await Timer(1, units="ns")
    assert dut.io_mac_in.value == 0xDEADBEEF  # source[0] = MAC

@cocotb.test()
async def test_cross_route(dut):
    """config=0b_11_10_01_00: MAC←MAC, VEC←VEC, LUT←LUT, Reduce←Reduce"""
    dut.io_config.value = 0b11100100
    dut.io_mac_out.value = 1
    dut.io_vec_out.value = 2
    dut.io_lut_out.value = 3
    dut.io_reduce_out.value = 4
    await Timer(1, units="ns")
    assert dut.io_mac_in.value == 1
    assert dut.io_vec_in.value == 2
    assert dut.io_lut_in.value == 3
    assert dut.io_reduce_in.value == 4

@cocotb.test()
async def test_all_from_lut(dut):
    """所有目标都从 LUT 输出接收"""
    dut.io_config.value = 0b10101010  # 全选 source[2]=LUT
    dut.io_lut_out.value = 42
    await Timer(1, units="ns")
    for sig in [dut.io_mac_in, dut.io_vec_in, dut.io_lut_in, dut.io_reduce_in]:
        assert sig.value == 42

@cocotb.test()
async def test_vs_python_sim(dut):
    """RTL vs Python 仿真器对比"""
    fb = FeedbackBus()
    config = 0b01_00_10_11  # MAC←Reduce, VEC←LUT, LUT←MAC, Reduce←VEC
    fb.configure(config)

    data = [np.arange(1, 9, dtype=np.float16) * (i+1) for i in range(4)]
    for i, d in enumerate(data):
        fb.set_output(i, d)

    # 驱动 RTL（用 128-bit 整数）
    dut.io_config.value = config
    for i, sig in enumerate([dut.io_mac_out, dut.io_vec_out, dut.io_lut_out, dut.io_reduce_out]):
        sig.value = int.from_bytes(data[i].tobytes(), 'little')
    await Timer(1, units="ns")

    # 对比每个目标
    for i, sig in enumerate([dut.io_mac_in, dut.io_vec_in, dut.io_lut_in, dut.io_reduce_in]):
        rtl_val = sig.value.integer
        sim_val = int.from_bytes(fb.get_input(i).tobytes(), 'little')
        assert rtl_val == sim_val, f"Target {i}: RTL=0x{rtl_val:X}, SIM=0x{sim_val:X}"
```

- [ ] **Step 6: 运行 cocotb 测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
TOPLEVEL=FeedbackMux MODULE=test_feedback_mux make
```

预期: 4 tests PASS

- [ ] **Step 7: 提交**

```bash
git add rtl/src/main/scala/pllu/FeedbackMux.scala rtl/gen/ test/cocotb_tests/
git commit -m "feat: FeedbackMux RTL + cocotb 测试 (4:4 反馈总线)"
```

### Task 4: PriorityQueue — 寄存器阵列 + 插入排序

**Files:**
- Create: `rtl/src/main/scala/pllu/PriorityQueue.scala`
- Create: `test/cocotb_tests/test_priority_queue.py`

- [ ] **Step 1: 实现 PriorityQueue.scala**

```scala
// rtl/src/main/scala/pllu/PriorityQueue.scala
package pllu

import spinal.core._
import spinal.lib.fsm._

case class PriorityQueue(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val push       = in  Bool()
    val pop        = in  Bool()
    val reset_k    = in  Bool()
    val push_value = in  Bits(16 bits)
    val push_index = in  Bits(16 bits)
    val k          = in  UInt(3 bits)  // 1-8
    val pop_value  = out Bits(16 bits)
    val pop_index  = out Bits(16 bits)
    val empty      = out Bool()
    val full       = out Bool()
    val done       = out Bool()
  }

  // 8 个条目: (value, index) 寄存器阵列，按 value 升序排列（最小堆顶）
  val entries = Vec(Reg(Bits(16 bits)) init(B"16'h7C00"), 8)  // 初始化为 +inf (FP16)
  val indices = Vec(Reg(Bits(16 bits)) init(0), 8)
  val count   = Reg(UInt(4 bits)) init(0)
  val maxK    = Reg(UInt(4 bits)) init(8)

  io.pop_value := entries(0)
  io.pop_index := indices(0)
  io.empty     := count === 0
  io.full      := count >= maxK
  io.done      := True  // 单周期操作

  when(io.reset_k) {
    count := 0
    maxK  := io.k.resize(4)
    for (i <- 0 until 8) {
      entries(i) := B"16'h7C00"  // +inf
      indices(i) := 0
    }
  } elsewhen(io.push && count < maxK) {
    // 插入排序: 找到插入位置，后移元素
    val insertPos = UInt(4 bits)
    insertPos := count  // 默认插到末尾
    for (i <- 0 until 8) {
      // FP16 比较 (简化为无符号比较，假设非负值)
      when(i.U < count && io.push_value.asUInt < entries(i).asUInt) {
        when(i.U < insertPos) {
          insertPos := i.U
        }
      }
    }
    // 后移
    for (i <- 7 to 1 by -1) {
      when(i.U > insertPos && i.U <= count) {
        entries(i) := entries(i - 1)
        indices(i) := indices(i - 1)
      }
    }
    // 插入
    for (i <- 0 until 8) {
      when(i.U === insertPos) {
        entries(i) := io.push_value
        indices(i) := io.push_index
      }
    }
    count := count + 1
  } elsewhen(io.pop && count > 0) {
    // 弹出最小值 (entries[0])，前移
    for (i <- 0 until 7) {
      entries(i) := entries(i + 1)
      indices(i) := indices(i + 1)
    }
    entries(7) := B"16'h7C00"
    indices(7) := 0
    count := count - 1
  }
}
```

- [ ] **Step 2: 生成 Verilog + cocotb 测试**

更新 GenerateVerilog.scala 添加 PriorityQueue 生成，编写 test_priority_queue.py 对比 `sim.priority_queue.PriorityQueue`。

cocotb 测试要点:
- push 8 个值, pop 得到 top-k 排序
- reset 后清空
- vs Python 仿真器 bit-exact

- [ ] **Step 3: 运行测试 + 提交**

```bash
TOPLEVEL=PriorityQueue MODULE=test_priority_queue make
git add rtl/src/main/scala/pllu/PriorityQueue.scala test/cocotb_tests/test_priority_queue.py
git commit -m "feat: PriorityQueue RTL + cocotb (top-k 插入排序)"
```

### Task 5: ReduceUnit — 树形归约

**Files:**
- Create: `rtl/src/main/scala/pllu/ReduceUnit.scala`
- Create: `test/cocotb_tests/test_reduce_unit.py`

- [ ] **Step 1: 实现 ReduceUnit.scala**

关键设计:
- 输入: 8×FP16 (128 bits), reduce_op[2:0], reduce_length[3:0]
- 输出: result[31:0] (标量结果 + 可选索引), prefix_out[127:0]
- SUM: 3 级树形加法 (8→4→2→1), 结果为 FP16
- MAX/MIN: 3 级树形比较
- ARGMAX/ARGMIN: 带索引的比较, 输出 (index, value) 到 result[31:0]
- PREFIX_SUM: 逐级累加, 结果写回 prefix_out

```scala
package pllu

import spinal.core._

case class ReduceUnit(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val start      = in  Bool()
    val op         = in  UInt(3 bits)   // 0=SUM,1=MAX,2=MIN,3=ARGMAX,4=ARGMIN,5=PREFIX_SUM
    val length     = in  UInt(4 bits)   // 有效元素数 (1-8)
    val in_data    = in  Bits(128 bits) // 8×FP16
    val done       = out Bool()
    val result     = out Bits(32 bits)  // [15:0]=value, [31:16]=index(ARGMAX/ARGMIN)
    val prefix_out = out Bits(128 bits)
    val fb_out     = out Bits(128 bits)
  }

  // 将 128-bit 拆为 8×16-bit
  val lanes = Vec(Bits(16 bits), 8)
  for (i <- 0 until 8) {
    lanes(i) := io.in_data(i * 16 + 15 downto i * 16)
  }

  // FP16 比较函数 (简化: 假设均为正数, 直接比较 16-bit 无符号值)
  // 实际需处理符号位: 负数反转比较
  def fp16Gt(a: Bits, b: Bits): Bool = {
    val aSign = a(15)
    val bSign = b(15)
    val bothNeg = aSign && bSign
    val aMag = a(14 downto 0).asUInt
    val bMag = b(14 downto 0).asUInt
    Mux(aSign =/= bSign, bSign, Mux(bothNeg, bMag > aMag, aMag > bMag))
  }

  // 树形 MAX (3 级)
  val max_l1 = Vec(Bits(16 bits), 4)
  val max_l2 = Vec(Bits(16 bits), 2)
  val max_l3 = Bits(16 bits)
  for (i <- 0 until 4) { max_l1(i) := Mux(fp16Gt(lanes(2*i), lanes(2*i+1)), lanes(2*i), lanes(2*i+1)) }
  for (i <- 0 until 2) { max_l2(i) := Mux(fp16Gt(max_l1(2*i), max_l1(2*i+1)), max_l1(2*i), max_l1(2*i+1)) }
  max_l3 := Mux(fp16Gt(max_l2(0), max_l2(1)), max_l2(0), max_l2(1))

  // SUM, MIN, ARGMAX 等类似结构 (实现时展开)
  // ... 省略，实现代理应参考 sim/reduce.py 中的逻辑

  io.done := io.start  // 组合逻辑, 单周期
  io.result := max_l3.resize(32)  // 占位, 实现时按 op 选择
  io.prefix_out := 0
  io.fb_out := io.result.resize(128)
}
```

- [ ] **Step 2: cocotb 测试**

测试 7 种操作 vs `sim.reduce.reduce_execute`, 特别是:
- SUM: 8 个随机 FP16 值
- MAX/MIN: 含负值
- ARGMAX: 验证返回正确索引
- PREFIX_SUM: 8 元素累加

- [ ] **Step 3: 运行测试 + 提交**

---

## Chunk 2: 复杂计算单元 (VecAlu + LutUnit + MacArray)

### Task 6: VecAlu — 8-lane 向量 ALU

**Files:**
- Create: `rtl/src/main/scala/pllu/VecAlu.scala`
- Create: `test/cocotb_tests/test_vec_alu.py`

- [ ] **Step 1: 实现 VecAlu.scala**

关键设计:
- 14 种操作, 1 周期完成 (纯组合逻辑)
- 输入: a[127:0], b[127:0], opcode[3:0], lane_mask[7:0]
- 输出: result[127:0]
- FP16 运算: ADD/SUB/MUL 需要实现 FP16 算术逻辑
  - **策略**: 将 FP16 解码为 (sign, exp, mantissa), 用整数运算实现
  - ADD/SUB: 对齐指数 → 尾数加减 → 归一化 → 截断为 FP16
  - MUL: 指数相加 + 尾数相乘 → 归一化 → 截断
- GATHER/SCATTER: 索引交叉开关
- CAST_I4_F16 / CAST_F16_I4: 格式转换

```scala
package pllu

import spinal.core._

case class VecAlu(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val start     = in  Bool()
    val opcode    = in  UInt(4 bits)
    val lane_mask = in  Bits(8 bits)
    val a_data    = in  Bits(128 bits)
    val b_data    = in  Bits(128 bits)
    val done      = out Bool()
    val result    = out Bits(128 bits)
    val fb_out    = out Bits(128 bits)
  }

  val a = Vec(Bits(16 bits), 8)
  val b = Vec(Bits(16 bits), 8)
  val r = Vec(Bits(16 bits), 8)

  for (i <- 0 until 8) {
    a(i) := io.a_data(i*16+15 downto i*16)
    b(i) := io.b_data(i*16+15 downto i*16)
  }

  // FP16 加法器子模块 (需实现)
  // FP16 乘法器子模块 (需实现)
  // 每 lane 按 opcode 选择操作

  for (i <- 0 until 8) {
    when(io.lane_mask(i)) {
      switch(io.opcode) {
        is(0)  { r(i) := fp16Add(a(i), b(i)) }       // ADD
        is(1)  { r(i) := fp16Sub(a(i), b(i)) }       // SUB
        is(2)  { r(i) := fp16Mul(a(i), b(i)) }       // MUL
        // is(3) 保留
        is(4)  { r(i) := Mux(fp16Gt(a(i), b(i)), a(i), b(i)) } // MAX
        is(5)  { r(i) := Mux(fp16Gt(a(i), b(i)), b(i), a(i)) } // MIN
        is(6)  { r(i) := fp16Abs(a(i)) }              // ABS
        is(7)  { r(i) := a(i) ^ B"16'h8000" }        // NEG (翻转符号位)
        is(8)  { r(i) := Mux(b(i) =/= 0, a(i), B(0, 16 bits)) } // SELECT
        is(9)  { r(i) := a(b(i)(2 downto 0).asUInt) } // GATHER
        // is(10) SCATTER (需要特殊处理)
        is(11) { r(i) := fp16Clamp(a(i), b(0), b(1)) } // CLAMP
        // is(12) CAST_I4_F16
        // is(13) CAST_F16_I4
        is(14) { r(i) := fp16Mul(a(i), b(0)) }       // SCALE (广播 b[0])
        default { r(i) := 0 }
      }
    } otherwise {
      r(i) := a(i)  // 未激活 lane 保持原值
    }
  }

  io.result := r.asBits
  io.done   := io.start
  io.fb_out := r.asBits

  // --- FP16 运算辅助函数 (纯组合逻辑) ---
  // 实现代理应参考 IEEE 754 FP16 规范实现这些函数
  // 或使用 SpinalHDL 的 Bits 运算构建
  def fp16Add(a: Bits, b: Bits): Bits = { /* TODO: 实现 */ a }
  def fp16Sub(a: Bits, b: Bits): Bits = { /* TODO: 翻转 b 符号位后调用 fp16Add */ a }
  def fp16Mul(a: Bits, b: Bits): Bits = { /* TODO: 实现 */ a }
  def fp16Abs(a: Bits): Bits = a(14 downto 0).resize(16)  // 清除符号位
  def fp16Gt(a: Bits, b: Bits): Bool = True  // TODO: 同 ReduceUnit
  def fp16Clamp(x: Bits, lo: Bits, hi: Bits): Bits = x  // TODO
}
```

**重要说明**: FP16 ADD/SUB/MUL 是整个 VecAlu 的核心难点。实现代理应:
1. 先实现不含 FP16 运算的操作 (NEG/ABS/SELECT/GATHER/SCATTER)
2. 再实现 FP16 运算 (先 MUL, 再 ADD/SUB)
3. 每个 FP16 运算独立写测试验证

- [ ] **Step 2: cocotb 测试 — 14 种操作各 3 个用例 vs sim.vec.vec_execute**

- [ ] **Step 3: 运行测试 + 提交**

### Task 7: LutUnit — 256 条目 + 线性插值

**Files:**
- Create: `rtl/src/main/scala/pllu/LutUnit.scala`
- Create: `test/cocotb_tests/test_lut_unit.py`

- [ ] **Step 1: 实现 LutUnit.scala**

关键设计:
- 256×16-bit 单端口 RAM（SpinalHDL `Mem`）
- L1 地址模式接口（从 L1 批量读写）
- 归一化: (x - range_min) × inv_range → index
- 线性插值: base + frac × (next - base)
- 2 周期流水: Cycle 1 = 归一化+查表, Cycle 2 = 插值
- FSM: IDLE → LOAD → EXEC → DONE

- [ ] **Step 2: cocotb 测试 — 6 种预置表 vs sim.lut.LutUnit**

- [ ] **Step 3: 运行测试 + 提交**

### Task 8: MacArray — 8×8 脉动阵列 (最复杂)

**Files:**
- Create: `rtl/src/main/scala/pllu/MacArray.scala`
- Create: `test/cocotb_tests/test_mac_array.py`

- [ ] **Step 1: 实现 MacArray.scala**

关键设计:
- 8×8 PE 阵列, 每 PE: 乘法器 + INT32 累加器
- 模式: W4A4(INT4×INT4→INT32), W4A8(INT4×INT8→INT32), FP16(FP16×FP16→FP32累加)
- 权重双缓冲 Buffer X/Y
- Dequant: 8×(INT32 × FP16 scale → FP16)
- FSM: IDLE → WEIGHT_LOAD → COMPUTE(8 cycles) → DEQUANT → DONE
- L1 读请求接口: l1_rd_req, l1_rd_addr

```scala
package pllu

import spinal.core._
import spinal.lib.fsm._

case class MacArray(cfg: PlluConfig) extends Component {
  val io = new Bundle {
    val start       = in  Bool()
    val mode        = in  UInt(2 bits)  // 00=W4A4, 01=W4A8, 10=FP16
    val accum       = in  Bool()        // 续累加
    val output_mode = in  Bool()        // 0=RAW, 1=DEQUANT
    val weight_addr = in  UInt(16 bits)
    val input_addr  = in  UInt(16 bits)
    val k_count     = in  UInt(14 bits)
    val scale_wr    = in  Bool()
    val scale_addr  = in  UInt(16 bits)
    val l1_rd_data  = in  Bits(128 bits)
    val l1_rd_grant = in  Bool()
    val done        = out Bool()
    val busy        = out Bool()
    val l1_rd_req   = out Bool()
    val l1_rd_addr  = out UInt(16 bits)
    val result_fp16 = out Bits(128 bits) // 8×FP16 dequant 输出
    val result_raw  = out Bits(256 bits) // 8×INT32 原始累加
    val fb_out      = out Bits(128 bits)
  }

  // 8×8 INT32 累加器
  val accumulators = Vec(Vec(Reg(SInt(32 bits)) init(0), cfg.macSize), cfg.macSize)
  // 8 个 FP16 scale 值
  val scales = Vec(Reg(Bits(16 bits)) init(0), cfg.macSize)

  val fsm = new StateMachine {
    val sIdle:       State = new State with EntryPoint
    val sWeightLoad: State = new State
    val sCompute:    State = new State
    val sDequant:    State = new State
    val sDone:       State = new State

    // ... FSM 逻辑
    // 实现代理应参考 sim/mac.py 中的 compute() 逻辑
  }

  // ... 省略详细实现
  io.done := False
  io.busy := True
  io.l1_rd_req := False
  io.l1_rd_addr := 0
  io.result_fp16 := 0
  io.result_raw := 0
  io.fb_out := io.result_fp16
}
```

- [ ] **Step 2: cocotb 测试 — W4A4/W4A8/FP16 三模式 vs sim.mac.MacArray**

测试要点:
- W4A4: INT4×INT4 → INT32 累加, vs numpy
- W4A8: INT4×INT8 → INT32 累加
- FP16: FP16×FP16 矩阵乘
- Dequant: INT32 × FP16 scale → FP16
- 续累加模式

- [ ] **Step 3: 运行测试 + 提交**

### Task 9: 全量回归 + 收尾

- [ ] **Step 1: 更新 GenerateVerilog.scala 生成所有 6 个模块**

```scala
object GenerateVerilog extends App {
  val cfg = PlluConfig.asic
  val outDir = SpinalConfig(mode = Verilog, targetDirectory = "rtl/gen",
    defaultClockDomainFrequency = FixedFrequency(500 MHz))
  outDir.generate(new FeedbackMux(cfg))
  outDir.generate(new PriorityQueue(cfg))
  outDir.generate(new ReduceUnit(cfg))
  outDir.generate(new VecAlu(cfg))
  outDir.generate(new LutUnit(cfg))
  outDir.generate(new MacArray(cfg))
}
```

- [ ] **Step 2: 运行全量 cocotb 回归**

```bash
cd test/cocotb_tests
for module in test_feedback_mux test_priority_queue test_reduce_unit test_vec_alu test_lut_unit test_mac_array; do
  TOPLEVEL=$(echo $module | sed 's/test_//;s/_//' | python3 -c "import sys; print(sys.stdin.read().strip().title().replace(' ', ''))") \
  MODULE=$module make clean && make
done
```

- [ ] **Step 3: 运行 Python 仿真器回归确认未破坏**

```bash
pytest sim/test/ -q  # 预期: 272 passed
```

- [ ] **Step 4: 更新 PROGRESS.md**

- [ ] **Step 5: 提交**

```bash
git add -A
git commit -m "feat: Phase 1 Sub1 完成 — 6 个计算单元 RTL + cocotb 验证"
```
