# Qwen E2E 输出错误 — 根因分析

## 日期: 2026-03-24

## 摘要

Qwen 0.5B E2E 输出重复 token 的根因是 `compile_hf()` 使用了旧 lowering pipeline，共发现并修复 4 个 bug。

## 根因 1: compile_hf 使用旧 lowering（最根本）

`scripts/compile_model.py:565`:
```python
result = compile_high_module_to_pllu(high_module, out_path)  # 默认 use_new_lowering=False
```

旧 lowering 对 Qwen 有以下致命问题：
- **MAC k_count 错误**: `mac_start 8, 9, {k_val}` 中 k_val=896（原始 K 维度），应该是 112（896/8=k_count）
- **L1 权重覆盖 embedding**: 权重从 0x0000 写入 0x7000 字节，覆盖了 0x0050 处的 embedding
- **固定地址**: 所有 MAC 使用 R8=0, R9=16，不同投影共享相同地址
- **无 DMA**: 不从 DRAM 加载权重，预加载到 64KB L1 放不下

**修复**: `compile_hf()` 改为传 `use_new_lowering=True` + 写入 metadata `"lowering": "new"`

## Bug 2: op_lowering 缺少 halt/nop 映射

`compiler/python/pllu_compiler/passes/op_lowering.py` 的 `_LOWERING_MAP` 缺少 `pllu_high.halt` 和 `pllu_high.nop` 的映射，导致 HALT 指令被丢弃，程序永远不会停止。

**修复**: 添加 `"pllu_high.halt": _lower_simple(lambda op: lo.HaltOp.build())` 和 nop

## Bug 3: R3 参数表指针被 clobber

op_lowering 中 3 处使用 R3 作为 DMA 临时寄存器：
1. `_lower_dma_store_result` line 429: `LoadImmOp.build(3, src_addr >> 4)`
2. `_lower_store_tile_result` line 447: `LoadImmOp.build(3, src_addr >> 4)`
3. readback DMA line 281: `LoadImmOp.build(3, output_addr >> 4)`

R3 = 0x3F00（参数表基地址），被覆盖后后续 LOAD_L1 从参数表读取的值全部错误。

**修复**: 全部改用 R4 作为临时寄存器

## Bug 4: R13 循环计数器 / L2 输出指针冲突

`_lower_store_tile_result` 使用 R13 作为 L2 输出 DMA 目标，并在每次 store 后 R13 += 1。但 LOOP_START 也使用 R13 作为硬件循环计数器（R13-R15 是 3 级嵌套循环计数器）。

循环内 R13 += 1（store）和 LOOP_END R13 -= 1（loop）互相抵消，导致无限循环。

**修复**: StoreTileResult 改用 R14 作为 L2 输出指针

## Bug 5: compile_hf 未传 num_pllus=64

`compile_high_module_to_pllu` 调用 `run_lowering_pipeline(high_module)` 时 `num_pllus=0`（默认）。
tile_analysis_pass 在 num_pllus=0 时使用 `GemmOp.m`（decode 模式 M=1）做 M-tiling，
导致 M 维只有 1 个 tile，不生成 M-tile 循环。

**修复**: compile_hf 传 `num_pllus=64`，compile_pipeline 链路全程传递

## 剩余问题

1. **IRAM 溢出 (P0)**: 271 > 256 条指令上限，M-tile 循环增加了额外指令
2. **M-tile readback 不完整 (P1)**: 第二 M-tile (elements 8-13) 未被 L2→L1 DMA 更新，仍为原始 embedding 值
3. **FP16 溢出 (P2)**: VEC MUL、MAC matmul 在后续层仍有 overflow 警告

## 调试方法

比较仿真器输出和 numpy 参考：
```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python scripts/debug_e2e.py --model-dir /tmp/qwen_test_new/
```
