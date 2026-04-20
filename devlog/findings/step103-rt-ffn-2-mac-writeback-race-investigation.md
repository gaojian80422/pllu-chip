# Step 103 / RT-FFN-2 — MAC FP16 writeback race 调查与单元级排除

## 任务

承接 Step 102 定位 (pc=335 MAC_START FP16 V × attention_weights 后 L1[0] 首次发散, 偏差 0.1-0.3 量级)。用户已授权改 RTL。任务: 比对 FP16 MAC vs Step 74 修过的 VecFp32 WRITE 路径, 写单元级 TDD 测试复现, 改 RTL.

## 结论概要

**单元级无法复现 Step 102 fullsim 偏差。**Step 74 的 `seqGrant` guard 已经正确应用到 FP16 MAC writeback 路径, FP16 MAC + 间歇并发 DMA 单元级 bit-exact。真正根因需要 cluster 级 (64-PLLU + L2 + DMA arbiter) 复现, 或 fullsim 加强 probe 定位, **不在 PlluUnit RTL 范围内**。

## RTL 对比: FP16 MAC vs Step 74 VecFp32 WRITE

### Step 74 VecFp32 WRITE 路径 (PlluUnit.scala L309-325)

```scala
is(VecFp32State.WRITE_LO) {
  // RT-FULL-13 修复: 必须检查 seqGrant
  when(l1Sram.io.slotCounter === 6 && !seq.io.l1.* && l1Sram.io.seqGrant) {
    vfState := VecFp32State.WRITE_HI
  }
}
is(VecFp32State.WRITE_HI) {
  when(l1Sram.io.slotCounter === 6 && !seq.io.l1.* && l1Sram.io.seqGrant) {
    vfState := VecFp32State.IDLE
  }
}
```

### FP16 MAC writeback 路径 (PlluUnit.scala L942-966, L1140-1143)

```scala
val macWrActive = macWritePending &&
                  (l1Sram.io.slotCounter === 6) &&
                  !seq.io.l1.* &&
                  !vecFp32WrActive
val macWriteGrantPrev = RegNext(macWrActive && l1Sram.io.seqGrant) init(False)
...
when(macWriteGrantPrev) {
  macWritePending := False
  macWriteDone := True
}
```

**判定**: FP16 MAC writeback **已经** 用 `l1Sram.io.seqGrant` guard (RegNext pattern 等效于 Step 74 的状态机 guard)。DMA 抢占 slot 6 时 `seqGrant=False`, `macWriteGrantPrev` 保持 False, `macWritePending` 保持 True, 下一个 slot 6 重试 — **正确行为**, 非 Step 74 同类 bug。

### FP16 MAC 读取路径 (macFp16State FSM, L593-660)

- ACT_REQ: 等 `l1Sram.io.macGrant`, `macGrant := macSlot && macRdReq`
- macGrant 只受 slot 0/1/2/4 + req 控制, **不受 DMA 影响** (DMA 走 slot 3/5/6)
- `macFp16ActReadGrantPrev = RegNext((ACT_REQ) && macGrant)` — 下一拍在 ACT_RESP 状态锁存 macRdData

**结论**: 读取路径无 DMA 抢占风险, `macRdData` 通过 readSync 1 拍延迟正确。

## 单元级 TDD 复现实验

新增 `test/cocotb_tests/test_pllu_unit.py::test_mac_fp16_k64_with_concurrent_dma` (回归守卫, 非 RED):

### 实验 1: MAC FP16 k=64 + 100% DMA 抢占 (port A dmaL1Req 拉满)

**结果**: MAC 永远不 HALT (14600 cycle 超时)。

**分析**: 当 DMA 持续抢占 slot 6, `seqGrant` 永远 False → `macWriteGrantPrev` 永远 False → `macWritePending` 永不清零 → `seq.io.mac.done` 永不到 Sequencer → stallWait=2 永不释放 → 微程序死锁。

**P2 发现**: 这不是 Step 102 的表现 (fullsim 正常完成但结果偏差), 因此**不是 Step 102 根因**。但暴露: **缺少 DMA / Seq slot-6 公平反压机制**, 极端压力下可死锁。记录到 PROGRESS.md。

### 实验 2: MAC FP16 k=64 + 间歇 DMA 抢占 (每 16 cycle 抢 2 cycle)

**结果**:
```
[DMA+MAC] k=64 RTL: [2.869, 3.572, -0.316, -5.359, 6.469, 1.269, -1.424, 8.945]
[DMA+MAC] k=64 PY : [2.869, 3.572, -0.316, -5.359, 6.469, 1.269, -1.424, 8.945]
[DMA+MAC] k=64 max|diff| = 0.0
```

**bit-exact**, Icarus + Verilator 双仿真均 PASS。

**结论**: PlluUnit 级 FP16 MAC writeback 在间歇 DMA 干扰下**完全正确**, Step 102 fullsim 偏差 (0.1-0.3 量级) **无法在单元级复现**。

## 为何单元级复现不了

fullsim 额外上下文:
1. **Multi-PLLU + L2 + DMA arbiter**: 64 PLLUs 共享 DMA arbiter, 真实 DMA 活动不是简单 dmaL1Req 拉高, 而是经 DmaRequestArbiter + scatter 分发
2. **跨层状态**: layer 0 之前多次 MAC FP16, 累加器寄存器 / MAC_CONFIG accum 标志的跨调用残留未覆盖
3. **MAC_CONFIG 时序**: fullsim 的 MAC_CONFIG 紧跟在其他 MAC 完成之后, 有可能 `macModeReg` / `macAccumReg` 刷新时机问题
4. **Port B scatter DMA**: L1SramDualPort port B 每 cycle 可写 128-bit, 无时隙限制。**如果 scatter 路径把数据写到 activeBuf 同半区**（语义/编译器 bug）, 会污染 MAC 读区

## 新怀疑 (待 Step 104 fullsim probe 验证)

Step 102 数据每 lane 偏差混合正负, 量级一致 ≈ 0.05-0.3. 不像单项 MAC 结果覆盖 (那会是 lane 0 错 + 其他 0), 更像:
- **H1' 累加器残留**: 上一次 MAC FP16 的 `macFp16AccumRegs` 没清零, V × attn_weights 与之叠加。触发条件: pc=335 前 MAC_CONFIG 的 `accum` bit 错设。RTL 层 `when(!seq.io.mac.accum) { accumRegs := 0 }` 是正确的 — 根因在**编译器/前端选择 MAC_CONFIG imm**。
- **H2' Port B scatter DMA 污染 MAC 读区**: 检查 Step 102 pc=331 512B DMA 和 pc=338 1B DMA 走 port A 还是 port B, 以及目标地址是否越界到 MAC activeBuf 半区

## 文件改动

- `test/cocotb_tests/test_pllu_unit.py`: 新增 `_run_mac_fp16_with_concurrent_dma` helper + `test_mac_fp16_k64_with_concurrent_dma` 测试 (阴性回归, 验证 PlluUnit 级 FP16 MAC + 间歇 DMA bit-exact)
- **无 RTL 改动** (根因不在 PlluUnit, Step 74 pattern 已正确应用)

## 双仿真回归

| SIM | test_pllu_unit 总数 | PASS | FAIL |
|-----|-----|------|------|
| Icarus  | 51 | 51 | 0 |
| Verilator (test_mac_fp16_k64_with_concurrent_dma 单测) | 1 | 1 | 0 |

新加的 test_mac_fp16_k64_with_concurrent_dma 在两个仿真器下都 bit-exact PASS, 无回归。

## 问题识别与分级

| 级别 | 问题 | 处理 |
|------|------|------|
| **P0** | Step 102 RT-FFN-2 根因仍未定位 | Step 104 fullsim 加 MAC_CONFIG imm/macAccumReg/accum_regs 预置值 probe + port B scatter DMA 目标地址 trace |
| **P2** | 100% DMA 抢占 slot 6 会使 MAC writeback 死锁 | 记录到 PROGRESS.md, 后续增加 Sequencer side timeout / priority inversion 机制 |

## 下一步 (Step 104)

1. 在 fullsim probe 加:
   - pc=333 ≈ MAC_CONFIG 前 macModeReg / macAccumReg 值
   - pc=335 前 `macFp16AccumRegs(0..7)` 初始值 (应全 0)
   - pc=331/338 DMA_REQ 走 port A 还是 port B + 目标物理地址
2. 若 H1' (累加器残留) 成立 → 修编译器 MAC_CONFIG imm 生成
3. 若 H2' (scatter 写污染) 成立 → 改 L1SramDualPort port B 或 scatter 路由逻辑
4. 不再假设是 PlluUnit 级 RTL 竞争 bug

## 时间花费

90 分钟软上限内, 完成 RTL 对比 + 2 个单元级实验 + 发现 P2 死锁 + findings。未做实际 RTL 改动, 因为数据不支持 "Step 74 同类 bug" 假设。
