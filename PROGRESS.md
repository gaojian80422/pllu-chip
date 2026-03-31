# pllu-chip 项目进度

## 当前状态

- 2815 sim+compiler 测试通过 (sim 1748 + compiler 1067)
- RTL cocotb 362 测试通过 (11 轮, 45 模块全覆盖)
- E2E: Qwen2.5-0.5B "Hi" CPU vs PLLU 完全一致 (token_ids=[358])
- 仿真器性能优化: 48.6s → 3.07s/层 (15.8x 加速), 全 24 层 ~21s/token (vs 原 ~780s)

## 待解决问题

- **P0**: 编译器生成的 attention score 动态循环有 bug — position ≥ 2 时死循环 (PC 117-120 处 R15 每次被重置为 1 而非递增, 导致循环条件恒为 true)

## 下一步

- 修复编译器 attention score 循环 bug (P0)
- 验证多 token 推理 (position ≥ 2)
