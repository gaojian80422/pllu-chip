# Step 73 fullSim 验证结果 — RT-FULL-12 修复 + 新发现

## 目标

验证 VEC (input_fp32=0, output_fp32=1) L1 读取路径修复（commit 1e0de71b）在 64-PLLU fullSim 中生效。

## 结果

### RT-FULL-12 修复验证: PASS

VEC (0,1) 路径修复有效。trace 探针在 attention 执行过程中确认 L1 数据非零：

```
[trace pc=235] raw_phys_word_2320 = [0.076, -0.0006, -0.0372, 0.4167, -0.0535, 0.202, 0.0388, 0.183]
L1[0] RTL=[0.283, -0.2551, -0.0748, 0.2208, 0.9463, 0.0532, -0.0213, 0.0933]
L1[0] ref=[0.2776, -0.2484, -0.0739, 0.2258, 0.9204, 0.057, -0.0197, 0.0956]
```

RTL 值与 Python sim 参考值接近，确认 attention 内部计算不再全零。

### 新问题: RT-FULL-13 — attention output concat 全零

Q/K/V head remap 都正确产生了非零数据:
- post-q: nz=22/64, post-k: nz=22/64, post-v: nz=8/64
- softmax weight: [1.0, 0, 0, 0, 0, 0, 0, 0] (seq_len=1 正确)

但 concat 后全零:
```
[attn-concat] pllu0 activeBuf=1 nonzero=0/64
[scratch@0x011e 32xFP32] nz=0/32  ← FP32 累加器全零
```

**初步分析**: V×weight SCALE 操作或 FP32 累加路径有问题。可能原因:
1. SCALE (0,1) 的 output_fp32=1 写回路径：WRITE_LO/WRITE_HI 的地址可能不正确
2. FP32 累加 (ADD (1,1)) 的 a_data 来源（从 WRITE 后的 L1 读回）可能地址错误
3. RT-FULL-12b（REDUCE FP32）影响 score 计算，但 seq_len=1 应无影响

### 附带修复: LUT header + VEC mask

发现并修复了 15 个 Python sim 测试失败:
- **12 处 LUT header**: commit b74aa09a (DMA 调试 WIP) 将 `_on_set_lut` header 从 8B→12B 匹配 RTL，但 12 处测试未同步更新 inv_range 字段
- **3 处 VEC mask=0**: 测试认为 mask=0=全禁用，但 RTL/sim 设计为 mask=0=0xFF（全启用）
- 修复后: 1792 passed, 0 failed, 40 skipped

### R14 寄存器不一致

```
R14: RTL=32768 ref=491520
```
R14 在 attention 微码中用作循环计数器。差异可能与 RT-FULL-12b (REDUCE FP32 输出) 或 LOOP_START ABI 差异相关。

## 下一步

1. 调查 RT-FULL-13: attention output concat=0 根因（优先: VEC SCALE (0,1) 写回路径）
2. RT-FULL-12b: REDUCE FP32 read + L1 writeback 实现
3. 重跑 fullSim 验证
