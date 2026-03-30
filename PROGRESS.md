# pllu-chip 项目进度

## 当前状态

**"床前明月光" E2E 推理成功！4/4 token 与 CPU 参考完全匹配**

- 2266 测试通过
- Layer 0 cos_sim = 0.999997
- "床前明" → "月光" ✓ (pos=0~3 全部匹配 CPU top-1)

## 已完成

### 本会话
- Q RoPE SwapBuffer 缺失修复 → NaN 消除 + cos_sim 恢复
- ATTENTION_FP32_ACCUM 开关 + FP16-only 实验（cos_sim=0.54，不可用）

### 上一会话
- RoPE: cos/sin L1 注入 + _lower_rope VEC 旋转
- score*V FP32 升级 + 寄存器冲突修复
- Q*K^T: ÷sqrt(head_dim) + 零初始化 + FP32 累加 + VEC MUL+REDUCE SUM

## 下一步

- 更多 prompt 测试验证泛化性
- 性能优化（当前每 token ~780s 仿真时间）
