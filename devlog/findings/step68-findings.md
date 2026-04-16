# Step 68 — RT-FULL-6: 排除 MAC FP16 状态机作为根因

## 目标

Step 67 把 fullSim Pythia-70m 的 RT-FULL-6 偏差定位到 Q 投影 MAC FP16 输出 (`pllu0
lane0=37.875 饱和, lane1-7=0`), 怀疑 `PlluUnit.scala:550-617 MacFp16State` 的
累加器写回时序 race 或 L2→L1 DMA 激活字节数不对。本 step 用 PlluUnit 级 cocotb
确定性测试直接验证 MAC FP16 计算路径。

## 方法

新增 3 个 cocotb 回归 (test_pllu_unit.py:1640+):

- `test_mac_fp16_k1_repro` — k=1, 单次迭代, 8 行累加路径全覆盖
- `test_mac_fp16_k8_repro` — k=8, 验证 K 循环语义
- `test_mac_fp16_k64_repro` — k=64, 与 Pythia-70m Q 投影使用的 k 值完全一致

每个测试:

1. 用 `np.random.default_rng(seed).uniform(-1, 1)` 生成 FP16 权重 `(k,8,8)` 和
   激活 `(k,8)` (小幅度避免 FP16 累加饱和)
2. 通过 debug port (0x88/0x8C) 写入 L1 (不用 DMA — DMA 双缓冲 `activeBuf=False`
   时写入会进 inactive 半区, 需要额外 SWAP_BUFFER 协调, 复杂且易错)
3. 微程序: `LOAD_IMM R2=weight_word; LOAD_IMM R3=act_word; MAC_CONFIG imm=0x12
   (FP16, outputMode); MAC_START src1=2, src2=3, imm=k_count; HALT`
4. HALT 后 debug port 读回 L1[act_byte..+16] (MAC 写回 8×FP16 到 input_addr)
5. 与 Python `sim/mac.py::_compute_fp16` (FP32 累加 + FP16 截断) 对比

## 结果

**三档全部 bit-exact 通过, max|diff|=0.0:**

| 测试 | 输出 |
|------|------|
| k=1  | `[-0.545, 0.816, -0.316, 0.714, -0.393, 0.042, -0.155, -1.692]` |
| k=8  | `[-2.869, -0.528, 1.067, -6.492, 0.957, -3.652, 0.750, -1.021]` |
| k=64 | `[2.869, 3.572, -0.316, -5.359, 6.469, 1.269, -1.424, 8.945]` |

RTL 与 Python 参考完全一致, 无数值偏差。

## 结论

**MacFp16State 状态机和 macResultReg 拼接路径无 bug**, Step 67 的候选根因 1
"lane7 用 macFp16RowAccumNext 而 lane0-6 用 macFp16AccumRegs 锁存, 最后一周期不同
latch 阶段产生 1-cycle race" **不成立** — 实测 k=64 下所有 8 行累加精确。

fullSim 的 RT-FULL-6 必然在 **MAC 上游**:

1. **L2→L1 DMA 加载激活** 字节数/地址不对, 实际 L1 中的激活数据本身就是坏的
2. **权重加载** (同样 L2→L1 DMA) 字节数/地址不对
3. **L1 SRAM slot 调度在 64-PLLU 并发下与 scatter DMA 抢占** (只在 fullSim 复现,
   单 PLLU cocotb 下 MAC 独占 L1 端口 A)

## 走过的弯路

此 step 实测总共暴露了 4 个 cocotb 基础设施问题, 全部解决才复现通过:

1. **WAIT_DONE 在 FP16 下死锁**: MAC_START(FP16) 本身已经 `stallWait := 2`
   (Sequencer.scala:715), 跑完 MacFp16State FSM 后产生一次 `mac.done` 脉冲释放
   stall; 后续 `WAIT_DONE imm=0b0001` 再次 stall 等 `mac.done`, 但此时脉冲已
   消耗, 程序永远不 halt. 修复: FP16 微程序不加 WAIT_DONE, MAC_START 直接到 HALT.
2. **io_dmaL1Addr 只有 15 bit**: `PlluUnit.v` 是用 `PlluConfig.sim` (l1SizeKB=32)
   生成的, 不是默认 64KB. 所以 `l1AddrWidth=15`, 半区翻转 bit 是 14, 不是 15.
   更关键的是, `io.dmaL1Addr` 的 top bit (bit 14) 被内部 `mapAddr isDma=true` 与
   `~activeBuf` 做 XOR — **外部不能直接控制 DMA 写入哪个半区**. activeBuf=False
   时所有 DMA 写入永远落 inactive (top) 半区.
3. **debug port 也只能访问 15-bit 空间**: `l1AddrReg := io.debugWrData.resized`
   会被 resize 到 15 bit, top bit 永远 0. 所以 debug read/write 只能看 bottom
   半区. 但 debug 路径**不过 mapAddr**, 所以和 MAC 默认读 (activeBuf=False 下) 的
   bottom 半区对齐 — 意味着 debug 写+MAC 读+debug 读可以全部自洽.
4. **debug write hold cycle 太长 = 自动递增多写**: L1SramDualPort 的 debug RMW 在
   每次 grant 时 `l1AddrReg += 4`. 若 `debugWrEn=1` 持续 > 8 cycle 跨越两次
   slot7, 会写两次 (第二次写到地址+4). 修复: hold 精确 8 cycle.

## 下一步 (Step 69)

继续 task #3 方案: 在 fullSim 上直接 dump `pllu0` 的 L1 数据, 验证 MAC 读取之前
激活/权重数据是否已经错了.

具体 hook 点:

- pre-Q: pc=317 `MAC_START` 执行的那个 cycle, dump L1[R2*16 .. +128*64]
  (weight_block, 64×128B=8192B) 和 L1[R3*16 .. +16*64] (activation_block,
  64×16B=1024B)
- 与 Python sim 同点 L1 dump 对比
- 如果数据已经错 → DMA / L2 加载问题; 如果数据正确 → 再怀疑 64-PLLU 并发下
  L1 端口 A 被其他 master 抢占 / activeBuf 翻转时序问题

## 暂存状态

- `test/cocotb_tests/test_pllu_unit.py`: 新增 3 个 MAC FP16 回归 (保留, 作为防
  回归屏障)
- RTL 无改动
- 33/33 PlluUnit cocotb 全绿 (Verilator)
