# Step 60 Findings: REDUCE/LUT dispatch 嵌套修复

## 症状

64-PLLU fullSim 修复 L2 DMA 后，所有 64 PLLU 卡在 PC=498 (Pythia-70m 第一层)。
- 实际卡住的指令是 PC=497 的 REDUCE_OP (Sequencer 报 PC=498 因为 stall 时 PC 已自增)
- stallType=7 (LUT/REDUCE/SET_LUT 等待)
- 持续 100K+ 周期不推进

## 调试过程

通过 cocotb 内部信号采样：
- `iram[497]=0x313003C0` → 确认 IRAM 内容是 REDUCE_OP (op=SUM, length=8, fp32_accum=1)
- `reduceState=IDLE` → reduce 状态机从未进入 READ
- `rstart=0, rdone=0` → ReduceUnit 从未启动

## 根因

`PlluUnit.scala:246-307` 的代码结构：
```scala
switch(vfState) {
  is(VecFp32State.IDLE) {
    when(seq.io.vec.start && isFp32Vec) { ... }
    when(seq.io.vec.start && !isFp32Vec) { ... }
    when(seq.io.reduce.start) { reduceState := READ }  // ← 嵌套在 vfState=IDLE 内
    when(seq.io.lut.exec) { ... }                      // ← 同样嵌套
  }
  is(VecFp32State.READ) { ... }
  is(VecFp32State.COMPUTE) { ... }
  is(VecFp32State.WRITE_LO) { ... }   // ← FP32 输出 VEC_OP 经过此状态
  is(VecFp32State.WRITE_HI) { ... }   // ← 等待 slot 6 写 L1
}
```

**问题**: REDUCE_OP 和 LUT 的 dispatch 嵌套在 `is(VecFp32State.IDLE)` 内部，
意味着只有当 `vfState == IDLE` 时这些 dispatch 才能执行。

**触发条件**: PC=495 的 VEC_OP 是 FP32 模式 (input_fp32=output_fp32=True)，状态机走
`IDLE → READ → COMPUTE → WRITE_LO → WRITE_HI → IDLE`。WRITE_LO/WRITE_HI 必须等待 L1 slot 6
才能写回，可能耗时多个周期。

虽然 `vec.done` 在 `vfJustCompleted` 时触发清除 `stallWait=6`，Sequencer 推进到下一条指令，
但 PlluUnit 中的 `vfState` 状态机本身的更新有 1 拍延迟。在某些时序下，REDUCE_OP 触发
`reduce.start` 时 `vfState` 仍然不是 IDLE（可能是 WRITE_HI → IDLE 转换中），导致
`reduceState := READ` 的赋值被跳过。

reduce 永远不会启动，stallType=7 永久挂起。

## 修复

将 reduce 和 LUT 的 dispatch 从 `switch(vfState)` 块中移出，作为独立的 `when` 块：

```scala
switch(vfState) {
  is(VecFp32State.IDLE) {
    when(seq.io.vec.start && isFp32Vec) { ... }
    when(seq.io.vec.start && !isFp32Vec) { ... }
  }
  is(VecFp32State.READ) { ... }
  ...
}

// REDUCE / LUT dispatch: 不依赖 vfState，独立于 VEC 状态
when(seq.io.reduce.start) {
  reduceState := ReduceState.READ
  ...
}
when(seq.io.lut.exec) {
  ...
}
```

REDUCE 和 LUT 有自己独立的状态机 (`switch(reduceState)`, `switch(lutState)`)，
本来就不应该依赖 `vfState`。这是原代码结构的逻辑错误。

## 验证

修复后 64-PLLU fullSim：
- ✓ 不再卡在 PC=498
- ✓ 完成第 1 层 (cycle 150K → 199K)
- ✓ 进入第 2 层循环 (cycle 200K, PCs 回到 244)
- ✓ 完成第 2 层 (cycle 250K → 350K)  
- ✓ 所有 64 PLLU 在 cycle 380K HALT
- ✗ Hidden state 与 Python 参考不匹配 (NaN + 数值差异) — 独立的数值正确性问题

## 后续问题

新发现的 P1 问题：hidden state 包含 NaN，且数值与 Python sim 不一致。可能原因：
- 4 SimDram 的权重数据加载是否正确（每通道独立 SimDram）
- 某些通道访问的 DRAM 数据为零（导致后续 NaN 传播）
- 编译器尚未实现 per-chip 数据分片（PROGRESS 注释提到）
