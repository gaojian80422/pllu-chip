# 全仓库审查发现

## 审查方法

6 个并行审查 agent，每个专注一个维度：
1. 核心计算单元 RTL (MAC/VecAlu/LUT/Reduce/FeedbackMux/FP16/PQ)
2. 控制单元 RTL (Sequencer/SeqDecode/LoopStack/RegFile)
3. 存储+SoC集成 RTL (L1/L2/DMA/Mesh/AXI/CDC/PlluUnit/Cluster)
4. Python 仿真模型 (全部 20 个 sim 模块)
5. 测试覆盖度 (sim tests + cocotb tests 覆盖矩阵)
6. SoC 外设 RTL (全部外设 + 平台 Top)

总计发现: P0×4, P1×22, P2×~20, P3×~15

## 关键发现

### readSync 一致性问题 (跨多个模块)

**最重要的系统性发现**: SpinalHDL `readSync` 有 1 周期延迟，但多个模块在 grant 同周期捕获数据。影响范围：
- DMA Controller: DRAM/L2 读数据捕获 (Fix-4)
- DMA Controller: 描述符队列出队 (Fix-1, P0)
- L2 AXI adapter: rvRdData 捕获 (Fix-5)
- PlluL2Bridge: plluGrant 提前 1 拍 (Fix-6)
- L2_STORE_V: L1 数据盲锁存 (Fix-10)

**根因**: readSync 的 1 周期延迟是隐式的，容易在 FSM 设计中遗忘。

### AXI 协议合规性 (跨总线模块)

多个 AXI 模块违反协议假设：
- AxiLite4SimpleArbiter: 无条件置 ready 导致地址丢失 (Fix-2, P0)
- AxiLiteCrossbar: slave valid 只持续 1 周期 (Fix-2 part B)
- PlluDebugBridge: AW/W 互锁 (P2, 未修)

### FP16 边界行为 (计算单元)

- Denorm 处理错误: hidden bit=1 而非 0，~5000x 量级偏差 (Fix-12)
- fp16_gt 两份实现不一致: Fp16Ops 版处理 +0/-0，ReduceUnit 版不处理 (Fix-11)
- PriorityQueue 无符号比较: 负 FP16 值被当作最大值 (Fix-13)

### 信号语义不匹配

- Sequencer 同步信号是脉冲但下游可能需要 level (Fix-8)
- WAIT_DMA 功能链完全断开: waitDma 硬连线 False (Fix-3, P1)

### Python sim 与 RTL 偏离

- VEC_OP lane_mask 从未传递 (Fix-16, P0)
- L2_LOAD_V/STORE_V stall 无唤醒路径 (Fix-17)
- DMA 地址约定: sim/RTL 一致但规格文本不准确 (Fix-18)
- LUT inv_range: sim 用 float32 但硬件用 FP16 (P2, 未修)

### ARGMAX/ARGMIN 结果格式 (P0, 已修复)

RTL Sequencer 从 ReduceUnit 32-bit 结果中取 `[15:0]`（value）写入 R[dst]，但规格要求 R[dst]=index（`[31:16]`）。且 R[dst+1]（value）从未被写入。Python sim 实现正确。

**根因**: ReduceUnit 输出打包为 `[31:16]=index, [15:0]=value`，Sequencer 无条件取低 16-bit，未区分 ARGMAX/ARGMIN 和普通 reduce ops。

**修复**: Sequencer 增加 `isArgOp` 判断选择 `[31:16]` 写 R[dst]，新增 `argWritePending` 延迟写机制（+flushNext bubble）在下一周期写 R[dst+1]=value。

### 测试覆盖缺口 (Top 5)

1. ISA 编解码无 RTL 级直接测试
2. SoC 外设无 Python sim 模型 (无交叉验证)
3. L1 时隙调度在 sim 中未建模
4. 多 PLLU 协作无端到端 RTL 测试
5. NaN/Inf 传播未在 MAC/VecAlu 中系统测试

## 时序关键路径观察 (未修, 留待 FPGA)

- VecAlu: 14 ops 全并行组合 (24+ FP16 乘法器)
- ReduceUnit PREFIX_SUM: 7 级 FP16 加法级联
- LutUnit Cycle 0: 2×FP16 乘 + 1×FP16 减 + 优先编码器
- MacArray dequant: 8× INT32→FP16 + 8× FP16 乘
