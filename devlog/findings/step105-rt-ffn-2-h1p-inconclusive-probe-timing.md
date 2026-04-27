# Step 105 / RT-FFN-2 — H1' 判定未决, probe 采样时机与 MAC FSM 生命周期不对齐

## 任务

Step 104 fullsim 完成后 (PASS, max_diff=7.2871, 4:42h), 按 Step 104 finding
的 "H1' / H2' 判定表" 与 "主代理接力命令集" 做**只读分析**, 不改 RTL /
编译器, 不 commit。

## 核心 probe 数据 (fullsim pllu0 首次 capture)

### pc=332/333/334 MAC_CONFIG 前后 + pre-MAC_START

| pc | ns | ab | `mac_mode` | `mac_accum` | `mac_outmode` | `macFp16AccumRegs[0]` (hex) | RTL L1[0] fp16 | ref L1[0] fp16 | L1[0] 匹配 |
|---|---|---|---|---|---|---|---|---|---|
| 332 | 226040 | 0 | 2 | 0 | 1 | `0xbe21155e` | `[-0.0665, -0.1472, -1.3555, 1.1406, -4.6094, ...]` | 同 RTL (bit-exact) | **OK** |
| 333 | 226042 | 0 | 2 | 0 | 1 | `0xbe21155e` | 同 pc=332 | 同 RTL | **OK** |
| 334 | 275922 | 1 | 2 | 0 | 1 | `0xbe21155e` (**完全相同**) | `[-0.0665, -0.1472, -1.3555, 1.1406, -4.6094, ...]` (与 pc=332 相同) | `[0.2776, -0.2484, -0.0739, 0.2258, 0.9204, 0.057, -0.0197, 0.0956]` | **DIFF** |

完整 pc=334 `macFp16AccumRegs[0..7]`:
`['0xbe21155e', '0x3d7883f8', '0xbf42297a', '0x3e7110ee', '0xc02564a9', '0xbe4251ca', '0xbf4165df', '0xbe214875']`
(与 pc=332/333 字节级相同)

### pc=340/341/342 MAC_START 之后

| pc | ns | RTL L1[0] fp16 | ref L1[0] fp16 | diff 量级 |
|---|---|---|---|---|
| 340 | 281082 | `[0.1816, -0.3494, -0.0323, -0.6768, 0.0753, -0.1575, 0.9312, -0.146]` | `[0.0665, -0.2515, -0.3086, -0.4558, 0.0497, -0.0369, 0.749, 0.0411]` | 每 lane 0.03-0.27 |
| 341 | 312044 | 同 pc=340 | 同 pc=340 ref | 同 |
| 342 | 312046 | 同 pc=340 | `[0.0611, -0.2131, -0.2961, -0.4529, 0.0626, -0.0379, 0.7202, 0.0454]` | 略微不同 (post VEC_OP) |

### layer 0 output (fullsim 收尾)

```
MISMATCH 512/512  max_diff=7.2871  mean_diff=0.533281
[0] RTL=-0.171021 ref=-0.137207
[2] RTL=0.1006    ref=-1.1475
[4] RTL=0.0681    ref=1.5010
```

max_diff 与 Step 102/103 一致, 新增 probe 无副作用。

## H1' / H2' 判定表填充

| 观察量 | 实测 | 判定表对应 |
|---|---|---|
| pc=334 `mac_fp16_accum[0..7]` 全 0? | **否** (非零, 上次 MAC 残留) | H1' SUSPECT 方向 |
| pc=333 `mac_mode` | 2 (FP16) | 正确 |
| pc=333 `mac_accum` | 0 (不累加) | **编译器 accum 位无误** |
| pc=333 `mac_outmode` | 1 | 与 Step 104 判定表"V MAC 应 = 0"不符, 但**表本身错**: `_lower_tiled_gemm` 对 V MAC 生成 `is_last_k=True`, imm[4]=1 → outMode=1 **正确** (单 K-tile, is_first_k ∧ is_last_k 同时真) |

## 判定结果: **H1' 判定未决, 但倾向排除; 采样时机问题优先**

### 为何未决

`macFp16AccumRegs` 的寄存器语义 (PlluUnit.scala:594-610):

```scala
is(MacFp16State.IDLE) {
  when(macFp16Start) {                         // MAC_START && mode==2
    when(!seq.io.mac.accum) {
      for (i <- 0 until 8) macFp16AccumRegs(i) := B(0, 32 bits)
    }
    macFp16State := MacFp16State.ACT_REQ
  }
}
```

- **MAC 结束后 FSM 回 IDLE, `macFp16AccumRegs` 保留最后累加值**, 不自动归零。
- 下一个 MAC_START 触发时, 若 `accum=0` 则清零 (发生在同一拍的下一个时钟沿)。
- pc=332/333/334 都处于 MAC IDLE 状态 (时间戳 226040/226042/275922 跨度 ~25k 周期, 足够完成一次或多次 MAC), 读到的 `mac_fp16_accum` 就是 **上次 V×attn_weights (或更早 Q/K) MAC 的最终结果残留**, 这是**设计预期行为, 不是 bug**。

### 采样时机问题 (比 H1' 更优先的观察)

- **RTL `macFp16AccumRegs[0]=0xbe21155e`** 在 pc=332/333/334 完全相同 — 说明这三次采样时 MAC FSM 都处于 IDLE (没在累加). 但 pc=334 时间戳 275922ns 比 pc=333 晚了 ~25k cycles, 中间**应该已经执行过 V MAC 头 0**。
- **RTL pc=334 L1[0] = [-0.0665, -0.1472, -1.3555, 1.1406, -4.6094, ...]** 与 pc=332 **完全一致** (未被 V MAC 修改)。
- **Python sim ref pc=334 L1[0] = [0.2776, -0.2484, -0.0739, 0.2258, 0.9204, ...]** 与 pc=332/333 不同 — Python sim 的 pc=334 采样**发生在 V MAC 头 0 完成后** (可能是 V MAC 多头循环的第 2 次经过 pc=334)。

**结论**: RTL 的 `captured[pc] = first-time`, Python sim 同样 `first-time`, 但两侧 "first-time" 对应的**循环迭代**不同。pc=334 可能在 V 多头循环 (heads=8) 中被执行 8 次, RTL 第一次和 Python sim 第一次不在同一迭代。

这解释了:
- pc=334 L1[0] 对比结果 "DIFF" 有**采样错位**污染, 不能独立判定 H1'。
- pc=340 L1[0] 的偏差**是实际 V MAC 计算结果的差异** (时间戳 281082ns, V MAC 已写 scratch slot 2320 和 L1[R12=512]), 这才是干净的比对。

### H2' (scatter DMA 污染) 已由 RTL 架构推导排除

(见 Step 104 finding "H2' 补充", port A/B 物理隔离 `activeBuf XOR` 寄存器)
当前数据未推翻该推导。

## 不可忽略的观察: `mac_outmode=1` 与 `mac_accum=0`

- **编译器 `_lower_tiled_gemm`** 对 V MAC 生成 `mac_imm = 2 | 0 | 16 = 0x12`, 即
  `imm[1:0]=2 (FP16)`, `imm[3:2]=00 (accum=0)`, `imm[4]=1 (last_k=dequant/output)`。
- **RTL** 解码 `macModeReg=2`, `macAccumReg=0`, `macOutputModeReg=1` — 与编译器完全匹配。
- **Step 104 判定表中 "FP16 V MAC 应 = 0"** 的预期**是错的**, 已在本 finding 纠正。实际
  `outMode=1` 是正常的 "single K-tile, output with dequant" 配置。

## 结论

1. **H1' 累加器残留**: 从 pc=334 `mac_fp16_accum` 非 0 的 **表面现象** 看像 H1' SUSPECT,
   但这是 MAC FSM 的**预期行为** (FSM 返回 IDLE 后保留最终结果), 下一个 MAC_START 会
   按 `accum=0` 清零。**不能从现有 probe 独立判定 H1' 成立**。
2. **H2' scatter DMA 污染**: 按 Step 104 RTL 架构推导 **排除** (port A/B 物理 XOR 隔离),
   fullsim 无反例。
3. **采样时机错位** (新发现, **P1 优先级**): RTL 与 Python sim 在 pc=334 的首次捕获
   对应**不同的多头循环迭代**, 导致 pc=334 L1[0] 差异不能作为 H1' 证据。
4. **pc=340 差异 (真实 V MAC 结果)**: diff mask = [+0.115, -0.098, +0.276, -0.221,
   +0.026, -0.121, +0.182, -0.187], **不是 accum 残留叠加模式** (非单调偏置), 更像
   **乘积/累加过程中的系统性错算** (例如读到错的 V tile 或错的 attn_weights 值, 或
   MAC FSM 中某一拍错用了上一头的 activation block / weight word)。

## Step 106 建议 (按优先级排序)

### 优先级 1: 修 probe 采样, 区分多头迭代

当前 `_multi_pc_trace_probe` 是 `captured[pc] = first-time`. 建议:

- **改 probe 实现**: 按 pc + 第 N 次出现 (N ∈ {0..7} 对应 V 多头 0..7) 分别 capture,
  key 变 `captured[(pc, iter_n)]`。`scripts/dump_python_sim_q_mac.py::TRACE_PCS`
  同样按 (pc, iter_n) 索引。
- **或者**: 在 V MAC 多头循环**之前** 插入一个专用标记 pc (例如 LOOP_START 前一指令),
  采样"固定迭代 0"的 MAC_START 前后状态。

位置:
- `test/cocotb_tests/test_model_rtl.py:495-628` (`_multi_pc_trace_probe` 主循环)
- `scripts/dump_python_sim_q_mac.py:92-101` (TRACE_PCS dict)

### 优先级 2: 新增 MAC FSM 中间态 probe

Step 104 finding 4) 分支建议过 "扩展 probe 看 MAC **中间态** (ACT_REQ/RESP/
WEIGHT_REQ/RESP) 的累加过程数据". 具体新增:

- pc=335 (MAC_START 指令本身): dump `macFp16State`, `macFp16KIdxReg`,
  `macFp16RowIdxReg`, `macFp16ActBlockReg` — 确认 FSM 进入 ACT_REQ 时 accum 已 clear。
- pc=335 MAC_START 后 M 拍 (M=50, 覆盖一次 K=64 的 ACT/WEIGHT 循环): 周期性 dump
  `macFp16AccumRegs` 看累加过程是否预期 (例如每 8 行完成后 row 累加值是否正确)。

这需要 **专用时间触发** probe (不是 pc 触发), 实现方式: 在 `pc_sig==335` 触发后
启动 N 拍的连续采样协程。

位置: `test/cocotb_tests/test_model_rtl.py` 新增协程。

### 优先级 3: 独立单元级 V MAC 测试 (对比 Python sim 与 RTL)

Step 103 已做过 "FP16 MAC + 并发 DMA" 单元测试 bit-exact. 当前缺的是 **多头循环**
的单元级测试:

- 输入: V tile (head 0..7, hd=64) + attn_weights (head 0..7)
- 配置: 8 次 MAC_CONFIG (全部 accum=0, last_k=1) + MAC_START
- 输出: 8 × [d_head=64] FP16 结果
- 对比: Python sim vs RTL 逐迭代 bit-exact

若单元级 bit-exact → 问题在 fullsim 的**多 PLLU DMA 交互** (非 V MAC 内部); 若
有差异 → 缩窄到单 PLLU V MAC 路径。

位置: `test/cocotb_tests/test_pllu_unit.py` 新增 test case (参考 Step 103 现有 test)。

## 约束与声明

- 本 Step **只读分析**, 未改 RTL / 编译器 / Python sim。
- 未 commit 未 push。
- Step 104 判定表的 "FP16 V MAC outMode 应 = 0" 项**修正** (实际应 = 1, 见上文).
- `macFp16AccumRegs` 持久寄存器语义文档化 (Step 104 未明确说明):
  MAC FSM 结束后保留最终结果直到下一个 MAC_START 清零, 这是**设计预期**, 非 bug。

## 文件改动列表

- `devlog/findings/step105-rt-ffn-2-h1p-inconclusive-probe-timing.md` — 本 finding
- `PROGRESS.md` — 更新当前阶段 / RT-FFN-2 假设 / 下一步到 Step 106

## 时间花费

40 分钟: 读 Step 104 finding → 读 fullsim log (probe 数据 + layer 0 output) →
对比 /tmp/q_mac_ref.npz (reinterpret l1_scratch/l1_0 为 fp16) → 交叉比对
RTL L1[0] vs ref L1[0] for pc=332..342 → 审 PlluUnit.scala:594-640 MAC FSM
生命周期 → 审 Sequencer.scala:715-729 MAC_CONFIG 编码 → 写 finding。
