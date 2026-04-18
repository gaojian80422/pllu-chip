# Step 74: RT-FULL-13 根因分析 — VecFp32 WRITE 状态机未检查 seqGrant

## 问题

attention output concat 全零。Q/K/V remap 后 PLLU L1 有非零数据，softmax weight 正确 (1.0)，但 FP32 累加器和最终输出全零。

## 根因

`PlluUnit.scala` 中 VecFp32 状态机的 WRITE_LO 和 WRITE_HI 状态转移条件只检查 `slotCounter === 6 && !seq.io.l1.*`，但**不检查 `l1Sram.io.seqGrant`**。

L1Sram 的 slot 6 共享规则：DMA 有优先权 (`seqGrantReg := sharedSlot && !io.dmaReq && ...`)。当 DMA 在 slot 6 抢占时：

1. `vecFp32WrActive` = True → 驱动 `seqWrVec` 和地址/数据
2. `seqGrantReg` = False (DMA 优先)
3. L1Sram: `when(io.seqWrVec && seqGrantReg)` → 写入不执行
4. **但状态机照常推进** WRITE_LO → WRITE_HI → IDLE
5. FP32 结果被静默丢弃

### 对比其他写回路径

| 路径 | 检查 seqGrant | 行为 |
|------|-------------|------|
| VecFp16 | ✅ `when(seqGrant) { pending := False }` | DMA 抢占 → 保持 pending → 重试 |
| MAC | ✅ `macWriteGrantPrev = RegNext(macWrActive && seqGrant)` | DMA 抢占 → 保持 pending → 重试 |
| LUT | ✅ `lutVecWriteGrantPrev = RegNext(lutVecWrActive && seqGrant)` | DMA 抢占 → 保持 pending → 重试 |
| **VecFp32** | ❌ 状态机直接转移 | DMA 抢占 → **写入丢失** |

## 为什么只在 fullSim 出现

- Python sim: 无时序，不模拟 DMA slot 抢占
- 简单 RTL 测试: 无并发 DMA，slot 6 不被抢占
- 64-PLLU fullSim: 高 DMA 流量，slot 6 冲突概率高 → 触发此 bug

## 修复

`PlluUnit.scala` WRITE_LO/WRITE_HI 转移条件增加 `l1Sram.io.seqGrant`：

```scala
// 修复前
when(l1Sram.io.slotCounter === 6 && !seq.io.l1.writeWord && ...) {
  vfState := VecFp32State.WRITE_HI  // 不管 L1 是否接受
}

// 修复后
when(l1Sram.io.slotCounter === 6 && !seq.io.l1.* && l1Sram.io.seqGrant) {
  vfState := VecFp32State.WRITE_HI  // 仅在 L1 确认接受后推进
}
```

## 验证

- RTL 编译 (sbt GenerateVerilog): PASS
- Python sim 全量 (1795 tests): PASS, 0 failed, 40 skipped
- 新增 PLLU 级 VEC FP32 管线集成测试 (3 tests): PASS
- cocotb PlluUnit: 待运行
- fullSim 64-PLLU: 待运行
