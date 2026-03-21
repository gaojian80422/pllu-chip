# 全仓库审查V2 发现记录

## 审查方法

6维度并行审查 → 5并行验证agent → 3批分严重性修复

### 审查维度
1. Python仿真层核心模块 (20个模块, ~2500行)
2. Python测试覆盖率 (331测试, 42条ISA全覆盖)
3. RTL计算单元 (MAC/VecAlu/LUT/Reduce/PQ/FeedbackMux/Fp16Ops)
4. RTL控制/存储 (Sequencer/DMA/L1/L2/Mesh/Msg/Barrier/CDC)
5. RTL SoC/平台 (PlluUnit/Cluster/SocCore/外设/平台层)
6. 跨层一致性 (spec/RTL/firmware/cocotb)

### 验证流程
5个并行验证agent逐一读源码确认每个问题：
- Python sim: 6项中确认4项, 误报2项(C2 LUT固定256条目是设计约束, I3 send_busy逻辑正确)
- RTL计算: 4项全部确认
- RTL控制: 6项中确认3项, 降级1项(C4→P2), 误报2项(I12最后赋值正确, I11有意设计)
- RTL SoC: 6项中确认1项(I15), 误报5项(C5 TODO占位, C6 SpinalHDL MUX非sequential, I13 toggle安全, I14 wPendingSlave保护, I16正常设计)
- 跨层: 4项中确认2项(I17/I19), 降级2项(C7/I18)

## 关键发现

### P0 阻塞 (2项)

**I1: DMA_REQ_2D 参数语义不一致** — sim/dma.py `transfer_2d()` 使用打包编码 `dst_val[15:8]=stride, [7:0]=row_width`，spec定义三个独立寄存器。这是从打包到独立的结构性变更，不是简单的参数反转。修复涉及4文件。

**I9: 2D DMA dstRowBase初始化错误** — DmaController SETUP_2D 中方向01(L1→DRAM)和11(L1→L2)的dstRowBase用了latchedL1Addr。多行2D传输从第2行起地址完全错误。

### P1 重要 (8项)

**C1: PREFIX_SUM写回崩溃** — reduce_execute返回ndarray, _write_reg对ndarray执行 `& 0xFFFF` TypeError。从未被测试触发因为PREFIX_SUM缺少Sequencer集成测试。

**C3: L2_STORE_V数据竞争** — L2写请求在L1数据锁存前发出。若L2先于L1授予grant, 写入init值0。修复: `io.l2.req := l2ReqReg && (!l2WrReg || l2WrDataLatched)`。

**I5: int32ToFp16 32级when链** — V1的int32ToFp16用32级when-elsewhen优先级链, V2已有CLZ分治优化。提取到Fp16Ops共享。

**I7: ReduceUnit纯组合500MHz时序** — 3级FP16树形加法纯组合, done=start。添加1级输出寄存器, 2周期完成。Sequencer已有WAIT_DONE机制兼容。

**I10: L2 forceRvGrant覆盖DMA** — 饥饿防护同时影响DMA, 违反spec "DMA>PLLU>RV"。DMA传输时间关键且长度有界, 不应被抢占。

**I15: TimerCtrl无W1C** — matched标志只能通过disable清除, 无软件清除机制。添加bit[2]=W1C。

**I17: InterruptCtrl默认8源** — GenerateVerilog独立生成用默认值8, 但系统实际9源(含UART bit8)。

**I2: Tile.run()未调sync_error_status** — 主循环从不同步错误状态, pllu.error_status始终为0。

### 误报分析 (8项排除)

最有价值的误报教训:

**C6 (UartCtrl RX is(10)在default之后)**: 审查agent按Scala match/case语义判断为死代码, 但SpinalHDL switch/is 生成硬件MUX, 所有分支都被综合, is(10)不是死代码。**教训: SpinalHDL审查必须了解其代码生成语义而非Scala运行时语义。**

**C5 (PlluAsicTop DRAM stub无B响应)**: 确实是AXI协议违规, 但标注为TODO占位, 是有意的占位而非遗漏。**教训: 审查应区分"代码不完整"和"代码有bug"。**

**I14 (AxiLiteCrossbar双接受)**: 表面上aw.ready在pending期间仍为True, 但wPendingSlave机制阻止了doWrite再次触发。需要理解SpinalHDL的"最后赋值生效"语义。**教训: 多级保护机制的审查需要追踪完整信号链, 不能只看单一信号。**

## 测试覆盖洞察

- 42条ISA指令全有单元测试, 但LOAD_L1_V最弱(仅间接覆盖)
- MAC三种模式bit-exact验证, FP16逐步截断累加匹配硬件
- Transformer端到端 cos_sim > 0.99
- 缺失: LOOP_END无匹配LOOP_START错误路径, PQ重复值, REDUCE_OP CUSTOM
