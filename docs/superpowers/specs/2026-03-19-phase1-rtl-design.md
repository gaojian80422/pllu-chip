# Phase 1 RTL 开发总体设计

> PLLU-T1 芯片从 Python 仿真器到 SpinalHDL RTL 的完整开发计划，覆盖月3-7。

---

## 1. 决策记录

| 决策项 | 选择 | 理由 |
|--------|------|------|
| 范围 | 整个 Phase 1（月3-7） | 需要全局架构视角 |
| 开发环境 | 本地安装 JDK+sbt+Verilator+cocotb | 一站式，无容器开销 |
| 仿真策略 | cocotb (Python 驱动 Verilator) | 直接复用 Python 仿真器做黄金参考 |
| 形式验证 | 按风险等级分批引入 | 致命风险模块立即加，低风险最后补 |
| 配置 | ASIC 64 PLLU 优先 | 直接对标最终产品 |
| 执行策略 | 严格月度分期（方案 A） | 与 dev_guide.md 一致，每月可验证交付 |
| 月度微调 | PQ/FeedbackMux 前移月3，L2/CDC 归入月5 | 学习曲线考虑 + 存储完整性 |
| L1 调度器 | `l1_scheduler` 合并入 `L1Sram.scala` | 紧耦合，但对外暴露时隙仲裁接口，cocotb 可独立测试 |
| VEC 操作 | 14 种有效操作（含 2 个保留编码） | 与 hardware_spec.md 一致 |
| Reduce CUSTOM | CUSTOM 操作(110) Phase 1 暂不实现 | 仅 LLM 推理不需要，RTL 留接口预留 |
| RDC 分析 | 推迟到 Phase 2 后端阶段 | Phase 1 聚焦功能正确性 |
| 门级仿真 | Phase 1 末尾试跑，Phase 2 全量 | 月7 用 Yosys 综合后做基本功能验证 |
| PLL/pad_ring | ASIC 后端处理，RTL 阶段用时钟门控替代 | 无需 Phase 1 实现 |

## 2. 子项目分解

5 个独立子项目，每个走 spec → plan → implementation 周期：

| 子项目 | 时间 | 内容 | 验证 | 里程碑 |
|--------|------|------|------|--------|
| Sub1 | 月3 | 环境 + Config + 计算单元(6模块) | cocotb vs 仿真器 | 计算单元全通过 |
| Sub2 | 月4 | Sequencer + 消息接口 | cocotb + 形式验证(FSM) | 微程序可执行 |
| Sub3 | 月5 | L1/L2/DMA/Barrier/CDC | cocotb + 形式验证(时隙/Barrier/CDC) | 完整数据通路 |
| Sub4 | 月6 | VexRiscv + AXI + 外设 | cocotb | SoC 可启动 |
| Sub5 | 月7 | PLLU集成 + Mesh + 顶层 | 全芯片回归 + 形式验证收尾 | 可综合 Verilog |

每个子项目的工作流：
1. spec 设计 (brainstorming)
2. 实施计划 (writing-plans)
3. 实现 + cocotb 测试 (subagent-driven)
4. 形式验证 (如适用)
5. 回归确认 → 合并 master

## 3. 项目骨架

### 目录结构

```
rtl/
├── build.sbt                      # SpinalHDL 1.10+ / Scala 2.12 / sbt 1.9+
├── project/
│   └── plugins.sbt               # sbt 插件
├── src/main/scala/pllu/
│   ├── Config.scala               # 全局参数化配置
│   ├── MacArray.scala             # Sub1: 8×8 脉动阵列
│   ├── VecAlu.scala               # Sub1: 8-lane 向量 ALU
│   ├── LutUnit.scala              # Sub1: 256 条目 LUT
│   ├── ReduceUnit.scala           # Sub1: 归约单元
│   ├── PriorityQueue.scala        # Sub1: top-k 队列
│   ├── FeedbackMux.scala          # Sub1: 反馈总线
│   ├── Sequencer.scala            # Sub2: 指令执行引擎
│   ├── MsgInterface.scala         # Sub2: 消息接口
│   ├── L1Sram.scala               # Sub3: L1 SRAM + 时隙调度
│   ├── L2Sram.scala               # Sub3: L2 SRAM
│   ├── DmaController.scala        # Sub3: DMA
│   ├── BarrierTree.scala          # Sub3: Barrier
│   ├── cdc/                       # Sub3: CDC 标准模块
│   │   ├── AsyncFifo.scala
│   │   ├── Sync2FF.scala
│   │   ├── HandshakeSync.scala
│   │   └── PulseSync.scala
│   ├── DebugUnit.scala            # Sub4: 调试+计数器
│   ├── AxiInterconnect.scala      # Sub4: AXI 总线
│   ├── PlluUnit.scala             # Sub5: 单 PLLU 集成
│   ├── PlluCluster.scala          # Sub5: 64 PLLU 阵列
│   ├── MeshInterconnect.scala     # Sub5: 8×8 Mesh
│   └── PlluTileTop.scala          # Sub5: 芯片顶层
├── src/test/scala/pllu/
│   └── CompileTest.scala          # 编译检查
test/
├── cocotb_tests/
│   ├── conftest.py                # pytest fixtures + 仿真器黄金参考
│   ├── test_mac_array.py          # Sub1
│   ├── test_vec_alu.py            # Sub1
│   ├── test_lut_unit.py           # Sub1
│   ├── test_reduce_unit.py        # Sub1
│   ├── test_feedback_mux.py       # Sub1
│   ├── test_priority_queue.py     # Sub1
│   ├── test_sequencer.py          # Sub2
│   ├── test_msg_interface.py      # Sub2
│   ├── test_l1_sram.py            # Sub3
│   ├── test_l2_sram.py            # Sub3
│   ├── test_dma.py                # Sub3
│   ├── test_barrier_tree.py       # Sub3
│   ├── test_pllu_unit.py          # Sub5
│   ├── test_tile_top.py           # Sub5
│   └── test_e2e_inference.py      # Sub5
├── formal/                        # SymbiYosys 形式验证
│   ├── sequencer_fsm.sby          # Sub2
│   ├── msg_interface.sby          # Sub2: FIFO 溢出属性
│   ├── l1_timeslot.sby            # Sub3
│   ├── barrier_tree.sby           # Sub3
│   ├── dma_fsm.sby                # Sub3
│   └── async_fifo.sby             # Sub3: Gray 码 + 跨域正确性
└── Makefile                       # Verilator 编译 + cocotb 运行
```

### Config.scala 参数化

```scala
case class PlluConfig(
  numPllus:      Int = 64,
  meshRows:      Int = 8,
  meshCols:      Int = 8,
  l1SizeKB:      Int = 64,
  l2SizeKB:      Int = 8192,
  l2Banks:       Int = 32,
  macSize:       Int = 8,
  vecLanes:      Int = 8,
  lutEntries:    Int = 256,
  iramDepth:     Int = 256,
  numRegs:       Int = 16,
  dmaQueueDepth: Int = 32,
  hasBarrier:    Boolean = true,
  hasDebug:      Boolean = true,
  hasPerfCtr:    Boolean = true,
  dramType:      String = "LPDDR5",
  gbeEnable:     Boolean = true,
)

object PlluConfig {
  def asic = PlluConfig()
  def fpga = PlluConfig(numPllus=8, meshRows=2, meshCols=4,
                         l1SizeKB=32, l2SizeKB=256, l2Banks=8,
                         dmaQueueDepth=8, hasPerfCtr=false,
                         dramType="DDR4")
  def sim  = PlluConfig(numPllus=4, meshRows=2, meshCols=2,
                         l1SizeKB=32, l2SizeKB=256, l2Banks=8,
                         dmaQueueDepth=8)
}
```

## 4. Sub1 月3 — 计算单元详细设计

### 环境搭建

```
安装顺序:
1. JDK 11+        — apt install openjdk-11-jdk
2. sbt 1.9+       — curl -L https://www.scala-sbt.org/sbt-rpm.repo 或手动安装
3. Verilator 5.x  — apt install verilator 或源码编译 (需 5.006+)
4. cocotb 1.8+    — pip install cocotb cocotb-test
5. 验证: sbt compile + verilator --version + python -c "import cocotb"
6. CI: GitHub Actions 配置 (sbt compile + Verilator lint + cocotb 回归)
```

### 6 个计算单元模块

#### 4.1 MacArray.scala

**功能：** 8×8 权重静止脉动阵列，支持 W4A4/W4A8/FP16

**端口：**
```
Input:  mac_start, mac_mode[1:0], mac_accum, mac_output_mode
        weight_addr[15:0], input_addr[15:0], k_count[13:0]
        scale_wr, scale_addr[15:0]
        l1_rd_data[127:0], l1_rd_grant
Output: mac_done, mac_busy
        l1_rd_req, l1_rd_addr[15:0]       # L1 读请求（向调度器）
        result_fp16[127:0], result_raw[255:0]
        fb_out[127:0]
Input:  fb_in[127:0]
```

**内部结构：**
- 8×8 PE 阵列，每 PE：乘法器(INT4/INT8/FP16) + INT32 累加器
- 权重双缓冲 Buffer X/Y（预加载隐藏延迟）
- Dequant 单元：8×(INT32 × FP16 scale → FP16)
- FSM：IDLE → WEIGHT_LOAD → COMPUTE → DEQUANT → DONE
- 时序：权重加载 2 周期(隐藏) + 计算流水 8 周期/块

**cocotb 验证：**
- W4A4/W4A8/FP16 三种模式 vs Python `sim.mac.MacArray` bit-exact
- 续累加模式（mac_accum=1）
- dequant 输出精度
- 权重双缓冲切换正确性

#### 4.2 VecAlu.scala

**功能：** 8-lane FP16 向量计算，14 种操作

**端口：**
```
Input:  vec_start, vec_opcode[3:0], lane_mask[7:0]
        a_data[127:0], b_data[127:0]
Output: vec_done, result[127:0], fb_out[127:0]
Input:  fb_in[127:0]
```

**内部结构：**
- 8 个独立 lane，每 lane：FP16 ALU
- GATHER/SCATTER 索引交叉开关
- CLAMP/CAST 转换逻辑
- 纯组合逻辑，1 周期完成

**cocotb 验证：** 14 种操作码各 3 个用例 vs `sim.vec.vec_execute`

#### 4.3 LutUnit.scala

**功能：** 256 条目 FP16 查找表 + 线性插值

**端口（L1 地址模式，与硬件规格一致）：**
```
Input:  lut_load, lut_load_addr[15:0], lut_load_count[7:0]  # 从 L1 批量加载表数据
        lut_exec, lut_in_addr[15:0], lut_out_addr[15:0], lut_count[7:0]  # 批量处理
        range_min[15:0], range_max[15:0]
        l1_rd_data[127:0], l1_rd_grant
Output: lut_done, l1_rd_req, l1_rd_addr[15:0]  # L1 读请求
        l1_wr_req, l1_wr_addr[15:0], l1_wr_data[127:0]  # L1 写请求
        fb_out[127:0]
Input:  fb_in[127:0]
```

**内部结构：**
- 256×16-bit 单端口 RAM
- 归一化：(x - range_min) × inv_range → [0,1]（1 个 FP16 乘法器）
- 线性插值：base + frac × (next - base)（1 个 FP16 乘加器）
- 2 周期流水：归一化+查表 | 插值

**cocotb 验证：** 6 种预置表精度 vs `sim.lut.LutUnit`

#### 4.4 ReduceUnit.scala

**功能：** 8 元素归约（SUM/MAX/MIN/ARGMAX/ARGMIN/PREFIX_SUM）

**端口：**
```
Input:  reduce_start, reduce_op[2:0], reduce_length[3:0]
        in_data[127:0]
Output: reduce_done, result[31:0], prefix_out[127:0], fb_out[127:0]
```

**内部结构：**
- 树形归约（3 级 for 8 lanes）
- SUM/MAX/MIN：组合逻辑
- ARGMAX/ARGMIN：带索引比较
- PREFIX_SUM：逐级累加，2 周期

**cocotb 验证：** 7 种操作 vs `sim.reduce.reduce_execute`

#### 4.5 PriorityQueue.scala

**功能：** 硬件 top-k 排序队列（k≤8）

**端口：**
```
Input:  pq_push, pq_pop, pq_reset
        push_value[15:0], push_index[15:0], reset_k[2:0]
Output: pq_done, pop_value[15:0], pop_index[15:0], pq_empty, pq_full
```

**内部结构：** 8 条目寄存器阵列 + 插入排序逻辑

**cocotb 验证：** push/pop/reset vs `sim.priority_queue.PriorityQueue`

#### 4.6 FeedbackMux.scala

**功能：** 4:4 128-bit 反馈总线

**端口：**
```
Input:  config[7:0]
        mac_out[127:0], vec_out[127:0], lut_out[127:0], reduce_out[127:0]
Output: mac_in[127:0], vec_in[127:0], lut_in[127:0], reduce_in[127:0]
```

**内部结构：** 4 个 4:1 MUX，纯组合逻辑，1 周期

**cocotb 验证：** 交叉路由配置 vs `sim.feedback.FeedbackBus`

### cocotb 验证框架

```python
# test/cocotb_tests/conftest.py
"""cocotb 测试公共设施 — 连接 Python 仿真器作为黄金参考"""
import sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))

from sim.mac import MacArray as SimMac
from sim.vec import vec_execute as sim_vec
from sim.lut import LutUnit as SimLut
from sim.reduce import reduce_execute as sim_reduce

def gen_random_weights(mode, k_count, seed=None):
    """生成随机权重+激活，返回 (weights, activations, sim_expected)"""
    ...

# test/cocotb_tests/test_mac_array.py
@cocotb.test()
async def test_mac_w4a4_vs_sim(dut):
    """RTL MAC W4A4 vs Python 仿真器 bit-exact"""
    sim = SimMac()
    weights, acts = gen_random_w4a4(k=1)
    expected = sim.compute(weights, acts, k_count=1)
    await drive_mac(dut, weights, acts, mode='w4a4')
    result = await read_result(dut)
    assert np.array_equal(result, expected)
```

## 5. Sub2 月4 — 控制单元

### 模块

- **Sequencer.scala** — 系统最复杂模块，详细设计在 Sub2 spec 中展开。概要: 256×32 IRAM, 16×16 寄存器, 2 级流水(Fetch|Decode+Execute), 3 级硬件循环(栈深3, R13-R15), 40 条指令, 24 个外部接口(trigger/done). Stall: WAIT_DONE/WAIT_MSG/BARRIER/DMA_WAIT 阻塞流水线
- **MsgInterface.scala** — 4 端口消息接口, 8 条目路由表, TX FIFO(4 slot/端口), RX 缓冲(4 slot 共享)

### 形式验证 (SymbiYosys)

```
Sequencer FSM:
  assert: PC < IRAM_DEPTH (256)
  assert: loop_stack_depth <= 3
  assert: halted → !fetch_enable
  cover:  3级嵌套循环正常退出

MsgInterface:
  assert: tx_fifo_count <= TX_FIFO_DEPTH
  assert: rx_buffer_count <= RX_BUFFER_DEPTH
  assert: route_fail → error_status[2]
```

### cocotb 验证
- 40 条指令逐条 vs `sim.sequencer.Sequencer`
- 完整微程序执行（GEMM/Attention）vs 仿真器逐步对比
- stall/resume 机制（wait_msg/barrier/send_busy）

## 6. Sub3 月5 — 存储系统

### 模块

- **L1Sram.scala** — 64KB 单端口, 固定 8 周期时隙调度, 双缓冲(addr[15] XOR active_buf)
- **L2Sram.scala** — 8MB 32-bank, 3 端口 bank 级仲裁
- **DmaController.scala** — 32 深队列, 3 基地址寄存器, CDC async_fifo 跨域
- **BarrierTree.scala** — 64-bit 树形归约, 6 周期释放延迟, 100K 周期超时
- **cdc/** — AsyncFifo, Sync2FF, HandshakeSync, PulseSync

### 形式验证

```
L1 时隙调度:
  assert: 8 周期内同一 bank 不被两个源同时访问
  assert: MAC 侧和 DMA 侧永不同时访问同一半区(双缓冲)

BarrierTree:
  assert: all_arrived → released_within(6)
  assert: timeout_counter > 100000 → error_barrier_timeout

DMA FSM:
  assert: queue_count <= DMA_QUEUE_DEPTH
  assert: transfer_done → return_to_idle

CDC (AsyncFifo):
  assert: gray_code 编码正确
  assert: 读写指针跨域同步后 FIFO 不溢出/下溢
```

### cocotb 验证
- L1 双缓冲 + 时隙调度 vs 仿真器
- DMA 四个方向 + 2D 传输
- Barrier 64 PLLU 全局同步
- CDC async_fifo 跨域传输

## 7. Sub4 月6 — SoC 集成

### 模块

**RISC-V 子系统：**
- **VexRiscv 集成** — SpinalHDL 原生 RV32IMC 核心，直接实例化
- **RiscvSram.scala** — 96KB 固件 SRAM（32KB 代码 + 32KB lwIP + 32KB 栈），SpinalHDL `Mem` 生成
- **InterruptCtrl.scala** — 8 源优先级中断控制器（PLLU error/DMA done/GbE rx/timer/uart/sd/watchdog/gpio）
- **Watchdog.scala** — 1 秒超时硬件看门狗（500MHz 下 29-bit 计数器）

**总线：**
- **AxiInterconnect.scala** — AXI4 总线矩阵（VexRiscv ↔ L2 ↔ DMA ↔ 外设 MMIO）

**外设（黑盒 Verilog 实例化）：**
- **LiteDRAM 集成** — DRAM 控制器，Migen→Verilog 黑盒（DMA 通过它访问 LPDDR5）
- **LiteEth 集成** — GbE MAC，Migen→Verilog 黑盒
- **SdController** — SD 卡控制器（开源 IP 或 SPI 模式实现）
- **SpiFlashCtrl** — SPI Flash 读写（SpinalHDL 原生或黑盒）
- **UartCtrl** — UART 串口（SpinalHDL 原生，SpinalHDL lib 自带）
- **GpioCtrl** — GPIO（LED×3 + 按钮×1，SpinalHDL 原生）
- **TimerCtrl** — 32-bit 自由运行定时器 + 比较中断（SpinalHDL 原生）

### 前置依赖
- Phase 0.5c（Debug Unit Python 仿真）须在月3后半程穿插完成
- LiteDRAM / LiteEth 需提前生成 Verilog（Migen 环境，可在月5末预研）

### cocotb 验证
- RISC-V 启动 → MMIO 读写 PLLU 寄存器
- RISC-V 加载微程序到 IRAM
- 中断控制器：8 源优先级触发
- GbE loopback 收发
- UART echo
- Watchdog 超时复位

## 8. Sub5 月7 — 顶层集成

### 模块

- **PlluUnit.scala** — 单 PLLU 完整集成（所有子模块连接 + 24 回调绑定）
- **PlluCluster.scala** — 64 PLLU 阵列实例化
- **MeshInterconnect.scala** — 8×8 网格路由（XY 路由, 1 周期/hop）
- **PlluTileTop.scala** — 芯片顶层

### 全芯片回归

cocotb 测试套件对标 Python 仿真器 272 个测试的 RTL 等价版本：
- ISA 40 条指令往返
- MAC W4A4/W4A8/FP16 bit-exact
- 完整 Transformer 层 vs 仿真器余弦相似度 > 0.99
- 32 层循环 + 参数表轮转
- RoPE + GQA 工作流
- FFN + 残差 4 层端到端

### 形式验证收尾
- Mesh 路由：消息不丢失，延迟 = Manhattan 距离
- 全局 CDC 路径完备性检查
- Lint 清洁报告

### 最终交付物
- 可综合 Verilog（SpinalHDL → Verilog）
- Lint 报告（Verilator --lint-only）
- CDC 分析报告
- cocotb 全通过报告
- 形式验证全通过报告

## 9. 依赖关系

```
Sub1(月3) ──→ Sub2(月4) ──→ Sub3(月5) ──→ Sub4(月6) ──→ Sub5(月7)
  计算单元      控制单元      存储系统      SoC集成      顶层集成

并行依赖:
  Phase 0.5c (Debug Unit仿真) ──→ Sub4 (月6)
  Phase 0.5d (.pllu加载器)   ──→ Sub5 (月7)
  Phase 0.5e (MoE端到端)     ──→ Sub5 (月7)
```

## 10. 风险与缓解

| 风险 | 影响 | 缓解 |
|------|------|------|
| Verilator 64 PLLU 仿真慢 | cocotb 测试周期长 | 日常用 sim 配置(4 PLLU), 里程碑用 ASIC 配置 |
| FP16 运算 RTL 实现复杂 | 月3 延期 | 先用开源 FP16 IP(hardfloat), 复杂度转移到集成 |
| VexRiscv 集成未知问题 | 月6 延期 | 月5 末预研, 提前准备备选方案(PicoRV32) |
| CDC 设计错误 | 流片风险 | 月5 CDC 模块独立验证 + 月7 全局 CDC 审查 |
| SpinalHDL 学习曲线 | 月3 效率低 | 月3 先做简单模块(FeedbackMux/PQ), 积累经验后做 MAC |
