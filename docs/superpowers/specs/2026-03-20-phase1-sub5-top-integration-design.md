# Phase 1 Sub5: 顶层集成设计

> 日期: 2026-03-20 | 状态: 已批准

## 概述

Sub5是Phase 1的最后一步，将Sub1-Sub4完成的30个RTL模块组装成完整芯片。自底向上：PlluUnit → MeshInterconnect → PlluCluster → PlluTileTop，每层配cocotb测试。

## 关键决策

| 决策 | 选择 | 理由 |
|------|------|------|
| 范围 | 4模块统一做，每个配cocotb测试 | — |
| L1 Scheduler | 沿用L1Sram内置调度，不拆分 | 已通过cocotb+BMC验证 |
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
  val dmaReq    = master(Stream(DmaRequest(config)))
  val dmaL1Port = slave(L1DmaPort(config))

  // 消息端口（4方向，连接MeshInterconnect）
  val msgPorts  = Vec(master(MsgPort(config)), 4)  // N/S/E/W

  // Barrier（连接BarrierTree）
  val barrierReq  = out Bool()
  val barrierDone = in Bool()

  // L2端口
  val l2Port = master(L2AccessPort(config))

  // 调试（可选）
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
- `seq.io.dmaReq` → 转发到外部 `io.dmaReq`
- `seq.io.msgSend` → `msgInterface.io.send`
- `seq.io.barrierReq` → 外部 `io.barrierReq`

各单元完成信号反馈Sequencer：
- `macArray.io.done` → `seq.io.macDone`
- `vecAlu.io.done` → `seq.io.vecDone`
- `lutUnit.io.done` → `seq.io.lutDone`
- 以此类推

### L1 SRAM访问调度

L1Sram已内置8周期时隙调度，各请求者连接到对应端口：
- MAC读激活/读权重 → L1的mac端口
- VEC读写 → L1的vec端口
- LUT/Reduce读写 → L1对应端口
- DMA读写 → 外部`io.dmaL1Port`转接到L1的dma端口
- 调试读写 → debug端口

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

边界端口: valid=false, ready=true（吸收，不死锁）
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

  // DMA请求/L1端口（每个PLLU独立）
  val dmaReqs    = Vec(master(Stream(DmaRequest(config))), config.numPllus)
  val dmaL1Ports = Vec(slave(L1DmaPort(config)), config.numPllus)

  // L2访问端口
  val l2Ports = Vec(master(L2AccessPort(config)), config.numPllus)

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
- AXI slave地址解码：高位选PLLU，转发到对应PlluUnit
- DMA/L2端口直接透传

## 模块4: PlluTileTop（芯片顶层）

### 职责

将PlluCluster与Sub4已有的SoC模块组装成完整芯片。

### 结构

```
PlluTileTop(config: PlluConfig)
├── plluCluster          (PlluCluster)
├── l2Sram               (L2Sram)
├── dmaController        (DmaController)
├── riscvSubsystem       (RiscvSubsystem)
├── axiInterconnect      (AxiInterconnect)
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
└── plluDebugBridge      (PlluDebugBridge)  — 可选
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

```
RiscvSubsystem.axiMaster
       │
  AxiInterconnect (地址解码)
       ├── 0x0000_0000  → RiscvSram (96KB)
       ├── 0x1000_0000  → PlluCluster.axiSlave (PLLU MMIO)
       ├── 0x2000_0000  → L2Sram.axiPort (8MB)
       ├── 0x3000_0000  → DmaController.axiSlave
       ├── 0x4000_0000  → GlobalCtrl
       ├── 0x4000_1000  → InterruptCtrl
       ├── 0x4000_2000  → Watchdog
       ├── 0x4000_3000  → Timer
       ├── 0x4000_4000  → GPIO
       ├── 0x8000_0000  → AxiCdcBridge → io域外设(UART/SPI/SD/LiteEth)
       └── 0xF000_0000  → LiteDRAM
```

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

```
InterruptCtrl 8个源:
  [0] = Timer比较中断
  [1] = UART RX
  [2] = GbE接收
  [3] = SD完成
  [4] = DMA完成
  [5] = Watchdog超时
  [6] = PLLU错误(任一PLLU error非零)
  [7] = GPIO边沿
```

## MMIO寄存器映射

### PlluUnit 地址空间（12位，4KB）

```
偏移        寄存器            读/写    描述
0x000       CTRL              RW      [0]=start, [1]=stop, [2]=reset
0x004       STATUS            RO      [0]=busy, [1]=halted, [7:0]=error
0x008       PC                RO      当前PC值
0x010-0x01C BASE_ADDR[0:2]    RW      DMA 3个32-bit基地址寄存器
0x020       PLLU_ID           RO      本PLLU的ID
0x024       REG_R2            RW      current_position（RISC-V每token更新）
0x100-0x4FF IRAM[0:255]       RW      指令RAM（256×32-bit）
0x800-0x80F DEBUG             RW      调试寄存器
0x900-0x91F PERF_CTR[0:4]    RO      性能计数器
```

### PlluCluster 地址解码

```
AXI地址[17:12] = PLLU ID（0-63）
AXI地址[11:0]  = PlluUnit内部偏移
例：写PLLU[5]的CTRL → 0x1000_5000
```

## RISC-V控制流

```
1. RISC-V启动，初始化外设
2. 从SD/SPI加载.pllu文件到DRAM
3. 对每个PLLU:
   a. 通过MMIO写BASE_ADDR[0:2]
   b. 通过MMIO写IRAM[0:N]
   c. IRAM[0]的LOAD_IMM立即数=pllu_id
4. 每个token:
   a. 写所有PLLU的REG_R2 = current_position
   b. 写CTRL.start = 1，启动所有PLLU
   c. 轮询STATUS.halted直到全部完成
   d. 从L2读logits，做top-k采样
   e. 输出token
```

## cocotb测试计划

### test_pllu_unit.py（~20个用例）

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

**错误处理**：
19. `test_error_iram_overflow` — PC越界
20. `test_error_status` — 错误码正确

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

### test_tile_top.py（~10个用例）

1. `test_riscv_boot` — RISC-V启动
2. `test_riscv_read_global_ctrl` — 读GlobalCtrl
3. `test_riscv_write_pllu` — 写PLLU MMIO
4. `test_riscv_load_program_start` — 加载微程序+启动+等halted
5. `test_riscv_dma_config` — DMA基地址配置
6. `test_riscv_read_l2` — PLLU结果写L2→RISC-V读取
7. `test_interrupt_flow` — Timer→InterruptCtrl→RISC-V
8. `test_watchdog_integration` — Watchdog超时中断
9. `test_cdc_uart` — 跨时钟域UART访问
10. `test_multi_clock_boot` — 三时钟域启动

**总计~50个cocotb用例**。

## 形式验证

| 模块 | 验证属性 | 优先级 |
|------|---------|--------|
| PlluUnit | Sequencer发出的L1地址不越界 | P1 |
| PlluUnit | 任意时刻L1只有一个请求者获得grant | P1 |
| MeshInterconnect | 边界端口不产生valid输出 | P2 |
| PlluCluster | AXI地址解码不重叠不遗漏 | P1 |

## 交付物

| 文件 | 类型 | 估计行数 |
|------|------|---------|
| PlluUnit.scala | RTL | ~400 |
| MeshInterconnect.scala | RTL | ~60 |
| PlluCluster.scala | RTL | ~200 |
| PlluTileTop.scala | RTL | ~350 |
| GenerateVerilog.scala更新 | RTL | +20 |
| test_pllu_unit.py | cocotb | ~600 |
| test_mesh_interconnect.py | cocotb | ~250 |
| test_pllu_cluster.py | cocotb | ~400 |
| test_tile_top.py | cocotb | ~350 |
| **合计** | | **~2600** |

## 验收标准

- 4个RTL模块全部生成Verilog无报错
- ~50个cocotb测试全部PASS
- PlluUnit微程序测试结果与Python仿真器bit-exact
- BMC验证通过（至少PlluCluster地址解码）
