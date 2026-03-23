# torch-mlir 路径补建 + 真实模型 E2E 验证

## 背景

编译器原始设计定义了三条输入路径:

```
路径1: GGUF ──────────────────────→ CompilerModel → .pllu (不走 MLIR)
路径2: ONNX ──→ onnx-mlir ──→ tosa/linalg IR ─┐
                                                ├→ PlluHigh → PlluLow → .pllu
路径3: PyTorch ─→ torch-mlir ─→ tosa/linalg IR ┘
```

当前实现中路径3被折叠为 `torch.onnx.export() → 复用 ONNX 路径`, 丧失了 torch-mlir 直接路径避开 ONNX 限制的设计意图。同时, 编译器从未在真实模型上做过端到端验证(现有测试均为合成数据)。

本设计解决两个问题:
1. 补建 torch-mlir 直接路径 (PyTorch → linalg → PlluHigh)
2. 真实模型 E2E 验证 (编译 → 仿真 → 精度对比)

## 目标架构

```
PyTorch nn.Module
  ↓ torch-mlir (FxImporter, decompose SDPA)
  ↓
linalg-on-tensors IR (标准 MLIR dialect)
  ↓ [序列化为文本, 在项目 MLIR context 中重新解析]
  ↓ linalg_to_pllu_high pass (模式匹配, 新建)
  ↓
PlluHigh Module (MLIR Python API 对象)
  ↓ compile_high_module_to_pllu (新增 Module 入口)
  ↓ 现有 15-pass pipeline
  ↓
PlluLow IR → ISA 编码 → .pllu
  ↓
仿真器 Tile.run() → 输出 → 比对参考
```

ONNX 模板路径保留作为对照, 两条路径产出应在数值上等价(cosine > 0.999), 但 IR 文本不要求相同。

## Phase 0: 环境切换 (Python 3.11)

### 动机

torch-mlir 无 Python 3.12 稳定 wheel (GitHub Issue #2798), 需切换到 3.11。
代码无 3.12 专有语法, mlir-python-bindings 要求 >=3.8, 降级无技术障碍。

### 步骤

1. 安装 Python 3.11 (`deadsnakes PPA` 或系统包)
2. 创建新 venv: `python3.11 -m venv compiler/.venv311/`
3. 安装现有依赖: mlir-python-bindings, numpy, cocotb, pytest 等
4. 跑全量 2155 tests 确认零 regression
5. 安装新依赖: torch-mlir (pinned nightly, 见依赖章节), torch, transformers
6. 验证 torch-mlir 基本功能可用
7. 更新项目文档和脚本中的 venv 路径引用 (.venv312 → .venv311)

### 回退策略

如果 3.11 导致 cocotb 或其他子系统 regression:
- 优先修复 (预期风险极低, 代码无版本特定语法)
- 若无法修复, 退到 Python 3.10 (系统已有, torch-mlir 也支持)

### 验收标准

- 全量 2155 tests 通过 (sim 1359 + compiler 448 + cocotb 348)
- torch-mlir `export_and_import(simple_linear, x, output_type="linalg-on-tensors")` 返回有效 linalg MLIR

## Phase 1: linalg → PlluHigh 转换 (核心)

### 新增文件

```
compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py
compiler/tests/pytest/test_linalg_to_pllu_high.py
```

### MLIR Context 边界处理

torch-mlir 和项目使用不同的 MLIR context (torch-mlir 注册 torch/linalg dialect, 项目注册 PlluHigh/PlluLow dialect)。跨 context 传递 Module 的策略:

```python
def bridge_mlir_contexts(torch_mlir_module) -> ir.Module:
    """torch-mlir context → 项目 context"""
    # 1. 将 torch-mlir Module 序列化为文本 IR
    linalg_ir_text = str(torch_mlir_module)

    # 2. 在项目 context 中重新解析 (注册 linalg 等标准 dialect)
    with ir.Context() as ctx:
        # linalg/arith/math/tensor 是 MLIR 内置 dialect, 无需额外注册
        register_pllu_dialects(ctx)  # 注册项目自定义 dialect
        module = ir.Module.parse(linalg_ir_text, ctx)
    return module
```

这是文本序列化方案, 性能开销可忽略(IR 文本量远小于权重数据)。

### 模式匹配表

torch-mlir `output_type="linalg-on-tensors"` 产出的 IR 由 linalg/arith/math/tensor ops 组成。
需识别以下 pattern 并重写为 PlluHigh ops:

| linalg pattern | PlluHigh op | 匹配策略 |
|---------------|-------------|---------|
| `linalg.matmul` / `linalg.generic{matmul}` | `pllu_high.gemm(M, K, N, precision)` | 直接 1:1, 从 tensor shape 提取 M/K/N |
| `linalg.generic{mulf(x,x)}` + `reduce_sum` + `math.rsqrt` + `linalg.generic{mulf}` | `pllu_high.rms_norm(hidden_dim, eps)` | DAG pattern: 识别 x^2 = mulf(x,x) 子图 |
| `reduce_max` + `math.exp(x-max)` + `reduce_sum` + `math.reciprocal` + `mulf` | `pllu_high.softmax` | 5-op DAG 匹配 |
| `math.exp(neg(x))` + `addf(1,_)` + `divf(x,_)` + `mulf(x, sigmoid)` | `pllu_high.activation "silu"` | SiLU = x * sigmoid(x) |
| `mulf(x, tanh(...))` GELU pattern | `pllu_high.activation "gelu"` | GELU 近似公式匹配 |
| cos/sin 旋转变换 (interleave + rotate_half) | `pllu_high.rope(head_dim, rope_dim)` | 复合 DAG pattern |
| `linalg.generic{arith.addf}` (逐元素) | `pllu_high.elementwise "add"` | element-wise binary op |
| `linalg.generic{arith.mulf}` (逐元素) | `pllu_high.elementwise "mul"` | element-wise binary op |

### 错误处理

遇到无法匹配的 linalg op 时:
- 收集所有未匹配 op 的名称和位置
- 编译结束后统一报错: `UnmatchedLinalgOps: [op1 at line X, op2 at line Y]`
- 不做静默跳过, 确保开发者知道哪些 pattern 需要补充

### Transformer 层结构识别

除逐 op 匹配外, 还需识别 Transformer 层级结构并插入硬件控制流。
这部分复用现有 pass 的逻辑, 不重新实现:

1. **层边界检测**: 识别重复的 attention + FFN sublayer pattern, 包装为 `pllu_high.layer_loop`
2. **控制流/DMA/all-gather 插入**: 由现有的 lowering pass 负责 (PlluHigh → PlluLow 时已有 DMA、barrier、swap_buffer 生成逻辑)
3. `linalg_to_pllu_high` 只负责 op 级转换, 不插入硬件控制流

### 实现方式

使用 MLIR Python API 遍历 Module 中的 Operations, 构建 use-def DAG, 做 pattern matching + rewrite。
匹配顺序: 先匹配复合 pattern (rms_norm, softmax, silu), 再匹配简单 pattern (matmul, elementwise)。

### Phase 0.5: 简单模型验证

在尝试完整 Transformer 之前, 先用单层 Linear 验证基础流程:

```python
# 最小验证: PyTorch Linear → torch-mlir → linalg.matmul → pllu_high.gemm
model = torch.nn.Linear(64, 64)
linalg_module = export_and_import(model, torch.randn(1, 64), output_type="linalg-on-tensors")
pllu_high_module = linalg_to_pllu_high(bridge_mlir_contexts(linalg_module))
# 验证: Module 包含 pllu_high.gemm op
```

### 验收标准

- Phase 0.5: 单 Linear 模型 linalg → PlluHigh 成功
- 用 torch-mlir 导出 2 层小 Transformer 的 linalg IR
- 转换为 PlluHigh Module
- 转换结果经现有 pipeline 编译为 .pllu, 与 ONNX 模板路径数值等价
- 新增测试覆盖所有 8 类 pattern
- 未匹配 op 有清晰报错

## Phase 2: torch-mlir 前端集成

### 新增文件

```
compiler/python/pllu_compiler/frontend/torch_mlir_importer.py
```

### 接口设计

```python
class TorchMlirImporter:
    def __init__(self, model: nn.Module, sample_input: torch.Tensor):
        self.model = model
        self.sample_input = sample_input

    def import_model(self) -> tuple[ir.Module, CompilerModel]:
        """PyTorch → linalg → PlluHigh Module + 权重元数据

        返回 PlluHigh MLIR Module (不是文本), 由 pipeline 直接消费。
        """
        # 1. torch-mlir: PyTorch → linalg MLIR
        #    使用 decomposition_table 分解 SDPA 为 matmul + softmax
        #    (sdpa_kernel context manager 对 FX tracing 不生效)
        decomp_table = _get_transformer_decompositions()
        linalg_module = export_and_import(
            self.model, self.sample_input,
            output_type="linalg-on-tensors",
            decomposition_table=decomp_table,
        )

        # 2. 跨 context 桥接
        project_module = bridge_mlir_contexts(linalg_module)

        # 3. linalg → PlluHigh (Phase 1 的转换)
        pllu_high_module = linalg_to_pllu_high(project_module)

        # 4. 提取模型配置和权重
        header = self._extract_config()
        weights = self._extract_weights()

        return pllu_high_module, CompilerModel(
            header=header, layers=weights, programs=[]
        )

    def _extract_config(self) -> CompilerHeader:
        """从 nn.Module 结构直接提取, 不依赖权重命名正则"""
        config = self.model.config  # HuggingFace PretrainedConfig
        return CompilerHeader(
            model_name=config.model_type,
            num_layers=config.num_hidden_layers,
            hidden_dim=config.hidden_size,
            num_heads=config.num_attention_heads,
            num_kv_heads=getattr(config, "num_key_value_heads", config.num_attention_heads),
            head_dim=config.hidden_size // config.num_attention_heads,
            ffn_dim=config.intermediate_size,
            vocab_size=config.vocab_size,
            rope_dim=config.hidden_size // config.num_attention_heads,
            max_seq_len=getattr(config, "max_position_embeddings", 2048),
        )

    def _extract_weights(self) -> list[CompilerLayerWeights]:
        """从 state_dict() 直接提取权重, 按层分组"""
        state_dict = self.model.state_dict()
        layers = []
        for layer_idx in range(self.model.config.num_hidden_layers):
            prefix = f"model.layers.{layer_idx}."
            blocks = []
            for name, tensor in state_dict.items():
                if not name.startswith(prefix):
                    continue
                short_name = name[len(prefix):]  # e.g. "self_attn.q_proj.weight"
                data_fp16 = tensor.half().numpy()
                blocks.append(CompilerWeightBlock(
                    name=short_name,
                    shape=data_fp16.shape,
                    scale_type=0,  # per-tensor (FP16 直通无需 scale)
                    scales=np.array([1.0], dtype=np.float16),
                    data=data_fp16.tobytes(),
                ))
            layers.append(CompilerLayerWeights(layer_type=0, blocks=blocks))
        return layers


def _get_transformer_decompositions():
    """SDPA 等高级 op 的分解表, 使 linalg IR 中只出现基础 op"""
    from torch._decomp import get_decompositions
    return get_decompositions([
        torch.ops.aten.scaled_dot_product_attention,
        torch.ops.aten._scaled_dot_product_flash_attention,
        torch.ops.aten._scaled_dot_product_efficient_attention,
    ])
```

### Pipeline Module 入口 (消除文本 round-trip)

现有 pipeline 入口 `compile_high_ir_to_pllu()` 接受文本, 内部解析为 Module。
新增 Module 入口避免无谓的 Module → 文本 → Module 转换:

```python
# compile_pipeline.py 新增

def compile_high_module_to_pllu(
    high_module: ir.Module,
    output_path: Path,
    model_name: str = "compiled",
    quant_type: int = 2,
    prefill_decode_mode: str = "decode",
) -> CompilerModel:
    """从 PlluHigh Module 开始编译 (torch-mlir 路径使用)

    与 compile_high_ir_to_pllu 共享所有后续 pass, 仅入口不同。
    """
    # 直接从 Module 开始, 跳过文本解析步骤
    # 后续 pass 操作 Module 对象 (已有 Module 化 pass 基础设施)
    ...
```

两个入口在第一个 pass 之后合流, 共享完全相同的优化和代码生成流程。

### 重构现有 torch_importer.py

```python
# 之前: torch.onnx.export → OnnxImporter (绕道 ONNX)
# 之后: TorchMlirImporter (直接 torch-mlir)

class TorchImporter:
    @staticmethod
    def import_model(model_or_path) -> tuple[ir.Module, CompilerModel]:
        if isinstance(model_or_path, (str, Path)):
            model = torch.load(model_or_path, weights_only=False)
        else:
            model = model_or_path
        sample = torch.randn(1, model.config.hidden_size)
        return TorchMlirImporter(model, sample).import_model()
```

### 验收标准

- PyTorch nn.Module → torch-mlir → linalg → PlluHigh → PlluLow → .pllu 全链路通过
- 权重从 state_dict() 直接提取, 不经 ONNX
- CLI `pllu-compile --input model.pt` 使用新路径
- `compile_high_module_to_pllu` 与 `compile_high_ir_to_pllu` 产出相同结果

## Phase 3: E2E 真实模型验证

### 新增文件

```
compiler/tests/pytest/test_model_e2e.py          # Step 1: 合成模型
compiler/tests/pytest/test_real_model_e2e.py      # Step 2: 真实模型 (@pytest.mark.slow)
compiler/tests/pytest/reference/transformer_ref.py  # numpy 参考实现
compiler/tests/pytest/reference/__init__.py
```

### Step 1: 合成模型 E2E

| 参数 | 值 | 理由 |
|------|-----|------|
| hidden_dim | 256 | 能整除 64 PLLU (每 PLLU 4 元素) |
| num_heads | 4 | head_dim=64, 常见值 |
| num_kv_heads | 2 | 验证 GQA 2:1 |
| ffn_dim | 512 | ~2x hidden_dim |
| num_layers | 2 | 验证 layer_loop |
| num_pllus | 8 | 最小有意义规模 |
| quant | FP16 | 先验证精度 |
| 权重 | 随机 N(0, 0.02) | 匹配真实初始化分布 |

**测试流程:**

1. 生成合成 PyTorch nn.Module (自定义 TransformerBlock, 不依赖 HuggingFace) + 对应 ONNX 文件
2. **路径 A**: ONNX → OnnxImporter → compile → .pllu
3. **路径 B**: PyTorch → TorchMlirImporter → compile → .pllu
4. 两个 .pllu 分别加载到仿真器 Tile, 执行
5. numpy 参考实现计算同输入的 Transformer 输出
6. 比对: 路径 A vs numpy (cosine > 0.99), 路径 B vs numpy (cosine > 0.99), 路径 A vs 路径 B (cosine > 0.999)

### Step 2: Qwen2.5-0.5B 真实模型

| 参数 | 值 |
|------|-----|
| 模型 | Qwen/Qwen2.5-0.5B |
| hidden_dim | 896 |
| num_heads | 14, num_kv_heads=2 |
| head_dim | 64 |
| ffn_dim | 4864 |
| 层数 | **仅 1 层** (仿真速度) |
| 入口 | HuggingFace PyTorch → torch-mlir 路径 + ONNX 路径 |
| 参考 | HuggingFace 单层 forward 输出 |
| quant | FP16 先, 再测 W4A8 |

**测试流程:**

1. 从 HuggingFace 加载 Qwen2.5-0.5B (PyTorch)
2. **路径 B**: PyTorch → TorchMlirImporter → compile → .pllu
3. **路径 A**: torch.onnx.export → OnnxImporter → compile → .pllu
4. 仿真器执行 (1 层, decode 模式, seq_len=1)
5. 比对 HuggingFace 单层输出, cosine > 0.99

标记 `@pytest.mark.slow`, 日常 CI 不跑。

### numpy 参考实现

```python
# compiler/tests/pytest/reference/transformer_ref.py

def transformer_layer_ref(x, weights, config):
    """单层 Transformer forward, FP16 精度, 纯 numpy"""
    # Attention sublayer
    h = rms_norm_ref(x, weights.attn_norm_gamma, config.eps)
    Q = h @ weights.q_proj.T   # [1, hidden] @ [hidden, hidden]
    K = h @ weights.k_proj.T   # [1, hidden] @ [hidden, kv_dim]
    V = h @ weights.v_proj.T
    Q, K = apply_rope_ref(Q, K, position, config.head_dim)
    scores = Q @ K.T / np.sqrt(config.head_dim)
    attn = softmax_ref(scores) @ V
    x = x + attn @ weights.o_proj.T  # 残差

    # FFN sublayer (SwiGLU)
    h = rms_norm_ref(x, weights.ffn_norm_gamma, config.eps)
    gate = silu_ref(h @ weights.gate_proj.T)
    up = h @ weights.up_proj.T
    x = x + (gate * up) @ weights.down_proj.T  # 残差
    return x
```

### 验证点 (两步共用)

| 检查项 | 阈值 | 说明 |
|--------|------|------|
| 编译成功 | StaticVerify 无错误 | 全 pass 通过 |
| .pllu 加载 | 指令数 > 0 | PlluModelLoader 正常解析 |
| 仿真完成 | cycle < max_cycles | 正常 HALT, 不死循环 |
| 逐层输出 | cosine > 0.99 | attention/FFN 各自比对 |
| 最终输出 | cosine > 0.99 | 完整层 vs 参考 |
| 双路径一致 | cosine > 0.999 | ONNX 路径 vs torch-mlir 路径 (数值等价, IR 文本不要求相同) |
| 权重 DMA | L1 数据正确 | DMA 搬运后 L1 内容验证 |

## Phase 4 (后续): linalg 级优化

功能验证通过后再设计, 方向包括:

- linalg 层算子融合 (matmul+bias+activation 三合一)
- 基于 tensor shape 的智能 tiling 策略
- 利用 affine_map 信息优化 DMA 调度
- torch.compile 前端优化 (常量折叠, 死代码消除)

## 风险与缓解

| 风险 | 概率 | 缓解 |
|------|------|------|
| torch-mlir 3.11 wheel 安装失败 | 低 | 退到 3.10 或 conda |
| Python 3.11 现有测试 regression | 低 | 代码无版本特定语法; 退到 3.10 |
| linalg pattern 匹配复杂度超预期 | 中 | Phase 0.5 先验证简单模型; RoPE 等复合 pattern 可分步实现 |
| MLIR context 间序列化丢失信息 | 低 | linalg/arith/math 是 MLIR 内置 dialect, 文本序列化无损 |
| 仿真器跑 Qwen 1 层太慢 (>1h) | 中 | seq_len=1 decode 模式; 必要时只验证编译正确(不跑仿真) |
| torch-mlir nightly API 不稳定 | 中 | 锁定特定 nightly 日期 (见依赖章节) |
| torch-mlir 对 Qwen 某 op 不支持 | 低 | 自定义 decomposition_table 分解该 op |
| 权重 IR 引用与 CompilerModel 权重不匹配 | 中 | 权重独立从 state_dict 提取, IR 中权重作为常量内联(torch-mlir 默认行为) |

## 文件变更汇总

### 新增

| 文件 | 用途 |
|------|------|
| `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py` | linalg → PlluHigh 模式匹配 (核心) |
| `compiler/python/pllu_compiler/frontend/torch_mlir_importer.py` | torch-mlir 前端集成 |
| `compiler/tests/pytest/test_linalg_to_pllu_high.py` | 模式匹配测试 |
| `compiler/tests/pytest/test_model_e2e.py` | 合成模型 E2E |
| `compiler/tests/pytest/test_real_model_e2e.py` | 真实模型 E2E (@slow) |
| `compiler/tests/pytest/reference/transformer_ref.py` | numpy 参考实现 |
| `compiler/tests/pytest/reference/__init__.py` | package init |

### 修改

| 文件 | 变更 |
|------|------|
| `compiler/python/pllu_compiler/frontend/torch_importer.py` | 从 torch.onnx.export 改为调用 TorchMlirImporter |
| `compiler/python/pllu_compiler/passes/compile_pipeline.py` | 新增 `compile_high_module_to_pllu` Module 入口 |
| `compiler/python/pllu_compiler/cli.py` | 路由更新 (.pt 走 torch-mlir 路径) |
| `compiler/pyproject.toml` | 新增依赖, Python 版本调整 |
| `CLAUDE.md` | 更新 venv 路径 (.venv312 → .venv311), 新增 torch-mlir 说明 |

## 依赖

```toml
# compiler/pyproject.toml 新增
requires-python = ">=3.10,<3.13"

[project.optional-dependencies]
torch-mlir = [
    "torch-mlir @ https://github.com/llvm/torch-mlir-release/releases/download/<pinned-date>/torch_mlir-<version>-cp311-cp311-linux_x86_64.whl",
    "torch>=2.6,<3.0",
    "transformers>=4.40",
]
```

**版本锁定策略**: torch-mlir 使用特定 nightly 日期的 wheel URL, 不使用浮动版本。Phase 0 验证可用后锁定该日期。
