# E2E 编译管线回归根因 (2026-04-02)

## 问题

Qwen2.5-0.5B 新编译产出 7334 条指令 (旧版 ~1130 条), E2E 推理输出错误。

## 根因

`compile_hf()` 使用 `DecoderLayerWrapper` 包装单层供 torch-mlir trace,
但 wrapper 没有 HuggingFace 的 `config` 属性。

传导链:
1. `TorchMlirImporter(wrapper, x)` 的 `_build_model_config()` 检测 `getattr(model, "config", None)` → 返回 `None`
2. `linalg_to_pllu_high()` 中 `target_num_pllus = model_config.get("num_pllus", 1) if model_config else 1` → 默认 1
3. `ElementwiseOp` 和 `ActivationOp` 被标注 `vector_dim=4864, num_pllus=1`
4. `_local_vector_dim()` 计算 `local_dim = 4864 / 1 = 4864` (应为 4864/64 = 76)
5. 每个 activation/elementwise 生成 ~608 个 8-lane chunk → 指令数膨胀 ~64x

## 修复

1. `TorchMlirImporter.__init__` 新增 `model_config` 参数
2. `compile_hf()` 构造完整 `model_config` 字典传入 importer
3. `import_model()` 优先使用外部传入的 config

## 验证

- 修复后 Qwen2.5-0.5B: 1131 条指令, E2E 推理 3/3 token 100% 匹配 CPU ("2，2")
- 2878 测试全部通过, 0 失败

## 关键教训

当 wrapper model 不暴露原始 config 时, frontend 的 `num_pllus` 默认值 1 会导致
每个 PLLU 处理完整维度而非本地份额。这类 "默认值静默降级" bug 不会导致编译失败,
只会导致指令数膨胀和运行时计算错误。
