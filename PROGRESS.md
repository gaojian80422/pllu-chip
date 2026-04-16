# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。基线: 编译器/仿真主线稳定绿态, tiny-4 RTL PASS, fullSim 6 层执行完整。

## 活跃问题

### P1 — 当前阻塞

- **RT-FULL-12**: 根因已定位并修复中。VEC (input_fp32=0, output_fp32=1) 路径跳过 L1 READ，VecAlu 使用陈旧数据导致 attention SCALE V×weight=0。tiny-4 PASS，fullSim 待验证。
- **RT-FULL-12b**: REDUCE `reduce_sum_fp32_to_l1` 的 inputFp32/outputFp32ToL1 在 RTL 未实现 (接口已添加，ReduceUnit 内部待做)。影响 seq_len>1 score 计算。

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成
- RT-FULL-8: per-layer driver 下沉到 RISC-V 固件
- RT-FULL-9: fullSim 仿真速度慢 (~55 cycles/sec)
- RT-FIXTURE-1: prepare_rtl_fixture.py pos_idx=4 vs RTL pos=0 不对齐待确认

### P3 — 观察

- R13-R15 loop counter ABI: Python sim LOOP_START 写回 regfile, RTL 用 SeqLoopStack 不写, 比对工具有噪音

## 已完成

- Python 非模型全量: 2895 passed, 40 skipped, 7 deselected
- 模型 E2E 回归: 7 passed
- RTL cocotb 双仿真: Verilator 81/81, Icarus 81/81
- TinyLlama raw short prompt: "Hello"→",", "largest planet:"→"Jup", CPU 对齐
- Step 40–72 详情见 DONE.md

## 下一步

1. Step 73: RT-FULL-12 修复验证 — fullSim Pythia-70m 单层验证 attention 不再全零
2. RT-FULL-12b: 实现 REDUCE FP32 读取 + L1 写回 (ReduceUnit 扩展)
3. 调查 pc=234 L1[0] ~embed 级小残差
4. 全量 cocotb 回归 (test_sequencer 2/28 DMA 扩宽测试不一致待修)
