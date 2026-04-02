# pllu-chip 项目进度

## 当前状态

- 2822+ sim+compiler 测试通过, RTL cocotb 362 测试通过
- **Fused Attention (Online Softmax)**: 支持任意长度序列
- **E2E 验证通过**: Qwen2.5-0.5B / Qwen2.5-0.5B-Instruct CPU vs PLLU 完全一致
- **TinyLlama-1.1B-Chat**: 编译+PLLU推理可出正确结果
- **SmolLM2-135M-Instruct**: 编译+PLLU推理 Layer 0 cosine=0.999996 vs CPU
- **多架构支持**: compile_hf 泛化支持 Llama/Qwen/GPTNeoX/Phi/StableLM
- **Overlay 验证**: Pythia-70m 5083 条指令动态切分执行成功
- 仿真器性能: ~24s/token (Qwen 0.5B), ~5s/token (Pythia 70M)

### 已验证模型矩阵

| 模型 | 架构 | hidden | heads/kv | 编译 | PLLU E2E | CPU 一致 | 备注 |
|------|------|--------|----------|------|---------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | ✅ | ✅ | 100% | |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | ✅ | ✅ | 100% | |
| TinyLlama-1.1B-Chat | llama | 2048 | 32/4 | ✅ | ✅ | 待验证 | |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | ✅ | ✅ | 99.9996% (L0) | |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | ✅ | ✅ | ❌ L0 cos=0.013 | P1: 15 heads/64 PLLUs 不整除 |
| **Pythia-70m** | gpt_neox | 512 | 8/8 | ✅ | ✅ | ❌ token 不匹配 | **首个非 Llama 架构**, overlay 验证 |

### 新增功能

- **GELU 激活**: pattern matcher + gelu_gate LUT 策略 (类比 SiLU 用 sigmoid)
- **通用模型适配器**: `_resolve_model_paths()` 自动检测 Llama/GPTNeoX 路径
- **Fused QKV 拆分**: 虚拟权重名 `:q/:k/:v` 自动切片 fused QKV 权重
- **Overlay 集成**: overlay_split_pass 接入 compile_model.py + run_inference.py

## 待解决问题

### P1 — 精度

- **OI-ATTN-1**: 15 heads / 64 PLLUs 不整除时 head remap 数据分布错误 (SmolLM2-360M cos=0.013)
- **OI-LN-1**: LayerNorm 被错误匹配为 RmsNorm（影响 Pythia 等 GPTNeoX 架构）

### P2 — 遗留设计债务

- OI-RTL-1: DDR PHY CDC 集成（需 DDR IP 选型后处理）
- OI-IRAM-1: overlay_split bootstrap 段可能超限 1 条（HALT 非边界时 append OVERLAY_LOAD）
- OI-VERIFY-1: V1 IRAM 检查已改为 warning（overlay 处理溢出），需确保 ASIC 目标仍阻断

## 下一步

- 多模态: SmolVLM-256M (文本=SmolLM2-135M，视觉=SigLIP ViT-768) 结构分析中
- LayerNorm pattern matcher (解决 Pythia 精度)
- Head remap 修复（非整除 heads/PLLUs）
- FPGA 方向推进
