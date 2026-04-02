# LayerNorm Lowering Bug 修复 (2026-04-02)

## 问题

LayerNorm lowering (mean_sub → 委托 _lower_rms_norm) 产生全零输出。

## 根因

### Bug 1: R4 (scratch 区地址) 未初始化

`_lower_rms_norm` 中 R4 被隐式依赖为 `_SCRATCH_VEC_BASE`，但该值只在
`_emit_init_sequence` 中设置（需有 TiledGemmOp 才会触发）。

当 LayerNormOp 调用 `_lower_rms_norm` 时，如果前面没有 GemmOp 的 init 序列，
R4=0（默认），导致所有 scratch 操作都写到 output 区 (slot 0)，数据被覆盖。

**关键指令**:
```
vec_op R4=abs(R5,R5)  # 应写到 scratch[0x110]，实际写到 output[0x000]
vec_op R4=mul(R5,R5)  # x² 结果也写到 output[0x000]
```

**修复**: 在 `_lower_rms_norm` 开头添加 `LoadImm R4, scratch_vec`。

### Bug 2: norm_idx_map 未注册 LayerNormOp

`op_lowering_pass` 的 dispatch 循环只对 `RmsNormOp` 注册 `norm_idx_map`，
LayerNormOp 不注册。导致 `_lower_rms_norm` 中 gamma 参数表索引始终为 0。

**影响**: Pythia 等模型每层有 2 个 LayerNorm，第二个 LN 会加载错误的 gamma 权重。

**修复**: dispatch 循环同时注册 `RmsNormOp` 和 `LayerNormOp`。

## 验证

- E2E 数值测试: dim=32/pllus=4 → cosine=0.992; dim=512/pllus=64 → cosine=0.985
- 全量测试套件: 2865 passed, 13 failed (全部是预存的 ParamTableLayout slot 越界)
- test_op_lowering::test_layer_norm: 从 FAIL → PASS

## 方法论

- 静态分析指令序列看不出 R4 未初始化问题，因为寄存器值在编译期不可见
- 端到端仿真器测试直接暴露了问题：输出全零 + R4=0
- LUT 需要正确初始化（preloaded_luts 或正确的 L1 header），否则 rsqrt 结果错误
