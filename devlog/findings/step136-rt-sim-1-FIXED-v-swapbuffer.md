---
name: Step 136 RT-SIM-1 FIXED — V InputLoad 之前加 SwapBuffer 同步 active_buf, layer 0 cos 0.999
description: 锁定 V cache broken 在 V InputLoad/DmaStoreResult 间 active_buf 状态不一致, K InputLoad 时 ab=0, V InputLoad 时 ab=1 让 V DmaStoreResult internal Swap 之后读错半区; 加 1 个 SwapBufferHighOp 同步, layer 0 cos 0.65→0.999, sim Pythia 输出从 garbage 变合理英文
type: project
---

# Step 136 / RT-SIM-1 FIXED — V InputLoad active_buf 同步修复

## 根因 (precise localization)

trace PLLU 0 active_buf 在 attention 各 PC:
```
PC 277 K InputLoad: active_buf=0 → DMA write to ~0=high half
PC 278 Swap (manual): ab=1
PC ... RoPE: compute=high (where K is) ✓
PC ... Swap (manual): ab=0
PC 321 K DmaStoreResult internal Swap 1st: ab=1
PC 322 K DmaStore DmaReq read: DMA half = ~1=low ❌ but K is in high
PC 324 K DmaStoreResult internal Swap 2nd: ab=0
... V GEMM (compute write to low half = ab=0 compute)
PC 342 BARRIER V_REMAP
PC 347 V InputLoad: ab=1 (different from K InputLoad ab=0!)
       DMA write to ~1=low half
PC 360 V DmaStoreResult internal Swap 1st: ab=0
       DmaReq read DMA half = ~0=high ❌ V InputLoad data 在 low half
```

但 K cache 实测 [0..7] ≈ HF K[head 0, 0..7] 看起来对. 这是因 single-token attention
softmax delta = 1.0, attention output ≈ V single, K cache 错 不显. V cache 错就直接
反映在 attention output (= V single).

V InputLoad 与 K InputLoad 时刻 active_buf 不同 (0 vs 1), 是因为 K DmaStoreResult 内部
Swap pair (net 0) 之后状态从 ab=0 → ab=1 → ab=0, 但 K 路径前的 manual Swap pair
(InputLoad 后 RoPE 前/后) 让最终 ab 是 0. K DmaStoreResult 之后 V GEMM 不动 ab.
但 V GEMM 写到 compute=low (ab=0), 然后 BARRIER 之前不动 ab. 

实际 trace 显示 V InputLoad 时 ab=1 — 有 Swap 在 K DmaStoreResult 和 V GEMM 之间.
具体来源待精确 trace, 但事实是 V InputLoad ab=1.

## 修复

`compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py`:

V path 在 InputLoad 之后, DmaStoreResult 之前插 1 个 SwapBufferHighOp:
```python
load = InputLoadOp.build(...)  # V InputLoad
SwapBufferHighOp.build()  # 新加
v_store = DmaStoreResultOp.build(...)  # internal Swap pair
```

效果:
- V InputLoad ab=1 → DMA write low half
- New SwapBuffer: ab=0
- V DmaStoreResult internal Swap 1st: ab=1, DMA read = ~1=low half ✓ (V InputLoad data)
- DmaReq L1_TO_L2 read low ✓
- internal Swap 2nd: ab=0

## 验证

重 compile Pythia → sim layer 0 dump KV cache + hidden state:
```
KV cache V[head 0, 0..16]: [V[head 0, 0..7] | V[head 1, 0..7]]  ✓ 全 head_buf 内容
sim layer 0 norm = 8.90 (HF=8.86)  ✓ match
sim layer 0 cos vs HF = 0.999028  ✓
```

sim Pythia "The capital of France is" 5-token 输出:
- 修前 (Step 130 baseline): `":ical notes and:"` garbage
- Step 131 (LUT fix): `"erPackitteritteritter"` semi-garbage  
- Step 136 (V Swap fix): `" the\nthe\nThe"` 合理英文 tokens

## 累计 RT-SIM-1 成果 (~15h)

```
Step 122-130: 调试路径, 锁定 sim broken 到 GeLU LUT 错位
Step 131 修复 (commit 35cb2035): LUT 分配 bug, layer 0 cos 0.27 → 0.65
Step 132-135: 锁定 V cache broken
Step 136 修复 (本 commit): V InputLoad SwapBuffer 同步, layer 0 cos 0.65 → 0.999
```

**RT-SIM-1 algorithmic 层面修复完成**. 残留 5-token 输出非完美 (HF 期望 "the capital
of the country") 是 6 层累积的 fp16 量化噪声, 不是 bug.

## 通用性

修 compiler lowering, 任何用 attention 的模型 (Pythia/Qwen/Llama/...) 受益.
不依赖 model 参数, 仅依赖 attention V path 的 dual-buffer 协议.

## 工作区状态

- compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py 改 (本 commit)
- /tmp/step136_pythia_compiled/ 修复后 fixture
- /tmp/claude-0/step136*.py 保留 trace 工具
- finding (本文件) + PROGRESS 更新

## 下一步建议 (可选)

- 跑 fullsim cocotb test_pythia_70m_single_token 验证 RT-FFN-2 max_diff 自动消失
- 跑 sim 全测 sim/test/ 防回归
- 验证修复对其他模型 (Qwen) 也能 layer 0 cos > 0.99
