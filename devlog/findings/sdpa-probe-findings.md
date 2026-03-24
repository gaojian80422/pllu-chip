# SDPA 保留探测结果

## 结论

torch-mlir `export_and_import(output_type="linalg-on-tensors")` **无论是否传 decomposition_table**，都会自动将 `F.scaled_dot_product_attention` 分解为 linalg 原语（batch_matmul + generic + transpose）。

SDPA 无法在 linalg-on-tensors 层级保留。

## 产出 linalg ops

```
linalg.batch_matmul  # Q @ K^T 和 scores @ V
linalg.fill          # 初始化
linalg.generic       # softmax 等逐元素操作
linalg.index         # 掩码/位置索引
linalg.transpose     # 维度转换
```

## 影响

必须走 Fallback 路径：frontend 在 linalg_to_pllu_high 阶段，根据 model config 中的形状信息，识别 attention 子图并标记符号维度。这仍然是 frontend 层决策，不违反后端通用性约束。
