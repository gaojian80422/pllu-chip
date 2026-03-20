# Phase 0.5e — MoE 端到端工作流测试设计

## 1. 目标

在 Python 仿真器层面验证 MoE (Mixture of Experts) 完整数据流，为后续 RTL cocotb 测试提供黄金参考。

**验收标准**: 8 个测试全部通过，完整 MoE 层 vs numpy 参考余弦相似度 > 0.95。

## 2. 范围

**包含**:
- 参数化 MoE 测试框架 (moe_helper.py)
- numpy 参考模型
- Tile 仿真驱动器
- 8 个测试用例 (分阶段验证 + 端到端变体)

**不包含** (后续阶段):
- 多 token batch MoE 调度
- .pllu loader 中 MoE 层类型支持
- RTL cocotb MoE 测试
- 量化模式 (仅用 FP16)

## 3. 文件结构

```
sim/test/moe_helper.py     ← 可复用 MoE 测试基础设施
sim/test/test_moe.py       ← 8 个测试用例
```

## 4. moe_helper.py 设计

### 4.1 MoEConfig — 参数化配置

```python
@dataclass
class MoEConfig:
    num_experts: int          # 专家总数 (4, 6, 8...)
    top_k: int                # 激活专家数 (1, 2, 4)
    hidden_dim: int           # 隐藏维度 (= tile的PLLU数 * 8)
    ffn_dim: int              # FFN 中间维度 (per expert)
    router_pllu: int          # Router PLLU 编号
    expert_pllus: list[int]   # Expert PLLU 编号列表 (len = num_experts)
    combiner_pllu: int        # Combiner PLLU 编号
```

扩展点:
- `batch_size`: 多 token batch MoE
- `quant_type`: W4A4/W4A8 量化模式
- `num_layers`: 多层 MoE 循环

### 4.2 MoEL2Layout — L2 地址布局管理

```python
class MoEL2Layout:
    """根据 MoEConfig 计算 L2 地址，统一管理"""

    def __init__(self, config: MoEConfig, base_slot: int = 256): ...

    def hidden_addr(self) -> int: ...
    def scores_addr(self) -> int: ...
    def topk_ids_addr(self) -> int: ...
    def topk_scores_addr(self) -> int: ...
    def expert_input_addr(self, expert_id: int) -> int: ...
    def expert_output_addr(self, expert_id: int) -> int: ...
    def combine_output_addr(self) -> int: ...
```

L2 地址布局 (slot 为单位, 1 slot = 16B = 8×FP16):

```
区域                    起始slot                     大小
─────────────────────────────────────────────────────────────
hidden_state            base                         hidden_dim/8
router_scores           base + 64                    ceil(num_experts/8)
topk_ids                base + 128                   1
topk_scores             base + 129                   1
expert_input[e]         base + 256 + e*stride        hidden_dim/8
expert_output[e]        base + 256 + E*stride + e*stride  hidden_dim/8
combine_output          base + 256 + 2*E*stride      hidden_dim/8
```

其中 stride = hidden_dim/8 向上对齐到 64 slot 便于扩展, E = num_experts。

### 4.3 MoEWeights — 权重容器

```python
@dataclass
class MoEWeights:
    w_router: np.ndarray       # (num_experts, hidden_dim) FP16
    w_gate: list[np.ndarray]   # per expert: (ffn_dim, hidden_dim) FP16
    w_up: list[np.ndarray]     # per expert: (ffn_dim, hidden_dim) FP16
    w_down: list[np.ndarray]   # per expert: (hidden_dim, ffn_dim) FP16

    @staticmethod
    def random(config: MoEConfig, seed: int = 2026) -> 'MoEWeights': ...
```

### 4.4 MoEReference — numpy 参考模型

```python
class MoEReference:
    """纯 numpy 实现，产出 golden output"""

    def __init__(self, config: MoEConfig, weights: MoEWeights): ...

    def router(self, hidden: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        """hidden → softmax(W_router @ hidden) → PQ top-k
        返回 (top_k_ids, top_k_scores), scores 已归一化到 sum=1"""

    def expert_ffn(self, expert_id: int, hidden: np.ndarray) -> np.ndarray:
        """单个 expert 的 FFN: W_down @ (silu(W_gate @ h) * (W_up @ h))"""

    def combine(self, expert_outputs: list[np.ndarray],
                scores: np.ndarray) -> np.ndarray:
        """加权求和: sum(score[i] * output[i])"""

    def full_moe_layer(self, hidden: np.ndarray) -> np.ndarray:
        """完整 MoE 层: router → dispatch → experts → combine"""
```

参考模型用 FP32 中间精度 + FP16 输入输出，与现有 numpy_ffn/numpy_silu 保持一致。

### 4.5 MoESimRunner — Tile 仿真驱动

```python
class MoESimRunner:
    """驱动 Tile 仿真器执行 MoE 各阶段，微程序动态生成"""

    def __init__(self, config: MoEConfig, tile: Tile,
                 weights: MoEWeights, layout: MoEL2Layout): ...

    def run_router(self, hidden: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        """Phase 1: Router PLLU 执行 GEMM+softmax+PQ
        微程序: MAC(W_router) → LUT(exp) → REDUCE(sum) → LUT(recip)+VEC(mul) → PQ → DMA写L2"""

    def run_dispatch(self, hidden: np.ndarray, expert_ids: np.ndarray) -> None:
        """Phase 2a: Python 协调将 hidden_state 写入选中 expert 的 L2 区域"""

    def run_experts(self, expert_ids: np.ndarray) -> None:
        """Phase 2b: 选中的 Expert PLLU 执行 FFN
        微程序: DMA读L2 → MAC(gate/up) → LUT(silu) → VEC(mul) → MAC(down) → DMA写L2"""

    def run_combine(self, expert_ids: np.ndarray,
                    scores: np.ndarray) -> np.ndarray:
        """Phase 3: Combiner PLLU 加权求和
        微程序: DMA读L2 → VEC(scale) → VEC(add) → 输出"""

    def run_full(self, hidden: np.ndarray) -> np.ndarray:
        """完整 MoE 层: router → dispatch → experts → combine"""
```

关键设计:
- 每个 phase 的微程序由 runner 根据 config 动态生成，不硬编码
- Python 充当 RISC-V 角色协调各 phase（与现有 test_e2e 模式一致）
- 每个 phase 通过 `pllu.sequencer.load_program()` 逐 PLLU 加载不同程序（不用 `tile.load_program()` 广播）
- 未选中的 Expert PLLU 加载单条 HALT 指令
- 每个 phase 开始前，调用 `pllu.sequencer.reset()` 重置所有参与 PLLU 的 Sequencer 状态（与 test_e2e._run_phase 模式一致）

## 5. MoE 各阶段微程序设计

### 5.1 Phase 1 — Router

Router PLLU 执行:

```
# 输入: hidden_state 在 L1 slot 0 (从 L2 DMA 来或预加载)
# W_router 在 L1 (Python 预加载, 形状取决于 num_experts)

1. MAC_CONFIG FP16
2. 对每个 expert 分组做 MAC_START(W_router_chunk, hidden) → scores
   (8×8 MAC 每次产 8 个 score, 多轮覆盖全部 experts)
   注意: num_experts 非 8 倍数时, W_router 需 zero-pad 到 8 的倍数行
3. SET_LUT exp 表 → LUT_EXEC(scores) → exp_scores
4. REDUCE_OP sum(exp_scores) → total
5. LUT(reciprocal, total) → recip; VEC_OP MUL(exp_scores, recip) → softmax_scores
   (硬件无除法器, VEC DIV 保留不可用, 必须用 LUT reciprocal + MUL)
6. PQ_RESET(top_k)
   LOOP i=0..num_experts-1: 将 score[i] 存到 L1 slot i → PQ_PUSH(src=i)
   (PQ_PUSH 的 R[src1] 同时作为 L1 读地址和 expert index,
    因此 score 必须按 expert_id 顺序排列在对应 L1 slot)
   PQ_POP × k → 读出 (score, expert_id) 对
7. 结果写回 L1 → DMA_REQ L1→L2 (ids + scores + hidden_state)
8. HALT
```

注意: 当 num_experts > 8 时, MAC 需多轮; softmax 也需多段 reduce。
helper 根据 config.num_experts 自动生成正确长度的微程序。

### 5.2 Phase 2 — Dispatch + Expert FFN

Dispatch 由 Python 完成 (读 L2 中 top_k_ids, 将 hidden 复制到对应 expert 区域)。

Expert PLLU 微程序:

```
# 输入: hidden_state 在 L2 expert_input[e] 区域

1. DMA_REQ L2→L1: 读 hidden
2. SWAP_BUFFER
3. MAC_CONFIG FP16
4. MAC_START(W_gate, hidden_copy1) → gate  (hidden 需两份副本在 L1)
5. MAC_START(W_up, hidden_copy2) → up      (MAC 会覆写 input_addr, 与 test_ffn 同)
6. SET_LUT silu → LUT_EXEC(gate) → silu_gate
7. VEC_OP MUL(silu_gate, up) → intermediate
8. MAC_START(W_down, intermediate) → output
9. DMA_REQ L1→L2: 写 output 到 expert_output[e]
10. HALT
```

L1 布局要点:
- hidden 需预加载两份副本 (MAC_START 覆写 input_addr)
- W_gate/W_up/W_down 由 Python 在 phase 开始前写入各 Expert PLLU 的 L1

### 5.3 Phase 3 — Combine

Combiner PLLU 微程序:

```
# 对 top_k 个 expert 输出做加权求和

1. DMA_REQ L2→L1: 读 expert_output[0] + score[0]
2. VEC_OP SCALE: out[0] *= score[0]  (VEC MUL broadcast)
3. 循环 i=1..top_k-1:
   DMA_REQ L2→L1: 读 expert_output[i] + score[i]
   VEC_OP SCALE: out[i] *= score[i]
   VEC_OP ADD: accum += scaled_out[i]
4. DMA_REQ L1→L2: 写 combine_output
5. HALT
```

## 6. 测试用例

### 6.1 分阶段验证 (测试 1-5)

所有使用默认配置: 8 PLLU (2×4), 6 experts, top-2, hidden_dim=32, ffn_dim=16。

```python
class TestMoEStages:

    def test_router_topk_selection(self):
        """Router GEMM + softmax + PQ top-2 选择正确"""
        # 验证: sim runner 的 PQ 输出 == numpy 参考的 top-2 ids 和 scores

    def test_l2_dispatch(self):
        """hidden_state 写到正确的 L2 地址"""
        # 验证: L2 中 expert_input[selected] 区域包含正确数据
        #        expert_input[not_selected] 区域为零/未写入

    def test_expert_ffn_correctness(self):
        """选中 expert 的 FFN 输出 vs numpy"""
        # 验证: 每个选中 expert 的输出余弦相似度 > 0.95

    def test_combine_weighted_sum(self):
        """Combiner 加权求和 vs numpy"""
        # 验证: combine 输出 vs numpy 参考余弦相似度 > 0.95

    def test_inactive_experts_idle(self):
        """未选中 expert 在 expert 执行阶段周期计数无增长"""
        # 方法: 记录 expert phase 前的 ctr_cycles, phase 后比较 delta
        # 未选中 PLLU 加载单条 HALT, delta 应 <= 1 (仅初始 tick)
        # 选中 PLLU 的 delta 应 >> 1
```

### 6.2 端到端变体 (测试 6-8)

```python
class TestMoEEndToEnd:

    def test_4experts_top1(self):
        """最小配置: 4 PLLU, 4 experts, top-1"""
        # config: Tile(2,2), num_experts=4, top_k=1
        # PLLU 0=router, 1-2=expert(只用2个), 3=combiner
        # 注意: 4 experts 但 Tile 只有 4 PLLU, expert_pllus=[0,1,2,3]
        # 需 router/combiner 复用 expert PLLU → 分 phase 不冲突
        # 验证: run_full 输出 vs numpy 余弦相似度 > 0.95

    def test_gate_score_close(self):
        """两个 gate score 差 < 0.01 时仍正确"""
        # 用特殊 seed/权重构造接近的 scores
        # 验证: 选择稳定, 输出 vs numpy 余弦相似度 > 0.95

    def test_moe_full_e2e(self):
        """完整 MoE 层: 8 experts, top-2, 余弦相似度 > 0.95"""
        # config: Tile(2,4)→8 PLLU 或 Tile(4,4)→16 PLLU
        # 8 experts 需要 8 expert PLLU + 1 router + 1 combiner = 10 PLLU
        # 用 Tile(2,5)=10 PLLU 或 Tile(4,4)=16 PLLU
        # 验证: run_full 输出 vs numpy 余弦相似度 > 0.95
```

### 6.3 test_4experts_top1 PLLU 复用说明

当 PLLU 数量紧张时, router/combiner 可复用 expert PLLU。
因为各 phase 顺序执行 (Python 协调), 同一 PLLU 在不同 phase 承担不同角色不冲突。
这也是真实硬件中 RISC-V 固件会做的事。

## 7. 验收标准

- [ ] 8 个测试全部通过 (`pytest sim/test/test_moe.py -v`)
- [ ] 分阶段测试 (1-5): 各阶段输出与 numpy 参考一致
- [ ] 端到端测试 (6-8): 余弦相似度 > 0.95
- [ ] 未选中 expert 未执行 (周期计数验证)
- [ ] 现有 287 个测试不受影响 (回归通过)

## 8. 文件变更清单

新增:
- `sim/test/moe_helper.py` — MoEConfig, MoEL2Layout, MoEWeights, MoEReference, MoESimRunner
- `sim/test/test_moe.py` — 8 个测试用例

不修改现有文件。

## 9. 已知简化与后续改进

- **消息信令**: 硬件 spec §11.4 提到 expert 完成后用 SEND_MSG/WAIT_MSG 通知。
  本阶段用 Python 顺序协调代替（功能等价）。后续 RTL cocotb 测试应增加消息信令变体。
- **L2 地址区域**: 测试用 base_slot=256 (字节地址 0x1000) 落在 expert cache 区域。
  真实系统中 MoE 临时缓冲应在 temp activation 区域 (0x780000+)。测试隔离运行无冲突。
- **相似度阈值**: 使用 0.95 与现有 test_e2e/test_ffn 对齐。MoE 链路更长 (router softmax
  + expert FFN + weighted combine)，FP16 累积误差更大。

## 10. 与后续阶段的接口

- **RTL cocotb**: MoEReference 直接作为 golden 参考
- **Compiler**: MoEL2Layout 的地址规则可被编译器采用
- **多 token batch**: MoEConfig 加 batch_size, runner 内部循环
- **.pllu loader**: MoEConfig 的 num_experts/top_k 对应 PlluHeader 字段
