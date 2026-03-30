# pllu-chip 项目进度

## 当前状态

**"床前明月光" E2E 推理成功！4/4 token 与 CPU 参考完全匹配**

- 2266 测试通过
- Layer 0 cos_sim = 0.999997
- "床前明" → "月光" ✓ (pos=0~3 全部匹配 CPU top-1)

## 已修复的问题 (本会话)

### Q RoPE SwapBuffer 缺失 (P0)
Q 路径只有 1 个 SwapBuffer（K 有成对的 2 个），导致 buffer 状态偏移。
影响：(1) Q@K^T 读旧数据 → Layer 7 NaN；(2) 残差/FFN 地址错 → cos_sim=0.37。
修复：Q RoPE 后加第二个 SwapBuffer 恢复 buffer 状态。

### 之前修复 (上一会话)
- RoPE: cos/sin L1 注入 + _lower_rope VEC 旋转
- score*V FP32 升级
- Q*K^T: ÷sqrt(head_dim) + 零初始化 + FP32 累加 + VEC MUL+REDUCE SUM

## 下一步

- 代码入库
- 更多 prompt 测试验证泛化性
- 性能优化（当前每 token ~780s 仿真时间）
