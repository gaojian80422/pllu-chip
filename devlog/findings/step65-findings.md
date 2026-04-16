# Step 65 — fullSim max_diff=142 根因调查

## 背景

fullSim (Pythia-70m, 64 PLLU, 6 层) 测试结果：
- 旧 RTL (已提交代码，双重 <<4): max_diff=7.07
- 新 RTL (未提交改动，×16 + per-PLLU base): max_diff=141.97

新 RTL 主要改动：
1. Sequencer: 移除 DMA srcOffset/dstAddr 的 <<4 预移位 (Step 64 RT-FULL-2 修复)
2. DmaController: 新增 per-PLLU baseAddr 输入 (Step 61)
3. PlluCluster: 新增 plluDmaBaseRegs (per-PLLU, cocotb 写入)

## 已确认

1. **初始状态一致**: embedding 在 RTL 和 Python sim 中 bit-exact 相同
2. **Layer 0 已偏差**: RTL first8=[-3.09, -6.52, -8.34, ...], sim first8=[0.21, 0.07, -0.69, ...]
3. **FFN 是主偏差源**: FFN 贡献在 RTL 中比 sim 大 5-10 倍
4. **Attention hooks 无效**: fullsim_rebuild (无 hooks) 和 fullsim_attn2 (有 hooks) 的 RTL 输出完全相同
5. **DMA 地址理论上一致**: Python sim 和新 RTL 都用 `base + val × 16`，PLLU0 的 base=0 一致
6. **concat 写入地址正确**: 都写到 L2[0]

## Python sim 逐层参考

```
layer 0: max=6.71, first8=[0.21, 0.07, -0.69, 0.05, 0.56, 0.41, -1.36, -0.47]
layer 1: max=12.09
layer 2: max=48.72
layer 3: max=50.19
layer 4: max=12.66
layer 5: max=6.88, first8=[1.09, -4.11, 1.41, -1.70, -1.81, -1.30, -2.08, 1.70]
```

## DMA trace (Python sim, PLLU0, layer 0)

关键 DMA 操作：
- DMA#10: L2→L1 l2[0x000000]→l1[0x0000], 1024B — concat 结果加载
- DMA#11: DRAM→L1 dram[0x0040D0]→l1[0x2000], 8192B — output proj 权重
- DMA#26: DRAM→L1 dram[0x0060D0]→l1[0x2000], 8192B — FFN up 权重
- DMA#32-38: DRAM→L1 各 8192B — FFN 后续权重窗口

## 根因

**DmaController `.resize(16 bits)` 截断导致 L1 地址溢出**

原始 Step 64 修复移除了 Sequencer 的 `<<4`，让 DmaController 成为唯一做 `<<4` 的地方。但 DmaController 计算 `(desc.dstAddr << 4).resize(16 bits)` 时，当 dstAddr >= 0x1000（word address 4096+），byte address >= 0x10000 → 溢出 16 bit → 截断为 0。

结果: 权重 DMA 写到 L1[0x0000]（错误）而非 L1[0x2000]（正确），与 MAC 读取地址不匹配。

**修复**: `<<4` 移位在 Sequencer 完成（Sequencer 输出 byte address），DmaController 直接使用（不再做 `<<4`）。Sequencer 内部 `|<< 4` 也会截断到 16 bit，但这是正确的（L1 只有 64KB = 16 bit byte address）。

**验证**: tiny-4 从 FAIL 恢复为 PASS (39s)。

## 建立的快速诊断工具

1. `_concat_attention_outputs` 增加了 per-PLLU 诊断日志
2. 逐层比较基础设施 (per-layer hidden state capture + comparison)
3. `FULLSIM_MAX_LAYERS=N` 环境变量控制测试层数
4. Python sim DMA trace hook (用于离线对比)
5. L1 物理地址两半区诊断 (phys_w0 / phys_w2048)
