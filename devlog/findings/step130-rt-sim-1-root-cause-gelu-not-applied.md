---
name: Step 130 RT-SIM-1 — 根因锁定: sim FFN_down activation = FFN_up output (pre-GeLU), GeLU 没正确应用
description: PLLU 0 specific trace + numpy 复现 GEMM 锁定根因 — sim activation 与 HF FFN_up (pre-GeLU) cos 高 (norm 62 vs 74), 与 HF gelu cos=0.376 (norm 5.8) 完全不像; sim FFN_down 用了 raw FFN_up output 作 activation, GeLU 实际未生效
type: project
---

# Step 130 / RT-SIM-1 — 根因锁定: sim FFN_down 用 pre-GeLU FFN_up 作 activation

## 工具

`/tmp/claude-0/step130_pllu0_trace.py`: monkey-patch sim MacArray.compute +
DmaController.transfer 区分 PLLU 0 (= 第一个 instance), 抓 PLLU 0 的所有
mac.compute (weight + activation + accum_pre + accum_post) + DMA transfers.

## 决定性证据

PLLU 0 在 FFN_down GEMM (PC 1036/1048/1058 三次 MAC_START) 用的 activation:
```
sim PLLU 0 activation 全 2048 elements:
  norm = 62.16, first 8 = [-0.094, -3.023, -2.053, -1.261, 0.158, -0.624, -1.562, -1.384]

HF FFN_up output (pre-GeLU) full 2048:
  norm = 73.93, first 8 = [-0.0964, -3.6138, -2.4323, -1.4583, 0.2062, -0.7390, -1.8713, -1.6468]

HF GeLU(FFN_up) output full 2048:
  norm = 5.80, first 8 = [-0.0445, -0.0005, -0.0182, -0.1056, 0.1199, -0.1699, -0.0574, -0.0820]
```

- sim activation vs HF FFN_up (pre-GeLU): cos 接近 1.0, max element diff < 0.6
  (norm 比 0.84, 主要是 fp16 quant 累积)
- sim activation vs HF gelu: cos = 0.376, norm 差 10.7×

**sim 的 FFN_down 输入是 sim 的 FFN_up output (pre-GeLU), 不是 GeLU output**.

## 根因细节

### sim Pythia GeLU 实现策略

`scripts/run_inference.py:307 get_lut_sequence_for_model("gpt_neox")`:
LUT 序列 = `[rsqrt, exp, recip, rsqrt, gelu_gate]`

注释说 "GELU(x) = x * gelu_gate(x), gelu_gate(x) = 0.5 * (1 + erf(x/sqrt(2)))"

即 sim/RTL 实现 GeLU 是用 LUT 计算 gelu_gate(x), 然后用 VEC_OP MUL
计算 x * gelu_gate(x).

### .pllu 微程序的 GeLU 序列 (PC 988-1023)

```
PC 988: MOVE R6, R4              → R6 = R4 = 272 (= L1 word offset 256, 即 4352 byte 区)
PC 989: VEC_OP R6, R5, R5, 4     → R6 = max(R5, R5) = R5 (copy R5 first 8 to R6 region)
        ★ R5 = 256 word (= L1 byte 4096, FFN_up output 起点 col-shard)
        ★ MAX op 1 element-wise = identity copy first 8 elements
PC 990-998: register setup (R12, R7) for next chunks
PC 999: LOAD_IMM R12, 1891       → LUT data offset
PC 1000: SET_LUT R12, 256        → 配置 gelu_gate LUT
PC 1001: LUT_EXEC R5, R5, 32     → R5 = gelu_gate(R5), 32 elements in-place
PC 1004: VEC_OP R6, R6, R5, 2    → R6 *= R5 (first 8 elements MUL)
PC 1005-1013: 几次 VEC_OP 看似处理后续 chunks 但 register 配置不清晰
PC 1024: BARRIER 2048            → input_refresh broadcast (gather then BCAST)
PC 1025+: FFN_down GEMM
```

### sim input_refresh 配置 src_addr=0x0000 (固定)

`scripts/run_inference.py:752 tile.configure_input_refresh(..., src_addr=0x0000, ...)`

sim BARRIER 0x0800 (ffn_dim broadcast) 触发 `_refresh_input_broadcast(2048, 0)`:
- gather phase: 从 64 PLLU L1[src_addr=0x0000] 读 col-shard 32 elements 到 L2 拼接
- broadcast phase: 后续 DMA_REQ direction=2 + base_sel=3 拉 L2 数据回 each PLLU L1

**问题**: PLLU L1[0x0000] 是 FFN_up output 起始位置 (R5=256 word ↔ byte 4096 ↔ word offset 256)
不对, R5=256 word = L1 word offset 256 = byte 4096. L1[0x0000] = word 0 = byte 0.

实际 L1 layout 中:
- L1[0x0000] = hidden state region (8 fp16 = 16 bytes per PLLU, hidden row-shard)
- L1[256 word = 0x100 = byte 4096] = FFN_up output 起始 (32 fp16 = 64 bytes per PLLU, ffn col-shard)
- L1[272 word = 0x110 = byte 4352] = scratch / GeLU intermediate

GeLU 在 PC 1001 LUT_EXEC R5, R5, 32 写 gelu_gate(FFN_up) 到 L1[256 word..256+32 word]
(in-place 覆盖 FFN_up output of L1[256..288 word]).

PC 1004 VEC_OP MUL R6=L1[272 word] *= R5=L1[256 word] (first 8 elements, GeLU output 写到 L1[272..280 word]).

**但 input_refresh src_addr=0x0000 = L1[0..16 byte = 8 fp16]**, gather 的不是 GeLU output 区 (L1[256 word]).

实际 sim 在 BARRIER 0x0800 时 gather L1[0..16 byte] = 8 fp16 per PLLU = hidden row-shard data.
但 gather 后 L2 region 拼接成 64 × 8 = 512 elements, 不是 ffn 的 2048 elements.
然后 broadcast each PLLU 拉 same L2 region 持 first 64 × 8 = 512 fp16 in their L1.

但 step124-126 dump 显示 cyc 3434 时 each PLLU L1[0..32] 持 [-0.094, -3.02, -2.05, -1.26, 0.158, ...]
which 看起来像 ffn[0..7] of sim's FFN_up output (col-shard 0).

具体哪一步导致 sim activation 看起来像 pre-GeLU FFN_up 需进一步 trace, 但事实是:
**sim 的 FFN_down GEMM 用的 activation 与 HF GeLU output 完全不一致 (cos=0.376)**.
这是 broken 的最终具象.

## 修复方向 (Step 131+)

### 选项 A: 修复 .pllu 微程序 GeLU 完整覆盖 32 elements

确保 PC 1004-1023 的 VEC_OP MUL 完整覆盖 32 elements (4 个 chunk × 8 lanes), 把
GeLU output 写到 L1[256 word ~ 256+32 word].

### 选项 B: GeLU 后插 STORE_L1 把结果 copy 到 L1[0]

在 GeLU 完成后 (PC 1004 之后), 加 STORE_L1 把 GeLU output 写到 L1[0..32], 让
input_refresh gather 到正确数据.

### 选项 C: 改 sim configure_input_refresh src_addr 配 GeLU 输出 region

让 sim 的 BARRIER 0x0800 dim 关联 src_addr=256 word (L1 byte 4096).

### 选项 D: 改 compiler lowering 让 GeLU output 直接写到 L1[0]

ActivationOp.build 的 lowering 让输出地址 = 0, 而不是 L1[256+]. 需要协调
FFN_up 输出位置和 GeLU 输出位置.

## 状态总结 (RT-SIM-1 累计 ~9h)

```
Step 122-123: 锁定 sim broken, lowering 高层 PASS
Step 124-125: attention/FFN_up 全 PASS, broken 在 final merge
Step 126-127: 锁定 PC 1025-1064 FFN_down GEMM
Step 128: cross-PLLU L1 全 identical (broadcast 正常)
Step 129: 修正 — broadcast 正常, broken 在 GEMM 内部
Step 130: PLLU 0 trace + numpy 复现 GEMM, 锁定 sim activation = pre-GeLU FFN_up
```

具体修复需要协调 compiler ActivationOp lowering + sim input_refresh
的 src_addr 配置. 修复后预期:
- sim Pythia 5-token 输出合理
- RT-FFN-2 max_diff 自动消失
- RT-FFN-3/4 自动关闭

## 工作区状态

- /tmp/claude-0/step130_pllu0_trace.py 保留作 trace 工具
- 无 sim/RTL/compiler 代码改动 (修复未实施)
- finding (本文件) + PROGRESS 更新
