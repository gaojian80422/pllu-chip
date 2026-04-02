# pllu-chip 项目进度

## 当前状态

- 2878 sim+compiler 测试通过 (0 failed), RTL cocotb 362 测试通过
- **Fused Attention (Online Softmax)**: 支持任意长度序列
- **多架构支持**: compile_hf 泛化支持 Llama/Qwen/GPTNeoX/Phi/StableLM
- **Overlay 验证**: 动态切分执行机制 + 子程序保护
- **Pattern matcher**: LayerNorm/RmsNorm 正确区分 + RoPE 误匹配排除 + tail 完整消费

### 已验证模型矩阵

| 模型 | 架构 | hidden | heads/kv | 编译 | PLLU E2E | CPU 一致 | 备注 |
|------|------|--------|----------|------|---------|---------|------|
| Qwen2.5-0.5B | qwen2 | 896 | 14/2 | ✅ | ✅ | ❓ | P1: 编译管线回归 |
| Qwen2.5-0.5B-Instruct | qwen2 | 896 | 14/2 | ✅ | ✅ | ❓ | 同上 |
| TinyLlama-1.1B-Chat | llama | 2048 | 32/4 | ✅ | ✅ | 待验证 | |
| SmolLM2-135M-Instruct | llama | 576 | 9/3 | ✅ | ✅ | ❓ | 同上 |
| SmolLM2-360M-Instruct | llama | 960 | 15/5 | ✅ | ✅ | ❌ | P1: 输出值异常大 |
| Pythia-70m | gpt_neox | 512 | 8/8 | ✅ | ✅ | ❌ | P1: sequential mode 已实现 |

## 待解决问题

### P0 — E2E 编译管线回归

子程序提取效率下降: 当前 7334 条 vs 旧版 1564 条, 导致 E2E 推理不正确。

**根因链**: 中间 commits 修改 lowering/scheduling/peephole → 子程序体签名变化 → 提取率下降 → 7334 条程序中存在功能差异。旧版 1564 条编译产物 + 旧运行时 → 正确; 新编译 → 错误。需逐 commit 二分编译器 passes。

### P1 — 精度

- **OI-ATTN-1**: SmolLM2-360M — 编译通过, Layer 0 输出值异常大(~760)
- **OI-LN-2**: Pythia-70m — sequential mode + dual norm + overlay 修复 + tail 消费 + IR 清理全部完成, 但编译管线回归影响精度

### P2 — 已修复 (本轮)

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

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成（需 DDR IP 选型后处理）
- LayerNorm bias (beta): Pythia 等模型需要, 当前只有 gamma

## 下一步

1. **E2E 编译管线回归二分**: 逐 commit 二分 lowering/scheduling/peephole, 定位子程序签名变化的具体 commit
2. **LayerNorm bias**: 在 `_lower_layer_norm` 后添加 beta DMA + VEC ADD
3. 多模态: SmolVLM-256M 结构分析完成，LayerNorm 已修复可推进
4. FPGA 方向推进
