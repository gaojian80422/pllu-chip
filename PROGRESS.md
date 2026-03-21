# pllu-chip 项目进度

## 当前状态

**Phase 2 准备: SoC 平台分层解耦 — 完成** (Python 301 tests + cocotb 9 tile tests PASS)

- PlluTileTop → PlluSocCore + PlluSimTop 三层分离
- 新增 PhysicalPorts（DramPort/SdPort/SpiPort）
- SdController/SpiFlashCtrl 连接到 MMIO + 物理端口暴露
- GbE 改为 AxiLite 预留接口
- PlluFpgaTop/PlluAsicTop 骨架就绪

## 下一步

Phase 2: FPGA验证 (8 PLLU配置上FPGA, 实现 PlluFpgaTop)
- Top 3 缺口: PlluFpgaTop实现 → DDR4接入 → RISC-V DRAM stub修复

## 待解决问题

- P2: ReduceUnit SUM/PREFIX_SUM 仍用整数加法(已知简化, 需替换为FP16加法器) — Chunk C 后台修复中
- P2: DMA Controller 缺超时机制 — 低风险, Phase 2 补充
- P2: RISC-V DRAM 访问 stub(读返回0/写丢弃) — 启动链路依赖, Phase 2 修复
- P3: 中断映射 RTL bit4=Watchdog vs spec bit4=温度告警 — 需确认

## 已完成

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
