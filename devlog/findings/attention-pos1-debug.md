# Attention pos>=1 精度偏差排查

## 关键发现

1. **单层 cos_sim**: pos=0 = 0.9998（几乎完美），pos=1 = 0.845（大幅偏差）
2. **不是浮点精度问题**: VEC 内部改 FP32 不改善 cos_sim，用精确数学函数替代 LUT 反而更差
3. **KV cache 写入正确**: PLLU L2 中的 K 值与 CPU 匹配（FP16 精度范围内）
4. **问题在 attention 的读取/计算路径**: KV 存对了但读回来算出来的结果不对

## 最新发现: Q*K^T score 接近零

**attention scores ≈ 1e-4，CPU ≈ 150，差 100 万倍。这是逻辑 bug 不是精度问题。**

K 迭代循环 dump (PLLU[0], pos=1, layer 0):
```
K 迭代前:  R7=0, R8=512, R9=0, R15=-32768
K 迭代后:  R15=1, scores=[-9e-5, -1e-4, 0,0,0,0,0,0]
Softmax:   [0.5, 0.5, 0,0,0,0,0,0]  (均分,因为scores接近零)
```

CPU raw scores (无 RoPE): ~150-170
KV cache L2 写入正确（K 值和 CPU 匹配）

**怀疑方向**:
1. MAC 输入: L1[R9=0] 的 Q 向量可能被覆盖或地址不对
2. MAC 输入: L1[R8=512] 的 K 向量 DMA 是否正确加载
3. MAC_START(R8, R9, imm=8): k_count=8 对 head_dim=64 只覆盖 8 列，但循环体只跑 1 次（R2=1），可能需要 head_dim/8=8 次 MAC 才完成一个 K 向量
4. 注意 K 迭代循环和 MAC K 分块循环可能是两个不同的循环层级

**下一步**: dump L1[R8*16] 和 L1[R9*16] 的实际 Q/K 值

## 排除的方向

- FP16 精度限制（VEC FP32 不改善 cos_sim）
- LUT 256 条目精度（替换为精确函数反而更差，prescale/bucket 为 LUT 校准）
- BF16→FP16 权重转换（零损失）
- MAC/Reduce 累积精度（已升级 FP32）
- KV cache L2 存储（PLLU K 值和 CPU 匹配）
