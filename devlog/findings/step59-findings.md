# Step 59 Findings: 4ch DMA L2 端口修复

## 根因

PlluSocCore.scala 中 4 通道 DMA 路径，通道 1-3 的 DmaController L2 端口被 tie-off：
```scala
ctrl.io.l2RdData := B(0, 128 bits)
ctrl.io.l2Grant  := False  // 永远不给 L2 grant
```

但编译器生成的微码包含大量 L2↔L1 DMA 操作（direction=2/3），用于:
- InputLoadOp: L2→L1 加载激活
- OutputStoreOp: L1→L2 写回结果
- KV cache 操作

通道 0 有 L2 连接正常工作，通道 1-3 的 DMA 在请求 L2 时永远等不到 grant，卡死在 TRANSFER 状态。

## 修复

在 4 通道路径中添加 L2 DMA 端口的 round-robin 仲裁：
- 4 个 DmaController 共享 L2Sram 的单个 DMA 端口
- Round-robin 公平调度，grant 时指针前进
- 2-bit 自然溢出实现 wrap-around（numDmaCh=4 是 2 的幂）

## 验证状态

修复后 64-PLLU 仿真观察：
- 通道 1-3 PLLU 不再永久卡死（原 P0 已解决）
- 所有 64 PLLU 都能推进执行（PC 从 244→248→252→263→270...）
- DMA 轮转延迟 ~40K cycles/轮次（16 PLLU/通道串行处理），非阻塞
- PLLU 63 是每轮最后完成的（local index 15），但最终能追上

## 后续观察

- DmaController 3 持续 busy（l1=1/0 采样时偶尔看到 L1 grant 未到），系统在正常工作
- 6 层模型 × 多 DMA 轮次，总仿真周期可能达 1M+
- 增大 max_cycles 到 2M 以适应 4 通道 DMA 的更长执行时间
