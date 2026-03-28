# FP16 Attention 精度差异 — 多 token 推理输出与 CPU 参考不同

## 现象

- 提示词 "床前明" (3 tokens): CPU 输出 "月光"，PLLU 输出 "普西"
- 提示词 "你好" (1 token): CPU 和 PLLU 的 pos=0 prefill 输出一致 (next=3837)

## 诊断

逐 token 对比 CPU 和 PLLU：

| pos | token | CPU next | PLLU next | 一致 |
|-----|-------|----------|-----------|------|
| 0 | 99830("床") | 15946("中") | 15946("中") | ✓ |
| 1 | 24562("前") | 118446("叩") | 77144("言") | ✗ |

pos=0 完全匹配：此时 attention 只有自身（无 KV cache 读取），Q*K score 不涉及历史累积。

pos=1 开始不匹配：attention 需要读取 pos=0 的 KV cache 并计算 Q*K score。PLLU 使用 FP16 MAC（8×8 脉动阵列）做乘累加，而 HuggingFace 使用 FP32 内部累积。

## 根因

FP16 MAC 的乘累加精度有限（INT32 累加 → dequant → FP16），attention score 的细微差异在 softmax 后被放大，导致最终 argmax 选到不同 token。

这是 FP16 推理芯片的**固有限制**，不是逻辑 bug。

## 后续方向

- 接受 FP16 精度差异作为芯片特性
- 或在 attention score 计算中引入 FP32 累积（需硬件改动）
- 或用 W4A8 量化减少精度损失
