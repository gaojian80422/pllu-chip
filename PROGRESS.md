# pllu-chip 项目进度

## 当前阶段

- 64-PLLU 全 RTL 模型级仿真基础设施已建成，进入模型逐个验证阶段。
- 当前基线：编译器/仿真主线稳定绿态；4-PLLU `tiny` RTL 已对齐。

## Step 状态

- Step 40: 最新代码状态全量验证收口完成，确认主线回到稳定绿态。
- Step 41: 新提示词短回归暴露 `TinyLlama` raw short prompt 缺口。
- Step 42: 问题面收缩到 `token0 / layer0 / layer1` 的历史 KV 形成链。
- Step 43: 修复 `normalized rsqrt` 的 subnormal FP16 标量路径，`TinyLlama` raw short prompt 恢复 CPU 对齐。
- Step 44: `tiny-4` RTL bring-up 基础设施已补齐（debug bootstrap + modelSim + 缺失 ISA），当前已能在 `PlluClusterModelSim` 执行到 `HALT`，但 hidden state 仍未与 Python sim 对齐。
- Step 45: 改为 Python sim vs RTL 事件 trace 对比后，首个稳定分叉已收口到 `L2_STORE_V` 中段缺失（前 16 条一致，后 16 条未出现）。
- Step 46: barrier 生命周期与 `64/128` refresh 已对齐；当前首个稳定分叉进一步前移到指令级 `L2_STORE_V` 半程缺失，疑似控制流/循环语义差异。
- Step 47: `tiny` 参考路径的 attention 误分类已修正，Sequencer 的 L1/L2 直连握手已系统化；当前关键 trace 基本对齐，问题已推进到纯数值偏差。
- Step 48: 首个内容级偏差已固定在 `stage=1 / imm=0x1E10 / pllu0`，且只影响 local shard 前 8 元素，当前聚焦 low-128b 内容生成路径。
- Step 49: 已补齐 FP16 `VEC_OP` 正式写回、subnormal 语义、`REDUCE_OP` 的 L1 取数/完成写回、以及 `L2_LOAD_V` 的持久化 L1 写回；当前首个上游分叉已推进到 `stage=3 / pc=295 / VEC_OP imm=18` 的 `slot272` 标量链。
- Step 50: 已把 `slot272 -> slot278 -> LUT_EXEC` 根因链完全打穿，并补上 `LUT_EXEC` 的正式 L1 读/写状态机；当前 P1 已收口到 `SET_LUT` 缺失 L1→LUT RAM 装表通路，导致 `pc250 LUT_EXEC` 输入正确但输出为 `0`。
- Step 51: 已补齐 `SET_LUT` 装表/stall 语义、统一编译器与 runtime 的 LUT 地址分配，并确认 `LUT_EXEC count=1` 已对齐；当前首差继续收口到 `pc367 / LUT_EXEC count=128` 之前的 `R5` 输入区低半块异常。
- Step 52: 已把 `pc367` 前的低半块异常继续打穿到 `pc317 MAC_START`；本轮补了 `MAC_CONFIG` 持久锁存与 `MAC_START -> input_addr` 写回骨架，并确认当前新的 P1 是 `PlluUnit/MacArrayV2` 的 FP16 `MAC_START(k=8)` 取数调度仍与 Python 参考不一致，导致 MAC 写回全零。
- Step 53: 已为 FP16 `MAC_START` 接入专用读算写状态机并阻止其与后续 `VEC_OP` 抢 `macRd`；首个 `pc317 MAC_START` 已基本打通，当前最早根因继续前移到 `stage=3 / pc=368` 的 `LUT_EXEC count=128` 输入/输出链。
- Step 54: 已修复 `VecAlu lane_mask=0` 兼容语义并清理模型级回归中的临时 debug 门槛；`tiny-4` RTL vs Python sim 的单 token 模型级回归已连续两轮通过，当前 bring-up 主问题已解决。
- Step 55: 已同步 `sim/vec.py` 的 `lane_mask=0 => 0xFF` 语义，并补齐 FP16/FP32 两条 VecAlu 定向 cocotb 回归；模型级 `tiny-4` RTL 回归再次通过，当前主线已进入稳定性扩展阶段。
- Step 56: 64-PLLU 全 RTL 仿真基础设施完成 — PlluFullSimTop 705K 行 Verilator 编译通过；Pythia-70m 首次运行发现单 DMA 瓶颈（64x 竞争）。
- Step 57: DMA 架构深度分析 → hardware_spec v3.0：4 通道 × 512-bit scatter DMA + L1 双端口。
- Step 58: RTL 实现 — L1SramDualPort (cocotb 4/4 PASS) + 4× DmaController + PlluSocCore 集成 + 4× SimDram + Verilator 编译通过。
- Step 59: DMA arbiter bring-up — 修复 pending 锁存 + outReq 脉冲。所有 64 PLLU DMA 可完成。通道 1-3 PLLU 卡在 PC=244 (SWAP_BUFFER 后不推进)，调试中。

## 待解决问题

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成

## 已完成

- Python 非模型全量：`2895 passed, 40 skipped, 7 deselected`
- 模型 E2E 回归矩阵（上一轮全量）：`7 passed`
- RTL cocotb 双仿真：Verilator `81/81`、Icarus `81/81`
- `TinyLlama` raw short prompt：`"Hello"` → `","`，`"largest planet:"` → `"Jup"`，均已恢复 CPU 对齐
- 定向回归：`test_op_lowering.py` `92 passed`、`test_gqa_patterns.py` `12 passed`、`TestTinyLlama::test_e2e_inference` `passed`
- RTL bring-up 定向：`L1Sram` debug write roundtrip `passed`、`PlluClusterModelSim` bootstrap smoke `passed`

## 下一步

1. DMA scatter engine RTL 实现（4 通道 × 512-bit + scatter crossbar）
2. L1 SRAM 双端口改造（计算端口 + DMA 专用端口）
3. PlluFullSimTop 集成新 DMA + 重新验证 Pythia-70m
4. 全模型矩阵 64-PLLU RTL 回归
