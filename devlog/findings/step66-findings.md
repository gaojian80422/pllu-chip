# Step 66 — DMA 地址 16-bit 截断真正根因

## 目标

收口 RT-FULL-2/RT-FULL-10: fullSim Pythia-70m 6-layer max_diff=142→150 未改善。
Step 64/65 的"双重 <<4"与 DmaController truncation 修复都只是症状，实际的
根因在 Sequencer 输出 `srcOffset`/`dstAddr` 的类型仍为 16-bit，`|<< 4`
截断式左移进一步丢掉 4 bit 高位。

## 根因

### 核心证据 (Python sim probe)

直接 hook Python sim `_exec_dma_req` 捕获 Pythia-70m 的每个 DMA_REQ 寄存器值:

```
total DMA_REQ issued: 18528; pllu0 issues: 300
max src1_val = 0xffd0 (65488 dec)
max src2_val = 0xf000 (61440 dec)
DMA_REQ with src1 > 0xFFF (truncated in RTL): 5802
DMA_REQ with src2 > 0xFFF (truncated in RTL): 90

pllu0 样本:
  pc=278 src1=R10=0xf008 src2=R9=0x0000 len=8 base=3 dir=2  (L2→L1)
  pc=358 src1=R5=0x0000  src2=R12=0x1000 len=8 base=1 dir=3 (L1→L2)
```

- `src1_val=0xf008` 要映射为 L2 字节地址 `0xf008 × 16 = 0xf0080`
  (960 KB+128 B), 需要 20-bit。RTL 的 `(val.resize(16) |<< 4).resized`
  产出 16-bit 截断结果 `0x0080`, 错位 0xf0000 字节。
- 约 **31% 的 DMA_REQ** 命中截断, 每一个都会让 weight/activation 加载
  落到错误的 L1/L2/DRAM 地址。
- tiny-4 PASS 且此前 6-layer max_diff 固定在 150 — 因为 tiny-4 走
  PlluClusterModelSim, 微码里没有大地址 DMA_REQ, 所以从未暴露过。

### 对比 Python sim

`sim/sequencer.py:439`:
```python
cb(self._read_reg_u16(inst.src1) * 16,   # 16-bit × 16 = 最多 20-bit
   self._read_reg_u16(inst.src2) * 16,
   length, base_sel, direction)
```

`sim/dma.py` 直接用 20-bit byte offset 作为 L2/DRAM 偏移, 不做任何
16-bit 截断。所以 Python sim 参考始终正确, RTL 偏差只在 fullSim 暴露。

## 修复

把 Sequencer → Arbiter → DmaController 整条路径的 `srcOffset`/`dstAddr`
扩宽到 20-bit, Sequencer 使用普通 `<< 4` (非截断) 完成 word→byte 转换:

### 修改清单

| 文件 | 改动 |
|------|------|
| `SeqInterfaces.scala` | `srcOffset`/`dstAddr`: `UInt(16)` → `UInt(20)` |
| `Sequencer.scala`     | `(src1Val.resize(16) <<4).resize(20)` (非截断) |
| `PlluUnit.scala`      | `dmaSrcOfs`/`dmaDstAddr`: 16 → 20 |
| `PlluCluster.scala`   | 同上, Vec 20-bit |
| `DmaRequestArbiter.scala` | 输入/输出/pending 寄存器全部 20-bit |
| `DmaController.scala` | 输入端口 + `DmaDescriptor` 字段 + `req2dSrcOffset`/`req2dDstAddr` 全部 20-bit; 内部用时按目标存储 resize 到合适宽度 (L1=16, L2=23, DRAM=32) |
| `PlluSocCore.scala`   | `rowLength`/`srcStride` 共享同一组 wires 时加 `.resize(16 bits)` |

### 策略

- DMA_REQ_2D 的 rowLength/srcStride 共享 srcOfs/dstAddr wires, 那条路径
  只需要 16-bit, 所以在 PlluSocCore 的 2D 分支显式 `.resize(16 bits)`。
- DmaController 内部按用途做 `.resize`: L1 (16) / L2 (23) / DRAM (32)。
  所有 20-bit srcOffset/dstAddr 只在 resize 前保持完整宽度。

## 验证

- SpinalHDL 生成 (`sbt runMain pllu.GenerateVerilog`): 通过, 323s。
- `DmaController.v` 端口 `io_srcOffset`/`io_dstAddr`: `[19:0]` (20-bit) ✓。
- tiny-4 RTL 回归 (PlluClusterModelSim):
  - `test_debug_bootstrap_smoke`: PASS
  - `test_tiny_single_token_matches_python_sim`: PASS (78434 ns)
- fullSim 1-layer run (Pythia-70m, 64 PLLU):
  - **layer 0/6: 585000 cycles, 17 barriers, MISMATCH 512/512 max_diff=150.2693**
  - 与修复前 (max_diff=150) 完全相同: 本 fix 对 fullSim layer 0 无可观察改善。
  - 关键中间观察已恢复正常:
    - rel#5 rmsnorm mem[0]=`0x3aec3c4b3a883fd2...` (非零, 符合预期)
    - gamma mem[2320]=`0x30d63022ac06a428...` (非零, DMA 加载成功)
    - rmsnorm compute first8 = `[1.23, 0.70, 1.07, 0.77, 1.96, 0.82, 1.07, 0.87]`
  - 但 rel#9 ATTN_CONCAT 显示每个 head `first4=[0,0,0,0] nonzero=32/64` — 
    **RT-FULL-6 (attention 50% 元素零) 是主导 bug**, 下游所有残差/FFN 都被
    污染, 所以 DMA 修复不会 surface 到 max_diff。

## 结论

20-bit DMA 地址路径是真 bug (Python sim probe 证实 31% DMA 的 src1>0xFFF
会被 16-bit 截断), 但不是 fullSim 失配的主导因素。本 step 完成 RT-FULL-2
路径上的 DMA 字节偏移修复 (correct-by-construction), 主战场移交 RT-FULL-6。

后续 (Step 67): 聚焦 RT-FULL-6 attention 50% 零问题。关键观察:
- 每 head 64 元素中 **前 32 全零, 后 32 非零** (first4=[0,0,0,0])
- 这是下一个 blocker, 独立于本 step 的 DMA 修复

## 为何 Step 64/65 没闭环

Step 64 发现的是 "双重 <<4" (Sequencer 和 DmaController 都做 <<4, 互相叠加)。
Step 65 发现的是 "DmaController 内部 resize(16) 截断"。两者都是真 bug, 但都不是
**唯一的**截断点。Step 65 修复后, Sequencer 的 `(x.resize(16) |<< 4).resized`
仍然在 16-bit 内做截断式左移, 当寄存器值 > 0x0FFF 时照旧丢高 4 bit。

`|<<` 在 SpinalHDL 是 **truncating shift**, 保持 signal 宽度不变。真正不截断
的是普通 `<<`, 会把结果 signal 宽度自然扩展。Step 64/65 都误用了 `|<<`。

## 方法论洞察

1. **不要用 `|<<` 做 word→byte 转换**, 它隐式截断。需要扩展宽度时用 `<<`
   + 显式目标宽度的 `.resize(N)`。
2. **端到端打印真实寄存器值是最强的证据**, 在此之前 3 个 step 的假设都基于
   微码分析或 L1 dump, 没抓到动态寄存器值分布。
3. **Python sim 和 RTL 的差异要逐层对比 port 宽度**, 不能只看逻辑等价 —
   一个 resize(16) 放错位置整条路就废了。
