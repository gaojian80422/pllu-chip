# pllu-chip 项目进度

## 当前状态

**MLIR编译器 Phase 1 Chunk 1 完成** — 编译器基础框架 53 tests PASS + sim 1359 tests 未受影响

编译器: GGUF快速路径 + 共享后端(.pllu生成/RoPE/LUT/权重打包/deploy) + CLI

## 下一步

- 编译器 Phase 1 Chunk 2: PlluLow/PlluHigh MLIR Dialect (C++/TableGen + Python bindings)
- 编译器 Phase 2: ONNX/PyTorch前端 + 核心lowering Passes
- 40 个 skipped 测试需 RTL(cocotb)/Vivado/SymbiYosys 环境
- FPGA 验证准备(待板子到手)

## 待解决问题

无。(Verilator lint 11模块FAIL已waiver — SpinalHDL单文件lint限制，全芯片综合无影响)

## 已完成

- MLIR编译器Phase 1 Chunk 1: 基础框架, 53 tests, CompilerModel+PlluWriter(.pllu往返)+RoPE表+LUT 6函数+权重打包(FP16/INT4)+GGUF导入骨架+deploy.json+CLI入口+端到端集成验证
- P2修复: MAC双缓冲预加载(RTL MacArrayV2+PlluUnit) + L2 ECC sim模型(SEC-DED), 1357→1359P, 42→40S
- Phase 10-12: 基础设施+物理预估+DFT, +94 tests(覆盖率模型38+突变测试17+物理预估10+DFT/编译器29), 13 skip(Vivado/BIST/MLIR), 42条opcode全覆盖元测试+MAC三模式+DMA 4×4交叉+VEC 14操作+Reduce 7操作+Mesh全对56对+8中断源+5 error位+突变检测(MAC/VEC/LUT/Reduce/Sequencer/DMA)+10次确定性+CDC边界4原语+3配置可实例化+.pllu加载执行+汇编器42条往返+CI回归脚本
- Phase 8 Step 8.1-8.8 + Phase 9 Step 9.1-9.5: 形式属性+安全+Debug+可靠性, +102 tests(形式属性35+安全故障注入32+Debug可靠性35), DMA有界活性/Sequencer无永久stall/Barrier 6周期释放/数据写读完整性/复位传播+MMIO越界安全/DMA bounds error/L1隔离/Debug读全状态/Debug写不破坏+error_status 5位逐个触发/error clear恢复/损坏指令halt+Debug单步/断点/trace/FSM全状态可达/reset恢复+1000 token连续推理稳定性
- Phase 6 Step 6.1-6.3 + Phase 7 Step 7.1-7.4: 固件协同+压力测试, +38 tests(固件协同17+压力测试21), boot-config-infer全路径+MMIO寄存器读写一致/只读约束/运行时更新+barrier广播同步+参数表高地址寄存器算术+FIFO满反压stall+DMA洪水100次+全模块同时负载+10000+周期长运行+反压链路MAC→VEC→LUT→Reduce+数据模式全0/全1/Walking-one/Checkerboard/负值/FP16max+反馈mux全16路由+L1双缓冲MAC-DMA隔离
- Phase 5 Step 5.4-5.7: 模型机制深度验证, +15 tests(GQA KV写入3+32层循环4+RoPE预计算3+模型切换3+综合2), GQA仅mod4写入+DMA计数监控+地址递增, 32次LOOP_START/END+参数表LOAD_L1+状态隔离+逐层对比, RoPE表L2加载+偏移计算+bit-exact DMA, 模型清理+权重热替换+冷启动一致性
- Phase 5 Step 5.1-5.3: 端到端推理深度验证, +14 tests(单层精度7+多层3+多token4), 单层cosine>0.99, 4层>0.97, 8层>0.95, W4A4/FP16模式, 多配置(hidden_dim 32/64/128, num_heads 2/4/8), 10token连续生成, prefill→decode切换, logits DMA→L2验证
- MLIR编译器设计: 全栈MLIR方案(PlluHigh+PlluLow), 15 Pass, GGUF/ONNX/PyTorch三路径, 2轮spec review通过
- Phase 4 Step 4.1-4.5: AXI协议深度验证, +49 tests(协议合规5+ordering 2+AXI-Lite合规4+死锁/仲裁6+地址空间14+MMIO解码8+寄存器模型12+系统集成8), 8 skip(RTL-only), Python参考模型: AxiInterconnect+MmioDecoder+Crossbar状态机+仲裁器
- Phase 4 Step 4.5-4.14: SoC外设深度验证, +39 tests(error_status 8+性能计数器 11+cycle_count 6+计数器溢出 4+联合验证 4+覆盖收集 6), 19 skip(中断/WDT/Timer/SPI/温度/GbE/电源=RTL-only)
- Phase 3 Step 3.1-3.8: 互联+DMA深度验证, +101 tests(Mesh 14+消息 22+Barrier 29+DMA 36), 全对全28对+拥塞/死锁+256B上限+掩码Barrier+2D stride+地址全路径+RR仲裁+中断恢复
- Phase 2 Step 2.1-2.3: 存储系统深度验证, +26 tests, L1时隙调度模型(8slot RTL对标)+双缓冲XOR穷举+L2多端口仲裁模型(优先级+反饥饿)+公平性10K周期
- Phase 2 Step 2.4-2.6: 存储系统深度验证, +41 tests(L2边界17+ECC 5+IRAM 19), L2容量/越界/wrap/FPGA-ASIC差异+ECC状态位+IRAM满载/部分/覆盖/128深度/边界指令
- Phase 1 Step 1.1-1.9: 数据通路+ISA深度验证, +334 tests(504→838), MAC/VEC/LUT/Reduce/Dequant/ISA/Sequencer全覆盖
- Phase 0.5 Spec一致性快检: 28P/0F/3W, Timer时钟域+TEMP_THRESHOLD spec已修正
- 深度验证总计划设计: 编译器(MLIR)+13 Phase ~85项, 2轮spec review通过
- FPGA前测试覆盖增强(全量): 设计→规划→实施, 475→504 tests, 覆盖率97%, 详见devlog
- 形式验证P2扩展: PC界限+DMA done跟踪+Barrier掩码, BMC深度25-30, 12模块全PASS
- RISC-V DRAM stub: 确认已接入LiteDramBlackBox(非stub), PROGRESS旧记录已清理
- 测试覆盖增强: 矩阵驱动补齐113个测试(sim 38+RTL 75), 624→737 tests, docs/test_coverage_matrix.md
- 剩余6项修复: syncReset CDC+去SD控制器+PQ k编码+2D DMA溢出检测+DMA去重+MAC双缓冲基础设施, 331 tests PASS
- cocotb测试V2适配: 框架统一(conftest/axi_helpers)+ReduceUnit重写+5适配+8新增专项测试
- 全仓库审查V2修复(38项): 3批修复(P0×2+P1×8+P2×6+P3×4+Minor×18), 331 tests PASS
- 全仓库审查33项全量修复: Spec1(13项)+Spec2(9项)+Spec3(11项), hardware_spec v2.1
- 全仓库审查修复(20项): P0×4+P1×16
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
