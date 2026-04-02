# pllu-chip 项目进度

## 当前状态

- 2822+ sim+compiler 测试通过, RTL cocotb 362 测试通过
- **Fused Attention (Online Softmax)**: 支持任意长度序列
- **E2E 验证通过**: Qwen2.5-0.5B / Qwen2.5-0.5B-Instruct CPU vs PLLU 完全一致
- **TinyLlama-1.1B-Chat**: 编译+PLLU推理可出正确结果
- **SmolLM2-135M-Instruct**: 编译+PLLU推理 Layer 0 cosine=0.999996 vs CPU
- **多架构支持**: compile_hf 泛化支持 Llama/Qwen/GPTNeoX/Phi/StableLM
- **Overlay 验证**: Pythia-70m 5083→5154 条指令动态切分执行成功
- **Pattern matcher 修复**: LayerNorm/RmsNorm 正确区分（subf 负检查）
- 仿真器性能: ~24s/token (Qwen 0.5B), ~5s/token (Pythia 70M)

### 已验证模型矩阵

| 模型 | 架构 | hidden | heads/kv | 编译 | PLLU E2E | CPU 一致 | 备注 |
|------|------|--------|----------|------|---------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | ✅ | ✅ | 100% | |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | ✅ | ✅ | 100% | |
| TinyLlama-1.1B-Chat | llama | 2048 | 32/4 | ✅ | ✅ | 待验证 | |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | ✅ | ✅ | 99.9996% (L0) | |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | ✅ | ✅ | ❌ | P1: 需进一步调查 |
| Pythia-70m | gpt_neox | 512 | 8/8 | ✅ | ✅ | ❌ | LayerNorm lowering 调试中 |

## 待解决问题

### P1 — 精度

- **OI-ATTN-1**: SmolLM2-360M cosine=0.013, M-tile readback 排除，需进一步调查
- **OI-LN-1**: LayerNorm pattern 已正确区分(✅)，但 lowering 的 mean subtraction 寄存器交互有 bug。结构已改为 mean_sub → 委托 _lower_rms_norm，但输出仍 ~1.0（gamma值）

### P2 — 已修复

- ~~OI-IRAM-1~~: overlay_split 强制切分保留 OVERLAY_LOAD 空间 ✅ (bootstrap=4096)
- ~~OI-LN-pattern~~: LayerNorm 不再被误匹配为 RmsNorm ✅ (subf 负检查)

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成（需 DDR IP 选型后处理）

## 下一步

- **LayerNorm lowering 调试**: mean subtraction 写入 output 区后被 _lower_rms_norm 读取的数据路径验证
- SmolLM2-360M 精度根因分析（非 readback 问题，需更深入的 MAC/DMA 追踪）
- 多模态: SmolVLM-256M 结构分析完成，等 LayerNorm 修复后可推进
- FPGA 方向推进
