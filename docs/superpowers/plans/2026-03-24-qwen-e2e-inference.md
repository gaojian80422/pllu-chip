# Qwen 0.5B 端到端推理 Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Run Qwen2.5-0.5B real model inference on PLLU-T1 functional simulator with text input/output.

**Architecture:** L2 broadcast input + K-tile streaming for distributed matmul. Attention decomposed into standard primitives (GemmOp + 3 new ops). Per-PLLU M-tiling with L2 output aggregation. HuggingFace tokenizer for text I/O.

**Tech Stack:** Python 3.11, numpy, MLIR (pllu dialects), transformers (tokenizer), pytest

**Spec:** `docs/superpowers/specs/2026-03-24-qwen-e2e-inference-design.md`

**Test environment:**
```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -m pytest sim/test/ compiler/tests/pytest/ -v  # 2052 tests baseline
```

---

## File Structure

### New Files
- `compiler/python/pllu_compiler/core/l2_layout.py` — L2 地址空间常量 (INPUT_BASE, KV_BASE, OUTPUT_BASE, etc.)

### Modified Files (by task)

| File | Tasks | Changes |
|------|-------|---------|
| `compiler/python/pllu/dialects/pllu_high.py` | 1,3 | InputLoadOp, KvCacheStoreOp, AttentionScoreOp, AttentionApplyOp |
| `compiler/python/pllu_compiler/passes/dma_insertion.py` | 1 | Insert InputLoadOp before K prologue |
| `compiler/python/pllu_compiler/passes/op_lowering.py` | 1,2,3,4 | Lower InputLoadOp, M-tile DMA store/readback, attention ops, RMSNorm gamma |
| `compiler/python/pllu_compiler/passes/l1_allocation.py` | 1 | MAC activation → activation_start |
| `compiler/python/pllu_compiler/core/l1_layout.py` | 1 | Export activation_start for init sequence |
| `compiler/python/pllu_compiler/passes/tile_expansion.py` | 2 | Per-PLLU M-loop generation |
| `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py` | 3,4 | Attention patterns, SwiGLU, up_proj |
| `scripts/compile_model.py` | 2,4,5 | Param table m_tiles, gamma offset, Qwen projections |
| `scripts/run_inference.py` | 1,3,5 | L2 input broadcast, KV cache, tokenizer, real-time output |

### Test Files
- `compiler/tests/pytest/test_distributed_matmul.py` — Task 1 tests (new)
- `compiler/tests/pytest/test_m_tiling_e2e.py` — Task 2 tests (new)
- `compiler/tests/pytest/test_attention_ops.py` — Task 3 tests (new)
- Existing test files updated as needed

---

## Chunk 1: Task 1 — Distributed MatMul (L2 Broadcast + K-tile Streaming)

### Task 1.1: L2 地址空间常量

**Files:**
- Create: `compiler/python/pllu_compiler/core/l2_layout.py`
- Test: `compiler/tests/pytest/test_l2_layout.py`

- [ ] **Step 1: Write test**

```python
# compiler/tests/pytest/test_l2_layout.py
from pllu_compiler.core.l2_layout import L2Layout

def test_regions_no_overlap():
    """L2 regions must not overlap and fit in 8MB."""
    l2 = L2Layout()
    regions = l2.all_regions()
    for i in range(len(regions) - 1):
        assert regions[i].end <= regions[i + 1].start
    assert regions[-1].end <= 8 * 1024 * 1024

def test_input_base():
    l2 = L2Layout()
    assert l2.input_base == 0x000000

def test_kv_cache_base():
    l2 = L2Layout()
    assert l2.kv_cache_base == 0x100000

def test_output_base():
    l2 = L2Layout()
    assert l2.output_base == 0x780000
```

- [ ] **Step 2: Run test, verify FAIL**

Run: `python -m pytest compiler/tests/pytest/test_l2_layout.py -v`

- [ ] **Step 3: Implement L2Layout**

```python
# compiler/python/pllu_compiler/core/l2_layout.py
"""L2 SRAM 地址空间常量 (8MB, 对齐 hardware_spec.md §4.6)"""
from dataclasses import dataclass

@dataclass(frozen=True)
class L2Region:
    name: str
    start: int
    size: int

    @property
    def end(self) -> int:
        return self.start + self.size

class L2Layout:
    """L2 地址空间模型

    0x000000 - 0x0FFFFF  输入广播区 (1MB)
    0x100000 - 0x6FFFFF  KV Cache (6MB)
    0x700000 - 0x77FFFF  RoPE cos/sin 表 (512KB)
    0x780000 - 0x7EFFFF  输出/临时汇聚区 (448KB)
    0x7F0000 - 0x7FFFFF  Logits 缓冲 (64KB, RISC-V)
    """
    TOTAL = 8 * 1024 * 1024  # 8MB

    def __init__(self):
        self.input_base = 0x000000
        self.input_size = 1 * 1024 * 1024
        self.kv_cache_base = 0x100000
        self.kv_cache_size = 6 * 1024 * 1024
        self.rope_base = 0x700000
        self.rope_size = 512 * 1024
        self.output_base = 0x780000
        self.output_size = 448 * 1024
        self.logits_base = 0x7F0000
        self.logits_size = 64 * 1024

    def all_regions(self) -> list[L2Region]:
        return sorted([
            L2Region("input", self.input_base, self.input_size),
            L2Region("kv_cache", self.kv_cache_base, self.kv_cache_size),
            L2Region("rope", self.rope_base, self.rope_size),
            L2Region("output", self.output_base, self.output_size),
            L2Region("logits", self.logits_base, self.logits_size),
        ], key=lambda r: r.start)

    def pllu_output_offset(self, pllu_id: int) -> int:
        """Per-PLLU output area offset within L2."""
        per_pllu = self.output_size // 64
        return self.output_base + pllu_id * per_pllu
```

- [ ] **Step 4: Run test, verify PASS**
- [ ] **Step 5: Commit**

```bash
git add compiler/python/pllu_compiler/core/l2_layout.py compiler/tests/pytest/test_l2_layout.py
git commit -m "feat(l2): L2 地址空间常量 — input/kv_cache/output 区域定义"
```

---

### Task 1.2: InputLoadOp in PlluHigh dialect

**Files:**
- Modify: `compiler/python/pllu/dialects/pllu_high.py`
- Test: `compiler/tests/pytest/test_dialect_bindings.py` (add InputLoadOp roundtrip)

- [ ] **Step 1: Write test**

```python
# Add to test_dialect_bindings.py
def test_input_load_op_roundtrip():
    """InputLoadOp: L2→L1 input load per K-tile"""
    with _make_ctx(), Location.unknown():
        mod = Module.create()
        with InsertionPoint(mod.body):
            op = InputLoadOp.build(l2_offset=0, size=1024)
        assert InputLoadOp.isa(list(mod.body.operations)[0])
        assert InputLoadOp.size(list(mod.body.operations)[0]) == 1024
```

- [ ] **Step 2: Run test, verify FAIL**
- [ ] **Step 3: Add InputLoadOp to pllu_high.py**

```python
class InputLoadOp:
    """L2→L1 输入向量加载 (per K-tile, 用于分布式 matmul)"""
    OPERATION_NAME = "pllu_high.input_load"

    @staticmethod
    def build(l2_offset, size):
        return Operation.create(
            InputLoadOp.OPERATION_NAME,
            attributes={
                "l2_offset": _i32_attr(l2_offset),
                "size": _i32_attr(size),
            },
        )

    @staticmethod
    def isa(op):
        return str(op.name) == InputLoadOp.OPERATION_NAME

    @staticmethod
    def l2_offset(op) -> int:
        return _get_i32(op, "l2_offset")

    @staticmethod
    def size(op) -> int:
        return _get_i32(op, "size")
```

Also add to imports in test file and to `__all__` if applicable.

- [ ] **Step 4: Run test, verify PASS**
- [ ] **Step 5: Commit**

```bash
git add compiler/python/pllu/dialects/pllu_high.py compiler/tests/pytest/test_dialect_bindings.py
git commit -m "feat(dialect): InputLoadOp — L2→L1 输入加载 PlluHigh op"
```

---

### Task 1.3: DMA insertion — insert InputLoadOp before K prologue

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/dma_insertion.py`
- Test: `compiler/tests/pytest/test_dma_insertion.py` (add InputLoadOp insertion test)

- [ ] **Step 1: Write test**

```python
# Add to test_dma_insertion.py
def test_input_load_inserted_before_prologue():
    """InputLoadOp should appear before DmaLoadWeightOp in prologue."""
    from pllu_compiler.passes.dma_insertion import dma_insertion_pass
    from pllu.dialects.pllu_high import InputLoadOp, DmaLoadWeightOp, TiledGemmOp
    # Build module with a single TiledGemmOp (is_first_k=1, is_last_k=1)
    with _make_ctx(), Location.unknown():
        mod = Module.create()
        ip = InsertionPoint(mod.body)
        _make_gemm_op(ip, is_first_k=1, is_last_k=1)
    result = dma_insertion_pass(mod)
    ops = _all_ops(result)
    op_names = [str(o.name) for o in ops]
    # InputLoadOp should be before DmaLoadWeightOp
    assert InputLoadOp.OPERATION_NAME in op_names
    il_idx = op_names.index(InputLoadOp.OPERATION_NAME)
    dma_idx = op_names.index(DmaLoadWeightOp.OPERATION_NAME)
    assert il_idx < dma_idx
```

- [ ] **Step 2: Run test, verify FAIL**
- [ ] **Step 3: Modify dma_insertion_pass**

In `dma_insertion.py`, after the existing prologue DMA insertion, add InputLoadOp. The key change is in the `is_first_k` branch:

```python
# Before the existing DmaLoadWeightOp insertion:
if is_first_k == 1:
    ip_before = InsertionPoint(op)
    with ip_before:
        # 新增: L2→L1 输入加载 (K_tile 大小的输入块)
        input_load_size = k_size * _WEIGHT_BYTES_PER_K[precision] // 8
        # 实际 = k_size * 2 bytes (FP16, 每 K 元素 1 个激活值)
        input_load_size = k_size * 2  # FP16 bytes
        InputLoadOp.build(l2_offset=0, size=input_load_size)
        # 已有: 权重 DMA
        DmaLoadWeightOp.build(...)
        DmaWaitHighOp.build()
```

Similarly for K loop body (DmaPrefetchHighOp) and epilogue: add InputLoadOp before each weight DMA.

- [ ] **Step 4: Run test, verify PASS**
- [ ] **Step 5: Run full test suite, verify no regressions**

Run: `python -m pytest sim/test/ compiler/tests/pytest/ -q`
Expected: 2052+ passed

- [ ] **Step 6: Commit**

```bash
git add compiler/python/pllu_compiler/passes/dma_insertion.py compiler/tests/pytest/test_dma_insertion.py
git commit -m "feat(dma): 在 K prologue 前插入 InputLoadOp — L2 输入加载"
```

---

### Task 1.4: op_lowering — lower InputLoadOp to DMA_REQ(L2→L1)

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py`
- Modify: `compiler/python/pllu_compiler/passes/l1_allocation.py` (set activation address on InputLoadOp)
- Test: `compiler/tests/pytest/test_op_lowering.py`

- [ ] **Step 1: Write test**

```python
# Add to test_op_lowering.py
def test_input_load_generates_dma_req():
    """InputLoadOp → DMA_REQ with direction=2 (L2→L1)"""
    from pllu_compiler.passes.op_lowering import op_lowering_pass
    with _make_ctx(), Location.unknown():
        mod = Module.create()
        with InsertionPoint(mod.body):
            InputLoadOp.build(l2_offset=0, size=128)
    result = op_lowering_pass(mod)
    ops = _ops_list(result)
    dma_ops = [o for o in ops if DmaReqOp.isa(o)]
    assert len(dma_ops) >= 1
    # Check direction bits in imm: [13:12]=2 (L2→L1)
    imm = DmaReqOp.imm(dma_ops[0])
    direction = (imm >> 12) & 0x3
    assert direction == 2
```

- [ ] **Step 2: Run test, verify FAIL**
- [ ] **Step 3: Implement lowering**

Add to `_LOWERING_MAP` in `op_lowering.py`:

```python
def _lower_input_load(op, ip):
    """InputLoadOp → DMA_REQ (L2→L1)

    src = L2 地址 (从 R_l2_input 寄存器), dst = L1 activation 区 (R9)
    direction = 2 (L2→L1), base_sel 被忽略
    """
    size = hi.InputLoadOp.size(op)
    length_units = max(1, size // 16)
    direction = 2  # L2→L1
    dma_imm = (length_units & 0x3FF) | ((direction & 0x3) << 12)
    with ip:
        # R_l2_input (使用 R10 作为 L2 输入地址, init 序列设置)
        lo.DmaReqOp.build(10, 9, dma_imm)  # src=R10(L2), dst=R9(activation)
```

Update `_emit_init_sequence` to set R10 = L2 INPUT_BASE / 16 (will be 0).

Update `_LOWERING_MAP`:
```python
hi.InputLoadOp.OPERATION_NAME: _lower_input_load,
```

- [ ] **Step 4: Run test, verify PASS**
- [ ] **Step 5: Update L1 allocation**

In `l1_allocation.py`, change TiledGemmOp activation address:
```python
# 改: activation 从 output_start 改为 activation_start
op.attributes["l1.activation_addr"] = _i32_attr(layout.activation_start)
```

Update `_emit_init_sequence` in `op_lowering.py`:
```python
# R9 = activation_start / 16 (MAC 从 activation 区读激活)
lo.LoadImmOp.build(9, _LAYOUT.activation_start >> 4)
```

- [ ] **Step 6: Run full test suite, fix regressions**

Run: `python -m pytest sim/test/ compiler/tests/pytest/ -q`
Fix any test expecting R9 = output_start.

- [ ] **Step 7: Commit**

```bash
git add compiler/python/pllu_compiler/passes/op_lowering.py \
        compiler/python/pllu_compiler/passes/l1_allocation.py \
        compiler/tests/pytest/test_op_lowering.py
git commit -m "feat(lowering): InputLoadOp → DMA_REQ(L2→L1) + MAC 激活从 activation 区读"
```

---

### Task 1.5: Inference driver — L2 input broadcast

**Files:**
- Modify: `scripts/run_inference.py`
- Test: `scripts/validate_precision.py` (update reference to match global matmul)

- [ ] **Step 1: Modify prepare_pllu_l1**

In `prepare_pllu_l1()`, for new lowering: write FULL embedding to L2 instead of local slice to each PLLU's L1.

```python
if new_lowering:
    # 分布式 matmul: 全量 embedding 写到 L2 输入广播区
    from pllu_compiler.core.l2_layout import L2Layout
    l2 = L2Layout()
    full_embed_bytes = embedding.astype(np.float16).tobytes()
    tile.l2.write_block(l2.input_base, full_embed_bytes)
    # 各 PLLU L1 不再预写 embedding (MAC 从 L2 流式读取)
```

- [ ] **Step 2: Run tiny model E2E inference**

```bash
python scripts/compile_model.py --model tiny --new-lowering --output /tmp/tiny_dist.pllu
python scripts/run_inference.py --model-dir /tmp/tiny_dist.pllu --prompt "Hello" --max-tokens 3
```

- [ ] **Step 3: Update validate_precision.py reference**

Update `pllu_local_ref()` to use FULL input vector (not local slice) for the matmul:

```python
# 分布式 matmul: 每 PLLU 看到全量输入, 计算局部输出行
gate_local = gate_slice[:mac_rows, :].astype(np.float64)  # 全部 K 列
h_gate = gate_local @ x_full.astype(np.float64)  # 使用全量输入
```

- [ ] **Step 4: Verify precision improvement**

```bash
python scripts/validate_precision.py --model-dir /tmp/tiny_dist.pllu --token-id 42
```

Expected: cos_sim should improve (now using full input vector).

- [ ] **Step 5: Commit**

```bash
git add scripts/run_inference.py scripts/validate_precision.py
git commit -m "feat(inference): L2 输入广播 — 分布式 matmul 全局输入"
```

---

## Chunk 2: Task 2 — Per-PLLU Output Tiling (M-tile MAC Loop + L2 Aggregation)

### Task 2.1: Compiler — per-PLLU M-loop in tile_expansion

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/tile_expansion.py`
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py`
- Test: `compiler/tests/pytest/test_tile_expansion.py`

- [ ] **Step 1: Write test for M-loop generation with local_out > 8**

Test that a GemmOp with M > 8 (per-PLLU) generates M-loop structure wrapping K-loop.

- [ ] **Step 2: Run test, verify FAIL**
- [ ] **Step 3: Modify tile_expansion to emit per-PLLU M-loop**

The key insight: the current M-tiling uses the IR-level M dimension (seq_len=1 for decode, no loop). We need a SEPARATE mechanism for per-PLLU output tiling based on `local_out = M_global / num_pllus`.

Add a `num_pllus` parameter to `tile_expansion_pass()`. When `local_out = M / num_pllus > 8`, wrap the K-loop in a per-PLLU M-loop.

- [ ] **Step 4: Run test, verify PASS**

### Task 2.2: op_lowering — M-tile DMA store + L2 readback

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py`

- [ ] **Step 1: Add DMA store after MAC in M-loop body**

After each MAC_START in the M-loop, emit DMA(L1→L2) to store 8 results to L2 output aggregation area.

```python
# In M-loop body, after MAC epilogue:
lo.LoadImmOp.build(3, src_addr >> 4)  # src = MAC output in L1
lo.LoadImmOp.build(4, l2_output_offset)  # dst = L2 per-PLLU area
dma_imm = (1 & 0x3FF) | ((3 & 0x3) << 12)  # 1 unit, direction=3 (L1→L2)
lo.DmaReqOp.build(3, 4, dma_imm)
lo.DmaWaitOp.build()
```

- [ ] **Step 2: Add L2→L1 readback after M-loop**

After M_LOOP_END, DMA full output from L2 back to L1[output_start].

- [ ] **Step 3: Test with tiny model (FFN local_out=16)**

```bash
python scripts/compile_model.py --model tiny --new-lowering --output /tmp/tiny_mtile.pllu
python scripts/validate_precision.py --model-dir /tmp/tiny_mtile.pllu --token-id 42
```

Expected: cos_sim > 0.99 with correct M-tiling.

- [ ] **Step 4: Commit**

```bash
git commit -m "feat(lowering): per-PLLU M-tiling — MAC loop + L2 output 汇聚"
```

---

## Chunk 3: Task 3 — Attention Path (3 New Ops + KV Cache)

### Task 3.1: New PlluHigh ops for attention

**Files:**
- Modify: `compiler/python/pllu/dialects/pllu_high.py`
- Test: `compiler/tests/pytest/test_dialect_bindings.py`

- [ ] **Step 1: Define KvCacheStoreOp, AttentionScoreOp, AttentionApplyOp**

Follow the GemmOp pattern. Each op has attributes for head_dim, num_heads, etc.

```python
class KvCacheStoreOp:
    OPERATION_NAME = "pllu_high.kv_cache_store"
    @staticmethod
    def build(head_dim, num_kv_heads, layer_idx): ...

class AttentionScoreOp:
    OPERATION_NAME = "pllu_high.attention_score"
    @staticmethod
    def build(head_dim, num_heads, num_kv_heads): ...

class AttentionApplyOp:
    OPERATION_NAME = "pllu_high.attention_apply"
    @staticmethod
    def build(head_dim, num_heads, num_kv_heads): ...
```

- [ ] **Step 2: Write roundtrip tests, verify PASS**
- [ ] **Step 3: Commit**

### Task 3.2: op_lowering — lower attention ops

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py`
- Test: `compiler/tests/pytest/test_attention_ops.py` (new)

- [ ] **Step 1: Lower KvCacheStoreOp**

```python
def _lower_kv_cache_store(op, ip):
    """KV cache 写入: DMA(L1→L2), 地址 = KV_BASE + layer*stride + R2*head_dim*2"""
    # 计算 L2 地址寄存器, DMA(L1→L2)
```

- [ ] **Step 2: Lower AttentionScoreOp with dynamic BRANCH_IF loop**

```python
def _lower_attention_score(op, ip):
    """Q @ K_cache^T: 动态循环 (CMP_R + BRANCH_IF)

    LOAD_IMM R_counter, 0
    LOOP:
      DMA(L2→L1): 8 个 K 向量
      MAC: (8, head_dim) @ Q → 8 scores
      DMA(L1→L2): 存 8 scores
      ADD_R R_counter, R_counter, 8
      CMP_R R_counter, R2
      BRANCH_IF LT, LOOP
    """
```

- [ ] **Step 3: Lower AttentionApplyOp similarly**
- [ ] **Step 4: Write precision test for single-head attention**
- [ ] **Step 5: Commit**

### Task 3.3: linalg_to_pllu_high — attention pattern matching

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py`

- [ ] **Step 1: Add Q/K/V/O projection recognition**

These are standard MatMuls already matched as GemmOp. The key change is in `_get_projections_for_model()` in `compile_model.py` to include Q/K/V/O:

```python
if model_name in ("qwen2", "qwen2.5"):
    return [
        (hidden_dim, hidden_dim),      # q_proj
        (hidden_dim, kv_dim),          # k_proj
        (hidden_dim, kv_dim),          # v_proj
        (hidden_dim, hidden_dim),      # o_proj
        (hidden_dim, ffn_dim),         # gate_proj
        (hidden_dim, ffn_dim),         # up_proj
        (ffn_dim, hidden_dim),         # down_proj
    ]
```

- [ ] **Step 2: Add attention block recognition in linalg_to_pllu_high**

Between Q/K/V projections and O projection, insert RopeOp + KvCacheStoreOp + AttentionScoreOp + SoftmaxOp + AttentionApplyOp.

- [ ] **Step 3: Test Qwen single layer compilation**
- [ ] **Step 4: Commit**

### Task 3.4: Inference driver — KV cache management

**Files:**
- Modify: `scripts/run_inference.py`

- [ ] **Step 1: Initialize KV cache L2 region**

In `setup_tile()`, zero-init L2 KV cache region.

- [ ] **Step 2: Per-token position management**

In `prepare_pllu_l1()`, set R2 = position (already done). After each token, the PLLU microprogram writes K/V to L2 at `KV_BASE + pos*offset`.

- [ ] **Step 3: Test attention E2E with synthetic weights**
- [ ] **Step 4: Commit**

---

## Chunk 4: Task 4 — FFN Completion (SwiGLU + RMSNorm Gamma)

### Task 4.1: RMSNorm gamma multiplication

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py`
- Modify: `scripts/run_inference.py` (gamma slicing in weight packing)
- Modify: `scripts/compile_model.py` (param table gamma_offset)

- [ ] **Step 1: Write precision test that checks gamma effect**

```python
# In validate_precision.py, add gamma to reference:
# h_norm = rms_norm(x) * gamma  (currently missing gamma)
```

- [ ] **Step 2: Add gamma load + VEC MUL after RMSNorm SCALE**

In `_lower_rms_norm()`, after the final VEC SCALE:

```python
# 加载 gamma 到 L1 scratch
# gamma 存在 DRAM, 由 DMA 加载到 L1[R4*16]
lo.DmaReqOp.build(R_gamma_dram, 4, dma_imm_gamma)  # DRAM→L1
lo.DmaWaitOp.build()
lo.VecOpOp.build(5, 5, 4, 2)  # R5 *= gamma (MUL)
```

- [ ] **Step 3: Add gamma slicing in weight packing**

In `_pack_pllu_dram_weights()`, include gamma per-PLLU slice after weight matrices.

- [ ] **Step 4: Add gamma_offset to param table**
- [ ] **Step 5: Verify precision with gamma**
- [ ] **Step 6: Commit**

### Task 4.2: SwiGLU (up_proj + gate*up)

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py`

- [ ] **Step 1: Add up_proj GemmOp to IR generation**

When matching SwiGLU pattern: generate gate_proj GemmOp + ActivationOp("silu") + up_proj GemmOp + ElementwiseOp("mul") + down_proj GemmOp.

- [ ] **Step 2: Handle elementwise mul of two M-tiled results**

After gate and up M-tiling: both results in L2. Read gate to L1[output], read up to L1[activation], VEC MUL element-wise.

Add new op or extend ElementwiseOp to handle this pattern in op_lowering.

- [ ] **Step 3: Test SwiGLU with Qwen FFN dimensions**
- [ ] **Step 4: Commit**

---

## Chunk 5: Task 5 — Tokenizer + CLI + Qwen E2E Integration

### Task 5.1: Tokenizer integration

**Files:**
- Modify: `scripts/run_inference.py`

- [ ] **Step 1: Add tokenizer auto-detection**

```python
# In generate():
if meta["model_name"] not in ("tiny",):
    tokenizer = AutoTokenizer.from_pretrained(tokenizer_name or model_id)
    prompt_tokens = tokenizer.encode(prompt)
```

- [ ] **Step 2: Add real-time decode + print**

```python
if tokenizer and phase == "decode":
    piece = tokenizer.decode([next_token])
    print(piece, end="", flush=True)
```

- [ ] **Step 3: Commit**

### Task 5.2: Qwen compile_model updates

**Files:**
- Modify: `scripts/compile_model.py`

- [ ] **Step 1: Update _get_projections_for_model for Qwen**

Add all 7 projections (Q/K/V/O + gate/up/down) with correct dimensions.

- [ ] **Step 2: Update _generate_new_param_table for Qwen**

Handle 7 projections, num_pllus=64.

- [ ] **Step 3: Test Qwen compilation**

```bash
python scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output /tmp/qwen05b.pllu
```

- [ ] **Step 4: Commit**

### Task 5.3: Qwen E2E inference

- [ ] **Step 1: Run E2E inference**

```bash
python scripts/run_inference.py \
  --model-dir /tmp/qwen05b.pllu \
  --prompt "Once upon a time" \
  --max-tokens 20
```

- [ ] **Step 2: Validate precision**

```bash
python scripts/validate_precision.py --model-dir /tmp/qwen05b.pllu --token-id 42
```

Expected: cos_sim > 0.99 per layer.

- [ ] **Step 3: Verify text coherence**

Run with several prompts, check output makes sense.

- [ ] **Step 4: Final commit**

```bash
git commit -m "feat: Qwen 0.5B E2E 推理 — 实时文本输出"
git push
```

---

## Verification Checklist

After all tasks complete:

- [ ] Full test suite passes: `python -m pytest sim/test/ compiler/tests/pytest/ -v`
- [ ] Tiny model still works: `python scripts/run_inference.py --model-dir /tmp/tiny.pllu --prompt "Hello"`
- [ ] Qwen compiles: instruction count < 256
- [ ] Qwen single layer precision: cos_sim > 0.99
- [ ] Qwen text output: coherent English continuation
- [ ] CLI: `--prompt "..." --max-tokens N` with real-time output
