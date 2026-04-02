# pllu-chip 项目进度

## 当前状态

- 2822+ sim+compiler 测试通过, RTL cocotb 362 测试通过
- **Fused Attention (Online Softmax)**: 支持任意长度序列
- **E2E 验证通过**: Qwen2.5-0.5B / Qwen2.5-0.5B-Instruct CPU vs PLLU 完全一致
- **TinyLlama-1.1B-Chat**: 编译+PLLU推理可出正确结果
- **SmolLM2-135M-Instruct**: 编译+PLLU推理 Layer 0 cosine=0.999996 vs CPU
- 仿真器性能: ~24s/token

### 已验证模型矩阵

| 模型 | hidden | heads/kv | 编译 | PLLU E2E | CPU 一致 |
|------|--------|----------|------|---------|---------|
| Qwen2.5-0.5B | 896 | 14/2 | ✅ | ✅ | 100% (top token) |
| Qwen2.5-0.5B-Instruct | 896 | 14/2 | ✅ | ✅ | 100% |
| TinyLlama-1.1B-Chat | 2048 | 32/4 | ✅ | ✅ | 待验证 |
| SmolLM2-135M-Instruct | 576 | 9/3 | ✅ | ✅ | 99.9996% (Layer 0) |

## 待解决问题

### P2 — 遗留设计债务

- OI-RTL-1: DDR PHY CDC 集成（需 DDR IP 选型后处理）

## 下一步

- 大模型 E2E（Llama-3.2-1B 访问被拒，寻找替代开放模型如 Mistral-7B / Phi-2）
- FPGA 方向推进
