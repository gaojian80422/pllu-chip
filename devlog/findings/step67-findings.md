# Step 67 — RT-FULL-6 第一波调试: 根因定位至 Q 投影 MAC

## 目标

收口 RT-FULL-6: fullSim Pythia-70m 每个 attention head 64 元素中只有 32 个非零,
`first4=[0,0,0,0]`, 8 heads 同模式。Step 66 DMA 20-bit 修复后未改善, 是 fullSim
max_diff=150 的主导根因。

## 走过的弯路

### 误判 1: 假设 attention 输出 SCALE 的 (1,0) FP32→FP16 写回丢失

通过解码 iram 发现 attention 输出阶段 (pc 654-686) 用 8 次 `VEC_OP imm=0x1004`
(input_fp32=1, output_fp32=0) 做 in-place FP32→FP16 downcast, 然后 8 次
`VEC_OP imm=0x000e` SCALE。审查 `PlluUnit.scala` 的 vfState FSM 发现
`(inputFp32=1, outputFp32=0)` 路径的 COMPUTE → IDLE 转移**没有任何 L1 写回触发**
— `vecFp16WrActive` 只在 `!isFp32Vec` 下 fire, `vecFp32WrActive` 只在 WRITE_LO/HI
下 fire, 这条路径两个都不命中。

**修复尝试**: 让 (1,0) 也走 WRITE_LO 写一次 vecResultLo。

**结果**: tiny-4 PASS, 但 fullSim head0 从 `nonzero=32/64` 变成 `nonzero=0/64`
**更糟了**。回退。

### 误判 2: 假设 attention concat 的 32/64 反映 SCALE 半区写回

实际上 Python sim probe 显示 Python sim 在 ATTN_OUTPUT_CONCAT 时刻每个 head
64/64 全非零 — Python 微码语义无问题, RTL 是真 bug。

但是用 `_remap_attention_projection` 的 host hook 在 ATTN_Q/K/V_REMAP 各点 dump
RTL 的 `pllu0 L1[0..128]`, 发现:

| 阶段 | RTL nz/64 | RTL w0 first8 | Python nz/64 | Python w0 first8 |
|------|-----------|---------------|---------------|------------------|
| post-q | 15/64 | `[37.875, 0, 0, 0, 0, 0, 0, 0]` | 64/64 | `[0.2571, 0.1121, -0.8555, 1.4814, -0.104, -4.8008, -5.6797, 0.4802]` |
| post-k | 22/64 | `[0.0565, -0.1077, 0.3818, -0.0777, -0.2316, 0.0909, -0.058, 0.3579]` | 64/64 | `[-0.0665, -0.1472, -1.3555, 1.1406, -4.6094, -1.7236, -5.0391, 0.5557]` |
| post-v | 8/64 | `[0.0045, 0.0246, -0.0117, -0.0094, 0.0094, -0.0079, 0.0024, -0.0033]` | 64/64 | `[0.0611, -0.2131, -0.2961, -0.4529, 0.0626, -0.0379, 0.7202, 0.0454]` |

**这才是真根因**: Q 投影 MAC 已经 broken — w0 lane 0 是饱和 37.875, lanes 1-7 全零。
K/V 虽然 8/8 非零但数值与 Python sim 完全不符 (尤其 V 数量级小约 100×)。

attention concat 阶段的"32/64 半零"只是 Q/K/V 错误向下游 propagate 的产物。
真正的 bug 在 **MAC FP16 计算路径** (Q 投影用的 `MAC_CONFIG imm=0x0012` =
prec=2 FP16) 或它周围的 DMA / 双缓冲调度。

## 已确认的事实

1. tiny-4 测试始终 PASS — tiny-4 不触发这条 path (tiny model 微码不一样)
2. `test_vec_alu_fp32.py::test_fp32in_fp16out_add` 一直绿 — 该测试旁路 PlluUnit
   的 vfState FSM, 直接驱动 VecAlu io, 所以集成层的 bug 隐形
3. fullSim Pythia-70m 的 6 层 max_diff=150.27 自 Step 65 起未改变, 与 Step 66
   DMA 修复无关 — DMA 是另一个真 bug 但不主导 max_diff
4. Python sim 同微码 6 层逐层 hidden state 全部正确, 所以 bug 100% 在 RTL 一侧

## 推断 (待下个 step 验证)

候选根因 (按概率排序):
1. **MAC FP16 状态机 (`PlluUnit.scala:550-617` `MacFp16State`) 的写回时序**:
   `macWritePending` → slot 6 写回, `macResultReg` 拼出的方式 (line 603-607)
   把 lane 7 用 `macFp16RowAccumNext` 而 lane 0-6 用 `macFp16AccumRegs` 锁存值,
   不同 row 对应的累加器在最后一个 cycle 处于不同 latch 阶段 — 可能 lane
   定向有 1 拍 race。
2. **L2→L1 DMA 加载激活的字节数不对**: pc=237 `DMA_REQ ... imm=0x2c40`
   要求 64 word = 1024 字节, dir=2 baseSel=3。如果 DMA 实际只搬了部分,
   activation 半区为零, MAC 输入只有少量非零 → 输出数值偏小且只有 lane 0 (
   bias 路径的常量) 接近合理。
3. **Q 路径 vs K/V 路径的差异**: Q 在 rmsnorm 后第一次执行, 状态机可能存在
   "首次执行" race; K/V 在循环里, 此时状态已稳定。但 K/V 数据也错, 只是不那么
   极端。

## 下一步 (Step 68)

1. 加 cocotb 单元回归: `test_pllu_unit.py` 直接跑 `MAC_CONFIG(prec=2)` +
   `MAC_START(k=64)`, 对比 Python sim 同输入的 8 FP16 输出。能不能在 PlluUnit
   级别复现 RTL Q 偏差。
2. 如能复现, 直接打印 `macFp16AccumRegs` per-cycle 跟踪 8 row 的累加值, 找
   不一致点。
3. 如不能复现, 在 fullSim 上加 RTL `pre-MAC pllu0 L1[R9*16:64]` (激活原始数据)
   dump, 与 Python sim L1 对比, 看是 DMA 数据问题还是 MAC 计算问题。

## 暂存状态

- `PlluUnit.scala`: 已回退 RT-FULL-6 修复尝试, 与 Step 66 后状态一致
- `test_model_rtl.py`: **保留** `_concat_attention_outputs` 和
  `_remap_attention_projection` 中的诊断 dump (head0/scratch/scale), 后续调试
  用得到
- 此 step 的 RTL 改动: 仅 PlluUnit 的诊断 / FSM 修改全部回退
- Step 66 (DMA 20-bit 字节地址) 的修复保留并已通过 tiny-4 验证

## 方法论

1. **不要被症状的"漂亮 pattern"误导**: "每 head 半零" 不一定意味着写回半区丢失
   — 在 RTL 里这是上游 (Q/K/V 投影) 错误经过下游计算 + saturation 的结果, 不是
   单一指令的 bug。
2. **多检查点 dump 比单点 dump 强 10 倍**: 在 ATTN_Q/K/V_REMAP 三个 host hook
   点同时 dump pllu0 L1, 一眼看到分叉发生在更早 — Q 投影输出阶段, 不是
   attention output 阶段。如果只看 ATTN_OUTPUT_CONCAT, 永远到不了 Q。
3. **修复要定向到具体 RTL 路径**: 我看到 `(1,0)` FSM 路径有写回缺口就直接动手,
   没先验证它是不是真的被微码使用。结果该路径在 attention 输出 pc 654-686 是
   被使用的, 但**也是被覆盖的下游**, 修了反而暴露上游 (Q 投影) 的零数据。先
   trace data flow 再动 FSM。
