# pllu-chip 项目进度

## 当前阶段

64-PLLU fullSim 模型级验证。所有"小 BUG" 已清零 (Step 83-101 一轮系统化修复), 当前焦点: layer 0 max_diff=7.2871 的三个残余精度 BUG 定位 (RT-FFN-2/3/4)。Step 100 fullsim 跑中 (pid 27852, cycle ~150k/595k, 预计 ~17:30 UTC 完成)。

## 活跃问题

### P1 — 当前阻塞

- **RT-FFN-2**: attention post-QK 段 (pc=300..713) 首次发散点未定位。Step 95 确认发散在 pc=713 前已存在, Step 100 fullsim 扩探针到 pc=310/342/501/624/694/705/712, 数据待拿。

### P2 — 遗留 BUG

- **RT-FFN-3**: pc=942 post-RMSNorm2 scratch slot0x110 lane0 RTL=276 vs ref=30.14 (~9× 偏大), global SUM(x²) 数值放大源。可能是 RT-FFN-2 下游或独立 bug, 独立验证。
- **RT-FFN-4 (scope 扩大)**: pc=1028 L1[R12=3*16] 全 1.0 × 8 lane, PlluUnit 单元级 Step 99 已排除 H3, 根因必在 64-PLLU + DMA + L2 + barrier 组合。Step 100 同时在取 pc=1008..1028 细粒度 probe 数据。

### P2 — 遗留大工程 (BUG 清零后再开)

- OI-RTL-1: DDR PHY CDC 集成
- RT-FULL-8: per-layer driver 下沉到 RISC-V 固件
- RT-FULL-9: fullSim 仿真速度慢 (~84 cycles/sec, Verilator -O3/thread 历史经验反差)

### P3 — 观察

- R13-R15 loop counter ABI: Python sim LOOP_START 写回 regfile, RTL 用 SeqLoopStack 不写, 比对工具噪音
- R14 不一致 (RTL=32768 ref=491520): LOOP_START ABI 差异, 与 hidden state 误差无关
- RT-VENV-DOC: `.venv311` 无 cocotb, `.venv312` 有但 `sim_build_fullsim/Vtop` 按 3.10 链接, fullsim 必须系统 3.10

## 已完成

- Step 40–72: 详见 DONE.md
- Step 73–101: 详见 DONE.md (fullSim bring-up + FP16 RNE 修复 + 系统化 BUG 清零, 19 个 step)
- 当前绿态: Python sim 1816/1816 + 40 skipped; 编译器 1085 passed; RTL cocotb (非 fullsim) Verilator + Icarus 各 50/50 test_pllu_unit (Step 99)
- **已清除**: RT-FULL-15 / RT-FULL-16 / RT-FIXTURE-1 / RT-HALT-1 / RT-FFN-1 / RT-FFN-5 PlluUnit 层 / RT-TESTPORT-1 / RT-REG-SHARED / RT-ICARUS-XINIT / RT-TEST-1 / RT-REG-TIMEOUT / FFN-TEMPLATE-1

## 下一步 (先 BUG 后别的)

1. **等 Step 100 fullsim 完成** (~17:30 UTC), 主代理接力分析 7 attention probe + 8 FFN-MUL probe 数据, 填 step96/step100 findings, 入库。
2. **RT-FFN-2 首次发散 pc 定位**: 基于 Step 100 新 probe 数据, 缩窄到具体算子 (V MAC / softmax / concat / O-proj / residual)。可能需要改 RTL — 届时停下来问用户。
3. **RT-FFN-4 scope 验证**: Step 100 pc=1008..1028 细粒度 probe 定位 0x3C00×8 精确发生时机 (哪次 VEC_MUL / copy-back / DMA 抢占)。
4. **RT-FFN-3 独立验证**: 取决于 RT-FFN-2 结果 — 若 RT-FFN-2 解决后 scratch 恢复正常, RT-FFN-3 自动关闭; 否则独立追踪 global SUM(x²) 9× 偏大。
5. 三个 FFN BUG 全部解决后, 再起大工程: OI-RTL-1 / RT-FULL-8 / RT-FULL-9 选型待拍板。
