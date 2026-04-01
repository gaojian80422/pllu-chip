# Fused Attention (Online Softmax) Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fix the 8-token attention limit by replacing separate Q*K^T + softmax + score*V with a single fused loop using the online softmax algorithm.

**Architecture:** Replace `_lower_attention_qk_head_local` + `_emit_softmax_fixed` + `_lower_attention_value_head_local` with a single `_lower_fused_attention` function in `op_lowering.py`. The fused loop iterates over all KV cache tokens once, computing Q·K dot products, maintaining running max/sum_exp, and accumulating weighted V vectors. Final normalization uses a high-precision reciprocal LUT on range [1.0, 2.0) with FP16 exponent extraction.

**Tech Stack:** Python, MLIR, PLLU ISA (PlluLow dialect), numpy, pytest

---

## File Structure

| File | Action | Responsibility |
|------|--------|---------------|
| `compiler/python/pllu_compiler/passes/op_lowering.py` | Modify | Add `_lower_fused_attention`, update dispatch |
| `scripts/run_inference.py` | Modify | Update reciprocal LUT range [1.0, 2.0) |
| `compiler/tests/pytest/test_op_lowering.py` | Modify | Add fused attention tests, update old tests |
| `sim/test/test_attention.py` | Modify | Add long-sequence E2E attention test |

---

### Task 1: Update reciprocal LUT range

The existing reciprocal LUT covers [1.0, 8.0] (designed for ≤8 tokens). The fused attention uses FP16 exponent normalization to map any sum_exp to [1.0, 2.0) before the LUT call, so the reciprocal LUT must cover [1.0, 2.0).

**Files:**
- Modify: `scripts/run_inference.py:259-269` (`make_reciprocal_lut_tuple`)

- [ ] **Step 1: Write test for new reciprocal LUT range**

Add to `sim/test/test_lut_extended.py` (or `sim/test/test_lut.py`):

```python
def test_reciprocal_lut_normalized_range():
    """reciprocal LUT on [1.0, 2.0) should give high precision."""
    from scripts.run_inference import make_reciprocal_lut_tuple
    table, x_min, x_max = make_reciprocal_lut_tuple()
    assert x_min == 1.0
    assert x_max == 2.0
    # Check table endpoints
    assert abs(float(table[0]) - 1.0) < 0.01      # 1/1.0 = 1.0
    assert abs(float(table[-1]) - 0.5) < 0.01     # 1/2.0 = 0.5
    # Check mid-range precision
    mid_idx = len(table) // 2
    mid_x = 1.0 + 0.5 * (2.0 - 1.0)  # 1.5
    assert abs(float(table[mid_idx]) - 1.0/mid_x) < 0.005
```

- [ ] **Step 2: Run test, verify it fails**

Run: `python -m pytest sim/test/test_lut.py::test_reciprocal_lut_normalized_range -v` (or the correct file)
Expected: FAIL (current range is [1.0, 8.0])

- [ ] **Step 3: Update `make_reciprocal_lut_tuple`**

In `scripts/run_inference.py`, change:

```python
def make_reciprocal_lut_tuple(n: int = 256, x_min: float = 1.0,
                               x_max: float = 2.0) -> tuple:
    """生成 reciprocal LUT 表元组。

    范围 [1.0, 2.0): 配合 FP16 指数归一化使用。
    任意 FP16 正数先归一化到 [1.0, 2.0) (提取尾数),
    在此范围上查表得到高精度 reciprocal, 再调回原指数。
    """
    x = np.linspace(x_min, x_max, n, dtype=np.float64)
    y = (1.0 / x).astype(np.float16)
    return y, x_min, x_max
```

- [ ] **Step 4: Run test, verify it passes**

Run: same pytest command
Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add scripts/run_inference.py sim/test/test_lut.py
git commit -m "fix: reciprocal LUT range [1.0, 2.0) for fused attention"
```

---

### Task 2: Implement `_lower_fused_attention` core function

This is the main implementation. Replace 3 separate ops (Q*K^T + softmax + score*V) with a single fused function using the online softmax algorithm.

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py`

**Algorithm:**

```
Prologue:
  SET_LUT exp_table
  R11 = R2 + 1 (loop bound)
  R15 = 0 (counter)
  R6 = -65504 (FP16 min, initial max)
  sum_exp_slot[0] = 0 (initial sum)
  Clear output accumulators
  R7 = KV_K_HEAD_OFFSET (K source)
  R9 = KV_V_HEAD_OFFSET (V source)

Loop (per token):
  1. DMA K[R15] → L1, compute score = Q·K/sqrt(d) → R4
  2. Branchless max update:
     - Write (old_max, score) to VEC slot, REDUCE MAX → new_max (R10)
     - diff_old = old_max - new_max, diff_score = score - new_max
     - LUT_EXEC exp on both → correction (R12), weight (R10)
     - Update R6 = new_max
  3. Update sum_exp (VEC SCALE+ADD on 1 lane for FP16 scalar math):
     - sum_exp = sum_exp * correction + weight
  4. Correct accumulators: acc[chunk] *= correction (VEC SCALE)
  5. DMA V[R15] → L1
  6. Accumulate: acc[chunk] += V[chunk] * weight (VEC SCALE + ADD)
  7. Advance: R7 += step, R9 += step, R15++, branch if R15 < R11

Epilogue:
  SET_LUT reciprocal_table
  Normalized reciprocal of sum_exp:
    - Extract mantissa → [1.0, 2.0), LUT → reciprocal, adjust exponent
  Scale all acc chunks by 1/sum_exp → output
```

**Register allocation:**

| Reg | Usage |
|-----|-------|
| R2 | position (RISC-V set) |
| R3 | param table base |
| R4 | scratch (score, exp vals) |
| R5 | output base (= 0) |
| R6 | max_val (running FP16 max) |
| R7 | K DMA source offset |
| R9 | V DMA source offset |
| R10 | scratch (new_max, weight) |
| R11 | loop bound (R2+1) |
| R12 | scratch (correction, DMA) |
| R13 | acc VEC slot base addr |
| R14 | temp VEC slot addr |
| R15 | loop counter |

**VEC slot allocation (relative to `_SCRATCH_VEC_BASE`):**

| Offset | Usage | Size |
|--------|-------|------|
| +0 | max/exp scalar computation | 1 slot |
| +1 | sum_exp scalar | 1 slot |
| +2 | Q·K dot product acc (FP32) | 2 slots |
| +4 | Q·K MUL temp (FP32) | 2 slots |
| +6 | V DMA target (DMA half) | 1 slot per chunk |
| +6+output_chunks | output acc chunk 0 (FP32) | 2 slots |
| +8+output_chunks | output acc chunk 1 (FP32) | 2 slots |
| ... | ... | ... |

For head_dim=64, output_chunks=8: needs ~6 + 8 + 8*2 = 30 VEC slots = 480 bytes in scratch area.

- [ ] **Step 1: Write lowering test for fused attention**

In `compiler/tests/pytest/test_op_lowering.py`, add:

```python
def test_fused_attention_emits_dynamic_loop(self):
    """Fused attention should emit BRANCH_IF loop (not fixed 8-token)."""
    from pllu_compiler.passes.op_lowering import op_lowering_pass
    # Build a PlluHigh module with attention_full pattern:
    #   GemmOp(m_symbolic=2, attn_qk_head_local) → Q*K^T
    #   SoftmaxOp(length_symbolic=2)
    #   GemmOp(k_symbolic=2, attn_value_head_local) → score*V
    # After lowering, should produce a single fused loop with BRANCH_IF
    mod = self._make_fused_attention_module(head_dim=64)
    result = op_lowering_pass(mod)
    ops = _ops_list(result)
    branch_ops = [o for o in ops if BranchIfOp.isa(o)]
    # Should have exactly 1 BRANCH_IF (the fused loop)
    # Old code had 1 for Q*K^T + 0 for softmax + 0 for value = 1
    # New code: 1 for fused loop
    assert len(branch_ops) == 1
    # Should NOT have fixed 8-token value iteration (no unrolled DMA×8)
    dma_ops = [o for o in ops if DmaReqOp.isa(o)]
    # Fused loop has 2 DMA per iteration (K + V), in a dynamic loop
    # Old value had 64 unrolled DMAs (8 tokens × 8 chunks)
    assert len(dma_ops) <= 4  # prologue DMAs + loop body DMAs (not unrolled)
```

- [ ] **Step 2: Run test, verify it fails**

Run: `python -m pytest compiler/tests/pytest/test_op_lowering.py::TestOpLowering::test_fused_attention_emits_dynamic_loop -v`
Expected: FAIL (helper method doesn't exist yet)

- [ ] **Step 3: Implement `_lower_fused_attention` function**

Add to `op_lowering.py` (after `_lower_attention_value_head_local`):

```python
def _lower_fused_attention(qk_op, softmax_op, value_op, ip):
    """Fused Q*K^T + softmax + score*V using online softmax.

    Single dynamic loop over all KV cache tokens (R2+1 iterations).
    Replaces separate _lower_attention_qk_head_local + _emit_softmax_fixed
    + _lower_attention_value_head_local.

    Algorithm (online softmax / FlashAttention):
      max = -inf, sum_exp = 0, acc = 0
      for i in 0..R2:
        score = Q·K[i] / sqrt(d)
        new_max = max(max, score)
        correction = exp(old_max - new_max)
        weight = exp(score - new_max)
        sum_exp = sum_exp * correction + weight
        acc = acc * correction + V[i] * weight
      output = acc / sum_exp
    """
    # Extract parameters from ops
    k_size = hi.TiledGemmOp.k_size(qk_op)  # head_dim
    head_chunks = k_size // MAC_K_WIDTH     # head_dim / 8
    output_elems = max(1, _get_i32(value_op, "output_elems",
                                    hi.TiledGemmOp.m_size(value_op)))
    output_chunks = (output_elems + 7) // 8

    # Param table slots
    k_head_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_K_HEAD_OFFSET, 0)
    v_head_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_V_HEAD_OFFSET, 0)
    step_slot = ParamTableLayout.slot_index(ParamTableLayout.KV_WRITE_SIZE, 0)

    # L1 address constants
    q_compute_base = _dma_visible_slot(0)
    k_dma_slot = _LAYOUT.weight_start >> 4
    k_compute_base = _dma_visible_slot(k_dma_slot)

    # VEC slot allocation
    S = _SCRATCH_VEC_BASE
    exp_slot = S + 0          # 2 lanes for exp computation
    sum_slot = S + 1          # 1 lane for sum_exp scalar
    qk_acc = S + 2            # FP32 dot product acc (2 slots)
    qk_tmp = S + 4            # FP32 MUL temp (2 slots)
    v_dma_slot_base = S + 6   # V DMA target (output_chunks slots)
    # output accumulators start after V DMA area
    out_acc_base = v_dma_slot_base + output_chunks  # FP32, 2 slots each

    # DMA imm encoding
    head_bytes = k_size * 2  # FP16
    k_length_units = max(1, head_bytes // 16)
    k_dma_imm = ((k_length_units & 0x3FF)
                 | ((1 & 0x3) << 10) | ((2 & 0x3) << 12))  # L2→L1, KV base
    # V chunk: 1 VEC slot = 16 bytes = 1 unit
    v_dma_imm = ((1 & 0x3FF) | ((1 & 0x3) << 10) | ((2 & 0x3) << 12))

    # VEC imm encoding
    use_fp32 = ATTENTION_FP32_ACCUM
    if use_fp32:
        mul_imm = _encode_vec_imm("mul", output_fp32=True)
        add_imm_fp32 = _encode_vec_imm("add", input_fp32=True, output_fp32=True)
        scale_fp32out = _encode_vec_imm("scale", output_fp32=True)
        scale_fp32in_fp32out = _encode_vec_imm("scale",
                                                input_fp32=True, output_fp32=True)
        f32_to_f16 = _encode_vec_imm("max", input_fp32=True, output_fp32=False)
    else:
        mul_imm = _encode_vec_imm("mul")
        add_imm_fp16 = _encode_vec_imm("add")
        scale_imm = _encode_vec_imm("scale")

    # Scale constant for score /= sqrt(head_dim)
    import math
    sqrt_hd = int(math.sqrt(k_size))
    exp_shift = int(math.log2(sqrt_hd))
    scale_sub = exp_shift << 10

    # REDUCE imm for dot product
    reduce_sum_fp32 = (8 << 3) | 0 | (1 << 7)
    reduce_max_2 = (2 << 3) | 1  # MAX, length=2

    with ip:
        # ============= PROLOGUE =============
        # SET_LUT: exp table (preloaded, this is the 2nd SET_LUT in the layer)
        lut_addr = _get_l1(qk_op, "lut_addr", _LAYOUT.lut_start)
        lut_slot = lut_addr >> 4
        lo.LoadImmOp.build(12, lut_slot)
        lo.SetLutOp.build(12, 256)

        # R11 = R2 + 1 (loop bound)
        lo.LoadImmOp.build(4, 1)
        lo.AddROp.build(11, 2, 4)

        # R15 = 0 (counter)
        lo.LoadImmOp.build(15, 0)

        # R6 = -65504 (FP16 min, initial max_val)
        lo.LoadImm16Op.build(6, _fp16_bits(-65504.0))

        # sum_exp = 0 (in sum_slot[0])
        lo.LoadImmOp.build(4, 0)
        lo.StoreL1Op.build(4, 0, _store_word_imm(sum_slot, 0))

        # Clear output accumulators (FP32: 2 slots per chunk, zero all)
        for c in range(output_chunks):
            slot = out_acc_base + c * 2
            lo.LoadImmOp.build(4, slot)
            lo.VecOpOp.build(4, 5, 5, _encode_vec_imm("sub"))  # 0 - 0 = 0
            if use_fp32:
                lo.LoadImmOp.build(4, slot + 1)
                lo.VecOpOp.build(4, 5, 5, _encode_vec_imm("sub"))

        # R7 = KV_K_HEAD_OFFSET, R9 = KV_V_HEAD_OFFSET
        lo.LoadL1Op.build(7, 3, k_head_slot)
        lo.LoadL1Op.build(9, 3, v_head_slot)

        # R13 = out_acc_base, R14 = temp slot
        lo.LoadImmOp.build(13, out_acc_base)
        lo.LoadImmOp.build(14, out_acc_base + 1)

        # ============= LOOP =============
        loop_instr_count = 0
        lo.NopOp.build()  # branch target

        # --- 1. DMA K[R15] → L1 ---
        lo.LoadImmOp.build(12, k_dma_slot);  loop_instr_count += 1
        lo.DmaReqOp.build(7, 12, k_dma_imm); loop_instr_count += 1
        lo.DmaWaitOp.build();                 loop_instr_count += 1

        # --- 2. Q·K dot product → R4 ---
        if use_fp32:
            for c in range(head_chunks):
                q_s = q_compute_base + c
                k_s = k_compute_base + c
                if c == 0:
                    lo.LoadImmOp.build(4, q_s);   loop_instr_count += 1
                    lo.LoadImmOp.build(10, k_s);   loop_instr_count += 1
                    lo.LoadImmOp.build(12, qk_acc); loop_instr_count += 1
                    lo.VecOpOp.build(12, 4, 10, mul_imm)
                    loop_instr_count += 1
                else:
                    lo.LoadImmOp.build(4, q_s);    loop_instr_count += 1
                    lo.LoadImmOp.build(10, k_s);   loop_instr_count += 1
                    lo.LoadImmOp.build(12, qk_tmp); loop_instr_count += 1
                    lo.VecOpOp.build(12, 4, 10, mul_imm)
                    loop_instr_count += 1
                    lo.LoadImmOp.build(4, qk_acc); loop_instr_count += 1
                    lo.VecOpOp.build(4, 4, 12, add_imm_fp32)
                    loop_instr_count += 1
            # FP32→FP16 + REDUCE SUM
            lo.LoadImmOp.build(12, qk_acc);         loop_instr_count += 1
            lo.VecOpOp.build(12, 12, 12, f32_to_f16); loop_instr_count += 1
        else:
            for c in range(head_chunks):
                q_s = q_compute_base + c
                k_s = k_compute_base + c
                if c == 0:
                    lo.LoadImmOp.build(4, q_s);   loop_instr_count += 1
                    lo.LoadImmOp.build(10, k_s);   loop_instr_count += 1
                    lo.LoadImmOp.build(12, qk_acc); loop_instr_count += 1
                    lo.VecOpOp.build(12, 4, 10, mul_imm)
                    loop_instr_count += 1
                else:
                    lo.LoadImmOp.build(4, q_s);    loop_instr_count += 1
                    lo.LoadImmOp.build(10, k_s);   loop_instr_count += 1
                    lo.LoadImmOp.build(12, qk_tmp); loop_instr_count += 1
                    lo.VecOpOp.build(12, 4, 10, mul_imm)
                    loop_instr_count += 1
                    lo.LoadImmOp.build(4, qk_acc); loop_instr_count += 1
                    lo.VecOpOp.build(4, 4, 12, add_imm_fp16)
                    loop_instr_count += 1
            lo.LoadImmOp.build(12, qk_acc);          loop_instr_count += 1
            lo.NopOp.build();                         loop_instr_count += 1

        lo.ReduceOpOp.build(4, 12, reduce_sum_fp32);  loop_instr_count += 1
        # R4 = raw score

        # Scale: R4 /= sqrt(head_dim)
        lo.LoadImmOp.build(12, scale_sub);             loop_instr_count += 1
        lo.SubROp.build(4, 4, 12);                     loop_instr_count += 1
        # R4 = scaled score

        # --- 3. Online softmax: max, correction, weight ---
        # Write old_max (R6) and score (R4) to exp_slot for REDUCE MAX
        lo.StoreL1Op.build(6, 0, _store_word_imm(exp_slot, 0))
        loop_instr_count += 1
        lo.StoreL1Op.build(4, 0, _store_word_imm(exp_slot, 1))
        loop_instr_count += 1
        # REDUCE MAX → R10 = new_max
        lo.LoadImmOp.build(12, exp_slot);               loop_instr_count += 1
        lo.ReduceOpOp.build(10, 12, reduce_max_2);      loop_instr_count += 1

        # diff_old = old_max - new_max (R12)
        lo.SubROp.build(12, 6, 10);                     loop_instr_count += 1
        # diff_score = score - new_max (R4)
        lo.SubROp.build(4, 4, 10);                      loop_instr_count += 1
        # Update max: R6 = new_max
        lo.MoveOp.build(6, 10);                          loop_instr_count += 1

        # Write diffs to exp_slot for LUT EXP
        lo.StoreL1Op.build(12, 0, _store_word_imm(exp_slot, 0))
        loop_instr_count += 1
        lo.StoreL1Op.build(4, 0, _store_word_imm(exp_slot, 1))
        loop_instr_count += 1
        lo.LoadImmOp.build(12, exp_slot);                loop_instr_count += 1
        lo.LutExecOp.build(12, 12, 2);                  loop_instr_count += 1
        # exp_slot[0] = correction, exp_slot[1] = weight
        lo.LoadL1Op.build(12, 0, _store_word_imm(exp_slot, 0))
        loop_instr_count += 1  # R12 = correction
        lo.LoadL1Op.build(10, 0, _store_word_imm(exp_slot, 1))
        loop_instr_count += 1  # R10 = weight

        # --- 4. Update sum_exp using VEC scalar math ---
        # sum_slot[0] *= correction: write correction to exp_slot[0] for SCALE
        lo.StoreL1Op.build(12, 0, _store_word_imm(exp_slot, 0))
        loop_instr_count += 1
        lo.LoadImmOp.build(4, sum_slot);                 loop_instr_count += 1
        lo.LoadImmOp.build(14, exp_slot);                loop_instr_count += 1
        lo.VecOpOp.build(4, 4, 14, _encode_vec_imm("scale", 1))
        loop_instr_count += 1
        # sum_slot[0] += weight: write weight to exp_slot[0]
        lo.StoreL1Op.build(10, 0, _store_word_imm(exp_slot, 0))
        loop_instr_count += 1
        lo.VecOpOp.build(4, 4, 14, _encode_vec_imm("add", 1))
        loop_instr_count += 1
        # (sum_slot is updated in-place by VEC ops since R4 pointed to it)

        # --- 5. Correct output accumulators: acc *= correction ---
        # exp_slot[0] still has correction (written in step 4 first write)
        # Re-write correction for safety
        lo.StoreL1Op.build(12, 0, _store_word_imm(exp_slot, 0))
        loop_instr_count += 1
        lo.LoadImmOp.build(14, exp_slot);                loop_instr_count += 1
        for c in range(output_chunks):
            acc_s = out_acc_base + c * 2
            lo.LoadImmOp.build(4, acc_s);                loop_instr_count += 1
            if use_fp32:
                lo.VecOpOp.build(4, 4, 14, scale_fp32in_fp32out)
            else:
                lo.VecOpOp.build(4, 4, 14, _encode_vec_imm("scale"))
            loop_instr_count += 1

        # --- 6. DMA V[R15] → L1 ---
        for c in range(output_chunks):
            v_target = v_dma_slot_base + c
            lo.LoadImmOp.build(12, v_target);            loop_instr_count += 1
            lo.DmaReqOp.build(9, 12, v_dma_imm);        loop_instr_count += 1
            lo.DmaWaitOp.build();                        loop_instr_count += 1
            # Advance V offset to next chunk of same token
            if c < output_chunks - 1:
                lo.LoadImmOp.build(4, 1);                loop_instr_count += 1
                lo.AddROp.build(9, 9, 4);                loop_instr_count += 1
        # Reset V offset for next token: undo chunk advances, add step
        if output_chunks > 1:
            lo.LoadImmOp.build(4, output_chunks - 1);    loop_instr_count += 1
            lo.SubROp.build(9, 9, 4);                    loop_instr_count += 1

        # --- 7. Accumulate: acc += V * weight ---
        # Write weight to exp_slot[0] for SCALE
        lo.StoreL1Op.build(10, 0, _store_word_imm(exp_slot, 0))
        loop_instr_count += 1
        lo.LoadImmOp.build(14, exp_slot);                loop_instr_count += 1
        for c in range(output_chunks):
            v_compute_s = _dma_visible_slot(v_dma_slot_base + c)
            acc_s = out_acc_base + c * 2
            temp_s = qk_acc  # reuse Q·K temp for V*weight
            lo.LoadImmOp.build(12, v_compute_s);         loop_instr_count += 1
            if use_fp32:
                lo.LoadImmOp.build(4, temp_s);           loop_instr_count += 1
                lo.VecOpOp.build(4, 12, 14, scale_fp32out)
                loop_instr_count += 1
                lo.LoadImmOp.build(12, acc_s);           loop_instr_count += 1
                lo.VecOpOp.build(12, 12, 4, add_imm_fp32)
                loop_instr_count += 1
            else:
                lo.LoadImmOp.build(4, temp_s);           loop_instr_count += 1
                lo.VecOpOp.build(4, 12, 14, scale_imm)
                loop_instr_count += 1
                lo.LoadImmOp.build(12, acc_s);           loop_instr_count += 1
                lo.VecOpOp.build(12, 12, 4, add_imm_fp16)
                loop_instr_count += 1

        # --- 8. Advance DMA offsets + counter ---
        lo.LoadL1Op.build(12, 3, step_slot);             loop_instr_count += 1
        lo.AddROp.build(7, 7, 12);                       loop_instr_count += 1
        lo.AddROp.build(9, 9, 12);                       loop_instr_count += 1
        lo.LoadImmOp.build(4, 1);                        loop_instr_count += 1
        lo.AddROp.build(15, 15, 4);                      loop_instr_count += 1
        lo.CmpROp.build(4, 15, 11, 0);                   loop_instr_count += 1
        lo.BranchIfOp.build(4, -loop_instr_count)

        # ============= EPILOGUE: normalize by 1/sum_exp =============
        # SET_LUT: reciprocal table (3rd SET_LUT in layer sequence)
        lo.LoadImmOp.build(12, lut_slot)
        lo.SetLutOp.build(12, 256)

        # Load sum_exp from sum_slot
        lo.LoadL1Op.build(4, 0, _store_word_imm(sum_slot, 0))

        # Normalized reciprocal: extract mantissa to [1.0, 2.0)
        lo.LoadImm16Op.build(12, 0x03FF)   # mantissa mask
        lo.AndROp.build(10, 4, 12)         # R10 = mantissa bits
        lo.LoadImm16Op.build(12, 0x3C00)   # FP16 1.0 exponent
        lo.OrROp.build(10, 10, 12)         # R10 = 1.xxx (in [1.0, 2.0))

        # LUT reciprocal on normalized value
        lo.StoreL1Op.build(10, 0, _store_word_imm(exp_slot, 0))
        lo.LoadImmOp.build(12, exp_slot)
        lo.LutExecOp.build(12, 12, 1)
        lo.LoadL1Op.build(10, 0, _store_word_imm(exp_slot, 0))
        # R10 = 1/normalized ∈ (0.5, 1.0]

        # Adjust exponent: R10_adjusted = R10 / 2^(e-15)
        # where e = original exponent of sum_exp
        lo.ShrROp.build(12, 4, 10)         # R12 = sum_exp >> 10 = biased exp
        lo.LoadImmOp.build(4, 0x1F)
        lo.AndROp.build(12, 12, 4)         # R12 = exponent (5 bits)
        lo.LoadImmOp.build(4, 15)
        lo.SubROp.build(12, 12, 4)         # R12 = e - 15 (unbiased)
        lo.ShlROp.build(12, 12, 10)        # R12 = (e-15) << 10
        lo.SubROp.build(10, 10, 12)        # R10 = reciprocal with correct exponent

        # Write 1/sum_exp to scalar slot for VEC SCALE
        lo.StoreL1Op.build(10, 0, _store_word_imm(exp_slot, 0))
        lo.LoadImmOp.build(14, exp_slot)

        # Scale each output chunk and write to final output
        for c in range(output_chunks):
            acc_s = out_acc_base + c * 2
            lo.LoadImmOp.build(12, acc_s)
            if use_fp32:
                lo.VecOpOp.build(12, 12, 12, f32_to_f16)
            if c == 0:
                lo.VecOpOp.build(5, 12, 14, _encode_vec_imm("scale"))
            else:
                lo.LoadImmOp.build(4, c)
                lo.VecOpOp.build(4, 12, 14, _encode_vec_imm("scale"))
```

**Note:** The code above is the structural template. The actual implementation needs careful verification of every VEC slot address, DMA imm encoding, and register usage. Implement incrementally — get the prologue right first, then the loop body section by section.

- [ ] **Step 4: Run test, verify it passes**

- [ ] **Step 5: Commit**

```bash
git add compiler/python/pllu_compiler/passes/op_lowering.py
git commit -m "feat: fused attention with online softmax (unlimited sequence length)"
```

---

### Task 3: Update dispatch to use fused attention

Change the lowering dispatch so that when Q*K^T + softmax + score*V appear in sequence, they are fused into a single `_lower_fused_attention` call instead of three separate lowerings.

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/op_lowering.py` (dispatch logic)

- [ ] **Step 1: Modify `op_lowering_pass` to detect and fuse the 3-op sequence**

The current dispatch processes ops one by one. We need to look ahead: when we see a `GemmOp` with `attn_qk_head_local`, check if the next two ops are `SoftmaxOp(length_symbolic>0)` and `GemmOp(attn_value_head_local)`. If so, call `_lower_fused_attention` and skip the next two ops.

Find the main dispatch loop in `op_lowering_pass` and add fusion detection:

```python
# In op_lowering_pass, before the per-op dispatch:
ops_list = list(block.operations)
skip_count = 0
for idx, op in enumerate(ops_list):
    if skip_count > 0:
        skip_count -= 1
        continue

    # Detect fused attention pattern: QK + Softmax + Value
    if (hi.TiledGemmOp.isa(op)
        and _get_i32(op, "attn_qk_head_local", 0) > 0
        and idx + 2 < len(ops_list)):
        next1 = ops_list[idx + 1]
        next2 = ops_list[idx + 2]
        if (hi.SoftmaxOp.isa(next1)
            and hi.SoftmaxOp.length_symbolic(next1) > 0
            and hi.TiledGemmOp.isa(next2)
            and _get_i32(next2, "attn_value_head_local", 0) > 0):
            _lower_fused_attention(op, next1, next2, ip)
            skip_count = 2
            continue

    # ... existing per-op dispatch ...
```

- [ ] **Step 2: Run existing tests to check nothing breaks**

Run: `python -m pytest compiler/tests/pytest/test_op_lowering.py -v`
Expected: Most tests pass. Some old tests that specifically tested separate Q*K/softmax/value lowering may need updating.

- [ ] **Step 3: Update old tests that checked separate attention ops**

The test `test_attention_value_head_local_emits_scale_add_chunks` tests the old path. If the fused path is now default, this test needs to be updated to test the fused output instead, or the old path needs to remain as a fallback (for non-attention dynamic gemm cases).

Since `attn_value_head_local` is only set by `_is_attention_value_head_local` which matches the exact same ops that trigger fusion, the old code path is now dead for attention. Keep `_lower_attention_value_head_local` and `_lower_attention_qk_head_local` as-is for non-fused cases (e.g. if fusion detection fails) but update tests.

- [ ] **Step 4: Commit**

```bash
git add compiler/python/pllu_compiler/passes/op_lowering.py compiler/tests/pytest/test_op_lowering.py
git commit -m "feat: dispatch fused attention for QK+softmax+value sequence"
```

---

### Task 4: E2E simulator test with >8 token sequence

Verify the fix works end-to-end by running a compiled attention layer with >8 tokens through the simulator and comparing with numpy reference.

**Files:**
- Modify: `sim/test/test_attention.py` or `sim/test/test_e2e.py`

- [ ] **Step 1: Write E2E test**

```python
def test_attention_long_sequence():
    """Attention with >8 tokens should produce correct output."""
    # Use compile pipeline to generate microprogram for a small model
    # with head_dim=64, then run with position=15 (16 KV entries)
    # Compare PLLU output vs numpy reference attention
    import numpy as np

    head_dim = 64
    seq_len = 16  # > 8 tokens

    # Generate random Q, K, V
    rng = np.random.default_rng(42)
    Q = rng.standard_normal(head_dim).astype(np.float16)
    K = rng.standard_normal((seq_len, head_dim)).astype(np.float16)
    V = rng.standard_normal((seq_len, head_dim)).astype(np.float16)

    # Numpy reference
    scores = (Q @ K.T) / np.sqrt(head_dim)
    scores_f32 = scores.astype(np.float32)
    exp_scores = np.exp(scores_f32 - np.max(scores_f32))
    attn_weights = exp_scores / np.sum(exp_scores)
    ref_output = (attn_weights @ V.astype(np.float32)).astype(np.float16)

    # PLLU simulation: compile + run
    # ... setup tile, load program, write Q/K/V to L1/L2 ...
    # ... run microprogram ...
    # ... read output from L1 ...

    cos_sim = np.dot(ref_output.astype(np.float32),
                     pllu_output.astype(np.float32)) / (
        np.linalg.norm(ref_output) * np.linalg.norm(pllu_output))
    assert cos_sim > 0.95, f"cos_sim={cos_sim:.4f}"
```

- [ ] **Step 2: Run test, verify it passes**

- [ ] **Step 3: Commit**

```bash
git add sim/test/test_attention.py
git commit -m "test: E2E attention test with >8 token sequence"
```

---

### Task 5: Full model E2E validation

Run the `run_qwen_chat.sh` script and verify PLLU output matches CPU reference.

**Files:**
- No code changes (validation only)

- [ ] **Step 1: Run existing tests to verify no regressions**

```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -m pytest sim/test/ compiler/tests/pytest/ -v --timeout=60
```

Expected: All tests pass (with updated attention tests).

- [ ] **Step 2: Run Qwen chat comparison**

```bash
bash scripts/run_qwen_chat.sh "你是？" 2
```

Expected: CPU and PLLU outputs should now match (or be very close).

- [ ] **Step 3: Update PROGRESS.md**

Record the fix and new E2E status.

- [ ] **Step 4: Commit all changes**

```bash
git add -A
git commit -m "fix: attention 8-token limit — fused online softmax supports arbitrary sequence length"
```
