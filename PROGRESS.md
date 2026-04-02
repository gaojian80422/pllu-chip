# pllu-chip 项目进度

## 当前状态

- 2976 sim+compiler 测试通过, RTL cocotb 362 测试通过
- **Fused Attention (Online Softmax)**: 支持任意长度序列
- **E2E 验证通过**: Qwen2.5-0.5B / Qwen2.5-0.5B-Instruct CPU vs PLLU 完全一致
- **TinyLlama-1.1B-Chat**: 编译+PLLU推理可出正确结果
- **SmolLM2-135M-Instruct**: 编译+PLLU推理可运行，attention head remap 已修复
- 仿真器性能: ~24s/token
- **Weight manifest 重构**: 导出时写入权重清单，导入时按清单解析，消除硬编码模型结构

### Phase 1-6 验证路线图（全部完成）

- **Phase 1**: 4级回归 + CoverageDb + CoverPoint/CoverCross + 失败收集 + run_regression.py
- **Phase 2**: RandomGen + 10域随机验证(ISA/DMA/L2/Reduce/VEC/LUT/MAC/Barrier/Message/Exception) + 覆盖率驱动
- **Phase 3**: 算子审计29op + GQA修复 + 边界46测试 + 错误诊断 + Llama编译E2E
- **Phase 4**: 形式验证26 proven + 4新SVA + 2 k-induction + run_formal_all.py
- **Phase 5**: CDC/RDC + Lint signoff + 时钟域映射 + 跨域路径清单
- **Phase 6**: 收敛闭环 2976 passed + 305 bins覆盖 + signoff证据包

## 待解决问题

### P1 — SmolLM2 PLLU 输出不正确 → 已修复（attention head remap）

SmolLM2-135M hidden=576, kv_heads=3 在 64 PLLU 上输出错误。
- **根因**: `_match_projection_with_bias_sequence` 强制要求 bias_add，SmolLM2（LLaMA 架构）无 Q/K/V bias → attention_full 模式匹配失败 → head remap barriers 缺失
- **修复**: bias 变为可选 + attention_full IR 生成条件化 BiasAddOp
- **效果**: Layer 0 cosine 0.27→0.94，编译+运行不再产生重复 token
- **精度分析**: Attention cosine=1.0; numpy FP16 模拟 FFN 全链 cosine=1.0; 真实仿真 cos=0.94 → 误差在仿真器具体执行路径中 (P2)

### P2 — 遗留设计债务

- OI-COMP-1: 旧 lowering 14-bit imm 溢出
- OI-COMP-2: CondBranchOp 未实现
- OI-RTL-2: GbE 中断缺 Sync2FF
- OI-RTL-1: DDR PHY CDC 集成

## 下一步

- **SmolLM2 仿真器精度**: numpy FP16 模拟全链 cosine=1.0 但真实仿真 cos=0.94。误差不是 FP16 固有限制，而是仿真器执行路径特有。需 barrier hook 逐步抓取仿真器中间值对比
- 大模型 E2E（需 huggingface-cli login 后测 Llama-3.2-1B）
- FPGA 方向推进
