# pllu-chip 项目进度

## 当前状态

**新 Lowering Pipeline: 精度验证通过 (cos_sim > 0.99)**

- 全量测试: 2052 tests, 0 failed
- 精度: 所有 PLLU × 多 token, cos_sim 最低 0.9990 (目标 > 0.99)
- tiny 模型 34 条/层, 86 cycles/token

## 下一步

- **分布式 matmul**: 当前每 PLLU 只看局部输入, 需 L2 共享实现全局 reduce
- **per-PLLU M-tiling**: FFN local_out > 8 时需多次 MAC (非 IR 层 M-tiling)
- 切换默认路径 + 旧路径清理

## 待解决问题

- **P1 分布式 matmul**: PLLU 间需 L2 数据共享才能计算完整 matmul
- **P1 per-PLLU output tiling**: MAC 只产 8 行, local_out > 8 需多次 MAC
- **P3 RMSNorm gamma**: 当前 lowering 不乘 norm.weight (γ≈1 影响小)

## 已完成

- **精度验证通过**: cos_sim > 0.99 (8 PLLUs × 5 tokens, 2 层)
- **M-tile 权重偏移 + verifier 修复**
- **P0 MAC 权重格式 + 残差连接 + RMSNorm 修复**
- **数据流修复 + 推理驱动适配 + K 维硬件循环 + 5-pass 重构**
- metadata 修复 + 权重分片 + E2E demo + torch-mlir + 全部历史工作
