# Step 61 Findings: 64-PLLU fullSim 正确性调试（部分进展，多层 bug 链未全部解决）

## 目标

修复 RT-FULL-2: 64-PLLU fullSim hidden state 与 Python sim 参考不匹配。

## 调试过程

### 初始症状
- 测试完成 380K cycles 后所有 PLLU HALT
- hidden state[0] = NaN, 其他元素也不匹配参考
- 64 个 PLLU 的 L1 几乎完全一致 (4094/4096 words 相同)

### 发现 1: 双缓冲读取映射缺失（测试代码 bug）
`test_model_rtl.py:read_hidden_state` 直接读 `mem[0]` 物理地址，未应用
`activeBuf XOR` 映射到正确半区。但验证后发现：HALT 时 `activeBuf=0`，
mem[0] 就是正确位置，这不是主要 bug。**修复保留**（防御性修复）。

### 发现 2 (核心): RTL DmaController 缺少 per-PLLU 基地址
**Python sim 模型**: 每个 PLLU 有独立的 DMA base regs (`pllu.dma.base_regs`)，
`setup_tile` 和 `_set_attention_layer_bases` 根据 `pllu_dram_offset` 设置
per-PLLU 值。

**RTL 架构错误**: `DmaController.baseRegs` 是 **per-channel** (3 regs × 4 channels)，
共享于 16 个 PLLU。且测试从未通过 MMIO 写入，所有 PLLU 用 `base=0 + src_offset*16`
读 DRAM，全部读到相同数据。

**修复** (已实施):
- `PlluCluster.scala`: 添加 `plluDmaBaseRegs = Vec(Vec(Reg(UInt(32)) init(0), 3), numPllus)`
- 按 `baseSel` 查表产出 `io.dmaBaseAddr` (Vec 32-bit, combinational)
- `DmaRequestArbiter.scala`: 添加 `plluBaseAddr` input vec, `outBaseAddr` output
- `DmaController.scala`: `DmaDescriptor` 新增 `baseAddr` 字段, 替换所有 `baseRegs[baseSel]` 使用
- `PlluSocCore.scala`: 在单通道和 4 通道路径都连接新信号
- `test_model_rtl.py`: `preload_regs` 通过 cocotb 写 `plluDmaBaseRegs_<i>_<sel>` 初始化

**验证部分有效**: 修复后 RTL PLLU 0 和 PLLU 1 的 L1 不再完全相同
(4094 → 3104 same words)，说明 per-PLLU base 查表生效。但 hidden state 仍不匹配参考。

### 发现 3: RTL IRAM 深度不符合 hardware_spec.md
- `hardware_spec.md §15`: ASIC IRAM_DEPTH = 4096
- `Config.scala` 默认: `iramDepth = 1024`  
- 编译器 `static_verify.py:_IRAM_LIMIT["asic"] = 4096`
- Pythia-70m 微码: 1242 条指令

**后果**: 微码 1242 条被 fixture 截断到 1024，丢失 PC=1085 HALT + 子程序 1086-1241。
RTL 的 PC 在 1024 环绕执行 NOP。

**尝试修复**: 将 `iramDepth` 改为 4096 + 全量导出 IRAM。

**新暴露的 P1 阻塞**: 微码的 BARRIER 同步在 64-PLLU DMA 高抖动下无法工作。
- 某些 PLLU (如 PLLU 0) 能快速通过 CALL 1086 子程序的 BARRIER 并继续
- 其他 PLLU (16/32/48) 卡在 `PC=1089 BARRIER imm=7696`
- 部分 PLLU (如 PLLU 1) 还在 PC=961 (远远落后)
- barrier 永远无法集齐所有参与方，测试 timeout

**可能的根因**:
1. 64-PLLU barrier tree 在 4 通道 DMA 下时序抖动过大，barrier 预期 sync 的 PLLU 集合与实际到达的集合不匹配
2. 层循环管理不一致: Python sim 每层单独 run + 外部重置 PC, RTL 尝试在一次 run 中内部循环
3. barrier imm=7696 (0x1E10) 语义未完全理解, 可能是参与组掩码

**当前回退**: `iramDepth=4096` 和 fixture 全量导出已回退到 1024, 待后续 session 配合 barrier 修复或层循环测试架构一起改动。

## 已提交的修复 (保留)

1. **Per-PLLU DMA base regs 架构** — 新增 `plluDmaBaseRegs` 和 `dmaBaseAddr` 信号路径
2. **test_model_rtl.py:read_hidden_state 应用 activeBuf 映射** — 防御性修复
3. **test_model_rtl.py:preload_regs 写 per-PLLU DMA bases** — 配合新架构

## 未完成的后续工作

1. **P1 RT-FULL-3**: 64-PLLU barrier sync 在 4 通道 DMA 下时序问题
   - 需要 dump barrier tree 信号，确认预期 mask
   - 可能需要调整 barrier 实现，或改测试架构为"逐层 run"

2. **P1 RT-FULL-2** (未完全解决): hidden state 数值正确性
   - 依赖 barrier 修复和/或层循环重构

3. **Architecture follow-up**: 
   - RTL iramDepth 扩容到 4096 (hardware_spec 规定)
   - Fixture IRAM 全量导出
   - RISC-V 固件驱动多层执行 (替代外部测试驱动)

## 关键数据点

### Python sim 参考 (全 6 层)
- PLLU 0 L1[0] = `603c1cc4a03dd0be3cbf36bd2ac0c93e` → [1.094, -4.11, 1.406, ...]

### Python sim 参考 (仅 1 层)  
- PLLU 0 L1[0] = `94329e2c88b99e2a7e38843670bd8eb7`

### RTL 修复前 (iramDepth=1024, 无 per-PLLU base)
- 64 PLLU L1 几乎完全一致 (4094/4096 same)
- L1[0] = `007e2f1b1da4cc9992248514f9252425` (包含 NaN 0x7e00)

### RTL 修复后 (iramDepth=1024, 有 per-PLLU base)
- PLLU 0 vs PLLU 1 现在不同 (3104/4096 same)  
- PLLU 0 L1[0] = `007ebd08b4a87a259125a828cb9de5a5` (仍错, 但不同于 PLLU 1)

### RTL iramDepth=4096 尝试
- 部分 PLLU 能达 HALT (PC=1085), 但其他卡在 barrier PC=1089
- 2/64 halted at cycle 350K, 无法继续推进
