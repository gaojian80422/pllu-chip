# pllu-chip 项目进度

## 当前状态

- 2977 sim+compiler 测试通过, RTL cocotb 362 测试通过
- **Fused Attention (Online Softmax)**: 支持任意长度序列
- **E2E 验证通过**: Qwen2.5-0.5B / Qwen2.5-0.5B-Instruct CPU vs PLLU 完全一致
- **TinyLlama-1.1B-Chat**: 编译+PLLU推理可出正确结果
- **SmolLM2-135M-Instruct**: 编译+PLLU推理 Layer 0 cosine=0.999996 vs CPU
- 仿真器性能: ~24s/token
- **Weight manifest 重构**: 导出时写入权重清单，导入时按清单解析，消除硬编码模型结构

### 已验证模型矩阵

| 模型 | hidden | heads/kv | 编译 | PLLU E2E | CPU 一致 |
|------|--------|----------|------|---------|---------|
| Qwen2.5-0.5B | 896 | 14/2 | ✅ | ✅ | 100% (top token) |
| Qwen2.5-0.5B-Instruct | 896 | 14/2 | ✅ | ✅ | 100% |
| TinyLlama-1.1B-Chat | 2048 | 32/4 | ✅ | ✅ | 待验证 |
| SmolLM2-135M-Instruct | 576 | 9/3 | ✅ | ✅ | 99.9996% (Layer 0) |

### Phase 1-6 验证路线图（全部完成）

- **Phase 1**: 4级回归 + CoverageDb + CoverPoint/CoverCross + 失败收集 + run_regression.py
- **Phase 2**: RandomGen + 10域随机验证(ISA/DMA/L2/Reduce/VEC/LUT/MAC/Barrier/Message/Exception) + 覆盖率驱动
- **Phase 3**: 算子审计29op + GQA修复 + 边界46测试 + 错误诊断 + Llama编译E2E
- **Phase 4**: 形式验证26 proven + 4新SVA + 2 k-induction + run_formal_all.py
- **Phase 5**: CDC/RDC + Lint signoff + 时钟域映射 + 跨域路径清单
- **Phase 6**: 收敛闭环 2976 passed + 305 bins覆盖 + signoff证据包

## 待解决问题

### P2 — 遗留设计债务

- ~~OI-RTL-2: GbE 中断缺 Sync2FF~~ → 已修复
- ~~OI-COMP-1: 旧 lowering 14-bit imm 溢出~~ → 已删除旧 lowering 路径
- ~~OI-COMP-2: CondBranchOp 未实现~~ → 已实现 (pllu_active_lt / pllu_mod)
- OI-RTL-1: DDR PHY CDC 集成（需 DDR IP 选型后处理）

## 已完成

- SmolLM2 attention head remap (bias 可选) + K-tile 寄存器冲突修复 → cosine 0.27→0.999996
- OI-RTL-2: GbE 中断 Sync2FF CDC 同步
- OI-COMP-1: 删除旧 lowering 路径 (-1204 行 + 3 测试文件)
- OI-COMP-2: CondBranchOp 实现 (pllu_active_lt / pllu_mod 条件)
- Weight manifest 多模型兼容
- Phase 1-6 验证路线图

## 下一步

- 大模型 E2E（需 huggingface-cli login 后测 Llama-3.2-1B）
- FPGA 方向推进
