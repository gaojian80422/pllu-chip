# Step 98 / FFN-TEMPLATE-1 修复

日期: 2026-04-18
相关: Step 97 副产品发现 (P2); RT-FFN-2/3/4 诊断

## TL;DR

`compiler/python/pllu_compiler/frontend/onnx_importer.py` 的 `generate_pllu_high_ir` 对所有输入 ONNX 模型**无条件生成 SwiGLU FFN 模板** (SiLU + gate*up + down)。对 GPT-NeoX / Pythia / GPT-2 这类 GELU + fc1/fc2 架构, 生成的 IR 语义完全错误 (多 1 个 gemm、多 1 次 elementwise mul、激活函数错成 SiLU)。

本 Step 加架构检测 `detect_ffn_type()`, 生成两种正确模板, 无需新增 PlluHigh Op (只用现有 `ActivationOp("gelu")`)。编译器回归 1085 passed。

**对 Step 93 max_diff=7.29 的影响**: 事实上为零 — pythia-70m 现在走 `scripts/compile_model.py` (torch → torch_mlir → linalg_to_pllu_high) 路径, 后者**已正确**区分 gpt_neox 并 emit `activation_gelu`。只有 .onnx 直接导入 (`pllu-compile model.onnx`) 走 onnx_importer, 这条路径过去一直错误。本修复是为后续 ONNX 直通场景打基础, 不是 max_diff=7.29 的根因。

## 架构差异表

| 架构 | 权重命名 | FFN 投影数 | 激活 | mul? | 典型模型 |
|------|---------|----------|------|------|---------|
| **SwiGLU** | `mlp.gate_proj` + `mlp.up_proj` + `mlp.down_proj` | 3 | SiLU | 是 (gate * up) | LLaMA, Qwen, Mistral, TinyLlama |
| **GELU (通用)** | `mlp.fc1` + `mlp.fc2` | 2 | GELU | 否 | GPT-2, Phi |
| **GELU (GPT-NeoX)** | `mlp.dense_h_to_4h` + `mlp.dense_4h_to_h` | 2 | GELU | 否 | GPT-NeoX, Pythia |

数学形式:

```
SwiGLU:  y = down_proj( SiLU(gate_proj(x)) * up_proj(x) )
GELU:    y = fc2( GELU(fc1(x)) )
```

## 检测机制

按 initializer 命名模式匹配, 优先级:

1. 任何层找到 `gate_proj` 或 `up_proj` 正则 → `"swiglu"`
2. 任何层找到 `fc1/fc2` 或 `dense_h_to_4h/dense_4h_to_h` 正则 → `"gelu"`
3. 都未见 → `"swiglu"` (兜底, 保留旧行为, 向后兼容合成测试)

代码改动:

- `_FFN_FC1_RE` / `_FFN_FC2_RE` 正则扩展同时匹配 `fc1|dense_h_to_4h` 和 `fc2|dense_4h_to_h`
- 新增 `OnnxImporter.detect_ffn_type() -> str` 方法
- `generate_pllu_high_ir(header, ffn_type=None)` 新增可选参数; `None` 时自动 `detect_ffn_type()`

## IR 模板对比

### SwiGLU (不变, 回归保护)

```
pllu_high.rms_norm {hidden_dim}, ...
pllu_high.gemm ..., {ffn_dim}    // gate 投影
pllu_high.gemm ..., {ffn_dim}    // up 投影
pllu_high.activation "silu"
pllu_high.elementwise "mul"      // gate * up
pllu_high.gemm ..., {hidden_dim} // down 投影
pllu_high.elementwise "add"      // 残差
```

### GELU (新增)

```
pllu_high.rms_norm {hidden_dim}, ...
pllu_high.gemm ..., {ffn_dim}    // fc1 投影 (h → 4h)
pllu_high.activation "gelu"
pllu_high.gemm ..., {hidden_dim} // fc2 投影 (4h → h)
pllu_high.elementwise "add"      // 残差
```

## 编译器架构约束审查

CLAUDE.md 编译器架构约束第 4 条 — 新增 Op 前必须回答:

1. **(a) 能否用现有 Op + 数据搬运 Op 组合表达?**
   能。GELU 使用现有 `ActivationOp(func_name="gelu")` + 下游 LUT 查表 (`_lower_activation` 已支持 "gelu" 分支, `lut_gen.py` 已注册 `gelu` 激活表 xmin=-8, xmax=8)。
2. **(b) 名字放到其他算法中是否仍然合理?**
   无新 Op; 复用 `ActivationOp` 通用激活抽象, 跨算法通用。
3. **(c) 是否把硬件决策放进 Op 定义?**
   无, 纯数学模板选择在 frontend, 与 lowering 决策解耦。

**结论: 零新 Op, 零 RTL 改动, 零下游 pass 改动**。

## TDD 证据

新增 `compiler/tests/pytest/test_ffn_template_detection.py` (11 tests, 3 类):

- `TestFfnTypeDetection` (3): swiglu / gelu_fc / gpt_neox 命名三路
- `TestIRTemplate` (6): 正反向断言 silu/gelu 激活、mul 存在与否、注释关键字
- `TestIRCompilability` (2): 两种模板 IR 均能通过 `compile_high_ir_to_pllu` 编译到 .pllu

### RED → GREEN

- 修前: 11 → **7 failed**, 4 passed (SwiGLU 旧行为恰好匹配)
- 修后: 11 → **11 passed**

### 回归

- `compiler/tests/pytest/test_onnx_importer.py`: 27/27 PASS (原有测试不破)
- 全编译器 (除 E2E slow): **1085 passed**, 0 failed, 5 warnings

## Python sim 侧同步

**无需改动**。原因:

- Python sim 只执行编译器输出的 `.pllu` 微程序, 不独立生成 FFN 模板
- `grep OnnxImporter / generate_pllu_high_ir sim/` 无结果
- 修改只影响 ONNX 直接导入的 IR 生成, 下游 lowering 和 sim 透明

## 端到端影响评估

### Step 93 max_diff=7.29 是否由本 bug 放大?

**答: 几乎无关**。详细分析:

| 输入路径 | 前端 | 是否正确区分 FFN? | 实测 |
|----------|------|-----------------|-----|
| `.onnx` 直通 (cli) | `OnnxImporter` | ❌ 修前错, ✅ 修后对 | 未在 pythia fullsim 使用 |
| `.safetensors` / HF checkpoint | `compile_model.py` → `linalg_to_pllu_high` | ✅ 已区分 (`parallel_gpt_neox` + `activation_gelu` @ line 1519-1603) | Step 93/95 pythia-70m fullsim 走此路 |

Step 93 fullsim 通过 `prepare_rtl_fixture.py` + `compile_model.py` 产生 iram.bin, pythia-70m 的 FFN 已正确 emit `activation_gelu`。所以 max_diff=7.29 的根因仍在 RT-FFN-2/3/4 (attention 段盲区 / RMSNorm2 SUM 放大 / SiLU*up 饱和 - 后者其实叫错了, 是 GELU 不是 SiLU, 但 pythia iram 里应该已经是 gelu LUT 指令序列)。

**本修复的实际价值**: 让未来 "直接喂 pythia.onnx 到 pllu-compile" 或 "TinyLlama/Qwen 走 ONNX 路径" 的场景得到正确 IR, 避免同一项目两个入口行为分裂。

## 文件修改摘要

- `compiler/python/pllu_compiler/frontend/onnx_importer.py`:
  - 正则 `_FFN_FC1_RE` / `_FFN_FC2_RE` 扩展 `dense_h_to_4h` / `dense_4h_to_h`
  - 新增 `detect_ffn_type()` 方法 (~30 行)
  - `generate_pllu_high_ir` 签名加 `ffn_type=None` 参数, FFN 子图按 swiglu/gelu 分支生成 (~40 行)
- `compiler/tests/pytest/test_ffn_template_detection.py` (新, 290 行): 3 个合成 ONNX fixture + 11 个单测

## 风险与后续

- **风险**: 若用户 ONNX 权重命名不标准 (既非 HF LLaMA 也非 HF GPT-NeoX), 走兜底 `swiglu` 分支可能仍错。未来可扩展更多命名模式或加显式 ffn_type 命令行参数。
- **后续**: 若 Step 99+ 在 RT-FFN-5 PlluUnit 复现发现 GELU LUT 路径本身有 H3 writeback 竞争, 与本 Step 无关, 是 RTL 侧 bug。
- 本 Step **不入库**, 符合任务约束。
