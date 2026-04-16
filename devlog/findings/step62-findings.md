# Step 62 Findings: 64-PLLU fullSim 测试架构与 Python sim 对齐

## 目标

收口 RT-FULL-3 (barrier sync 不稳定) 与 RT-FULL-4 (测试缺 per-layer 驱动)，
使 64-PLLU fullSim 能稳定跑通 Pythia-70m 单 token 推理。

## 根因定位

通过对比 `test_pllu_cluster_model.py` (tiny-4 已过) 与 `test_model_rtl.py`
(64-PLLU 未过) 发现两个复合根因，均在测试驱动侧缺失：

### 根因 1 — `test_model_rtl.py` 缺 per-layer 驱动循环

`scripts/compile_model.py:1091` 注释: "Attention 模型: 单层程序
(RISC-V 驱动 num_layers 层循环)"。即 `num_kv_heads > 0` 的模型只编译
单层微码，驱动（Python sim / RISC-V / cocotb）需要逐层重新 run。

Python sim `scripts/run_inference.py:1139-1176` 的 `run_single_token`
对每层执行:
```
for layer in range(num_layers):
    _set_attention_layer_bases(tile, layer, kv_base)   # 更新 per-PLLU DMA base
    tile.run(max_cycles=1_000_000)                     # 单层运行到 HALT
    # 每层之间: 重置 PC/halted/loop_stack/ras/barrier
```

而 `test_model_rtl.py:test_pythia_70m_single_token` 原实现只做
`start_pllus + wait_all_halted` 一次，微码第一层 HALT 之后没有重新
启动也没有更新 DMA base，后续层的数据全是未定义。

### 根因 2 — `test_model_rtl.py` 缺 barrier refresh service

`sim/tile.py:220-277` 在 barrier release 时:
- 根据 `barrier.last_imm` 匹配 `hidden_dim` / `ffn_dim` → 调用
  `_refresh_input_broadcast`，把各 PLLU L1[0x0000] 的本地 shard
  gather 到 L2[input_base]，供后续 `InputLoadOp` 读取全量向量。
- 匹配 `ATTN_Q/K/V_REMAP_MARKER` / `ATTN_OUTPUT_CONCAT_MARKER`
  调用 `_remap_attention_projection` / `_concat_attention_outputs`。
- 所有 PLLU 退出 barrier stall 后 `barrier.reset()` 开始下一轮。

`test_pllu_cluster_model.py:863-928` 的 `ClusterRuntimeEnv.barrier_refresh_service`
已完整复现该行为，并通过直接驱动 `dut.io_barrierReset` 实现多轮同步。

`test_model_rtl.py` 完全没有这层 host hook：
- BarrierTree 的 `arrivedReg/releasedReg` 是粘性的，需要外部 `barrierReset`
  脉冲才能开始下一轮；`PlluSocCore.scala:499` 把它硬连到
  `globalCtrl.plluStop.orR`（只有 PLLU 停机时才触发），cocotb
  的 64-PLLU 测试从未写 plluStop，首个 barrier release 之后的所有 BARRIER
  都变成 no-op，PLLU 被 4-ch DMA 的时序抖动打散，出现"某些 PLLU 跑到
  PC=1089 而另一些还在 PC=961"的症状。
- 即使 barrier 能同步，L2 中的数据也没被 refresh，下一 `InputLoadOp`
  读到的仍是上一轮的 stale shard。

### 附加 — iramDepth 截断是根因 1/2 的次生症状

`Config.scala` 默认 iramDepth=1024，Pythia-70m 单层微码 1242 条
（含 PC=1086+ 的子程序区）。截断导致 CALL 到子程序跳进未加载区域
(全 NOP)，触发 Step 61 观察到的"PC 在 1024 处环绕"。

## 修复（Step 62 实施）

### (a) `rtl/src/main/scala/pllu/Config.scala`
`asic` (=`fullSim`) 配置显式 `iramDepth = 4096` 符合 `hardware_spec.md §15`。
默认 1024 保留给 sim/modelSim/fpga 小配置。

### (b) `scripts/prepare_rtl_fixture.py`
- 不再截断 IRAM 到 1024，按 4096 深度全量导出（超限即抛异常）。
- 新增 `dma_bases_per_layer.npy` (shape `[num_layers, num_pllus, 3]`)，
  在 fixture 生成时按 `_weight_base_per_pllu + layer*stride +
  weight_window_starts` 与 `kv_cache_base + layer*kv_layer_stride`
  计算每层每 PLLU 的 WEIGHT/KV/ACT 基地址。
- meta 加 `ffn_dim`, `single_layer_microcode`, `iram_depth`。

### (c) `test/cocotb_tests/test_model_rtl.py`
- `reset_pllu_state_for_next_layer`: 逐 PLLU 写 Sequencer 内部 Reg
  （pc, haltedReg, running, deValid, flushNext, stallWait/Mask,
  l1/l2 pending/latched 系列, rasPtr, loopStack.depthReg）归零，
  并调用 `_reset_barrier_tree` 清 BarrierTree `arrivedReg/releasePipe/
  releasedReg/activeReg`。保留 L1/IRAM/L2/DRAM 和 `l1Sram.activeBuf`。
- `update_dma_bases_for_layer`: 从 fixture 的 `dma_bases_per_layer`
  写 `plluDmaBaseRegs_<i>_<sel>` per PLLU per sel。
- `BarrierRefreshService` 后台协程:
  - 检测 `pllus_0_io_barrierReq` 上升沿 → 用 fixture instructions
    解码 PC 处的 BARRIER imm
  - `barrier_io_released` 上升沿 → 若 imm 匹配 hidden_dim/ffn_dim
    则从各 PLLU L1[0x0000] (compute side, 应用 activeBuf XOR) gather
    shard 并写回 L2[0x000000]
  - 所有 PLLU 退出 barrier stall (stallWait != 4) 后调用
    `_reset_barrier_tree` 完成本轮
- `test_pythia_70m_single_token` 主循环改为:
  ```
  启动 BarrierRefreshService
  for layer in range(num_layers):
      if layer > 0: reset_pllu_state_for_next_layer
      update_dma_bases_for_layer
      start_pllus
      wait_all_halted(max_cycles=1_500_000)
  service.stop()
  ```

## 临时 hack 说明（正规做法跟踪 RT-FULL-5）

当前 `_reset_barrier_tree` 直接 XMR 写 `BarrierTree.arrivedReg` 等
内部 Reg 归零。这依赖 Verilator 允许 cocotb 写内部寄存器，不是
正规做法。正规做法：
1. `PlluSimTop` 新增 `io.barrierReset` 输入端口，内部与
   `globalCtrl.plluStop.orR` 做 OR 送给 `plluCluster.io.barrierReset`。
   生产 tie-off 为 0，测试通过顶层端口脉冲。
2. `BarrierTree` 可选自 reset（`releasedReg=True && io.arrive===0`
   时自动归零），减少对外部脉冲的依赖。
3. 长期把 per-layer driver 逻辑（DMA base 更新 + 状态重置 + barrier
   refresh broadcast）下沉到 RISC-V 固件，cocotb 只负责上电和结果
   验证，与真实芯片运行路径对齐。

## Step 62 后续迭代 — 多轮 BARRIER 时序与 BarrierTree 设计问题

实际运行时发现，原 BarrierTree 的"粘性 release + 外部 barrierReset"
设计在 64-PLLU fullSim 环境下有两个额外问题，已分别修复：

### 后续修复 1 — `barrierMask=0` 导致 release 管线空转（P0）

`GlobalCtrl.barrierReg` 默认值 0，测试从未写它。BarrierTree 的
`allArrived = (arrivedReg & mask) == mask` 在 mask=0 时退化为
`0 == 0 = True` **永真**，导致 release 管线从第一拍开始无限震荡
（50K cycles 内观察到 7000+ 次 release 上升沿）。

修复 (`test_model_rtl.py:reset_dut`): 在 inReset 释放后立即
XMR 写 `dut.socCore.globalCtrl_1.barrierReg = 0xFFFF_FFFF_FFFF_FFFF`
（覆盖全部 64 PLLU）。等价于 RISC-V 固件在启动前通过 MMIO 写
`BARRIER_MASK_L/H` 寄存器。

### 后续修复 2 — Verilator 不允许 XMR 写 BarrierTree 内部 Reg（P0）

首次尝试的"cocotb XMR 写 `barrier.arrivedReg/releasedReg` 归零"
方案在 Verilator 实际运行时**silently 失败**：debug 打印显示写前
`releasedReg=1 releasePipe=0x1f`, 写后读回仍然是同样的值。
`--public-flat-rw` 只暴露顶层模块的 Reg, 不保证子模块内部 Reg 可写。

修复 (RT-FULL-5, 已执行): `PlluSocCore.io.testBarrierReset` 新增
测试 hook 输入端口, 内部与 `globalCtrl.plluStop.orR` 做 OR 送到
`plluCluster.io.barrierReset`; `PlluSimTop.io.barrierReset` 暴露到
顶层。`PlluAsicTop/PlluFpgaTop` tie-off 为 False。cocotb 通过
`dut.io_barrierReset.value = 1/0` 脉冲正规触发。

### 后续修复 3 — BarrierTree 硬件级 timer-based 自 reset（P1）

外部 io.barrierReset 脉冲方案依赖 cocotb 精确计时 + Python 开销高。
更根本的修复: 让 BarrierTree 自动归零。

首次尝试 `selfReset = releasedReg && (maskedArrive === 0)` 失败:
当 back-to-back BARRIER 时, PLLUs 从前一 barrier 过渡到后一 barrier
的过程中 `io.arrive` 永不同时为 0 (部分 PLLU 还未退出, 部分已在
下一 barrier 处重新 assert), selfReset 永远不触发。

最终方案 (已实现): **timer-based self-reset** — pipeOut 上升沿
启动 4-bit 倒计时 `holdCountdown=8`, 每拍递减, 归零前一拍触发
doReset。这样 release 保持高 8 cycles (足够让所有 PLLU 看到并清
barrierLatched), 然后强制归零开始下一轮。

## 当前状态 (Step 62 末尾)

`test_pythia_70m_single_token` 在 layer 0 仍然卡住，需下次会话继续：

```
cycle 100000: 0/64 halted, PCs=[1090,1089,1089,1089,1089,1089]
  bar_req=2 bar_rel=1 refresh=1
```

症状: PLLU 0 在 PC=1090 (PUSH 指令, rmsnorm 子程序内),
PLLUs 1/16/32/48/63 卡在 PC=1089 (BARRIER imm=0x1E10, RMS 内部同步 barrier)。

已知: 0x1E10 = `_RMS_GLOBAL_REDUCE_MARKER` (`compiler/python/pllu_compiler/passes/op_lowering.py:104`),
是 RMSNorm 子程序内部同步标记, 无 host-side refresh 需求。

怀疑方向 (下次优先调查):
1. PLLU 0 为什么能单独推进到 PC=1090: 是否由于 releasedReg 在某个窗口
   粘性, 让 PLLU 0 在 PC=1089 时立刻"穿过"barrier 而其他 PLLU 没来得及看到?
2. PC=1090 的 PUSH 指令为什么不推进: L1 slot 调度是否 stall 了 l1StorePending?
3. bar_req=2 bar_rel=1 的 off-by-one: 可能 PLLU 0 绕过了一次 release;
   需要统计 64 个 PLLU 各自的 stallWait 状态找出卡点分布。

下次诊断步骤:
- 在 `wait_all_halted` 加 "stuck detection": 如果 50K cycles 内 PC 没变,
  打印所有 64 PLLU 的 pc/stallWait/barrierReq 以及 L1 slot 状态。
- 在 `BarrierRefreshService` 记录每个 release 的 cycle + 当时所有 PLLU 的 arrivedReg 值。
- 考虑重新评估 timer-based 自 reset 的 holdCountdown 长度, 或
  改用 sense-reversing / pulsed-arrive barrier 设计。

## 已完成基础设施

所有编译/驱动/端口/mask/self-reset 基础设施已就绪，下次会话直接继续
调试 PLLU 0 单独推进 + PC=1089 deadlock。

## 关键文件修改清单

- `rtl/src/main/scala/pllu/Config.scala` — `asic iramDepth=4096`
- `rtl/src/main/scala/pllu/BarrierTree.scala` — timer-based self-reset
- `rtl/src/main/scala/pllu/soc/PlluSocCore.scala` — `io.testBarrierReset` 端口
- `rtl/src/main/scala/pllu/platform/PlluSimTop.scala` — `io.barrierReset` 暴露
- `rtl/src/main/scala/pllu/platform/PlluAsicTop.scala` — tie-off
- `rtl/src/main/scala/pllu/platform/PlluFpgaTop.scala` — tie-off
- `scripts/prepare_rtl_fixture.py` — 全量 4096 IRAM, `dma_bases_per_layer`
- `test/cocotb_tests/test_model_rtl.py` — per-layer 驱动循环 + BarrierRefreshService + reset_pllu_state_for_next_layer + update_dma_bases_for_layer + reset_dut 设置 barrierMask
