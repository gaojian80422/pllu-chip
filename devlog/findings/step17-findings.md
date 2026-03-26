# Step 17 Findings: Qwen2.5 0.5B 推理结果错误根因

## 核心发现

### P0: `_export_weights_fp16` 字符串排序导致层权重错位

**根因**: `compile_model.py` 的 `_export_weights_fp16` 函数使用 `sorted(state.keys())` 遍历 PyTorch state_dict。对于 24 层模型，字符串排序产生的层顺序为:

```
[0, 1, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 2, 20, 21, 22, 23, 3, 4, 5, 6, 7, 8, 9]
```

而推理时 `run_inference.py` 按数字顺序 `[0, 1, 2, ..., 23]` 切分 `weights.bin`，导致 layer 2 实际加载了 layer 10 的权重。

**表现**: Layer 0-1 正确（数字和字符串排序一致），Layer 2 开始严重偏离（cos=0.147 vs HF）。

**修复**: 改为按 `(layer_number, param_name)` 排序：
```python
layer_keys: dict[int, list[str]] = {}
for name in state.keys():
    m = layer_pattern.match(name)
    if m:
        layer_idx = int(m.group(2))
        layer_keys.setdefault(layer_idx, []).append(name)
for layer_idx in sorted(layer_keys.keys()):
    for name in sorted(layer_keys[layer_idx]):
        ...
```

### P1: SiLU LUT 范围截断

SiLU 直接 LUT 的固定范围 [-12, 12] 在深层（FFN gate_proj 输出可达 100+）严重截断。改为 `SiLU(x) = x * sigmoid(x)`，sigmoid LUT 范围 [-12, 12] 输出始终在 [0, 1]，不受输入幅值影响。

## 验证结果

修复后前 5 层 vs HuggingFace 参考:

| Layer | cos similarity | sim max | HF max |
|-------|---------------|---------|--------|
| 0     | 0.999974      | 3.06    | 3.12   |
| 1     | 0.999878      | 4.03    | 4.09   |
| 2     | 1.000000      | 737.00  | 738.30 |
| 3     | 1.000000      | 1622.00 | 1624.18|
| 4     | 1.000000      | 1624.00 | 1625.93|

## 排除的假设

调试过程中排除了多个错误假设:
1. ~~FFN residual add 双缓冲 `src2_future_half` 未设置~~ → 验证 residual 数据 max_diff=0.000000，完全正确
2. ~~RMSNorm 使用 `sum(x²)` 而非 `mean(x²)`~~ → 验证 `hidden_dim` 因子已通过 `const_post_lut_slot = sqrt(scale * hidden_dim)` 正确包含
3. ~~gamma DMA 地址错误~~ → gamma DMA 本身正确，问题在 DRAM 中的权重数据就是错的

### P0: 缺少 final RMSNorm 导致 LM Head 输出乱码

**根因**: HuggingFace 模型在 24 层 decoder 之后、LM Head 之前有一个 `model.model.norm` (RMSNorm)。编译器未导出该权重，推理脚本未应用此归一化。

**表现**: 24 层 hidden state 的幅值 ~100+，未归一化直接送入 LM Head 产生完全错误的 logits，argmax 指向乱码 token (如 `，\n\n`)。

**修复**:
- 编译侧: `compile_model.py` 新增导出 `final_norm.npy` (`model.model.norm.weight`)
- 推理侧: `run_inference.py` 在 LM Head 前应用 `RMSNorm(hidden, final_norm, eps=1e-6)`

**验证**: 输入 "Hello" → 输出 ","，Top-5 与 HF 完全一致，logits cos similarity = 1.000000

## 方法论

**有效诊断链**: 逐层 cos 对比 → 定位首个偏离层 → 提取该层中间值 → 发现 gamma 不匹配 → 反查 DRAM 数据 → 反查 weights.bin → 反查导出排序

**LM Head 乱码诊断**: 模型输出乱码 → 检查 HF 模型结构确认 final RMSNorm → 验证有/无 RMSNorm 的 argmax 差异 → 确认根因
