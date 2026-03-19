# Phase 0.5 仿真器完善设计

> 补齐 Python 仿真器作为 RTL 黄金参考的缺失功能和测试，采用分层推进策略与 Phase 1 RTL 开发交织执行。

---

## 1. 背景与动机

Phase 0 仿真器（18 模块，~1940 行，248 个测试）已覆盖 PLLU-T1 的核心计算和互联功能。但经过对照硬件规格（812 行）的系统性审计，发现以下差距会影响 Phase 1 RTL 开发的验证质量：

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

**现状：** `pllu.py:75` 回调为 `lambda: None`。

**硬件规格定义：**
```
DMA_REQ_2D (opcode 0x19):
  dst_val = R[dst]        — 目标 L1 基地址
  src1    = R[src1]       — 源 L1/DRAM 地址
  src2    = R[src2]       — 行间步长 (stride)
  imm[6:0] = 行数
  imm[9:7] = 每行长度 (×16B)
  imm[11:10] = 基地址选择
  imm[13:12] = 方向
```

**实现：** 在 `dma.py` 中添加 `transfer_2d()` 方法，逐行发起 1D DMA，每行地址递增 stride。在 `pllu.py` 中绑定回调。

**测试：** 3 个用例 — 基本 2D 传输、stride 对齐、方向（DRAM→L1 和 L1→DRAM）。

### 3.2 错误条件建模

**现状：** 仅 `barrier.error_barrier_timeout` 和 `message_unit.error_route_fail` 存在。

**需要添加：**

| 错误位 | 触发条件 | 实现位置 |
|--------|---------|---------|
| `error_status[0]` dma_bounds | DMA 传输地址超出 L1(64KB) 或 L2(8MB) | `dma.py` |
| `error_status[1]` illegal_inst | Sequencer 遇到保留 opcode (0x06-0x07, 0x15-0x17 等) | `sequencer.py` |
| `error_status[2]` route_fail | 已有 | `message.py` |
| `error_status[3]` barrier_timeout | 已有 | `barrier.py` |

**实现：** 在 `pllu.py` 中统一 `error_status` 为 8-bit 寄存器，各模块检测到错误时置位。Sequencer 遇到保留 opcode 时置 bit[1] 并 HALT。

**测试：** 4 个用例 — 非法指令、DMA 越界、路由失败、barrier 超时，各验证 error_status 正确置位。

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
    # 1. 在 L2 RoPE 区 (0x700000) 预填 cos/sin 表
    # 2. 设 R2 = position (如 42)
    # 3. 微程序: 计算偏移 → DMA_REQ(L2→L1, cos) → DMA_REQ(L2→L1, sin)
    #    → VEC_OP(MUL Q,cos) → VEC_OP(MUL K,sin) → VEC_OP(SUB Q',K')
    # 4. 对比 numpy: Q' = Q*cos - Q_rot*sin
```

### 3.5 GQA 条件 KV 写入测试

**现状：** 无测试。

**测试设计：**
```python
def test_gqa_conditional_kv_write():
    """验证 pllu_id%4==0 写 KV Cache, 其他跳过"""
    # 1. 4 个 PLLU (id=0,1,2,3)
    # 2. 微程序: AND_R R3,R1,3 → CMP_R R4,R3,R0 (EQ) → BRANCH_IF skip
    #    → DMA_REQ(L1→DRAM, KV) → skip: ...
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

约 5 个测试用例：计数器递增正确、stall 期间对应计数器增加、错误位置位后可读。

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

## 7. Phase 0.5e — 集成配套（Phase 1 月6 前）

### 7.1 MoE 端到端工作流测试

```python
def test_moe_dispatch_combine():
    """Router PLLU → PQ top-2 → L2 dispatch → Expert FFN → L2 combine"""
    # 8 PLLU: PLLU 0 做 router, PLLU 1-6 做 6 个专家, PLLU 7 做 combine
    # 验证: top-2 选择正确, 专家输出加权求和正确
```

## 8. 验收标准

### Phase 0.5a 完成标准
- [ ] DMA_REQ_2D: 3 个测试通过
- [ ] 错误条件: 4 个测试通过（illegal_inst + dma_bounds + route_fail + barrier_timeout）
- [ ] 32 层循环: 参数表轮转测试通过（4 层 × 4 PLLU）
- [ ] RoPE: R2 → L2 → VEC 旋转测试通过
- [ ] GQA: 条件 KV 写入测试通过
- [ ] E2E: 4 层 decode 端到端测试通过，余弦相似度 > 0.99
- [ ] 所有现有 248 个测试不受影响（回归通过）

### Phase 0.5b-e 完成标准
- [ ] 0.5b: FP16 舍入 6 个 + Softmax 精度链测试通过
- [ ] 0.5c: Debug Unit 5 个测试通过 + 周期计数接口可用
- [ ] 0.5d: .pllu 加载器可读取测试模型文件
- [ ] 0.5e: MoE 端到端测试通过

### 总计新增测试估算
- Phase 0.5a: ~15 个测试
- Phase 0.5b: ~8 个测试
- Phase 0.5c: ~6 个测试
- Phase 0.5d: ~3 个测试
- Phase 0.5e: ~3 个测试
- **合计: ~35 个新测试，累计 ~283 个**

## 9. 文件变更清单

### 新建文件
- `sim/debug.py` — Debug Unit 仿真（Phase 0.5c）
- `sim/loader.py` — .pllu 微程序加载器（Phase 0.5d）
- `sim/test/test_e2e.py` — 多层端到端测试（Phase 0.5a，替换空文件）
- `sim/test/test_softmax.py` — Online Softmax 精度链（Phase 0.5b，可选独立文件或追加到 test_attention.py）

### 修改文件
- `sim/dma.py` — 添加 `transfer_2d()` 方法
- `sim/sequencer.py` — 保留 opcode 检测 + illegal_inst 错误
- `sim/pllu.py` — 统一 error_status 寄存器 + DMA_REQ_2D 回调绑定 + Debug Unit 集成
- `sim/test/test_dma.py` — 追加 DMA_REQ_2D 和 dma_bounds 测试
- `sim/test/test_sequencer.py` — 追加非法指令测试
- `sim/test/test_mac.py` — 追加 FP16 舍入边界测试
- `sim/test/test_attention.py` — 追加 RoPE 和 GQA 测试
- `sim/test/test_transformer.py` — 追加多层循环测试
- `docs/dev_guide.md` — §6 已更新验证策略（已完成）
- `PROGRESS.md` — 状态更新（已完成）
