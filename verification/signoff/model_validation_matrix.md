# 编译器 + 模型验证矩阵

**芯片**: PLLU-T1  
**日期**: 2026-04-01  
**编译器**: PlluHigh MLIR Dialect + Lowering Pass

---

## 端到端模型验证矩阵

| 模型 | 编译 | 仿真 | E2E 对比 | 状态 |
|------|------|------|---------|------|
| Qwen2.5-0.5B | ✅ | ✅ | CPU vs PLLU 完全一致（"1+1=" prompt） | 已完成 |
| Qwen2.5-0.5B-Instruct | ✅ | ✅ | CPU vs PLLU 完全一致（21 token chat template） | 已完成 |
| Llama-3.2-1B (缩小版, GQA 2:1) | ✅ | ✅ (numpy ref) | 19 tests passed | 已完成 |
| Llama-3.2-1B (缩小版, GQA 4:1) | ✅ | ✅ (numpy ref) | 19 tests passed | 已完成 |

---

## 编译器算子覆盖

| 算子类别 | 数量 | 状态 |
|---------|------|------|
| 计算 Op (GemmOp/RMSNormOp 等) | 29 | 全覆盖 |
| GQA 模式 | 12 | 全覆盖 |
| 边界维度 | 46 | 全覆盖 |
| ONNX opset 23+ 高级算子 | 36 | 全覆盖（Attention/RotaryEmbedding 直接映射） |

---

## 编译器关键能力

| 能力 | 状态 | 备注 |
|------|------|------|
| Qwen2.5 ONNX 导入 | ✅ | opset 23, Attention/RoPE 算子直接映射 |
| Llama ONNX 导入 | ✅ | head_dim_hint 参数解决推断歧义 |
| GQA 2:1 编译 | ✅ | 8 heads / 4 KV heads |
| GQA 4:1 编译 | ✅ | 16 heads / 4 KV heads |
| Fused Attention (Online Softmax) | ✅ | 突破 8-token 限制，支持任意序列长度 |
| FP16 饱和截断 | ✅ | 匹配硬件行为，防止 inf 雪崩 |
| RoPE sin/cos 预计算 | ✅ | 编译器生成表，模型加载时 DMA 到 L2 |
| 多层循环 (32 层) | ✅ | PLLU 自主执行，RISC-V 无需层间介入 |
| KV Cache 写入 (GQA 4:1) | ✅ | pllu_id % 4 == 0 的 PLLU 写入 |
| 动态序列长度 | ✅ | GemmOp K 维符号值，tile_expansion 生成动态循环 |

---

## E2E 精度指标

| 测试场景 | 精度指标 | 结果 |
|---------|---------|------|
| Qwen2.5-0.5B "1+1=" | CPU vs PLLU token 完全一致 | ✅ 通过 |
| Qwen2.5-0.5B-Instruct 对话 | CPU vs PLLU token 完全一致 | ✅ 通过 |
| Transformer 层 (vs llama.cpp) | 余弦相似度 > 0.99 | ✅ 通过 |
| numpy 参考（Llama 缩小版） | bit-exact（有限输出、确定性） | ✅ 通过 |

---

## 未验证场景（需真实权重）

| 场景 | 阻塞原因 | 优先级 |
|------|---------|-------|
| Qwen2.5-7B | 需下载 ~14GB 权重 | P2 |
| Llama-3.2-3B | 需下载权重 + 更多 PLLU 分配 | P2 |
| 多芯片推理 | 需物理多芯片板卡 | P3 |
| 视觉多模态 (Vision Encoder) | 需 ViT 权重 | P3 |
