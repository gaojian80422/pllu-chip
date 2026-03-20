# pllu-chip 项目进度

## 当前状态

**Phase 1 Sub4 SoC集成 — 进行中** (15/15外设模块完成, 75 cocotb tests, 剩余: RiscvSubsystem集成+C固件+形式验证)

## 下一步

Phase 1 Sub4 剩余: Task 16 RiscvSubsystem(VexRiscv总线适配+全模块组装) → Task 17 C固件工具链 → Task 18 形式验证(3 BMC) → Task 19-20 回归+收尾

## 待解决问题

- P2: AxiLite4CrossbarFactory在SpinalHDL 1.12.0中不存在，AxiInterconnect已用手写地址解码器替代
- P2: VexRiscv IBus/DBus到AxiLite4的适配方案待Task 16确认

## 已完成

- Phase 1 Sub4 (进行中): SoC外设模块RTL(15模块+75 cocotb tests) — InterruptCtrl/Watchdog/RiscvSram/GlobalCtrl/GpioCtrl/UartCtrl/TimerCtrl/SpiFlashCtrl/SdController/PlluDebugBridge/AxiCdcBridge/LiteDRAM BlackBox/LiteEth BlackBox/AxiInterconnect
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
