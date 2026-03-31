# pllu-chip 项目进度

## 当前状态

- 2815 sim+compiler 测试通过 (sim 1748 + compiler 1067)
- RTL cocotb 362 测试通过 (11 轮, 45 模块全覆盖)
- E2E: Qwen2.5-0.5B "1+1=" CPU vs PLLU 完全一致 (token_ids=[17], 文本="2")
- 仿真器性能优化: 15.8x 加速, 全 24 层 ~24s/token (vs 原 ~780s)
- 多 position 推理正常: pos=0..4 全部通过 (cycle 数随 position 线性增长, 符合预期)

## 下一步

- 性能优化（当前每 token ~24s 仿真时间）
