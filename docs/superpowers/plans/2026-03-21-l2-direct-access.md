# L2直接访问 实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 为PLLU添加L2_LOAD_V/L2_STORE_V两条ISA指令，通过PlluL2Bridge仲裁器让N个PLLU直接访问L2 SRAM

**Architecture:** 自底向上：ISA编解码(sim/isa.py)→Sequencer decode+execute+stall→PlluUnit L2端口→PlluCluster透传→PlluL2Bridge仲裁→PlluTileTop连线→文档更新。每层独立测试。

**Tech Stack:** Python 3.10+, Scala 2.12, SpinalHDL 1.10+, cocotb, Icarus Verilog

**Spec:** `docs/superpowers/specs/2026-03-21-l2-direct-access-design.md`

---

## 文件结构

### 新建文件
| 文件 | 职责 |
|------|------|
| `rtl/src/main/scala/pllu/soc/PlluL2Bridge.scala` | Round-robin L2仲裁器 |
| `test/cocotb_tests/test_pllu_l2_bridge.py` | PlluL2Bridge cocotb测试 |

### 修改文件
| 文件 | 变更 |
|------|------|
| `sim/isa.py` | +2 opcode (L2_LOAD_V=0x06, L2_STORE_V=0x07) |
| `sim/test/test_isa.py` | +2 编解码往返测试 |
| `rtl/src/main/scala/pllu/SeqDecode.scala` | +isL2LoadV/isL2StoreV decode |
| `rtl/src/main/scala/pllu/SeqInterfaces.scala` | +L2Interface Bundle |
| `rtl/src/main/scala/pllu/Sequencer.scala` | +L2 execute+stall(stallWait=5) |
| `rtl/src/main/scala/pllu/PlluUnit.scala` | +L2端口IO+连线 |
| `rtl/src/main/scala/pllu/PlluCluster.scala` | +L2 Vec透传 |
| `rtl/src/main/scala/pllu/soc/PlluTileTop.scala` | +PlluL2Bridge例化+连线 |
| `rtl/src/main/scala/pllu/GenerateVerilog.scala` | +PlluL2Bridge生成 |
| `test/cocotb_tests/test_sequencer.py` | +2 L2 stall测试 |
| `test/cocotb_tests/test_pllu_unit.py` | +2 L2集成测试 |
| `docs/hardware_spec.md` | +2指令编码+接口描述 |
| `docs/dev_guide.md` | 指令数40→42 |
| `CLAUDE.md` | 指令数40→42 |

---

## Chunk 1: ISA层 + Sequencer

### Task 1: ISA编解码扩展

**Files:**
- Modify: `sim/isa.py`
- Modify: `sim/test/test_isa.py`

- [ ] **Step 1: 读取sim/isa.py，了解Opcode枚举和encode/decode函数**

- [ ] **Step 2: 添加L2_LOAD_V和L2_STORE_V到Opcode枚举**

在sim/isa.py的Opcode枚举中，在MOVE(0x05)之后添加：
```python
L2_LOAD_V  = 0x06   # L1[R[dst]*16] <- L2[(R[src1]+sext(imm))*16]
L2_STORE_V = 0x07   # L2[(R[src1]+sext(imm))*16] <- L1[R[src2]*16]
```

确保encode/decode函数能处理这两个新opcode（它们的字段格式与LOAD_L1_V/STORE_L1类似：dst/src1/src2/imm）。

- [ ] **Step 3: 添加编解码往返测试**

在sim/test/test_isa.py中添加：
```python
def test_l2_load_v_roundtrip():
    inst = Instruction(Opcode.L2_LOAD_V, dst=3, src1=5, imm=42)
    encoded = encode(inst)
    decoded = decode(encoded)
    assert decoded.opcode == Opcode.L2_LOAD_V
    assert decoded.dst == 3
    assert decoded.src1 == 5
    assert decoded.imm == 42

def test_l2_store_v_roundtrip():
    inst = Instruction(Opcode.L2_STORE_V, src2=4, src1=6, imm=-10)
    encoded = encode(inst)
    decoded = decode(encoded)
    assert decoded.opcode == Opcode.L2_STORE_V
    assert decoded.src2 == 4
    assert decoded.src1 == 6
```

- [ ] **Step 4: 运行ISA测试**

Run: `cd /root/gaojian/working/pllu-chip && python -m pytest sim/test/test_isa.py -v`
Expected: 全部PASS（含新增的2个）

- [ ] **Step 5: 提交**

```bash
git add sim/isa.py sim/test/test_isa.py
git commit -m "feat(isa): L2_LOAD_V(0x06) + L2_STORE_V(0x07) — 2条新ISA指令"
```

---

### Task 2: SeqDecode + SeqInterfaces 扩展

**Files:**
- Modify: `rtl/src/main/scala/pllu/SeqDecode.scala`
- Modify: `rtl/src/main/scala/pllu/SeqInterfaces.scala`

- [ ] **Step 1: 读取SeqDecode.scala和SeqInterfaces.scala**

了解现有decode输出信号和Interface Bundle定义模式。

- [ ] **Step 2: 在SeqInterfaces.scala添加L2Interface**

```scala
case class L2Interface() extends Bundle with IMasterSlave {
  val req    = Bool()
  val wr     = Bool()
  val addr   = UInt(23 bits)   // L2地址空间23-bit
  val wrData = Bits(128 bits)
  val rdData = Bits(128 bits)
  val done   = Bool()

  override def asMaster(): Unit = {
    out(req, wr, addr, wrData)
    in(rdData, done)
  }
}
```

- [ ] **Step 3: 在SeqDecode.scala添加isL2LoadV和isL2StoreV**

在decode输出Bundle中添加：
```scala
val isL2LoadV  = Bool()
val isL2StoreV = Bool()
```

在decode逻辑中添加（参照现有的isLoadL1V模式）：
```scala
is(0x06) { // L2_LOAD_V
  io.decoded.isL2LoadV := True
  // dst=目标L1地址寄存器, src1=L2地址寄存器, imm=偏移
}
is(0x07) { // L2_STORE_V
  io.decoded.isL2StoreV := True
  // src2=L1源地址寄存器, src1=L2地址寄存器, imm=偏移
}
```

注意：需要设置regWriteSrc等控制信号。L2_LOAD_V最终需要写L1（不写寄存器），L2_STORE_V需要读L1。参照LOAD_L1_V的模式。

- [ ] **Step 4: 编译验证**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 5: 提交**

```bash
git add rtl/src/main/scala/pllu/SeqDecode.scala rtl/src/main/scala/pllu/SeqInterfaces.scala
git commit -m "feat(rtl): SeqDecode+SeqInterfaces — L2_LOAD_V/L2_STORE_V decode输出+L2Interface"
```

---

### Task 3: Sequencer L2 execute + stall

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala`

- [ ] **Step 1: 读取Sequencer.scala，定位修改点**

关键位置：
- IO bundle（添加l2端口）
- 默认值区域（添加L2默认值）
- execute阶段（添加L2_LOAD_V/L2_STORE_V处理）
- stall退出逻辑（添加stallWait=5的退出条件）

- [ ] **Step 2: 添加L2 IO和默认值**

IO bundle中添加：
```scala
val l2 = master(L2Interface())
```

默认值区域添加：
```scala
io.l2.req    := False
io.l2.wr     := False
io.l2.addr   := 0
io.l2.wrData := B(0, 128 bits)
```

- [ ] **Step 3: 添加L2指令execute逻辑**

在execute阶段主条件内添加：
```scala
// L2_LOAD_V: 从L2读128-bit，写入L1
when(d.isL2LoadV) {
  io.l2.req  := True
  io.l2.wr   := False
  io.l2.addr := ((src1Val.asUInt.resize(23) + immSext.asUInt.resize(23)) |<< 4).resized
  stallWait  := 5
  // L1写地址锁存（stall释放时用）
  // 需要一个寄存器保存L1目标地址
}

// L2_STORE_V: 从L1读128-bit，写入L2
when(d.isL2StoreV) {
  io.l2.req    := True
  io.l2.wr     := True
  io.l2.addr   := ((src1Val.asUInt.resize(23) + immSext.asUInt.resize(23)) |<< 4).resized
  // wrData需要从L1读取128-bit（通过L1 readVec端口）
  io.l1.readVec := True
  io.l1.addr    := (src2Val.asUInt.resize(16) |<< 4).resized
  stallWait     := 5
}
```

- [ ] **Step 4: 添加stall退出逻辑**

在stall退出检查中添加：
```scala
is(5) { // L2 操作等待
  when(io.l2.done) {
    stallWait := 0
    // L2_LOAD_V: 将rdData写入L1
    // 需要区分是LOAD还是STORE（可用寄存器记录）
  }
}
```

注意：L2_LOAD_V stall释放时需要将l2.rdData写入L1。这需要在stall期间保持L1写请求。具体实现需要阅读Sequencer的完整stall逻辑后决定。

- [ ] **Step 5: 编译验证**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 6: 提交**

```bash
git add rtl/src/main/scala/pllu/Sequencer.scala
git commit -m "feat(seq): L2_LOAD_V/L2_STORE_V execute+stall(stallWait=5)"
```

---

### Task 4: Sequencer L2 cocotb测试

**Files:**
- Modify: `test/cocotb_tests/test_sequencer.py`

- [ ] **Step 1: 添加L2_LOAD_V stall测试**

```python
@cocotb.test()
async def test_l2_load_v_stalls(dut):
    """L2_LOAD_V应stall直到l2.done"""
    await reset_dut(dut)
    l2_load = encode(Instruction(Opcode.L2_LOAD_V, dst=3, src1=0, imm=0))
    halt = encode(Instruction(Opcode.HALT))
    await load_program(dut, [l2_load, halt])

    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    for _ in range(10):
        await RisingEdge(dut.clk)
    assert int(dut.io_stalled.value) == 1, "L2_LOAD_V应stall"

    # 注入l2.done
    dut.io_l2_done.value = 1
    await RisingEdge(dut.clk)
    dut.io_l2_done.value = 0

    for _ in range(10):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value):
            break
    assert int(dut.io_halted.value) == 1
```

- [ ] **Step 2: 添加L2_STORE_V stall测试**

类似test_l2_load_v_stalls，但验证l2.wr=1和wrData输出。

- [ ] **Step 3: 运行Sequencer全部测试**

Run: `cd /root/gaojian/working/pllu-chip/test/cocotb_tests && rm -rf sim_build && make SIM=icarus TOPLEVEL=Sequencer MODULE=test_sequencer`
Expected: 25/25 PASS（23原有+2新增）

- [ ] **Step 4: 提交**

```bash
git add test/cocotb_tests/test_sequencer.py
git commit -m "test(seq): L2_LOAD_V/L2_STORE_V stall测试"
```

---

## Chunk 2: PlluL2Bridge + 集成

### Task 5: PlluL2Bridge RTL + 测试

**Files:**
- Create: `rtl/src/main/scala/pllu/soc/PlluL2Bridge.scala`
- Create: `test/cocotb_tests/test_pllu_l2_bridge.py`

- [ ] **Step 1: 实现PlluL2Bridge**

复用DmaRequestArbiter的round-robin模式。读取 `rtl/src/main/scala/pllu/soc/DmaRequestArbiter.scala` 了解模式。

```scala
case class PlluL2Bridge(numPllus: Int) extends Component {
  val io = new Bundle {
    // N个PLLU输入
    val plluReq    = in Vec(Bool(), numPllus)
    val plluWr     = in Vec(Bool(), numPllus)
    val plluAddr   = in Vec(UInt(23 bits), numPllus)
    val plluWrData = in Vec(Bits(128 bits), numPllus)
    val plluRdData = out Vec(Bits(128 bits), numPllus)
    val plluGrant  = out Vec(Bool(), numPllus)
    // L2 plluPort输出
    val l2Req    = out Bool()
    val l2Wr     = out Bool()
    val l2Addr   = out UInt(23 bits)
    val l2WrData = out Bits(128 bits)
    val l2RdData = in Bits(128 bits)
    val l2Grant  = in Bool()
  }
  // Round-robin逻辑（参照DmaRequestArbiter）
}
```

- [ ] **Step 2: 编写cocotb测试**

3个用例：test_single_request, test_round_robin, test_grant_routing

- [ ] **Step 3: 添加Verilog生成，编译，运行测试**

- [ ] **Step 4: 提交**

```bash
git add rtl/src/main/scala/pllu/soc/PlluL2Bridge.scala test/cocotb_tests/test_pllu_l2_bridge.py
git commit -m "feat(rtl): PlluL2Bridge — round-robin L2仲裁器 + cocotb测试"
```

---

### Task 6: PlluUnit + PlluCluster + PlluTileTop L2集成

**Files:**
- Modify: `rtl/src/main/scala/pllu/PlluUnit.scala`
- Modify: `rtl/src/main/scala/pllu/PlluCluster.scala`
- Modify: `rtl/src/main/scala/pllu/soc/PlluTileTop.scala`
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala`

- [ ] **Step 1: PlluUnit添加L2端口**

读取PlluUnit.scala，添加：
- IO: l2Req/l2Wr/l2Addr(23)/l2WrData(128)/l2RdData(128)/l2Grant
- 连线: seq.io.l2 → 外部L2端口
- L2 done信号: 当l2Grant为真时生成done（L2Sram是单周期grant）

- [ ] **Step 2: PlluCluster添加L2 Vec透传**

读取PlluCluster.scala，添加：
- IO: l2Req/l2Wr/l2Addr/l2WrData/l2RdData/l2Grant 的 Vec(N) 形式
- 连线: 每个plluUnit的L2端口 ↔ 外部Vec(i)

- [ ] **Step 3: PlluTileTop例化PlluL2Bridge并连线**

读取PlluTileTop.scala：
- 例化PlluL2Bridge
- PlluCluster.l2Ports → PlluL2Bridge输入
- PlluL2Bridge输出 → L2Sram.plluPort
- 移除plluPort的tie-off代码

- [ ] **Step 4: 编译验证**

Run: `cd /root/gaojian/working/pllu-chip/rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 5: 提交**

```bash
git add rtl/src/main/scala/pllu/PlluUnit.scala rtl/src/main/scala/pllu/PlluCluster.scala rtl/src/main/scala/pllu/soc/PlluTileTop.scala rtl/src/main/scala/pllu/GenerateVerilog.scala
git commit -m "feat(rtl): L2端口集成 — PlluUnit+PlluCluster+PlluTileTop+PlluL2Bridge连线"
```

---

### Task 7: PlluUnit L2集成cocotb测试

**Files:**
- Modify: `test/cocotb_tests/test_pllu_unit.py`

- [ ] **Step 1: 添加L2_LOAD_V集成测试**

```python
@cocotb.test()
async def test_l2_load_v_integrated(dut):
    """L2_LOAD_V微程序: stall→注入l2RdData→stall释放→验证"""
    await reset_dut(dut)
    program = [
        encode(Instruction(Opcode.L2_LOAD_V, dst=3, src1=0, imm=0)),
        encode(Instruction(Opcode.HALT)),
    ]
    await load_program(dut, program)
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    # 等待L2请求输出
    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_l2Req.value):
            break
    assert int(dut.io_l2Req.value) == 1
    assert int(dut.io_l2Wr.value) == 0  # 读操作

    # 注入L2 grant+rdData
    dut.io_l2Grant.value = 1
    dut.io_l2RdData.value = 0xDEADBEEF
    await RisingEdge(dut.clk)
    dut.io_l2Grant.value = 0

    for _ in range(20):
        await RisingEdge(dut.clk)
        if int(dut.io_halted.value):
            break
    assert int(dut.io_halted.value) == 1
```

- [ ] **Step 2: 添加L2_STORE_V集成测试**

验证l2Req=1, l2Wr=1, l2WrData有值。

- [ ] **Step 3: 运行PlluUnit全部测试**

Run: `cd /root/gaojian/working/pllu-chip/test/cocotb_tests && rm -rf sim_build && make SIM=icarus TOPLEVEL=PlluUnit MODULE=test_pllu_unit`
Expected: 20/20 PASS

- [ ] **Step 4: 提交**

```bash
git add test/cocotb_tests/test_pllu_unit.py
git commit -m "test(pllu): L2_LOAD_V/L2_STORE_V集成测试"
```

---

## Chunk 3: 文档更新 + 回归

### Task 8: 文档更新

**Files:**
- Modify: `docs/hardware_spec.md`
- Modify: `docs/dev_guide.md`
- Modify: `CLAUDE.md`

- [ ] **Step 1: 更新hardware_spec.md §3.2指令编码表**

在MOVE(0x05)后、MAC_START(0x08)前插入：
```
000110  L2_LOAD_V  dst,src1,imm   L1[R[dst]×16] ← L2[(R[src1]+sext(imm))×16]
                                  从L2读128-bit写入L1, Sequencer stall等完成
000111  L2_STORE_V src2,src1,imm  L2[(R[src1]+sext(imm))×16] ← L1[R[src2]×16]
                                  从L1读128-bit写入L2, Sequencer stall等完成
```

- [ ] **Step 2: 更新hardware_spec.md §2模块层次和§4接口**

在pllu_unit下添加l2_port描述。在§4添加L2直接访问接口信号。

- [ ] **Step 3: 更新hardware_spec.md指令总数**

全文搜索"40条"替换为"42条"。

- [ ] **Step 4: 更新dev_guide.md**

Step 1验收标准更新为42条指令。

- [ ] **Step 5: 更新CLAUDE.md**

ISA相关描述更新为42条。

- [ ] **Step 6: 提交**

```bash
git add docs/hardware_spec.md docs/dev_guide.md CLAUDE.md
git commit -m "docs: ISA 40→42条 — L2_LOAD_V/L2_STORE_V指令+接口文档"
```

---

### Task 9: 全量回归 + PROGRESS.md

- [ ] **Step 1: 运行ISA测试**

Run: `cd /root/gaojian/working/pllu-chip && python -m pytest sim/test/test_isa.py -v`

- [ ] **Step 2: 运行Sub5全部cocotb测试**

```bash
cd /root/gaojian/working/pllu-chip/test/cocotb_tests
rm -rf sim_build && make SIM=icarus TOPLEVEL=Sequencer MODULE=test_sequencer
rm -rf sim_build && make SIM=icarus TOPLEVEL=PlluUnit MODULE=test_pllu_unit
rm -rf sim_build && make SIM=icarus TOPLEVEL=PlluCluster MODULE=test_pllu_cluster
rm -rf sim_build && make SIM=icarus TOPLEVEL=PlluL2Bridge MODULE=test_pllu_l2_bridge
rm -rf sim_build && make SIM=icarus TOPLEVEL=PlluTileTop MODULE=test_tile_top
```

- [ ] **Step 3: 更新PROGRESS.md**

移除P2待解决问题。更新测试计数。

- [ ] **Step 4: 更新findings和methodology**

- [ ] **Step 5: 提交**

```bash
git add PROGRESS.md devlog/
git commit -m "docs: L2直接访问完成 — 42条ISA+PlluL2Bridge+全量回归PASS"
```

---

## 任务依赖关系

```
Task 1 (ISA编解码)
  → Task 2 (SeqDecode+SeqInterfaces)
  → Task 3 (Sequencer execute+stall)
  → Task 4 (Sequencer L2 cocotb测试)

Task 5 (PlluL2Bridge) — 与Task 2-4并行

Task 3 + Task 5
  → Task 6 (PlluUnit+Cluster+TileTop集成)
  → Task 7 (PlluUnit L2 cocotb测试)

Task 7
  → Task 8 (文档更新)
  → Task 9 (全量回归+收尾)
```
