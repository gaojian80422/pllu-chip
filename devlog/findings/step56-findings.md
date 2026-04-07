# Step 56: 64-PLLU 全 RTL 仿真基础设施

## 已完成
- `PlluConfig.fullSim = asic` 配置
- `SimDram.scala` 仿真 DRAM (128MB, DMA+AXI 双端口)
- `PlluSimTop` 参数化 (`ifGen` 条件化 IO)
- `PlluFullSimTop.v` 生成 (705K 行, 34MB)
- Verilator 编译通过 (213MB 二进制, ~15 分钟并行)
- cocotb 信号路径验证:
  - SimDram: `dut.simDram_1.mem[N]` ✓
  - L1: `dut.socCore.plluCluster_1.pllus_{i}.l1Sram_64.mem[N]` ✓
  - IRAM: `dut.socCore.plluCluster_1.pllus_{i}.seq.iram[N]` ✓
  - SeqRegFile: `pllus_{i}.seq.regFile.regs_{N}` ✓
  - halted: `pllus_{i}.io_halted` ✓
  - running: `pllus_{i}.seq.running` ✓
- L2 写入: bank-aware symbol-level (`banks_{b}_mem_symbol{s}`)
- PLLU 启动: 直接设置 `Sequencer.running = 1` (smoke 验证 HALT 指令可执行)
- `prepare_rtl_fixture.py`: 编译 + Python sim 参考 + 导出

## 关键发现

### GlobalCtrl startReg 自清零
`startReg <= 64'h0` 在每个 clock edge 执行，然后条件地由 AXI 写入覆盖。
从 cocotb 写 `startReg.value = mask` 无效 — 在同一 posedge 被清零覆盖。
解法: 直接写 `Sequencer.running = 1`。

### L2Sram 多 bank symbol 存储
L2 不是单一 `mem[N]` 数组，而是 32 banks × 16 symbols × 16384 words。
地址映射: `bank_idx = (addr >> 4) % 32`, `word_in_bank = (addr >> 4) // 32`, `symbol = addr & 0xF`

### Verilator 寄存器写入时序
cocotb `.value =` 写入在**下一个** `eval()` 前设置。对于 `running` 这种只在 `io_start` 时被置 1、无其他写路径的寄存器，直接写入后在 posedge 上生效且持续。

## 当前状态
Pythia-70m 64-PLLU RTL 首次执行：
- 所有 64 个 PLLU 成功启动 (running=1, 4/4 check OK)
- PC 推进到 244 后 stall，不再前进
- 仿真速度: ~15 cycles/sec (每个 cocotb await RisingEdge 有 Python 开销)
- 诊断方向: PC=244 对应什么指令？可能是 DMA stall (等待 grant 但 DmaController/SimDram 链路未正确响应)

## 诊断进展

### DMA 正常工作（非 bug）
- DmaController → SimDram req/grant 握手正常
- PC 从 239→244→248→498 持续推进
- 64 PLLU 竞争单 DMA 引擎导致每条 DMA 耗时增加

### 仿真速度实测
- **~80 cycles/sec** (Verilator 4-thread + 705K 行 RTL + cocotb)
- 5000 cycles ≈ 60 秒仿真时间
- Pythia-70m 单层预估需 200K+ cycles → **~40 分钟/层**
- 6 层完整 → **~4 小时**

### 速度瓶颈分析
预估 30K-100K cycles/sec 的偏差原因:
1. cocotb 的 `await RisingEdge` 有 Python↔C++ 上下文切换开销
2. 705K 行 Verilog 的单次 eval 本身很慢
3. `--threads 4` 的并行度受限于 Verilator 线程模型
4. 之前预估基于 4-PLLU cluster (116K 行)，64-PLLU SoC (705K 行) 规模大 6 倍

### 可行性评估
Pythia-70m (6 层): ~4 小时可以接受（过夜跑）
Qwen (24 层): ~16 小时（接受边界）
TinyLlama (22 层, 更大): 可能 24+ 小时

## 下一步
1. 继续让 Pythia-70m 跑完（max_cycles 足够大）
2. 如果 HALT 成功，验证 hidden state 对齐
3. 考虑纯 Verilator C++ testbench 替代 cocotb (消除 Python 开销)
