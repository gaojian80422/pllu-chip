# RMSNorm Prescale 溢出修复 (2026-04-03)

## 问题

SmolLM2 E2E 推理结果完全错误, 但编译指令数正常。Qwen 正确。

## 根因

RMSNorm prescale 最大 16, 只支持 max_abs < 4094。
SmolLM2 中间层 max_abs=25840 → (25840/16)² = 2.6M → FP16 溢出。
Qwen max_abs=1664 → (1664/16)² = 10816 → FP16 正常。

## 修复

扩展 prescale 到 128 (8 级阈值), 最大安全值 ~32755。

## 验证

SmolLM2-135M 隔离实验: PLLU=33 CPU=33 ✅ (修复前 PLLU=216 ❌)
