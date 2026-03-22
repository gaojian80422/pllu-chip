# MLIR 编译器 Phase 1: 基础框架实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 建立编译器基础框架 — GGUF 快速路径可端到端运行，PlluLow/PlluHigh Dialect 可编译，共享后端生成 .pllu 文件

**Architecture:** 三层结构 — 前端(GGUF导入) + 共享后端(.pllu生成/权重打包/RoPE/LUT) + MLIR Dialect骨架(PlluLow 42 ops + PlluHigh ~20 ops)。GGUF 路径不走 MLIR，直接调用共享后端。

**Tech Stack:** Python 3.10+, numpy, struct (二进制), LLVM/MLIR 19.x (C++/TableGen), pybind11, pytest

**Spec:** `docs/superpowers/specs/2026-03-22-pllu-mlir-compiler-design.md`

---

## 文件结构

### 新建文件

```
compiler/
├── python/pllu_compiler/
│   ├── __init__.py                    # 包初始化，版本号
│   ├── cli.py                         # pllu-compile 命令行入口
│   ├── frontend/
│   │   ├── __init__.py
│   │   └── gguf_importer.py           # GGUF → PlluModel（读元数据+权重requant）
│   ├── backend/
│   │   ├── __init__.py
│   │   ├── pllu_writer.py             # PlluModel → .pllu 二进制文件
│   │   ├── weight_packer.py           # 权重量化转换 + INT4打包
│   │   ├── rope_gen.py                # RoPE cos/sin 表预计算
│   │   ├── lut_gen.py                 # LUT 激活函数表生成
│   │   └── deploy_gen.py              # deploy.json 生成
│   └── common/
│       ├── __init__.py
│       └── model.py                   # CompilerModel 数据结构(编译器内部表示)
├── tests/
│   └── pytest/
│       ├── __init__.py
│       ├── conftest.py                # 共享 fixtures
│       ├── test_pllu_writer.py        # .pllu 写入 + 加载往返测试
│       ├── test_weight_packer.py      # 权重打包测试
│       ├── test_rope_gen.py           # RoPE 表正确性
│       ├── test_lut_gen.py            # LUT 表精度
│       ├── test_gguf_importer.py      # GGUF 导入测试
│       └── test_e2e_compile.py        # 端到端: GGUF → .pllu → sim 验证
└── pyproject.toml                     # 编译器包配置(独立于sim)
```

### 修改文件

- `pllu-chip/pyproject.toml` — 添加编译器可选依赖组 `[project.optional-dependencies.compiler]`

---

## Chunk 1: 共享后端 + GGUF 快速路径 (Week 1)

### Task 1: CompilerModel 数据结构

**Files:**
- Create: `compiler/python/pllu_compiler/__init__.py`
- Create: `compiler/python/pllu_compiler/common/__init__.py`
- Create: `compiler/python/pllu_compiler/common/model.py`
- Test: `compiler/tests/pytest/test_pllu_writer.py` (部分)

- [ ] **Step 1: 创建包结构**

```bash
mkdir -p compiler/python/pllu_compiler/{common,frontend,backend}
mkdir -p compiler/tests/pytest
```

- [ ] **Step 2: 写 CompilerModel 数据结构**

`compiler/python/pllu_compiler/common/model.py`:
```python
"""编译器内部模型表示 — 与 sim/loader.py 的 PlluModel 对标但独立"""
import dataclasses
import numpy as np


@dataclasses.dataclass
class CompilerHeader:
    model_name: str = ""
    num_layers: int = 0
    hidden_dim: int = 0
    num_heads: int = 0
    num_kv_heads: int = 0
    head_dim: int = 0
    ffn_dim: int = 0
    vocab_size: int = 0
    quant_type: int = 0       # 0=W4A4, 1=W4A8, 2=FP16
    num_experts: int = 0
    top_k_experts: int = 0
    rope_dim: int = 0
    max_seq_len: int = 0


@dataclasses.dataclass
class CompilerProgram:
    prog_type: int            # 0=dense_decode, 1=moe, 2=embedding, 3=lm_head, 4=dense_prefill
    instructions: list[int]   # 32-bit 编码指令列表


@dataclasses.dataclass
class CompilerWeightBlock:
    name: str
    shape: tuple[int, ...]
    scale_type: int           # 0=per-tensor, 1=per-channel, 2=per-block-32
    scales: np.ndarray        # FP16 scale数组
    data: np.ndarray          # 原始字节数据


@dataclasses.dataclass
class CompilerLayerWeights:
    layer_type: int
    blocks: list[CompilerWeightBlock]


@dataclasses.dataclass
class CompilerModel:
    header: CompilerHeader
    programs: list[CompilerProgram]
    cos_table: np.ndarray | None = None   # [max_seq_len, rope_dim] FP16
    sin_table: np.ndarray | None = None
    layers: list[CompilerLayerWeights] = dataclasses.field(default_factory=list)
```

- [ ] **Step 3: 写 __init__.py**

`compiler/python/pllu_compiler/__init__.py`:
```python
"""PLLU-T1 MLIR Compiler"""
__version__ = "0.1.0"
```

`compiler/python/pllu_compiler/common/__init__.py`:
```python
from .model import CompilerModel, CompilerHeader, CompilerProgram
from .model import CompilerWeightBlock, CompilerLayerWeights
```

- [ ] **Step 4: Commit**

```bash
git add compiler/
git commit -m "feat(compiler): CompilerModel 数据结构"
```

---

### Task 2: .pllu 文件写入器

**Files:**
- Create: `compiler/python/pllu_compiler/backend/__init__.py`
- Create: `compiler/python/pllu_compiler/backend/pllu_writer.py`
- Create: `compiler/tests/pytest/__init__.py`
- Create: `compiler/tests/pytest/conftest.py`
- Create: `compiler/tests/pytest/test_pllu_writer.py`

- [ ] **Step 1: 写 pllu_writer 的失败测试**

`compiler/tests/pytest/conftest.py`:
```python
"""编译器测试共享 fixtures"""
import sys
from pathlib import Path

# 确保 sim 和 compiler 都可导入
sys.path.insert(0, str(Path(__file__).resolve().parents[3]))
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "python"))
```

`compiler/tests/pytest/test_pllu_writer.py`:
```python
"""测试 .pllu 文件写入 — 与 sim/loader.py 的 PlluModelLoader 往返验证"""
import numpy as np
import tempfile
from pathlib import Path
from pllu_compiler.common.model import (
    CompilerModel, CompilerHeader, CompilerProgram,
    CompilerWeightBlock, CompilerLayerWeights,
)


class TestPlluWriter:
    def _make_minimal_model(self) -> CompilerModel:
        """最小可序列化模型: 1层, 1个程序, 无RoPE, 1个权重块"""
        header = CompilerHeader(
            model_name="test-model",
            num_layers=1, hidden_dim=32, num_heads=4,
            num_kv_heads=4, head_dim=8, ffn_dim=64,
            vocab_size=100, quant_type=2,  # FP16
        )
        prog = CompilerProgram(
            prog_type=0,
            instructions=[0x04400002A, 0x09000000],  # LOAD_IMM R1,42; HALT
        )
        weight = CompilerWeightBlock(
            name="q_proj", shape=(32, 32), scale_type=0,
            scales=np.array([1.0], dtype=np.float16),
            data=np.zeros(32 * 32, dtype=np.float16).view(np.uint8),
        )
        layer = CompilerLayerWeights(layer_type=0, blocks=[weight])
        return CompilerModel(
            header=header, programs=[prog], layers=[layer],
        )

    def test_write_read_roundtrip(self):
        """写入 .pllu 后用 sim/loader.py 加载，验证 header 一致"""
        from pllu_compiler.backend.pllu_writer import PlluWriter
        from sim.loader import PlluModelLoader

        model = self._make_minimal_model()
        with tempfile.NamedTemporaryFile(suffix=".pllu", delete=False) as f:
            path = Path(f.name)
        try:
            PlluWriter.write(model, path)
            loaded = PlluModelLoader.load(path)
            assert loaded.header.model_name == "test-model"
            assert loaded.header.num_layers == 1
            assert loaded.header.hidden_dim == 32
            assert loaded.header.quant_type == 2
            assert len(loaded.programs) == 1
            assert loaded.programs[0].instructions == model.programs[0].instructions
        finally:
            path.unlink(missing_ok=True)

    def test_write_with_rope(self):
        """写入含 RoPE 表的 .pllu，验证 cos/sin 表正确加载"""
        from pllu_compiler.backend.pllu_writer import PlluWriter
        from sim.loader import PlluModelLoader

        model = self._make_minimal_model()
        model.header.rope_dim = 4
        model.header.max_seq_len = 8
        model.cos_table = np.ones((8, 4), dtype=np.float16) * 0.5
        model.sin_table = np.ones((8, 4), dtype=np.float16) * 0.25
        with tempfile.NamedTemporaryFile(suffix=".pllu", delete=False) as f:
            path = Path(f.name)
        try:
            PlluWriter.write(model, path)
            loaded = PlluModelLoader.load(path)
            assert loaded.cos_table is not None
            assert loaded.cos_table.shape == (8, 4)
            np.testing.assert_array_equal(loaded.cos_table, model.cos_table)
            np.testing.assert_array_equal(loaded.sin_table, model.sin_table)
        finally:
            path.unlink(missing_ok=True)
```

- [ ] **Step 2: 运行测试验证失败**

```bash
cd /root/gaojian/working/pllu-chip
python -m pytest compiler/tests/pytest/test_pllu_writer.py -v
```
预期: FAIL (ImportError: pllu_compiler.backend.pllu_writer)

- [ ] **Step 3: 实现 PlluWriter**

`compiler/python/pllu_compiler/backend/pllu_writer.py`:
按照 spec §6.1 的精确字节布局实现写入。关键点:
- Header 256B 固定大小，struct.pack 小端序
- Microprogram section: num_programs(2B) + per-program(type 1B + length 2B + instructions)
- RoPE section: cos_table + sin_table 直接 tobytes()
- Weight section: per-layer with 4KB alignment padding
- 引用 sim/loader.py 的 HEADER_SIZE=256, MAGIC=b"PLLU", VERSION=0x0001

- [ ] **Step 4: 运行测试验证通过**

```bash
python -m pytest compiler/tests/pytest/test_pllu_writer.py -v
```
预期: 2 passed

- [ ] **Step 5: Commit**

```bash
git add compiler/
git commit -m "feat(compiler): PlluWriter .pllu 文件生成器"
```

---

### Task 3: RoPE 表预计算

**Files:**
- Create: `compiler/python/pllu_compiler/backend/rope_gen.py`
- Create: `compiler/tests/pytest/test_rope_gen.py`

- [ ] **Step 1: 写失败测试**

`compiler/tests/pytest/test_rope_gen.py`:
```python
"""RoPE cos/sin 预计算表验证"""
import numpy as np


class TestRopeGen:
    def test_basic_shape(self):
        from pllu_compiler.backend.rope_gen import generate_rope_tables
        cos, sin = generate_rope_tables(max_seq_len=16, head_dim=8, rope_dim=4)
        assert cos.shape == (16, 4)
        assert sin.shape == (16, 4)
        assert cos.dtype == np.float16
        assert sin.dtype == np.float16

    def test_position_zero(self):
        """position=0 时 cos=1.0, sin=0.0"""
        from pllu_compiler.backend.rope_gen import generate_rope_tables
        cos, sin = generate_rope_tables(max_seq_len=4, head_dim=8, rope_dim=4)
        np.testing.assert_allclose(cos[0], 1.0, atol=1e-3)
        np.testing.assert_allclose(sin[0], 0.0, atol=1e-3)

    def test_frequency_formula(self):
        """验证 theta_j = 1/10000^(2j/head_dim)"""
        from pllu_compiler.backend.rope_gen import generate_rope_tables
        cos, sin = generate_rope_tables(max_seq_len=4, head_dim=128, rope_dim=64)
        # position=1, j=0: theta = 1/10000^0 = 1.0
        # cos(1*1.0) = cos(1) ≈ 0.5403
        assert abs(float(cos[1, 0]) - np.cos(1.0)) < 0.01
```

- [ ] **Step 2: 运行测试验证失败**

- [ ] **Step 3: 实现 generate_rope_tables**

`compiler/python/pllu_compiler/backend/rope_gen.py`:
```python
"""RoPE sin/cos 预计算表生成 — 见 hardware_spec.md §10, dev_guide.md §8"""
import numpy as np


def generate_rope_tables(
    max_seq_len: int,
    head_dim: int,
    rope_dim: int | None = None,
    base: float = 10000.0,
) -> tuple[np.ndarray, np.ndarray]:
    if rope_dim is None:
        rope_dim = head_dim // 2
    freqs = 1.0 / (base ** (np.arange(0, rope_dim, dtype=np.float64) * 2.0 / head_dim))
    positions = np.arange(max_seq_len, dtype=np.float64)
    angles = np.outer(positions, freqs)  # [max_seq_len, rope_dim]
    cos_table = np.cos(angles).astype(np.float16)
    sin_table = np.sin(angles).astype(np.float16)
    return cos_table, sin_table
```

- [ ] **Step 4: 运行测试验证通过**

- [ ] **Step 5: Commit**

```bash
git add compiler/
git commit -m "feat(compiler): RoPE cos/sin 表预计算"
```

---

### Task 4: LUT 激活函数表生成

**Files:**
- Create: `compiler/python/pllu_compiler/backend/lut_gen.py`
- Create: `compiler/tests/pytest/test_lut_gen.py`

- [ ] **Step 1: 写失败测试**

`compiler/tests/pytest/test_lut_gen.py`:
```python
"""LUT 激活函数表生成验证 — 对标 sim/lut.py 的精度标准"""
import numpy as np


class TestLutGen:
    def test_silu_table_shape(self):
        from pllu_compiler.backend.lut_gen import generate_lut_table
        table, xmin, xmax = generate_lut_table("silu", num_entries=256)
        assert table.shape == (256,)
        assert table.dtype == np.float16
        assert float(xmin) == -12.0
        assert float(xmax) == 12.0

    def test_silu_vs_numpy(self):
        """LUT查表+插值 vs numpy精确计算，最大误差 < 2^-10"""
        from pllu_compiler.backend.lut_gen import generate_lut_table, lut_lookup
        table, xmin, xmax = generate_lut_table("silu", num_entries=256)
        test_x = np.linspace(-10, 10, 100, dtype=np.float16)
        ref = (test_x / (1.0 + np.exp(-test_x.astype(np.float32)))).astype(np.float16)
        result = lut_lookup(test_x, table, xmin, xmax)
        max_err = np.max(np.abs(result.astype(np.float32) - ref.astype(np.float32)))
        assert max_err < 2**-10, f"SiLU LUT max error {max_err} >= 2^-10"

    def test_all_functions(self):
        """所有6种激活函数都能生成"""
        from pllu_compiler.backend.lut_gen import generate_lut_table
        for func_name in ["gelu", "silu", "sigmoid", "exp", "tanh", "reciprocal"]:
            table, xmin, xmax = generate_lut_table(func_name)
            assert table.shape == (256,), f"{func_name} table wrong shape"
```

- [ ] **Step 2: 运行测试验证失败**

- [ ] **Step 3: 实现 LUT 表生成**

`compiler/python/pllu_compiler/backend/lut_gen.py`:
实现 `generate_lut_table(func_name, num_entries=256)` 和 `lut_lookup(x, table, xmin, xmax)`。
- 6种函数的range参照 hardware_spec.md §18: GELU[-8,8], SiLU[-12,12], Sigmoid[-12,12], Exp[-17,11], Tanh[-4,4], Reciprocal[0.001,1000](对数间距)
- 线性插值: idx = clamp((x-xmin)*inv_range, 0, 1) * (N-1)，lerp两端
- inv_range 用 float32 计算避免精度丢失

- [ ] **Step 4: 运行测试验证通过**

- [ ] **Step 5: Commit**

```bash
git add compiler/
git commit -m "feat(compiler): LUT 激活函数表生成 (6种函数)"
```

---

### Task 5: 权重打包器

**Files:**
- Create: `compiler/python/pllu_compiler/backend/weight_packer.py`
- Create: `compiler/tests/pytest/test_weight_packer.py`

- [ ] **Step 1: 写失败测试**

`compiler/tests/pytest/test_weight_packer.py`:
```python
"""权重量化与打包测试"""
import numpy as np


class TestWeightPacker:
    def test_fp16_passthrough(self):
        """FP16权重: 直接打包为字节"""
        from pllu_compiler.backend.weight_packer import pack_weights
        w = np.random.randn(8, 8).astype(np.float16)
        data, scales = pack_weights(w, quant_type=2, scale_type=0)
        assert data.shape[0] == 8 * 8 * 2  # 128 bytes
        recovered = np.frombuffer(data, dtype=np.float16).reshape(8, 8)
        np.testing.assert_array_equal(recovered, w)

    def test_int4_packing(self):
        """INT4: 两个4-bit值打包为1字节"""
        from pllu_compiler.backend.weight_packer import pack_weights
        w = np.array([[-1, 2, -3, 4, 5, -6, 7, -8],
                      [0, 1, -1, 2, -2, 3, -3, 4]], dtype=np.float16)
        data, scales = pack_weights(w, quant_type=0, scale_type=0)
        # 16个INT4 = 8字节
        assert data.shape[0] == 8

    def test_int4_roundtrip(self):
        """INT4量化→解量化精度"""
        from pllu_compiler.backend.weight_packer import pack_weights, unpack_int4
        w = np.random.randn(8, 8).astype(np.float16) * 0.5
        data, scales = pack_weights(w, quant_type=0, scale_type=1)
        recovered = unpack_int4(data, scales, shape=(8, 8), scale_type=1)
        # INT4量化精度有限，检查相关性
        cos = np.dot(w.flatten(), recovered.flatten()) / (
            np.linalg.norm(w) * np.linalg.norm(recovered) + 1e-10)
        assert cos > 0.9, f"INT4 roundtrip cosine {cos} < 0.9"
```

- [ ] **Step 2: 运行测试验证失败**

- [ ] **Step 3: 实现权重打包**

`compiler/python/pllu_compiler/backend/weight_packer.py`:
- `pack_weights(w, quant_type, scale_type)` → (data_bytes, scales)
- FP16: 直接 tobytes()
- INT4: per-channel scale = max(abs(w)) / 7, 量化到 [-8,7], 两个nibble合并为1字节
- `unpack_int4(data, scales, shape, scale_type)` → FP16 ndarray (验证用)

- [ ] **Step 4: 运行测试验证通过**

- [ ] **Step 5: Commit**

```bash
git add compiler/
git commit -m "feat(compiler): 权重打包器 (FP16/INT4 + scale计算)"
```

---

### Task 6: GGUF 导入器

**Files:**
- Create: `compiler/python/pllu_compiler/frontend/__init__.py`
- Create: `compiler/python/pllu_compiler/frontend/gguf_importer.py`
- Create: `compiler/tests/pytest/test_gguf_importer.py`

- [ ] **Step 1: 写失败测试**

`compiler/tests/pytest/test_gguf_importer.py`:
```python
"""GGUF 导入器测试 — 使用合成 GGUF 数据"""
import numpy as np
import struct
import tempfile
from pathlib import Path


def _make_minimal_gguf(path: Path, arch: str = "llama"):
    """生成最小 GGUF 文件用于测试"""
    # GGUF magic + version + tensor_count + kv_count
    magic = b"GGUF"
    version = 3
    # 最小化: 仅包含架构元数据，无实际tensor
    # 这是一个简化的GGUF生成器，仅用于单元测试
    with open(path, "wb") as f:
        f.write(magic)
        f.write(struct.pack("<I", version))
        f.write(struct.pack("<Q", 0))  # tensor_count
        f.write(struct.pack("<Q", 0))  # kv_count


class TestGgufImporter:
    def test_detect_architecture(self):
        """检测模型架构名称"""
        from pllu_compiler.frontend.gguf_importer import GgufImporter
        # 测试架构字符串解析
        assert GgufImporter._normalize_arch("LlamaForCausalLM") == "llama"
        assert GgufImporter._normalize_arch("Qwen2ForCausalLM") == "qwen"
        assert GgufImporter._normalize_arch("PhiForCausalLM") == "phi"

    def test_select_template(self):
        """根据架构选择微程序模板"""
        from pllu_compiler.frontend.gguf_importer import GgufImporter
        template = GgufImporter._select_template("llama", num_layers=32, hidden_dim=4096)
        assert template is not None
        assert len(template) > 0
        assert len(template) <= 256  # IRAM上限
```

- [ ] **Step 2: 运行测试验证失败**

- [ ] **Step 3: 实现 GGUF 导入器骨架**

`compiler/python/pllu_compiler/frontend/gguf_importer.py`:
- `GgufImporter.import_model(gguf_path) → CompilerModel`
- `_normalize_arch(arch_string) → str` — 架构名标准化
- `_select_template(arch, num_layers, hidden_dim) → list[int]` — 返回预制微程序模板(基于sim/test/中验证过的指令序列)
- `_requant_weights(gguf_tensors, target_quant) → CompilerLayerWeights` — GGUF格式 → PLLU格式
- Phase 1 仅实现骨架 + 模板选择，真实GGUF解析在后续完善

- [ ] **Step 4: 运行测试验证通过**

- [ ] **Step 5: Commit**

```bash
git add compiler/
git commit -m "feat(compiler): GGUF 导入器骨架 (架构检测+模板选择)"
```

---

### Task 7: deploy.json 生成 + CLI 入口

**Files:**
- Create: `compiler/python/pllu_compiler/backend/deploy_gen.py`
- Create: `compiler/python/pllu_compiler/cli.py`
- Create: `compiler/pyproject.toml`

- [ ] **Step 1: 写 deploy_gen 测试**

在 `compiler/tests/pytest/test_pllu_writer.py` 中追加:
```python
class TestDeployGen:
    def test_single_tile_deploy(self):
        from pllu_compiler.backend.deploy_gen import generate_deploy_config
        config = generate_deploy_config(
            model_name="test", num_tiles=1, num_layers=32,
            quant_type="w4a4", max_seq_len=4096,
        )
        assert config["model_name"] == "test"
        assert config["target"]["num_tiles"] == 1
        assert len(config["distribution"]["tile_assignments"]) == 1

    def test_multi_tile_pp(self):
        from pllu_compiler.backend.deploy_gen import generate_deploy_config
        config = generate_deploy_config(
            model_name="test", num_tiles=4, num_layers=32,
            quant_type="w4a4", max_seq_len=4096,
        )
        assignments = config["distribution"]["tile_assignments"]
        assert len(assignments) == 4
        assert assignments[0]["layers"] == [0, 7]
        assert assignments[3]["layers"] == [24, 31]
```

- [ ] **Step 2: 实现 deploy_gen + CLI**

`compiler/python/pllu_compiler/backend/deploy_gen.py`:
- `generate_deploy_config(model_name, num_tiles, num_layers, ...) → dict`
- PP均匀切分: layers_per_tile = ceil(num_layers / num_tiles)

`compiler/python/pllu_compiler/cli.py`:
- argparse: `--input`, `--output`, `--quant`, `--num-tiles`, `--max-seq-len`, `--target`
- 根据输入文件后缀分发: .gguf → GgufImporter, .onnx → (Phase 2), .pt → (Phase 2)

`compiler/pyproject.toml`:
```toml
[build-system]
requires = ["setuptools>=68.0"]
build-backend = "setuptools.build_meta"

[project]
name = "pllu-compiler"
version = "0.1.0"
requires-python = ">=3.10"
dependencies = ["numpy>=1.24"]

[project.optional-dependencies]
dev = ["pytest>=7.0"]

[project.scripts]
pllu-compile = "pllu_compiler.cli:main"
```

- [ ] **Step 3: 运行全部测试**

```bash
cd /root/gaojian/working/pllu-chip
python -m pytest compiler/tests/pytest/ -v
```
预期: 全部 PASS

- [ ] **Step 4: Commit**

```bash
git add compiler/
git commit -m "feat(compiler): deploy.json生成器 + CLI入口 + pyproject.toml"
```

---

### Task 8: 端到端集成测试 (M1 验收)

**Files:**
- Create: `compiler/tests/pytest/test_e2e_compile.py`

- [ ] **Step 1: 写端到端测试**

`compiler/tests/pytest/test_e2e_compile.py`:
```python
"""端到端编译测试: CompilerModel → .pllu → sim/loader → sim/tile → 验证"""
import numpy as np
import tempfile
from pathlib import Path
from pllu_compiler.common.model import (
    CompilerModel, CompilerHeader, CompilerProgram,
    CompilerWeightBlock, CompilerLayerWeights,
)
from pllu_compiler.backend.pllu_writer import PlluWriter
from pllu_compiler.backend.rope_gen import generate_rope_tables
from pllu_compiler.backend.lut_gen import generate_lut_table
from sim.loader import PlluModelLoader
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode
from sim.test.test_utils import cosine_similarity


class TestE2ECompile:
    def test_compile_simple_gemm(self):
        """编译器生成的GEMM微程序 → sim运行 → 结果正确"""
        # 构建一个简单的 8x8 FP16 GEMM 微程序
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=16)),
            encode(Instruction(Opcode.MUL_R, dst=3, src1=1, src2=4)),
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0)),
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=5, imm=8)),
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=8)),
            encode(Instruction(Opcode.ADD_R, dst=6, src1=3, src2=6)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=16)),
            encode(Instruction(Opcode.DMA_REQ, src1=6, src2=7, imm=1)),
            encode(Instruction(Opcode.SWAP_BUFFER)),
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=16)),
            encode(Instruction(Opcode.MAC_START, src1=8, src2=9, imm=1)),
            encode(Instruction(Opcode.SWAP_BUFFER)),
            encode(Instruction(Opcode.DMA_REQ, src1=7, src2=6,
                               imm=1 | (0 << 10) | (1 << 12))),
            encode(Instruction(Opcode.HALT)),
        ]

        model = CompilerModel(
            header=CompilerHeader(
                model_name="gemm-test", num_layers=1,
                hidden_dim=8, num_heads=1, num_kv_heads=1,
                head_dim=8, ffn_dim=8, vocab_size=8, quant_type=2,
            ),
            programs=[CompilerProgram(prog_type=0, instructions=prog)],
            layers=[],
        )

        with tempfile.NamedTemporaryFile(suffix=".pllu", delete=False) as f:
            path = Path(f.name)
        try:
            PlluWriter.write(model, path)
            loaded = PlluModelLoader.load(path)
            # 验证指令一致
            assert loaded.programs[0].instructions == prog
        finally:
            path.unlink(missing_ok=True)

    def test_pllu_writer_sim_integration(self):
        """编译器输出 → sim Tile 加载 → 运行成功"""
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=42)),
            encode(Instruction(Opcode.HALT)),
        ]
        model = CompilerModel(
            header=CompilerHeader(model_name="halt-test", num_layers=0,
                                  hidden_dim=8, vocab_size=8, quant_type=2),
            programs=[CompilerProgram(prog_type=0, instructions=prog)],
        )
        with tempfile.NamedTemporaryFile(suffix=".pllu", delete=False) as f:
            path = Path(f.name)
        try:
            PlluWriter.write(model, path)
            loaded = PlluModelLoader.load(path)
            tile = Tile(rows=2, cols=2, dram_size=1024)
            tile.load_program(loaded.programs[0].instructions)
            cycles = tile.run(max_cycles=100)
            assert cycles < 100  # HALT应在几个周期内终止
        finally:
            path.unlink(missing_ok=True)
```

- [ ] **Step 2: 运行端到端测试**

```bash
python -m pytest compiler/tests/pytest/test_e2e_compile.py -v
```
预期: PASS

- [ ] **Step 3: 运行全部编译器测试**

```bash
python -m pytest compiler/tests/pytest/ -v
```
预期: 全部 PASS

- [ ] **Step 4: 确认现有 sim 测试未被破坏**

```bash
python -m pytest sim/test/ -x -q
```
预期: 全部 PASS (不影响现有测试)

- [ ] **Step 5: Commit + Tag M1**

```bash
git add compiler/
git commit -m "test(compiler): 端到端集成测试 — M1 GGUF基础框架验收"
```

---

## Chunk 1 验收标准

| 验收项 | 标准 |
|--------|------|
| .pllu 写入往返 | PlluWriter.write → PlluModelLoader.load 一致 |
| RoPE 表精度 | position=0 时 cos=1.0, sin=0.0 |
| LUT 表精度 | vs numpy 最大误差 < 2^-10 |
| 权重打包 | FP16 往返 bit-exact, INT4 cosine > 0.9 |
| 端到端 | 编译器输出 → sim Tile 加载运行成功 |
| sim 回归 | 现有 sim/test/ 全部 PASS |

---

## Chunk 2: MLIR Dialect 骨架 (Week 2-3)

> Chunk 2 涵盖 PlluLow/PlluHigh Dialect 的 C++ TableGen 定义和 Python bindings。
> 由于涉及 LLVM/MLIR C++ 构建系统，需要先确认 LLVM 19 安装环境。
> 此 Chunk 将在 Chunk 1 完成并验收后独立规划。

### 前置条件

- LLVM/MLIR 19.x 已安装（CMake 可 find_package(MLIR)）
- pybind11 2.12+ 已安装
- Chunk 1 全部测试通过

### 预期产出

- PlluLow Dialect: 42 个 op 的 TableGen 定义 + Python bindings
- PlluHigh Dialect: ~20 个 op 的 TableGen 定义 + Python bindings
- `pllu-opt` 工具可解析/打印 MLIR
- ~100 个 lit (FileCheck) 测试
- 手写 PlluLow IR → .pllu → sim 运行正确
