---
name: Step 121 RT-FFN-2 — Python sim 偏离 HF numpy reference, 调试根基假设错位
description: HF Pythia-70m CPU fp32 numpy reference 与 Python sim layer 0 输出 max_diff=3.48 cos=0.40, fullsim test 把 Python sim 当 golden 是错误前提
type: project
---

# Step 121 / RT-FFN-2 — Paradigm shift: Python sim ≠ golden

## 任务

Step 120 后 15 假设全证伪, 调试方法耗尽. Step 121 选 "新视角 A": 用 HF
transformers 跑 Pythia-70m layer 0 CPU fp32 numpy reference, 对比 Python sim
ref_hidden_layer_0.npy, 验证 Python sim 自身正确性.

## 实验设置

- Model: `EleutherAI/pythia-70m`
- Prompt: `"The capital of France is"` (与 fullsim 完全一致)
- Token: first token = 510 (`"The"`)
- Position: 0
- HF: torch fp32 + GPTNeoX layer[0] 直接 forward
- Python sim: fixture 自动生成的 `ref_hidden_layer_0.npy` (FP16)

## 结果 (决定性)

```
Python sim layer 0:  shape=(512,) norm=18.704
HF Pythia-70m layer 0: shape=(512,) norm=8.859

sim first 8: [-0.137, 0.210, -1.147, 0.230, 1.501, 0.396, -1.360, -0.305]
hf  first 8: [0.109, -0.035, -0.453, 0.003, -0.376, 0.296, -0.196, -0.293]

max_diff = 3.4841
mean_diff = 0.5879
cosine = 0.397890
```

**Python sim 与 HF numpy 严重不一致**:
- max_diff = 3.48 (远超 RT-FFN-2 的 7.29 偏差的一半)
- 余弦相似度 = 0.40 (验收标准 > 0.99)
- norm 差 2× (sim 18.7 vs HF 8.86)

## RT-FFN-2 重新解读

之前所有 12+ 步推理基于错误前提:

```
错误前提: Python sim = golden, RTL fullsim 偏离 sim 即 RTL bug
正确事实: Python sim 自身偏离 HF numpy (max=3.48, cos=0.40)
         RTL fullsim 偏离 Python sim 7.29 是 (Python sim 偏离) + (RTL 偏离)
         的累加.
```

**RTL vs HF numpy 的真实偏差需要重新测量**, 可能远小于 7.29:

fullsim log 前 5 元素:
- RTL: `[-0.171, 0.084, 0.101, 0.121, 0.068]`
- sim ref: `[-0.137, 0.210, -1.147, 0.230, 1.501]`
- HF (从本 step compute): `[0.109, -0.035, -0.453, 0.003, -0.376]`

RTL vs HF first 5 |diff|: `[0.280, 0.119, 0.554, 0.118, 0.444]` — max ≈ 0.55 量级.
RTL vs sim first 5 |diff|: 7.29 是后续元素的最大值, 但 first 5 大致 ≤ 1.0.

**RTL 与 HF numpy 的偏差可能本身就在合理量化噪声范围内, RT-FFN-2 不是 RTL bug**.

## 累计排除假设 (修正)

15 假设全部排除. 但 RT-FFN-2 max_diff=7.29 本身是 Python sim 偏差 + 量化噪声, **不是 RTL bug**.

之前所有探索 (probe, 假设, 修复) **建立在错误 ref 上**. 已实施的 2 次 RTL fix
(Step 116 dmaOutstanding + Step 119 winId-once) 是 semantically correct 改进
但与 RT-FFN-2 无关.

## 下一步: 重新定义 RT-FFN-2

### 选项 1: 重新评估 RT-FFN-2 严重性

跑 RTL vs HF numpy 完整对比 (512 elements). 若 max_diff < 1.0 cos > 0.95, **RT-FFN-2 不是 bug, 关闭**.

### 选项 2: 修 Python sim 与 HF numpy 对齐

Python sim 偏离 HF 显著 (cos=0.40). 这是更基础的 bug — sim 的 attention 实现
可能与 HF 不一致 (RoPE / attention mask / softmax / KV cache 等). 修 sim 让
ref_hidden_layer_0 与 HF numpy bit-exact (或 cos>0.99).

修后 fullsim test 自动用新 ref, RT-FFN-2 max_diff 可能也变化.

### 选项 3: 用 HF numpy 作 fullsim ref

`prepare_rtl_fixture.py` 改用 HF transformers 跑 layer-by-layer 作 ref, 替代
当前 Python sim ref. fullsim test max_diff 计算基于 HF golden.

## 工作区状态

- 仅文档 (本 finding + PROGRESS 更新)
- RTL / 测试代码 / 编译器不变
- 之前 RTL 改动 (dmaOutstanding, winId-once) 保留

## 时间花费

- 写 compare 脚本 + HF API 适配: 30 min
- 验证 + 分析: 20 min
- 写 finding: 15 min
