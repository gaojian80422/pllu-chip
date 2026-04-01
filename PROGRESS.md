# pllu-chip 项目进度

## 当前状态

- 2976 sim+compiler 测试通过, RTL cocotb 362 测试通过
- **Fused Attention (Online Softmax)**: 支持任意长度序列
- **E2E 验证通过**: Qwen2.5-0.5B / Qwen2.5-0.5B-Instruct CPU vs PLLU 完全一致
- **TinyLlama-1.1B-Chat**: 编译+PLLU推理可出正确结果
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

### P1 — SmolLM2 PLLU 输出不正确

SmolLM2-135M hidden=576, kv_heads=3 在 64 PLLU 上输出错误。
- **根因**: local_dim=576/64=9（非8倍数），kv_heads=3 不整除 64
- **影响**: MAC 8-wide 阵列映射需要 padding/remapping
- **下一步**: 分析 PLLU 数据分片策略，适配非 8 倍数 local_dim

### P2 — 遗留设计债务

- OI-COMP-1: 旧 lowering 14-bit imm 溢出
- OI-COMP-2: CondBranchOp 未实现
- OI-RTL-2: GbE 中断缺 Sync2FF
- OI-RTL-1: DDR PHY CDC 集成

## 下一步

- **修复 SmolLM2 PLLU 数据分片** — 支持 local_dim 非 8 倍数 + kv_heads 不整除 PLLU 数
- 大模型 E2E（需 huggingface-cli login 后测 Llama-3.2-1B）
- FPGA 方向推进
