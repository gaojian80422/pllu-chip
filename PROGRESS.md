# pllu-chip 项目进度

## 当前状态

Phase 0 仿真器开发 — Step 10 设计完成，准备写实现计划并执行

## 当前进行中

Step 10: tile.py + 协作测试 — spec 已通过审查
- spec: docs/superpowers/specs/2026-03-19-step10-tile-integration-design.md
- 下一步: writing-plans → subagent-driven-development

## 待办

- Step 10 实现: Tile类 + test_gemm + test_layernorm + test_attention + test_ffn + test_transformer

## 已完成

- Step 9: Pllu完整集成 — 24个回调绑定+L2 SRAM+GEMM/SiLU/DMA验收+PLLUNode迁移, 11个测试
- R10变更: RoPE预计算+寄存器约定(R1=pllu_id,R2=position)+L2空间划分+算子限制清单
- Step 8: Message+Mesh+Barrier — 消息接口(4端口逐跳路由)+Barrier同步(树形归约6周期)+Sequencer stall/resume+PLLUNode集成, 40个测试
- R9变更: SET_LUT范围配置、VEC DIV→保留、LUT新增Exp/Tanh/Reciprocal表、ONNX/多模态/多芯片文档
- Step 7: Feedback+L1+DMA — 反馈总线、L1双缓冲、DMA传输, 13个测试
- Step 6: Reduce+PQ — 6种归约+top-k队列, 22个测试
- Step 5: LUT — 256条目+范围配置+6种预置表, 19个测试
- Step 4: VEC ALU — 14种操作(DIV已保留), 42个测试
- Step 3: MAC Array — W4A4/W4A8/FP16+dequant, 16个测试
- Step 2: Sequencer — 40条指令, 3级嵌套循环, 31个测试
- Step 1: ISA编解码 — 40条指令往返一致, 35个测试
