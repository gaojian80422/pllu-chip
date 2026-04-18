# Step 76: RT-FULL-14 fullSim 验证 + RT-FULL-12b 确认为下一个阻塞

## 目标

验证编译器 `_lower_kv_store` SWAP_BUFFER 修复（RT-FULL-14）在 64-PLLU fullSim 中生效。

## 结果

### RT-FULL-14 SWAP_BUFFER 修复: VERIFIED

KV cache DMA L1→L2 路径现在正确写入非零数据:

```
修复前: [v_dma compute@0x0916] nz=0/8 vals=[0.0, 0.0, ...]
修复后: [v_dma compute@0x0916] nz=8/8 vals=[-0.067, -0.1051, 0.1639, -0.1567, 0.0491, -0.1479, 0.0039, -0.0893]
```

attention concat 从 `nonzero=0/64` 改善到 `nonzero=11/64`。V DMA 数据从 L2 正确加载回来。

### Layer 0 MISMATCH: 512/512, max_diff=5.3379

全部 512 个元素与参考值不一致。偏差较大（max 5.34, mean 0.64），不是精度问题而是功能问题。

### 根因: RT-FULL-12b (REDUCE FP32) 是新的阻塞

关键证据:
- `scratch@0x011e (FP32 累加器) nz=0/32` — 全零
- attention loop 对 V 做 SCALE(V, softmax_weight) → FP32 中间结果 → REDUCE SUM → 写回 L1
- REDUCE SUM 的 `outputFp32ToL1` 在 RTL 未实现 → 累加结果不写回 L1 → 后续读到全零

### head0 数据泄露模式

concat 输出中 word1 = V DMA word1（完全相同值）:
```
[head0 word1] nz=8/8 vals=[-0.142, 0.1141, -0.5703, 0.2122, 0.062, 0.08, 1.6143, -0.1959]
[v_dma compute@0x0917] nz=8/8 vals=[-0.142, 0.1141, -0.5703, 0.2122, 0.062, 0.08, 1.6143, -0.1959]
```

V 数据在 DMA 加载后残留在 L1 输出区域。实际结果应通过 FP32 累加管线产生，而非 V 数据直接泄露。RT-FULL-12b 修复后此模式应消失。

### 性能数据

- Layer 0: 595,000 cycles, 17 barriers, ~91.5 ns/s simulation speed
- 实际墙钟时间: 13006 秒 ≈ 3.6 小时（含 fixture 生成）

### R14 寄存器不一致

`R14: RTL=32768 ref=491520` — 持续存在。可能与 LOOP_START ABI 差异相关（RTL SeqLoopStack 不写 regfile）。优先级低于 RT-FULL-12b。

## 结论

RT-FULL-14 已验证修复。RT-FULL-12b (REDUCE FP32 输入/输出) 确认为 fullSim 对齐的下一个阻塞项。设计文档已完成，准备进入实现。
