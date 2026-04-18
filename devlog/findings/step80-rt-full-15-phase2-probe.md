# Step 80: RT-FULL-15 Phase 2 — 定位 RMSNorm global SUM(x²) 归约丢失

## 目标

Phase 1 (Step 79) 将 fullSim layer 0 hidden state max_diff=5.34 的首次发散点定位到 pc=225，发现 RTL/ref = 1.0261 ≈ sqrt(20/19)，即 var_RTL ≈ 0.95 × var_ref。候选:

- (a) RMSNorm global reduce L2 聚合 slot 抢占
- (b) prescale 分支决策依赖的 global max 精度
- (c) FP16 exp 归一化位运算

Phase 2 在 pc=130/144/150/182 加探针 + scratch 区 (slot 0x110 = byte 0x1100) 256B dump，用 pythia-70m layer 0 pllu0 单 token 推理区分候选。

## 探针 + PC 语义

| pc | 指令 | 语义 |
|---|---|---|
| 130 | `LOAD_IMM16 R12, 21; STORE_L1 R12, R0, 2232` | prescale dispatch 公共尾部 (global MAX reduce 已完成) |
| 144 | `STORE_L1 R11, R0, 2176` | global SUM(x²)×sum_prescale 即将写入 slot 0x110 lane 0；R11 持有值 |
| 150 | `LOAD_IMM R12, 1792; SET_LUT R12, 256` | rsqrt LUT 加载，scratch[0] 已为 R11 + eps (rsqrt 输入) |
| 182 | `STORE_L1 R10, R0, 2176` | normalized rsqrt 输出即将写回；R11 保留 rsqrt temp |
| 225 | `DMA_REQ R7, R4, 1` | gamma load 前，scratch[0] 已为最终 rsqrt×const_post_lut scalar |

## 实验结果

### R11 序列 (RTL vs ref)

| pc | RTL R11 | ref R11 | 判定 |
|---|---|---|---|
| 130 | 1 | 1 | MATCH (prescale 选 bucket div=1，说明 global max 一致) |
| 144 | **1441** (fp16 0x5A1 ≈ 8.59e-5) | **1517** (fp16 0x5ED ≈ 9.04e-5) | **DIFF**，ratio=0.9499 |
| 150 | 1441 | 1517 | DIFF (传播) |
| 182 | **15798** (rsqrt 输出 fp16) | **15874** | DIFF，ratio=0.9952 → 对应 1/sqrt(0.95)=1.0260 |
| 225 | 15798 | 15874 | DIFF (传播) |

### scratch[slot 0x110 lane 0] (global sum / rsqrt 标量)

| pc | RTL scratch[0] | ref scratch[0] | 判定 |
|---|---|---|---|
| 130 | 0.2522 (global max(abs(x))) | 0.2522 | MATCH |
| 144 | 0 (尚未写入) | 0 | MATCH |
| 150 | 8.6e-5 (rsqrt 输入) | 9.17e-5 | DIFF |
| 182 | 8.7e-5 (仍是 rsqrt 输入) | 9.17e-5 | DIFF |
| 225 | **37.875** (final rsqrt×const scalar) | **36.906** | DIFF，ratio=**1.0263** ≈ sqrt(20/19) |

## 根因定位

**RMSNorm global SUM(x²) L2 归约丢失 ~5% 贡献**。

### 证据链

1. **global MAX 路径完全正常** — pc=130 所有寄存器/scratch 完全一致。
2. **global SUM 路径首次发散** — pc=144 R11 从 1517 (ref) 变为 1441 (RTL)，ratio=0.9499。
3. **下游完全是 SUM 缺失的传播** — rsqrt 输出 ratio 0.9952 = 1/√0.95 与 Step 79 的 1.0261 吻合；final scalar ratio 1.0263 与 Step 79 完全一致。
4. **候选 (b) 排除** — global MAX OK 意味着 prescale 分支选到正确 bucket。
5. **候选 (c) 排除** — pc=150 scratch[0] 已是错的 (8.6e-5 vs 9.17e-5)，而 FP16 exp 归一化位运算 (pc=152-181) 在 pc=150 **之后** 才执行。rsqrt 的 bit 位运算只是把错误的 rsqrt 输入放大为错误的 rsqrt 输出，算法本身无 bug。
6. **候选 (a) 命中** — 只剩 SUM 特有路径可能出错。

### SUM vs MAX 关键差异 (都走同一个 `_emit_global_scalar_reduce` 但精度模式不同)

| 阶段 | MAX 路径 | SUM 路径 |
|---|---|---|
| Local reduce (pc=142) | `ReduceOp imm=0x9` (op=max, len=8, fp32_accum=0, **FP16 tree**) | `ReduceOp imm=0x88` (op=sum, len=8, fp32_accum=1, **FP32 tree + fp32→fp16 截断**) |
| L2_STORE_V (全局) | 相同路径 | 相同路径 |
| BARRIER | 相同 | 相同 |
| L2_LOAD_V + lane0 extract | `ReduceOp imm=0x9` (len=1 MAX) | `ReduceOp imm=0x88` (len=1 SUM, **FP32 accum 单元素**) |
| packed tree reduce | `ReduceOp imm=0x?9` (MAX) | `ReduceOp imm=0x?8` (SUM, **FP32 accum**) |

**SUM 与 MAX 的唯一区别是 `fp32_accum` 位**。Step 77 为 REDUCE 加了 FP32 路径，但只在 `inputFp32`/`outputFp32ToL1` 两条路径上加了 WRITE_BACK 等逻辑；**`fp32_accum=1` + outputFp32ToL1=0 (结果直接写 regfile)** 这条路径的 FP32 tree 精度本身在 cocotb 单元测试中已覆盖 (`test_reduce_sum_fp16_in_fp32_out` bit-exact)。

### 剩余候选（Phase 3 需区分）

1. **Local reduce fp32_accum 在 DMA/barrier 并发下丢一些 x² 输入** — 64 PLLU 中 3-4 个的局部 sum 不准确（~5% 恰好对应 3/64）。需要在 pc=142 之后 / pc=143 (CALL) 之前加 probe 读 R11，比较每个 PLLU 局部 sum。
2. **L2_STORE_V / L2_LOAD_V 某些 pllu_id 槽位写入丢失** — 读回时那些槽位为 0 或 stale。需要在 BARRIER 后 dump L2[input_base..+64*16]，看 64 个 lane_0 是否与 ref 一致。
3. **packed scalar 树归约 fp32 add 溢出/截断** — 概率低，因为 pythia-70m hidden=512 局部 sum 已归一化到 ~1e-4，64 个相加仍在 FP32 范围内。

## 修改文件

- `scripts/dump_python_sim_q_mac.py`: TRACE_PCS 新增 100/130/144/150/182；dump `l1_scratch` (256B)；regs 保存时 mask 到 uint16。
- `test/cocotb_tests/test_model_rtl.py`: `_multi_pc_trace_probe` 默认 trace_pcs 新增同样 PC；dump `l1_scratch`；比较输出 slot/lane 粒度差异。

## 问题分级

- **P1 RT-FULL-15**（继承）：根因 narrowed 到 global SUM(x²) L2 归约路径（fp32_accum 或 L2 读写）。
- P3 观察：pc=247 R10 RTL=22194 vs ref=22151 pre-q mismatch，属于 sum 错误下游 SCALE×residual 的传播，非独立 bug。

## 下一步 (Phase 3)

1. **新增 pc=143 (pre-CALL) 探针**：读 R11 = local sum(x²)×sum_prescale。比较 64 PLLU 各自局部和。
2. **L2 dump**：在 BARRIER imm=0x1E10 释放后 dump L2[input_base..+64*16]，确认哪些 pllu_id 槽位被丢写。若有 0/stale 值 → L2_STORE_V bug；若全匹配 → local reduce fp32_accum bug。
3. 根据定位决定修复方向：
   - 如 local reduce 丢：排查 ReduceUnit fp32_accum 路径在 DMA 并发下的 seqGrant 语义（类比 step 74 VecFp32）。
   - 如 L2 丢写：排查 PlluL2Bridge 的 STORE_V 仲裁/时序，看 slot 抢占是否 silently drop。
