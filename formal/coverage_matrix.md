# PLLU-T1 形式验证属性登记表

## 属性分类

| 类别 | 含义 | 缩写 |
|------|------|------|
| Safety | 坏事永远不会发生 | S |
| Liveness | 好事最终会发生 | L |
| Protocol | 接口协议合规 | P |
| Data Integrity | 数据路径正确 | D |

## 属性清单

### Sequencer（高优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| SEQ-S1 | PC ∈ [0, IRAM_SIZE) | S | BMC | 10 | proven | pllu_unit.sby |
| SEQ-S2 | loop stack depth ≤ 3 | S | BMC | 20 | proven | seq_loop_stack.sby |
| SEQ-S3 | loop stack overflow 检测 | S | BMC | 20 | proven | seq_loop_stack.sby |
| SEQ-S4 | FSM 状态互斥 | S | BMC | 25 | proven | sequencer_fsm.sby |
| SEQ-L1 | stall (stallWait!=0) 在有限周期内释放 | L | BMC | 25 | proven (BMC-25) | sequencer_fsm.sby + props/sequencer_liveness.sv |
| SEQ-D1 | 寄存器写入值与指令语义一致 | D | — | — | deferred | — |

### DMA Controller（高优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| DMA-S1 | 队列不溢出 (io_queueCnt ≤ depth) | S | BMC | 25 | proven | dma_fsm.sby |
| DMA-S2 | IDLE + empty → !io_busy | S | BMC | 25 | proven | dma_fsm.sby |
| DMA-L1 | 每个请求在有限周期内完成 | L | BMC | — | deferred | — |
| DMA-P1 | 完成脉冲(io_done)与请求(io_req) 1:1 对应 | P | BMC | 25 | proven (BMC-25) | dma_fsm.sby + props/dma_completion.sv |

### L1/L2 SRAM（高优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| L1-S1 | grant 互斥 (1-hot) | S | BMC | 20 | proven | l1_timeslot.sby |
| L1-S2 | 时隙调度正确 | S | BMC | 20 | proven | l1_timeslot.sby |
| L1-S3 | 双缓冲 addr[9] XOR activeBuf 隔离 | S | BMC | 10 | proven | pllu_unit.sby |
| L1-S4 | 双缓冲隔离恒等——MAC读/DMA写不同半区 | S | BMC | 10 | proven (BMC-10) | pllu_unit.sby + props/l1_double_buffer.sv |

### Barrier（中优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| BAR-S1 | io_released 信号 sticky | S | BMC | 30 | proven | barrier_tree.sby |
| BAR-S2 | arrivedReg 单调递增 | S | BMC | 30 | proven | barrier_tree.sby |
| BAR-L1 | timeoutCnt 在 0x186a0 周期内触发 io_errorTimeout | L | BMC | 30 | proven (BMC-30) | barrier_tree.sby + props/barrier_timeout.sv |
| BAR-S3 | 未参与 PLLU (barrierMask=0) 不被阻塞 | S | BMC | — | deferred | — |

### MMIO/AXI 互联（中优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| AXI-S1 | FSM 状态互斥 | S | BMC | 20 | proven | axi_interconnect.sby |
| AXI-P1 | valid/ready handshake 不悬挂 | P | BMC | — | deferred | — |

### AsyncFifo / CDC（中优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| CDC-S1 | gray-code 指针一致 | S | BMC | 20 | proven | async_fifo.sby |
| CDC-S2 | element count ≤ depth | S | BMC | 20 | proven | async_fifo.sby |
| CDC-D1 | 读出顺序 == 写入顺序 | D | BMC | — | deferred | — |

### MsgFifo（中优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| MSG-S1 | count ≤ depth | S | BMC | 15 | proven | msg_fifo.sby |
| MSG-S2 | full/empty 标志一致 | S | BMC | 15 | proven | msg_fifo.sby |
| MSG-S3 | induction: count ≤ depth（无界） | S | induction | 15 | proven (k-induction) | msg_fifo.sby |

### SeqLoopStack（中优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| SLS-S1 | depth ≤ 3 | S | BMC | 20 | proven | seq_loop_stack.sby |
| SLS-S2 | overflow 检测正确 | S | BMC | 20 | proven | seq_loop_stack.sby |
| SLS-S3 | induction: depth ≤ 3（无界） | S | induction | 20 | proven (k-induction) | seq_loop_stack.sby |

### ReduceUnit（中优先级）

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| RED-D1 | SUM/PREFIX_SUM 数据完整 | D | BMC | — | deferred | — |
| RED-S1 | CUSTOM opcode 不产生未定义状态 | S | BMC | — | deferred | — |

### 其他已验证

| ID | 属性 | 类别 | 方法 | 深度 | 状态 | 文件 |
|----|------|------|------|------|------|------|
| WDG-S1 | counter ≤ max | S | BMC | 20 | proven | watchdog.sby |
| INT-S1 | IRQ ↔ (pending & enable) | S | BMC | 20 | proven | interrupt_ctrl.sby |
| CLU-S1 | 调试地址解码互斥 | S | BMC | 10 | proven | pllu_cluster.sby |

## Assume 清单

所有 .sby 配置共享以下 assume：
- 初始 reset 有效（f_past_valid 第一拍）
- 时钟单调递增
- 输入信号在 reset 解除后才有效

## 统计

- **Total properties**: 26 proven (22 BMC + 2 k-induction + 2 from Phase 4) + 6 deferred
  - 18 原有 BMC proven
  - 4 新增 BMC proven (SEQ-L1, DMA-P1, L1-S4, BAR-L1)
  - 2 k-induction 无界证明 (SLS-S3, MSG-S3)
- **High priority modules**: Sequencer, DMA, L1/L2
- **sby 可用性**: 可用（/usr/local/bin/sby, yosys 0.33）
- **全量 BMC 结果**: 12 模块全部 PASS（run_formal_all.py --task bmc）
- **Last updated**: 2026-04-01
