# 通用 Attention 编译路径 Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 让编译器后端通过符号维度 + 动态循环通用机制支持 attention matmul，不引入算法特定逻辑。

**Architecture:** GemmOp 新增 m_symbolic/k_symbolic 可选属性，SoftmaxOp 新增 length_symbolic。tile_expansion 对符号维度生成 CMP_R + BRANCH_IF 动态循环。Frontend（torch-mlir importer）保留 SDPA 语义并展开为带符号维度的 PlluHigh IR。

**Tech Stack:** Python 3.11, numpy, MLIR (pllu dialects), transformers (tokenizer), pytest

**Spec:** `docs/superpowers/specs/2026-03-24-generic-attention-compilation-design.md`

**Test environment:**
```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -m pytest sim/test/ compiler/tests/pytest/ -v  # 2070 tests baseline
```

---

## File Structure

### Modified Files

| File | Changes |
|------|---------|
| `compiler/python/pllu/dialects/pllu_high.py` | GemmOp +m_symbolic/k_symbolic, SoftmaxOp +length_symbolic |
| `compiler/python/pllu_compiler/passes/tile_analysis.py` | 传递 symbolic attrs 到 tile attrs |
| `compiler/python/pllu_compiler/passes/tile_expansion.py` | symbolic > 0 → 标记 TiledGemmOp 携带 symbolic_reg |
| `compiler/python/pllu_compiler/passes/op_lowering.py` | symbolic_reg → CMP_R + BRANCH_IF 动态循环 |
| `compiler/python/pllu_compiler/frontend/torch_mlir_importer.py` | SDPA 保留/检测 + 展开为 PlluHigh |
| `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py` | model_config 参数传递 |
| `scripts/compile_model.py` | Qwen 7 投影 + 新 lowering pipeline 使用 num_pllus |
| `scripts/run_inference.py` | KV cache L2 初始化 + attention 数据流 |

### Test Files

| File | Content |
|------|---------|
| `compiler/tests/pytest/test_dialect_bindings.py` | symbolic 属性 roundtrip |
| `compiler/tests/pytest/test_tile_expansion.py` | 动态循环生成 |
| `compiler/tests/pytest/test_op_lowering.py` | CMP_R + BRANCH_IF 指令验证 |
| `compiler/tests/pytest/test_symbolic_gemm.py` (new) | 符号维度 GemmOp 端到端编译 |

---

## Chunk 1: 符号维度 IR + 后端动态循环

### Task 1.1: GemmOp m_symbolic / k_symbolic 属性

**Files:**
- Modify: `compiler/python/pllu/dialects/pllu_high.py`
- Test: `compiler/tests/pytest/test_dialect_bindings.py`

- [ ] **Step 1: Write test**

```python
# Add to TestPlluHighBindings in test_dialect_bindings.py
def test_gemm_symbolic_defaults(self):
    """GemmOp symbolic 属性默认为 0"""
    from pllu.dialects.pllu_high import GemmOp
    ctx = make_ctx()
    with ctx, Location.unknown():
        op = GemmOp.build(m=1, k=64, n=8, precision=2)
        assert GemmOp.m_symbolic(op) == 0
        assert GemmOp.k_symbolic(op) == 0

def test_gemm_m_symbolic(self):
    """GemmOp m_symbolic 属性读写"""
    from pllu.dialects.pllu_high import GemmOp
    ctx = make_ctx()
    with ctx, Location.unknown():
        op = GemmOp.build(m=512, k=64, n=1, precision=2, m_symbolic=2)
        assert GemmOp.m(op) == 512
        assert GemmOp.m_symbolic(op) == 2
        assert GemmOp.k_symbolic(op) == 0

def test_gemm_k_symbolic(self):
    """GemmOp k_symbolic 属性读写"""
    from pllu.dialects.pllu_high import GemmOp
    ctx = make_ctx()
    with ctx, Location.unknown():
        op = GemmOp.build(m=1, k=512, n=64, precision=2, k_symbolic=2)
        assert GemmOp.k_symbolic(op) == 2
        assert GemmOp.m_symbolic(op) == 0
```

- [ ] **Step 2: Run test, verify FAIL**

Run: `python -m pytest compiler/tests/pytest/test_dialect_bindings.py::TestPlluHighBindings::test_gemm_symbolic_defaults -v`

- [ ] **Step 3: Implement**

Modify `GemmOp.build()` to accept optional `m_symbolic=0, k_symbolic=0` kwargs:

```python
class GemmOp:
    OPERATION_NAME = "pllu_high.gemm"

    @staticmethod
    def build(m, k, n, precision, m_symbolic=0, k_symbolic=0):
        return Operation.create(
            GemmOp.OPERATION_NAME,
            attributes={
                "m": _i32_attr(m),
                "k": _i32_attr(k),
                "n": _i32_attr(n),
                "precision": _i32_attr(precision),
                "m_symbolic": _i32_attr(m_symbolic),
                "k_symbolic": _i32_attr(k_symbolic),
            },
        )

    @staticmethod
    def m_symbolic(op) -> int:
        return _get_i32(op, "m_symbolic")

    @staticmethod
    def k_symbolic(op) -> int:
        return _get_i32(op, "k_symbolic")
```

- [ ] **Step 4: Run test, verify PASS**
- [ ] **Step 5: Run full test suite, verify no regressions** (2070+ passed)
- [ ] **Step 6: Commit**

```bash
git add compiler/python/pllu/dialects/pllu_high.py compiler/tests/pytest/test_dialect_bindings.py
git commit -m "feat(ir): GemmOp m_symbolic/k_symbolic — 符号维度支持"
```

---

### Task 1.2: SoftmaxOp length_symbolic 属性

**Files:**
- Modify: `compiler/python/pllu/dialects/pllu_high.py`
- Test: `compiler/tests/pytest/test_dialect_bindings.py`

- [ ] **Step 1: Write test**

```python
def test_softmax_length_symbolic_default(self):
    """SoftmaxOp length_symbolic 默认 0"""
    from pllu.dialects.pllu_high import SoftmaxOp
    ctx = make_ctx()
    with ctx, Location.unknown():
        op = SoftmaxOp.build()
        assert SoftmaxOp.length_symbolic(op) == 0

def test_softmax_length_symbolic(self):
    """SoftmaxOp length_symbolic 读写"""
    from pllu.dialects.pllu_high import SoftmaxOp
    ctx = make_ctx()
    with ctx, Location.unknown():
        op = SoftmaxOp.build(length_symbolic=2)
        assert SoftmaxOp.length_symbolic(op) == 2
```

- [ ] **Step 2: Run test, verify FAIL**
- [ ] **Step 3: Implement**

```python
class SoftmaxOp:
    OPERATION_NAME = "pllu_high.softmax"

    @staticmethod
    def build(length_symbolic=0):
        return Operation.create(
            SoftmaxOp.OPERATION_NAME,
            attributes={"length_symbolic": _i32_attr(length_symbolic)},
        )

    @staticmethod
    def length_symbolic(op) -> int:
        return _get_i32(op, "length_symbolic")
```

- [ ] **Step 4: Run test, verify PASS**
- [ ] **Step 5: Run full test suite** (SoftmaxOp.build() 无参调用兼容)
- [ ] **Step 6: Commit**

```bash
git commit -m "feat(ir): SoftmaxOp length_symbolic — 动态长度支持"
```

---

### Task 1.3: tile_analysis 传递 symbolic 属性

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/tile_analysis.py`
- Test: `compiler/tests/pytest/test_tile_expansion.py` (add symbolic tile attr test)

- [ ] **Step 1: Write test**

```python
# Add to TestPerPlluMTiling or new class in test_tile_expansion.py
class TestSymbolicTileAttrs:
    def test_k_symbolic_propagated(self):
        """tile_analysis 传递 k_symbolic 到 tile attrs"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=1, k=512, n=64, precision=2, k_symbolic=2)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert IntegerAttr(op.attributes["tile.k_symbolic"]).value == 2
        assert IntegerAttr(op.attributes["tile.m_symbolic"]).value == 0

    def test_m_symbolic_propagated(self):
        """tile_analysis 传递 m_symbolic 到 tile attrs"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=512, k=64, n=1, precision=2, m_symbolic=2)
        result = tile_analysis_pass(mod)
        op = list(result.body.operations)[0]
        assert IntegerAttr(op.attributes["tile.m_symbolic"]).value == 2
```

- [ ] **Step 2: Run test, verify FAIL**
- [ ] **Step 3: Implement**

In `tile_analysis.py` `_attach_tile_attrs()`, add after existing tile attrs:

```python
# 传递 symbolic 属性 (0 = 静态, >0 = 寄存器号)
m_sym = GemmOp.m_symbolic(op) if hasattr(GemmOp, 'm_symbolic') else 0
k_sym = GemmOp.k_symbolic(op) if hasattr(GemmOp, 'k_symbolic') else 0
op.attributes["tile.m_symbolic"] = _i32_attr(m_sym)
op.attributes["tile.k_symbolic"] = _i32_attr(k_sym)
```

- [ ] **Step 4: Run test, verify PASS**
- [ ] **Step 5: Full regression**
- [ ] **Step 6: Commit**

```bash
git commit -m "feat(tile): tile_analysis 传递 m_symbolic/k_symbolic 到 tile attrs"
```

---

### Task 1.4: tile_expansion 动态循环支持

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/tile_expansion.py`
- Test: `compiler/tests/pytest/test_tile_expansion.py`

- [ ] **Step 1: Write test**

```python
class TestSymbolicExpansion:
    def test_k_symbolic_no_tile_loop(self):
        """k_symbolic > 0 时不生成 TileLoopOp(dim=k)，TiledGemmOp 携带 symbolic_reg"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=1, k=512, n=64, precision=2, k_symbolic=2)
        mod = tile_analysis_pass(mod)
        mod = tile_expansion_pass(mod)
        names = [str(op.name) for op in mod.body.operations]
        # 不应有 K 维 TileLoopOp
        k_loops = [op for op in mod.body.operations
                   if TileLoopOp.isa(op) and TileLoopOp.dim(op) == "k"]
        assert len(k_loops) == 0
        # TiledGemmOp 应有 symbolic_reg 属性
        gemms = [op for op in mod.body.operations if TiledGemmOp.isa(op)]
        assert len(gemms) >= 1
        assert IntegerAttr(gemms[0].attributes["symbolic_reg"]).value == 2

    def test_static_gemm_unchanged(self):
        """k_symbolic=0 的 GemmOp 行为不变"""
        from pllu_compiler.passes.tile_analysis import tile_analysis_pass
        from pllu_compiler.passes.tile_expansion import tile_expansion_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            with InsertionPoint(mod.body):
                GemmOp.build(m=1, k=512, n=64, precision=2)  # 无 symbolic
        mod = tile_analysis_pass(mod)
        mod = tile_expansion_pass(mod)
        names = [str(op.name) for op in mod.body.operations]
        gemms = [op for op in mod.body.operations if TiledGemmOp.isa(op)]
        # 不应有 symbolic_reg
        for g in gemms:
            assert "symbolic_reg" not in g.attributes
```

- [ ] **Step 2: Run test, verify FAIL**
- [ ] **Step 3: Implement**

In `_expand_gemm()`, after reading tile attrs, check symbolic:

```python
k_symbolic = _get_tile_attr(op, "k_symbolic")
m_symbolic = _get_tile_attr(op, "m_symbolic")

# 如果 K 维是符号化的，生成单个 TiledGemmOp 带 symbolic_reg 标记
# 不展开为 prologue/loop/epilogue，op_lowering 会生成动态循环
if k_symbolic > 0:
    with ip:
        if m_tiles > 1:
            TileLoopOp.build(dim="m", count=m_tiles, tile_size=m_tile, remainder=m_remainder)
        gemm = TiledGemmOp.build(
            m_offset=0, k_offset=0,
            m_size=m_size_tpl, k_size=k_tile,
            precision=precision,
            is_first_k=1, is_last_k=1,
            proj_idx=proj_idx,
        )
        gemm.attributes["symbolic_reg"] = _i32_attr(k_symbolic)
        gemm.attributes["symbolic_dim"] = _str_attr("k")
        gemm.attributes["symbolic_max"] = _i32_attr(_get_tile_attr(op, "k_tiles"))
        if m_tiles > 1:
            readback_elems = m_tiles * m_tile
            StoreTileResultOp.build(m_offset=0, size=m_tile)
            end_op = TileLoopEndOp.build(dim="m")
            end_op.attributes["proj_idx"] = _i32_attr(proj_idx)
            end_op.attributes["readback_elems"] = _i32_attr(readback_elems)
    return  # 跳过正常 K 展开

# m_symbolic 类似处理
if m_symbolic > 0:
    with ip:
        gemm = TiledGemmOp.build(
            m_offset=0, k_offset=0,
            m_size=m_tile, k_size=k_remainder if k_tiles == 1 else k_tile,
            precision=precision,
            is_first_k=1, is_last_k=1,
            proj_idx=proj_idx,
        )
        gemm.attributes["symbolic_reg"] = _i32_attr(m_symbolic)
        gemm.attributes["symbolic_dim"] = _str_attr("m")
        gemm.attributes["symbolic_max"] = _i32_attr(m_tiles)
    return
```

注意：此处将 K 展开简化为单个 TiledGemmOp（is_first_k=1, is_last_k=1）+ symbolic_reg 标记。op_lowering 会根据 symbolic_reg 生成包含 DMA + MAC + 动态循环的完整序列。

- [ ] **Step 4: Run test, verify PASS**
- [ ] **Step 5: Full regression**
- [ ] **Step 6: Commit**

```bash
git commit -m "feat(tile): tile_expansion 符号维度 → symbolic_reg 标记 (不展开 K-loop)"
```

---

### Task 1.5: op_lowering 动态循环生成

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py`
- Test: `compiler/tests/pytest/test_op_lowering.py`

- [ ] **Step 1: Write test**

```python
class TestDynamicLoopLowering:
    def test_symbolic_gemm_generates_branch_if(self):
        """symbolic_reg TiledGemmOp → CMP_R + BRANCH_IF 动态循环"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            gemm = _make_gemm_op(ip, k_size=64, is_first_k=1, is_last_k=1)
            gemm.attributes["symbolic_reg"] = _i32_attr(2)
            gemm.attributes["symbolic_dim"] = _str_attr("k")
        result = op_lowering_pass(mod)
        names = _names(result)
        assert CmpROp.OPERATION_NAME in names
        assert BranchIfOp.OPERATION_NAME in names

    def test_symbolic_gemm_no_loop_start(self):
        """symbolic_reg 存在时不生成 LOOP_START"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            gemm = _make_gemm_op(ip, k_size=64, is_first_k=1, is_last_k=1)
            gemm.attributes["symbolic_reg"] = _i32_attr(2)
            gemm.attributes["symbolic_dim"] = _str_attr("k")
        result = op_lowering_pass(mod)
        names = _names(result)
        assert LoopStartOp.OPERATION_NAME not in names

    def test_non_symbolic_gemm_unchanged(self):
        """无 symbolic_reg 的 TiledGemmOp 行为不变"""
        from pllu_compiler.passes.op_lowering import op_lowering_pass
        with _make_ctx(), Location.unknown():
            mod = Module.create()
            ip = InsertionPoint(mod.body)
            _make_gemm_op(ip, k_size=64, is_first_k=1, is_last_k=1)
        result = op_lowering_pass(mod)
        names = _names(result)
        assert CmpROp.OPERATION_NAME not in names
        assert BranchIfOp.OPERATION_NAME not in names
```

- [ ] **Step 2: Run test, verify FAIL**
- [ ] **Step 3: Implement**

In `_lower_tiled_gemm()`, check for `symbolic_reg`:

```python
def _lower_tiled_gemm(op, ip):
    # ... 现有代码读取 precision, is_first_k, is_last_k 等 ...

    # 检查动态循环标记
    symbolic_reg = _get_i32(op, "symbolic_reg", 0)
    if symbolic_reg > 0:
        _lower_dynamic_gemm(op, ip, symbolic_reg)
        return

    # ... 现有静态 lowering 代码不变 ...
```

新增函数：

```python
def _lower_dynamic_gemm(op, ip, symbolic_reg):
    """符号维度 GemmOp → CMP_R + BRANCH_IF 动态循环

    R15 = 循环计数器, R{symbolic_reg} = 运行时上界
    循环体: DMA(L2→L1) + MAC + counter += tile_size + CMP + BRANCH
    """
    precision = hi.TiledGemmOp.precision(op)
    k_size = hi.TiledGemmOp.k_size(op)
    proj_idx = hi.TiledGemmOp.proj_idx(op)
    weight_addr = _get_l1(op, "weight_addr")

    mac_imm = _PRECISION_TO_MAC_IMM.get(precision, 0) | (1 << 4)  # dequant
    mac_k_steps = k_size // MAC_K_WIDTH

    with ip:
        # Prologue: 参数表读取 (同静态 prologue)
        weight_offset_slot = ParamTableLayout.slot_index(
            ParamTableLayout.WEIGHT_OFFSET_BASE, proj_idx)
        step_slot = ParamTableLayout.slot_index(
            ParamTableLayout.STEP_UNITS_BASE, proj_idx)
        lo.LoadL1Op.build(7, 3, weight_offset_slot)
        lo.LoadL1Op.build(12, 3, step_slot)

        # R15 = 0 (循环计数器)
        lo.LoadImmOp.build(15, 0)

        # --- 循环顶部 (NOP 作为 BRANCH_IF 目标) ---
        lo.NopOp.build()

        # DMA: 加载数据到 L1
        lo.DmaReqOp.build(7, 8, _dma_imm_weight(k_size, precision))
        lo.DmaWaitOp.build()

        # MAC
        lo.MacConfigOp.build(mac_imm)
        lo.LoadImmOp.build(12, 0)
        lo.MacSetScaleOp.build(12)
        lo.MacStartOp.build(8, 9, mac_k_steps)

        # 推进 DMA 偏移: R7 += step
        lo.LoadL1Op.build(12, 3, step_slot)
        lo.AddROp.build(7, 7, 12)

        # 推进计数器: R15 += 1
        lo.LoadImmOp.build(4, 1)
        lo.AddROp.build(15, 15, 4)

        # CMP_R: R4 = (R15 < R{symbolic_reg}) ? 1 : 0
        lo.CmpROp.build(4, 15, symbolic_reg, 0)  # mode=0 (LT)

        # BRANCH_IF: if R4 != 0, jump back to NOP
        # 偏移 = -(从 NOP 到此的指令数)
        # NOP, DMA_REQ, DMA_WAIT, MAC_CONFIG, LOAD_IMM, MAC_SET_SCALE,
        # MAC_START, LOAD_L1, ADD_R, LOAD_IMM, ADD_R, CMP_R = 12 条
        lo.BranchIfOp.build(4, -12)
```

- [ ] **Step 4: Run test, verify PASS**
- [ ] **Step 5: Full regression**
- [ ] **Step 6: Commit**

```bash
git commit -m "feat(lowering): 符号维度 GemmOp → CMP_R + BRANCH_IF 动态循环"
```

---

### Task 1.6: 端到端符号维度编译测试

**Files:**
- Create: `compiler/tests/pytest/test_symbolic_gemm.py`

- [ ] **Step 1: Write E2E test**

```python
"""符号维度 GemmOp 端到端编译测试"""
from mlir.ir import Context, Location, InsertionPoint, Module
from pllu import register_pllu_dialects
from pllu.dialects.pllu_high import GemmOp
from pllu.dialects.pllu_low import CmpROp, BranchIfOp, MacStartOp, LoopStartOp


def _make_ctx():
    ctx = Context()
    register_pllu_dialects(ctx)
    ctx.allow_unregistered_dialects = True
    return ctx


def test_k_symbolic_full_pipeline():
    """k_symbolic GemmOp 通过完整 lowering pipeline"""
    from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
    with _make_ctx(), Location.unknown():
        mod = Module.create()
        with InsertionPoint(mod.body):
            GemmOp.build(m=1, k=512, n=64, precision=2, k_symbolic=2)
    result = run_lowering_pipeline(mod)
    ops = list(result.body.operations)
    names = [str(op.name) for op in ops]
    # 应有动态循环指令
    assert CmpROp.OPERATION_NAME in names
    assert BranchIfOp.OPERATION_NAME in names
    # 不应有静态循环
    assert LoopStartOp.OPERATION_NAME not in names
    # 应有 MAC 指令
    assert MacStartOp.OPERATION_NAME in names
    # 不应有残留 PlluHigh ops
    for name in names:
        assert not name.startswith("pllu_high."), f"残留: {name}"


def test_static_gemm_still_works():
    """普通 GemmOp (无 symbolic) 不受影响"""
    from pllu_compiler.passes.lowering_pipeline import run_lowering_pipeline
    with _make_ctx(), Location.unknown():
        mod = Module.create()
        with InsertionPoint(mod.body):
            GemmOp.build(m=1, k=64, n=8, precision=2)
    result = run_lowering_pipeline(mod)
    names = [str(op.name) for op in result.body.operations]
    assert CmpROp.OPERATION_NAME not in names
    assert BranchIfOp.OPERATION_NAME not in names
```

- [ ] **Step 2: Run test, verify PASS** (应该直接通过，因为前面的任务已实现)
- [ ] **Step 3: Full regression**
- [ ] **Step 4: Commit**

```bash
git commit -m "test: 符号维度 GemmOp 端到端 pipeline 测试"
```

---

## Chunk 2: Frontend SDPA 展开

### Task 2.1: torch-mlir SDPA 保留探测

**Files:**
- Modify: `compiler/python/pllu_compiler/frontend/torch_mlir_importer.py`
- Test: 手动验证

- [ ] **Step 1: 探测 SDPA 不分解的可行性**

在 `torch_mlir_importer.py` 的 `_get_transformer_decompositions()` 中，注释掉 SDPA 分解，测试 torch-mlir 能否保留 SDPA op:

```python
def _get_transformer_decompositions():
    decomps = []
    # 暂时注释掉 SDPA 分解测试
    # decomps.append(torch._decomp.get_decompositions([
    #     torch.ops.aten._scaled_dot_product_flash_attention_for_cpu,
    # ]))
    return decomps
```

运行: `python -m pytest compiler/tests/pytest/test_torch_mlir_importer.py -v -k "linear"`

如果 torch-mlir export 报错（因为不知道如何 lower SDPA 到 linalg），则走 fallback 路径。

- [ ] **Step 2: 根据结果选择路径**

**路径 A (SDPA 保留成功)**:
- importer 检测到 SDPA op → 调用 `_expand_sdpa_to_pllu_high()` 展开

**路径 B (Fallback: SDPA 已分解)**:
- SDPA 已被 torch-mlir 分解为 batch_matmul + softmax + batch_matmul
- importer 在 `linalg_to_pllu_high` 阶段，根据 model_config 形状匹配识别 attention 子图
- 将匹配到的 matmul 标记 symbolic 属性

- [ ] **Step 3: 实现选定路径，commit**

具体实现取决于 Step 1 的结果，不在此处写死代码。核心逻辑：

```python
def _expand_sdpa_to_pllu_high(model_config, ip):
    """将 SDPA 展开为带符号维度的 PlluHigh ops"""
    hd = model_config["head_dim"]
    max_seq = model_config["max_seq_len"]
    kv_dim = model_config["num_kv_heads"] * hd

    # KV cache store (通用 L1→L2)
    DmaStoreResultOp.build(src_addr=0, dst_offset=0, size=kv_dim*2, base_sel=1)
    DmaStoreResultOp.build(src_addr=0, dst_offset=0, size=kv_dim*2, base_sel=1)

    # Q @ K_cache^T (动态 M)
    InputLoadOp.build(l2_offset=0, size=8*hd*2)
    GemmOp.build(m=max_seq, k=hd, n=1, precision=2, m_symbolic=2)

    # Softmax (动态长度)
    SoftmaxOp.build(length_symbolic=2)

    # scores @ V_cache (动态 K)
    InputLoadOp.build(l2_offset=0, size=8*hd*2)
    GemmOp.build(m=1, k=max_seq, n=hd, precision=2, k_symbolic=2)
```

- [ ] **Step 4: Commit**

```bash
git commit -m "feat(frontend): SDPA → 带符号维度的 PlluHigh IR 展开"
```

---

### Task 2.2: compile_model Qwen projections

**Files:**
- Modify: `scripts/compile_model.py`

- [ ] **Step 1: 更新 _get_projections_for_model**

```python
def _get_projections_for_model(model_name, hidden_dim, ffn_dim,
                               num_kv_heads=0, head_dim=0):
    if model_name == "tiny":
        return [(hidden_dim, ffn_dim), (ffn_dim, hidden_dim)]
    else:
        kv_dim = num_kv_heads * head_dim if num_kv_heads > 0 else hidden_dim
        return [
            (hidden_dim, hidden_dim),  # q_proj
            (hidden_dim, kv_dim),      # k_proj
            (hidden_dim, kv_dim),      # v_proj
            (hidden_dim, hidden_dim),  # o_proj
            (hidden_dim, ffn_dim),     # gate_proj
            (hidden_dim, ffn_dim),     # up_proj
            (ffn_dim, hidden_dim),     # down_proj
        ]
```

- [ ] **Step 2: Full regression**
- [ ] **Step 3: Commit**

```bash
git commit -m "feat(compile): Qwen 7 投影 (Q/K/V/O + gate/up/down)"
```

---

## Chunk 3: FFN 完整化 + Tokenizer + E2E 集成

### Task 3.1: RMSNorm gamma 乘法

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py`
- Modify: `scripts/run_inference.py` (gamma 权重预加载)

- [ ] **Step 1: 在 _lower_rms_norm 末尾加 gamma VEC MUL**

现有 RMSNorm lowering 只做了 x * rsqrt(mean(x²)+eps)，缺少乘 gamma。
加载 gamma 到 L1 scratch → VEC MUL。

- [ ] **Step 2: 推理驱动预加载 gamma 到 DRAM**
- [ ] **Step 3: 验证精度**
- [ ] **Step 4: Commit**

### Task 3.2: SwiGLU (up_proj + gate * up)

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py`

- [ ] **Step 1: 在 FFN 识别中加 up_proj GemmOp + ElementwiseOp("mul")**
- [ ] **Step 2: 测试 Qwen FFN 编译**
- [ ] **Step 3: Commit**

### Task 3.3: Tokenizer 集成

**Files:**
- Modify: `scripts/run_inference.py`

- [ ] **Step 1: AutoTokenizer 加载 + encode/decode**
- [ ] **Step 2: 实时文本输出**
- [ ] **Step 3: Commit**

### Task 3.4: KV cache L2 管理

**Files:**
- Modify: `scripts/run_inference.py`

- [ ] **Step 1: setup_tile 中零初始化 L2 KV cache 区域**
- [ ] **Step 2: prepare_pllu_l1 中设置 R2=position**（已有）
- [ ] **Step 3: Commit**

### Task 3.5: Qwen E2E 集成测试

- [ ] **Step 1: 编译 Qwen**
- [ ] **Step 2: 运行推理**
- [ ] **Step 3: 精度验证 cos_sim > 0.99**
- [ ] **Step 4: 全量回归**
- [ ] **Step 5: Final commit + push**

---

## Verification Checklist

After all tasks:

- [ ] Full test suite: `python -m pytest sim/test/ compiler/tests/pytest/ -v`
- [ ] Tiny model still works (no symbolic, backward compatible)
- [ ] Symbolic GemmOp compiles to CMP_R + BRANCH_IF (no LOOP_START)
- [ ] Static GemmOp unchanged (LOOP_START as before)
- [ ] Qwen single layer compiles: instruction count < 256
- [ ] Qwen text output coherent
