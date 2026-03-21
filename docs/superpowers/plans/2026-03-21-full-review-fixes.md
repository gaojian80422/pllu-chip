# 全仓库审查问题修复计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 修复全仓库代码审查发现的 4 P0 + 7 P1 + 10 P2 + 5 P3 共 26 个问题

**Architecture:** 按子系统分为 5 个独立 Chunk，可并行执行。每个 Chunk 修改不同文件集，互不冲突。Chunk 完成后统一重新生成 Verilog + 跑全量回归。

**Tech Stack:** SpinalHDL (Scala 2.12), Python 3.10+, cocotb, SymbiYosys BMC

---

## 文件变更总览

| Chunk | 修改文件 | 新增文件 |
|-------|---------|---------|
| A: L2数据路径 | SeqInterfaces.scala, Sequencer.scala, L1Sram.scala, PlluUnit.scala, PlluTileTop.scala, sim/sequencer.py | 无 |
| B: 消息系统 | PlluUnit.scala, MsgInterface.scala | 无 |
| C: 计算精度 | ReduceUnit.scala, VecAlu.scala, sim/vec.py | 无 |
| D: SoC集成 | PlluTileTop.scala, DmaController.scala, PlluUnit.scala, L2Sram.scala, MsgInterface.scala, GlobalCtrl.scala | 无 |
| E: 文档 | docs/hardware_spec.md | 无 |

**注意**: PlluUnit.scala 被 A/B/D 三个 Chunk 修改，需要串行或仔细合并。建议执行顺序: A → B → D（对 PlluUnit 的修改），C 和 E 可完全并行。

---

## Chunk A: L2 数据路径修复 (P0#1,#2,#3 + P1#5)

### Task A1: L1Sram 添加 128-bit Sequencer 向量读写端口

**Files:**
- Modify: `rtl/src/main/scala/pllu/L1Sram.scala` — 添加 seqRdVec(128-bit输出) + seqWrVec(128-bit写入)

- [ ] **Step 1: L1Sram IO 添加 128-bit 向量端口**

在 L1Sram IO bundle 中添加:
```scala
val seqRdVec    = out Bits(128 bits)   // Sequencer 128-bit向量读（用于L2_STORE_V）
val seqWrVec    = in  Bool()           // Sequencer 128-bit向量写请求（用于L2_LOAD_V）
val seqWrVecData = in Bits(128 bits)   // Sequencer 128-bit向量写数据
```

- [ ] **Step 2: 实现 128-bit 读**

在 L1Sram 中 `io.seqRdData` 赋值附近添加:
```scala
// 128-bit 向量读: 暴露完整的 sramRdData（slot 6 读取后下一拍有效）
io.seqRdVec := sramRdData
```

- [ ] **Step 3: 实现 128-bit 写**

在 seqRmwPending 逻辑附近添加向量写路径:
```scala
// 128-bit 向量写: L2_LOAD_V 完成后整体写入（slot 6）
when(io.seqWrVec && seqGrant) {
  sramAddr   := mapAddr(io.seqAddr, isDma = false)
  sramWrEn   := True
  sramWrData := io.seqWrVecData
}
```

### Task A2: SeqInterfaces + Sequencer 修复 L2 数据路径

**Files:**
- Modify: `rtl/src/main/scala/pllu/SeqInterfaces.scala:78-86` — L1Interface 扩展
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala` — L2_STORE_V/L2_LOAD_V 修复

- [ ] **Step 1: L1Interface 添加 128-bit 字段**

```scala
case class L1Interface() extends Bundle {
  val readWord   = out Bool()
  val writeWord  = out Bool()
  val readVec    = out Bool()
  val writeVec   = out Bool()           // 新增: 128-bit向量写
  val addr       = out UInt(16 bits)
  val wdata      = out SInt(16 bits)
  val rdata      = in  SInt(16 bits)
  val vecData    = in  SInt(16 bits)
  val vecRd128   = in  Bits(128 bits)   // 新增: 128-bit向量读数据
  val vecWr128   = out Bits(128 bits)   // 新增: 128-bit向量写数据
}
```

- [ ] **Step 2: Sequencer 添加默认值和锁存寄存器**

在默认值区域添加:
```scala
io.l1.writeVec := False
io.l1.vecWr128 := B(0, 128 bits)
```

添加L2写数据锁存寄存器:
```scala
val l2WrDataReg = Reg(Bits(128 bits)) init(0)
```

- [ ] **Step 3: 修复 L2_STORE_V — 锁存 128-bit 写数据**

在 L2_STORE_V 执行块中（原有 `io.l1.readVec := True` 之后），利用 stall 机制:
- 执行周期: 设置 readVec=True 读 L1，进入 stall
- stall 第一拍: L1 readSync 数据到达 vecRd128，锁存到 l2WrDataReg
- stall 后续: 持续驱动 io.l2.wrData := l2WrDataReg

修改 stallWait===5 分支:
```scala
is(5) {
  // stall期间持续驱动L2请求信号
  io.l2.req  := l2ReqReg
  io.l2.wr   := l2WrReg
  io.l2.addr := l2AddrReg
  io.l2.wrData := l2WrDataReg  // 使用锁存的128-bit数据

  // L2_STORE_V: stall第一拍锁存L1读出的128-bit数据
  when(l2WrReg && !l2WrDataLatched) {
    l2WrDataReg     := io.l1.vecRd128
    l2WrDataLatched := True
  }

  when(io.l2.done) {
    l2ReqReg := False
    stallWait := 0
    l2WrDataLatched := False
    when(l2PendingL1Write) {
      // L2_LOAD_V完成: 128-bit 向量写入 L1
      io.l1.writeVec := True
      io.l1.addr     := l2L1AddrReg
      io.l1.vecWr128 := io.l2.rdData
      l2PendingL1Write := False
    }
  }
}
```

添加新寄存器:
```scala
val l2WrDataLatched = Reg(Bool()) init(False)
```

### Task A3: PlluUnit 连线更新

**Files:**
- Modify: `rtl/src/main/scala/pllu/PlluUnit.scala`

- [ ] **Step 1: 连接新的 L1↔Sequencer 128-bit 端口**

在 L1 Sram 连线区域添加:
```scala
// Sequencer 128-bit 向量读写
l1Sram.io.seqWrVec     := seq.io.l1.writeVec
l1Sram.io.seqWrVecData := seq.io.l1.vecWr128
seq.io.l1.vecRd128     := l1Sram.io.seqRdVec
```

### Task A4: PlluTileTop L2 仲裁 — 替换为 PlluL2Bridge

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/PlluTileTop.scala:533-552`

- [ ] **Step 1: 用 PlluL2Bridge 替换手写仲裁**

删除原有的 for 循环仲裁（第533-552行），替换为:
```scala
// L2 PLLU 端口仲裁: 使用 PlluL2Bridge (round-robin)
val l2Bridge = PlluL2Bridge(cfg.numPllus)
for (i <- 0 until cfg.numPllus) {
  l2Bridge.io.plluReq(i)    := plluCluster.io.l2Req(i)
  l2Bridge.io.plluWr(i)     := plluCluster.io.l2Wr(i)
  l2Bridge.io.plluAddr(i)   := plluCluster.io.l2Addr(i)
  l2Bridge.io.plluWrData(i) := plluCluster.io.l2WrData(i)
  plluCluster.io.l2RdData(i) := l2Bridge.io.plluRdData(i)
  plluCluster.io.l2Done(i)   := l2Bridge.io.plluGrant(i)
}
l2Sram.io.plluReq    := l2Bridge.io.l2Req
l2Sram.io.plluWr     := l2Bridge.io.l2Wr
l2Sram.io.plluAddr   := l2Bridge.io.l2Addr
l2Sram.io.plluWrData := l2Bridge.io.l2WrData
l2Bridge.io.l2RdData := l2Sram.io.plluRdData
l2Bridge.io.l2Grant  := l2Sram.io.plluGrant
```

### Task A5: Python sim 添加 L2 stall

**Files:**
- Modify: `sim/sequencer.py:162-174`

- [ ] **Step 1: L2_LOAD_V/L2_STORE_V 执行后设置 stall**

```python
elif op == Opcode.L2_LOAD_V:
    cb = self.callbacks.get("l2_load_v")
    if cb:
        l1_addr = self._read_reg(dst) * 16
        l2_addr = (self._read_reg(src1) + sign_extend_14(imm)) * 16
        cb(l1_addr, l2_addr)
    self.stalled = True
    self.stall_reason = "l2_load_v"

elif op == Opcode.L2_STORE_V:
    cb = self.callbacks.get("l2_store_v")
    if cb:
        l1_addr = self._read_reg(src2) * 16
        l2_addr = (self._read_reg(src1) + sign_extend_14(imm)) * 16
        cb(l1_addr, l2_addr)
    self.stalled = True
    self.stall_reason = "l2_store_v"
```

- [ ] **Step A-验证: 重新生成 Verilog + cocotb + BMC**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog" && sbt "runMain pllu.GenerateVerilogFormal"
cd ../test/cocotb_tests && rm -rf sim_build && make TOPLEVEL=PlluUnit MODULE=test_pllu_unit SIM=icarus
cd ../.. && sby -f test/formal/pllu_unit.sby && sby -f test/formal/pllu_cluster.sby
python -m pytest sim/test/ -v --tb=short
```

- [ ] **Step A-提交**

---

## Chunk B: 消息系统修复 (P0#4 + P1#7)

### Task B1: 连接 rx_msg_ack 到 Sequencer WAIT_MSG 释放

**Files:**
- Modify: `rtl/src/main/scala/pllu/PlluUnit.scala:376`

- [ ] **Step 1: rx_msg_ack 在 WAIT_MSG 释放时置位**

```scala
// 消息接收确认: WAIT_MSG stall释放时弹出RX FIFO
// seq.io.sync.msgArrived && seq.io.stalled 说明正在等待消息
// 当消息到达导致 stall 释放时，确认该消息（弹出FIFO）
msgInterface.io.rx_msg_ack := msgInterface.io.rx_msg_valid && !seq.io.stalled
```

逻辑: 当 RX 有消息且 Sequencer 不再 stall（消息已被消费），弹出 FIFO。

### Task B2: 消息 payload 使用 L1 128-bit 读数据

**Files:**
- Modify: `rtl/src/main/scala/pllu/PlluUnit.scala:349-353`

- [ ] **Step 1: 使用 L1 128-bit 向量读数据作为 payload**

依赖 Chunk A 的 seqRdVec 端口:
```scala
// 消息payload: 使用L1 128-bit向量读端口（Sequencer发送前设置readVec读取srcAddr）
msgInterface.io.send_payload := l1Sram.io.seqRdVec
```

注意: 这仍然只发送 128-bit (1 flit)，完整的变长消息支持留待 Phase 2。

- [ ] **Step B-验证: cocotb 测试**

---

## Chunk C: 计算精度修复 (P1#6,#11 + P2#12)

### Task C1: ReduceUnit SUM 替换为 FP16 加法

**Files:**
- Modify: `rtl/src/main/scala/pllu/ReduceUnit.scala:142-161`

- [ ] **Step 1: 实现简化 FP16 加法器**

在 ReduceUnit 中添加 FP16 加法函数:
```scala
// 简化FP16加法: 提取指数和尾数，对齐后整数加，重新归一化
// 适用于SUM/PREFIX_SUM的8元素树形归约
def fp16Add(a: Bits, b: Bits): Bits = {
  val aSign = a(15)
  val bSign = b(15)
  val aExp  = a(14 downto 10).asUInt
  val bExp  = b(14 downto 10).asUInt
  val aMan  = Mux(aExp =/= 0, U"1" @@ a(9 downto 0).asUInt, U"0" @@ a(9 downto 0).asUInt)
  val bMan  = Mux(bExp =/= 0, U"1" @@ b(9 downto 0).asUInt, U"0" @@ b(9 downto 0).asUInt)

  // 指数对齐: 小指数的尾数右移
  val expDiff = (aExp.resize(6) -^ bExp.resize(6)).asSInt
  val aAligned = UInt(12 bits)
  val bAligned = UInt(12 bits)
  val maxExp   = UInt(5 bits)
  when(expDiff >= 0) {
    aAligned := aMan.resize(12)
    bAligned := (bMan >> expDiff.asUInt.resize(4)).resize(12)
    maxExp   := aExp
  } otherwise {
    aAligned := (aMan >> (-expDiff).asUInt.resize(4)).resize(12)
    bAligned := bMan.resize(12)
    maxExp   := bExp
  }

  // 符号处理: 同号加，异号减
  val aVal = Mux(aSign, (~aAligned + 1).resize(13), aAligned.resize(13))
  val bVal = Mux(bSign, (~bAligned + 1).resize(13), bAligned.resize(13))
  val sum  = (aVal.asSInt + bVal.asSInt)

  val resultSign = sum.msb
  val absSum     = Mux(resultSign, (-sum).asUInt, sum.asUInt).resize(12)

  // 归一化: 找到最高位1
  val resultExp = UInt(5 bits)
  val resultMan = UInt(10 bits)
  resultExp := maxExp
  resultMan := absSum(9 downto 0)

  when(absSum === 0) {
    resultExp := 0
    resultMan := 0
  }.elsewhen(absSum(11)) {
    resultExp := maxExp + 1
    resultMan := absSum(10 downto 1)
  }.elsewhen(!absSum(10)) {
    // 需要左移归一化
    resultExp := maxExp - 1
    resultMan := absSum(8 downto 0) @@ U(0, 1 bits)
  }.otherwise {
    resultMan := absSum(9 downto 0)
  }

  // 溢出/下溢保护
  val finalExp = Mux(resultExp >= 31, U(31, 5 bits), resultExp)
  val finalResult = resultSign ## finalExp.asBits ## resultMan.asBits
  finalResult
}
```

- [ ] **Step 2: 替换 SUM 树形累加**

将原有的整数加法替换为 fp16Add:
```scala
val sumL0 = Vec(Bits(16 bits), 4)
for (i <- 0 until 4) {
  sumL0(i) := fp16Add(sumElems(2 * i), sumElems(2 * i + 1))
}
val sumL1 = Vec(Bits(16 bits), 2)
for (i <- 0 until 2) {
  sumL1(i) := fp16Add(sumL0(2 * i), sumL0(2 * i + 1))
}
val sumResult = fp16Add(sumL1(0), sumL1(1))
```

PREFIX_SUM 同理替换。

### Task C2: VecAlu GATHER/SCATTER NaN 显式处理

**Files:**
- Modify: `rtl/src/main/scala/pllu/VecAlu.scala:69-84`

- [ ] **Step 1: fp16_to_index3 添加 NaN 检查**

```scala
def fp16_to_index3(v: Bits): UInt = {
  val sign = v(15)
  val exp  = v(14 downto 10).asUInt
  val man  = v(9 downto 0).asUInt
  val isNaN = (exp === 31) && (man =/= 0)
  val abs_val = v(14 downto 0).asUInt
  val idx = UInt(3 bits)
  idx := 0

  when(isNaN) {
    idx := 0  // NaN → 索引0（安全默认值）
  }.elsewhen(abs_val < U"15'h3C00") {
    idx := 0
  }
  // ... 其余不变
  idx
}
```

### Task C3: sim/vec.py 添加 lane_mask 支持

**Files:**
- Modify: `sim/vec.py:34-42`

- [ ] **Step 1: vec_execute 添加 lane_mask 参数**

```python
def vec_execute(op: int, a: np.ndarray, b: np.ndarray,
                lane_mask: int = 0xFF) -> np.ndarray:
    """执行VEC ALU操作
    Args:
        op: 操作码 (VecOp枚举值)
        a: 输入A, 8×FP16
        b: 输入B, 8×FP16
        lane_mask: 8-bit掩码, bit[i]=1表示lane i活跃(默认全活跃)
    """
    result = _vec_compute(op, a, b)  # 原有计算逻辑
    # 应用lane掩码
    for i in range(8):
        if not (lane_mask & (1 << i)):
            result[i] = np.float16(0.0)
    return result
```

- [ ] **Step C-验证**

---

## Chunk D: SoC 集成修复 (P1#9,#10 + P2#13-17,#20,#21)

### Task D1: DmaController 添加超时机制

**Files:**
- Modify: `rtl/src/main/scala/pllu/DmaController.scala`

- [ ] **Step 1: 添加超时计数器**

在 TRANSFER 状态中添加:
```scala
val timeoutCtr = Reg(UInt(16 bits)) init(0)
val timeoutFlag = Reg(Bool()) init(False)

// 在TRANSFER状态计数，grant时重置
when(state === DmaState.TRANSFER) {
  timeoutCtr := timeoutCtr + 1
  when(io.l1Grant || io.dramGrant) {
    timeoutCtr := 0
  }
  when(timeoutCtr === U(0xFFFF)) {
    timeoutFlag := True
    // 强制完成当前传输，防止永久挂起
    state := DmaState.DONE
  }
}

// 暴露到IO
io.timeoutError := timeoutFlag
```

### Task D2: PlluUnit 连接调试 L1 读端口

**Files:**
- Modify: `rtl/src/main/scala/pllu/PlluUnit.scala:312-314`

- [ ] **Step 1: 连接 debug L1 读**

```scala
// Debug端口 (slot 7): 调试桥读L1
l1Sram.io.dbgRdReq  := False
l1Sram.io.dbgRdAddr := io.debugAddr.resize(cfg.l1AddrWidth)

// 在调试读逻辑中添加 L1 读取
// 地址 0x88: 读 L1 数据（通过 dbgRdAddr = 之前写入的 0x80 地址）
```

在调试读 switch 中添加:
```scala
is(U"8'h88") {
  l1Sram.io.dbgRdReq := True
  l1Sram.io.dbgRdAddr := iramAddrReg.resize(cfg.l1AddrWidth)
  dbgRdData := l1Sram.io.dbgRdData.resize(32)
}
```

### Task D3: L2Sram RISC-V 饥饿防护

**Files:**
- Modify: `rtl/src/main/scala/pllu/L2Sram.scala:52-60`

- [ ] **Step 1: 添加 RISC-V 饥饿计数器**

```scala
val rvStarveCtr = Reg(UInt(8 bits)) init(0)
val forceRvGrant = rvStarveCtr >= 200  // 200周期未获grant时强制授权

when(io.rvReq && !rvGrantSig) {
  rvStarveCtr := rvStarveCtr + 1
} otherwise {
  rvStarveCtr := 0
}

// 修改优先级: 饥饿时强制RV优先
val dmaGrantSig  = io.dmaReq && !forceRvGrant
val plluGrantSig = io.plluReq && !io.dmaReq && !forceRvGrant
val rvGrantSig   = io.rvReq && (!io.dmaReq && !io.plluReq || forceRvGrant)
```

### Task D4: DmaController baseSel 显式枚举

**Files:**
- Modify: `rtl/src/main/scala/pllu/DmaController.scala:186-222`

- [ ] **Step 1: 替换 when/otherwise 为 switch**

```scala
switch(desc.baseSel) {
  is(U"2'b00") { dramAddrReg := baseRegs(0) + srcOff16 }
  is(U"2'b01") { dramAddrReg := baseRegs(1) + srcOff16 }
  is(U"2'b10") { dramAddrReg := baseRegs(2) + srcOff16 }
  is(U"2'b11") { dramAddrReg := srcOff16 }  // L2_DIRECT
}
```

### Task D5: PlluUnit stop 端口完善

**Files:**
- Modify: `rtl/src/main/scala/pllu/PlluUnit.scala:558-562`

- [ ] **Step 1: 透传 stop 到 Sequencer**

当前 Sequencer 无 stop 端口，通过 debugHalt 间接停止。改为在 Sequencer 中检查:

在 PlluUnit stop 逻辑中，改为更直接的方式:
```scala
when(io.stop) {
  debugHalt := True
  // 同时清除running状态，防止重新启动
}
```

注: Sequencer stop 端口的真正实现需要修改 Sequencer FSM，留待 Phase 2。当前方案已足够。

### Task D6: Watchdog timeout 连接

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/PlluTileTop.scala:447-448`

- [ ] **Step 1: 连接 Watchdog timeout 到中断**

```scala
watchdog.io.reload := globalCtrl.io.wdtReload
// Watchdog timeout → 中断源（而非直接复位，由软件决定响应）
// 将 timeout 信号接入中断控制器的保留位
```

在中断源 Cat 中将 bit 4 从 False 改为:
```scala
watchdog.io.timeout,  // bit 4: Watchdog超时告警
```

### Task D7: BarrierTree reset 暴露给 GlobalCtrl

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/PlluTileTop.scala:431-432`
- Modify: `rtl/src/main/scala/pllu/soc/GlobalCtrl.scala` — 添加 barrierReset 输出

- [ ] **Step 1: GlobalCtrl 添加 barrierReset 寄存器**

在 GlobalCtrl 中添加 MMIO 可写的 barrierReset 位:
```scala
val barrierResetReg = Reg(Bool()) init(False)
io.barrierReset := barrierResetReg
// 写后自动清零（单周期脉冲）
when(barrierResetReg) { barrierResetReg := False }
```

- [ ] **Step 2: PlluTileTop 连接**

```scala
plluCluster.io.barrierReset := globalCtrl.io.barrierReset
```

### Task D8: MsgInterface RX FIFO 深度增大

**Files:**
- Modify: `rtl/src/main/scala/pllu/MsgInterface.scala:92`

- [ ] **Step 1: rxFifo 深度从 4 改为 8**

```scala
val rxFifo = MsgFifo(FLIT_WIDTH, 8)  // 8深度，支持更多并发消息
```

### Task D9: SeqRegFile 写 R0 告警

**Files:**
- Modify: `rtl/src/main/scala/pllu/SeqRegFile.scala`

- [ ] **Step 1: 不需要修改** — R0 写入静默丢弃是标准 RISC 设计（RISC-V 也是如此）。这不是 bug，是正确行为。标注为 won't fix。

- [ ] **Step D-验证: Verilog + cocotb + BMC**

---

## Chunk E: 文档修正 (P1#8 + P2#19 + P3#22-26)

### Task E1: hardware_spec.md 保留字段修正

**Files:**
- Modify: `docs/hardware_spec.md`

- [ ] **Step 1: 修正保留字段列表**

将第174行的:
```
保留: 0x06-0x07, 0x15-0x17, 0x25-0x27, 0x30-0x3F
```
改为:
```
保留: 0x15-0x17, 0x25-0x27, 0x30-0x3F
```
（0x06=L2_LOAD_V, 0x07=L2_STORE_V 已分配）

### Task E2: DMA_REQ_2D imm 字段补充说明

- [ ] **Step 1: 补充 imm 字段编码**

在 DMA_REQ_2D 指令说明处添加:
```
imm[6:0] = 行数(1-128)
imm[13:7] = 保留(必须为0)
R[dst]: [15:8]=行宽(字节), [7:0]=源步长(16B单位)
```

### Task E3: P3 观察项文档化

- [ ] **Step 1: 在 hardware_spec.md 相关章节添加注释**

1. LOOP_START: "imm 应为正数(0-16383)，负值行为未定义"
2. BRANCH: "分支目标自动环绕(wrap @ IRAM_DEPTH)"
3. FP16 累加: "应用需通过 scale factor 控制避免溢出"
4. REDUCE: "PREFIX_SUM 输出中超过 length 的元素值未定义"

- [ ] **Step E-提交**

---

## 最终验证 (所有 Chunk 完成后)

- [ ] **全量 Verilog 重新生成**
- [ ] **全量 cocotb 回归**
- [ ] **全量 BMC 回归**
- [ ] **全量 Python sim 回归**
- [ ] **更新 PROGRESS.md**
