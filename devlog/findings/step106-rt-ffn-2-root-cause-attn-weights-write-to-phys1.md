---
name: Step 106 RT-FFN-2 根因锁定 attn_weights 未写入 phys-half 1 L1
description: V MAC 差异根因是 attn_weights 未覆盖 phys-half 1 L1[0..16], 产生 stale data MAC input
type: project
---

# Step 106 / RT-FFN-2 — 根因锁定: attn_weights 未写入 phys-half 1 L1

## 任务

应用 systematic-debugging Phase 1-3. 基于 Step 104 fullsim probe 数据 +
`/tmp/q_mac_ref.npz` Python sim ref, 精确定位 V MAC pllu0 head 0 divergence
的首发散点并形成可验证的单一假设。不修代码, 仅分析。

## Phase 1-2 证据链

### 事实表 (从现有 probe 数据提取, 未跑新 fullsim)

| pc | label | ab (RTL/ref) | L1[0] RTL vs ref |
|----|-------|--------------|------------------|
| 310 | V MAC SWAP_BUFFER | 1 / 1 | **True (match)** |
| 324 | V tile DMA done | 1 / 1 | **True** |
| 328 | attn_weights DMA done | 0 / 0 | **True** |
| 332 | pre MAC_CONFIG | 0 / 0 | **True** |
| 333 | MAC_CONFIG | 0 / 0 | **True** (推断) |
| **334** | **pre MAC_START** | 1 / 1 | **False — 首发散** |
| 340 | post MAC_START | 1 / 1 | False (MAC output 错) |
| 342 | first head barrier | 1 / 1 | False |
| 501 | attn softmax REDUCE | 1 / 1 | False (下游受污染) |

其他 L1 区域在 pc=334/340 全部 **True** (match), 仅 L1[0] False:
- L1[R8=0x2000] (V weight): **match**
- L1[R12] at pc=340 (R12=512): **match**
- L1[scratch 0x1100] (softmax denom scratch): **match**

### Python sim phys-half 1 的 L1[0..16] 演化 (from `/tmp/q_mac_ref.npz`)

- pc=310 (ab=1, phys 1): `[-0.0665, -0.1472, -1.3555, 1.1406, -4.6094, -1.7236, -5.0391, 0.5557]` (pre-attn-weights stale data)
- pc=324 (ab=1, phys 1): 同 pc=310
- pc=334 (ab=1, phys 1): `[0.2776, -0.2484, -0.0739, 0.2258, 0.9204, 0.057, -0.0197, 0.0956]` (attn_weights[head 0, positions 0..7])
- pc=340 (ab=1, phys 1): `[0.0665, -0.2515, -0.3086, -0.4558, 0.0497, -0.0369, 0.749, 0.0411]` (V × attn MAC output)

Python sim 在 pc=310→334 (21 python-sim cycles) 内将 attn_weights 写入 phys-half 1 L1[0..16]
并在 pc=335 MAC_START 时被 MAC 正确消费。

### RTL phys-half 1 的 L1[0..16] 演化 (from Step 105 finding + Step 104 log)

- pc=310: 预期 match (probe 确认 L1[0]=True)
- pc=334: `[-0.0665, -0.1472, -1.3555, 1.1406, -4.6094, -1.7236, -5.0391, 0.5557]` — **精确等于 Python sim pc=310 的 phys-half 1 状态, 即 attn_weights DMA 前的残留数据!**
- pc=340: 同 pc=334 状态 + MAC output 写 16B → 结果 `[0.1816, -0.3494, -0.0323, -0.6768, 0.0753, -0.1575, 0.9312, -0.146]`

对比 Python sim pc=340 MAC output `[0.0665, -0.2515, ...]`:
- 差 = [+0.115, -0.098, +0.276, -0.221, +0.026, -0.121, +0.182, -0.187]
- 这是 **`V[h=0] × 错误 attn_weights` 相对于 `V[h=0] × 正确 attn_weights` 的差**

### FSM/编译器/address 确认 (排除 MAC 本身 bug)

- `PlluUnit.scala:594-660` MAC FSM 每个 K-tile 正确读 `inputAddr+kIdx<<4` 激活, `weightAddr+kIdx<<7+rowIdx<<4` 权重, 8 output lanes 累加到 `macFp16AccumRegs`, writeback 128-bit 到 `macWriteAddrReg = macInputAddrReg`
- `Sequencer.scala:715-718` MAC_START R[src1]×16 → weightAddr, R[src2]×16 → inputAddr, imm → kCount
- `MacInterface` (SeqInterfaces.scala L6-18) 无 writeAddr 字段, 写回地址 = inputAddr 是**by design**
- Python sim `sim/pllu.py:99-123` 与 RTL 同语义 (读 k_count×16B act, 写 16B 到 input_addr)
- Step 103 单 PLLU 单 MAC_START FP16 MAC + 并发 DMA 已 bit-exact
- pc=332/333/334 macModeReg=2, macAccumReg=0, macOutputModeReg=1, kCount=64 — 编译器 `op_lowering.py:866-917` 正确生成

## Phase 3 单一假设 (H6)

**RTL 的 attn_weights 未写入 phys-half 1 L1[0..16]**, 导致 V MAC 在 pc=335 读到 pre-attn-weights 的 stale 数据作为 "activation block[k=0]", 产生错误 output。

### 候选子原因 (按概率排序)

1. **H6a 编译器 attn_weights 目标地址错位**: softmax 最终 VEC_OP (score × rsqrt_denom)
   在 RTL 和 Python sim 写到不同的 L1 offset。检查 frontend `LowerAttentionPass` 或
   `op_lowering.py` 中 softmax 到 L1 写回的 dst addr 计算 (特别是 phys half 选择 /
   activeBuf 对齐)。
2. **H6b softmax score 值计算 RTL/Python sim 不一致**: 归约路径 (REDUCE_MAX / REDUCE_SUM
   across 64 PLLUs via L2) 某一步 FP16/FP32 截断语义不同, 产生不同的 scores 或 denom
   → 不同 attn_weights 值。注意 pc=332 scratch 仍 bit-exact, 所以 global sum 本身对,
   但 `exp(score - max) / sum(exp(score - max))` 的执行步骤可能不同。
3. **H6c RTL 的 attn_weights VEC_OP 写回时机与 SWAP_BUFFER 时序竞争**: VEC_OP 写
   attn_weights 应到 phys-half 1 (via port B + ~activeBuf XOR), 但 SWAP_BUFFER 在
   pc=334 前发生。若 VEC_OP 写回 grant 拖到 SWAP 后, 写到了错半区或被 activeBuf 翻转
   掩蔽。

## Phase 4 (暂未执行) — 最小验证实验

**目标**: 单一 5h fullsim 跑完即可区分 H6a / H6b / H6c, 不需要再多 iteration。

### 探针增量 (应 diff 到 `test/cocotb_tests/test_model_rtl.py::_multi_pc_trace_probe` + `scripts/dump_python_sim_q_mac.py`)

新增 `_read_l1_phys` 对 **phys-half 1** (byte 0x8000+offset) 的直接读取, 在以下 pc 捕获
phys-half 1 L1[0..128] (128B = 64 × FP16, 可覆盖一头全部 attn_weights):

| pc | 反汇编 | 捕获 phys-half 1 L1[0..128] | 检查目标 |
|---|---|---|---|
| **280** | softmax 计算 pre-exp (V_MAX 结束) | 初始 attn_weights 槽位 baseline | 确认 pre-softmax-write 状态 RTL/ref 一致 |
| **310** | V MAC SWAP 入口 | 已知 RTL/ref L1[0]=True, 验证 phys-half 1 是否也一致 | 锁定 pre-DMA/VEC_OP attn_weights 区 |
| **326** 后 1 拍 | `DMA_REQ R12, R9, 11328` 后 | 若此 DMA 是 attn_weights broadcast → 应写 phys-half 1 L1[0..128] | 区分 H6c DMA 时序 |
| **330** | attn_weights VEC_OP 完成 (若有) | softmax × rsqrt 的结果写回 | 区分 H6a 地址 vs H6b 值 |
| **334** | pre MAC_START | phys-half 1 L1[0..128] = MAC 实际读到的完整 attn_weights | 核心: RTL 对不对? |
| **335** 后 MAC 执行期间 | 每 N 拍采样 macFp16KIdxReg / macFp16ActBlockReg | 观察 MAC 实际读到哪些 K-tile 数据 | 最后一道防线 (若上面全 OK 但 output 仍差) |

### 判定分支

- pc=334 phys-half 1 L1[0..128] RTL = Python sim ref → H6 **FALSE**, 转向 H8 (MAC FSM 或读地址生成时序问题, 单元级再复现)
- pc=334 phys-half 1 L1[0..128] RTL ≠ ref 但 pc=330 RTL = ref → 写 attn_weights 的 op 和 pc=334 之间被破坏 (H6c)
- pc=330 RTL ≠ ref 但 pc=326 后 RTL = ref → VEC_OP (softmax 最后一步) 计算错 (H6b)
- pc=326 后 RTL ≠ ref 但 pc=310 RTL = ref → DMA / 上游 score 计算错

### Step 107 代码改动点位

- `test/cocotb_tests/test_model_rtl.py:420` — `trace_pcs` 追加 280, 326, 330 (若不存在)
- `test/cocotb_tests/test_model_rtl.py:464-475` — 新增 `_read_l1_phys_half(half, byte_off, nbytes)`
  辅助函数, 不走 activeBuf XOR; 在 280/310/326/330/334 时捕获 `phys_half1_l1_0_128`
- `scripts/dump_python_sim_q_mac.py:120-195` — Python sim 对应同样 phys-half 1 捕获
  (sim `l1.data` 直接 index 物理 offset, 不做 activeBuf XOR)

### 单元级备用 (若 fullsim 证明 H6 FALSE)

新增 `test/cocotb_tests/test_pllu_unit.py::test_v_mac_k64_fp16_with_broadcast_attn` —
硬编码从 `/tmp/q_mac_ref.npz` 提取的 head 0 attn_weights + V[head 0] + 预期 output,
单 PLLU 单 MAC_START 对比 RTL vs Python sim bit-exact. Step 103 已证明 FP16+DMA 并发
bit-exact, 这里只加**多 K-tile** (K=64) 覆盖。

## 排除清单

已排除的假设 (不再追查):
- **H1** MAC writeback 竞争 (Step 103 RTL 级单元 bit-exact)
- **H1'** 累加器残留 (Step 105 `macFp16AccumRegs` IDLE 残留是 MAC FSM 设计预期)
- **H2** port B scatter DMA 污染 MAC activeBuf 半区 (Step 104 architecture 推导, `activeBuf XOR ~activeBuf` 天然隔离)
- **H3** FP16 RNE bug (Step 82-87 已修)
- **H4** MAC writeAddr = inputAddr 覆盖 activation (Step 106 验证 Python sim 同语义)
- **H5** `macFp16ActBlockReg` 跨 MAC_START 残留 (FSM 在 ACT_RESP 每 K-tile 强制 latch 新值)

## 约束

- 本 Step 仅**只读分析 + 形成假设**, 未改 RTL / 编译器 / probe / 测试
- 未 commit, 未 push
- Step 107 probe 增量 + 5h fullsim 是验证 H6 的最小路径

## 时间花费

70 分钟: 读 Step 104/105 finding + 证据地图定位 12 处 RTL/编译器/sim/test 代码 →
读 PlluUnit.scala MAC FSM (主状态机 + 地址计算 + writeback) → 读 Sequencer MacInterface
→ 读 sim/mac.py + sim/pllu.py MAC 执行语义 → 读 probe 代码 + TRACE_PCS → 加载
/tmp/q_mac_ref.npz 提取 pc=310/324/328/332/333/334/340/341/342 的 L1[0]/L1[R8]/L1[R12]
逐 pc 分析 → 发现 RTL pc=334 L1[0] 精确等于 Python sim pc=310 的 phys-half 1 状态 →
推导 H6 + 3 子假设 → 设计 Step 107 最小探针实验 + 判定分支。
