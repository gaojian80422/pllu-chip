# Step 64 Findings: RT-FULL-2 — DMA 地址双重左移根因

## 目标

收口 RT-FULL-2: 64-PLLU fullSim hidden state 与 Python sim 不匹配 (512/512, max_diff=7.07)。

## 现象

hidden_dim barrier (rel#5, PC=236, imm=0x200=512) 时：
- 所有 64 PLLU 的 L1[word0] = 全零
- Python sim 参考值为非零 (e.g., PLLU 0: [1.094, -4.11, 1.406, ...])
- 直接原因: VEC_MUL (PC=234) 将归一化值乘以 gamma → 全零，因为 gamma 未被加载

## 根因追踪

### Phase 1: L1 写入追踪

用稀疏采样探针 (每 128 cycles 读 mem[0]) + 触发式精确追踪定位 mem[0] 变化时间线：

1. cycle~4480, PC=1142: 初始嵌入值 → attention 输出 (正常计算写入)
2. cycle~13568, PC=233: `0x9923...` → `0x80008000800000008000800080000000` (FP16 ±0 模式)
3. cycle~13696, PC=236: `0x80008000...` → 全零

### Phase 2: 微码分析

PC=228-235 的指令序列 (rmsnorm 末段):
```
PC=228: VEC_ADD R5=R5, R12(=2320), imm=2  # 加 bias (从 L1[word2320])
PC=231: DMA_REQ R7, R4(=272), len=1       # 加载 gamma 从 DRAM
PC=232: DMA_WAIT
PC=234: VEC_MUL R5=R5, R12(=2320), imm=0  # 乘 gamma (从 L1[word2320])
PC=235: BARRIER imm=512                    # hidden_dim 刷新
```

### Phase 3: gamma 地址验证

转储 PLLU 0 的 L1 mem[2320]:
```
PLLU0 mem[2320](gamma_R12_2320) = 0x00000000000000000000000000000000 ZERO
```

gamma 应由 DMA (PC=231) 从 DRAM 加载到 L1[word2320]，但实际未被加载。

### Phase 4: DMA 地址链追踪 → 发现双重左移

**Sequencer (Sequencer.scala:825):**
```scala
io.dma.dstAddr := (src2Val.asUInt.resize(16) |<< 4).resized  // R4 × 16 = 272 × 16 = 4352
```

**DmaController (DmaController.scala:394,401):**
```scala
val dstOff16 = (desc.dstAddr << 4).resize(16 bits)    // 4352 × 16 = 69632
l1AddrReg := dstOff16                                  // 截断到 16-bit = 4096 (!= 4352)
```

**Python sim (sequencer.py:440):**
```python
cb(self._read_reg_u16(inst.src1) * 16,   # 一次 ×16
   self._read_reg_u16(inst.src2) * 16,   # 一次 ×16
   length, base_sel, direction)
```

Python sim 的 DmaController 直接使用 write_offset，不再移位。RTL 的 DmaController 又做了一次 `<< 4`。

**结果**: L1 目标地址被双重左移 (×256 instead of ×16)，DMA 写到错误的物理 word，gamma 未被加载。同样影响 srcOffset (DRAM 读地址也错)。

### 不一致性分析

| 路径 | Sequencer 移位 | DmaController 移位 | 总移位 | 正确性 |
|------|---------------|-------------------|--------|--------|
| DMA_REQ srcOffset | `<< 4` ✗ | `<< 4` | `<< 8` | ✗ 双重 |
| DMA_REQ dstAddr | `<< 4` ✗ | `<< 4` | `<< 8` | ✗ 双重 |
| DMA_REQ_2D srcOffset | `<< 4` | 直接用 (rowLength) | `<< 4` | ✓ 单次 |
| DMA_REQ_2D dstAddr | `<< 4` | 直接用 (srcStride) | `<< 4` | ✓ 单次 |

## 修复

移除 Sequencer DMA_REQ 中 srcOffset 和 dstAddr 的预移位：
```scala
// Before (BUG):
io.dma.srcOffset := (src1Val.asUInt.resize(16) |<< 4).resized
io.dma.dstAddr   := (src2Val.asUInt.resize(16) |<< 4).resized

// After (FIX):
io.dma.srcOffset := src1Val.asUInt.resize(16)
io.dma.dstAddr   := src2Val.asUInt.resize(16)
```

DMA_REQ_2D 保持不变（其 srcOffset/dstAddr 语义不同，被 PlluSocCore 重映射为 rowLength/srcStride）。

## 修复验证结果

### 修复生效 — gamma 不再为零

| 指标 | 修复前 | 修复后 |
|------|--------|--------|
| rel#5 mem[0] (hidden output) | 全零 | `0x3aec3c4b3a883fd23a283c4b39903cef` (非零) |
| rel#5 mem[2320] (gamma) | `0x000...` (全零) | `0x30d63022ac06a4289fcc3038b0b7adb5` (非零) |
| max_diff vs Python sim | 7.07 | 141.97 |
| 6 层总 cycles | 3.51M | 3.51M (不变) |

### 残留偏差分析

修复后 gamma 值偏小 (~0.03-0.09)，而 Python sim 的 final_norm gamma 为 [9.336, 11.125, 9.68, ...]（~100x 差异）。可能原因：

1. **DRAM 读偏移仍有问题**: DMA srcOffset 的 `<<4` 可能还有其他路径的偏差
2. **DMA descriptor queue 的 srcOffset/dstAddr 语义混淆**: DMA_REQ_2D 与 DMA_REQ 共享 arbiter 的 pending 寄存器，2D 的 rowLength/srcStride 值可能污染 1D 的 srcOffset/dstAddr
3. **weight 数据布局**: DRAM 中 gamma 偏移可能需要不同的 baseSel 或 offset 计算

### Attention host hooks 实现与验证 (第二阶段)

发现 Pythia-70m **确实触发** ATTN barriers (0x1e01-0x1e04)，之前误判为不触发。实现了 `_remap_attention_projection(q/k/v)` 和 `_concat_attention_outputs()`，移植自 sim/tile.py。

**结果**: hooks 执行成功 (每层 4 次 × 6 层 = 24 次)，但 max_diff 未变 (仍为 142)。ATTN_OUTPUT_CONCAT 时 mem[0] 仍为全零 → attention 计算本身产生零输出。

**根因分析**: hooks 写入 L2 的 Q/K/V 数据未被 PLLUs 读取。可能原因:
1. hooks 的 L2 写入地址 (act_base + buf_offset) 与 PLLUs 微码 DMA_REQ(L2→L1) 的读取地址不匹配
2. Python sim Tile 使用 `_attention_headbuf_base_per_pllu` 而非 `dma.base_regs[2]`，cocotb hooks 只用了后者
3. DmaController 的 L2→L1 方向是否正确添加 base address (RTL 不加 base，Python sim 加)

下次需: 在 Python sim 中 trace attention DMA 的 L2 地址，对比 cocotb hooks 的写入地址。

## 为何 tiny-4 未暴露

tiny-4 (`PlluClusterModelSim`) 使用直接 L1/L2 预加载 + L2_LOAD_V，不经过 DRAM→L1 DMA 路径。双重左移 bug 只在 fullSim (DRAM→L1 DMA) 中触发。

## 方法论

1. **稀疏采样 + 触发精确追踪** 是定位 64-PLLU 慢速仿真中单事件的有效策略：Phase 1 每 128 cycles 读 mem[0] (不拖累 ClockCycles 批量推进)，Phase 2 在检测到清零后切换为 per-cycle 追踪。
2. **地址计算要端到端追踪**: 从寄存器值 → Sequencer → Arbiter → DmaController → L1 port，每一层都可能有移位/截断。
3. **对比 Python sim 的数据流**: Python sim 的 DMA 路径 (sequencer.py → dma.py → l1_sram.py) 是地址链的参考实现，逐层对比可快速定位 RTL 偏差。
