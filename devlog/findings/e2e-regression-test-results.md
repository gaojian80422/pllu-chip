# E2E 模型回归测试结果 (2026-04-02)

## 测试方法

新增 `test_e2e_model_regression.py`，对 6 个模型执行：
1. 从头编译 (compile_hf, 无缓存, tmp_path)
2. PLLU 仿真推理 (generate)
3. CPU 参考推理 (HuggingFace greedy decode)
4. 逐 token 对比

## 结果汇总

| 模型 | 指令数 | PLLU 输出 | CPU 输出 | 匹配 |
|------|--------|----------|---------|------|
| Qwen2.5-0.5B | 1131 | [17,3837,17] | [17,3837,17] | **100%** |
| Qwen2.5-0.5B-Instruct | 1131 | [16,10,16] "1+1" | [785,4226,311] | 0% |
| SmolLM2-135M | 1036 | [260,450,28] | [7042,30,7042] | 0% |
| SmolLM2-360M | 1065 | [25063,25063,25063] "lance×3" | [933,7334,10181] | 0% |
| Pythia-70m | 1524 | [0] EOS | [0] EOS | 100% (空) |
| TinyLlama-1.1B | — | — | — | HANG |

## 分析

### 编译指令数全部正常

num_pllus 修复生效: 所有模型指令数合理 (1036-1524)。之前 Qwen 是 7334 条。

### Qwen2.5-0.5B — 唯一完全正确的模型

prompt="1+1=", 3 tokens 100% 匹配: "2，2"

### Qwen2.5-0.5B-Instruct — chat 模式精度问题

chat 模板产生 26 tokens prompt。PLLU 输出 "1+1" (echo prompt 子串)。
可能原因: 长 prompt prefill 中精度累积偏移, 导致 attention 分布错误。

### SmolLM2 系列 — 推理精度问题

- 135M: 输出 token 完全不同
- 360M: 输出固定 "lance" (id=25063 重复), 典型的 softmax 饱和

这些模型的 llama 架构与 Qwen 的 qwen2 架构不同。
需要检查 llama 架构特有的 lowering 路径是否有精度问题。

### Pythia-70m — 子程序签名不匹配 + EOS

子程序提取诊断输出:
```
sub.id=l2_reduce_sum 指令#0: attr 'imm' = 2200 vs 2240
sub.id=l2_reduce_sum 指令#1: attr 'imm' = 275 vs 280
```

两个 LayerNorm 的 scratch 地址不同 (偏移 5 slots = 40 bytes)。
GPT-NeoX 有两个 LayerNorm (input + post-attention), 它们分配了不同的 VEC scratch 区,
导致 l2_reduce 内部的地址不同 → 子程序签名不一致 → 提取失败。

功能上: 两边都输出 EOS, 说明模型对 "The quick brown fox" 生成了 EOS。
这个 prompt 对 70m 的 base model 可能不够好。

### TinyLlama-1.1B — torch-mlir 编译 hang

hidden=2048 (是其他模型的 2-4x)。torch-mlir 的 linalg IR 非常大,
`linalg_to_pllu_high` 的 pattern matching 可能在大 IR 上超时。
需要 profiling 确认 hang 位置。
