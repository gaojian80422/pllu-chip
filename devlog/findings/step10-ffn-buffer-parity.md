# Step 10: FFN 双缓冲奇偶性 Bug

## 现象

SmolLM2-360M-Instruct (hidden=960, ffn=2560, heads=15) 单层输出余弦相似度 = -0.04（几乎完全错误）。
CPU max=64.63, PLLU max=3.39。down_proj 的激活输入全为零。

## 根因

`linalg_to_pllu_high.py` 中 FFN gate*up 乘法的 `src2_future_half` 属性被无条件设为 1。
该属性控制 VEC_MUL 是否用 `_dma_visible_slot()` (XOR 0x800) 访问另一个 buffer half。

### 双缓冲机制

L1 SRAM 分为两个 32KB 半区，通过 `active_buf` XOR addr[15] 选择。
SiLU(gate) 计算后存储在 activation 区 (slot 256)。
从 SiLU 存储到 elementwise MUL 之间经历的 SWAP_BUFFER 次数：

```
总 SWAP = up_proj_m_tiles + readback_swap
readback_swap = 1 (当 readback_units > 3) 或 0 (小 readback 用 L2_LOAD_V)
```

- 奇数次 SWAP → 数据在另一半区 → 需要 `src2_future_half=1`
- 偶数次 SWAP → 数据在同一半区 → 需要 `src2_future_half=0`

### 模型维度分析

| 模型 | ffn_local | up_m_tiles | readback_units | readback_swap | 总 SWAP | 奇偶 | 预期 future_half |
|------|-----------|------------|----------------|---------------|---------|------|-----------------|
| Qwen2.5-0.5B | 76 | 10 | 10 | 1 | 11 | 奇 | 1 ✅ |
| SmolLM2-135M | 24 | 3 | 3 | 0 | 3 | 奇 | 1 ✅ |
| SmolLM2-360M | 40 | 5 | 5 | 1 | 6 | 偶 | 0 ✗ (被设为 1) |

## 修复

在 `linalg_to_pllu_high.py:1369-1391` 根据 up_proj 的 m_tiles 和 readback 方式
动态计算 SWAP 总次数的奇偶性，只在奇数次时设 `src2_future_half=1`。

## 验证

- 修复前: layer0 cos = 0.013, PLLU max = 3.39
- 修复后: layer0 cos = 0.991, PLLU max = 64.31
- 全部 1786 sim 测试 + 157 编译器关键测试通过
