# pllu-chip 项目进度

## 当前状态

- 2855 sim+compiler 测试通过
- RTL cocotb 362 测试通过 (11 轮, 45 模块全覆盖)
- **Fused Attention (Online Softmax)**: 突破 8-token 限制，支持任意长度序列
- E2E: Qwen2.5-0.5B-Instruct "你是？" (21 token chat template) CPU vs PLLU **完全一致**
- E2E: Qwen2.5-0.5B "1+1=" CPU vs PLLU 完全一致
- 仿真器性能优化: 15.8x 加速, ~24s/token (vs 原 ~780s)
- FP16 饱和截断: 匹配硬件行为, 防止 inf 雪崩
- V6 验证修复: VEC_OP/LUT_EXEC/REDUCE_OP imm 按无符号范围检查

- **Phase 1 回归基础设施完成**: 4级回归(smoke/nightly/long_run/pre_release)、CoverageDb持久化、CoverPoint/CoverCross建模、失败收集插件、统一回归入口run_regression.py、Verilator覆盖率收集
- **Phase 2 随机验证体系完成**: RandomGen框架、9个域升级/新增(ISA/DMA/L2/Reduce/VEC/LUT/MAC/Barrier/Message/Exception)、覆盖率驱动运行脚本

## 下一步

- 性能优化（当前每 token ~24s 仿真时间）
- 更长序列测试验证
