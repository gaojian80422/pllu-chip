# pllu-chip 项目进度

## 当前状态

**Instruct 问答模型 PLLU vs CPU 逐位置预测一致！**

- 2266 测试通过
- Qwen2.5-0.5B-Instruct "1+1=" → 每个位置 next token 与 CPU 参考一致
- generate() off-by-one bug 已修复，修复后对比验证运行中

## 已完成

- Qwen2.5-0.5B-Instruct 下载 + 权重导出（复用 base 编译产物）
- compare_inference.py --chat 支持（Instruct 模型 chat template）
- generate() off-by-one 修复: decode 阶段 append(current_token)
- "床前明月光" E2E: 4/4 token 匹配，cos_sim=0.999997
- RoPE / Q*K^T / score*V / SwapBuffer / FP32 累加 全链路修复

## 进行中

- 修复后正式对比验证：后台仿真运行中（~78min）

## 下一步

- 确认修复后对比通过
- 性能优化（当前每 token ~780s 仿真时间）
