# Step 10: Tile 级 64 PLLU 协作 实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 创建 Tile 类集成 64 PLLU，通过手写微程序验证 GEMM/LayerNorm/Attention/FFN/Transformer 的端到端正确性。

**Architecture:** Tile 类封装 64 Pllu + MeshNetwork + L2Sram + BarrierUnit + DRAM，暴露 RISC-V 视角接口。测试代码充当 RISC-V 固件角色，构造微程序+数据后调用 Tile.run()。从简单 FP16 GEMM 开始，逐步增加复杂度到完整 Transformer。

**Tech Stack:** Python 3.10+, numpy, pytest

**Spec:** `docs/superpowers/specs/2026-03-19-step10-tile-integration-design.md`

---

## Chunk 1: Tile 类 + 简化 GEMM

### Task 1: Tile 类基础设施

**Files:**
- Create: `sim/tile.py`（重写现有空文件）
- Test: 内联在 Task 2 中

- [ ] **Step 1: 实现 sim/tile.py**

```python
"""PLLU-T1 Tile仿真: 64 PLLU + Mesh + L2 + DRAM

模拟完整 Tile 硬件, 暴露 RISC-V 固件视角接口。
Python 测试代码充当 RISC-V 固件角色。
"""
import numpy as np
from sim.pllu import Pllu
from sim.l2_sram import L2Sram
from sim.mesh import MeshNetwork
from sim.barrier import BarrierUnit


class Tile:
    """完整 Tile: 64 PLLU + 8×8 Mesh + 8MB L2 + DRAM"""

    def __init__(self, rows: int = 8, cols: int = 8,
                 dram_size: int = 256 * 1024 * 1024):
        self.rows = rows
        self.cols = cols
        self.num_pllus = rows * cols
        self.dram = bytearray(dram_size)
        self.l2 = L2Sram()
        self.barrier = BarrierUnit(num_pllus=self.num_pllus)
        self.mesh = MeshNetwork(rows, cols)
        self.pllus = [
            Pllu(i,
                 dram_read=self._dram_read,
                 dram_write=self._dram_write,
                 message_unit=self.mesh.units[i],
                 barrier_unit=self.barrier,
                 l2=self.l2)
            for i in range(self.num_pllus)
        ]

    def _dram_read(self, addr: int, size: int) -> bytes:
        addr = addr % len(self.dram)
        return bytes(self.dram[addr:addr + size])

    def _dram_write(self, addr: int, data) -> None:
        addr = addr % len(self.dram)
        if isinstance(data, np.ndarray):
            data = data.tobytes()
        self.dram[addr:addr + len(data)] = data

    def dram_write_block(self, addr: int, data: bytes | np.ndarray) -> None:
        """Host/RISC-V 写入 DRAM"""
        if isinstance(data, np.ndarray):
            data = data.tobytes()
        self.dram[addr:addr + len(data)] = data

    def dram_read_block(self, addr: int, size: int) -> bytes:
        """Host/RISC-V 从 DRAM 读取"""
        return bytes(self.dram[addr:addr + size])

    def load_program(self, program: list[int]) -> None:
        """加载微程序到所有 PLLU"""
        for pllu in self.pllus:
            pllu.sequencer.load_program(program)

    def set_dma_bases(self, weight: int = 0, kv: int = 0, act: int = 0) -> None:
        """配置所有 PLLU 的 DMA 基地址"""
        for pllu in self.pllus:
            pllu.dma.set_base(0, weight)
            pllu.dma.set_base(1, kv)
            pllu.dma.set_base(2, act)

    def write_pllu_ids(self) -> None:
        """写 R1=pllu_id 到各 PLLU"""
        for pllu in self.pllus:
            pllu.sequencer.regs[1] = pllu.pllu_id

    def write_position(self, pos: int) -> None:
        """写 R2=current_position 到所有 PLLU"""
        for pllu in self.pllus:
            pllu.sequencer.regs[2] = pos

    def run(self, max_cycles: int = 1_000_000) -> int:
        """顶层 tick 驱动循环, 返回执行周期数"""
        for cycle in range(max_cycles):
            all_halted = True
            for pllu in self.pllus:
                if pllu.sequencer.step():
                    all_halted = False
            self.mesh.tick()
            self.barrier.tick()
            for pllu in self.pllus:
                pllu.check_wakeup()
            # barrier 自动 reset
            if self.barrier.is_released():
                all_resumed = all(
                    not p.sequencer.stalled or p.sequencer.stall_reason != "barrier"
                    for p in self.pllus
                )
                if all_resumed:
                    self.barrier.reset()
            if all_halted:
                return cycle + 1
        return max_cycles
```

- [ ] **Step 2: 提交**

```bash
git add sim/tile.py
git commit -m "feat(tile): Tile类 — 64 PLLU + Mesh + L2 + DRAM + RISC-V接口"
```

### Task 2: 简化 GEMM 测试（FP16, 小规模验证 Tile 正确性）

先用 FP16 模式 + 小规模（每 PLLU 做单次 8×8 矩阵乘）验证 Tile 基本工作，不直接跳到 4096×4096。

**Files:**
- Create: `sim/test/test_gemm.py`（重写空文件）

- [ ] **Step 1: 写简化 GEMM 测试**

```python
"""64 PLLU 协作 GEMM 测试"""
import numpy as np
import pytest
from sim.tile import Tile
from sim.isa import Opcode, Instruction, encode


def cosine_similarity(a, b):
    """余弦相似度"""
    a, b = a.flatten().astype(float), b.flatten().astype(float)
    return np.dot(a, b) / (np.linalg.norm(a) * np.linalg.norm(b) + 1e-10)


class TestGemmBasic:
    """基本 GEMM: 每 PLLU 独立做 8×8 FP16 矩阵乘"""

    def test_tile_gemm_independent(self):
        """64 PLLU 各自独立做 8×8 矩阵乘, 验证 Tile 基本工作"""
        tile = Tile(rows=8, cols=8, dram_size=1024*1024)
        np.random.seed(42)

        # 每 PLLU 的权重和输入不同: 用 pllu_id 作 seed
        # 权重存 DRAM: pllu_id × 256B 偏移 (8×8 FP16 = 128B weight + 16B input)
        all_expected = []
        for i in range(64):
            np.random.seed(i)
            w = np.random.randn(8, 8).astype(np.float16)
            x = np.random.randn(8).astype(np.float16)
            offset = i * 256
            tile.dram_write_block(offset, w.tobytes())
            tile.dram_write_block(offset + 128, x.tobytes())
            expected = (w.astype(np.float32) @ x.astype(np.float32)).astype(np.float16)
            all_expected.append(expected)

        # 微程序: DMA 加载权重+输入 → MAC → DMA 写回结果
        # R1 = pllu_id, 用于计算 DRAM 偏移
        prog = [
            # R3 = pllu_id × 256 (DRAM 偏移 = R1 × 16 × 16)
            encode(Instruction(Opcode.LOAD_IMM, dst=4, imm=16)),
            encode(Instruction(Opcode.MUL_R, dst=3, src1=1, src2=4)),
            # DMA: DRAM[R3×16] → L1[0x000], length=128B(8块×16B)
            encode(Instruction(Opcode.LOAD_IMM, dst=5, imm=0)),  # L1 dst = 0
            encode(Instruction(Opcode.DMA_REQ, src1=3, src2=5, imm=8)),  # 8×16=128B, base=WEIGHT, dir=DRAM→L1
            # DMA: DRAM[R3×16+128] → L1[0x100], length=16B
            encode(Instruction(Opcode.LOAD_IMM, dst=6, imm=8)),  # R3+8 = offset+128B/16
            encode(Instruction(Opcode.ADD_R, dst=6, src1=3, src2=6)),
            encode(Instruction(Opcode.LOAD_IMM, dst=7, imm=0x100 // 16)),
            encode(Instruction(Opcode.DMA_REQ, src1=6, src2=7, imm=1)),  # 1×16=16B
            # MAC FP16 模式
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),  # mode=FP16
            # MAC_START: weight=0, input=0x100/16
            encode(Instruction(Opcode.LOAD_IMM, dst=8, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=9, imm=0x100 // 16)),
            encode(Instruction(Opcode.MAC_START, src1=8, src2=9, imm=1)),
            # 结果在 L1[0x100], DMA 写回 DRAM[R3×16+128]
            encode(Instruction(Opcode.DMA_REQ, src1=7, src2=6,
                               imm=1 | (0 << 10) | (1 << 12))),  # L1→DRAM
            encode(Instruction(Opcode.HALT)),
        ]
        tile.load_program(prog)
        tile.write_pllu_ids()
        tile.set_dma_bases(weight=0)
        cycles = tile.run(max_cycles=100000)

        # 验证每个 PLLU 的结果
        for i in range(64):
            result_bytes = tile.dram_read_block(i * 256 + 128, 16)
            result = np.frombuffer(result_bytes, dtype=np.float16)
            sim = cosine_similarity(result, all_expected[i])
            assert sim > 0.99, f"PLLU {i}: cosine_sim={sim:.4f}"
```

- [ ] **Step 2: 运行测试**

Run: `pytest sim/test/test_gemm.py::TestGemmBasic -v`
Expected: PASS

- [ ] **Step 3: 提交**

```bash
git add sim/test/test_gemm.py
git commit -m "test(gemm): 64 PLLU独立8×8 FP16 GEMM基本验证"
```

---

## Chunk 2: LayerNorm + FFN

### Task 3: LayerNorm（L2 全局归约）

**Files:**
- Create: `sim/test/test_layernorm.py`（重写空文件）

- [ ] **Step 1: 实现 LayerNorm 测试**

测试策略：使用小规模（每 PLLU 持有 8 个 FP16 元素，总维度 = num_pllus × 8）验证 L2 全局归约的正确性。使用 4×4=16 PLLU 而非 64 以加速测试。

测试需要实现：
1. Python 辅助函数 `build_layernorm_program(num_pllus, elements_per_pllu)` 生成微程序
2. 微程序逻辑：
   - 每 PLLU 用 REDUCE_OP SUM 计算本地 sum 和 sum_sq
   - DMA L1→L2 写入 partial sums
   - BARRIER 同步
   - DMA L2→L1 读回所有 partial sums
   - 本地计算 mean/var
   - VEC 归一化 + gamma/beta
3. vs numpy `(x - mean) / sqrt(var + eps) * gamma + beta`

由于微程序构造复杂，实现者应：
- 参考 `sim/test/test_pllu.py` 中的 TestGemm/TestActivation 模式
- 使用 `encode(Instruction(...))` 构造微程序
- L2 临时区地址 0x780000
- 每 PLLU 只处理 8 个元素（1 次 REDUCE_OP 覆盖）

关键验证点：Barrier 同步 + L2 读写 + Reduce + VEC 操作的协作

- [ ] **Step 2: 运行测试**

Run: `pytest sim/test/test_layernorm.py -v`
Expected: PASS

- [ ] **Step 3: 提交**

```bash
git add sim/test/test_layernorm.py
git commit -m "test(layernorm): LayerNorm + L2全局归约验证"
```

### Task 4: FFN（L2 All-Gather）

**Files:**
- Create: `sim/test/test_ffn.py`（重写空文件）

- [ ] **Step 1: 实现 FFN 测试**

测试策略：小规模（4×4=16 PLLU, 每 PLLU 处理 FFN 隐藏维度的 1/16）。

微程序逻辑：
1. MAC(W_gate, x) → gate
2. MAC(W_up, x) → up
3. SET_LUT SiLU → LUT_EXEC gate → gate_activated
4. VEC MUL(gate_activated, up) → hidden
5. DMA L1→L2(pllu_id × chunk_size) — all-gather
6. BARRIER
7. DMA L2→L1 — 读回完整 hidden
8. MAC(W_down, full_hidden_chunk) → output

测试验证：vs numpy `W_down @ (silu(W_gate @ x) * (W_up @ x))`

简化：使用 FP16 模式的 MAC，每个 PLLU 负责 gate/up 的 8 个输出元素。

- [ ] **Step 2: 运行测试**

Run: `pytest sim/test/test_ffn.py -v`
Expected: PASS

- [ ] **Step 3: 提交**

```bash
git add sim/test/test_ffn.py
git commit -m "test(ffn): FFN + L2 all-gather验证"
```

---

## Chunk 3: Attention + Transformer

### Task 5: Attention（简化版：scaled dot-product, 无 GQA）

**Files:**
- Create: `sim/test/test_attention.py`（重写空文件）

- [ ] **Step 1: 实现 Attention 测试**

测试策略：先验证单头 scaled dot-product attention 的正确性，使用 4 PLLU（2×2 Mesh），每 PLLU 负责 Q 向量的 8 个元素（head_dim=32, 32/4=8）。

微程序逻辑（简化版，不含 GQA/RoPE/KV Cache 写入）：
1. Q/K/V 已预先计算好存入 L1
2. 对 KV Cache 中每个位置 t（LOOP seq_len 次）：
   - DMA 加载 K_t, V_t 到 L1
   - VEC MUL Q, K_t → products
   - REDUCE_OP SUM products → score
   - Online softmax 更新（用寄存器算术 + LUT exp）
3. 最终 output / sum

关键验证点：online softmax 的数值正确性

由于 online softmax 微程序非常复杂（需要多个 LUT 调用、VEC 操作、寄存器算术），实现者应：
- 先用 Python 函数验证 online softmax 算法正确性
- 再将其翻译为微程序指令
- 使用 seq_len=4 或 8 的极小规模测试

- [ ] **Step 2: 运行测试**

Run: `pytest sim/test/test_attention.py -v`
Expected: PASS

- [ ] **Step 3: 提交**

```bash
git add sim/test/test_attention.py
git commit -m "test(attention): 单头attention + online softmax验证"
```

### Task 6: 完整 Transformer 层

**Files:**
- Create: `sim/test/test_transformer.py`（重写空文件）

- [ ] **Step 1: 实现 Transformer 测试**

测试策略：使用已验证的子组件（GEMM/LayerNorm/Attention/FFN）组合成完整 Transformer 层。使用 4×4=16 PLLU，小型配置（hidden=128, heads=4, head_dim=32）。

测试实现方式有两种选择：
- **(A)** 编写一个完整的微程序（可能超过 IRAM 256 条限制）
- **(B)** Python 测试代码逐步调用子模块（模拟 RISC-V 分阶段启动），验证整体数据流

选择 **(B)** — Python 编排 + 多个微程序阶段：
1. 阶段 1: 加载 LayerNorm1 微程序 → run() → 收集结果
2. 阶段 2: 加载 Attention 微程序 → run() → 收集结果 + 残差
3. 阶段 3: 加载 LayerNorm2 微程序 → run()
4. 阶段 4: 加载 FFN 微程序 → run() → 收集结果 + 残差

最终结果 vs numpy 参考实现余弦相似度 > 0.99。

注意：这种分阶段方式与真实硬件（PLLUs 自主执行 32 层）不同，但在功能验证层面等价 — 每个阶段的微程序逻辑就是完整微程序中的对应片段。

- [ ] **Step 2: 运行测试**

Run: `pytest sim/test/test_transformer.py -v`
Expected: PASS

- [ ] **Step 3: 提交**

```bash
git add sim/test/test_transformer.py
git commit -m "test(transformer): 完整单层Transformer验证"
```

### Task 7: 全规模 GEMM 4096×4096（验收）

**Files:**
- Modify: `sim/test/test_gemm.py`（追加）

- [ ] **Step 1: 追加全规模 GEMM 测试**

追加 `TestGemmFullScale` 类：
- 4096×4096 FP16 权重 × 4096 FP16 激活（先用 FP16 验证，W4A4 后续补充）
- 64 PLLU 按行分布（每 PLLU 64 行）
- 需要双层循环微程序：外层 8 轮 × 内层 512 次 MAC_START
- vs numpy 余弦相似度 > 0.99

注意：此测试可能较慢（64 PLLU × 512 次 MAC），设置合理的 max_cycles。

- [ ] **Step 2: 运行测试**

Run: `pytest sim/test/test_gemm.py -v`
Expected: ALL PASS

- [ ] **Step 3: 提交**

```bash
git add sim/test/test_gemm.py
git commit -m "test(gemm): 全规模GEMM 4096×4096验收测试"
```

### Task 8: 收尾

**Files:**
- Modify: `PROGRESS.md`

- [ ] **Step 1: 运行全部测试**

Run: `pytest sim/test/ -v`
Expected: ALL PASS (除 scipy 预存在失败)

- [ ] **Step 2: 更新 PROGRESS.md**

Phase 0 仿真器开发完成。

- [ ] **Step 3: 提交**

```bash
git add PROGRESS.md
git commit -m "docs: Step 10完成 — Phase 0仿真器开发全部完成"
```
