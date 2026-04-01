# Phase 3: 编译器功能补全 + 更多模型 实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 补齐编译器缺失算子和边界处理，修复 GQA pattern matching 阻塞，支持 Llama-3.2-1B E2E 推理验证。

**Architecture:** 先审计算子覆盖状态，修复 torch-mlir 路径的 GQA pattern matching（最大阻塞），补齐边界测试，然后逐模型推进 E2E 验证。每个新模型走完整流程：导出 → 编译 → 仿真 → CPU 对比。

**Tech Stack:** Python 3.11, MLIR/LLVM 19.1, torch-mlir, onnx, transformers, numpy, pytest

**Spec 文档:** `docs/superpowers/specs/2026-04-01-verification-compiler-roadmap-design.md` Phase 3 章节

---

## 现有基础（实现前必读）

### 编译器架构

```
输入 (.onnx / .pt) → 前端 (OnnxImporter / TorchMlirImporter)
  → PlluHigh IR → 15-pass 编译 → PlluLow IR → ISA 编码 → .pllu 二进制
```

**三条输入路径:**
1. **ONNX 模板路径** (工作中): 从权重名推断模型结构，生成模板 PlluHigh IR
2. **torch-mlir 路径** (GQA 阻塞): PyTorch → torch-mlir → linalg → PlluHigh
3. **GGUF 路径** (骨架): 未完整实现

### 关键文件

| 文件 | 职责 |
|------|------|
| `compiler/python/pllu_compiler/frontend/onnx_importer.py` | ONNX 模板化导入 |
| `compiler/python/pllu_compiler/frontend/torch_mlir_importer.py` | torch-mlir 路径导入 |
| `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py` | linalg → PlluHigh pattern matching（**GQA 阻塞点**） |
| `compiler/python/pllu_compiler/passes/compile_pipeline.py` | 编译 pipeline 主控 |
| `compiler/python/pllu_compiler/passes/op_lowering.py` | PlluHigh → PlluLow 算子降级 |
| `compiler/python/pllu_compiler/passes/tile_analysis.py` | Tiling 分析 |
| `compiler/python/pllu_compiler/passes/tile_expansion.py` | Loop 展开 |
| `compiler/python/pllu_compiler/passes/static_verify.py` | 硬件约束检查 |
| `compiler/python/pllu/dialects/pllu_high.py` | PlluHigh 算子定义（20 个 op） |
| `compiler/python/pllu_compiler/backend/isa_encoder.py` | ISA 编码 |

### 当前 E2E 状态

| 模型 | ONNX 路径 | torch-mlir 路径 | 仿真 E2E |
|------|----------|----------------|---------|
| Qwen2.5-0.5B | ✅ 工作 | ❌ xfail (GQA) | ✅ CPU vs PLLU 一致 |
| Llama-3.2-1B | 未测试 | ❌ (GQA) | 未测试 |

### 已知差距（从代码探索确认）

1. **GQA pattern matching 失败** — torch-mlir 路径对 GQA 的 reshape/transpose/extract_slice 无法匹配
2. **ONNX 路径不解析图算子** — 纯模板，限制模型通用性
3. **缺失激活函数** — swish, mish, hardswish, gelu_approximate 未实现
4. **无 INT8/FP8 量化** — 仅 W4A4, W4A8, FP16
5. **边界维度未测试** — M/K/N=1, 非对齐 tile
6. **编译错误诊断不清晰** — 部分路径 silent fail

---

## 文件结构

| 操作 | 路径 | 职责 |
|------|------|------|
| 新建 | `compiler/tests/pytest/test_operator_audit.py` | 算子覆盖审计测试 |
| 修改 | `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py` | 修复 GQA pattern matching |
| 新建 | `compiler/tests/pytest/test_gqa_patterns.py` | GQA pattern 单元测试 |
| 修改 | `compiler/python/pllu_compiler/passes/tile_analysis.py` | 边界维度处理 |
| 修改 | `compiler/python/pllu_compiler/passes/tile_expansion.py` | 边界维度处理 |
| 新建 | `compiler/tests/pytest/test_boundary_dims.py` | 边界维度测试 |
| 新建 | `compiler/tests/pytest/test_llama_e2e.py` | Llama-3.2-1B E2E 测试 |
| 修改 | `compiler/python/pllu_compiler/frontend/onnx_importer.py` | Llama 权重名适配 |

---

## Chunk 1: 算子覆盖审计

### Task 1: 系统化算子覆盖审计

**目标:** 建立 PlluHigh 算子 → ONNX op → 真实模型需求的映射表，识别缺口。

**Files:**
- Create: `compiler/tests/pytest/test_operator_audit.py`

- [ ] **Step 1: 读取 PlluHigh 算子定义**

Read: `compiler/python/pllu/dialects/pllu_high.py` — 提取全部 20 个 PlluHigh op 的名称和参数

- [ ] **Step 2: 读取 op_lowering.py 确认哪些 op 有完整 lowering**

Read: `compiler/python/pllu_compiler/passes/op_lowering.py` — 确认每个 PlluHigh op 是否有对应的 lower_* 方法

- [ ] **Step 3: 创建审计测试**

Create `compiler/tests/pytest/test_operator_audit.py`:

```python
"""算子覆盖审计：验证每个 PlluHigh op 都有 lowering 实现"""
import pytest

pytestmark = pytest.mark.smoke


def test_all_pllu_high_ops_have_lowering():
    """每个 PlluHigh 计算/归一化/激活 op 都应有 lowering 路径"""
    from pllu_compiler.passes.op_lowering import OpLoweringPass
    
    # 需要 lowering 的核心 op 列表（数据搬运 op 除外）
    core_ops = [
        "GemmOp", "AttentionOp", "FfnOp", "MoeFfnOp",
        "LayerNormOp", "RmsNormOp",
        "SoftmaxOp", "ActivationOp",
        "ElementwiseOp", "BiasAddOp", "RopeOp",
        "ReduceHighOp", "TopkOp",
    ]
    
    pass_inst = OpLoweringPass()
    for op_name in core_ops:
        method_name = f"lower_{op_name}".replace("Op", "").lower()
        # 检查是否有对应的 lower 方法（可能命名不同）
        # 实现者需要确认实际方法名后适配此测试
        has_lowering = hasattr(pass_inst, method_name) or \
                       any(method_name.replace("_", "") in m.lower() 
                           for m in dir(pass_inst) if m.startswith("lower"))
        assert has_lowering, f"{op_name} 缺少 lowering 实现"


def test_activation_functions_coverage():
    """验证所有声明的激活函数在 LUT 中有对应实现"""
    from pllu_compiler.backend.lut_gen import generate_lut_table
    
    required_functions = ["gelu", "silu", "sigmoid", "tanh", "exp", "reciprocal"]
    for func in required_functions:
        table_data = generate_lut_table(func)
        assert table_data is not None, f"激活函数 {func} 缺少 LUT 实现"
        assert len(table_data) > 0, f"激活函数 {func} LUT 为空"


def test_elementwise_op_codes_complete():
    """ElementwiseOp 支持全部 VEC ALU op codes"""
    expected_ops = [
        "add", "sub", "mul", "max", "min", "abs", "neg",
        "select", "gather", "scatter", "clamp", "scale",
    ]
    # 实现者需要从 PlluHigh ElementwiseOp 的 op_code 映射确认
    # 这里验证映射表完整性
    from pllu.dialects.pllu_high import ElementwiseOp
    # 检查 ElementwiseOp 的 op_type 参数或枚举
    # 具体检查方式需读取代码后确认
```

注意：此测试高度依赖编译器内部 API。实现者需先读取相关源码，确认 OpLoweringPass 的方法命名规则、generate_lut_table 的签名、ElementwiseOp 的参数结构，然后适配测试代码。

- [ ] **Step 4: 运行测试，记录哪些通过哪些失败**

Run: `python -m pytest compiler/tests/pytest/test_operator_audit.py -v`

失败的测试即为需要补齐的算子。将结果记录到 commit message。

- [ ] **Step 5: Commit**

```bash
git add compiler/tests/pytest/test_operator_audit.py
git commit -m "test: 算子覆盖审计——识别缺失 lowering 和 LUT 实现"
```

---

## Chunk 2: 修复 GQA Pattern Matching（最大阻塞）

### Task 2: 分析 GQA 失败模式

**Files:**
- Read: `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py`
- Read: `compiler/tests/pytest/test_real_model_e2e.py`

- [ ] **Step 1: 读取当前 linalg_to_pllu_high.py 完整实现**

了解：
- 已有的 pattern matcher 列表
- 如何匹配 linalg.generic → PlluHigh op
- GQA 需要匹配什么样的 linalg pattern

- [ ] **Step 2: 读取 test_real_model_e2e.py 中的 xfail 测试**

了解：
- 具体的失败 traceback
- GQA 产生的 linalg IR 长什么样
- 失败发生在哪个 pass

- [ ] **Step 3: 创建 GQA pattern 的最小复现测试**

Create `compiler/tests/pytest/test_gqa_patterns.py`:

```python
"""GQA attention pattern matching 测试

GQA (Grouped-Query Attention) 中 K/V head 数 < Q head 数，
需要对 K/V 做 broadcast/repeat 后再计算 attention。
这在 linalg IR 中表现为 extract_slice + reshape + broadcast/expand 模式。
"""
import pytest
import numpy as np

pytestmark = pytest.mark.nightly


def test_gqa_head_broadcast_pattern():
    """GQA 的 K/V head broadcast: 2 KV heads → 14 Q heads (Qwen2.5 配置)
    
    验证编译器能处理 KV head 重复展开的 pattern。
    """
    # 构造最小 GQA 配置
    hidden_dim = 64
    num_q_heads = 4
    num_kv_heads = 2  # GQA: 4 Q heads sharing 2 KV heads
    head_dim = hidden_dim // num_q_heads  # 16
    
    # 模拟 Q*K^T 的输入:
    # Q shape: (num_q_heads, seq_len, head_dim) = (4, 1, 16)
    # K shape: (num_kv_heads, seq_len, head_dim) = (2, 1, 16)
    # GQA 需要将 K broadcast 到 (4, 1, 16)
    
    q = np.random.randn(num_q_heads, 1, head_dim).astype(np.float16)
    k = np.random.randn(num_kv_heads, 1, head_dim).astype(np.float16)
    
    # numpy 参考：repeat K to match Q heads
    repeat_factor = num_q_heads // num_kv_heads  # 2
    k_expanded = np.repeat(k, repeat_factor, axis=0)  # (4, 1, 16)
    
    # Q @ K^T per head
    ref_scores = np.einsum('hsd,htd->hst', q.astype(np.float32), k_expanded.astype(np.float32))
    
    assert ref_scores.shape == (num_q_heads, 1, 1)
    assert np.all(np.isfinite(ref_scores))
    
    # TODO: 当 linalg_to_pllu_high 修复后，这里应该走：
    # 1. 构造包含 GQA 的 linalg IR
    # 2. 运行 linalg_to_pllu_high pass
    # 3. 验证输出包含正确的 AttentionOp (gqa=True)
    # 
    # 目前先验证数学正确性作为 baseline
```

- [ ] **Step 4: 修复 linalg_to_pllu_high.py 的 GQA pattern**

读取失败的 linalg IR pattern，在 linalg_to_pllu_high.py 中添加对应的 matcher。

这是此 Phase 最复杂的任务。具体实现取决于：
- torch-mlir 对 GQA 生成的具体 linalg IR 结构
- 现有 pattern matcher 的扩展接口
- 是否需要 multi-op pattern matching（跨多个 linalg.generic）

如果修复过于复杂，回退方案：增强 ONNX 模板路径支持 Llama 模型结构。

- [ ] **Step 5: 验证 GQA 测试通过**

Run: `python -m pytest compiler/tests/pytest/test_gqa_patterns.py -v`

- [ ] **Step 6: 运行全量编译器测试无回退**

Run: `python -m pytest compiler/tests/pytest/ -v --tb=short -q | tail -5`

- [ ] **Step 7: Commit**

```bash
git add compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py \
        compiler/tests/pytest/test_gqa_patterns.py
git commit -m "fix: linalg_to_pllu_high GQA attention pattern matching"
```

---

## Chunk 3: 编译器边界测试 + 健壮性

### Task 3: 边界维度测试

**Files:**
- Create: `compiler/tests/pytest/test_boundary_dims.py`

- [ ] **Step 1: 读取 tile_analysis.py 和 tile_expansion.py**

了解 tiling 逻辑如何处理极端维度。

- [ ] **Step 2: 创建边界维度测试**

```python
"""编译器边界维度测试：极端 M/K/N 值"""
import pytest

pytestmark = pytest.mark.nightly


@pytest.mark.parametrize("m,k,n", [
    (1, 64, 64),      # M=1: 单 token decode
    (64, 1, 64),      # K=1: 极小 K
    (64, 64, 1),      # N=1: 单输出
    (1, 1, 1),        # 全部最小
    (8, 4096, 8),     # 超大 K（需要多次 K-tile）
    (1, 896, 4864),   # Qwen2.5 实际 FFN 维度 decode
])
def test_gemm_boundary_dimensions(m, k, n):
    """GemmOp 在边界维度下应能正确 tile 和 lowering"""
    # 构造 GemmOp 的 PlluHigh IR，运行 tile_analysis + tile_expansion
    # 验证生成的 loop 结构合理（无零次循环、无越界）
    from pllu_compiler.passes.tile_analysis import TileAnalysisPass
    from pllu_compiler.passes.tile_expansion import TileExpansionPass
    
    # 实现者需要：
    # 1. 构造包含单个 GemmOp(m=m, k=k, n=n) 的 IR
    # 2. 运行 TileAnalysisPass
    # 3. 运行 TileExpansionPass
    # 4. 验证输出 IR 中的 loop bounds 都 > 0
    # 5. 验证不会产生越界 L1 地址
    pass  # 实现者根据实际 IR 构造 API 填写


@pytest.mark.parametrize("k", [1, 7, 15, 16, 17, 31, 32, 33, 63, 64, 128, 256, 512])
def test_k_tiling_various_sizes(k):
    """K 维 tiling 对各种 K 值都应正确"""
    # 验证 K-tile 计算不会产生零余数或越界
    pass  # 同上
```

注意：这些测试需要了解如何以编程方式构造 PlluHigh IR 并运行 pass。实现者需先读取 compile_pipeline.py 和现有测试了解 IR 构造模式。

- [ ] **Step 3: 运行测试，修复发现的问题**

- [ ] **Step 4: Commit**

```bash
git add compiler/tests/pytest/test_boundary_dims.py
git commit -m "test: 编译器边界维度测试——极端 M/K/N 和非对齐 tile"
```

### Task 4: 编译器错误诊断改进

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/static_verify.py`
- Modify: `compiler/python/pllu_compiler/passes/compile_pipeline.py`

- [ ] **Step 1: 读取 static_verify.py**

了解当前 7 种错误检查和 5 种质量警告是什么。

- [ ] **Step 2: 读取 compile_pipeline.py**

了解错误如何在 pipeline 中传播和报告。

- [ ] **Step 3: 识别 silent fail 路径**

在 compile_pipeline.py 中搜索：
- 空的 except 块
- 返回 None 而非抛异常的路径
- 缺少日志的错误处理

- [ ] **Step 4: 添加错误诊断测试**

```python
def test_unsupported_op_gives_clear_error():
    """编译器遇到不支持的 op 应给出清晰错误而非 silent fail"""
    # 构造包含未支持 op 的 IR
    # 验证编译失败时错误消息包含 op 名称和位置
    pass

def test_dimension_overflow_detected():
    """维度超出硬件限制时应给出明确错误"""
    # 构造超大维度的 GemmOp（如 L1 放不下）
    # 验证 static_verify 报告具体错误
    pass
```

- [ ] **Step 5: 修复发现的 silent fail 路径**

- [ ] **Step 6: Commit**

```bash
git add compiler/python/pllu_compiler/passes/static_verify.py \
        compiler/python/pllu_compiler/passes/compile_pipeline.py \
        compiler/tests/pytest/
git commit -m "fix: 编译器错误诊断改进——消除 silent fail + 清晰错误消息"
```

---

## Chunk 4: Llama-3.2-1B E2E 验证

### Task 5: ONNX Importer 适配 Llama 模型

**Files:**
- Modify: `compiler/python/pllu_compiler/frontend/onnx_importer.py`
- Create: `compiler/tests/pytest/test_llama_e2e.py`

- [ ] **Step 1: 分析 Llama-3.2-1B 的权重命名和结构**

```python
# Llama-3.2-1B 配置:
# hidden_size: 2048
# num_attention_heads: 32
# num_key_value_heads: 8  (GQA 4:1)
# intermediate_size: 8192
# num_hidden_layers: 16
# head_dim: 64
# max_position_embeddings: 131072
# rope_theta: 500000.0
# 
# 权重命名 (HuggingFace):
# model.layers.{i}.self_attn.q_proj.weight  shape: (2048, 2048)
# model.layers.{i}.self_attn.k_proj.weight  shape: (512, 2048)  # 8 heads
# model.layers.{i}.self_attn.v_proj.weight  shape: (512, 2048)  # 8 heads
# model.layers.{i}.self_attn.o_proj.weight  shape: (2048, 2048)
# model.layers.{i}.mlp.gate_proj.weight     shape: (8192, 2048)
# model.layers.{i}.mlp.up_proj.weight       shape: (8192, 2048)
# model.layers.{i}.mlp.down_proj.weight     shape: (2048, 8192)
# model.layers.{i}.input_layernorm.weight   shape: (2048,)
# model.layers.{i}.post_attention_layernorm.weight shape: (2048,)
```

- [ ] **Step 2: 读取 onnx_importer.py 确认需要的适配**

重点检查：
- 权重名模式匹配是否覆盖 Llama 的命名
- GQA head 比例（num_kv_heads != num_heads）是否正确处理
- rope_theta 参数是否可配置
- FFN 结构（SwiGLU）是否正确识别

- [ ] **Step 3: 创建 Llama E2E 编译测试（不含真实模型权重）**

```python
"""Llama-3.2-1B E2E 编译测试"""
import pytest
import numpy as np

pytestmark = pytest.mark.nightly


def _create_llama_config():
    """Llama-3.2-1B 配置（缩小版用于测试）"""
    return {
        "hidden_size": 64,        # 缩小
        "num_attention_heads": 4,
        "num_key_value_heads": 2,  # GQA 2:1
        "intermediate_size": 128,  # 缩小
        "num_hidden_layers": 2,    # 缩小
        "head_dim": 16,
        "rope_theta": 500000.0,
        "vocab_size": 128256,
    }


def test_llama_config_detection():
    """OnnxImporter 应正确检测 Llama 模型配置"""
    # 构造带 Llama 权重名模式的 mock ONNX 模型
    # 验证 importer 正确检测出 GQA 配置
    pass


def test_llama_compile_synthetic():
    """缩小版 Llama 模型应能完整编译到 .pllu"""
    config = _create_llama_config()
    # 1. 构造权重
    # 2. 调用编译 pipeline
    # 3. 验证输出 .pllu 文件非空
    # 4. 验证 header 中 num_kv_heads 正确
    pass


@pytest.mark.skipif(True, reason="需要真实 Llama-3.2-1B 模型权重")
def test_llama_real_model_e2e():
    """真实 Llama-3.2-1B E2E：编译 + 仿真 + CPU 对比
    
    条件: 需要下载 meta-llama/Llama-3.2-1B 权重
    验收: 余弦相似度 > 0.99
    """
    pass
```

- [ ] **Step 4: 实现 OnnxImporter 的 Llama 适配**

根据 Step 2 的分析，修改 onnx_importer.py：
- 添加 Llama 权重名模式匹配
- 确保 GQA head 比例正确传递
- 确保 rope_theta 可配置

- [ ] **Step 5: 运行缩小版 Llama 编译测试**

Run: `python -m pytest compiler/tests/pytest/test_llama_e2e.py -v -k "not real_model"`

- [ ] **Step 6: 运行全量编译器测试无回退**

Run: `python -m pytest compiler/tests/pytest/ -v --tb=short -q | tail -5`

- [ ] **Step 7: Commit**

```bash
git add compiler/python/pllu_compiler/frontend/onnx_importer.py \
        compiler/tests/pytest/test_llama_e2e.py
git commit -m "feat: Llama-3.2-1B 编译支持——OnnxImporter GQA 适配 + 缩小版 E2E 测试"
```

### Task 6: Llama-3.2-1B 仿真 E2E 对比（如果 Task 5 成功）

**前置条件:** Task 5 的缩小版 Llama 编译测试通过

- [ ] **Step 1: 扩展 test_llama_e2e.py 添加仿真对比测试**

```python
def test_llama_synthetic_simulation_match():
    """缩小版 Llama: 编译 → 仿真 → numpy 对比"""
    config = _create_llama_config()
    # 1. 生成随机权重
    # 2. 编译到 .pllu
    # 3. 加载到仿真器运行 1 token
    # 4. 用 numpy 参考实现计算同一输入
    # 5. 比较输出余弦相似度 > 0.99
    pass
```

实现者需要参考现有 `compiler/tests/pytest/test_model_e2e.py` 中的仿真对比模式。

- [ ] **Step 2: 运行仿真测试**

- [ ] **Step 3: Commit**

```bash
git add compiler/tests/pytest/test_llama_e2e.py
git commit -m "test: Llama 缩小版仿真 E2E——编译→仿真→numpy 余弦相似度验证"
```

---

## Chunk 5: 集成验证

### Task 7: 全量回归 + PROGRESS.md

- [ ] **Step 1: 运行全量测试**

```bash
python -m pytest sim/test/ compiler/tests/pytest/ -v --tb=short -q | tail -10
```

- [ ] **Step 2: 总结算子审计结果**

列出：
- 已实现算子数量
- 缺失算子及其优先级
- GQA 修复状态
- Llama 编译状态

- [ ] **Step 3: 更新 PROGRESS.md**

在 Phase 2 状态行之后添加：
```markdown
- **Phase 3 编译器完善进展**: 算子审计完成、GQA pattern 修复、边界维度测试、Llama 缩小版编译通过
```

- [ ] **Step 4: Commit**

```bash
git add PROGRESS.md
git commit -m "chore: 更新 PROGRESS.md — Phase 3 编译器功能补全进展"
```

---

## 注意事项

### 探索性 Task 的处理

Phase 3 与 Phase 1/2 不同：编译器工作探索性更强，代码模板无法完全预写。上述 Task 中标记 `pass` 和 "实现者需要" 的部分，subagent 应：

1. 先读取相关源码了解实际 API
2. 参考现有测试模式（`test_model_e2e.py`, `test_lowering.py`）
3. 适配代码后运行验证
4. 如果遇到阻塞，报告 BLOCKED 并说明原因

### GQA 修复的回退方案

如果 torch-mlir 路径的 GQA pattern matching 修复过于复杂：
- **回退到 ONNX 模板路径**: 增强 onnx_importer.py 支持 Llama 模型结构
- **标注技术债**: 在 PROGRESS.md 记录 torch-mlir GQA 修复为 P2 待解决

### 模型维度

Phase 3 暂不要求真实大模型 E2E（需要大量 GPU 内存下载和运行）。优先确保：
1. 缩小版模型（hidden=64, layers=2）能完整编译 + 仿真
2. 真实模型的配置检测和权重导入正确
3. 数值精度在缩小版上验证通过
