# Step 100: RT-FFN-6 方向 A — attention 后半 + FFN-MUL 细粒度 probe 完整 fullsim

## 任务背景

承接 Step 95 (FFN probe 确认 pc=713 已发散, pc=1028 L1[R12=3*16]=0x3C00×8 饱和, pc=942 scratch = 276 vs 30.14 9× 偏大), Step 96 (attention 后半 7 probe 设置完成但子代理 token 退出导致 subprocess 被 kill), Step 99 (PlluUnit 单元级排除 H3 writeback 竞争, 根因必在 64-PLLU + DMA + L2 + barrier 组合)。

本 Step 叠加 Step 96 的 7 attention probe (pc=310/342/501/624/694/705/712) + 8 FFN-MUL 细粒度 probe (pc=1008/1011/1014/1017/1018/1021/1024/1027), 一次 fullsim 完整覆盖两组 BUG 盲区。

## 运行结果

- fullsim nohup + disown 真 detach 启动 2026-04-19 12:43:25 UTC
- Vtop PID 27852 → make 27820 → make 27780 → init(1) 真 orphan
- cycle 595000 natural HALT @ pc=1089, bar_rel=17, TEST **PASS**
- **wall time 16872s (4:41h)**, ratio 70.53 ns/s (~84 cycles/sec)
- Step 94 narrow_stall_window=400000 **零误报零漏报**
- layer 0 max_diff=7.2871 (与 Step 93 一致, 符合 probe 只读不改 RTL 预期)

## Attention 后半 7 probe 结果

| pc | L1[0] | L1[R12] | scratch | 含义 |
|---|---|---|---|---|
| **310** | ✅ **True** | ✅ True | ✅ True | V MAC SWAP_BUFFER 入口 — **全 bit-exact** |
| **342** | ❌ False | ✅ | ✅ | V MAC first head BARRIER 7683 — **L1[0] 首次发散** |
| 501 | ❌ | ❌ | ❌ | softmax REDUCE denom |
| 624 | ❌ | ❌ | ❌ | attn_out×V 累加末 |
| 694 | ❌ | ❌ | ❌ | concat BARRIER 7684 |
| 705 | ❌ | ❌ | ❌ | O-proj MAC_START (reg_diff R12) |
| 712 | ❌ | ✅ | ❌ | O-proj BARRIER 7426 |

### pc=342 首次发散 L1[0] 数据

```
RTL = [0.1816, -0.3494, -0.0323, -0.6768, 0.0753, -0.1575, 0.9312, -0.146]
ref = [0.0611, -0.2131, -0.2961, -0.4529, 0.0626, -0.0379, 0.7202, 0.0454]
```

每 lane 偏差 **0.1-0.3 量级**, 非 ULP 级, **结构性偏差**。

## 关键结论: RT-FFN-2 首次发散 pc = 310..342 之间

pc=310 到 pc=342 反汇编 (`/tmp/claude-0/step96-iram-attn-disasm.txt`):

```
 310: SWAP_BUFFER            ; V MAC 入口
 311-320: loop counter 维护
 321: SWAP_BUFFER
 322: DMA_REQ R5, R12, 13320 ; V tile 从 L2 → L1 (13320B)
 323: DMA_WAIT
 324: SWAP_BUFFER
 325: LOAD_IMM R12, 0
 326: DMA_REQ R12, R9, 11328 ; attention_weights (11328B)
 327: DMA_WAIT
 328: MOVE R11, R12
 329: LOAD_L1 R7, R3, 2
 330: ADD_R R7, R7, R11
 331: DMA_REQ R7, R8, 512    ; 小 tile (512B)
 332: DMA_WAIT
 333: SWAP_BUFFER
 334: LOAD_L1 R12, R3, 66
 335: MAC_START R8, R9, 64   ; ★ V × attention_weights FP16 MAC
 336: LOAD_L1 R7, R3, 107
 337-339: 1B DMA + wait
 340: LOAD_IMM R12, 2320
 341: VEC_OP R5, R5, R12, 0  ; post-MAC VEC 写 slot 2320
 342: BARRIER 7683            ; ★ first head 完成
```

**关键指令**:
1. **pc=322 V tile DMA** (13320B)
2. **pc=326 attention_weights DMA** (11328B)
3. **pc=335 MAC_START R8,R9,64** — V × attn_weights FP16 MAC (64 iter)
4. **pc=341 VEC_OP opcode=0** — 写 slot 2320 (attention output concat)

## 根因 Top 3 假设

### H1 (最可能): V MAC writeback 竞争 (类 Step 74 VecFp32 WRITE 漏检)
Step 74 发现 VecFp32 WRITE 状态机漏检 seqGrant, DMA 抢占 slot 6 导致 FP32 结果丢失。本次可能是 FP16 MAC 路径有类似竞争。64-PLLU 同时 V-MAC, DMA 抢占让 V tile / attn_weights 部分写入丢失。pc=342 L1[0] 每 lane 偏差 0.1-0.3 符合部分累加丢失的表现。
**验证**: MAC_START 前后加 probe, 看 L1[V] / L1[attn_weights] 输入是否就已错。

### H2: V tile DMA (pc=322) 或 attn_weights DMA (pc=326) 读错
13320B V tile DMA 可能触发新 bank 地址 / L2 路径问题 (Step 83b 修过 sectored bank, 可能还有边界)。
**验证**: pc=323 DMA_WAIT 后立即 probe L1[V_tile], pc=327 DMA_WAIT 后立即 probe L1[attn_weights]。

### H3: VEC_OP opcode=0 (pc=341) writeback 竞争
VEC_OP opcode=0 (可能 ADD/MOVE) 写 slot 2320 的 attention output concat 时竞争。
**验证**: 看 pc=335 MAC 结果 (scratch 0x116 slot) 是否 bit-exact, VEC_OP 前的 MAC 输出若 OK 则 bug 在 VEC_OP。

## FFN-MUL 8 probe 结果

| pc | 阶段 | L1[0] | L1[R12] | scratch | 解读 |
|---|---|---|---|---|---|
| **1008** | pre-MUL chunk 0 | ✅ **True** | ✅ **True** | ❌ | FFN input L1[0]/R12 bit-exact |
| 1011 | VEC_MUL chunk 1 | ✅ | ❌ | ❌ | L1[R12] (MUL 结果位置) 偏离 |
| 1014 | VEC_MUL chunk 2 | ✅ | ❌ | ❌ | |
| 1017 | VEC_MUL chunk 3 | ✅ | ❌ | ❌ | Step 95 观察位置 |
| 1018 | post-MUL | ✅ | ❌ | ❌ | |
| **1021** | copy-back chunk 0 | ❌ | ✅ **True** | ❌ | L1[0] 开始差, R12 目标 OK |
| 1024 | copy-back chunk 1 | ❌ | ✅ | ❌ | |
| 1027 | copy-back chunk 2 | ❌ | ✅ | ❌ | |

**关键推断**: pc=1008 L1[0] 和 L1[R12] 仍 bit-exact 说明 FFN input (post-RMSNorm2 hidden) 在 L1[0] 和 L1[R12] 当前位置还是 OK。但 VEC_MUL 结果 (存回 L1[R12] slot) 从 chunk 1 起就偏离。如果 VEC_MUL 输入 (上游 attention output) 从 RT-FFN-2 起就偏, **VEC_MUL 结果本来就应该偏, 不用额外 bug 解释**。

**RT-FFN-4 (pc=1028 0x3C00×8) 可能是 RT-FFN-2 的下游表现, 不是独立 bug**。RT-FFN-2 若解决, pc=1028 饱和可能自动消失。

## Step 94 narrow_stall 本次表现

- 阈值 narrow_stall_window=400000 (barrier liveness 方向 C)
- 本次 fullsim 4:41h **零误报零漏报**
- FFN K-tile loop (pc=953-969) 最长徘徊 ~180k cycle, 低于阈值
- stuck_window=200000 兜底未触发

Step 94 方向 C 修复再次验证。

## 问题分级更新

- **RT-FFN-2 (P1)**: 首次发散 pc=310..342 之间, V MAC first head 阶段。根因候选 Top 3 (H1 writeback 竞争 / H2 DMA 读错 / H3 VEC_OP 竞争)。需更细粒度 probe (pc=322/326/335/341 分别看 MAC 输入/MAC 输出/VEC_OP 输入) 定位到具体指令。
- **RT-FFN-3 (P2, 可能合并)**: pc=942 scratch 276 vs 30.14 很可能是 RT-FFN-2 下游 (错 hidden 平方累加放大)。RT-FFN-2 解决后优先验证是否自动关闭。
- **RT-FFN-4 (P2, 可能合并)**: pc=1028 0x3C00×8 可能是 RT-FFN-2 累积传递下来的饱和, 非独立 bug。同样等 RT-FFN-2 解决后验证。

## 下一步

1. **缩窄 RT-FFN-2 到具体指令**: 再跑 fullsim (4-5h), 加 pc=322 (V DMA 后) / pc=326 (attn_weights DMA 后) / pc=335 (MAC first iter 后) / pc=341 (VEC_OP 前) 4 个细粒度 probe, 看哪一步先偏。
2. 若是输入 DMA 错 → 查 L2 读路径 (类 Step 83b bank 修复的新边界)。
3. 若是 MAC 结果错 → 查 FP16 MAC 管线 (类 Step 74 VecFp32 seqGrant 漏检, 本次是 FP16 版本)。
4. 若是 VEC_OP 错 → 查 VecAlu opcode=0 路径。

## 文件改动

- `test/cocotb_tests/test_model_rtl.py`: _multi_pc_trace_probe 默认 trace_pcs 追加 15 pc (Step 96 7 + Step 100 8)
- `scripts/dump_python_sim_q_mac.py`: TRACE_PCS dict 追加 15 pc
- `devlog/findings/step96-rt-ffn-2-attn-probe.md`: Step 96 子代理半成品 (设计 complete, 结果由本 Step 补齐)
- `devlog/findings/step100-rt-ffn-6a-ffnmul-probe.md`: 本 findings
- 原始日志: `/tmp/claude-0/step100-fullsim.txt` (86KB, 不入 git)
