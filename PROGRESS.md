# pllu-chip 项目进度

## 当前状态

- 2176+ sim+compiler 核心测试通过 (0 failed), RTL cocotb 362 测试通过 (2026-04-04)
- **E2E 回归已修复**: Qwen2.5-0.5B 编译 1131 条指令, 推理 3/3 token 100% 匹配 CPU
- **Fused Attention (Online Softmax)**: 支持任意长度序列
- **多架构支持**: compile_hf 泛化支持 Llama/Qwen/GPTNeoX/Phi/StableLM
- **Overlay 验证**: 动态切分执行机制 + 子程序保护
- **Pattern matcher**: LayerNorm/RmsNorm 正确区分 + RoPE 误匹配排除 + tail 完整消费

### 已验证模型矩阵 (E2E 回归测试 2026-04-03)

| 模型 | 架构 | hidden | heads/kv | 指令数 | CPU 一致 | 备注 |
|------|------|--------|----------|--------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | 1161 | ✅ 100% | 基准模型, 3/3 token |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | 1171 | ✅ 100% | chat 模式, 26 tok prefill + 3 decode |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | 1080 | ✅ 6 tok verified | 修复: normalized rsqrt LUT；`The capital of France is/the/located` 首 token 与 CPU 一致 |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | 1105 | ✅ layer cos=0.99 | 修复: FFN buffer parity bug |
| Pythia-70m | gpt_neox | 512 | 8/8 | — | 待验证 | 修复: 子程序签名拆分 + LN bias + eps 元数据化 |
| TinyLlama-1.1B-Chat | llama | 2048 | 32/4 | — | — | P2: torch-mlir 编译极慢 |

## 待解决问题

### P1 — 活跃

- 无

### P2 — 已修复 (本轮)

- ~~**P1 SmolLM2-360M FFN buffer parity**~~: `src2_future_half` 无条件设 1，假定 SWAP 总次数是奇数。但当 up_proj m_tiles 为奇数（5）且 readback 用 DMA+SWAP 时，总 SWAP=偶数 → SiLU*up 乘法读到零。修复: 根据 m_tiles + readback_swap 奇偶性动态决定 ✅ (cos: -0.04→0.99)
- ~~**P1 SmolLM2-135M 长 prompt**~~: 统一 `sum_prescale=1/4096` 后，RMSNorm 仍使用 `[1e-5,100]` 线性 rsqrt LUT，小值段插值把 `input_layernorm` 放大约 `76.7x`。修复: FP16 指数归一化到 `[1,4)` 后查 rsqrt LUT ✅ 5-6 tok prompt 首 token 匹配 CPU
- ~~**P1 Qwen2.5-0.5B-Instruct E2E**~~: E2E 测试 CPU 参考使用 `model.generate()` 继承了模型 generation_config 的 `repetition_penalty=1.1`，而 PLLU 推理不实现 repetition_penalty (应用层行为)。修复: CPU 参考显式设 `repetition_penalty=1.0` ✅
- ~~**P0 E2E 回归**~~: compile_hf 的 DecoderLayerWrapper 缺少 config → num_pllus=1 → elementwise/activation 处理全维度 → 7334 条指令。修复: 传递 model_config 到 TorchMlirImporter ✅
- ~~**P1 RMSNorm prescale 溢出**~~: prescale 最大 16, 只支持 max_abs<4094。SmolLM2 中间层 max_abs=25840 → x² 溢出。修复: 扩展 prescale 到 256 (9 级阈值) ✅ SmolLM2-135M 从 ❌→✅
- ~~OI-LN-1~~: `_lower_rms_norm` R4 未初始化 → 添加显式 `LoadImm R4` ✅
- ~~norm_idx_map~~: LayerNormOp 未注册 → gamma 索引错误 ✅ (% 2 取模复用 slot)
- ~~ParamTable slot 越界~~: 尝试 3-slot 扩展后发现破坏子程序签名 → 撤销, 改用 `norm_idx % 2` ✅
- ~~static_verify V1~~: IRAM 超限 error → warning ✅ (overlay_split 可处理)
- ~~test_layer_norm 断言过时~~: 适配 mean_sub + RmsNorm 委托实现 ✅
- ~~LUT header 格式~~: `make_lut_l1_data` FP16(4B) → FP32(8B) 匹配 sim SET_LUT 升级 ✅
- ~~RoPE 误匹配 LayerNorm~~: sin/cos 排除 + 维度检查 + subf 推断 hidden_dim ✅
- ~~LayerNorm tail 未消费~~: broadcast/mulf/addf 消费 + window 扩展 + tail limit 独立 ✅
- ~~GPT-NeoX parallel→sequential~~: `use_parallel_residual=False` 避免 CSE 合并双 norm ✅
- ~~Overlay 子程序保护~~: CALL 目标必须在 bootstrap 内 ✅
- ~~IRAM 预扩展~~: overlay 模型加载前扩展 IRAM 防止地址掩码截断 ✅

### P2 — 已修复 (本轮续)

- ~~**Pythia 子程序签名**~~: mean 路径与 rms 路径的 `l2_reduce_sum` 布局不同(差 5 slot)。修复: mean 路径用独立 `sub_id="l2_reduce_sum_mean"` ✅
- ~~**LayerNorm bias**~~: `LayerNormOp` 新增 `has_bias` 属性，lowering 末尾条件执行 beta DMA + VEC ADD。前端 `_try_match_layer_norm` 检测 tail 中的 `addf` 并传递 `has_bias`。`_bias_names_for_model` gpt_neox 追加 LN bias ✅
- ~~**final_norm eps 硬编码**~~: `compile_model.py` 从 HF config 提取 `norm_eps` 到 metadata.json，`run_inference.py` 读取 `meta["norm_eps"]` 替代硬编码 `1e-6` ✅

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成（需 DDR IP 选型后处理）

## 下一步

1. **Pythia-70m E2E 验证**: 编译 + 推理回归（需要实际跑验证）
2. **TinyLlama-1.1B**: torch-mlir 编译极慢，需调查
3. FPGA 方向推进
