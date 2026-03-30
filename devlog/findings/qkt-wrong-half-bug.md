# Q RoPE SwapBuffer 双缓冲 bug — NaN + 精度双重问题

## 问题

1. "床前明" 推理在 Layer 7 全部 896 元素变为 NaN
2. 即使修复 NaN，cos_sim(Layer 0) = 0.37（应为 ~0.999）

## 根因

RoPE 引入的 SwapBuffer 打破了 buffer 状态平衡。

### 详细机制

attention_full 为 K 和 Q 各插入了 RoPE 操作：

| 步骤 | K 路径 | Q 路径 |
|------|--------|--------|
| InputLoad | DMA 半区 | DMA 半区 |
| **Swap** | → compute 半区 | → compute 半区 |
| RoPE | compute 操作 | compute 操作 |
| **Swap** | → DMA 半区 ✅ | ❌ 缺失! |

K 路径有成对的 Swap (net=0)。Q 路径只有 1 个 Swap (net=+1)，active_buf 偏移。

### 后果 1: NaN (Layer 7)

Q@K^T 用 `_dma_visible_slot(0)` 读取 Q，但 Q 在 compute 半区（swap 后）。
DMA 半区包含旧层残留数据。Layer 7 残留值导致 Q·K 溢出 → Inf → softmax NaN。

### 后果 2: 精度 (cos_sim=0.37)

buffer 偏移使残差连接和 FFN 从错误的半区读取数据，导致整层输出与 CPU 参考
方向偏差极大。

## 修复

在 Q RoPE 后加第二个 SwapBuffer 恢复 buffer 状态：

```python
# linalg_to_pllu_high.py: attention_full Q 路径
SwapBufferHighOp.build()      # Swap 1: DMA→compute
RopeOp.build(...)             # RoPE 在 compute 半区操作
SwapBufferHighOp.build()      # Swap 2: ★ 新增 — 恢复 buffer 状态
GemmOp.build(...)             # Q@K^T 用 _dma_visible_slot(0) 读 Q
```

## 验证

- 2266 测试通过
- Layer 0 cos_sim: 0.37 → **0.999997**
- PLLU norm: 13.17 → **7.11** (CPU: 7.21)
- NaN: 消除（24 层全部正常）
