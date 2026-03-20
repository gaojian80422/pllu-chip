# Phase 1 Sub5: 顶层集成设计

> 日期: 2026-03-20 | 状态: 已批准

## 概述

Sub5是Phase 1的最后一步，将Sub1-Sub4完成的30个RTL模块组装成完整芯片。自底向上：PlluUnit → MeshInterconnect → PlluCluster → PlluTileTop，每层配cocotb测试。

## 关键决策

| 决策 | 选择 | 理由 |
|------|------|------|
| 范围 | 4模块统一做，每个配cocotb测试 | — |
| L1 Scheduler | 沿用L1Sram内置调度，不拆分 | hardware_spec §2中l1_scheduler列为独立模块，Sub1实现时已集成到L1Sram内部（含slotCounter+mux），经cocotb+BMC验证。拆分不带来额外可测试性或可复用性收益，且引入模块间时序协调风险 |
| MeshInterconnect | 纯连线模块，路由在MsgInterface内 | 与仿真器模型一致 |
| Sequencer回调 | 直接输出控制信号，PlluUnit做连线 | SeqDecode已有，加Controller无收益 |
| PLL/pad_ring | 不纳入RTL，顶层暴露3个时钟输入 | 模拟IP无仿真价值 |
| PlluUnit测试 | 混合：冒烟+微程序驱动 | 子模块已单元测试过 |
| 仿真规模 | 全部用sim配置（4 PLLU, 2×2） | 足够覆盖Mesh/Barrier |
| 实现路径 | 方案一：自底向上 | 与Sub1-Sub4成功模式一致 |

## 模块1: PlluUnit（单PLLU集成）

### 职责

将13个子模块连接成一个完整的可编程处理单元，Sequencer通过控制信号驱动所有计算/存储/通信模块。

### 子模块例化

```
PlluUnit(config: PlluConfig, plluId: Int)
├── sequencer        (Sequencer)        — 指令执行引擎
├── macArray         (MacArray)         — 8×8脉动阵列
├── vecAlu           (VecAlu)           — 8-lane向量ALU
├── lutUnit          (LutUnit)          — 256条目LUT
├── reduceUnit       (ReduceUnit)       — 归约单元
├── feedbackMux      (FeedbackMux)      — 4:4反馈总线
├── priorityQueue    (PriorityQueue)    — top-k队列
├── l1Sram           (L1Sram)           — 64KB含时隙调度
├── msgInterface     (MsgInterface)     — 4端口消息
└── plluDebugBridge  (PlluDebugBridge)  — 调试桥(可选，hasDebug)
```

### 外部IO

```scala
class PlluUnitIO(config: PlluConfig) extends Bundle {
  // RISC-V MMIO控制（AxiLite4 slave）
  val axiSlave = slave(AxiLite4(AxiLite4Config(addressWidth=12, dataWidth=32)))

  // DMA端口（连接DmaController）
  val dmaReq    = master(Stream(DmaRequest(config)))   // PLLU发出DMA请求
  val dmaL1Port = slave(L1DmaPort(config))             // DMA读写L1

  // 消息端口（4方向，连接MeshInterconnect）
  val msgPorts  = Vec(master(MsgPort(config)), 4)  // N/S/E/W

  // Barrier（连接BarrierTree）
  val barrierReq  = out Bool()
  val barrierDone = in Bool()

  // 注：hardware_spec §4.6定义L2有plluPort(Port 2)供PLLU直接读写，
  // 主要用于MoE数据流(dispatch/combine)。Phase 1 Sub5暂不连接此端口，
  // 原因：(1)当前无MoE RTL测试用例，(2)64个PLLU共享单一plluPort需要
  // 额外仲裁器(Mesh-L2桥)，复杂度高。所有PLLU↔L2数据流通过DMA完成。
  // L2Sram的plluPort在PlluTileTop中tie-off(req=false)。
  // Phase 2实现MoE时再补充Mesh-L2桥。

  // 调试（可选）— PlluDebugBridge作为AXI到调试信号的桥
  // 内部连接Sequencer的debug信号（halt/step/breakpoint/pc/regs/perfCtrs）
  val debug = if(config.hasDebug) slave(PlluDebugPort()) else null

  // 状态
  val busy   = out Bool()
  val halted = out Bool()
  val error  = out UInt(8 bits)
}
```

### 核心连线（Sequencer → 子模块）

Sequencer decode输出的控制信号直接驱动各单元：
- `seq.io.macStart` → `macArray.io.start`（权重地址、激活地址、K迭代数）
- `seq.io.macConfig` → `macArray.io.config`（精度、累加模式）
- `seq.io.vecOp` → `vecAlu.io.trigger`（操作码、地址）
- `seq.io.lutExec` → `lutUnit.io.trigger`（输入地址、count）
- `seq.io.reduceOp` → `reduceUnit.io.trigger`（操作码、输入长度）
- `seq.io.pqPush/Pop/Reset` → `priorityQueue.io`
- `seq.io.setRoute` → `feedbackMux.io.config`
- `seq.io.setLut` → `lutUnit.io.loadTable`
- `seq.io.swapBuffer` → `l1Sram.io.swap`（双缓冲切换脉冲）
- `seq.io.dmaReq` → 转发到外部 `io.dmaReq`
- `seq.io.msgSend` → `msgInterface.io.send`
- `seq.io.barrierReq` → 外部 `io.barrierReq`

各单元完成信号反馈Sequencer：
- `macArray.io.done` → `seq.io.macDone`
- `vecAlu.io.done` → `seq.io.vecDone`
- `lutUnit.io.done` → `seq.io.lutDone`
- 以此类推

### L1 SRAM访问调度

L1Sram已内置8周期时隙调度（slotCounter 0-7循环），各请求者连接到L1Sram的固定端口：

```
时隙分配（L1Sram内部已实现）:
  slot 0,4 = MAC读激活    → l1Sram.io.macRdReq/macRdAddr/macRdData
  slot 1,2 = MAC读权重    → 同上（MAC端口时分复用）
  slot 3,5,6 = DMA读写   → l1Sram.io.dmaReq/dmaAddr/dmaWrData/dmaRdData
  slot 6 = Sequencer读写  → l1Sram.io.seqRdReq/seqWrReq/seqAddr (与DMA slot 6共享)
  slot 7 = 调试只读       → l1Sram.io.dbgRdReq/dbgRdAddr/dbgRdData
```

**PlluUnit的连线职责**：
- MacArray的weights/activations输入 ← PlluUnit从L1 macRd端口读出的数据路由
- VEC/LUT/Reduce的L1访问通过Sequencer端口（slot 6）串行进行
  - Sequencer是顺序处理器，同一时刻只有一个计算指令在执行
  - 计算单元的L1地址由Sequencer decode产生，通过seqAddr驱动
- DMA通过外部`io.dmaL1Port`转接到L1的dma端口
- 调试通过debug端口（PlluDebugBridge → L1 dbg端口）

**Stall机制**：
- 当计算单元需要L1数据但对应时隙未到时，L1不返回grant
- 各计算单元通过done信号反馈Sequencer，未done时Sequencer自然stall（等待done）
- 这确保了L1时隙调度不会导致数据竞争

### 反馈总线

FeedbackMux的4个输入来自MAC/VEC/LUT/Reduce的输出，4个输出连到它们的输入。SET_ROUTE指令配置路由矩阵。

## 模块2: MeshInterconnect（8×8网格连线）

### 职责

纯连线模块，把N个PlluUnit的4方向消息端口按2D网格拓扑对接。无路由逻辑、无仲裁、无缓冲。

### 连线规则

```
参数化: meshRows × meshCols = numPllus
  sim:  2×2=4
  fpga: 2×4=8
  asic: 8×8=64

对于 pllu[row][col]:
  pllu[row][col].south  ↔  pllu[row+1][col].north
  pllu[row][col].east   ↔  pllu[row][col+1].west

边界端口: valid=false, ready=true, data=0（吸收，不死锁，无X态传播）
```

约50行Scala，路由逻辑全在各PLLU的MsgInterface内完成。

## 模块3: PlluCluster（PLLU集群）

### 职责

例化N个PlluUnit + MeshInterconnect + BarrierTree，对外暴露统一接口。

### 结构

```
PlluCluster(config: PlluConfig)
├── plluUnits[0:N-1]     (PlluUnit × N)
├── meshInterconnect     (MeshInterconnect)
└── barrierTree          (BarrierTree)
```

### 外部IO

```scala
class PlluClusterIO(config: PlluConfig) extends Bundle {
  // RISC-V对每个PLLU的MMIO（地址高位选PLLU）
  val axiSlave = slave(AxiLite4(AxiLite4Config(addressWidth=18, dataWidth=32)))
  // [17:12]=PLLU ID, [11:0]=PLLU内部偏移

  // DMA请求/L1端口（每个PLLU独立，透传到外部DMA仲裁器）
  val dmaReqs    = Vec(master(Stream(DmaRequest(config))), config.numPllus)
  val dmaL1Ports = Vec(slave(L1DmaPort(config)), config.numPllus)

  // Barrier控制（来自GlobalCtrl）
  val barrierMask  = in Bits(config.numPllus bits)  // 参与掩码
  val barrierReset = in Bool()                       // 多轮同步复位

  // 调试（可选）
  val debug = if(config.hasDebug) slave(ClusterDebugPort(config)) else null

  // 状态
  val plluBusy   = out Bits(config.numPllus bits)
  val plluHalted = out Bits(config.numPllus bits)
  val plluError  = out Vec(UInt(8 bits), config.numPllus)
}
```

### 内部连线

- `plluUnits(i).io.msgPorts` → `meshInterconnect.io.plluPorts(i)`
- `plluUnits(i).io.barrierReq` → `barrierTree.io.arrive(i)`
- `barrierTree.io.release` → 所有 `plluUnits(i).io.barrierDone`
- `io.barrierMask` → `barrierTree.io.mask`（GlobalCtrl配置哪些PLLU参与同步）
- `io.barrierReset` → `barrierTree.io.reset`（多轮同步时复位）
- AXI slave地址解码：高位选PLLU，转发到对应PlluUnit
- DMA端口直接透传（仲裁在PlluTileTop层）

## 模块4: PlluTileTop（芯片顶层）

### 职责

将PlluCluster与Sub4已有的SoC模块组装成完整芯片。

### 结构

```
PlluTileTop(config: PlluConfig)
├── plluCluster          (PlluCluster)
├── l2Sram               (L2Sram)
├── dmaController        (DmaController)
├── dmaArbiter           (DmaRequestArbiter)  — 新增：N个PLLU DMA请求合并
├── riscvSubsystem       (RiscvSubsystem)
├── axiInterconnect      (AxiInterconnect)    — 4从机，沿用Sub4
├── mmioDecoder          (MmioDecoder)        — 新增：MMIO区二级地址解码
├── axiCdcBridge         (AxiCdcBridge)
├── globalCtrl           (GlobalCtrl)
├── interruptCtrl        (InterruptCtrl)
├── watchdog             (Watchdog)
├── uartCtrl             (UartCtrl)
├── gpioCtrl             (GpioCtrl)
├── timerCtrl            (TimerCtrl)
├── spiFlashCtrl         (SpiFlashCtrl)
├── sdController         (SdController)
├── liteDram             (LiteDramBlackBox)
├── liteEth              (LiteEthBlackBox)
└── plluDebugBridge      (PlluDebugBridge)    — 可选
```

### 外部IO（芯片pad级）

```scala
class PlluTileTopIO(config: PlluConfig) extends Bundle {
  // 3个时钟输入（PLL在外部）
  val clk_core = in Bool()    // 500MHz
  val clk_io   = in Bool()    // 125MHz
  val clk_dram = in Bool()    // PHY驱动
  val resetn   = in Bool()    // 全局异步复位

  // DRAM DFI接口
  val dram = master(DfiPort())
  // GbE RGMII接口
  val rgmii = master(RgmiiPort())
  // microSD 4-bit
  val sd = master(SdPort())
  // SPI Flash
  val spi = master(SpiPort())
  // UART
  val uart_tx = out Bool()
  val uart_rx = in Bool()
  // GPIO + LED
  val gpio = inout(Analog(Bits(8 bits)))
  val led  = out Bits(3 bits)
}
```

### 核心互联拓扑

遵循hardware_spec §5-6的地址映射，AxiInterconnect保持4从机不变：

```
RiscvSubsystem.axiMaster
       │
  AxiInterconnect (一级解码，4从机，沿用Sub4)
       ├── slave0: 0x0000_0000 - 0x0001_7FFF → RiscvSram (96KB)
       ├── slave1: 0x2000_0000 - 0x207F_FFFF → L2Sram (8MB)
       ├── slave2: 0x4000_0000 - 0x7FFF_FFFF → LiteDRAM (DRAM)
       └── slave3: 0x8000_0000 - 0x8FFF_FFFF → MmioDecoder (二级解码)
                                                    │
                                          MmioDecoder (二级地址解码)
                                               ├── 0x8000_0000 → GlobalCtrl
                                               ├── 0x8000_1000+n×0x100 → PlluDebugBridge → PlluCluster
                                               │     (n=0..63, PLLU调试/控制/IRAM)
                                               ├── 0x8000_5000 → DmaController
                                               ├── 0x8000_6000 → AxiCdcBridge → LiteEth (clk_io域)
                                               ├── 0x8000_7000 → AxiCdcBridge → SdController (clk_io域)
                                               ├── 0x8000_8000 → AxiCdcBridge → SpiFlashCtrl (clk_io域)
                                               ├── 0x8000_9000 → AxiCdcBridge → UartCtrl (clk_io域)
                                               ├── 0x8000_A000 → GpioCtrl
                                               ├── 0x8000_B000 → InterruptCtrl
                                               └── 0x8000_C000 → TimerCtrl
```

**MmioDecoder**：新增的二级解码模块，类似AxiInterconnect但针对MMIO区段。接收slave3传来的32位AXI地址，根据地址[15:12]做粗粒度外设选择，部分外设内部做更细粒度解码（如PlluDebugBridge用地址[13:8]选PLLU ID）。实现：纯组合地址解码+mux，约150行Scala。

**Watchdog控制路径**：Watchdog通过GlobalCtrl的WDT_RELOAD寄存器(0x8000_0034)控制，不需要独立MMIO地址空间。GlobalCtrl输出wdtReload脉冲连接Watchdog.io.reload。

**PlluDebugBridge地址映射**：hardware_spec定义每个PLLU占0x100地址空间（0x8000_1000 + n×0x100）。PlluDebugBridge接收完整的MMIO区段，内部解码PLLU ID并转发到对应PLLU。这与Sub4已有的PlluDebugBridge设计一致。

### DMA请求仲裁

```
PlluCluster.dmaReqs[0:N-1]   (N个Stream)
       │
  DmaRequestArbiter (round-robin仲裁)
       │
  DmaController.dmaReqPort   (单个Stream)
       │
  DmaController内部队列(32条目) → L2Sram / LiteDRAM
       │
  完成后 DmaController → dmaL1Ports[pllu_id] → 对应PLLU的L1
```

**DmaRequestArbiter**：新增模块，round-robin将N个PLLU的DMA请求序列化。
- 输入：N个Stream(DmaRequest)，每个request携带pllu_id
- 输出：1个Stream(DmaRequest)连接DmaController
- DmaController完成传输后，通过pllu_id路由L1写回到正确的PLLU
- 仲裁策略：round-robin，确保公平；Stream背压自动处理队满情况
- 约80行Scala

**DmaController接口适配**（Sub5需修改现有DmaController）：

现有DmaController的IO是裸信号（Bool req + 字段），需改造：
1. 请求接口：从`io.req`(Bool) + `io.direction/len/...`改为`io.dmaReq`(Stream(DmaRequest))
   - DmaRequest结构体包含：pllu_id, direction, srcAddr, dstAddr, length
   - DmaRequestArbiter输出直接连接此Stream
2. L1端口：从单一`io.l1Req/l1Addr/...`改为带pllu_id路由的多路端口
   - 方案A（推荐）：DmaController内部不变，PlluTileTop层增加L1 demux
     - DmaController仍输出单一L1端口
     - PlluTileTop根据当前DMA传输的pllu_id，用mux/demux将L1信号路由到正确PLLU的dmaL1Port
   - 方案B：DmaController直接输出Vec(L1Port, N) — 过重，不推荐
3. 改造工作量：DmaController ~50行接口变更 + PlluTileTop L1 demux ~60行
4. Sub4现有的DmaController cocotb测试需回归验证改造不破坏功能

### 时钟域分配

```
clk_core域: PlluCluster, L2Sram, DmaController(core侧),
            RiscvSubsystem, AxiInterconnect, GlobalCtrl,
            InterruptCtrl, Watchdog, Timer, GPIO
clk_io域:   UART, SPI, SD, LiteEth
clk_dram域: LiteDRAM, DmaController(dram侧)

跨域桥: AxiCdcBridge(core↔io), DmaController内AsyncFifo(core↔dram)
```

### 中断连接

遵循hardware_spec §5中断控制器定义：

```
InterruptCtrl 8个源（与hardware_spec一致）:
  [0] = DMA完成
  [1] = GbE接收
  [2] = GbE发送
  [3] = SD完成
  [4] = 温度告警（GPIO ADC）
  [5] = 保留（接0）
  [6] = 定时器（1ms tick）
  [7] = PLLU异常（任一PLLU error非零，plluError向量OR归约）

clk_io域中断源(GbE/SD)通过sync_2ff同步到clk_core域后再连接InterruptCtrl。
```

## MMIO寄存器映射

遵循hardware_spec §5定义。PLLU通过PlluDebugBridge访问，每个PLLU占0x100地址空间。

### 每个PLLU的寄存器（0x8000_1000 + n×0x100, n=0..63）

```
偏移  寄存器              读/写    描述（与hardware_spec §5一致）
+0x00 PLLUn_DEBUG_CTRL    RW  8   [0]=halt,[1]=step,[2]=run
+0x04 PLLUn_BREAKPOINT    RW  8   断点指令地址
+0x08 PLLUn_PC            R   8   当前PC
+0x0C PLLUn_STATUS        R   8   [0]=run,[1]=halt,[2]=err,[3]=wait_msg,[4]=wait_dma,[5]=barrier
+0x10 PLLUn_REG[0..15]    R  16ea 寄存器文件(+0x10到+0x2E)
+0x30 PLLUn_ERROR_STATUS   R/W1C 8 错误位
+0x40 PLLUn_CTR_CYCLES    R  32   总周期
+0x44 PLLUn_CTR_MAC       R  32   MAC活跃周期
+0x48 PLLUn_CTR_STALL_DMA R  32   等DMA周期
+0x4C PLLUn_CTR_STALL_MSG R  32   等消息周期
+0x50 PLLUn_CTR_STALL_BAR R  32   等Barrier周期
+0x54 PLLUn_ALIVE_CTR     R  32   活跃计数
+0x80 PLLUn_IRAM_ADDR     RW  8   指令RAM写地址
+0x84 PLLUn_IRAM_DATA     W  32   指令RAM写数据(写触发)
+0x90 PLLUn_ROUTE[0..7]   RW 16ea 消息路由表
```

### PlluDebugBridge地址解码

```
MMIO地址范围: 0x8000_1000 - 0x8000_4FFF
地址[13:8] = PLLU ID (n=0..63, 每个占0x100)
地址[7:0]  = PLLU内部寄存器偏移

例：读PLLU[5]的PC → 0x8000_1508
    写PLLU[5]的IRAM → 先写0x8000_1580(IRAM_ADDR), 再写0x8000_1584(IRAM_DATA)
```

### 全局控制和启停

PLLU的批量启停通过GlobalCtrl（0x8000_0000）完成：
- `PLLU_START` (0x8000_0010): 写64-bit掩码，对应位为1的PLLU同时启动
- `PLLU_STOP`  (0x8000_0018): 写64-bit掩码停止
- `PLLU_ENABLE`(0x8000_0008): 时钟使能掩码

DMA基地址通过DmaController（0x8000_5000）配置，是全局共享的。

## RISC-V控制流

```
1. RISC-V启动，初始化外设
2. 从SD/SPI加载.pllu文件到DRAM
3. 配置DMA基地址: 写DMA_BASE_WEIGHT/KV/ACT到0x8000_5020/5024/5028
4. 对每个PLLU(n=0..63):
   a. 写IRAM: 循环写IRAM_ADDR(0x8000_1n80)+IRAM_DATA(0x8000_1n84)
   b. IRAM[0]的LOAD_IMM立即数=pllu_id
   c. 写REG[2](R2): 通过PLLU寄存器写current_position
5. 每个token:
   a. 写所有PLLU的R2 = current_position
   b. 写GlobalCtrl PLLU_START(0x8000_0010) = 64-bit全1掩码，批量启动
   c. 轮询GlobalCtrl CHIP_STATUS或各PLLU STATUS直到全部halted
   d. 从L2(0x2000_0000+offset)读logits，做top-k采样
   e. 输出token
```

## cocotb测试计划

### test_pllu_unit.py（~22个用例）

**冒烟测试**：
1. `test_reset_state` — 复位后状态信号正确
2. `test_load_program` — AXI写IRAM，回读一致
3. `test_nop_halt` — NOP+HALT执行，halted拉高
4. `test_load_imm_read_reg` — LOAD_IMM写寄存器，debug回读正确

**计算数据流（微程序驱动）**：
5. `test_mac_basic` — 加载权重/激活→MAC_START→读输出，对比仿真器
6. `test_mac_dequant` — MAC dequant到FP16，bit-exact
7. `test_vec_op` — VEC_OP ADD/MUL，对比仿真器
8. `test_lut_gelu` — SET_LUT+LUT_EXEC，输出对比
9. `test_reduce_sum` — REDUCE_OP SUM
10. `test_pq_topk` — PQ_RESET→PQ_PUSH→PQ_POP

**反馈总线**：
11. `test_feedback_mac_to_vec` — SET_ROUTE MAC→VEC
12. `test_feedback_chain` — MAC→LUT→VEC三级流水

**DMA集成**：
13. `test_dma_load_l1` — DMA_REQ加载数据到L1
14. `test_double_buffer` — SWAP_BUFFER双缓冲验证

**消息和同步**：
15. `test_msg_send` — SEND_MSG指令
16. `test_barrier_req` — BARRIER指令+barrierDone注入

**调试**：
17. `test_debug_halt_resume` — 暂停/继续
18. `test_debug_read_pc` — 调试读PC

**L1时隙与Stall**：
19. `test_l1_slot_scheduling` — MAC读和DMA写交替执行，L1时隙无冲突
20. `test_feedback_chain_l1_stall` — 反馈链流水中L1访问的stall/resume正确

**错误处理**：
21. `test_error_iram_overflow` — PC越界检测
22. `test_error_status` — 错误码正确

### test_mesh_interconnect.py（~8个用例）

1. `test_direct_neighbor` — 相邻1周期到达
2. `test_east_west` — 东西传递
3. `test_north_south` — 南北传递
4. `test_boundary_tieoff` — 边界吸收不死锁
5. `test_multi_hop` — 2×2对角2跳
6. `test_concurrent_traffic` — 多对同时通信
7. `test_bidirectional` — 双向同时传输
8. `test_all_ports` — 4端口全覆盖

### test_pllu_cluster.py（~12个用例）

1. `test_cluster_reset` — 全部PLLU复位正确
2. `test_axi_pllu_select` — 地址高位选PLLU
3. `test_load_program_all` — 所有PLLU加载微程序
4. `test_all_run_halt` — 全部执行NOP+HALT
5. `test_barrier_sync` — Barrier统一释放
6. `test_msg_neighbor` — PLLU间消息
7. `test_msg_broadcast` — 多邻居广播
8. `test_multi_pllu_dma` — 多PLLU同时DMA
9. `test_l2_shared_access` — 多PLLU读写L2
10. `test_parallel_mac` — 并行MAC
11. `test_gemm_2pllu` — 2 PLLU协作GEMM
12. `test_status_reporting` — 状态位向量

### test_tile_top.py（~15个用例）

**启动与MMIO**：
1. `test_riscv_boot` — RISC-V从SRAM启动
2. `test_riscv_read_global_ctrl` — 读GlobalCtrl寄存器
3. `test_riscv_write_pllu` — 通过PlluDebugBridge写PLLU寄存器

**RISC-V ↔ PLLU协作**：
4. `test_riscv_load_program_start` — 加载微程序+批量启动+等halted
5. `test_riscv_dma_config` — DMA基地址配置+PLLU发DMA传输
6. `test_riscv_read_l2` — PLLU计算结果写L2→RISC-V读取

**DMA仲裁**：
7. `test_dma_arbiter_single` — 单PLLU DMA请求正常完成
8. `test_dma_arbiter_multi` — 多PLLU同时发DMA，round-robin公平仲裁
9. `test_dma_arbiter_backpressure` — 队列满时背压正确传递

**中断与外设**：
10. `test_interrupt_dma_complete` — DMA完成→中断[0]→RISC-V响应
11. `test_interrupt_pllu_error` — PLLU异常→中断[7]→RISC-V响应
12. `test_watchdog_integration` — Watchdog超时触发

**DmaController回归**：
13. `test_dma_single_pllu_regression` — DmaController改造后单PLLU DMA功能不退化

**时钟域**：
14. `test_cdc_uart` — clk_core域通过CDC桥访问clk_io域UART
15. `test_multi_clock_boot` — 三时钟域同时运行，系统正常

**总计~57个cocotb用例**。

## 形式验证

| 模块 | 验证属性 | 优先级 |
|------|---------|--------|
| PlluUnit | Sequencer发出的L1地址不越界 | P1 |
| PlluUnit | 任意时刻L1只有一个请求者获得grant | P1 |
| PlluUnit | MAC读L1半区 ≠ DMA写L1半区（双缓冲不变式） | P1 |
| MeshInterconnect | 边界端口不产生valid输出 | P2 |
| PlluCluster | AXI地址解码一一映射，不重叠不遗漏 | P1 |
| DmaRequestArbiter | 无请求丢失，grant公平性 | P2 |

## 交付物

| 文件 | 类型 | 估计行数 |
|------|------|---------|
| PlluUnit.scala | RTL | ~600-800 |
| MeshInterconnect.scala | RTL | ~60 |
| PlluCluster.scala | RTL | ~200 |
| DmaRequestArbiter.scala | RTL（新增） | ~80 |
| MmioDecoder.scala | RTL（新增） | ~150 |
| PlluTileTop.scala | RTL | ~400 |
| GenerateVerilog.scala更新 | RTL | +30 |
| test_pllu_unit.py | cocotb | ~700 |
| test_mesh_interconnect.py | cocotb | ~250 |
| test_pllu_cluster.py | cocotb | ~400 |
| test_tile_top.py | cocotb | ~500 |
| **合计** | | **~3200** |

## 验收标准

- 6个RTL模块全部生成Verilog无报错
- ~57个cocotb测试全部PASS
- PlluUnit微程序测试结果与Python仿真器bit-exact
- 地址映射与hardware_spec §5-6完全一致
- BMC验证通过（至少PlluUnit双缓冲+PlluCluster地址解码）
