# pllu-chip 项目进度

## 当前状态

- 2815 sim+compiler 测试通过 (sim 1748 + compiler 1067)
- RTL cocotb 362 测试通过 (11 轮, 45 模块全覆盖)
- E2E: Qwen2.5-0.5B "1+1=" CPU vs PLLU 完全一致
- E2E: "床前明" 8-token 推理, 前 7/8 tokens 一致 (FP16 精度限制)
- 仿真器性能优化: 15.8x 加速, ~24s/token (vs 原 ~780s)
- FP16 饱和截断: 匹配硬件行为, 防止 inf 雪崩
- V6 验证修复: VEC_OP/LUT_EXEC/REDUCE_OP imm 按无符号范围检查

## 下一步

- 性能优化（当前每 token ~24s 仿真时间）
