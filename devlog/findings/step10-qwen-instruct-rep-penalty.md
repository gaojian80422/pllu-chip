# Step 10: Qwen2.5-0.5B-Instruct E2E 测试 repetition_penalty 不对等

## 现象

E2E 回归测试中 Qwen2.5-0.5B-Instruct (chat 模式, 26 token prefill) 输出不匹配:
- CPU: [785, 4226, 311] = "The answer to"
- PLLU: [16, 10, 16] = "1+1"

## 根因

E2E 测试的 CPU 参考使用 `model.generate()`，该函数继承模型 `generation_config` 的默认参数。
Qwen2.5-0.5B-Instruct 的 `generation_config.json` 包含 `repetition_penalty: 1.1`。

### repetition_penalty 如何影响结果

Token 16 ('1') 在输入 "What is 1+1?" 中出现:
- 原始 logit: token 16 = 22.64, token 785 = 21.17 (gap = 1.47)
- 惩罚后: token 16 = 22.64 / 1.1 = 20.58, token 785 = 21.17 (不变)
- 排名翻转: 785 > 20.58 → CPU 选 785 ('The')

PLLU 不实现 repetition_penalty（这是应用层采样策略，非硬件功能），
因此输出 raw greedy top-1 = 16 ('1')。

### 验证

三种 CPU 推理方式对比（全部 26 token chat 输入）:
| 方式 | top-1 | token 16 logit | token 785 logit |
|------|-------|---------------|-----------------|
| model.forward() + argmax | 16 ('1') | 22.64 | 21.17 |
| model.generate(do_sample=False) | 785 ('The') | — (rep_penalty 生效) | — |
| 逐 token autoregressive forward | 16 ('1') | 22.64 | 21.17 |

model.generate() 是唯一产生 785 的方式，因为它应用了 rep_penalty。

## 修复

`test_e2e_model_regression.py` 的 `_cpu_generate()` 中显式设置 `repetition_penalty=1.0`，
确保 CPU 参考使用 raw greedy decode，与 PLLU 的推理行为对等。

## 历史

- `cd22535b`: Instruct 模型首次验证，使用 `compare_inference.py` (forward+argmax, 无 rep_penalty) → PASS
- `7ed6ffec`: 创建 E2E 回归测试，改用 `model.generate()` → 引入 rep_penalty 不对等
