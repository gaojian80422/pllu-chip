# E2E 推理回归深度调查 (2026-04-02)

## 问题

所有模型 (Qwen/SmolLM/Pythia) 的 E2E 推理输出与 CPU 参考不一致。

## 调查过程

### 1. 初始假设: 依赖版本变化

原始代码 (4b0c78d8) 编译 Qwen 也输出错误 → 假设 torch-mlir/transformers 更新导致。

### 2. 二分法定位

| 测试组合 | 结果 | 结论 |
|---------|------|------|
| 旧编译 (Mar26, 1564条) + 旧运行时 (294a0fc7) | ✅ 正确 (token 3837="，") | 基准正确 |
| 旧编译 + 新运行时 (当前) | ❌ 错误 (token 220) | 运行时有回归 |
| 新编译 (7334条) + 新运行时 | ❌ 错误 (token 107624) | 编译也有回归 |
| 旧编译 + 各版本运行时 (逐commit) | 全部 220 | 运行时某处变化 |
| 旧编译 + 各版本运行时 + 对应 l1_layout | 全部 ✅ 3837 | **l1_layout 变化是关键** |

### 3. LUT header 格式不匹配 (根因之一)

commit `c02b223d` (SET_LUT 数据格式升级) 把 sim 的 `_on_set_lut` 从 4B FP16 header 改为 8B FP32 header, 但 `run_inference.py` 的 `make_lut_l1_data` 仍生成 FP16 header。

**影响**: SET_LUT 解析 L1 数据时读到错误的 range_min/range_max, LUT 查找结果偏差。当 range_min ≈ range_max (两个 FP16 值被解释为一个 FP32) 时, 触发预加载表回退路径, 部分掩盖问题。

**修复**: `make_lut_l1_data` header 改为 `np.float32`。

### 4. ParamTable 布局扩展的连锁反应

3-slot GAMMA 扩展 (0xC0-0xC5) 将 KV_K 从 0xC4 → 0xC6:
- LOAD_L1 imm 从 98 → 99
- 子程序体中的 imm 值变化 → 签名不一致 → 提取失效
- 1564 条 → 7334 条 (子程序内联)
- 7334 条程序与 1564 条程序行为不同 (未查明具体差异)

**教训**: ParamTable 偏移变更不仅影响地址计算, 还会通过子程序签名一致性间接影响程序结构和行为。

### 5. 编译管线预存回归 (未解决)

即使撤销 ParamTable 变更, 当前编译仍产出 7334 条 (vs 旧 1564 条)。原因是 294a0fc7 之后的中间 commits 修改了 lowering/scheduling/peephole, 改变了指令序列, 导致子程序签名部分不一致。

## 发现的 bug 列表

| Bug | 影响 | 修复 |
|-----|------|------|
| `make_lut_l1_data` FP16 header | 所有模型 LUT 查找偏差 | header → FP32 |
| ParamTable 3-slot 扩展 | 破坏子程序签名 | 撤销, 用 `% 2` |
| `_lower_rms_norm` R4 未初始化 | 独立 LayerNorm 全零 | 添加 LoadImm R4 |
| `norm_idx_map` 遗漏 LN | 多 LN 模型 gamma 错误 | 同时注册 RmsNorm/LayerNorm |
| RoPE 误匹配 LayerNorm | Pythia hidden_dim=16 | sin/cos 排除 + 维度检查 |
| LayerNorm tail 未消费 | 多余 elementwise ops | 扩展消费规则 |
| overlay CALL 到未加载区 | 子程序跳转错误 | 子程序保护 + IRAM 预扩展 |
| GPT-NeoX parallel CSE | 双 norm 合并为一 | sequential mode |
| static_verify V1 断言 | 测试失败 | 适配 overlay warning |
