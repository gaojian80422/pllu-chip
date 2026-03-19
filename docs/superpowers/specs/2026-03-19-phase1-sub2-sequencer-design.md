# Phase 1 Sub2: Sequencer + MsgInterface RTL 设计

> 控制单元 RTL 实现 — 2 级流水线 Sequencer（40 条指令）+ 消息接口 + 形式验证

---

## 1. 决策记录

| 决策项 | 选择 | 理由 |
|--------|------|------|
| 流水线架构 | 2 级（Fetch \| Decode+Execute） | 与硬件规格一致，频率可达 500MHz |
| 计算单元接口 | 独立接口束（Bundle per unit） | 零仲裁开销，多单元可并行 |
| 形式验证方式 | SpinalHDL 内联断言（GenerationFlags.formal） | 断言与代码共生，改代码时不会忘更新断言 |
| 文件拆分 | Sequencer 拆为 5 个文件 | 每文件 100-200 行，可独立测试 |

## 2. Sequencer 架构

### 2.1 流水线

```
Cycle N:   [Fetch inst@PC]       [Decode+Execute inst@PC-1]
Cycle N+1: [Fetch inst@PC+1]     [Decode+Execute inst@PC]

分支 penalty: 1 cycle bubble (flush fetch 阶段)
Stall: 冻结整个流水线 (fetch_enable=false, execute_enable=false, PC 不变)
```

**Fetch 阶段：**
- IRAM 256×32-bit（`Mem.readSync`）→ 1 周期延迟
- PC 递增：`next_pc = pc + 1`（无分支时）
- 分支冒险：分支/跳转执行后 → `flush_fetch = True` → 下拍 NOP

**Decode+Execute 阶段：**
- 指令解码：6-bit opcode → 操作类型 + 控制信号
- 寄存器文件读：`src1_val = regs(src1)`, `src2_val = regs(src2)`
- 执行：ALU 运算 / 计算单元触发 / stall 设置
- 寄存器文件写：`regs(dst) = result`

**Stall 条件：**
```
stalled = wait_msg | wait_barrier | send_busy | wait_done
when(stalled):
  fetch_enable  = False
  execute_enable = False
  pc 不变
唤醒: 外部信号 (msg_arrived / barrier_released / compute_done / send_space_available)
```

**分支 penalty：**
```
BRANCH / BRANCH_IF(taken) / LOOP_END(跳回) → flush_fetch = True → 1 bubble
LOOP_START → 无 penalty（顺序执行，只设置循环栈）
HALT → flush + halted = True
```

### 2.2 文件拆分

| 文件 | 职责 | 行数估算 |
|------|------|---------|
| SeqInterfaces.scala | 24 个外部接口束定义 | ~150 |
| SeqRegFile.scala | 16×16-bit 寄存器文件 (2R1W, R0=0) | ~40 |
| SeqLoopStack.scala | 3 级硬件循环栈 | ~80 |
| SeqDecode.scala | opcode → 控制信号解码 | ~200 |
| Sequencer.scala | 顶层流水线组装 + PC + stall | ~250 |

### 2.3 SeqRegFile

```
2 个异步读口: src1, src2 (组合逻辑)
1 个同步写口: dst (时钟沿写入)
R0 硬连线 0: 写 R0 忽略, 读 R0 返回 0
R1 = pllu_id (加载时由 RISC-V 写入)
R2 = current_position (每 token 由 RISC-V 更新)
R13-R15 = 循环计数器 (由 LoopStack 管理)
```

### 2.4 SeqLoopStack

```
3 级栈: 每级存 (loop_start_pc, counter_reg_index)
LOOP_START:
  - 找最内层空闲计数器 (R13→R14→R15)
  - 写 imm → 计数器寄存器
  - push (current_pc, counter_reg) 到栈
LOOP_END:
  - 读栈顶 (loop_pc, counter_reg)
  - counter -= 1
  - if counter > 0: pc = loop_pc, 保持栈
  - if counter == 0: pop 栈
  - 溢出(第4级 LOOP_START): 触发 error
```

### 2.5 SeqDecode — 40 条指令解码

按 opcode 分组，每组输出控制信号：

```
数据移动 (0x00-0x05):  reg_write_en, reg_write_src(imm/l1/reg), l1_read/write
计算触发 (0x08-0x0F):  mac_start/vec_start/lut_exec/reduce_start/pq_op
配置     (0x10-0x14):  config_write (route/lut/prec/msg/scale)
DMA      (0x18-0x1B):  dma_req/dma_2d/swap/dma_wait
同步     (0x1C-0x1F):  wait_done/wait_msg/barrier/send_msg → stall 设置
控制流   (0x20-0x24):  is_branch/is_loop/is_halt
寄存器算术 (0x28-0x2F): alu_op(add/sub/mul/shl/shr/and/or/cmp)
保留:                   error_illegal_inst = True, halt = True
```

## 3. 接口束定义

### 3.1 计算单元接口

```scala
case class MacInterface(cfg: PlluConfig) extends Bundle {
  val start       = out Bool()
  val mode        = out UInt(2 bits)
  val accum       = out Bool()
  val outputMode  = out Bool()
  val weightAddr  = out UInt(16 bits)
  val inputAddr   = out UInt(16 bits)
  val kCount      = out UInt(14 bits)
  val scaleLoad   = out Bool()
  val scaleAddr   = out UInt(16 bits)
  val done        = in  Bool()
  val busy        = in  Bool()
}

case class VecInterface(cfg: PlluConfig) extends Bundle {
  val start    = out Bool()
  val opcode   = out UInt(4 bits)
  val laneMask = out Bits(8 bits)
  val outAddr  = out UInt(16 bits)
  val aAddr    = out UInt(16 bits)
  val bAddr    = out UInt(16 bits)
  val done     = in  Bool()
}

case class LutInterface(cfg: PlluConfig) extends Bundle {
  val exec      = out Bool()
  val load      = out Bool()
  val inAddr    = out UInt(16 bits)
  val outAddr   = out UInt(16 bits)
  val count     = out UInt(8 bits)
  val loadAddr  = out UInt(16 bits)
  val loadCount = out UInt(8 bits)
  val done      = in  Bool()
}

case class ReduceInterface(cfg: PlluConfig) extends Bundle {
  val start   = out Bool()
  val op      = out UInt(3 bits)
  val length  = out UInt(4 bits)
  val srcAddr = out UInt(16 bits)
  val dstReg  = out UInt(4 bits)
  val result  = in  Bits(32 bits)
  val done    = in  Bool()
}

case class PqInterface() extends Bundle {
  val push      = out Bool()
  val pop       = out Bool()
  val reset     = out Bool()
  val pushAddr  = out UInt(16 bits)
  val pushIndex = out UInt(16 bits)
  val resetK    = out UInt(3 bits)
  val popValue  = in  Bits(16 bits)
  val popIndex  = in  Bits(16 bits)
  val done      = in  Bool()
}
```

### 3.2 存储/DMA 接口

```scala
case class DmaInterface() extends Bundle {
  val req       = out Bool()
  val req2d     = out Bool()
  val waitDma   = out Bool()
  val swap      = out Bool()
  val srcOffset = out UInt(16 bits)
  val dstAddr   = out UInt(16 bits)
  val length    = out UInt(10 bits)
  val baseSel   = out UInt(2 bits)
  val direction = out UInt(2 bits)
  val dst2dVal  = out UInt(16 bits)
  val imm2d     = out UInt(14 bits)
  val done      = in  Bool()
}

case class L1Interface() extends Bundle {
  val readWord  = out Bool()
  val writeWord = out Bool()
  val readVec   = out Bool()
  val addr      = out UInt(16 bits)
  val wdata     = out UInt(16 bits)
  val rdata     = in  UInt(16 bits)
  val vecData   = in  UInt(16 bits)
}
```

### 3.3 同步/消息/配置接口

```scala
case class MsgSendInterface() extends Bundle {
  val send    = out Bool()
  val srcAddr = out UInt(16 bits)
  val length  = out UInt(16 bits)
  val target  = out UInt(6 bits)
  val msgType = out UInt(3 bits)
  val success = in  Bool()
  val done    = in  Bool()
}

case class SyncInterface() extends Bundle {
  val waitDone       = out Bool()
  val waitDoneMask   = out Bits(4 bits)
  val waitMsg        = out Bool()
  val waitMsgType    = out UInt(3 bits)
  val barrier        = out Bool()
  val barrierImm     = out UInt(14 bits)
  val msgArrived     = in  Bool()
  val barrierReleased = in  Bool()
  val computeDone    = in  Bits(4 bits)
}

case class ConfigInterface() extends Bundle {
  val setRoute    = out Bool()
  val setLut      = out Bool()
  val setPrec     = out Bool()
  val configMsg   = out Bool()
  val macSetScale = out Bool()
  val routeVal    = out Bits(8 bits)
  val lutAddr     = out UInt(16 bits)
  val lutCount    = out UInt(14 bits)
  val precVal     = out UInt(2 bits)
  val msgConfig   = out UInt(16 bits)
  val msgEntry    = out UInt(3 bits)
  val scaleAddr   = out UInt(16 bits)
}
```

## 4. MsgInterface 设计

### 4.1 端口

```
本地发送 (Sequencer → MsgInterface):
  send_req, send_addr[15:0], send_length[15:0], send_target[5:0], send_type[2:0]
  send_ack, send_busy

4 个邻居端口 (→ Mesh):
  tx_port[0..3]: valid, data[143:0], ready    // 144-bit flit
  rx_port[0..3]: valid, data[143:0], ready

本地接收 (→ Sequencer):
  rx_msg_valid, rx_msg_type[2:0], rx_msg_data[127:0], rx_msg_ack

路由配置:
  route_wr, route_entry[2:0], route_config[15:0]

L1 读 (发送 payload):
  l1_rd_req, l1_rd_addr[15:0], l1_rd_data[127:0], l1_rd_grant

错误:
  error_route_fail
```

### 4.2 内部结构

**路由表:** 8 条目寄存器阵列
```
match_type[2:0] + match_id[5:0] + output_port[2:0] + enable
查询: 遍历 8 条目，找第一个 enable && type 匹配 && id 匹配的条目
```

**发送 FSM:**
```
IDLE → ROUTE_LOOKUP → L1_READ → TX_ENQUEUE → DONE
  ROUTE_LOOKUP: 1 周期，组合逻辑遍历路由表
  L1_READ: 发 l1_rd_req，等 l1_rd_grant（通过 L1 时隙调度）
  TX_ENQUEUE: 打包 header + payload → TX FIFO[port]
  路由未命中 → error_route_fail → IDLE
```

**TX FIFO:** 4 端口 × 4 深度，标准同步 FIFO
**RX 缓冲:** 共享 4 深度，按 msg_type 匹配检索

### 4.3 文件拆分

| 文件 | 职责 |
|------|------|
| MsgFifo.scala | 通用同步 FIFO（可配置宽度/深度），TX 和 RX 复用 |
| MsgInterface.scala | 顶层：路由表 + 发送 FSM + 接收逻辑 + 错误检测 |

## 5. 形式验证

### 5.1 Sequencer 断言（内联 GenerationFlags.formal）

```scala
// PC 安全
assert(pc < cfg.iramDepth)

// 循环栈安全
assert(loopStackDepth <= 3)

// HALT 后不 fetch
when(halted) { assert(!fetchEnable) }

// stall 期间 PC 不变
when(stalled) { assert(stable(pc)) }

// 分支后必有 bubble
when(past(isBranch) && past(!stalled)) { assert(flushFetch) }

// 寄存器 R0 恒为 0
assert(regFile.io.rdata1 === 0 || regFile.io.raddr1 =/= 0)
```

### 5.2 MsgInterface 断言

```scala
// TX FIFO 不溢出
for (i <- 0 until 4) {
  assert(txFifo(i).count <= txFifoDepth)
}

// RX 缓冲不溢出
assert(rxBuffer.count <= rxBufferDepth)

// 路由失败必置 error
when(routeLookupDone && !routeHit) { assert(io.error_route_fail) }

// send_ack 和 send_busy 互斥
assert(!(io.send_ack && io.send_busy))
```

### 5.3 SymbiYosys 配置

```
# test/formal/sequencer_fsm.sby
[tasks]
bmc         # 有界模型检查 (100 cycles)
cover       # 覆盖率目标

[options]
bmc: mode bmc
bmc: depth 100
cover: mode cover

[engines]
smtbmc z3

[script]
read -formal rtl/gen/Sequencer.v
prep -top Sequencer

[files]
rtl/gen/Sequencer.v
```

## 6. cocotb 验证

### 6.1 测试矩阵

| 测试文件 | 用例数 | 内容 |
|---------|--------|------|
| test_seq_regfile.py | 4 | R0=0、读写、R13-R15 循环计数器 |
| test_seq_loopstack.py | 5 | 1/2/3 级嵌套、溢出错误、LOOP_END 退出 |
| test_seq_decode.py | 8 | 各组指令解码正确性 |
| test_sequencer.py | 46 | 40 条指令 + 流水线特性 + 集成微程序 |
| test_msg_fifo.py | 4 | FIFO push/pop/full/empty |
| test_msg_interface.py | 11 | 路由/发送/接收/FIFO 边界/vs 仿真器 |
| **合计** | **~78** | |

### 6.2 Python 仿真器对比策略

```python
async def compare_sequencer_with_sim(dut, program, max_cycles=1000):
    """RTL vs sim.sequencer.Sequencer 逐步对比

    注意: RTL 有 1 拍 fetch 延迟，仿真器无流水线。
    策略: 比较每条指令执行后的寄存器文件状态（而非逐拍 PC）。
    """
    sim = Sequencer()
    sim.load_program(program)
    # RTL 加载微程序
    await load_iram(dut, program)
    # 启动
    dut.io_start.value = 1
    await RisingEdge(dut.clk)
    dut.io_start.value = 0

    while not sim.halted:
        sim.step()
        # 等 RTL 执行到相同指令（可能多等 1-2 拍因为分支 bubble）
        await wait_for_instruction_done(dut)
        # 对比寄存器文件
        for r in range(1, 16):
            rtl_val = read_reg(dut, r)
            sim_val = sim.regs[r]
            assert rtl_val == sim_val, f"R{r}: RTL={rtl_val}, SIM={sim_val}"
```

## 7. 实施顺序

```
T1: SeqInterfaces.scala — 接口束 (编译验证)
T2: SeqRegFile.scala + cocotb
T3: SeqLoopStack.scala + cocotb + 形式验证
T4: SeqDecode.scala + cocotb
T5: Sequencer.scala — 顶层流水线 + 40 条指令 cocotb
T6: MsgFifo.scala + cocotb + 形式验证
T7: MsgInterface.scala + cocotb + 形式验证
T8: 集成测试 — Sequencer + 计算单元微程序
T9: SymbiYosys 集成 — .sby 配置 + 运行形式验证
```

## 8. 验收标准

- [ ] Sequencer 40 条指令 cocotb 逐条 vs Python 仿真器
- [ ] 3 级嵌套循环 150 次计数正确
- [ ] 分支 penalty 1 cycle 验证
- [ ] stall/resume 机制 (WAIT_MSG/BARRIER/SEND_BUSY)
- [ ] MsgInterface 发送/接收/路由 vs Python 仿真器
- [ ] 形式验证: PC < 256, 循环栈 ≤ 3, HALT 后不 fetch, FIFO 不溢出
- [ ] SymbiYosys BMC 100 cycles PASS
- [ ] 集成微程序 (GEMM) 端到端 vs 仿真器
- [ ] Python 仿真器 278 tests 未受影响
