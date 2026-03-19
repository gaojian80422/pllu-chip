# pllu-chip 项目进度

## 当前状态

**Phase 0 仿真器开发 — 核心功能完成** (248个测试通过)

**Phase 0.5 仿真器完善 — 待启动** (补齐RTL黄金参考所需的缺失功能和测试)

## 待解决问题

- P1: DMA_REQ_2D 指令仿真未实现(pllu.py回调为lambda: None)
- P1: 错误条件未建模(illegal_inst/dma_bounds/route_fail/barrier_timeout)
- P2: Debug Unit未仿真(性能计数器/错误检测对RTL验证有价值)
- P2: 缺少多层循环(32层)端到端测试
- P2: 缺少RoPE工作流测试(R2位置编码+L2 cos/sin表)
- P2: 缺少GQA条件KV写入测试(pllu_id%4==0)
- P2: test_e2e.py 为空(TODO)

## 下一步

Phase 0.5: 仿真器完善 — 补齐差距后作为RTL黄金参考
Phase 1: RTL开发 (SpinalHDL) — 五层验证体系(cocotb+形式验证+CDC+Lint+FPGA)

## 验证策略更新

dev_guide.md §6 已更新为五层验证体系:
- L1: pytest仿真器测试 | L2: cocotb RTL验证 | L3: SymbiYosys形式验证
- L4: Lint+CDC+RDC静态分析 | L5: FPGA原型验证

## 已完成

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
