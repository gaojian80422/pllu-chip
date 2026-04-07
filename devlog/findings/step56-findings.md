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

## 下一步调试
1. 查看 Pythia-70m 微程序第 244 条指令是什么
2. 检查 DMA 请求是否发出、grant 是否返回
3. 可能需要检查 `SimDram` 的 AXI/DMA 时序是否与 `DmaController` 匹配
4. 仿真速度优化: 减少 cocotb Python 回调频率
