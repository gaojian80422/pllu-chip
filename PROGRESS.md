# pllu-chip 项目进度

## 当前状态

**全仓库审查V2 — 38项修复全部完成** (Python 331 tests PASS, Verilog全量编译通过)

V2审查: 6维度并行审查→5验证agent排除8项误报→38项确认修复(P0×2+P1×8+P2×6+P3×4+Minor×18)
- 第1批(P0+P1, 10项): I1 DMA_REQ_2D参数语义+I9 dstRowBase+C1 PREFIX_SUM+C3 L2_STORE_V+I2 sync_error+I5 CLZ提取+I7 ReduceUnit流水线+I10 L2优先级+I15 TimerCtrl W1C+I17 InterruptCtrl 9源
- 第2批(P2+P3, 10项): C4 IRAM guard+I4 INT4打包+I8 MacArray删除+I18/I19文档+C7固件清理+I6/I11/I13注释+C5 AsicTop防御
- 第3批(Minor, 18项): LUT精度/Loader注释/clear_error/VecAlu注释/LUT断言/FTZ文档/DMA TODO/AxiStubs去重/Watchdog文档/L2SramSim命名/axi超时/Makefile/random迁移/测试归位

## 下一步

Phase 2: FPGA验证
- DDR4 MIG IP 接入 (替换 PlluFpgaTop DRAM stub)
- XDC 约束文件 + Vivado 综合
- FPGA 板上功能验证 (UART 通信 → IRAM 加载 → 基础指令执行)
- cocotb RTL 测试适配（VecAlu 2周期/LUT 3周期/MacV2 新接口/ReduceUnit 2周期）

cocotb测试V2审查适配已完成:
- test_timer_ctrl: matched读回+W1C测试(I15)
- test_sequencer: IRAM写保护(C4)+L2_STORE_V guard(C3)
- test_l2_sram: DMA无条件优先级(I10)
- test_interrupt_ctrl: 9源UART(I17)
- test_dma_controller: 2D DMA(I9)
- test_mac_array: CLZ FP16等价性(I5)

## 待解决问题

| 问题 | 严重度 | 后续处理 |
|------|--------|---------|
| SD 控制器响应/数据传输 | P1 | 需要 SD 启动时实现 |
| PQ k 编码 | P1 | 验证后决定 |
| MAC 脉动阵列权重双缓冲 | P2 | 性能优化 |
| DmaController 1D/2D传输逻辑去重 | P2 | M7 TODO已标注 |
| 2D DMA地址溢出检测 | P2 | M8 TODO已标注 |
| PlluFpgaTop/AsicTop syncReset使用 | P2 | M10 TODO已标注 |

## 已完成

- cocotb测试V2审查适配(8项): TimerCtrl W1C/Sequencer IRAM guard+L2_STORE_V/L2Sram DMA优先级/InterruptCtrl 9源/DMA 2D/MAC CLZ
- 全仓库审查V2修复(38项): 6维度审查→5验证agent排除8误报→3批修复(P0×2+P1×8+P2×6+P3×4+Minor×18), 331 tests PASS, 15 commits
- 全仓库审查33项全量修复: Spec1(13项)+Spec2(9项)+Spec3(11项), 331 tests PASS, hardware_spec v2.1
- 全仓库审查修复(20项): P0×4+P1×16, 303 tests PASS
- 未解决问题修复(4项): ReduceUnit fp16Add+DMA超时+RISC-V DRAM接入+中断映射
- SoC平台分层解耦: PlluSocCore+PlluSimTop三层分离+PhysicalPorts
- 全仓库审查修复(26项): P0×4+P1×7+P2×8+文档修正6处
- RTL去重重构: RoundRobinArbiter+AxiLiteCrossbar提取
- 代码清理: sim层simplify(净减53行)
- Phase 1.5: RTL加固+L2直接访问(ISA 42条+PlluL2Bridge)
- Phase 1 Sub5: 顶层集成(6新模块+42 cocotb+2 BMC)
- Phase 1 Sub4: SoC集成(18模块+~88 cocotb+3 BMC+C固件)
- Phase 0.5e: MoE端到端工作流(+12测试)
- Phase 1 Sub3: 存储系统RTL(8模块+~30 cocotb+4 BMC)
- Phase 0.5d: .pllu微程序加载器(+9测试)
- Sub2 T9: SymbiYosys形式验证(3 BMC PASS)
- Phase 1 Sub2: 控制单元RTL(7模块+~40 cocotb)
- Phase 0.5c: Debug Unit仿真(+6测试)
- Phase 1 Sub1: 计算单元RTL(6模块+69 cocotb)
- Phase 0.5b: 计算单元配套(+8测试)
- Phase 0.5a: 仿真器完善(+16测试)
- Step 10: Tile级协作(14测试)
- Step 9: Pllu完整集成(11测试)
- Step 8: Message+Mesh+Barrier(40测试)
- Step 7: Feedback+L1+DMA(13测试)
- Step 6: Reduce+PQ(22测试)
- Step 5: LUT(19测试)
- Step 4: VEC ALU(42测试)
- Step 3: MAC Array(16测试)
- Step 2: Sequencer(31测试)
- Step 1: ISA编解码(35测试)
