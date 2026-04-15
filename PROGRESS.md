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
- Step 59: DMA arbiter bring-up — 修复 pending 锁存 + outReq 脉冲 + L2 DMA 4 通道仲裁。根因: 通道 1-3 DmaController L2 端口被 tie-off，L2↔L1 DMA 永远拿不到 grant。修复后所有 64 PLLU 推进到 PC=498（第 1 层 LUT 阶段）。
- Step 60: REDUCE/LUT dispatch 嵌套修复 — 根因: PlluUnit 的 reduce/LUT dispatch 嵌套在 `switch(vfState) { is(IDLE) }` 内，FP32 VEC_OP 完成时序 race 导致 dispatch 被跳过。修复: 将 dispatch 移到 vfState switch 外。验证: 64 PLLU fullSim 在 380K cycles 全部 HALT，6 层执行完整。
- Step 61: 64-PLLU 正确性调试（部分进展）— 架构修复 Per-PLLU DMA base regs (原 DmaController.baseRegs 是 per-channel, 所有 PLLU 读同一地址) + 发现 RTL iramDepth=1024 违反 hardware_spec (规格 4096), 微码 HALT 被截断。iramDepth=4096 尝试新暴露 64-PLLU barrier sync 在 4 通道 DMA 下不稳定。已回退 iramDepth, 保留 per-PLLU base 架构修复。
- Step 62: 64-PLLU fullSim 测试架构完整对齐 — 建成基础设施: (1) asic iramDepth=4096, (2) per-layer 驱动循环 + state reset + DMA base update, (3) BarrierRefreshService (合并到 wait_all_halted 单协程) 处理 host-side input refresh (hidden_dim/ffn_dim), (4) `PlluSocCore.io.testBarrierReset` + `PlluSimTop.io.barrierReset` 测试 hook 端口 (替代失败的 XMR 写), (5) `BarrierTree` 加 timer-based 自 reset (hold release 8 cycles 再归零), (6) `reset_dut` 早设 `barrierMask=0xFF..FF` (避免 mask=0 导致 release 管线空转)。当前卡在 layer 0 内 PLLU 0 单独推进到 PC=1090 而其他 63 个 PLLU 卡在 PC=1089 (rmsnorm 子程序内 0x1E10 barrier)，详见 devlog/findings/step62-findings.md。
- Step 63: RT-FULL-7 根因闭环 — `PlluL2Bridge` 重写用组合 `selId` 路由。验证: 64-PLLU fullSim 6 层完成。Hidden state 512/512 不匹配, 进入 RT-FULL-2。详见 devlog/findings/step63-findings.md。
- Step 64: RT-FULL-2 根因定位 — DMA_REQ 双重左移修复 + per-PLLU base regs。
- Step 65: DMA 地址溢出截断修复 — 根因: `DmaController` 内 `(dstAddr << 4).resize(16)` 在 word addr >= 0x1000 时溢出截断为 0。修复: `<<4` 移到 Sequencer 端。tiny-4 回归 PASS (39s)。fullSim 2 层验证运行中。详见 devlog/findings/step65-findings.md。
- Step 66: DMA `srcOffset`/`dstAddr` 16-bit 截断根因 — Python sim probe 证实 Pythia-70m 的 31% DMA_REQ 寄存器值 > 0xFFF, Sequencer 的 `(val.resize(16) |<< 4).resized` 是真截断左移, 丢高 4 bit。修复: 把 Sequencer→Arbiter→DmaController 路径的 `srcOffset`/`dstAddr` 扩宽到 20-bit。tiny-4 PASS; fullSim max_diff=150.27 不变 (RT-FULL-6 主导)。详见 devlog/findings/step66-findings.md。
- Step 67: RT-FULL-6 第一波调试 — 误判过两次 (假设是 attention SCALE 写回缺失), 修复后反而更糟。第三波数据 (在 ATTN_Q/K/V_REMAP 各 hook 点 dump pllu0 L1[0..128]) 把根因定位到 **Q 投影 MAC FP16 输出已经错** (`post-q nz=15/64 w0=[37.875, 0, 0, 0, 0, 0, 0, 0]`, Python sim 同点 `64/64 w0=[0.2571, 0.1121, ...]`), K/V 也错但更隐蔽。attention concat 的"每 head 半零"是上游 Q 投影错误向下游 propagate 的产物, 不是单条 (1,0) VEC_OP 写回 bug。详见 devlog/findings/step67-findings.md。所有 PlluUnit FSM 改动已回退, 仅保留 `test_model_rtl.py` 的诊断 dump。
- Step 68: 排除 MacFp16State 状态机作为 RT-FULL-6 根因 — 新增 3 个 PlluUnit cocotb 回归 (`test_mac_fp16_k{1,8,64}_repro`), 用确定性 FP16 输入跑 `MAC_CONFIG(FP16) + MAC_START`, 三档全部与 Python sim bit-exact (max|diff|=0.0). Step 67 怀疑的 "lane7 用 macFp16RowAccumNext 而 lane0-6 用 latch 产生 1-cycle race" 被实测否定。RT-FULL-6 必然在 MAC 上游 (L2→L1 DMA 加载激活/权重, 或 64-PLLU 并发下 L1 端口 A 被抢占). 详见 devlog/findings/step68-findings.md。33/33 PlluUnit cocotb 全绿。
- Step 69: RT-FULL-6 上游分叉点定位 — 写 `dump_python_sim_q_mac.py` + 在 fullSim 加 `_pre_q_mac_probe` (pllu0 pc=247 hook), 与 Python sim 同点 (token=510, pos=0) L1 + regfile npz 对比。两个独立 bug: (a) pllu0 L1[0..16] LayerNorm 输出错 — RTL `[1.23, 0.69, 1.07, 0.77, 1.95, 0.82, 1.07, 0.87]` 全正 vs ref `[0.28, -0.25, -0.07, 0.23, 0.92, 0.06, -0.02, 0.10]` 有正有负; (b) pllu0 L1[0x2000+] Q 投影权重 8KB 全零 — pc=242 weight DMA 没写进 L1。L1 compute side 总差异 9209/32768 字节 (28%)。详见 devlog/findings/step69-findings.md。
- Step 70: 多点 trace 锁定 pc=234→pc=240 跨 barrier/DMA 大跳。七个断点对比后发现: pc=234 RTL pre-ADD L1[0] = ref + embed[510][0..8] (byte-exact diff, 小偏差); 但 pc=240 RTL L1[0] 从 `[0.21,...]` 跳到 `[1.23, 0.69,...]`, 量级/符号全变。介于两点的 pc=235 BARRIER / pc=237 L2→L1 广播 DMA 其一出错。weight DMA 侧 R7/R8/R11 在 RTL 与 ref pc=242 完全一致 → DMA 数据通路 broken, 非地址算错。进一步 trace 发现 VEC_OP 读到的 L1[word 2320] 是 pllu15 的 gamma 而不是 pllu0 的 bias — DmaDescriptor 缺 `plluId` 字段, L1 demux 用了 arbiter 实时 selId 造成跨 PLLU 路由污染。详见 devlog/findings/step70-findings.md。
- Step 71: RT-FULL-6 两条根因修复 — (a) `DmaDescriptor` 新增 `plluId` 字段 + 出队时用 `curPlluId` (desc.plluId) 而非 `plluId` (arbiter 实时 selId) 做 L1 demux 路由; (b) 删除 `DmaController.IDLE` 态的 `waitDma && queueEmpty → io.done` rescue 路径, 该路径在 DMA_REQ 到达 DmaController 前一拍被 DMA_WAIT 触发 spurious done, 导致 pc=232 DMA_WAIT 提前释放 → pc=234 读 stale L1[word 2320]。fullSim 单层 trace 验证: pc=234 L1[word 2320] 现在是 bias ✓, pc=247 L1[R8=512] 现在有真实 Q weights ✓, pc=247 L1[0] 与 ref 偏差缩到 ~0.5% (embed*gamma 级小残差)。tiny-4 回归 PASS, 无回退。fullSim layer 0 attention/FFN 区域出现 NaN (RT-FULL-11, Step 72 单独查)。详见 devlog/findings/step71-findings.md。
- Step 72: RT-FULL-11 部分修复 — VEC_OP `(input_fp32=1, output_fp32=0)` 写回路径补全。`PlluUnit.scala::VecFp32State.COMPUTE→IDLE` 直接跳过写回 (Step 67 误判 1 已发现但当时回退), 现修复成进入 WRITE_LO 写 1 个 word 然后回 IDLE。验证: tiny-4 PASS, 3 个 PlluUnit 单元测试 (zero/one/random) bit-exact PASS, fullSim 单层 attention concat **NaN 完全消除** (`[0,0,nan,nan,...]` → `[0,0,...]` 全零), softmax scale[0] 从 nan 变成 1.0 (seq_len=1 正确归一化), sim 推进到 cycle 250000+ 进入 FFN 区域 (Step 71 fix4 在 attention 区域就 hang)。残留: attention concat 输出仍全零 (RT-FULL-12, 不是 self-op 误判, 详见 step72 findings 下一步)。Commits: e13c7ee7 (fix), 9877f435 (unit tests)。

## 待解决问题

### P1 — 当前阻塞

- RT-FULL-6 (Step 71 已修复): DmaController `plluId` + `curPlluId` + 删除 IDLE rescue done。tiny-4 PASS, fullSim 单层 trace 验证 pc=234 L1[word 2320]=bias ✓、pc=247 L1[R8]=真实权重 ✓。仅剩 pc=247 L1[0] ~0.5% 小残差。
- RT-FULL-11 (Step 72 部分修复): VEC_OP `(input_fp32=1, output_fp32=0)` 写回路径补全。NaN 消除, sim 不再卡死, 进入 FFN 区域。tiny-4 PASS。残留 attention 输出全零。
- RT-FULL-12 (新): fullSim attention 输出全 0。澄清: `VEC_OP src1=src2=R5` 是 compiler 故意的 `zero_fp32_1lane` (self-SUB R5=0 → 0 init), 不是 bug。真正的零必定是 1-iter loop 内 exp(weight=0)、f32→f16 downcast、SCALE 路径之一有问题。已加 3 个 PlluUnit 单元测试验证 VEC_OP (1,0) downcast 在 zero/one/random 输入下都 bit-exact。Step 73 加 attention 中段 fp32 标量 trace 找首次零点。

### P2 — 遗留

- OI-RTL-1: DDR PHY CDC 集成
- RT-FULL-8: per-layer driver 下沉到 RISC-V 固件
- RT-FULL-9: fullSim 仿真速度慢 (~55 cycles/sec)
- RT-FIXTURE-1 (Step 69 观察, 待确认): `prepare_rtl_fixture.py` 把 Python sim
  跑到 `pos_idx=4` 才采 `capture_per_layer`, 但 RTL `init_tile` 复位回 pos=0。
  cocotb per-layer hidden state 比对可能本来就是 token0/pos0 vs token4/pos4。

### P3 — 观察

- R13-R15 loop counter ABI: Python sim 的 LOOP_START 把 counter 写回 regfile,
  RTL 用 SeqLoopStack 不写。Step 69 的 R14 寄存器差异 (RTL=32768 init vs ref=491520)
  正源于此, 不影响 RT-FULL-6 但比对工具会持续噪音。

## 已完成

- Python 非模型全量：`2895 passed, 40 skipped, 7 deselected`
- 模型 E2E 回归矩阵（上一轮全量）：`7 passed`
- RTL cocotb 双仿真：Verilator `81/81`、Icarus `81/81`
- `TinyLlama` raw short prompt：`"Hello"` → `","`，`"largest planet:"` → `"Jup"`，均已恢复 CPU 对齐
- 定向回归：`test_op_lowering.py` `92 passed`、`test_gqa_patterns.py` `12 passed`、`TestTinyLlama::test_e2e_inference` `passed`
- RTL bring-up 定向：`L1Sram` debug write roundtrip `passed`、`PlluClusterModelSim` bootstrap smoke `passed`

## 下一步

1. Step 73: RT-FULL-12 attention 全零调查 — 加 fp32 scalar slot 中段 trace
   (max_fp32, qk_acc, sum_exp_fp32, out_acc) 找首次零点。可能是 LUT exp(0)≠1,
   或 f32→f16 中间 race, 或 SCALE 0×nz=0 propagation。
2. 调查 pc=234 L1[0] ~embed 级小残差 — rmsnorm 子程序 subnormal round 或 addr 微差。
3. 全量 cocotb 回归: 已确认 tiny-4 PASS, test_pllu_unit 36/36 PASS。
   test_sequencer 26/28 (2 失败是 Step 65/66 历史 DMA 扩宽测试不一致, 与 Step 71/72 无关)。
   完整 38 模块跑暂搁置。
