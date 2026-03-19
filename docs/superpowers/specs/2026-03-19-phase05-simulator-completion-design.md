# Phase 0.5 仿真器完善设计

> 补齐 Python 仿真器作为 RTL 黄金参考的缺失功能和测试，采用分层推进策略与 Phase 1 RTL 开发交织执行。

---

## 1. 背景与动机

Phase 0 仿真器（18 模块，~1940 行，248 个测试全部通过）已覆盖 PLLU-T1 的核心计算和互联功能。但经过对照硬件规格（812 行）的系统性审计，发现以下差距会影响 Phase 1 RTL 开发的验证质量：

- ISA 指令 DMA_REQ_2D 未实现（RTL 会实现但无黄金参考）
- 错误条件未建模（RTL 的 error_status 寄存器无法对标）
- 关键工作流缺少测试（32 层循环、RoPE、GQA）
- 辅助基础设施缺失（Debug Unit 仿真、周期计数、微程序加载器）

## 2. 执行策略：分层推进

```
Phase 0.5a (立即): 必须做 — 阻塞 RTL 质量的 6 项
Phase 0.5b (Phase 1 月3 前): 计算单元配套 — FP16 舍入 + Softmax 精度链
Phase 0.5c (Phase 1 月4 前): 控制单元配套 — Debug Unit + 周期计数
Phase 0.5d (Phase 1 月5 前): 存储系统配套 — 微程序加载器
Phase 0.5e (Phase 1 月6 前): 集成配套 — MoE 端到端
```

每个子阶段在对应 RTL 模块开发**之前**完成，确保 cocotb 有黄金参考可用。

## 3. Phase 0.5a — 必须做（立即执行）

### 3.1 实现 DMA_REQ_2D

**现状：** `pllu.py:75` 回调为 `lambda: None`。`sequencer.py:242-246` 已有回调调用框架：`cb(R[dst], R[src1]*16, R[src2]*16, imm)`。

**硬件规格定义（hardware_spec.md 第 137 行）：**
```
DMA_REQ_2D (opcode 0x19):
  硬件规格原文: "2D DMA: 行数=imm[6:0], 行宽和步长从R[dst]读取"

  字段解析:
    R[dst]     — 行宽和步长的组合编码: dst[15:8]=stride(×16B), dst[7:0]=行宽(×16B)
    R[src1]×16 — 源地址 (DRAM/L2 侧)
    R[src2]×16 — 目标地址 (L1 侧)
    imm[6:0]   = 行数 (1-127)
    imm[9:7]   = 保留（须为 0）
    imm[11:10] = 基地址选择 (00=WEIGHT, 01=KV, 10=ACT, 11=L2)
    imm[13:12] = 方向 (00=DRAM→L1, 01=L1→DRAM, 10=L2→L1, 11=L1→L2)
```

**注意：** 硬件规格对 R[dst] 的编码方式描述简略（"行宽和步长从R[dst]读取"），上述字段拆分（高8位=stride，低8位=行宽）是基于 16-bit 寄存器的合理编码方案。实现时需同步更新 hardware_spec.md 明确此编码。

**实现：** 在 `dma.py` 中添加 `transfer_2d()` 方法，解析 R[dst] 得到 stride 和行宽，逐行发起 1D DMA。在 `pllu.py` 中绑定回调。

**测试：** 4 个用例 — 基本 2D 传输、非对齐 stride、方向（DRAM→L1 和 L1→DRAM）、L2↔L1 方向。

### 3.2 错误条件建模

**现状：** 仅 `barrier.error_barrier_timeout` 和 `message_unit.error_route_fail` 存在。

**需要添加：**

| 错误位 | 触发条件 | 实现位置 | 本次实现 |
|--------|---------|---------|---------|
| `error_status[0]` dma_bounds | DMA 传输地址超出 L1(64KB) 或 L2(8MB) | `dma.py` + `l1_sram.py` | 新增 |
| `error_status[1]` illegal_inst | Sequencer 遇到保留 opcode (0x06-0x07, 0x15-0x17 等) | `isa.py` + `sequencer.py` | 新增 |
| `error_status[2]` route_fail | 已有 | `message.py` | 集成到统一寄存器 |
| `error_status[3]` barrier_timeout | 已有 | `barrier.py` | 集成到统一寄存器 |
| `error_status[4]` l2_ecc_double | L2 SRAM ECC 双位错误 | N/A | 不建模（功能仿真无 ECC 行为），位预留置 0 |

**实现要点：**
- 在 `pllu.py` 中统一 `error_status` 为 8-bit 寄存器，各模块检测到错误时置位
- `isa.py`: `decode()` 函数遇到保留 opcode 时返回特殊 `Instruction`（opcode 为新增 `RESERVED` 枚举值），而不是抛出 `ValueError`
- `sequencer.py`: `_execute()` 遇到 `RESERVED` opcode 时置 error_status[1] 并 HALT
- `l1_sram.py`: 添加地址越界检测辅助方法，供 DMA 调用
- `dma.py`: 传输前检查地址范围，越界时置 error_status[0] 并中止传输

**测试：** 5 个用例 — 非法指令、DMA 越界 L1、DMA 越界 L2、路由失败、barrier 超时，各验证 error_status 对应位正确置位。

### 3.3 32 层循环 + 参数表测试

**现状：** test_transformer.py 只测单层。

**测试设计：**
```python
def test_multi_layer_loop():
    """验证 LOOP_START/END 复用微程序 + L1 参数表自动轮转"""
    # 1. 在 L1 参数表区 (0x7E00-0x7FFF) 预填 N 层参数
    #    每层 8B: weight_offset(2B) + kv_offset(2B) + act_offset(2B) + pad(2B)
    # 2. 微程序: LOOP_START N → LOAD_L1 参数 → MAC → LOOP_END
    # 3. 验证每层读取了正确的参数偏移
    # 4. 验证循环计数器 R13 正确递减
```

小规模验证：4 层 × 4 PLLU（不需要完整 32×64），重点是参数表寻址和循环机制。

### 3.4 RoPE 工作流测试

**现状：** 完全无测试。

**测试设计：**
```python
def test_rope_workflow():
    """验证 RoPE: R2→L2偏移→DMA cos/sin→VEC旋转"""
    # 1. 在 L2 RoPE 区 (0x700000) 预填 cos/sin 表 (numpy 预计算)
    # 2. 设 R2 = position (如 42)
    # 3. 微程序:
    #    计算偏移 → DMA_REQ(L2→L1, cos_128B) → DMA_REQ(L2→L1, sin_128B)
    #    # RoPE 旋转需要 GATHER 分离偶数/奇数位置:
    #    # Q_even = Q[0,2,4,6], Q_odd = Q[1,3,5,7]
    #    VEC_OP(GATHER, Q_even, Q, even_idx)   # 取偶数位
    #    VEC_OP(GATHER, Q_odd, Q, odd_idx)     # 取奇数位
    #    VEC_OP(MUL, t1, Q_even, cos)          # Q_even * cos
    #    VEC_OP(MUL, t2, Q_odd, sin)           # Q_odd * sin
    #    VEC_OP(SUB, Q'_even, t1, t2)          # Q'[2i] = Q[2i]*cos - Q[2i+1]*sin
    #    VEC_OP(MUL, t3, Q_even, sin)          # Q_even * sin
    #    VEC_OP(MUL, t4, Q_odd, cos)           # Q_odd * cos
    #    VEC_OP(ADD, Q'_odd, t3, t4)           # Q'[2i+1] = Q[2i]*sin + Q[2i+1]*cos
    #    VEC_OP(SCATTER, Q', Q'_even, even_idx) # 重组
    #    VEC_OP(SCATTER, Q', Q'_odd, odd_idx)
    # 4. 对比 numpy 参考:
    #    Q'[2i]   = Q[2i]*cos[i]   - Q[2i+1]*sin[i]
    #    Q'[2i+1] = Q[2i]*sin[i]   + Q[2i+1]*cos[i]
```

### 3.5 GQA 条件 KV 写入测试

**现状：** 无测试。

**测试设计：**
```python
def test_gqa_conditional_kv_write():
    """验证 pllu_id%4==0 写 KV Cache, 其他跳过"""
    # 1. 4 个 PLLU (id=0,1,2,3), R1 = pllu_id
    # 2. 微程序 (注意 AND_R src2 是寄存器不是立即数):
    #    LOAD_IMM R3, 3              # 掩码值
    #    AND_R    R4, R1, R3         # R4 = pllu_id & 3
    #    CMP_R    R5, R4, R0, EQ    # R5 = (R4 == 0) ? 1 : 0
    #    BRANCH_IF R5, +2           # 如果 R5!=0 (即 pllu_id%4==0), 跳到 DMA
    #    BRANCH   skip              # 否则跳过 DMA
    #    DMA_REQ(L1→DRAM, KV)       # 仅 pllu_id%4==0 执行
    #    skip: HALT
    # 3. 验证只有 PLLU 0 执行了 DMA 写
    # 4. PLLU 1,2,3 的 DRAM KV 区未被写入
```

### 3.6 test_e2e.py 多层推理

**现状：** 空 TODO 文件。

**测试设计：** 整合 3.3-3.5，构建一个小规模但完整的推理路径：
```python
def test_e2e_decode_4layer():
    """4层 decode: QKV→RoPE→GQA KV写→Attention→LayerNorm→FFN→残差"""
    # 4 层 × 8 PLLU (缩小配置)
    # 输入: 随机 hidden state
    # 验证: 输出 vs numpy 逐层参考, 余弦相似度 > 0.99
```

## 4. Phase 0.5b — 计算单元配套（Phase 1 月3 前）

在 RTL 开发 MacArray/VecAlu/LutUnit/ReduceUnit 之前完成。

### 4.1 FP16 舍入边界测试

为 MAC dequant 和 VEC 运算添加 IEEE 754 round-to-nearest-even 边界用例：
- 0.5 ULP 临界值（如 1.0 + 2^-11 的舍入方向）
- INT4 极端值 -8 的 W4A4 乘法
- dequant: INT32 × FP16 scale 的大数值溢出行为

约 6 个测试用例，分散在 test_mac.py 和 test_vec.py。

### 4.2 Online Softmax 精度链测试

验证五步级联的数值误差不累积到不可接受水平：
```
Reduce(MAX) → LUT(EXP) → Reduce(SUM) → LUT(Reciprocal) → VEC(MUL)
```
- 输入: 8 个 FP16 logits（含极端值如 ±65504）
- 对比: numpy float64 参考 softmax
- 标准: 最大绝对误差 < 0.01（FP16 softmax 已知精度限制）

1 个测试文件 test_softmax.py 或追加到 test_attention.py。

## 5. Phase 0.5c — 控制单元配套（Phase 1 月4 前）

在 RTL 开发 Sequencer/FeedbackMux/MsgInterface 之前完成。

### 5.1 Debug Unit 基础仿真

新建 `sim/debug.py`：

```python
class DebugUnit:
    """最小 Debug 仿真 — 性能计数器 + 错误状态"""
    ctr_cycles: int        # 总周期
    ctr_mac: int           # MAC 活跃周期
    ctr_stall_dma: int     # 等 DMA 周期
    ctr_stall_msg: int     # 等消息周期
    ctr_stall_barrier: int # 等 Barrier 周期
    alive_counter: int     # 每条指令 +1
    error_status: int      # 8-bit 错误位（复用 3.2 的实现）
```

集成到 `pllu.py`，Sequencer 每步调用 `debug.tick()`。不仿真单步/断点（FPGA 调试功能，仿真器不需要）。

**DMA stall 建模策略：** 当前仿真器中 DMA 是同步完成的（`dma_wait` 回调立即返回）。Debug Unit 的 `ctr_stall_dma` 采用"概念性计数"策略：每次 DMA_WAIT 调用时，根据传输长度估算等待周期数（length_bytes / 16 周期），计入 `ctr_stall_dma`。这提供与 RTL 性能计数器可比较的近似值，无需引入异步 DMA 完成机制。

约 6 个测试用例：计数器递增正确、stall 期间对应计数器增加、DMA stall 估算合理、错误位置位后可读。

### 5.2 暴露周期计数接口

在 `Pllu` 和 `Tile` 类上暴露：
```python
pllu.get_cycle_count() → int
pllu.get_stall_breakdown() → dict  # {"dma": N, "msg": N, "barrier": N}
```

cocotb 可用此对比 RTL 的性能计数器输出。

## 6. Phase 0.5d — 存储系统配套（Phase 1 月5 前）

### 6.1 微程序加载器

实现 .pllu 文件格式（dev_guide.md §8）的读取器：

```python
# sim/loader.py
class PlluModelLoader:
    def load(path: str) -> PlluModel
    # PlluModel 包含: header, microprograms[], rope_tables, weights[]
```

cocotb 和 pytest 共用同一个加载器，确保仿真器和 RTL 执行完全相同的微程序。

**测试夹具生成：** 新增 `sim/test/fixtures/gen_test_pllu.py` 脚本，生成最小 .pllu 测试文件（2 层、4 头、dim=16 的极简模型），包含 Header + 微程序 + RoPE 表 + 权重。测试时加载此文件验证解析正确性。

## 7. Phase 0.5e — 集成配套（Phase 1 月6 前）

### 7.1 MoE 端到端工作流测试

```python
def test_moe_dispatch_combine():
    """Router PLLU → PQ top-2 → L2 dispatch → Expert FFN → L2 combine"""
    # 8 PLLU: PLLU 0 做 router, PLLU 1-6 做 6 个专家, PLLU 7 做 combine
    # 验证点:
    #   1. PQ top-2 选择正确（现有 PQ 测试覆盖 top-8，此处显式验证 top-2 + 加权组合）
    #   2. hidden_state 通过 L2 正确 dispatch 到选中的 2 个专家
    #   3. 专家 FFN 输出正确
    #   4. combine: 加权求和 = gate_score[0]*expert_0_out + gate_score[1]*expert_1_out
    #   5. 未选中的专家未执行（通过周期计数或 DMA 日志验证）
```

## 8. 验收标准

### Phase 0.5a 完成标准
- [ ] DMA_REQ_2D: 4 个测试通过（基本 2D、非对齐 stride、DRAM↔L1、L2↔L1）
- [ ] 错误条件: 5 个测试通过（illegal_inst + dma_bounds_L1 + dma_bounds_L2 + route_fail + barrier_timeout）
- [ ] 32 层循环: 参数表轮转测试通过（4 层 × 4 PLLU）
- [ ] RoPE: R2 → L2 → VEC 旋转测试通过
- [ ] GQA: 条件 KV 写入测试通过
- [ ] E2E: 4 层 decode 端到端测试通过，余弦相似度 > 0.99
- [ ] 所有现有 248 个测试不受影响（回归通过，含 scipy 依赖修复后的 3 个 GELU 测试）

### Phase 0.5b-e 完成标准
- [ ] 0.5b: FP16 舍入 6 个 + Softmax 精度链测试通过
- [ ] 0.5c: Debug Unit 6 个测试通过 + 周期计数接口可用
- [ ] 0.5d: .pllu 加载器可读取测试模型文件
- [ ] 0.5e: MoE 端到端测试通过

### 总计新增测试估算
- Phase 0.5a: ~20 个测试（DMA_REQ_2D 4 + 错误条件 5 + 32层循环 2 + RoPE 2 + GQA 2 + E2E 3 + 回归验证 2）
- Phase 0.5b: ~8 个测试（FP16 舍入 6 + Softmax 精度链 2）
- Phase 0.5c: ~7 个测试（Debug Unit 6 + 周期计数接口 1）
- Phase 0.5d: ~4 个测试（加载器 2 + 夹具生成验证 2）
- Phase 0.5e: ~4 个测试（MoE dispatch 1 + combine 1 + PQ top-2 专项 1 + 完整流程 1）
- **合计: ~43 个新测试，累计 ~291 个**

## 9. 文件变更清单

### 新建文件
- `sim/debug.py` — Debug Unit 仿真（Phase 0.5c）
- `sim/loader.py` — .pllu 微程序加载器（Phase 0.5d）
- `sim/test/test_e2e.py` — 多层端到端测试（Phase 0.5a，替换空文件）
- `sim/test/test_softmax.py` — Online Softmax 精度链（Phase 0.5b，可选独立文件或追加到 test_attention.py）
- `sim/test/fixtures/gen_test_pllu.py` — 测试用 .pllu 文件生成脚本（Phase 0.5d）

### 修改文件
- `sim/isa.py` — `decode()` 支持保留 opcode 返回 RESERVED 指令（而非抛出 ValueError）
- `sim/dma.py` — 添加 `transfer_2d()` 方法 + 地址越界检测
- `sim/l1_sram.py` — 添加地址越界检测辅助方法
- `sim/sequencer.py` — RESERVED opcode 处理 + illegal_inst 错误置位
- `sim/pllu.py` — 统一 error_status 寄存器 + DMA_REQ_2D 回调绑定 + Debug Unit 集成
- `sim/test/test_dma.py` — 追加 DMA_REQ_2D 和 dma_bounds 测试
- `sim/test/test_sequencer.py` — 追加非法指令测试
- `sim/test/test_mac.py` — 追加 FP16 舍入边界测试
- `sim/test/test_vec.py` — 追加 FP16 舍入边界测试
- `sim/test/test_attention.py` — 追加 RoPE 和 GQA 测试
- `sim/test/test_transformer.py` — 追加多层循环测试
- `sim/test/test_reduce.py` — 追加 MoE 场景 PQ top-2 测试
- `docs/dev_guide.md` — §6 已更新验证策略（已完成）
- `PROGRESS.md` — 状态更新（已完成）
