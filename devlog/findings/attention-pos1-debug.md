# Attention pos>=1 精度偏差排查

## 关键发现

1. **单层 cos_sim**: pos=0 = 0.9998（几乎完美），pos=1 = 0.845（大幅偏差）
2. **不是浮点精度问题**: VEC 内部改 FP32 不改善 cos_sim，用精确数学函数替代 LUT 反而更差
3. **KV cache 写入正确**: PLLU L2 中的 K 值与 CPU 匹配（FP16 精度范围内）
4. **问题在 attention 的读取/计算路径**: KV 存对了但读回来算出来的结果不对

## 待排查

- attention K 迭代循环中 DMA 读取的 K 地址是否正确
- softmax case dispatch (PC 122-148) 对 R2=1 的分支是否正确
- value 加权和 (PC 376-1070) 的 SCALE + ADD 累积是否有 bug
- RoPE 在 KV cache 中的应用时机是否和 CPU 一致

## 排除的方向

- FP16 精度限制（VEC FP32 不改善）
- LUT 256 条目精度（替换为精确函数反而更差，因为 prescale/bucket 是为 LUT 校准的）
- BF16→FP16 权重转换（零损失）
- MAC/Reduce 累积精度（已升级 FP32）
