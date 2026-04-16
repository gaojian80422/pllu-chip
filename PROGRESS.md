# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。基线: 编译器/仿真主线稳定绿态, tiny-4 RTL PASS, fullSim 6 层执行完整。

## 活跃问题

### P1 — 当前阻塞

- **RT-FULL-12**: fullSim attention 输出全零。`VEC_OP src1=src2=R5` 已确认是 compiler 故意的 zero init, 不是 bug。真正零因: 1-iter loop 内 exp/f32→f16 downcast/SCALE 路径之一。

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

1. Step 73: RT-FULL-12 attention 全零调查 — 加 fp32 scalar slot 中段 trace (max_fp32, qk_acc, sum_exp_fp32, out_acc) 找首次零点
2. 调查 pc=234 L1[0] ~embed 级小残差
3. 全量 cocotb 回归 (test_sequencer 2/28 DMA 扩宽测试不一致待修)
