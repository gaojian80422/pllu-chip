# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。基线: 编译器/仿真主线稳定绿态, tiny-4 RTL PASS, fullSim 6 层执行完整。

## 活跃问题

### P1 — 当前阻塞

（无）

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成
- RT-FULL-8: per-layer driver 下沉到 RISC-V 固件
- RT-FULL-9: fullSim 仿真速度慢 (~55 cycles/sec)
- RT-FIXTURE-1: prepare_rtl_fixture.py pos_idx=4 vs RTL pos=0 不对齐待确认
- RT-TEST-1: `_debug_read_l1_word32` 读 128-bit L1 word 高位字节时地址自增 bug

### P3 — 观察

- R13-R15 loop counter ABI: Python sim LOOP_START 写回 regfile, RTL 用 SeqLoopStack 不写, 比对工具有噪音
- R14 不一致 (RTL=32768 ref=491520): 可能与 RT-FULL-12b 或 LOOP ABI 相关

## 已完成

- **Step 77: RT-FULL-12b REDUCE FP32 实施** — ReduceUnit 新增 inputFp32/outputFp32/in_data_hi/result_fp32 端口 + FP32 MAX/MIN 树; PlluUnit FSM 扩展 READ_HI + WRITE_BACK; SeqInterfaces/Sequencer skipRegWrite guard。cocotb PlluUnit 46/46 PASS (含 8 个 FP32 新测试), Python sim 1795 passed。
- **Step 76: RT-FULL-14 fullSim 验证 PASS** — KV STORE SWAP_BUFFER 修复已生效: V DMA nz=8/8, concat 从 0/64→11/64。残余偏差 (max_diff=5.34) 归因于 RT-FULL-12b。
- **Step 75: RT-FULL-13/14 验证 + KV STORE 双缓冲修复** — cocotb 44/44 PASS。编译器修复 `_lower_kv_store` DMA 前后插入 SWAP_BUFFER。
- **Step 74: RT-FULL-13 根因修复** — VecFp32 WRITE 状态机漏检 seqGrant，DMA 抢占 slot 6 导致 FP32 结果丢失。修复 PlluUnit.scala + 新增 3 个 PLLU 级 FP32 管线测试。sim 1795 passed。
- **Step 73b: RT-FULL-12 fullSim 验证 PASS** — VEC (0,1) 修复在 64-PLLU fullSim 生效，attention 内部数据非零，RTL 与 Python sim 参考值接近。发现新阻塞 RT-FULL-13。
- **Step 73a: LUT header / VEC mask 修复** — sim 测试 1792 passed (原 15 failed)。SET_LUT header 12B 对齐 + VEC mask=0=0xFF 语义修正。
- Python 非模型全量: 1795 passed, 40 skipped
- 模型 E2E 回归: 7 passed
- RTL cocotb 双仿真: Verilator 81/81, Icarus 81/81
- TinyLlama raw short prompt: "Hello"→",", "largest planet:"→"Jup", CPU 对齐
- Step 40–72 详情见 DONE.md

## 下一步

1. fullSim 64-PLLU 重跑, 验证 RT-FULL-12b 解除后 attention max_diff 回到 <1e-2 量级
2. 调查 pc=234 L1[0] ~embed 级小残差
3. 全量 cocotb 双仿真回归 (Verilator + Icarus)
