# Lowering Pipeline 重构实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将编译器 lowering 从单体文本级实现重构为 5 pass MLIR pipeline，生成匹配真实硬件约束的代码（K/M分块、L1分配、DMA流水）。

**Architecture:** 5 个独立 MLIR pass（TileAnalysis → TileExpansion → L1Allocation → DmaInsertion → OpLowering），通过 MLIR attributes 传递分析结果。复用现有 PlluLow dialect（42 ops），扩展 PlluHigh dialect 新增 8 个 ops（含 TileLoopEndOp 配对标记）。新旧路径共存，通过 `use_new_lowering` 参数切换。

**Review 发现的关键架构决策（已整合到计划中）:**
1. **循环作用域**: PlluHigh 使用 `TileLoopOp`/`TileLoopEndOp` 配对标记（而非 MLIR region），OpLowering 匹配配对生成 `loop_start`/`loop_end`
2. **Module 结构**: 所有 pass 使用 `_walk_ops(module)` 辅助函数处理 `func.FuncOp` 包装
3. **K 维使用硬件循环**: K 维分块生成 prologue(冷启动) + hw_loop(中间块) + epilogue(末块) 结构，避免 IRAM 溢出
4. **现有 ops 移植**: OpLowering 的 `_LOWERING_MAP` 需从旧 `lowering.py` 的 `_lower_single_op()` 移植所有 25 种 op 映射规则
5. **AttentionOp/FfnOp 分解**: TileExpansion 先将复合 ops 分解为多个 GemmOp 子问题再分块

**Tech Stack:** Python 3.11, mlir-python-bindings, pytest, numpy

**Spec:** `docs/superpowers/specs/2026-03-24-lowering-pipeline-redesign-design.md`

**测试环境:**
```bash
unset PYTHONPATH
source compiler/.venv311/bin/activate
python -m pytest compiler/tests/pytest/ -v
```

---

## 文件结构总览

### 新建文件

| 文件 | 职责 |
|------|------|
| `compiler/python/pllu_compiler/core/__init__.py` | core 包初始化 |
| `compiler/python/pllu_compiler/core/l1_layout.py` | L1 地址空间模型 |
| `compiler/python/pllu_compiler/core/data_transfer.py` | DataTransfer 抽象接口 |
| `compiler/python/pllu_compiler/passes/tile_analysis.py` | Pass 1: 分块分析 |
| `compiler/python/pllu_compiler/passes/tile_expansion.py` | Pass 2: 循环展开 |
| `compiler/python/pllu_compiler/passes/l1_allocation.py` | Pass 3: L1 地址分配 |
| `compiler/python/pllu_compiler/passes/dma_insertion.py` | Pass 4: DMA 指令插入 |
| `compiler/python/pllu_compiler/passes/op_lowering.py` | Pass 5: PlluHigh→PlluLow |
| `compiler/python/pllu_compiler/passes/lowering_pipeline.py` | 5 pass 组装 |
| `compiler/tests/pytest/test_l1_layout.py` | L1Layout 单元测试 |
| `compiler/tests/pytest/test_tile_analysis.py` | TileAnalysis 测试 |
| `compiler/tests/pytest/test_tile_expansion.py` | TileExpansion 测试 |
| `compiler/tests/pytest/test_l1_allocation.py` | L1Allocation 测试 |
| `compiler/tests/pytest/test_dma_insertion.py` | DmaInsertion 测试 |
| `compiler/tests/pytest/test_op_lowering.py` | OpLowering 测试 |
| `compiler/tests/pytest/test_lowering_pipeline.py` | 集成测试 |

### 修改文件

| 文件 | 修改内容 |
|------|---------|
| `compiler/python/pllu/dialects/pllu_high.py` | 新增 7 个 ops + ALL_OPS 注册 |
| `compiler/python/pllu_compiler/passes/compile_pipeline.py:50-98` | 新增 `use_new_lowering` 切换 |
| `compiler/python/pllu_compiler/backend/isa_encoder.py` | 新增结构化 `encode_op()` 接口 |

---

## Chunk 1: 基础设施

### Task 1: L1Layout 核心模型

**Files:**
- Create: `compiler/python/pllu_compiler/core/__init__.py`
- Create: `compiler/python/pllu_compiler/core/l1_layout.py`
- Test: `compiler/tests/pytest/test_l1_layout.py`

- [ ] **Step 1: 创建 core 包**

```bash
mkdir -p compiler/python/pllu_compiler/core
```

```python
# compiler/python/pllu_compiler/core/__init__.py
```

- [ ] **Step 2: 写 L1Layout 失败测试**

```python
# compiler/tests/pytest/test_l1_layout.py
"""L1 地址空间模型单元测试"""
import pytest
from pllu_compiler.core.l1_layout import L1Layout


class TestL1Layout:
    """L1Layout 基本属性"""

    def test_default_total_half(self):
        layout = L1Layout()
        assert layout.total_half == 32 * 1024

    def test_weight_budget_bounded_by_dma(self):
        """权重预算不超过 DMA 单次传输上限"""
        layout = L1Layout()
        assert layout.weight_budget <= layout.dma_max_bytes

    def test_weight_budget_bounded_by_l1(self):
        """权重预算不超过 L1 可用空间"""
        layout = L1Layout()
        l1_available = (layout.total_half - layout.layer_param_size
                        - layout.lut_size - layout.activation_size
                        - layout.output_size)
        assert layout.weight_budget <= l1_available

    def test_regions_no_overlap(self):
        """所有区域地址不重叠"""
        layout = L1Layout()
        regions = layout.all_regions()
        for i, a in enumerate(regions):
            for b in regions[i + 1:]:
                assert a.end <= b.start or b.end <= a.start, \
                    f"区域重叠: {a.name}[{a.start:#x}-{a.end:#x}] vs {b.name}[{b.start:#x}-{b.end:#x}]"

    def test_regions_within_half(self):
        """所有区域在半区范围内"""
        layout = L1Layout()
        for r in layout.all_regions():
            assert r.end <= layout.total_half, f"{r.name} 越界: {r.end:#x} > {layout.total_half:#x}"

    def test_custom_l1_size(self):
        """未来芯片 128KB L1"""
        layout = L1Layout(total_half=64 * 1024)
        assert layout.weight_budget > L1Layout().weight_budget


class TestKTileMax:
    """K_tile_max 计算"""

    @pytest.mark.parametrize("precision,expected", [
        (0, 511),   # W4A4: min(20480, 16368) / 32
        (1, 511),   # W4A8: 同
        (2, 127),   # FP16: min(20480, 16368) / 128
    ])
    def test_k_tile_max(self, precision, expected):
        layout = L1Layout()
        assert layout.k_tile_max(precision) == expected

    def test_k_tile_max_larger_l1(self):
        """更大 L1 时 K_tile_max 仍受 DMA 限制"""
        layout = L1Layout(total_half=64 * 1024)
        # DMA 上限不变，K_tile_max 不会超过 DMA 约束
        assert layout.k_tile_max(0) == 511  # 仍受 DMA 限制


class TestTileCalc:
    """分块计算"""

    @pytest.mark.parametrize("k,precision,expected_tiles", [
        (64, 0, 1),      # 小 K，不分块
        (511, 0, 1),     # 恰好等于 K_tile_max
        (512, 0, 2),     # 刚超过 K_tile_max
        (896, 0, 2),     # Qwen 0.5B
        (4096, 0, 9),    # Llama 7B 规模
        (127, 2, 1),     # FP16 恰好
        (128, 2, 2),     # FP16 刚超过
    ])
    def test_k_tiling(self, k, precision, expected_tiles):
        layout = L1Layout()
        result = layout.compute_k_tiling(k, precision)
        assert result.k_tiles == expected_tiles
        assert result.k_tile * (result.k_tiles - 1) + result.k_remainder == k
        assert result.k_remainder > 0
        assert result.k_remainder <= result.k_tile

    @pytest.mark.parametrize("m,expected_tiles", [
        (1, 1), (8, 1), (9, 2), (14, 2), (64, 8), (128, 16),
    ])
    def test_m_tiling(self, m, expected_tiles):
        layout = L1Layout()
        result = layout.compute_m_tiling(m)
        assert result.m_tiles == expected_tiles
        assert result.m_tile * (result.m_tiles - 1) + result.m_remainder == m

    def test_weight_bytes_per_tile(self):
        """分块后权重大小在 DMA 上限内"""
        layout = L1Layout()
        for precision in [0, 1, 2]:
            result = layout.compute_k_tiling(4096, precision)
            assert result.weight_bytes_per_tile <= layout.dma_max_bytes
```

- [ ] **Step 3: 运行测试确认失败**

Run: `python -m pytest compiler/tests/pytest/test_l1_layout.py -v`
Expected: FAIL (ModuleNotFoundError)

- [ ] **Step 4: 实现 L1Layout**

```python
# compiler/python/pllu_compiler/core/l1_layout.py
"""L1 SRAM 地址空间模型

为编译器 lowering pipeline 提供 L1 布局计算：
- 固定区域分配（LUT、层参数表、激活/输出缓冲）
- K/M 维分块参数计算（受 L1 容量和 DMA 传输上限双重约束）
"""
import math
from dataclasses import dataclass


@dataclass(frozen=True)
class L1Region:
    """L1 地址区域"""
    name: str
    start: int
    size: int

    @property
    def end(self) -> int:
        return self.start + self.size


@dataclass(frozen=True)
class KTileResult:
    """K 维分块结果"""
    k_tile: int          # 每块 K 大小（非最后块）
    k_tiles: int         # 总块数
    k_remainder: int     # 最后一块 K 大小
    weight_bytes_per_tile: int  # 每块权重字节数


@dataclass(frozen=True)
class MTileResult:
    """M 维分块结果"""
    m_tile: int          # 固定 = 8 (MAC 阵列宽度)
    m_tiles: int         # 总块数
    m_remainder: int     # 最后一块 M 大小


# 每 K 步的权重字节数 (8×8 MAC 阵列)
_WEIGHT_BYTES_PER_K = {
    0: 32,    # W4A4: 8×8×4bit = 32B
    1: 32,    # W4A8: 同
    2: 128,   # FP16: 8×8×16bit = 128B
}

MAC_WIDTH = 8  # MAC 阵列输出宽度


class L1Layout:
    """L1 SRAM 半区地址空间模型

    默认布局 (32KB 半区):
      0x0000-0x0FFF  输出缓冲        4096B
      0x1000-0x1FFF  激活缓冲        4096B
      0x2000-0x5FFF  权重缓冲        ≤16368B (DMA 约束)
      0x7000-0x7DFF  LUT 表          3584B
      0x7E00-0x7FFF  层参数表        512B
    """

    def __init__(
        self,
        total_half: int = 32 * 1024,
        layer_param_size: int = 512,
        lut_size: int = 3584,
        output_size: int = 4096,
        activation_size: int = 4096,
        dma_max_bytes: int = 1023 * 16,
    ):
        self.total_half = total_half
        self.layer_param_size = layer_param_size
        self.lut_size = lut_size
        self.output_size = output_size
        self.activation_size = activation_size
        self.dma_max_bytes = dma_max_bytes

        # 权重预算 = min(剩余空间, DMA 上限)
        reserved = layer_param_size + lut_size + output_size + activation_size
        l1_available = total_half - reserved
        self.weight_budget = min(l1_available, dma_max_bytes)

        # 固定地址分配
        self.output_start = 0x0000
        self.activation_start = self.output_start + output_size
        self.weight_start = self.activation_start + activation_size
        self.lut_start = total_half - layer_param_size - lut_size
        self.layer_param_start = total_half - layer_param_size

    def all_regions(self) -> list[L1Region]:
        """返回所有 L1 区域（按地址排序）"""
        return sorted([
            L1Region("output", self.output_start, self.output_size),
            L1Region("activation", self.activation_start, self.activation_size),
            L1Region("weight", self.weight_start, self.weight_budget),
            L1Region("lut", self.lut_start, self.lut_size),
            L1Region("layer_param", self.layer_param_start, self.layer_param_size),
        ], key=lambda r: r.start)

    def k_tile_max(self, precision: int) -> int:
        """给定精度模式，返回最大 K_tile"""
        wbpk = _WEIGHT_BYTES_PER_K[precision]
        return self.weight_budget // wbpk

    def compute_k_tiling(self, k: int, precision: int) -> KTileResult:
        """计算 K 维分块参数"""
        ktm = self.k_tile_max(precision)
        wbpk = _WEIGHT_BYTES_PER_K[precision]
        k_tile = min(k, ktm)
        k_tiles = math.ceil(k / k_tile)
        k_remainder = k - k_tile * (k_tiles - 1)
        return KTileResult(
            k_tile=k_tile,
            k_tiles=k_tiles,
            k_remainder=k_remainder,
            weight_bytes_per_tile=k_tile * wbpk,
        )

    def compute_m_tiling(self, m: int) -> MTileResult:
        """计算 M 维分块参数"""
        m_tiles = math.ceil(m / MAC_WIDTH)
        m_remainder = m - MAC_WIDTH * (m_tiles - 1)
        return MTileResult(
            m_tile=MAC_WIDTH,
            m_tiles=m_tiles,
            m_remainder=m_remainder,
        )
```

- [ ] **Step 5: 运行测试确认通过**

Run: `python -m pytest compiler/tests/pytest/test_l1_layout.py -v`
Expected: ALL PASS

- [ ] **Step 6: 提交**

```bash
git add compiler/python/pllu_compiler/core/ compiler/tests/pytest/test_l1_layout.py
git commit -m "feat(compiler): L1Layout 地址空间模型 + K/M 分块计算"
```

---

### Task 2: PlluHigh Dialect 扩展

**Files:**
- Modify: `compiler/python/pllu/dialects/pllu_high.py:640-669` (ALL_OPS)
- Test: `compiler/tests/pytest/test_tile_analysis.py` (先写 op 构造测试)

新增 8 个 ops：TileLoopOp, **TileLoopEndOp**, TiledGemmOp, StoreTileResultOp, DmaPrefetchHighOp, DmaWaitHighOp, DmaLoadWeightOp, DmaStoreResultOp

> **关键**: TileLoopOp + TileLoopEndOp 成对使用，表示循环作用域。OpLowering 匹配配对生成 loop_start/loop_end，确保循环体 ops 在两者之间。

- [ ] **Step 1: 写 PlluHigh 新 op 构造测试**

```python
# compiler/tests/pytest/test_pllu_high_new_ops.py
"""PlluHigh 新增 ops 构造与属性读取测试"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module
from pllu import register_pllu_dialects


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


class TestTileLoopOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import TileLoopOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = TileLoopOp.build(dim="k", count=2, tile_size=511, remainder=385)
            assert TileLoopOp.isa(op)
            assert TileLoopOp.dim(op) == "k"
            assert TileLoopOp.count(op) == 2
            assert TileLoopOp.tile_size(op) == 511
            assert TileLoopOp.remainder(op) == 385


class TestTiledGemmOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import TiledGemmOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = TiledGemmOp.build(
                    m_offset=0, k_offset=0, m_size=8, k_size=511,
                    precision=0, is_first_k=1, is_last_k=0,
                )
            assert TiledGemmOp.isa(op)
            assert TiledGemmOp.m_size(op) == 8
            assert TiledGemmOp.k_size(op) == 511
            assert TiledGemmOp.is_first_k(op) == 1
            assert TiledGemmOp.is_last_k(op) == 0


class TestStoreTileResultOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import StoreTileResultOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = StoreTileResultOp.build(m_offset=8, size=6)
            assert StoreTileResultOp.isa(op)
            assert StoreTileResultOp.m_offset(op) == 8
            assert StoreTileResultOp.size(op) == 6


class TestDmaLoadWeightOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import DmaLoadWeightOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = DmaLoadWeightOp.build(
                    src_offset=0, dst_addr=0x2000, size=16352, base_sel=0,
                )
            assert DmaLoadWeightOp.isa(op)
            assert DmaLoadWeightOp.src_offset(op) == 0
            assert DmaLoadWeightOp.size(op) == 16352


class TestDmaPrefetchHighOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import DmaPrefetchHighOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = DmaPrefetchHighOp.build(
                    src_offset=16352, dst_addr=0x2000, size=12320, base_sel=0,
                )
            assert DmaPrefetchHighOp.isa(op)
            assert DmaPrefetchHighOp.src_offset(op) == 16352


class TestDmaWaitHighOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import DmaWaitHighOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = DmaWaitHighOp.build()
            assert DmaWaitHighOp.isa(op)


class TestTileLoopEndOp:
    def test_build_and_read(self):
        from pllu.dialects.pllu_high import TileLoopEndOp
        with _make_ctx(), Location.unknown():
            m = Module.create()
            with InsertionPoint(m.body):
                op = TileLoopEndOp.build(dim="k")
            assert TileLoopEndOp.isa(op)
            assert TileLoopEndOp.dim(op) == "k"


class TestAllNewOpsInRegistry:
    def test_all_registered(self):
        from pllu.dialects.pllu_high import ALL_OPS
        expected = [
            "pllu_high.tile_loop",
            "pllu_high.tile_loop_end",
            "pllu_high.tiled_gemm",
            "pllu_high.store_tile_result",
            "pllu_high.dma_load_weight",
            "pllu_high.dma_prefetch",
            "pllu_high.dma_wait_high",
            "pllu_high.dma_store_result",
        ]
        for name in expected:
            assert name in ALL_OPS, f"{name} 未注册到 ALL_OPS"
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest compiler/tests/pytest/test_pllu_high_new_ops.py -v`
Expected: FAIL (ImportError)

- [ ] **Step 3: 实现 PlluHigh 新 ops**

在 `compiler/python/pllu/dialects/pllu_high.py` 的 `QuantizeOp` 类之后、`ALL_OPS` 之前添加：

```python
# ============================================================
# 分块与 DMA 类（7个）— lowering pipeline 新增
# ============================================================

class TileLoopOp:
    """通用分块循环（dim 标识维度: "k"/"m"）"""
    OPERATION_NAME = "pllu_high.tile_loop"

    @staticmethod
    def build(dim, count, tile_size, remainder):
        return Operation.create(
            TileLoopOp.OPERATION_NAME,
            attributes={
                "dim": _str_attr(dim),
                "count": _i32_attr(count),
                "tile_size": _i32_attr(tile_size),
                "remainder": _i32_attr(remainder),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == TileLoopOp.OPERATION_NAME

    @staticmethod
    def dim(op) -> str:
        return _get_str(op, "dim")

    @staticmethod
    def count(op) -> int:
        return _get_i32(op, "count")

    @staticmethod
    def tile_size(op) -> int:
        return _get_i32(op, "tile_size")

    @staticmethod
    def remainder(op) -> int:
        return _get_i32(op, "remainder")


class TileLoopEndOp:
    """分块循环结束标记（与 TileLoopOp 配对）"""
    OPERATION_NAME = "pllu_high.tile_loop_end"

    @staticmethod
    def build(dim):
        return Operation.create(
            TileLoopEndOp.OPERATION_NAME,
            attributes={"dim": _str_attr(dim)},
        )

    @staticmethod
    def isa(op):
        return str(op.name) == TileLoopEndOp.OPERATION_NAME

    @staticmethod
    def dim(op) -> str:
        return _get_str(op, "dim")


class TiledGemmOp:
    """单 tile 的矩阵乘法（含分块上下文信息）"""
    OPERATION_NAME = "pllu_high.tiled_gemm"

    @staticmethod
    def build(m_offset, k_offset, m_size, k_size, precision, is_first_k, is_last_k):
        return Operation.create(
            TiledGemmOp.OPERATION_NAME,
            attributes={
                "m_offset": _i32_attr(m_offset),
                "k_offset": _i32_attr(k_offset),
                "m_size": _i32_attr(m_size),
                "k_size": _i32_attr(k_size),
                "precision": _i32_attr(precision),
                "is_first_k": _i32_attr(is_first_k),
                "is_last_k": _i32_attr(is_last_k),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == TiledGemmOp.OPERATION_NAME

    @staticmethod
    def m_offset(op) -> int:
        return _get_i32(op, "m_offset")

    @staticmethod
    def k_offset(op) -> int:
        return _get_i32(op, "k_offset")

    @staticmethod
    def m_size(op) -> int:
        return _get_i32(op, "m_size")

    @staticmethod
    def k_size(op) -> int:
        return _get_i32(op, "k_size")

    @staticmethod
    def precision(op) -> int:
        return _get_i32(op, "precision")

    @staticmethod
    def is_first_k(op) -> int:
        return _get_i32(op, "is_first_k")

    @staticmethod
    def is_last_k(op) -> int:
        return _get_i32(op, "is_last_k")


class StoreTileResultOp:
    """M 块结果写回（M 循环中每块计算完成后写回中间结果）"""
    OPERATION_NAME = "pllu_high.store_tile_result"

    @staticmethod
    def build(m_offset, size):
        return Operation.create(
            StoreTileResultOp.OPERATION_NAME,
            attributes={
                "m_offset": _i32_attr(m_offset),
                "size": _i32_attr(size),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == StoreTileResultOp.OPERATION_NAME

    @staticmethod
    def m_offset(op) -> int:
        return _get_i32(op, "m_offset")

    @staticmethod
    def size(op) -> int:
        return _get_i32(op, "size")


class DmaLoadWeightOp:
    """权重 DMA 加载（DRAM→L1，同步等待版本）"""
    OPERATION_NAME = "pllu_high.dma_load_weight"

    @staticmethod
    def build(src_offset, dst_addr, size, base_sel):
        return Operation.create(
            DmaLoadWeightOp.OPERATION_NAME,
            attributes={
                "src_offset": _i32_attr(src_offset),
                "dst_addr": _i32_attr(dst_addr),
                "size": _i32_attr(size),
                "base_sel": _i32_attr(base_sel),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == DmaLoadWeightOp.OPERATION_NAME

    @staticmethod
    def src_offset(op) -> int:
        return _get_i32(op, "src_offset")

    @staticmethod
    def dst_addr(op) -> int:
        return _get_i32(op, "dst_addr")

    @staticmethod
    def size(op) -> int:
        return _get_i32(op, "size")

    @staticmethod
    def base_sel(op) -> int:
        return _get_i32(op, "base_sel")


class DmaPrefetchHighOp:
    """权重 DMA 异步预取（写入非活跃半区）"""
    OPERATION_NAME = "pllu_high.dma_prefetch"

    @staticmethod
    def build(src_offset, dst_addr, size, base_sel):
        return Operation.create(
            DmaPrefetchHighOp.OPERATION_NAME,
            attributes={
                "src_offset": _i32_attr(src_offset),
                "dst_addr": _i32_attr(dst_addr),
                "size": _i32_attr(size),
                "base_sel": _i32_attr(base_sel),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == DmaPrefetchHighOp.OPERATION_NAME

    @staticmethod
    def src_offset(op) -> int:
        return _get_i32(op, "src_offset")

    @staticmethod
    def dst_addr(op) -> int:
        return _get_i32(op, "dst_addr")

    @staticmethod
    def size(op) -> int:
        return _get_i32(op, "size")

    @staticmethod
    def base_sel(op) -> int:
        return _get_i32(op, "base_sel")


class DmaWaitHighOp:
    """高级 DMA 等待完成"""
    OPERATION_NAME = "pllu_high.dma_wait_high"

    @staticmethod
    def build():
        return Operation.create(DmaWaitHighOp.OPERATION_NAME)

    @staticmethod
    def isa(op):
        return str(op.name) == DmaWaitHighOp.OPERATION_NAME


class DmaStoreResultOp:
    """结果 DMA 写回（L1→L2/DRAM）"""
    OPERATION_NAME = "pllu_high.dma_store_result"

    @staticmethod
    def build(src_addr, dst_offset, size, base_sel):
        return Operation.create(
            DmaStoreResultOp.OPERATION_NAME,
            attributes={
                "src_addr": _i32_attr(src_addr),
                "dst_offset": _i32_attr(dst_offset),
                "size": _i32_attr(size),
                "base_sel": _i32_attr(base_sel),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == DmaStoreResultOp.OPERATION_NAME

    @staticmethod
    def src_addr(op) -> int:
        return _get_i32(op, "src_addr")

    @staticmethod
    def dst_offset(op) -> int:
        return _get_i32(op, "dst_offset")

    @staticmethod
    def size(op) -> int:
        return _get_i32(op, "size")

    @staticmethod
    def base_sel(op) -> int:
        return _get_i32(op, "base_sel")
```

然后将这 7 个 op 加入 `ALL_OPS`：

```python
ALL_OPS = {cls.OPERATION_NAME: cls for cls in [
    # ... 现有 20 个 ...
    QuantizeOp,
    # 分块与 DMA（lowering pipeline 新增）
    TileLoopOp,
    TileLoopEndOp,
    TiledGemmOp,
    StoreTileResultOp,
    DmaLoadWeightOp,
    DmaPrefetchHighOp,
    DmaWaitHighOp,
    DmaStoreResultOp,
]}
```

- [ ] **Step 4: 运行测试确认通过**

Run: `python -m pytest compiler/tests/pytest/test_pllu_high_new_ops.py -v`
Expected: ALL PASS

- [ ] **Step 5: 运行现有测试确认无回归**

Run: `python -m pytest compiler/tests/pytest/test_lowering.py -v`
Expected: ALL PASS (新增 ops 不影响现有逻辑)

- [ ] **Step 6: 提交**

```bash
git add compiler/python/pllu/dialects/pllu_high.py compiler/tests/pytest/test_pllu_high_new_ops.py
git commit -m "feat(compiler): PlluHigh dialect 新增 7 个 tiling/DMA ops"
```

---

## Chunk 2: 分析与展开

### Task 3: TileAnalysis Pass

**Files:**
- Create: `compiler/python/pllu_compiler/passes/tile_analysis.py`
- Test: `compiler/tests/pytest/test_tile_analysis.py`

- [ ] **Step 1: 写 TileAnalysis 失败测试**

```python
# compiler/tests/pytest/test_tile_analysis.py
"""TileAnalysis pass 测试 — 分析 PlluHigh ops 并附加 tile attributes"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import GemmOp, AttentionOp, FfnOp, ElementwiseOp


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _build_module_with_ops(ops_builder):
    """构建包含指定 ops 的 MLIR Module"""
    with _make_ctx() as ctx, Location.unknown():
        m = Module.create()
        with InsertionPoint(m.body):
            ops_builder()
        return m


class TestGemmTiling:
    """GemmOp 分块分析"""

    def test_small_k_no_tiling(self):
        """K=64 W4A4: 不需要 K 分块"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        m = _build_module_with_ops(lambda: GemmOp.build(m=8, k=64, n=1, precision=0))
        result = tile_analysis_pass(m)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.k_tiles"].value == 1
        assert op.attributes["tile.m_tiles"].value == 1

    def test_large_k_needs_tiling(self):
        """K=896 W4A4: 需要 K 分块"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        m = _build_module_with_ops(lambda: GemmOp.build(m=14, k=896, n=1, precision=0))
        result = tile_analysis_pass(m)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.k_tiles"].value == 2
        assert op.attributes["tile.k_tile"].value == 511
        assert op.attributes["tile.k_remainder"].value == 385
        assert op.attributes["tile.m_tiles"].value == 2
        assert op.attributes["tile.m_remainder"].value == 6

    def test_fp16_tiling(self):
        """K=4096 FP16: K_tile_max=127"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        m = _build_module_with_ops(lambda: GemmOp.build(m=8, k=4096, n=1, precision=2))
        result = tile_analysis_pass(m)
        op = list(result.body.operations)[0]
        assert op.attributes["tile.k_tile"].value == 127
        # ceil(4096/127) = 33
        assert op.attributes["tile.k_tiles"].value == 33


class TestNonGemmPassthrough:
    """非 gemm ops 不附加 tile attributes"""

    def test_elementwise_no_tiling(self):
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        m = _build_module_with_ops(lambda: ElementwiseOp.build("add"))
        result = tile_analysis_pass(m)
        op = list(result.body.operations)[0]
        assert "tile.k_tiles" not in op.attributes
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest compiler/tests/pytest/test_tile_analysis.py -v`
Expected: FAIL

- [ ] **Step 3: 实现 TileAnalysis pass**

```python
# compiler/python/pllu_compiler/passes/tile_analysis.py
"""Pass 1: TileAnalysis — 分析每个 op 的维度，计算分块参数

输入: PlluHigh Module
输出: 同一 Module，gemm 类 ops 附加 tile.* attributes
"""
from mlir.ir import IntegerAttr, IntegerType, Module

from pllu.dialects.pllu_high import (
    GemmOp, AttentionOp, FfnOp, MoeFfnOp,
)
from pllu_compiler.core.l1_layout import L1Layout


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _attach_tile_attrs(op, k: int, m: int, precision: int, layout: L1Layout):
    """给 op 附加 tile.* attributes"""
    k_result = layout.compute_k_tiling(k, precision)
    m_result = layout.compute_m_tiling(m)

    op.attributes["tile.k_tile"] = _i32_attr(k_result.k_tile)
    op.attributes["tile.k_tiles"] = _i32_attr(k_result.k_tiles)
    op.attributes["tile.k_remainder"] = _i32_attr(k_result.k_remainder)
    op.attributes["tile.weight_bytes_per_tile"] = _i32_attr(k_result.weight_bytes_per_tile)
    op.attributes["tile.m_tile"] = _i32_attr(m_result.m_tile)
    op.attributes["tile.m_tiles"] = _i32_attr(m_result.m_tiles)
    op.attributes["tile.m_remainder"] = _i32_attr(m_result.m_remainder)


def _walk_ops(module):
    """遍历 module 中的 ops，处理 func.FuncOp 包装"""
    for op in module.body.operations:
        op_name = str(op.name)
        if op_name == "func.func" and len(op.regions) > 0:
            yield from op.regions[0].blocks[0].operations
        else:
            yield op


def tile_analysis_pass(module: Module, layout: L1Layout | None = None) -> Module:
    """遍历 module 中所有 ops，为 gemm 类 ops 附加分块信息"""
    if layout is None:
        layout = L1Layout()

    for op in _walk_ops(module):
        if GemmOp.isa(op):
            _attach_tile_attrs(op, GemmOp.k(op), GemmOp.m(op), GemmOp.precision(op), layout)
        # AttentionOp 和 FfnOp: TileExpansion 先分解为多个 GemmOp 再分块

    return module
```

- [ ] **Step 4: 运行测试确认通过**

Run: `python -m pytest compiler/tests/pytest/test_tile_analysis.py -v`
Expected: ALL PASS

- [ ] **Step 5: 提交**

```bash
git add compiler/python/pllu_compiler/passes/tile_analysis.py compiler/tests/pytest/test_tile_analysis.py
git commit -m "feat(compiler): TileAnalysis pass — K/M 维分块参数计算"
```

---

### Task 4: TileExpansion Pass

**Files:**
- Create: `compiler/python/pllu_compiler/passes/tile_expansion.py`
- Test: `compiler/tests/pytest/test_tile_expansion.py`

- [ ] **Step 1: 写 TileExpansion 失败测试**

```python
# compiler/tests/pytest/test_tile_expansion.py
"""TileExpansion pass 测试 — 将带 tile attrs 的 ops 展开为循环结构"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    GemmOp, TileLoopOp, TiledGemmOp, StoreTileResultOp,
    ElementwiseOp, SwapBufferHighOp,
)


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _build_and_analyze(m, k, precision):
    """构建 GemmOp 并运行 TileAnalysis"""
    from pllu_compiler.passes.tile_analysis import tile_analysis_pass
    with _make_ctx(), Location.unknown():
        mod = Module.create()
        with InsertionPoint(mod.body):
            GemmOp.build(m=m, k=k, n=1, precision=precision)
        return tile_analysis_pass(mod)


def _count_ops(module, op_cls):
    """统计 module 中某种 op 的数量"""
    return sum(1 for op in module.body.operations if op_cls.isa(op))


class TestNoTiling:
    """K/M 都不需要分块时，直接生成单个 TiledGemmOp"""

    def test_small_gemm_no_loop(self):
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=64, precision=0)
        result = tile_expansion_pass(mod)
        assert _count_ops(result, TileLoopOp) == 0
        assert _count_ops(result, TiledGemmOp) == 1
        # 单块: is_first_k=1, is_last_k=1
        tg = next(op for op in result.body.operations if TiledGemmOp.isa(op))
        assert TiledGemmOp.is_first_k(tg) == 1
        assert TiledGemmOp.is_last_k(tg) == 1


class TestKTiling:
    """K 维分块"""

    def test_k_loop_generated(self):
        """K=896 W4A4: 生成 K 维循环"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=8, k=896, precision=0)
        result = tile_expansion_pass(mod)
        assert _count_ops(result, TileLoopOp) >= 1
        # 找到 K 循环
        k_loop = next(op for op in result.body.operations
                      if TileLoopOp.isa(op) and TileLoopOp.dim(op) == "k")
        assert TileLoopOp.count(k_loop) == 2


class TestMTiling:
    """M 维分块"""

    def test_m_loop_generated(self):
        """M=14: 生成 M 维循环"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=14, k=64, precision=0)
        result = tile_expansion_pass(mod)
        assert _count_ops(result, TileLoopOp) >= 1
        m_loop = next(op for op in result.body.operations
                      if TileLoopOp.isa(op) and TileLoopOp.dim(op) == "m")
        assert TileLoopOp.count(m_loop) == 2
        # M 循环后应有 StoreTileResultOp
        assert _count_ops(result, StoreTileResultOp) >= 1


class TestMKNested:
    """M 外层 × K 内层嵌套"""

    def test_nested_loops(self):
        """M=14, K=896: M 外层 + K 内层"""
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        mod = _build_and_analyze(m=14, k=896, precision=0)
        result = tile_expansion_pass(mod)
        ops = list(result.body.operations)
        op_names = [str(op.name) for op in ops]
        # M 循环在 K 循环之前
        m_idx = next(i for i, n in enumerate(op_names) if n == TileLoopOp.OPERATION_NAME
                     and TileLoopOp.dim(ops[i]) == "m")
        k_idx = next(i for i, n in enumerate(op_names) if n == TileLoopOp.OPERATION_NAME
                     and TileLoopOp.dim(ops[i]) == "k")
        assert m_idx < k_idx


class TestNonGemmPassthrough:
    """非 gemm ops 原样传递"""

    def test_elementwise_passthrough(self):
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("add")
                SwapBufferHighOp.build()
        result = tile_expansion_pass(mod)
        ops = list(result.body.operations)
        assert len(ops) == 2
        assert ElementwiseOp.isa(ops[0])
        assert SwapBufferHighOp.isa(ops[1])
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest compiler/tests/pytest/test_tile_expansion.py -v`
Expected: FAIL

- [ ] **Step 3: 实现 TileExpansion pass**

```python
# compiler/python/pllu_compiler/passes/tile_expansion.py
"""Pass 2: TileExpansion — 将带 tile attrs 的 PlluHigh ops 展开为循环结构

输入: 带 tile.* attributes 的 PlluHigh Module (来自 TileAnalysis)
输出: 展开后的 PlluHigh Module (含 tile_loop + tiled_gemm + store_tile_result)
"""
from mlir.ir import Module, InsertionPoint, IntegerAttr

from pllu.dialects.pllu_high import (
    GemmOp, TileLoopOp, TileLoopEndOp, TiledGemmOp, StoreTileResultOp,
)
from pllu_compiler.core.l1_layout import MAC_WIDTH


def _get_tile_attr(op, name: str, default: int = 0) -> int:
    key = f"tile.{name}"
    if key in op.attributes:
        return IntegerAttr(op.attributes[key]).value
    return default


def _walk_ops(module):
    """遍历 module 中的 ops，处理 func.FuncOp 包装"""
    for op in module.body.operations:
        op_name = str(op.name)
        if op_name == "func.func" and len(op.regions) > 0:
            yield from op.regions[0].blocks[0].operations
        else:
            yield op


def _expand_gemm(op, ip: InsertionPoint):
    """将带 tile attrs 的 GemmOp 展开为 tile_loop/tile_loop_end 配对 + tiled_gemm

    循环结构使用配对标记:
      TileLoopOp(dim="m") → body → TileLoopEndOp(dim="m")
      TileLoopOp(dim="k") → body → TileLoopEndOp(dim="k")

    K 维全展开（每个 K 块有不同的 is_first_k/is_last_k/DMA 策略）。
    M 维用 TileLoopOp/TileLoopEndOp 配对 + 单个模板 TiledGemmOp
    （M 循环体内 ops 相同，仅 m_offset 不同，由寄存器运算处理）。
    """
    k_tile = _get_tile_attr(op, "k_tile")
    k_tiles = _get_tile_attr(op, "k_tiles")
    k_remainder = _get_tile_attr(op, "k_remainder")
    m_tile = _get_tile_attr(op, "m_tile")
    m_tiles = _get_tile_attr(op, "m_tiles")
    m_remainder = _get_tile_attr(op, "m_remainder")
    precision = GemmOp.precision(op)

    if m_tiles == 1 and k_tiles == 1:
        # 无需循环，直接生成单个 TiledGemmOp
        with ip:
            TiledGemmOp.build(
                m_offset=0, k_offset=0,
                m_size=m_remainder, k_size=k_remainder,
                precision=precision, is_first_k=1, is_last_k=1,
            )
        return

    # M 外层循环 (硬件循环，体内用寄存器运算 m_offset)
    if m_tiles > 1:
        with ip:
            TileLoopOp.build(dim="m", count=m_tiles, tile_size=m_tile, remainder=m_remainder)

    # K 维全展开: 每个 K 块的 is_first_k/is_last_k 不同
    for k_idx in range(k_tiles):
        cur_k = k_remainder if k_idx == k_tiles - 1 else k_tile
        with ip:
            TiledGemmOp.build(
                m_offset=0,  # M 循环内由寄存器运算
                k_offset=k_idx * k_tile,
                m_size=m_tile if m_tiles == 1 else m_tile,  # 模板值
                k_size=cur_k,
                precision=precision,
                is_first_k=1 if k_idx == 0 else 0,
                is_last_k=1 if k_idx == k_tiles - 1 else 0,
            )

    # M 块写回 + M 循环结束
    if m_tiles > 1:
        with ip:
            StoreTileResultOp.build(m_offset=0, size=m_tile)
            TileLoopEndOp.build(dim="m")


def tile_expansion_pass(module: Module) -> Module:
    """遍历 module，展开带 tile attrs 的 GemmOp"""
    # 收集需要展开的 ops（不能在遍历中修改）
    ops_to_expand = []
    for op in _walk_ops(module):
        if GemmOp.isa(op) and "tile.k_tiles" in op.attributes:
            ops_to_expand.append(op)

    # 逐个展开
    for op in ops_to_expand:
        ip = InsertionPoint(op)
        _expand_gemm(op, ip)
        op.erase()

    return module
```

- [ ] **Step 4: 运行测试确认通过**

Run: `python -m pytest compiler/tests/pytest/test_tile_expansion.py -v`
Expected: ALL PASS

- [ ] **Step 5: 提交**

```bash
git add compiler/python/pllu_compiler/passes/tile_expansion.py compiler/tests/pytest/test_tile_expansion.py
git commit -m "feat(compiler): TileExpansion pass — K/M 维循环展开"
```

---

## Chunk 3: L1 分配与 DMA 插入

### Task 5: L1Allocation Pass

**Files:**
- Create: `compiler/python/pllu_compiler/passes/l1_allocation.py`
- Test: `compiler/tests/pytest/test_l1_allocation.py`

- [ ] **Step 1: 写 L1Allocation 失败测试**

```python
# compiler/tests/pytest/test_l1_allocation.py
"""L1Allocation pass 测试 — 为 tiled ops 分配 L1 地址"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module, IntegerAttr
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import TiledGemmOp, ElementwiseOp, ActivationOp


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


class TestTiledGemmAllocation:
    """TiledGemmOp L1 地址分配"""

    def test_weight_addr_assigned(self):
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                  precision=0, is_first_k=1, is_last_k=1)
        result = l1_allocation_pass(mod, layout)
        op = list(result.body.operations)[0]
        assert "l1.weight_addr" in op.attributes
        assert IntegerAttr(op.attributes["l1.weight_addr"]).value == layout.weight_start
        assert "l1.activation_addr" in op.attributes
        assert "l1.output_addr" in op.attributes

    def test_multiple_tiled_gemm_same_weight_addr(self):
        """分时复用: 多个 TiledGemmOp 共用同一 L1 权重区"""
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=511,
                                  precision=0, is_first_k=1, is_last_k=0)
                TiledGemmOp.build(m_offset=0, k_offset=511, m_size=8, k_size=385,
                                  precision=0, is_first_k=0, is_last_k=1)
        result = l1_allocation_pass(mod, layout)
        ops = list(result.body.operations)
        addr0 = IntegerAttr(ops[0].attributes["l1.weight_addr"]).value
        addr1 = IntegerAttr(ops[1].attributes["l1.weight_addr"]).value
        assert addr0 == addr1  # 分时复用同一区域


class TestNonGemmAllocation:
    """非 gemm ops 的地址分配"""

    def test_elementwise_uses_output_buf(self):
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("add")
        result = l1_allocation_pass(mod, layout)
        op = list(result.body.operations)[0]
        assert "l1.input_addr" in op.attributes
        assert "l1.output_addr" in op.attributes

    def test_activation_has_lut_addr(self):
        from pllu_compiler.passes.l1_allocation import l1_allocation_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ActivationOp.build("silu")
        result = l1_allocation_pass(mod, layout)
        op = list(result.body.operations)[0]
        assert "l1.lut_addr" in op.attributes
        assert IntegerAttr(op.attributes["l1.lut_addr"]).value == layout.lut_start
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest compiler/tests/pytest/test_l1_allocation.py -v`
Expected: FAIL

- [ ] **Step 3: 实现 L1Allocation pass**

```python
# compiler/python/pllu_compiler/passes/l1_allocation.py
"""Pass 3: L1Allocation — 为每个 op 分配 L1 地址

输入: 展开后的 PlluHigh Module (含 TiledGemmOp 等)
输出: 每个 op 附加 l1.* 地址 attributes
"""
from mlir.ir import Module, IntegerAttr, IntegerType

from pllu.dialects.pllu_high import (
    TiledGemmOp, ElementwiseOp, ActivationOp, SoftmaxOp,
    RmsNormOp, LayerNormOp, ReduceHighOp, StoreTileResultOp,
)
from pllu_compiler.core.l1_layout import L1Layout


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def l1_allocation_pass(module: Module, layout: L1Layout | None = None) -> Module:
    """遍历 module，为每个 op 附加 L1 地址 attributes"""
    if layout is None:
        layout = L1Layout()

    for op in module.body.operations:
        if TiledGemmOp.isa(op):
            op.attributes["l1.weight_addr"] = _i32_attr(layout.weight_start)
            op.attributes["l1.activation_addr"] = _i32_attr(layout.activation_start)
            op.attributes["l1.output_addr"] = _i32_attr(layout.output_start)

        elif ElementwiseOp.isa(op):
            op.attributes["l1.input_addr"] = _i32_attr(layout.output_start)
            op.attributes["l1.output_addr"] = _i32_attr(layout.output_start)

        elif ActivationOp.isa(op):
            op.attributes["l1.input_addr"] = _i32_attr(layout.output_start)
            op.attributes["l1.output_addr"] = _i32_attr(layout.output_start)
            op.attributes["l1.lut_addr"] = _i32_attr(layout.lut_start)

        elif SoftmaxOp.isa(op) or RmsNormOp.isa(op) or LayerNormOp.isa(op):
            op.attributes["l1.input_addr"] = _i32_attr(layout.output_start)
            op.attributes["l1.output_addr"] = _i32_attr(layout.output_start)
            op.attributes["l1.lut_addr"] = _i32_attr(layout.lut_start)

        elif ReduceHighOp.isa(op):
            op.attributes["l1.input_addr"] = _i32_attr(layout.output_start)
            op.attributes["l1.output_addr"] = _i32_attr(layout.output_start)

        elif StoreTileResultOp.isa(op):
            op.attributes["l1.src_addr"] = _i32_attr(layout.output_start)
            op.attributes["l1.dst_addr"] = _i32_attr(layout.activation_start)

    return module
```

- [ ] **Step 4: 运行测试确认通过**

Run: `python -m pytest compiler/tests/pytest/test_l1_allocation.py -v`
Expected: ALL PASS

- [ ] **Step 5: 提交**

```bash
git add compiler/python/pllu_compiler/passes/l1_allocation.py compiler/tests/pytest/test_l1_allocation.py
git commit -m "feat(compiler): L1Allocation pass — L1 地址分配"
```

---

### Task 6: DmaInsertion Pass

**Files:**
- Create: `compiler/python/pllu_compiler/core/data_transfer.py`
- Create: `compiler/python/pllu_compiler/passes/dma_insertion.py`
- Test: `compiler/tests/pytest/test_dma_insertion.py`

- [ ] **Step 1: 写 DataTransfer 接口**

```python
# compiler/python/pllu_compiler/core/data_transfer.py
"""DataTransfer 抽象接口 — 统一数据传输 op 生成

当前实现: DramToL1Transfer (本地 DRAM → L1)
未来扩展: L2ToL1Transfer, GbeTransfer (跨芯片)
"""
from abc import ABC, abstractmethod
from mlir.ir import InsertionPoint

from pllu.dialects.pllu_high import DmaLoadWeightOp, DmaPrefetchHighOp, DmaWaitHighOp


class DataTransfer(ABC):
    """统一数据传输接口"""

    @abstractmethod
    def emit_load(self, ip: InsertionPoint, src_offset: int,
                  dst_addr: int, size: int, base_sel: int): ...

    @abstractmethod
    def emit_prefetch(self, ip: InsertionPoint, src_offset: int,
                      dst_addr: int, size: int, base_sel: int): ...

    @abstractmethod
    def emit_wait(self, ip: InsertionPoint): ...


class DramToL1Transfer(DataTransfer):
    """本地 DRAM → L1 传输"""

    def emit_load(self, ip, src_offset, dst_addr, size, base_sel):
        with ip:
            DmaLoadWeightOp.build(src_offset=src_offset, dst_addr=dst_addr,
                                  size=size, base_sel=base_sel)

    def emit_prefetch(self, ip, src_offset, dst_addr, size, base_sel):
        with ip:
            DmaPrefetchHighOp.build(src_offset=src_offset, dst_addr=dst_addr,
                                    size=size, base_sel=base_sel)

    def emit_wait(self, ip):
        with ip:
            DmaWaitHighOp.build()
```

- [ ] **Step 2: 写 DmaInsertion 失败测试**

```python
# compiler/tests/pytest/test_dma_insertion.py
"""DmaInsertion pass 测试 — 插入 DMA ops 并安排双缓冲流水"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module, IntegerAttr
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    TiledGemmOp, TileLoopOp, DmaLoadWeightOp, DmaPrefetchHighOp,
    DmaWaitHighOp, SwapBufferHighOp, ElementwiseOp,
)


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _i32_attr(val):
    return IntegerAttr.get(IntegerAttr.get(val.__class__(32), val).__class__.__mro__[0], val)


def _names(module):
    return [str(op.name) for op in module.body.operations]


class TestSingleTileSyncDma:
    """单 K 块: dma_load → dma_wait → tiled_gemm"""

    def test_single_tile_has_dma(self):
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                       precision=0, is_first_k=1, is_last_k=1)
                op.attributes["l1.weight_addr"] = IntegerAttr.get(
                    IntegerAttr.get(type(layout.weight_start), layout.weight_start).__class__.__mro__[0],
                    layout.weight_start)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        # 顺序: dma_load_weight → dma_wait_high → tiled_gemm
        assert DmaLoadWeightOp.OPERATION_NAME in names
        assert DmaWaitHighOp.OPERATION_NAME in names
        dma_idx = names.index(DmaLoadWeightOp.OPERATION_NAME)
        wait_idx = names.index(DmaWaitHighOp.OPERATION_NAME)
        gemm_idx = names.index(TiledGemmOp.OPERATION_NAME)
        assert dma_idx < wait_idx < gemm_idx


class TestTwoTilePipeline:
    """2 K 块: 冷启动 + 流水"""

    def test_has_prefetch_and_swap(self):
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        layout = L1Layout()
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                # 模拟 TileExpansion 的输出: 2 个 TiledGemmOp
                TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=511,
                                  precision=0, is_first_k=1, is_last_k=0)
                TiledGemmOp.build(m_offset=0, k_offset=511, m_size=8, k_size=385,
                                  precision=0, is_first_k=0, is_last_k=1)
        result = dma_insertion_pass(mod, layout)
        names = _names(result)
        assert DmaLoadWeightOp.OPERATION_NAME in names
        assert DmaPrefetchHighOp.OPERATION_NAME in names
        assert SwapBufferHighOp.OPERATION_NAME in names
        assert names.count(DmaWaitHighOp.OPERATION_NAME) >= 2


class TestNonGemmPassthrough:
    """非 gemm ops 不插入 DMA"""

    def test_elementwise_no_dma(self):
        from pllu_compiler.passes.dma_insertion import dma_insertion_pass
        from pllu_compiler.core.l1_layout import L1Layout
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("add")
        result = dma_insertion_pass(mod, L1Layout())
        names = _names(result)
        assert DmaLoadWeightOp.OPERATION_NAME not in names
```

- [ ] **Step 3: 运行测试确认失败**

Run: `python -m pytest compiler/tests/pytest/test_dma_insertion.py -v`
Expected: FAIL

- [ ] **Step 4: 实现 DmaInsertion pass**

```python
# compiler/python/pllu_compiler/passes/dma_insertion.py
"""Pass 4: DmaInsertion — 在 tiled_gemm 前插入 DMA ops，安排双缓冲流水

输入: 带 l1.* 地址的 PlluHigh Module
输出: 插入 DMA/swap_buffer ops 后的 PlluHigh Module

流水模型:
  冷启动: dma_load → dma_wait → mac[0]
  流水:   dma_prefetch[i+1] + mac[i] → dma_wait → swap → mac[i+1]
"""
from mlir.ir import Module, InsertionPoint, IntegerAttr

from pllu.dialects.pllu_high import (
    TiledGemmOp, SwapBufferHighOp,
    DmaLoadWeightOp, DmaPrefetchHighOp, DmaWaitHighOp,
)
from pllu_compiler.core.l1_layout import L1Layout, _WEIGHT_BYTES_PER_K
from pllu_compiler.core.data_transfer import DramToL1Transfer


def _get_l1_attr(op, name: str) -> int:
    key = f"l1.{name}"
    if key in op.attributes:
        return IntegerAttr(op.attributes[key]).value
    return 0


def dma_insertion_pass(module: Module, layout: L1Layout | None = None) -> Module:
    """遍历 module，在连续 TiledGemmOp 序列前插入 DMA 流水"""
    if layout is None:
        layout = L1Layout()

    transfer = DramToL1Transfer()

    # 收集连续的 TiledGemmOp 分组（同一投影的 K 块序列）
    ops = list(module.body.operations)
    groups = []
    current_group = []
    for op in ops:
        if TiledGemmOp.isa(op):
            current_group.append(op)
            if TiledGemmOp.is_last_k(op) == 1:
                groups.append(current_group)
                current_group = []
        else:
            if current_group:
                groups.append(current_group)
                current_group = []
    if current_group:
        groups.append(current_group)

    # 为每组插入 DMA 流水
    for group in groups:
        if not group:
            continue
        first_op = group[0]
        ip = InsertionPoint(first_op)
        weight_addr = layout.weight_start
        base_sel = 0  # WEIGHT

        if len(group) == 1:
            # 单块: 同步 DMA
            precision = TiledGemmOp.precision(first_op)
            k_size = TiledGemmOp.k_size(first_op)
            wbpk = _WEIGHT_BYTES_PER_K[precision]
            size = k_size * wbpk
            k_offset = TiledGemmOp.k_offset(first_op)
            src_offset = k_offset * wbpk
            transfer.emit_load(ip, src_offset, weight_addr, size, base_sel)
            transfer.emit_wait(ip)
        else:
            # 多块: 冷启动 + 流水
            precision = TiledGemmOp.precision(first_op)
            wbpk = _WEIGHT_BYTES_PER_K[precision]

            # 冷启动第一块
            k_size_0 = TiledGemmOp.k_size(first_op)
            src_0 = TiledGemmOp.k_offset(first_op) * wbpk
            transfer.emit_load(ip, src_0, weight_addr, k_size_0 * wbpk, base_sel)
            transfer.emit_wait(ip)

            # 为后续块插入 prefetch + swap
            for i in range(1, len(group)):
                next_op = group[i]
                next_ip = InsertionPoint(next_op)
                k_size_next = TiledGemmOp.k_size(next_op)
                src_next = TiledGemmOp.k_offset(next_op) * wbpk
                # 在当前块 MAC 之前发起预取
                transfer.emit_prefetch(ip, src_next, weight_addr,
                                       k_size_next * wbpk, base_sel)
                # 当前块 MAC 之后等待预取 + swap
                # 插入到下一块之前
                transfer.emit_wait(next_ip)
                with next_ip:
                    SwapBufferHighOp.build()
                ip = InsertionPoint(next_op)

    return module
```

- [ ] **Step 5: 运行测试确认通过**

Run: `python -m pytest compiler/tests/pytest/test_dma_insertion.py -v`
Expected: ALL PASS

- [ ] **Step 6: 提交**

```bash
git add compiler/python/pllu_compiler/core/data_transfer.py \
    compiler/python/pllu_compiler/passes/dma_insertion.py \
    compiler/tests/pytest/test_dma_insertion.py
git commit -m "feat(compiler): DmaInsertion pass — 双缓冲 DMA 流水"
```

---

## Chunk 4: OpLowering 与集成

### Task 7: OpLowering Pass

**Files:**
- Create: `compiler/python/pllu_compiler/passes/op_lowering.py`
- Test: `compiler/tests/pytest/test_op_lowering.py`

- [ ] **Step 1: 写 OpLowering 失败测试**

```python
# compiler/tests/pytest/test_op_lowering.py
"""OpLowering pass 测试 — PlluHigh ops → PlluLow ops"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module, IntegerAttr, IntegerType
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import (
    TiledGemmOp, TileLoopOp, DmaLoadWeightOp, DmaWaitHighOp,
    DmaPrefetchHighOp, SwapBufferHighOp, StoreTileResultOp,
    ElementwiseOp, ActivationOp, SoftmaxOp, RmsNormOp,
    BarrierHighOp, ReduceHighOp,
)
from pllu.dialects.pllu_low import (
    MacConfigOp, MacStartOp, MacSetScaleOp, LoadImmOp,
    LoopStartOp, LoopEndOp, DmaReqOp, DmaWaitOp, SwapBufferOp,
    VecOpOp, SetLutOp, LutExecOp, ReduceOpOp, BarrierOp,
)


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _names(module):
    return [str(op.name) for op in module.body.operations]


class TestTiledGemmLowering:
    """TiledGemmOp → MAC 指令序列"""

    def test_first_and_last_k(self):
        """单块: mac_config(no accum, dequant) + mac_set_scale + load_imm*2 + mac_start"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = TiledGemmOp.build(m_offset=0, k_offset=0, m_size=8, k_size=64,
                                       precision=0, is_first_k=1, is_last_k=1)
                op.attributes["l1.weight_addr"] = _i32_attr(0x2000)
                op.attributes["l1.activation_addr"] = _i32_attr(0x1000)
                op.attributes["l1.output_addr"] = _i32_attr(0x0000)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert MacConfigOp.OPERATION_NAME in names
        assert MacStartOp.OPERATION_NAME in names
        # dequant 时需要 mac_set_scale
        assert MacSetScaleOp.OPERATION_NAME in names

    def test_middle_k_accumulate(self):
        """中间块: mac_config(accum=1, no dequant)"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                op = TiledGemmOp.build(m_offset=0, k_offset=511, m_size=8, k_size=385,
                                       precision=0, is_first_k=0, is_last_k=0)
                op.attributes["l1.weight_addr"] = _i32_attr(0x2000)
                op.attributes["l1.activation_addr"] = _i32_attr(0x1000)
                op.attributes["l1.output_addr"] = _i32_attr(0x0000)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert MacConfigOp.OPERATION_NAME in names
        assert MacSetScaleOp.OPERATION_NAME not in names


class TestTileLoopLowering:
    """TileLoopOp → loop_start/loop_end"""

    def test_loop_lowering(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                TileLoopOp.build(dim="k", count=3, tile_size=511, remainder=256)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoopStartOp.OPERATION_NAME in names
        # loop_start imm = count (仿真器语义)
        ls = next(op for op in result.body.operations if LoopStartOp.isa(op))
        assert LoopStartOp.imm(ls) == 3


class TestDmaLowering:
    """DMA ops → PlluLow DMA 指令"""

    def test_dma_load_weight(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaLoadWeightOp.build(src_offset=0, dst_addr=0x2000, size=16352, base_sel=0)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoadImmOp.OPERATION_NAME in names
        assert DmaReqOp.OPERATION_NAME in names

    def test_dma_wait(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                DmaWaitHighOp.build()
        result = op_lowering_pass(mod)
        names = _names(result)
        assert DmaWaitOp.OPERATION_NAME in names

    def test_swap_buffer(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                SwapBufferHighOp.build()
        result = op_lowering_pass(mod)
        names = _names(result)
        assert SwapBufferOp.OPERATION_NAME in names


class TestExistingOpsLowering:
    """现有 ops 映射正确性（迁移自旧 lowering）"""

    def test_elementwise_add(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                ElementwiseOp.build("add")
        result = op_lowering_pass(mod)
        assert VecOpOp.OPERATION_NAME in _names(result)

    def test_barrier(self):
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                BarrierHighOp.build(15)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert BarrierOp.OPERATION_NAME in names
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest compiler/tests/pytest/test_op_lowering.py -v`
Expected: FAIL

- [ ] **Step 3: 实现 OpLowering pass**

```python
# compiler/python/pllu_compiler/passes/op_lowering.py
"""Pass 5: OpLowering — PlluHigh ops → PlluLow ops 1:1 映射

输入: 完全展开的 PlluHigh Module (含 DMA/tile_loop 等)
输出: PlluLow Module

此 pass 是纯机械翻译，所有分块/地址/DMA 决策已由前 4 个 pass 完成。
"""
from mlir.ir import Module, InsertionPoint, IntegerAttr, IntegerType

from pllu.dialects import pllu_high as hi
from pllu.dialects import pllu_low as lo


def _i32_attr(val):
    return IntegerAttr.get(IntegerType.get_signless(32), int(val))


def _get_i32(op, name, default=0):
    try:
        return IntegerAttr(op.attributes[name]).value
    except (KeyError, IndexError):
        return default


def _get_l1(op, name, default=0):
    return _get_i32(op, f"l1.{name}", default)


# ── 精度编码 ──────────────────────────────────────────
_PRECISION_TO_MAC_IMM = {0: 0, 1: 1, 2: 2}  # W4A4/W4A8/FP16

# ── 逐元素 op code ──────────────────────────────────────
_ELEM_OP_CODE = {
    "add": 0, "sub": 1, "mul": 2, "max": 3, "min": 4,
    "abs": 5, "neg": 6, "relu": 7, "sigmoid_approx": 8,
    "tanh_approx": 9, "rsqrt_approx": 10, "exp_approx": 11,
    "log_approx": 12, "recip": 13, "negf": 14, "clamp": 15,
}

# ── Reduce op 编码 ────────────────────────────────────
_REDUCE_OP_CODE = {"sum": 0, "max": 1, "argmax": 2, "prefix_scan": 3}

# ── LUT slot 映射 ─────────────────────────────────────
_LUT_SLOT = {"silu": 9, "gelu": 9, "sigmoid": 9, "exp": 9, "rsqrt": 9, "recip": 9}


def _lower_tiled_gemm(op, ip):
    """TiledGemmOp → mac_config + [mac_set_scale] + load_imm + mac_start"""
    precision = hi.TiledGemmOp.precision(op)
    is_first_k = hi.TiledGemmOp.is_first_k(op)
    is_last_k = hi.TiledGemmOp.is_last_k(op)
    k_size = hi.TiledGemmOp.k_size(op)
    weight_addr = _get_l1(op, "weight_addr")
    act_addr = _get_l1(op, "activation_addr")

    # mac_config: [1:0]=precision, [2]=accum(续累加), [4]=dequant
    mac_imm = _PRECISION_TO_MAC_IMM[precision]
    if not is_first_k:
        mac_imm |= (1 << 2)  # 续累加
    if is_last_k:
        mac_imm |= (1 << 4)  # dequant 输出

    with ip:
        lo.MacConfigOp.build(mac_imm)
        if is_last_k:
            # dequant 前设置 scale — scale 寄存器由之前的 load_imm 准备
            lo.MacSetScaleOp.build(12)  # R12 = scale 地址
        lo.LoadImmOp.build(8, weight_addr >> 4)
        lo.LoadImmOp.build(9, act_addr >> 4)
        lo.MacStartOp.build(8, 9, k_size)


def _lower_tile_loop(op, ip):
    """TileLoopOp → loop_start (loop_end 由 TileLoopEndOp 生成)"""
    count = hi.TileLoopOp.count(op)
    with ip:
        lo.LoopStartOp.build(count)


def _lower_tile_loop_end(op, ip):
    """TileLoopEndOp → loop_end"""
    with ip:
        lo.LoopEndOp.build()


def _lower_dma_load_weight(op, ip):
    """DmaLoadWeightOp → load_imm + dma_req"""
    src_offset = hi.DmaLoadWeightOp.src_offset(op)
    dst_addr = hi.DmaLoadWeightOp.dst_addr(op)
    size = hi.DmaLoadWeightOp.size(op)
    base_sel = hi.DmaLoadWeightOp.base_sel(op)
    length_units = size // 16  # DMA 长度单位为 16B
    direction = 0  # DRAM → L1
    dma_imm = (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)
    with ip:
        lo.LoadImmOp.build(3, src_offset >> 4)
        lo.LoadImmOp.build(4, dst_addr >> 4)
        lo.DmaReqOp.build(3, 4, dma_imm)


def _lower_dma_prefetch(op, ip):
    """DmaPrefetchHighOp → 同 dma_load（硬件双缓冲自动映射）"""
    src_offset = hi.DmaPrefetchHighOp.src_offset(op)
    dst_addr = hi.DmaPrefetchHighOp.dst_addr(op)
    size = hi.DmaPrefetchHighOp.size(op)
    base_sel = hi.DmaPrefetchHighOp.base_sel(op)
    length_units = size // 16
    direction = 0
    dma_imm = (length_units & 0x3FF) | ((base_sel & 0x3) << 10) | ((direction & 0x3) << 12)
    with ip:
        lo.LoadImmOp.build(3, src_offset >> 4)
        lo.LoadImmOp.build(4, dst_addr >> 4)
        lo.DmaReqOp.build(3, 4, dma_imm)


def _lower_elementwise(op, ip):
    """ElementwiseOp → vec_op"""
    elem_op = hi.ElementwiseOp.op_name(op)  # 注意: getter 是 op_name 不是 op
    op_code = _ELEM_OP_CODE.get(elem_op, 0)
    with ip:
        lo.VecOpOp.build(5, 3, 4, op_code)


def _lower_activation(op, ip):
    """ActivationOp → set_lut + lut_exec"""
    func_name = hi.ActivationOp.func_name(op)
    lut_slot = _LUT_SLOT.get(func_name, 9)
    with ip:
        lo.SetLutOp.build(lut_slot, 256)
        lo.LutExecOp.build(10, 5, 8)


def _lower_barrier(op, ip):
    """BarrierHighOp → barrier"""
    mask = hi.BarrierHighOp.mask(op)
    with ip:
        lo.BarrierOp.build(mask)


def _lower_reduce(op, ip):
    """ReduceHighOp → reduce_op"""
    reduce_op_name = hi.ReduceHighOp.op_name(op)  # 注意: getter 是 op_name
    length = hi.ReduceHighOp.length(op)
    op_code = _REDUCE_OP_CODE.get(reduce_op_name, 0)
    reduce_imm = (op_code & 0x7) | ((length & 0xF) << 3)
    with ip:
        lo.ReduceOpOp.build(6, 5, reduce_imm)


# ── 简单 lowering 辅助 ──────────────────────────────────

def _lower_simple(builder_fn):
    """为只需单条 PlluLow 指令的 op 创建 lowering 函数"""
    def _lower(op, ip):
        with ip:
            builder_fn(op)
    return _lower


def _lower_store_tile_result(op, ip):
    """StoreTileResultOp → L1→L2 DMA 写回当前 M 块结果"""
    src_addr = _get_l1(op, "src_addr")
    dst_offset = hi.StoreTileResultOp.m_offset(op)
    size = hi.StoreTileResultOp.size(op) * 2  # FP16 = 2 bytes per element
    length_units = max(1, size // 16)
    direction = 3  # L1 → L2
    dma_imm = (length_units & 0x3FF) | ((1 & 0x3) << 10) | ((direction & 0x3) << 12)
    with ip:
        lo.LoadImmOp.build(3, src_addr >> 4)
        lo.LoadImmOp.build(4, dst_offset)
        lo.DmaReqOp.build(3, 4, dma_imm)
        lo.DmaWaitOp.build()


def _lower_layer_loop(op, ip):
    """LayerLoopOp → loop_start + loop_end (层循环，body 已在 IR 中)"""
    num_layers = hi.LayerLoopOp.num_layers(op)
    with ip:
        lo.LoopStartOp.build(num_layers)
        # loop_end 由现有 IR 结构中配对的 ops 生成
        # 对于 LayerLoop，loop_end 在 IR 末尾由 program_assembler 添加


# ── 主要 dispatch 表 ────────────────────────────────────
# 注意: 此处只列出新增和关键 ops。
# 实现时需从旧 lowering.py 的 _lower_single_op() 移植全部 25 种映射:
#   softmax(7条), rms_norm(5条), layer_norm(5条), rope(6条),
#   attention(完整展开), ffn(完整展开), all_gather, cond_branch, etc.

_LOWERING_MAP = {
    # 新增 tiling/DMA ops
    hi.TiledGemmOp.OPERATION_NAME: _lower_tiled_gemm,
    hi.TileLoopOp.OPERATION_NAME: _lower_tile_loop,
    hi.TileLoopEndOp.OPERATION_NAME: _lower_tile_loop_end,
    hi.DmaLoadWeightOp.OPERATION_NAME: _lower_dma_load_weight,
    hi.DmaPrefetchHighOp.OPERATION_NAME: _lower_dma_prefetch,
    hi.DmaWaitHighOp.OPERATION_NAME: _lower_simple(lambda op: lo.DmaWaitOp.build()),
    hi.SwapBufferHighOp.OPERATION_NAME: _lower_simple(lambda op: lo.SwapBufferOp.build()),
    hi.StoreTileResultOp.OPERATION_NAME: _lower_store_tile_result,
    # 现有 ops（从旧 lowering.py 移植）
    hi.ElementwiseOp.OPERATION_NAME: _lower_elementwise,
    hi.ActivationOp.OPERATION_NAME: _lower_activation,
    hi.BarrierHighOp.OPERATION_NAME: _lower_barrier,
    hi.ReduceHighOp.OPERATION_NAME: _lower_reduce,
    # LayerLoopOp 需要专用函数（loop_start + loop_end 包裹但无循环体 ops）
    hi.LayerLoopOp.OPERATION_NAME: lambda op, ip: _lower_layer_loop(op, ip),
    # SoftmaxOp, RmsNormOp, LayerNormOp, RopeOp, AttentionOp, FfnOp 等
    # → 从旧 _lower_single_op() 逐个移植，每移植一个写对应测试
}


def _get_lowerable_ops(module):
    """收集所有需要 lowering 的 ops，处理 func.FuncOp 包装"""
    result = []
    for op in module.body.operations:
        if str(op.name) == "func.func" and len(op.regions) > 0:
            result.extend(list(op.regions[0].blocks[0].operations))
        else:
            result.append(op)
    return result


def op_lowering_pass(module: Module) -> Module:
    """遍历 PlluHigh Module，将每个 op 映射为 PlluLow ops"""
    ops_to_lower = _get_lowerable_ops(module)

    for op in ops_to_lower:
        op_name = str(op.name)
        if op_name == "func.return":
            continue  # 保留 func.return
        lower_fn = _LOWERING_MAP.get(op_name)
        if lower_fn is not None:
            ip = InsertionPoint(op)
            lower_fn(op, ip)
            op.erase()
        else:
            import sys
            print(f"[op_lowering] 未处理的 op: {op_name}", file=sys.stderr)

    return module
```

注意：`_lower_simple` 辅助函数已直接集成到 `_LOWERING_MAP` 中。

- [ ] **Step 4: 运行测试确认通过**

Run: `python -m pytest compiler/tests/pytest/test_op_lowering.py -v`
Expected: ALL PASS

- [ ] **Step 5: 提交**

```bash
git add compiler/python/pllu_compiler/passes/op_lowering.py compiler/tests/pytest/test_op_lowering.py
git commit -m "feat(compiler): OpLowering pass — PlluHigh→PlluLow 映射"
```

---

### Task 8: Lowering Pipeline 组装 + compile_pipeline 集成

**Files:**
- Create: `compiler/python/pllu_compiler/passes/lowering_pipeline.py`
- Modify: `compiler/python/pllu_compiler/passes/compile_pipeline.py:50-98`
- Test: `compiler/tests/pytest/test_lowering_pipeline.py`

- [ ] **Step 1: 写 lowering_pipeline 失败测试**

```python
# compiler/tests/pytest/test_lowering_pipeline.py
"""Lowering Pipeline 集成测试 — 完整 5 pass 流水线"""
import pytest
from mlir.ir import Context, Location, InsertionPoint, Module
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import GemmOp, ElementwiseOp, BarrierHighOp
from pllu.dialects.pllu_low import (
    MacConfigOp, MacStartOp, DmaReqOp, DmaWaitOp,
    LoopStartOp, VecOpOp, BarrierOp,
)


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def _names(module):
    return [str(op.name) for op in module.body.operations]


class TestFullPipeline:
    """完整 5 pass 流水线"""

    def test_small_gemm_pipeline(self):
        """小 gemm (K=64, M=8): 不分块，但有 DMA"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        names = _names(result)
        # 有 DMA + MAC 指令
        assert any(n.startswith("pllu_low.") for n in names)
        assert DmaReqOp.OPERATION_NAME in names
        assert MacStartOp.OPERATION_NAME in names

    def test_large_gemm_pipeline(self):
        """大 gemm (K=896, M=14): K分块+M分块+DMA流水"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=14, k=896, n=1, precision=0)
        result = run_lowering_pipeline(mod)
        names = _names(result)
        # 有多个 MAC 调用 (M=2 × K=2 = 4)
        assert names.count(MacStartOp.OPERATION_NAME) >= 4
        # 有 DMA 指令
        assert DmaReqOp.OPERATION_NAME in names

    def test_mixed_ops_pipeline(self):
        """混合 ops: gemm + elementwise + barrier"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=8, k=64, n=1, precision=0)
                ElementwiseOp.build("add")
                BarrierHighOp.build(0)
        result = run_lowering_pipeline(mod)
        names = _names(result)
        assert MacStartOp.OPERATION_NAME in names
        assert VecOpOp.OPERATION_NAME in names
        assert BarrierOp.OPERATION_NAME in names

    @pytest.mark.parametrize("hidden_dim,precision", [
        (256, 0),     # tiny W4A4
        (896, 0),     # Qwen 0.5B W4A4
        (4096, 0),    # Llama 7B W4A4
        (4096, 2),    # Llama 7B FP16
    ])
    def test_various_configs_no_crash(self, hidden_dim, precision):
        """不同模型配置都能通过 pipeline 不崩溃"""
        from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
        local_dim = hidden_dim // 64  # 64 PLLUs
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=local_dim, k=hidden_dim, n=1, precision=precision)
        result = run_lowering_pipeline(mod)
        names = _names(result)
        assert len(names) > 0
        assert all(n.startswith("pllu_low.") for n in names)
```

- [ ] **Step 2: 运行测试确认失败**

Run: `python -m pytest compiler/tests/pytest/test_lowering_pipeline.py -v`
Expected: FAIL

- [ ] **Step 3: 实现 lowering_pipeline.py**

```python
# compiler/python/pllu_compiler/passes/lowering_pipeline.py
"""Lowering Pipeline — 5 pass 组装

PlluHigh Module → TileAnalysis → TileExpansion → L1Allocation
→ DmaInsertion → OpLowering → PlluLow Module
"""
from mlir.ir import Module

from pllu_compiler.core.l1_layout import L1Layout
from pllu_compiler.passes.tile_analysis import tile_analysis_pass
from pllu_compiler.passes.tile_expansion import tile_expansion_pass
from pllu_compiler.passes.l1_allocation import l1_allocation_pass
from pllu_compiler.passes.dma_insertion import dma_insertion_pass
from pllu_compiler.passes.op_lowering import op_lowering_pass


def run_lowering_pipeline(
    module: Module,
    layout: L1Layout | None = None,
) -> Module:
    """执行完整 5 pass lowering pipeline"""
    if layout is None:
        layout = L1Layout()

    module = tile_analysis_pass(module, layout)
    module = tile_expansion_pass(module)
    module = l1_allocation_pass(module, layout)
    module = dma_insertion_pass(module, layout)
    module = op_lowering_pass(module)

    return module
```

- [ ] **Step 4: 运行测试确认通过**

Run: `python -m pytest compiler/tests/pytest/test_lowering_pipeline.py -v`
Expected: ALL PASS

- [ ] **Step 5: 集成到 compile_pipeline.py**

修改 `compiler/python/pllu_compiler/passes/compile_pipeline.py`，在 `_run_high_pipeline` 中添加 `use_new_lowering` 参数：

```python
# 在 import 区域添加:
from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline

# 修改 _run_high_pipeline 签名和 lowering 调用:
def _run_high_pipeline(
    high_module,
    output_path: Path,
    model_name: str,
    quant_type: int,
    prefill_decode_mode: str,
    use_new_lowering: bool = False,  # 迁移阶段 1-2 默认 False; 阶段 3 切换为 True
) -> CompilerModel:
    # ...
    high_module = fuse_operators_module(high_module)
    high_module = specialize_prefill_decode_module(high_module, mode=mode)

    # --- Lowering ---
    if use_new_lowering:
        module = run_lowering_pipeline(high_module)
    else:
        module = lowering_module(high_module)

    module = peephole_module(module)
    # ...
```

对应修改 `compile_high_ir_to_pllu` 和 `compile_high_module_to_pllu` 的签名，透传 `use_new_lowering`。

- [ ] **Step 6: 运行现有测试确认无回归**

Run: `python -m pytest compiler/tests/pytest/test_lowering.py -v`
Expected: ALL PASS (默认 use_new_lowering=False，走旧路径)

- [ ] **Step 7: 提交**

```bash
git add compiler/python/pllu_compiler/passes/lowering_pipeline.py \
    compiler/python/pllu_compiler/passes/compile_pipeline.py \
    compiler/tests/pytest/test_lowering_pipeline.py
git commit -m "feat(compiler): lowering pipeline 组装 + compile_pipeline 集成"
```

---

### Task 9: 现有测试全量回归

- [ ] **Step 1: 运行全量编译器测试**

Run: `python -m pytest compiler/tests/pytest/ -v`
Expected: ALL PASS, 0 failures

- [ ] **Step 2: 运行全量仿真器测试**

Run: `python -m pytest sim/test/ -v`
Expected: ALL PASS

- [ ] **Step 3: 提交 PROGRESS.md 更新**

更新 PROGRESS.md 反映当前进度：新 lowering pipeline 5 pass 实现完成，新旧路径共存。
