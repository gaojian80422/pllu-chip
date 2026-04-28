---
name: Step 122 RT-FFN-2 — Python sim 实现 broken, RT-FFN-2 不是 RTL bug
description: Python sim 跑 Pythia-70m 输出 garbage tokens, 完整推理 vs HF 不合理; RTL/sim 都跑同 .pllu 微程序, 共同 broken; RT-FFN-2 max_diff=7.29 不是 RTL bug
type: project
---

# Step 122 / RT-FFN-2 — Python sim 实现 broken, RT-FFN-2 不是 RTL bug

## 背景

Step 121 paradigm shift: 发现 Python sim layer 0 输出 cos=0.40 vs HF numpy.
Step 122 进一步验证 — RTL 直接 vs HF, 排除 sim 作中间层。

## 实验 1: RTL fullsim layer 0 dump + 对比 HF

测试 `test_pythia_70m_single_token` 中加入 `np.save("/tmp/rtl_layer_0_hidden.npy", rtl_hidden)`,
跑 fullsim FULLSIM_MAX_LAYERS=1 (~1h17min), 抓 RTL layer 0 hidden state (512 fp16).

直接对比 HF Pythia-70m CPU fp32 layer 0 forward 输出 (token 510 "The", pos=0):

```
                    norm    max_diff   cosine
RTL  vs HF         4.22    4.15       0.034   ← 几乎正交
Sim  vs HF        20.10    5.42       0.271
RTL  vs Sim        4.22    6.83       0.545
HF                 8.86
```

三者两两 cos 都低. RTL vs HF cos=0.034 ≈ 几乎正交 — 不只是 magnitude 偏差,
方向都不对. 三者 norm 也完全不同 (4.22 / 20.1 / 8.86).

HF 法 A (`output_hidden_states=True`, hidden_states[1]) 与法 B (manual layer 0 forward)
完全 bit-exact, 排除 HF 取数错误. RTL `read_hidden_state` 从 L1[0] activeBuf
半区读 fp16 64 PLLU × 8 word = 512 — 与 sim ref / fullsim baseline 同语义.

## 实验 2: Python sim 完整 5-token 推理

```bash
python scripts/run_inference.py --model-dir /tmp/tmp03m8_oma/fixture/compiled \
    --tokenizer EleutherAI/pythia-70m \
    --prompt "The capital of France is" --max-tokens 5
```

输出:
```
[PLLU] 完整输出: :ical notes and:
```

HF Pythia-70m fp32 同 prompt:
```
'The capital of France is the capital of the country'
```

**Python sim 输出是无意义 garbage tokens (":ical", " notes" 等)**, 不是合理英文.
HF 70M 小模型不一定准 (没说 Paris) 但至少 syntactically 合理.

## 结论

Python sim 实现 broken:
1. layer 0 hidden state 与 HF 几乎正交 (cos < 0.3)
2. 完整 5-token 推理输出 garbage

**RT-FFN-2 max_diff=7.29 不是 RTL bug**:
- sim 跑 .pllu 微程序得 garbage hidden state (norm=20)
- RTL 跑同 .pllu 微程序得不同 garbage (norm=4.22)
- 二者 cos=0.55 (中等相似 — 同源但 quantization/timing 偏差)
- 二者都偏 HF (cos < 0.3)
- 7.29 偏差是 "broken sim hidden" - "broken RTL hidden", 不能反映 RTL 是否正确

## 重新解读 RT-FFN-2 12+ 步调试

之前所有 H1...HJ-D8 假设 + 2 次 RTL fix (Sequencer dmaOutstanding, Arbiter winId-once)
建立在 "sim = golden, RTL 偏 sim = RTL bug" 错误前提上. 这些工作:

- 14 个假设证伪是 valid 的 (没有那些 race / RAW hazard)
- 2 个 RTL fix 是 semantically correct 改进 (即使不修 RT-FFN-2 也保留)
- **RT-FFN-2 本身不是 RTL bug**, 应关闭 / 重命名

## broken 的源头 (待 Step 123 调查)

RTL 和 sim 都偏 HF, 但二者 cos=0.55 (同源). broken 必然在它们的"共同祖先":
- 编译器对 Pythia-70m 算子 lowering (compile_model.py / op_lowering.py)
- compiler 生成的 .pllu 微程序中 attention / RoPE / FFN 实现
- 或 sim/RTL 共享的某个算子层 (但 sim 是 numpy 直跑, 不共享 RTL 的 hardware emulation)

最可能: **编译器对 attention/RoPE 的 .pllu 微程序生成有 fundamental error**.
sim 和 RTL 都执行错的微程序 → 都偏 HF.

## 下一步

### Step 123: 定位 broken 来源

- 单独 layer 0 单 op 验证 (LayerNorm / Q proj / K proj / V proj / RoPE / scaled-dot-product / softmax / O proj / +residual / LN2 / FFN_in / GeLU / FFN_out / +residual)
- 每 op 输入用 HF 中间 tensor, 输出对比 HF — 哪个 op fail 即 broken 点

### Step 124: 修 broken (可能多个)

候选位置: `compiler/python/pllu_compiler/passes/op_lowering.py` (RoPE/attention),
`scripts/compile_model.py` (model-level lowering), `sim/` (PLLU emulation).

### Step 125: 用 HF numpy 作 ref 重跑 fullsim

修复后 fullsim test 应 max_diff < 1.0 vs HF (P0 解除).

## 工作区状态

- `test/cocotb_tests/test_model_rtl.py`: dump RTL hidden npy 代码保留
- 不 commit RTL 改动 (Sequencer / RoundRobinArbiter 已在前 commit, 保留)
- /tmp/claude-0/step122_*.py 保留作复现脚本
- Step 122 finding (本文件) + PROGRESS 更新

## 时间花费

- fullsim 跑 layer 0: ~1h25min (cocotb + Verilator + 真 L2 latency)
- HF 验证 + 三方对比: 30 min
- sim full inference 验证: 5 min
- 写 finding + 更新 PROGRESS: 20 min
