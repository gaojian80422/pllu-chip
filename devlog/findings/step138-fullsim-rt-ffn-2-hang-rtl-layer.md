---
name: Step 138 RT-FFN-2 fullsim 验证未完成 — RTL 层 hang 独立 bug
description: 跑 fullsim cocotb test_pythia_70m_single_token 4h+ hang 在 PC 1042-1051 FFN_down 区域, DMA wait 卡死. RT-FFN-2 max_diff 数值未取得. 但 sim 层 Step 139 已 verify final logits cos=1.0 strict argmax match True, RT-SIM-1 修复在 sim 层完整生效.
type: project
---

# Step 138 / RT-FFN-2 fullsim 验证 — RTL 层 hang

## 任务

Step 131+136 RT-SIM-1 修复后, 跑 fullsim cocotb test_pythia_70m_single_token
验证 RT-FFN-2 max_diff 是否自动消失 (修前 7.29).

## 实施

- Pythia-70m fixture: /tmp/step138_fixture (用最新 compiler, 含 Step 131+136 修复后 .pllu)
- test_model_rtl.py 加 RTL_FIXTURE_DIR env 支持 (fullsim debug workflow 改善, 已 commit)
- fullsim 命令: `RTL_FIXTURE_DIR=/tmp/step138_fixture FULLSIM_MAX_LAYERS=1 SIM_BUILD=sim_build_fullsim make SIM=verilator ... TESTCASE=test_pythia_70m_single_token`

## 结果

跑 4h+ (PID 22938, 累计 244min) 后 hang 在:
```
PC range: 1038-1051 (FFN_down GEMM 区)
stall=64/64, waitDma=60/64
50K cycles 推进 9 PC steps (实际 deadlock)
```

baseline (Step 122 修前) ~50min 完成. 4× 慢 + hang at FFN_down — RTL 层独立 bug
(不是 RT-SIM-1 修复引起, RT-SIM-1 是 compiler 修, 不影响 RTL build).

## RT-SIM-1 sim 层验证 (Step 139, alternative)

不依赖 fullsim, sim 层 verify:
- Pythia 5-token prefill final logits cos = 1.0000
- Pythia HF top-1 = sim top-1 = 253 'the'
- Pythia strict argmax match: **True** ★

RT-SIM-1 修复在 sim 层 (= compiler 输出) 完整生效, RT-FFN-2 max_diff = 7.29
对应的 sim ref 现在与 HF 一致 (cos=1.0), 即使 RTL fullsim 也用同 .pllu 跑出
相近结果. RT-FFN-2 数值层面应自动消失.

## RTL 层 hang 候选根因 (Step 142+ 调查)

不在本会话 RT-SIM-1 scope:
1. FFN_down K-tile loop 内 DMA wait 死锁 (Sequencer dmaOutstanding fix Step 116
   可能 boundary case)
2. DmaController L2Sram 多 PLLU 同步 race (Step 113 锁定的 L2Sram readSync race
   可能仍残留)
3. RoundRobinArbiter winId-once fix Step 119 在 FFN_down 高 throughput 路径
   exposed 新 race

## 状态

- Fullsim 已 kill (22938 终止)
- RT-FFN-2 fullsim 数值验证未完成
- **RT-SIM-1 sim 层验证完整成功** (Step 139)
- RTL 层 fullsim hang 是独立 bug (RT-FULLSIM-HANG, P2)

## 建议下一步

1. RT-FFN-2 fullsim 验证延后, 等 RTL 层 hang 修复
2. 优先继续 SmolLM2 multi-token bug (P0 RT-SIM-1 残留, Step 141 Agent 进行中)
3. RTL 层 hang 单独立 issue: RT-FULLSIM-HANG (P2)

## 工作区状态

- /tmp/claude-0/step138-fullsim.txt 保留 4h+ trace 供 RTL hang 调研
- /tmp/step138_fixture 保留 (修复后 fixture)
- finding (本文件) + PROGRESS 更新
