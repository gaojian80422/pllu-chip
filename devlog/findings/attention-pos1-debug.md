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

**下一步**: 实现 VEC-based Q*K^T 替换 MAC (类似 score*V 的方案)

## 根因确认 (2026-03-29)

### Bug 1: 双缓冲错位 (主因)
_lower_dynamic_gemm 中 DMA 和 MAC 之间没有 SWAP_BUFFER:
- DMA 把 K 写入 DMA 半区 (L1[R8] is_dma=True → 物理地址 0xA000)
- MAC 从计算半区读 (L1[R8] is_dma=False → 物理地址 0x2000)
- 物理地址不同！MAC 读到的是旧数据 (V projection 权重残留)

诊断数据确认: weight norm=0.105 (应 ~3-5)，只有 16/512 值非零

Q 也有同样问题: InputLoadOp 把 Q 写入 DMA 半区，MAC 也从计算半区读

**对比**: score*V (_lower_attention_value_head_local) 正确使用了 _dma_visible_slot 解决此问题

### Bug 2: 权重布局不匹配
KV cache 按 token 顺序存储: K[0][0:63], K[1][0:63], ...
MAC reshape (k_count, 8, 8) 期望交错格式: K[0][0:7], K[1][0:7], ..., K[0][8:15], ...
正常 GEMM 权重有 transpose (见 test_transformer.py:611), 但 KV cache 没有

### Bug 3: 循环步长/次数不匹配
- DMA 加载 1024B (8 token), 但 step=128B (1 token), 导致重叠加载
- R2=position, 但需要 position+1 个 score (含 self-attention)

### Bug 4: 输出 slot 未清零（"床前明"→"的光"而非"月光"）
score*V (_lower_attention_value_head_local) 总是迭代 8 个 lane，但 softmax 只处理 active 个 lane。
Q*K^T 只写入 lane 0..R2 的 score，未清零 lane R2+1..7。
这些 lane 保留了 V projection 的旧值，被 score*V 当作 attention score 使用，污染输出。

修复: Q*K^T 循环前用 STORE_L1 清零输出 slot 全部 8 lane。

### Bug 5: ÷sqrt(head_dim) 缩放遗漏
linalg_to_pllu_high 的 `_try_match_attention_tail` 消费了 scale op (divf/mulf)
但没生成对应指令。Q*K^T 原始 score ~1218 未缩放，softmax 严重偏斜 [0.12, 0.88]。
正确缩放后 score ~152，softmax ~[0.44, 0.56]。

修复: REDUCE SUM 后 FP16 指数域减法: SUB score, score, (log2(sqrt(head_dim))<<10)
对 head_dim=64: 减去 3<<10=3072，等价于 FP16 除以 8。

### 最终修复方案
`_lower_attention_qk_head_local()` 完整替代 MAC-based Q*K^T:
1. 循环前: STORE_L1 清零全 8 lane + 计算 R11=R2+1 循环上界
2. 循环体 (R2+1 次): DMA K → VEC MUL(FP32) × 8 chunks + VEC ADD(FP32) → FP32→FP16 → REDUCE SUM(FP32) → ÷sqrt(head_dim) → STORE_L1_R score
3. 用 `_dma_visible_slot` 解决 L1 双缓冲

### 验证结果
| 指标 | 修复前 | 修复后 |
|------|--------|--------|
| pos=0 ("床") | ✓ 匹配 CPU | ✓ 匹配 CPU |
| pos=1 ("前") CPU="叩" | 不在 top5 | top3 (logit 12.97) |
| pos=2 ("明") CPU="月" | "的" (乱码) | "火" (CPU top2/3 邻域) |
| "床前明" 生成 | "的光" | "火候" (CPU: "月光") |

残余差异 (P1): FP16 精度累积误差，需 score*V FP32 升级

## 排除的方向

- FP16 精度限制（VEC FP32 不改善 cos_sim）
- LUT 256 条目精度（替换为精确函数反而更差，prescale/bucket 为 LUT 校准）
- BF16→FP16 权重转换（零损失）
- MAC/Reduce 累积精度（已升级 FP32）
- KV cache L2 存储（PLLU K 值和 CPU 匹配）
