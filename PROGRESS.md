# pllu-chip 项目进度

## 当前状态

**全仓库审查V2 — 38项修复全部完成** (Python 331 tests PASS, Verilog全量编译通过)

V2审查: 6维度并行审查→5验证agent排除8项误报→38项确认修复(P0×2+P1×8+P2×6+P3×4+Minor×18)
- 第1批(P0+P1, 10项): I1 DMA_REQ_2D参数语义+I9 dstRowBase+C1 PREFIX_SUM+C3 L2_STORE_V+I2 sync_error+I5 CLZ提取+I7 ReduceUnit流水线+I10 L2优先级+I15 TimerCtrl W1C+I17 InterruptCtrl 9源
- 第2批(P2+P3, 10项): C4 IRAM guard+I4 INT4打包+I8 MacArray删除+I18/I19文档+C7固件清理+I6/I11/I13注释+C5 AsicTop防御
- 第3批(Minor, 18项): LUT精度/Loader注释/clear_error/VecAlu注释/LUT断言/FTZ文档/DMA TODO/AxiStubs去重/syncReset TODO/Watchdog文档/L2SramSim命名/axi超时/Makefile/link.ld/random迁移/测试归位/pyproject

## 下一步

Phase 2: FPGA验证
- DDR4 MIG IP 接入 (替换 PlluFpgaTop DRAM stub)
- XDC 约束文件 + Vivado 综合
- FPGA 板上功能验证 (UART 通信 → IRAM 加载 → 基础指令执行)
- cocotb RTL 测试适配（VecAlu 2周期/LUT 3周期/MacV2 新接口）

## 待解决问题

| 问题 | 严重度 | 后续处理 |
|------|--------|---------|
| SD 控制器响应/数据传输 | P1 | 需要 SD 启动时实现 |
| PQ k 编码 | P1 | 验证后决定 |
| cocotb 测试适配新RTL接口 | P1 | FPGA Phase 2 前 |
| MAC 脉动阵列权重双缓冲 | P2 | 性能优化 |

## 已完成

- 全仓库审查33项全量修复: Spec1(Python仿真8 bug+5测试) + Spec2(RTL P0×2+VecAlu流水线+LUT流水线+MacV2脉动阵列+计数器/FIFO/stop) + Spec3(DMA_STATUS+FPGA IRAM+DECERR+L2 AXI+AsyncFifo+CDC+L2 32-bank+2D DMA+PlluFpgaTop+PlluAsicTop), 331 tests PASS, hardware_spec v2.1
- 全仓库审查修复(20项): P0×4(DMA描述符off-by-one+AXI仲裁器地址丢失+VEC_OP lane_mask 8-bit+ISA编码修正) + P1×16(DMA读时序WAIT_DATA+WAIT_DMA功能链+L2 AXI grant检查+PlluL2Bridge读延迟+L1 debug/RMW冲突+L2_STORE_V seqGrant+Sequencer同步信号锁存+LOOP_START errorReg+ReduceUnit fp16_gt统一+FP16 denorm flush-to-zero+PQ负数比较+UART FIFO竞争+UART IRQ 9源+L2 stall唤醒+ARGMAX结果格式修正+硬件规格更新), 303 tests PASS
- 未解决问题修复(4项): ReduceUnit fp16Add升级为Fp16Ops.fp16_add + DMA超时机制(20-bit可配+sticky error+read-to-clear) + RISC-V DRAM接入LiteDRAM(删stub+io.rvDramAxi) + 中断映射修正(bit4=TempAlert+bit5=Watchdog+新增TempAlert模块+GlobalCtrl TEMP_THRESHOLD@0x38), 全量回归PASS
- SoC平台分层解耦: PlluTileTop→PlluSocCore+PlluSimTop(三层分离)+PhysicalPorts(DramPort/SdPort/SpiPort)+SD/SPI真实连接+GbE AxiLite预留+FpgaTop/AsicTop骨架, 全量测试PASS
- 全仓库审查修复(26项): P0×4修复(L2数据路径128-bit+PlluTileTop L2仲裁用PlluL2Bridge+rx_msg_ack连接+消息payload 128-bit) + P1×7修复(sim L2 stall+VecAlu NaN处理+调试L1读+L2 RV饥饿防护+Watchdog中断+Barrier复位+FIFO深度) + P2×8修复 + 文档修正6处
- RTL去重重构: 死计数器修复+RoundRobinArbiter提取+AxiLiteCrossbar提取 — Sequencer暴露stallType(3种stall分别计数)+DmaRequestArbiter/PlluL2Bridge共享仲裁核心+AxiInterconnect/MmioDecoder共享crossbar基类, 全量cocotb+3 BMC PASS
- 代码清理: sim层simplify(净减53行) — Python sim补齐L2_LOAD_V/L2_STORE_V+共享test_utils(消除~20重复函数)+热路径优化(寄存器list化/L1纯字节操作)+INT4解包合并+Tile默认DRAM降至1MB
- Phase 1.5: RTL加固+L2直接访问(ISA 42条+PlluL2Bridge+评审9项修复+3数据路径修复) — L2_LOAD_V/L2_STORE_V新ISA指令+PlluL2Bridge(round-robin仲裁)+Sequencer stall机制(5种WAIT指令真正阻塞PC)+评审修复+数据路径修复+全量回归PASS
- Phase 1 Sub5: 顶层集成(6新模块+42 cocotb tests+2 BMC) — PlluUnit+MeshInterconnect+PlluCluster+DmaRequestArbiter+MmioDecoder+PlluTileTop, 全量sim配置Verilog编译通过+BMC(PlluUnit+PlluCluster PASS)
- Phase 1 Sub4: SoC集成(18模块+~88 cocotb tests+3 BMC+C固件) — VexRiscv RV32IMC+Axi4ToAxiLite4+AxiLite4SimpleArbiter+AxiInterconnect(手写解码器)+AxiCdcBridge(5通道toggle CDC)+全外设(InterruptCtrl/Watchdog/RiscvSram/GlobalCtrl/GPIO/UART/Timer/SPI/SD)+PlluDebugBridge+LiteDRAM/LiteEth BlackBox+C固件工具链(riscv64-linux-gnu-gcc)
- Phase 0.5e: MoE端到端工作流(+12个测试) — 参数化框架(MoEConfig/L2Layout/Weights)+numpy参考+Tile仿真驱动(Router PQ+Expert FFN微程序+Combiner加权求和)+修复sequencer _write_reg float16
- Phase 1 Sub3: 存储系统RTL(8模块+~30 cocotb tests+4 BMC) — CDC(Sync2FF/PulseSync/HandshakeSync/AsyncFifo)+L1Sram(时隙+双缓冲)+L2Sram(优先级仲裁)+DmaController(队列+4方向)+BarrierTree(6周期释放)
- Phase 0.5d: .pllu微程序加载器(+9个测试) — PlluModelLoader/Writer + 测试夹具生成(2层4头dim=16) + 往返一致性验证
- Sub2 T9: SymbiYosys形式验证 — SeqLoopStack BMC PASS(depth=20,13s) + MsgFifo BMC PASS(depth=15,50s) + Sequencer BMC PASS(depth=10,boolector 1s)
- Phase 1 Sub2: 控制单元RTL(7模块+~40 cocotb tests) — Sequencer(2级流水线,40指令)/MsgFifo/MsgInterface + 形式断言(内联)
- Phase 0.5c: Debug Unit仿真(+6个测试) — 5个性能计数器+alive_counter+DMA stall估算+Pllu集成
- Phase 1 Sub1: 计算单元RTL(6模块+69 cocotb tests) — FeedbackMux/PQ/Reduce/VecAlu/LUT/MAC + SpinalHDL环境
- Phase 0.5b: 计算单元配套(+8个测试) — FP16舍入边界+Online Softmax精度链
- Phase 0.5a: 仿真器完善(+16个测试) — DMA_REQ_2D实现+error_status统一+32层循环+RoPE+GQA+E2E
- Step 10: Tile级协作 — Tile类(64 PLLU+Mesh+L2+DRAM)+GEMM/LayerNorm/FFN/Attention/Transformer验收, 14个测试
- Step 9: Pllu完整集成 — 24个回调绑定+L2 SRAM+GEMM/SiLU/DMA验收+PLLUNode迁移, 11个测试
- R10变更: RoPE预计算+寄存器约定(R1=pllu_id,R2=position)+L2空间划分+算子限制清单
- Step 8: Message+Mesh+Barrier — 消息接口(4端口逐跳路由)+Barrier同步(树形归约6周期)+Sequencer stall/resume, 40个测试
- R9变更: SET_LUT范围配置、VEC DIV→保留、LUT新增Exp/Tanh/Reciprocal表、ONNX/多模态/多芯片文档
- Step 7: Feedback+L1+DMA — 反馈总线、L1双缓冲、DMA传输, 13个测试
- Step 6: Reduce+PQ — 6种归约+top-k队列, 22个测试
- Step 5: LUT — 256条目+范围配置+6种预置表, 19个测试
- Step 4: VEC ALU — 14种操作(DIV已保留), 42个测试
- Step 3: MAC Array — W4A4/W4A8/FP16+dequant, 16个测试
- Step 2: Sequencer — 40条指令, 3级嵌套循环, 31个测试
- Step 1: ISA编解码 — 40条指令往返一致, 35个测试
