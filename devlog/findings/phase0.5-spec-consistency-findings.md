# Phase 0.5: Spec 一致性快检 — 发现

日期: 2026-03-22

## 结果汇总

自动对比脚本 `scripts/check_spec_consistency.py` 运行结果: **28 PASS, 0 FAIL, 3 WARN**

### Step 0.5.1: 寄存器映射 — PASS (2 WARN)

9 个外设模块基地址全部匹配。46 个寄存器定义提取成功。

**WARN-1 [P2]**: Spec 内部矛盾 — Timer 时钟域
- §5 TIMER_COUNT 标注 "自由运行@500MHz"
- §7 时钟域定义 "定时器在 clk_io(125MHz)"
- 实际 RTL: TimerCtrl 在 clk_io 域，应为 125MHz
- **处理**: 需修正 hardware_spec.md §5，TIMER_COUNT 描述改为 @125MHz

**WARN-2 [P2]**: RTL TempAlert 有 TEMP_THRESHOLD 寄存器(+0x38)
- spec §5 温度相关只定义了 TEMPERATURE(+0x030) 在 GlobalCtrl
- RTL TempAlert 模块额外实现了可配置阈值寄存器
- **处理**: 需补充 spec §5 TempAlert 寄存器定义

### Step 0.5.2: ISA 编码 — 全 PASS

- Spec 42 条 / SIM 42 条 / RTL 42 个 case — **三方 100% 一致**
- 字段布局 [31:26]opcode [25:22]dst [21:18]src1 [17:14]src2 [13:0]imm — 一致
- 注: NOP(0x00) 在生成的 Verilog 中被 SpinalHDL 优化掉(因为只设 isNop=True，其余默认)，但 Scala 源码中有明确 case。脚本已修正为从 Scala 源码提取。

### Step 0.5.3: 参数配置 — PASS (1 WARN)

13 个主要参数(ASIC/FPGA 两套) 全部匹配。

**WARN-3 [P3]**: RTL 有 8 个额外参数 Spec 未列出
- lutEntries, macVersion, numIntSources, regWidth, riscvSramKB, rxFifoDepth, vecLanes, wdtWidth
- 这些是实现细节参数，不影响 Spec 的正确性
- **处理**: 可选择性补充到 spec §14 参数表

## 结论

Spec 与 RTL 实现高度一致，无功能性不一致。2 个 P2 问题需要修正 spec 文档。
