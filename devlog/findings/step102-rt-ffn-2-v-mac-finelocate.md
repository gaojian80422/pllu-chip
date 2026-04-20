# Step 102: RT-FFN-2 细粒度定位 — V MAC first head (pc=310..342) 发散指令追查

## 任务背景

承接 Step 100 (pc=310 全 bit-exact → pc=342 L1[0] 首发散, 15 probe + 根因 Top 3)。本 Step 加 4 细粒度 probe (pc=324/328/340/341), 判定 H1 MAC writeback 竞争 / H2 DMA 读错 / H3 VEC_OP 竞争。

## 运行结果

- fullsim nohup+disown detach 启动 2026-04-20 03:02:16 UTC
- Vtop PID 6661 → make 6627 → make 6592 → init(1) 真 detach ✓
- **wall time 17235s (4:47h)**, cycle 595000 natural HALT @ pc=1089, TEST PASS
- layer 0 max_diff=7.2871 (与 Step 93/100 一致, probe 只读)
- Step 94 narrow_stall=400k 零误报零漏报

## 4 新 probe 决定性判定

| pc | 阶段 | L1[0] | 判定 |
|---|---|---|---|
| **324** | V tile DMA (pc=322) 落地后 | ✅ **True** | V DMA 正确写入 L1 |
| **328** | attn_weights DMA (pc=326) 落地后 | ✅ **True** | attn_weights DMA 正确写入 |
| **340** | MAC_START (pc=335) 完成后 | ❌ **False** | **首次发散** |
| 341 | VEC_OP (pc=341) 前 | ❌ False | L1[0] 与 pc=340 完全一致 |
| 342 | BARRIER 7683 | ❌ False | 同 |

### pc=340 L1[0] 数据

```
RTL = [0.1816, -0.3494, -0.0323, -0.6768, 0.0753, -0.1575, 0.9312, -0.146]
ref = [0.0665, -0.2515, -0.3086, -0.4558, 0.0497, -0.0369, 0.749,  0.0411]
```

每 lane 偏差 0.1-0.3 量级, **非 ULP 级**, 结构性偏差。

### pc=340 vs pc=341 vs pc=342 L1[0] 完全相同

```
RTL all three = [0.1816, -0.3494, -0.0323, -0.6768, 0.0753, -0.1575, 0.9312, -0.146]
```

说明 VEC_OP (pc=341, 写 slot 2320) 和 BARRIER (pc=342) 都**没改变 L1[0]**, 确认 H3 VEC_OP 竞争完全排除 (Step 102 子代理前瞻判断正确)。

## 根因定位: H1 MAC FP16 writeback 竞争 确认

- **pc=324 V tile OK + pc=328 attn_weights OK** → **H2 DMA 读错 排除**
- **pc=340 MAC 完成后首次发散** → **pc=335 MAC_START R8,R9,64 (V × attention_weights FP16 MAC) 输出错误**
- **pc=341/342 L1[0] 无变化** → **H3 VEC_OP 竞争 排除**

**根因**: **pc=335 MAC_START FP16 MAC 的 writeback 路径存在类 Step 74 VecFp32 WRITE seqGrant 漏检的竞争 bug, 但本次是 FP16 版本**。

- Step 74 发现 VecFp32 WRITE 状态机漏检 seqGrant, DMA 抢占 slot 6 导致 FP32 结果丢失
- 本次 V × attention_weights 是 FP16 MAC_CONFIG 路径, 64-PLLU 同时 MAC, DMA (pc=331 attn_weights 的 1B 辅助 DMA + pc=338 1B) 抢占某个 slot, MAC 部分结果落不到 L1[0..7]

## 候选修复位置

- `rtl/src/main/scala/pllu/MacArrayV2.scala` — FP16 MAC writeback 状态机
- `rtl/src/main/scala/pllu/PlluUnit.scala` — MAC 完成信号 FSM (Step 74 修过 VecFp32 路径, 本次查 FP16 MAC 路径)
- `rtl/src/main/scala/pllu/Sequencer.scala` — seqGrant 产生逻辑, 本次检查 MAC_START 指令的 WRITE 路径是否正确 arbitration DMA

## 下一步

**改 RTL** (不是本 Step 的约束允许范围, 停下来请用户授权):
1. 定位 MacArrayV2 / PlluUnit FP16 MAC writeback 状态机, 检查是否有漏检 seqGrant / DMA 抢占 slot 的路径
2. 参考 Step 74 修 VecFp32 的 pattern (PlluUnit.scala FSM WRITE 状态加 seqGrant guard + 新增 PLLU 级 FP32 管线测试)
3. 修完后新增 cocotb 单元测试复现 V MAC + 辅助 DMA 并发场景, 单元级先绿
4. 再跑 fullsim 验证 max_diff 从 7.29 下降

## RT-FFN-3/4 自动合并?

Step 100 已推断:
- **RT-FFN-4** (pc=1028 0x3C00×8 饱和) = attention output 错值传到 FFN VEC_MUL 的自然结果
- **RT-FFN-3** (pc=942 scratch 9× 偏大) = 错 hidden 平方累加放大

RT-FFN-2 解决后优先验证这两个是否自动关闭, 很可能不用独立修。

## 文件改动

- `test/cocotb_tests/test_model_rtl.py`: _multi_pc_trace_probe 默认 trace_pcs 追加 pc=324/328/340/341
- `scripts/dump_python_sim_q_mac.py`: TRACE_PCS dict 追加 4 pc
- `devlog/findings/step102-rt-ffn-2-v-mac-finelocate.md`: 本 findings
- 原始日志: `/tmp/claude-0/step102-fullsim.txt` (不入 git)
