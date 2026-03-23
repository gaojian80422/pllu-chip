# E2E 推理 Demo 实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 输入提示词，输出文字 — PLLU 仿真器自治执行 Qwen2.5-0.5B 全部 24 层推理。

**Architecture:** 编译器产出单层微指令，program_assembler 包装为多层 loop 微程序。run_inference.py 充当 RISC-V 固件：token 循环中写 embedding/position → tile.run() → 读 hidden → LM Head → 采样。先 tiny 模型验证流程，再 Qwen 跑真实推理。

**Tech Stack:** Python 3.11, torch-mlir, PyTorch, transformers, numpy, sim (Tile/Sequencer/ISA)

**Spec:** `docs/superpowers/specs/2026-03-23-e2e-inference-demo-design.md`

---

## 文件结构

### 新建

| 文件 | 职责 |
|------|------|
| `compiler/python/pllu_compiler/backend/program_assembler.py` | 单层指令 → 多层 loop 微程序组装 |
| `scripts/compile_model.py` | 离线编译入口 (编译+组装+导出) |
| `scripts/run_inference.py` | 推理驱动 (token 循环, 充当 RISC-V) |
| `compiler/tests/pytest/test_program_assembler.py` | 微程序组装器测试 |
| `compiler/tests/pytest/test_inference_e2e.py` | 推理 E2E 测试 |

### 修改

| 文件 | 变更 |
|------|------|
| `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py` | GQA pattern (identity/broadcast generic) |
| `compiler/tests/pytest/test_linalg_to_pllu_high.py` | 新 pattern 测试 |
| `compiler/tests/pytest/test_real_model_e2e.py` | xfail → pass |

---

## Chunk 1: Phase 1 — GQA Pattern 修复

### Task 1: GQA identity/broadcast generic 匹配

**Files:**
- Modify: `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py:39-48,691-703`
- Modify: `compiler/tests/pytest/test_linalg_to_pllu_high.py`

当前 Qwen 单层有 19 个未匹配 `linalg.generic` op。分析显示它们是 GQA attention 的 reshape/transpose/broadcast，body 为 identity copy (`linalg.yield %arg`) 或简单 arith op。

- [ ] **Step 1: 捕获 Qwen 单层的实际未匹配 op**

写一个诊断测试，打印所有未匹配 op 的 name 和 body_ops:

```python
# test_linalg_to_pllu_high.py 追加

@pytest.mark.skipif(not _has_torch_mlir(), reason="torch-mlir not installed")
class TestQwenGQAPatterns:
    def test_capture_unmatched_ops(self):
        """诊断: 捕获 Qwen 单层的未匹配 op 特征"""
        import torch
        from transformers import AutoModelForCausalLM
        from torch_mlir.fx import export_and_import
        from pllu_compiler.passes.linalg_to_pllu_high import (
            _collect_op_features, _PASSTHROUGH_OPS, UnmatchedLinalgOpsError,
            linalg_to_pllu_high,
        )
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        model = AutoModelForCausalLM.from_pretrained(
            "Qwen/Qwen2.5-0.5B", torch_dtype=torch.float16,
            attn_implementation="eager",
        )
        rotary = model.model.rotary_emb

        class Wrapper(torch.nn.Module):
            def __init__(self, layer, rot):
                super().__init__()
                self.layer = layer
                self.rot = rot
            def forward(self, x):
                pos_ids = torch.zeros(1, x.shape[1], dtype=torch.long)
                cos_sin = self.rot(x, pos_ids)
                return self.layer(x, position_embeddings=cos_sin)

        wrapper = Wrapper(model.model.layers[0], rotary).eval()
        x = torch.randn(1, 1, 896, dtype=torch.float16)

        from torch._decomp import get_decompositions
        decomp = get_decompositions([
            torch.ops.aten.scaled_dot_product_attention,
        ])
        linalg_mod = export_and_import(wrapper, x,
            output_type="linalg-on-tensors", decomposition_table=decomp)

        ir_text = str(linalg_mod)
        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            m = Module.parse(ir_text, ctx)

        try:
            linalg_to_pllu_high(m)
            assert False, "Expected UnmatchedLinalgOpsError"
        except UnmatchedLinalgOpsError as e:
            unmatched = str(e)
            print(f"\n=== UNMATCHED OPS ===\n{unmatched}")
            # 记录但不 fail — 这是诊断测试
```

运行:
```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -m pytest compiler/tests/pytest/test_linalg_to_pllu_high.py::TestQwenGQAPatterns::test_capture_unmatched_ops -v -s
```

根据输出分析未匹配 op 的 body 特征，确定需要新增哪些 passthrough 或 matcher。

- [ ] **Step 2: 实现修复**

根据 Step 1 诊断结果，在 `linalg_to_pllu_high.py` 中:

1. 扩展 `_match_generic_broadcast` 或新增 `_is_identity_generic(op)` — 识别 body 仅有 `linalg.yield %arg0` 的 generic (纯 copy/transpose/broadcast)
2. 如有需要，新增其他 passthrough op 到 `_PASSTHROUGH_OPS`
3. 在主循环中添加新 matcher（broadcast/identity 检查优先级低于计算 pattern）

**关键判断逻辑**: `linalg.generic` body 只有 `linalg.yield` + 0 个计算 op → identity/copy → passthrough

```python
def _is_identity_generic(op) -> bool:
    """body 仅有 linalg.yield (纯 identity/copy/transpose)"""
    if str(op.name) != "linalg.generic":
        return False
    if len(op.regions) == 0:
        return False
    body = op.regions[0].blocks[0]
    non_yield = [str(bop.name) for bop in body.operations if str(bop.name) != "linalg.yield"]
    return len(non_yield) == 0
```

- [ ] **Step 3: 运行全量 linalg 测试确认无 regression**

```bash
python -m pytest compiler/tests/pytest/test_linalg_to_pllu_high.py -v
```

Expected: 全部 pass (含新测试)

- [ ] **Step 4: Commit**

```bash
git add compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py compiler/tests/pytest/test_linalg_to_pllu_high.py
git commit -m "feat: linalg_to_pllu_high GQA identity/broadcast generic passthrough"
```

---

### Task 2: Qwen 单层编译 xfail → pass

**Files:**
- Modify: `compiler/tests/pytest/test_real_model_e2e.py:181-314`

- [ ] **Step 1: 移除 xfail 标记, 运行测试**

在 `test_real_model_e2e.py` 中:
- `test_single_layer_linalg_to_pllu_high` (line ~181): 移除 `@pytest.mark.xfail`
- `test_single_layer_full_compile` (line ~245): 移除 `@pytest.mark.xfail`

```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -m pytest compiler/tests/pytest/test_real_model_e2e.py -v -m slow -k "single_layer"
```

Expected: 两个测试都 PASS。如果仍有未匹配 op，回到 Task 1 迭代修复。

- [ ] **Step 2: Commit**

```bash
git add compiler/tests/pytest/test_real_model_e2e.py
git commit -m "fix: Qwen 单层编译 xfail → pass (GQA pattern 已修复)"
```

---

## Chunk 2: Phase 2 — 微程序组装器

### Task 3: program_assembler 核心实现

**Files:**
- Create: `compiler/python/pllu_compiler/backend/program_assembler.py`
- Create: `compiler/tests/pytest/test_program_assembler.py`

- [ ] **Step 1: 写失败测试**

```python
# compiler/tests/pytest/test_program_assembler.py
"""微程序组装器测试。"""
import pytest
from sim.isa import Opcode, decode


class TestAssembleInferenceProgram:
    def test_wraps_with_loop(self):
        """单层指令被 LOOP_START/LOOP_END 包装"""
        from pllu_compiler.backend.program_assembler import assemble_inference_program
        from sim.isa import Opcode, encode, Instruction, decode

        # 最简单层指令: NOP + NOP (不含 HALT)
        single_layer = [
            encode(Instruction(Opcode.NOP)),
            encode(Instruction(Opcode.NOP)),
        ]
        result = assemble_inference_program(single_layer, num_layers=4)

        # 解码验证
        decoded = [decode(w) for w in result]
        opcodes = [d.opcode for d in decoded]

        assert Opcode.LOOP_START in opcodes
        assert Opcode.LOOP_END in opcodes
        assert Opcode.HALT in opcodes

        # LOOP_START imm=4 (4 层)
        loop_start = decoded[opcodes.index(Opcode.LOOP_START)]
        assert loop_start.imm == 4

    def test_strips_halt_from_single_layer(self):
        """单层指令末尾的 HALT 被去掉 (loop 内不 halt)"""
        from pllu_compiler.backend.program_assembler import assemble_inference_program
        from sim.isa import Opcode, encode, Instruction, decode

        single_layer = [
            encode(Instruction(Opcode.NOP)),
            encode(Instruction(Opcode.HALT)),  # 应被去掉
        ]
        result = assemble_inference_program(single_layer, num_layers=2)
        decoded = [decode(w) for w in result]
        opcodes = [d.opcode for d in decoded]

        # HALT 只出现在最后 (组装器追加的), 不在 loop 内
        halt_positions = [i for i, op in enumerate(opcodes) if op == Opcode.HALT]
        assert len(halt_positions) == 1
        assert halt_positions[0] == len(opcodes) - 1  # 最后一条

    def test_barrier_and_swap_inserted(self):
        """loop 尾部有 BARRIER + SWAP_BUFFER"""
        from pllu_compiler.backend.program_assembler import assemble_inference_program
        from sim.isa import Opcode, encode, Instruction, decode

        single_layer = [encode(Instruction(Opcode.NOP))]
        result = assemble_inference_program(single_layer, num_layers=2)
        decoded = [decode(w) for w in result]
        opcodes = [d.opcode for d in decoded]

        # BARRIER 在 LOOP_END 之前
        assert Opcode.BARRIER in opcodes
        assert Opcode.SWAP_BUFFER in opcodes
        barrier_idx = opcodes.index(Opcode.BARRIER)
        loop_end_idx = opcodes.index(Opcode.LOOP_END)
        assert barrier_idx < loop_end_idx

    def test_instruction_count_within_iram(self):
        """组装后总指令数 <= 256 (IRAM 限制)"""
        from pllu_compiler.backend.program_assembler import assemble_inference_program
        from sim.isa import encode, Instruction, Opcode

        # 200 条单层指令 — 加上 loop 包装可能超 256
        single_layer = [encode(Instruction(Opcode.NOP))] * 200
        result = assemble_inference_program(single_layer, num_layers=24)
        # 如果超 256, 应该 raise 或 warn
        # 对于小程序不应超
        single_small = [encode(Instruction(Opcode.NOP))] * 10
        result = assemble_inference_program(single_small, num_layers=24)
        assert len(result) <= 256


class TestGenerateLayerParamTable:
    def test_table_size(self):
        """24 层参数表 = 24 × 8B = 192B"""
        from pllu_compiler.backend.program_assembler import generate_layer_param_table

        table = generate_layer_param_table(
            num_layers=24,
            weight_base=0,
            weight_size_per_layer=3_500_000,
        )
        assert len(table) == 256  # 32 层 slot × 8B (硬件规格固定 32 slot)

    def test_offsets_incrementing(self):
        """每层偏移递增"""
        import struct
        from pllu_compiler.backend.program_assembler import generate_layer_param_table

        table = generate_layer_param_table(
            num_layers=4,
            weight_base=0,
            weight_size_per_layer=1024,
        )
        # 读取前 4 层的 weight_offset (每层 8B, offset 在 byte 0-1)
        offsets = []
        for i in range(4):
            off, = struct.unpack_from("<H", table, i * 8)
            offsets.append(off)
        # 偏移应递增
        assert offsets == sorted(offsets)
        assert offsets[1] > offsets[0]
```

- [ ] **Step 2: 运行测试确认失败**

```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -m pytest compiler/tests/pytest/test_program_assembler.py -v
```

Expected: FAIL, `ModuleNotFoundError`

- [ ] **Step 3: 实现 program_assembler.py**

```python
# compiler/python/pllu_compiler/backend/program_assembler.py
"""微程序组装器: 将编译器产出的单层指令包装为完整推理微程序。

输出结构:
  LOOP_START R13, num_layers
    [权重 DMA 前导 (可选)]
    [单层指令 (去掉末尾 HALT)]
    BARRIER
    SWAP_BUFFER
  LOOP_END R13
  HALT
"""

import struct
from sim.isa import Opcode, Instruction, encode, decode


def assemble_inference_program(
    single_layer_instructions: list[int],
    num_layers: int,
) -> list[int]:
    """将单层指令包装为多层 loop 微程序。

    Args:
        single_layer_instructions: 编译器产出的单层 ISA 指令 (32-bit int list)
        num_layers: 层数 (e.g. 24 for Qwen)

    Returns:
        完整微程序指令列表 (含 LOOP_START/END, BARRIER, HALT)
    """
    # 去掉单层末尾的 HALT (loop 内不 halt)
    layer_body = list(single_layer_instructions)
    while layer_body and decode(layer_body[-1]).opcode == Opcode.HALT:
        layer_body.pop()

    program = []

    # LOOP_START R13, num_layers
    program.append(encode(Instruction(Opcode.LOOP_START, imm=num_layers)))

    # 单层指令
    program.extend(layer_body)

    # 层间同步
    program.append(encode(Instruction(Opcode.BARRIER)))
    program.append(encode(Instruction(Opcode.SWAP_BUFFER)))

    # LOOP_END R13
    program.append(encode(Instruction(Opcode.LOOP_END)))

    # 程序结束
    program.append(encode(Instruction(Opcode.HALT)))

    return program


def generate_layer_param_table(
    num_layers: int,
    weight_base: int,
    weight_size_per_layer: int,
) -> bytes:
    """生成 L1 层参数表 (0x7E00-0x7FFF, 256B)。

    每层 8B: weight_offset(2B) + kv_offset(2B) + act_offset(2B) + pad(2B)
    硬件规格固定 32 个 slot (即使模型层数 < 32)。

    offset 单位: ×16 bytes (DMA 偏移规范)
    """
    table = bytearray(256)  # 32 slots × 8B

    for i in range(min(num_layers, 32)):
        slot_offset = i * 8
        # weight_offset: DRAM 中该层权重起始 / 16
        w_off = (weight_base + i * weight_size_per_layer) // 16
        # kv_offset, act_offset: 暂时填 0 (由运行时动态配置)
        struct.pack_into("<HHHxx", table, slot_offset,
                         w_off & 0xFFFF, 0, 0)

    return bytes(table)
```

- [ ] **Step 4: 运行测试**

```bash
python -m pytest compiler/tests/pytest/test_program_assembler.py -v
```

Expected: 全部 pass

- [ ] **Step 5: Commit**

```bash
git add compiler/python/pllu_compiler/backend/program_assembler.py compiler/tests/pytest/test_program_assembler.py
git commit -m "feat: program_assembler — 单层指令 → 多层 loop 微程序组装"
```

---

### Task 4: compile_model.py 离线编译脚本

**Files:**
- Create: `scripts/compile_model.py`

- [ ] **Step 1: 实现编译脚本**

```python
#!/usr/bin/env python3
"""离线编译: PyTorch 模型 → .pllu + weights + embedding。

用法:
  # Tiny 模型 (测试用)
  python scripts/compile_model.py --model tiny --output tiny_compiled/

  # Qwen2.5-0.5B
  python scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output qwen_compiled/
"""

import argparse
import sys
import struct
from pathlib import Path

import numpy as np
import torch


def build_tiny_model():
    """构建 tiny Transformer 用于流程验证。"""

    class TinyTransformerLayer(torch.nn.Module):
        def __init__(self, hidden=64, heads=4, kv_heads=2, ffn=128):
            super().__init__()
            self.attn_norm = torch.nn.RMSNorm(hidden)
            self.q_proj = torch.nn.Linear(hidden, hidden, bias=False)
            self.k_proj = torch.nn.Linear(hidden, kv_heads * (hidden // heads), bias=False)
            self.v_proj = torch.nn.Linear(hidden, kv_heads * (hidden // heads), bias=False)
            self.o_proj = torch.nn.Linear(hidden, hidden, bias=False)
            self.ffn_norm = torch.nn.RMSNorm(hidden)
            self.gate_proj = torch.nn.Linear(hidden, ffn, bias=False)
            self.up_proj = torch.nn.Linear(hidden, ffn, bias=False)
            self.down_proj = torch.nn.Linear(ffn, hidden, bias=False)

        def forward(self, x):
            # Attention (简化: 无 RoPE, 无 GQA expand, 直接 matmul)
            h = self.attn_norm(x)
            q = self.q_proj(h)
            k = self.k_proj(h)
            v = self.v_proj(h)
            # 简化 attention: 直接 q*k^T*v (无 softmax, 用于流程验证)
            attn = self.o_proj(q)  # 极简: 只做投影
            x = x + attn

            # FFN (SwiGLU)
            h = self.ffn_norm(x)
            gate = torch.nn.functional.silu(self.gate_proj(h))
            up = self.up_proj(h)
            x = x + self.down_proj(gate * up)
            return x

    class TinyModel(torch.nn.Module):
        def __init__(self, vocab=256, hidden=64, num_layers=2, heads=4, kv_heads=2, ffn=128):
            super().__init__()
            self.embed = torch.nn.Embedding(vocab, hidden)
            self.layers = torch.nn.ModuleList([
                TinyTransformerLayer(hidden, heads, kv_heads, ffn)
                for _ in range(num_layers)
            ])
            self.final_norm = torch.nn.RMSNorm(hidden)
            self.lm_head = torch.nn.Linear(hidden, vocab, bias=False)
            # Store config-like attributes
            self.hidden_size = hidden
            self.vocab_size = vocab
            self.num_layers = num_layers

        def forward(self, x):
            for layer in self.layers:
                x = layer(x)
            return self.final_norm(x)

    return TinyModel().eval().half()


def compile_and_export(model_name: str, output_dir: Path):
    """编译模型并导出所有产物。"""
    output_dir.mkdir(parents=True, exist_ok=True)

    if model_name == "tiny":
        model = build_tiny_model()
        num_layers = model.num_layers
        hidden_size = model.hidden_size
        vocab_size = model.vocab_size
        single_layer = model.layers[0]
        sample_input = torch.randn(1, 1, hidden_size, dtype=torch.float16)
    else:
        from transformers import AutoModelForCausalLM
        model = AutoModelForCausalLM.from_pretrained(
            model_name, torch_dtype=torch.float16,
            attn_implementation="eager",
        )
        num_layers = model.config.num_hidden_layers
        hidden_size = model.config.hidden_size
        vocab_size = model.config.vocab_size

        # 包装单层 (含 RoPE)
        rotary = model.model.rotary_emb

        class LayerWrapper(torch.nn.Module):
            def __init__(self, layer, rot):
                super().__init__()
                self.layer = layer
                self.rot = rot
            def forward(self, x):
                pos_ids = torch.zeros(1, x.shape[1], dtype=torch.long)
                cos_sin = self.rot(x, pos_ids)
                return self.layer(x, position_embeddings=cos_sin)

        single_layer = LayerWrapper(model.model.layers[0], rotary).eval()
        sample_input = torch.randn(1, 1, hidden_size, dtype=torch.float16)

    print(f"编译模型: {model_name}")
    print(f"  hidden={hidden_size}, layers={num_layers}, vocab={vocab_size}")

    # 1. 编译单层 → PlluHigh → PlluLow → ISA
    from pllu_compiler.frontend.torch_mlir_importer import TorchMlirImporter
    from pllu_compiler.passes.compile_pipeline import compile_high_module_to_pllu

    importer = TorchMlirImporter(single_layer, sample_input)
    high_module, compiler_model = importer.import_model()

    pllu_path = output_dir / "model.pllu"
    compiled = compile_high_module_to_pllu(high_module, pllu_path)
    single_layer_insts = compiled.programs[0].instructions
    print(f"  单层指令数: {len(single_layer_insts)}")

    # 2. 组装为多层 loop 微程序
    from pllu_compiler.backend.program_assembler import (
        assemble_inference_program, generate_layer_param_table,
    )

    full_program = assemble_inference_program(single_layer_insts, num_layers)
    print(f"  组装后指令数: {len(full_program)} (IRAM limit: 256)")
    if len(full_program) > 256:
        print(f"  WARNING: 超过 IRAM 256 限制!")

    # 重新写 .pllu (用组装后的程序)
    from pllu_compiler.common.model import CompilerModel, CompilerHeader, CompilerProgram
    from pllu_compiler.backend.pllu_writer import PlluWriter

    assembled_model = CompilerModel(
        header=compiled.header,
        programs=[CompilerProgram(prog_type=0, instructions=full_program)],
        cos_table=compiled.cos_table,
        sin_table=compiled.sin_table,
        layers=compiled.layers,
    )
    PlluWriter.write(assembled_model, pllu_path)

    # 3. 导出层参数表
    # 估算每层权重大小 (from state_dict)
    sd = model.state_dict() if model_name == "tiny" else model.model.state_dict()
    layer_weight_sizes = []
    for i in range(num_layers):
        prefix = f"layers.{i}."
        size = sum(v.numel() * 2 for k, v in sd.items() if prefix in k)  # FP16 = 2B
        layer_weight_sizes.append(size)
    avg_size = sum(layer_weight_sizes) // max(len(layer_weight_sizes), 1)

    param_table = generate_layer_param_table(num_layers, 0, avg_size)
    (output_dir / "layer_params.bin").write_bytes(param_table)

    # 4. 导出权重 (所有层, 连续 FP16)
    weight_data = bytearray()
    for i in range(num_layers):
        prefix = f"layers.{i}."
        for k, v in sd.items():
            if prefix in k:
                weight_data.extend(v.half().numpy().tobytes())
    (output_dir / "weights.bin").write_bytes(weight_data)
    print(f"  权重大小: {len(weight_data) / 1024 / 1024:.1f} MB")

    # 5. 导出 embedding + lm_head
    if model_name == "tiny":
        embed_weight = model.embed.weight.detach().half().numpy()
        lm_head_weight = model.lm_head.weight.detach().half().numpy()
    else:
        embed_weight = model.model.embed_tokens.weight.detach().half().numpy()
        lm_head_weight = model.lm_head.weight.detach().half().numpy()

    np.save(output_dir / "embed.npy", embed_weight)
    np.save(output_dir / "lm_head.npy", lm_head_weight)
    print(f"  Embedding: {embed_weight.shape}, LM Head: {lm_head_weight.shape}")

    # 6. 保存 metadata
    import json
    meta = {
        "model_name": model_name,
        "hidden_size": hidden_size,
        "num_layers": num_layers,
        "vocab_size": vocab_size,
        "weight_size_per_layer": avg_size,
        "total_instructions": len(full_program),
    }
    (output_dir / "metadata.json").write_text(json.dumps(meta, indent=2))

    print(f"编译完成 → {output_dir}/")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="编译 PLLU 模型")
    parser.add_argument("--model", required=True, help="tiny 或 HuggingFace model ID")
    parser.add_argument("--output", required=True, help="输出目录")
    args = parser.parse_args()
    compile_and_export(args.model, Path(args.output))
```

- [ ] **Step 2: 测试 tiny 编译**

```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python scripts/compile_model.py --model tiny --output /tmp/tiny_compiled/
ls -la /tmp/tiny_compiled/
```

Expected: model.pllu + weights.bin + embed.npy + lm_head.npy + metadata.json + layer_params.bin

- [ ] **Step 3: Commit**

```bash
git add scripts/compile_model.py
git commit -m "feat: compile_model.py 离线编译脚本 (tiny + HuggingFace)"
```

---

### Task 5: run_inference.py 推理驱动

**Files:**
- Create: `scripts/run_inference.py`

- [ ] **Step 1: 实现推理脚本**

```python
#!/usr/bin/env python3
"""PLLU 推理驱动: 加载编译产物, 在仿真器中执行推理。

用法:
  # Tiny 模型
  python scripts/run_inference.py --model-dir tiny_compiled/ --prompt "hello" --max-tokens 5

  # Qwen2.5-0.5B
  python scripts/run_inference.py --model-dir qwen_compiled/ \
    --tokenizer Qwen/Qwen2.5-0.5B --prompt "1+1=" --max-tokens 20
"""

import argparse
import json
import sys
import time
from pathlib import Path

import numpy as np


def load_compiled_model(model_dir: Path):
    """加载编译产物。"""
    from sim.loader import PlluModelLoader

    meta = json.loads((model_dir / "metadata.json").read_text())
    pllu_model = PlluModelLoader.load(str(model_dir / "model.pllu"))
    weights = (model_dir / "weights.bin").read_bytes()
    embed = np.load(model_dir / "embed.npy")
    lm_head = np.load(model_dir / "lm_head.npy")
    param_table = (model_dir / "layer_params.bin").read_bytes()

    return meta, pllu_model, weights, embed, lm_head, param_table


def setup_tile(meta, pllu_model, weights, param_table):
    """初始化仿真器 Tile。"""
    from sim.tile import Tile

    hidden = meta["hidden_size"]
    num_pllus = 64 if meta["model_name"] != "tiny" else 8
    rows = 8 if num_pllus == 64 else 2
    cols = 8 if num_pllus == 64 else 4

    # DRAM 大小: 权重 + KV Cache + activation buffer
    dram_size = len(weights) + 32 * 1024 * 1024  # 权重 + 32MB buffer
    dram_size = max(dram_size, 4 * 1024 * 1024)  # 最小 4MB

    tile = Tile(rows, cols, dram_size=dram_size)

    # 写入权重到 DRAM
    tile.dram_write_block(0, weights)

    # 写入层参数表到每个 PLLU 的 L1 (0x7E00)
    for pllu in tile.pllus:
        pllu.l1.write_block(0x7E00, param_table, is_dma=False)

    # 加载微程序
    tile.load_program(pllu_model.programs[0].instructions)

    # 设置 PLLU IDs
    tile.write_pllu_ids()

    # RoPE 表写入 L2
    if pllu_model.cos_table is not None:
        rope_data = pllu_model.cos_table.tobytes() + pllu_model.sin_table.tobytes()
        tile.l2.write_block(0x700000, rope_data)

    return tile


def run_inference(tile, meta, embed, lm_head, prompt_tokens, max_tokens, tokenizer=None):
    """执行推理: token 循环。"""
    hidden_size = meta["hidden_size"]
    generated = []

    total_tokens = len(prompt_tokens) + max_tokens
    for pos in range(total_tokens):
        if pos < len(prompt_tokens):
            current_token = prompt_tokens[pos]
            phase = "prefill"
        else:
            current_token = next_token
            phase = "decode"

        # 1. Embedding 查表 (numpy)
        embedding = embed[current_token].astype(np.float16)  # [hidden]

        # 2. 写入仿真器 DRAM (input activation 区)
        input_addr = len(meta.get("_weights_bytes", b"")) + 16 * 1024 * 1024
        tile.dram_write_block(input_addr, embedding.tobytes())

        # 3. 设置 position
        tile.write_position(pos)

        # 4. 运行 (PLLU 自治执行所有层)
        t0 = time.time()
        cycles = tile.run(max_cycles=100_000_000)
        elapsed = time.time() - t0

        if cycles >= 100_000_000:
            print(f"\nWARNING: 仿真超时 at pos={pos}, cycles={cycles}")
            break

        # 5. 读回最终 hidden state
        # 微程序 HALT 前应 DMA hidden → DRAM output region
        output_addr = input_addr + hidden_size * 2
        raw = tile.dram_read_block(output_addr, hidden_size * 2)
        hidden = np.frombuffer(raw, dtype=np.float16).copy()

        # 6. LM Head (numpy)
        logits = (hidden.astype(np.float32) @ lm_head.astype(np.float32).T).astype(np.float16)
        next_token = int(np.argmax(logits))

        # 7. 输出
        if phase == "decode":
            generated.append(next_token)
            if tokenizer:
                text = tokenizer.decode([next_token])
                print(text, end="", flush=True)
            else:
                print(f"[{next_token}]", end="", flush=True)

            if tokenizer and next_token == tokenizer.eos_token_id:
                break

        # 进度
        print(f"\n  [{phase}] pos={pos}, token={current_token}, cycles={cycles}, "
              f"time={elapsed:.1f}s", file=sys.stderr)

    print()  # 最后换行
    return generated


def main():
    parser = argparse.ArgumentParser(description="PLLU 推理")
    parser.add_argument("--model-dir", required=True, help="编译产物目录")
    parser.add_argument("--tokenizer", default=None, help="HuggingFace tokenizer ID")
    parser.add_argument("--prompt", default="hello", help="输入提示词")
    parser.add_argument("--max-tokens", type=int, default=10, help="最大生成 token 数")
    args = parser.parse_args()

    model_dir = Path(args.model_dir)

    # 加载
    print(f"加载模型: {model_dir}")
    meta, pllu_model, weights, embed, lm_head, param_table = load_compiled_model(model_dir)
    meta["_weights_bytes"] = weights  # 暂存用于地址计算

    # Tokenizer
    tokenizer = None
    if args.tokenizer:
        from transformers import AutoTokenizer
        tokenizer = AutoTokenizer.from_pretrained(args.tokenizer)
        prompt_tokens = tokenizer.encode(args.prompt)
    else:
        # Tiny 模型: 简单 ASCII 编码
        prompt_tokens = [ord(c) % meta["vocab_size"] for c in args.prompt]

    print(f"Prompt: {args.prompt} → tokens: {prompt_tokens}")

    # 初始化
    print("初始化仿真器...")
    tile = setup_tile(meta, pllu_model, weights, param_table)

    # 推理
    print("开始推理:")
    generated = run_inference(
        tile, meta, embed, lm_head,
        prompt_tokens, args.max_tokens, tokenizer,
    )
    print(f"\n生成了 {len(generated)} 个 token")


if __name__ == "__main__":
    main()
```

- [ ] **Step 2: 测试 tiny 推理 (端到端)**

```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate

# 先编译
python scripts/compile_model.py --model tiny --output /tmp/tiny_compiled/

# 再推理
python scripts/run_inference.py --model-dir /tmp/tiny_compiled/ --prompt "hi" --max-tokens 3
```

Expected: 输出 3 个 token（随机数字），每个 token 的 cycle/time 打印在 stderr。

这一步很可能会遇到问题（DMA 地址、Barrier 行为等），需要迭代调试。

- [ ] **Step 3: Commit**

```bash
git add scripts/run_inference.py
git commit -m "feat: run_inference.py 推理驱动 (token 循环 + 仿真器执行)"
```

---

## Chunk 3: Phase 3-4 — Qwen 全链路 + 测试

### Task 6: Qwen 编译 + 推理

**Files:**
- 无新增文件，使用 Task 4-5 的脚本

- [ ] **Step 1: 编译 Qwen2.5-0.5B**

```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output /tmp/qwen_compiled/
```

Expected: 编译成功，报告指令数（可能超 256 IRAM 限制 — 如果超了需要回到设计讨论分段执行策略）。

- [ ] **Step 2: 运行 Qwen 推理**

```bash
python scripts/run_inference.py \
  --model-dir /tmp/qwen_compiled/ \
  --tokenizer Qwen/Qwen2.5-0.5B \
  --prompt "1+1=" \
  --max-tokens 5
```

这会很慢（预期每 token 30-60 分钟）。先只生成 1-2 个 token 验证。

- [ ] **Step 3: 记录结果和问题**

将发现写入 `devlog/findings/e2e-inference-findings.md`。

- [ ] **Step 4: Commit**

```bash
git add devlog/findings/e2e-inference-findings.md
git commit -m "docs: E2E 推理首次运行发现"
```

---

### Task 7: E2E 测试 + 精度验证

**Files:**
- Create: `compiler/tests/pytest/test_inference_e2e.py`

- [ ] **Step 1: 写测试**

```python
"""E2E 推理测试。"""
import pytest
import numpy as np
import tempfile
from pathlib import Path


def _has_torch_mlir():
    try:
        import torch_mlir
        return True
    except ImportError:
        return False


@pytest.mark.skipif(not _has_torch_mlir(), reason="torch-mlir not installed")
class TestTinyInferenceE2E:
    """Tiny 模型端到端推理验证。"""

    def test_compile_tiny(self):
        """tiny 模型编译成功"""
        import subprocess, sys
        with tempfile.TemporaryDirectory() as tmp:
            result = subprocess.run(
                [sys.executable, "scripts/compile_model.py",
                 "--model", "tiny", "--output", tmp],
                capture_output=True, text=True, timeout=120,
            )
            assert result.returncode == 0, f"编译失败: {result.stderr}"
            assert (Path(tmp) / "model.pllu").exists()
            assert (Path(tmp) / "weights.bin").exists()
            assert (Path(tmp) / "embed.npy").exists()

    def test_program_assembler_integration(self):
        """编译 + 组装: 指令数合理"""
        import subprocess, sys, json
        with tempfile.TemporaryDirectory() as tmp:
            subprocess.run(
                [sys.executable, "scripts/compile_model.py",
                 "--model", "tiny", "--output", tmp],
                capture_output=True, text=True, timeout=120,
            )
            meta = json.loads((Path(tmp) / "metadata.json").read_text())
            assert meta["total_instructions"] <= 256, \
                f"指令数 {meta['total_instructions']} 超过 IRAM 限制"
            assert meta["total_instructions"] > 5, "指令数太少"


@pytest.mark.slow
@pytest.mark.skipif(not _has_torch_mlir(), reason="torch-mlir not installed")
class TestQwenInferenceE2E:
    """Qwen2.5-0.5B 推理验证 (慢速测试)。"""

    def test_compile_qwen(self):
        """Qwen 编译成功"""
        import subprocess, sys
        with tempfile.TemporaryDirectory() as tmp:
            result = subprocess.run(
                [sys.executable, "scripts/compile_model.py",
                 "--model", "Qwen/Qwen2.5-0.5B", "--output", tmp],
                capture_output=True, text=True, timeout=600,
            )
            assert result.returncode == 0, f"编译失败: {result.stderr}"
```

- [ ] **Step 2: 运行快速测试**

```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -m pytest compiler/tests/pytest/test_inference_e2e.py::TestTinyInferenceE2E -v
```

Expected: pass

- [ ] **Step 3: Commit**

```bash
git add compiler/tests/pytest/test_inference_e2e.py
git commit -m "test: E2E 推理测试 (tiny compile + Qwen compile @slow)"
```

---

### Task 8: 更新 PROGRESS.md

- [ ] **Step 1: 更新进度**

更新 PROGRESS.md 反映 E2E 推理 demo 状态。

- [ ] **Step 2: Commit**

```bash
git add PROGRESS.md
git commit -m "docs: 更新 PROGRESS.md — E2E 推理 demo 完成"
```
