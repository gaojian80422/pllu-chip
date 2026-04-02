# pllu-chip 项目进度

## 当前状态

- 2878 sim+compiler 测试通过 (0 failed), RTL cocotb 362 测试通过
- **Fused Attention (Online Softmax)**: 支持任意长度序列
- **E2E 验证通过** (历史): Qwen2.5-0.5B 曾 100% CPU 一致, 当前因依赖版本变化需重新验证
- **TinyLlama-1.1B-Chat**: 编译+PLLU推理可出正确结果
- **SmolLM2-135M-Instruct**: 编译+PLLU推理 Layer 0 cosine=0.999996 vs CPU
- **多架构支持**: compile_hf 泛化支持 Llama/Qwen/GPTNeoX/Phi/StableLM
- **Overlay 验证**: Pythia-70m 5083→5154 条指令动态切分执行成功
- **Pattern matcher 修复**: LayerNorm/RmsNorm 正确区分（subf 负检查）
- 仿真器性能: ~24s/token (Qwen 0.5B), ~5s/token (Pythia 70M)

### 已验证模型矩阵

| 模型 | 架构 | hidden | heads/kv | 编译 | PLLU E2E | CPU 一致 | 备注 |
|------|------|--------|----------|------|---------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | ✅ | ✅ | ❓ | 依赖变化后需重新验证 |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | ✅ | ✅ | ❓ | 同上 |
| TinyLlama-1.1B-Chat | llama | 2048 | 32/4 | ✅ | ✅ | 待验证 | |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | ✅ | ✅ | 99.9996% (L0) | |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | ✅ | ✅ | ❌ | P1: 输出值异常大, GEMM/DMA 寻址 |
| Pythia-70m | gpt_neox | 512 | 8/8 | ✅ | ✅ | ❌ | P1: parallel norm + LN bias 未实现 |

## 待解决问题

### P1 — 精度

- **OI-ATTN-1**: SmolLM2-360M — 编译恢复(✅), Layer 0 输出值异常大(~760), 非 norm 问题
- **OI-LN-2**: Pythia-70m — sequential mode(✅) + dual norm(✅) + overlay 修复(✅) + tail 消费(✅) + IR 清理(✅), 但 Layer 0 仍 ≈ gamma。独立 LayerNorm 测试 cos=0.99, 全 pipeline cos=-0.04, 差异在 pipeline 上下文中

### P2 — 已修复

- ~~OI-LN-1~~: LayerNorm lowering 两个 bug 已修复 ✅
  - R4(scratch 区地址)未在 `_lower_rms_norm` 中初始化 → 添加显式 `LoadImm R4`
  - `norm_idx_map` 未注册 LayerNormOp → gamma 索引错误（多 LN 模型）
- ~~OI-IRAM-1~~: overlay_split 强制切分保留 OVERLAY_LOAD 空间 ✅ (bootstrap=4096)
- ~~OI-LN-pattern~~: LayerNorm 不再被误匹配为 RmsNorm ✅ (subf 负检查)

### P2 — 已修复 (本次)

- ~~ParamTableLayout slot 越界~~: GAMMA_OFFSET_BASE 从 2 slot 扩展到 3 slot ✅（final_norm 需要第 3 个 gamma slot）
- ~~static_verify V1~~: IRAM 超限从 error 降为 warning ✅（overlay_split 可处理）
- ~~test_layer_norm 断言过时~~: 适配 mean_sub + RmsNorm 委托实现 ✅

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成（需 DDR IP 选型后处理）

## 下一步

- **E2E 编译管线回归**: 当前管线产出 7334 条指令(旧 1564 条), 子程序提取效率下降, E2E 推理不正确。根因: 中间 commits 修改了 lowering/scheduling/peephole 导致指令序列变化, 需逐 commit 二分编译器代码
- **LUT 数据格式已修复**: make_lut_l1_data FP16→FP32 header 匹配 sim c02b223d 的 SET_LUT 变更
- **LayerNorm bias (beta)**: Pythia 等模型需要, 当前只有 gamma 无 beta
- 多模态: SmolVLM-256M 结构分析完成，LayerNorm 已修复可推进
- FPGA 方向推进
