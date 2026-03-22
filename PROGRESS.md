# pllu-chip 项目进度

## 当前状态

**FPGA前测试覆盖增强完成** (Python 504 PASS + Verilator 38模块 PASS + Icarus 38模块 PASS)

Python sim: 504测试(42文件), 代码覆盖率97%(行+分支), RTL: 367测试(双仿真器)

FPGA前测试增强(本轮):
- P0: 中断映射文档化+注释修正(RISC-V DRAM stub待SpinalHDL改动)
- P1: 8个随机测试文件(ISA/MAC/VEC/LUT/DMA/Barrier/L2/异常注入), 22个新测试
- P3: 4个E2E测试(attention/多token/背压/32层稳定性), 7个新测试
- P4: Verilator lint + CDC/RDC检测脚本 + 顶层Makefile
- P5: conftest功能覆盖收集器(12组~130bin) + pytest-cov集成
- 基础设施: docs/test_guide.md + pytest markers(smoke/nightly/slow) + 随机种子fixture
- 尾部: PROMPT.md Ralph Loop退出条件修复
- 设计规格: docs/superpowers/specs/2026-03-22-pre-fpga-test-enhancement-design.md
- 实施计划: docs/superpowers/plans/2026-03-22-pre-fpga-test-enhancement.md

自主验证循环(迭代1-8): 475测试→504测试, 连续全绿

## 下一步

Phase 2: FPGA验证
- DDR4 MIG IP 接入 (替换 PlluFpgaTop DRAM stub)
- XDC 约束文件 + Vivado 综合
- FPGA 板上功能验证 (UART 通信 → IRAM 加载 → 基础指令执行)

待完成(本轮未做):
- P0: RISC-V DRAM stub真实化(需SpinalHDL改动)
- P2: 形式验证属性扩展(16条新属性, 需SpinalHDL改动)
- MAC双缓冲PlluUnit预加载时序

## 待解决问题

| 问题 | 严重度 | 后续处理 |
|------|--------|---------|
| RISC-V DRAM stub(读返回0/写丢弃) | P0 | 需改PlluSocCore接入AxiInterconnect |
| 形式验证16条新属性 | P2 | SpinalHDL formal块添加assert |
| MAC双缓冲PlluUnit预加载时序 | P2 | 基础设施已就绪，需改PlluUnit MAC驱动时隙 |

## 已完成

- FPGA前测试覆盖增强: 随机验证+E2E长workload+lint/CDC/RDC+覆盖率, 475→504 tests, 代码覆盖97%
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
