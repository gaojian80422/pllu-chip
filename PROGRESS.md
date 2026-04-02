# pllu-chip 项目进度

## 当前状态

- 2977 sim+compiler 测试通过, RTL cocotb 362 测试通过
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

### P1 — SmolLM2 PLLU 输出不正确 → 已修复（attention head remap + K-tile 寄存器冲突）

SmolLM2-135M hidden=576, kv_heads=3 在 64 PLLU 上输出错误。
- **修复 1**: bias 变为可选 + attention_full IR 生成条件化 BiasAddOp (cosine 0.27→0.94)
- **修复 2**: `_lower_input_load` epilogue InputLoad 用 R4 代替 R12 存放 L2 偏移，避免覆盖 prologue 设置的 step 值。K_tiles=2 时 DmaPrefetch 用错误步长读取 DRAM 权重 (cosine 0.94→0.999996)
- **根因**: `_lower_input_load` 和 `_lower_dma_prefetch` 共用 R12 寄存器导致冲突。仅 K_tiles≥2 的投影受影响（如 down_proj K=1536）

### P2 — 遗留设计债务

- OI-COMP-1: 旧 lowering 14-bit imm 溢出
- OI-COMP-2: CondBranchOp 未实现
- OI-RTL-2: GbE 中断缺 Sync2FF
- OI-RTL-1: DDR PHY CDC 集成

## 下一步

- 大模型 E2E（需 huggingface-cli login 后测 Llama-3.2-1B）
- FPGA 方向推进
