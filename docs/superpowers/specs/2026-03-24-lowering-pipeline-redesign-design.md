# Lowering Pipeline 重构设计

## 概述

将编译器 lowering pass 从单体文本级实现重构为 5 个独立 MLIR pass 的流水线，生成匹配真实硬件约束的代码。解决 K 维分块、M 维分块、L1 地址分配、DMA 指令生成四大阻塞问题。

## 背景与动机

当前 `lowering.py` 将 PlluHigh ops 直接映射为 PlluLow 指令字符串，完全没有处理硬件物理约束：

- **K 维溢出**: `gemm` 直接把 K=896 传给 `mac_start`，但 L1 半区只有 32KB，装不下全部权重
- **M 维不匹配**: MAC 8x8 每次只输出 8 个结果，但 local_dim=14 需要 2 次
- **L1 地址冲突**: 所有投影共用 R8=0，7 个权重投影物理冲突
- **DMA 缺失**: 完全不生成权重加载指令，靠 Python 预加载绕过

结果：Qwen2.5-0.5B 全链路跑通但输出无意义。

## 设计目标

1. **完整硬件级代码生成**: 生成可直接在真实硬件上运行的指令序列
2. **通用所有模型**: 不绑定特定模型维度，从 tiny 到 70B+ 都正确工作
3. **多芯片可扩展**: 不实现多芯片逻辑，但预留扩展接口
4. **渐进迁移**: 新旧路径共存，逐步切换

## 关键决策

| 决策项 | 选择 | 理由 |
|--------|------|------|
| L1 策略 | 分时复用 + 双缓冲预取 | 对任意维度都稳定工作，不因模型变大而失败 |
| K_tile 计算 | 编译时静态 | 每个模型编译一次，K_tile 确定后直接展开为循环指令 |
| DMA-MAC 同步 | 流水重叠 | 脉动阵列标准做法，双缓冲硬件已为此设计 |
| 实现方式 | MLIR Python API | 正规编译器设计，结构化 IR 变换，类型安全 |
| 架构 | 5 pass pipeline | 关注点分离，每个 pass 独立可测 |

## 总体架构

### Pass Pipeline

```
PlluHigh Module (来自 linalg_to_pllu_high)
  │
  ├─ [现有] operator_fusion
  ├─ [现有] prefill_decode_spec
  │
  ▼
  ┌─────────────────────────────────────────────────┐
  │  新 Lowering Pipeline（替换原单 pass）           │
  │                                                  │
  │  Pass 1: TileAnalysis                            │
  │    分析每个 op 的 K/M/N 维度                      │
  │    根据精度模式和 L1 容量计算 K_tile, M_tile      │
  │    结果附加为 MLIR attributes                     │
  │                                                  │
  │  Pass 2: TileExpansion                           │
  │    将带 tiling attributes 的 PlluHigh ops         │
  │    展开为显式循环结构（loop + tiled ops）          │
  │                                                  │
  │  Pass 3: L1Allocation                            │
  │    遍历所有 tiled ops，做全局 L1 slot 分配         │
  │    每个 op 标注 L1 读/写地址                      │
  │                                                  │
  │  Pass 4: DmaInsertion                            │
  │    在需要权重加载的 op 前插入 DMA ops              │
  │    安排双缓冲 ping-pong 和流水重叠               │
  │                                                  │
  │  Pass 5: OpLowering                              │
  │    PlluHigh ops → PlluLow ops (1:1 映射)          │
  │    纯 MLIR API 构建                              │
  └─────────────────────────────────────────────────┘
  │
  ├─ [现有] peephole_module
  ├─ [现有] inst_scheduling
  ▼
PlluLow Module → ISA encoder → .pllu 二进制
```

### 设计原则

- 每个 pass 只做一件事，输入输出都是 MLIR Module
- pass 间通过 MLIR attributes 传递分析结果
- 每个 pass 可独立单测
- 现有 operator_fusion / prefill_decode_spec / peephole / scheduling 不动

## Pass 1: TileAnalysis

### 职责

分析每个计算 op 的维度，根据硬件约束计算最优分块参数。

### 分块计算逻辑

```
L1_HALF = 32KB
L1_RESERVED = LUT(4KB) + 中间结果(4KB) + 激活缓冲(4KB)
L1_WEIGHT_BUDGET = L1_HALF - L1_RESERVED = 20KB

每 K 步权重字节数:
  W4A4/W4A8: 8 × 8 × 4bit = 32B
  FP16:      8 × 8 × 16bit = 128B

K_tile_max:
  W4A4/W4A8: 20KB / 32B = 640
  FP16:      20KB / 128B = 160

M_tile = 8 (MAC 阵列宽度，固定)
```

对于 GemmOp(M, K, N, precision):

```
K_tile = min(K, K_tile_max[precision])
K_tiles = ceil(K / K_tile)
M_tile = 8
M_tiles = ceil(M / M_tile)
```

### 附加的 MLIR Attributes

```python
pllu_high.gemm {
    m = 14, k = 896, n = 1, precision = "w4a4",
    # TileAnalysis 附加:
    tile.k_tile = 640,
    tile.k_tiles = 2,
    tile.k_remainder = 256,
    tile.m_tile = 8,
    tile.m_tiles = 2,
    tile.m_remainder = 6,
    tile.weight_bytes_per_tile = 20480,
}
```

### 通用性设计

- `L1_RESERVED` 不硬编码，由 pass 扫描同一 scope 内的非 gemm ops 动态计算
- `K_tile_max` 公式参数化: `(l1_budget, precision) -> k_tile`，新精度模式只需加一行
- AttentionOp/FfnOp 先分解为内部多个 gemm 子问题，分别计算 tiling
- 非 gemm ops 不需要分块，不附加 attributes

## Pass 2: TileExpansion

### 职责

将带 tiling attributes 的 PlluHigh ops 展开为显式循环结构。

### 展开示例

GemmOp(M=14, K=896, precision=w4a4), tile: K_tile=640, K_tiles=2, M_tile=8, M_tiles=2:

```
// 展开前
pllu_high.gemm {m=14, k=896, precision="w4a4", tile.*=...}

// 展开后
pllu_high.tile_loop {dim="m", count=2, tile_size=8, remainder=6} {
  pllu_high.tile_loop {dim="k", count=2, tile_size=640, remainder=256} {
    pllu_high.tiled_gemm {
      m_offset = %m_idx * 8,
      k_offset = %k_idx * 640,
      m_size = select(%m_idx == 1, 6, 8),
      k_size = select(%k_idx == 1, 256, 640),
      precision = "w4a4",
      is_first_k = (%k_idx == 0),
      is_last_k = (%k_idx == 1),
    }
  }
  pllu_high.store_tile_result {m_offset = %m_idx * 8}
}
```

### 循环嵌套顺序: M 外层、K 内层

- K 内层: 累加维度，同一组输出元素的多个 K 块连续累加（MAC 续累加模式）
- M 外层: 输出维度，不同 M 块独立，完成一块写回一块
- 最利于权重 DMA 流水: K 块间权重地址连续递增

### 新增 PlluHigh Ops

| Op | 语义 | 属性 |
|----|------|------|
| `pllu_high.tile_loop` | 通用分块循环 | dim, count, tile_size, remainder |
| `pllu_high.tiled_gemm` | 单 tile 的 gemm | m_offset, k_offset, m_size, k_size, is_first_k, is_last_k, precision |
| `pllu_high.store_tile_result` | M 块结果写回 | m_offset, size |

### 复合 Op 展开

- **AttentionOp**: 分解为 QK^T gemm + softmax + @V gemm，每个 gemm 独立分块
- **FfnOp**: 分解为 up/gate/down 独立 gemm，每个独立分块
- 对于小模型（K <= K_tile_max 且 M <= 8）: 循环 count=1，peephole 可消除

## Pass 3: L1Allocation

### 职责

为每个 tiled op 分配 L1 地址。

### L1 地址空间布局

```
L1 半区 32KB (0x0000 - 0x7FFF)

0x7E00-0x7FFF  层参数表 (固定)       512B
0x7000-0x7DFF  LUT 表 (固定)         ~4KB
0x2000-0x6FFF  权重缓冲              ~20KB
0x1000-0x1FFF  激活/中间结果缓冲     ~4KB
0x0000-0x0FFF  输出缓冲              ~4KB
```

### 分配策略: 分时复用

同一时刻只有一个投影的权重在 L1 中，所有投影复用同一权重区域:

```python
l1_slots = {
    "weight":      (0x2000, 20KB),
    "activation":  (0x1000, 4KB),
    "output":      (0x0000, 4KB),
    "lut":         (0x7000, 4KB),
    "layer_param": (0x7E00, 512B),
}
```

### 参数化

```python
@dataclass
class L1Layout:
    total_half: int = 32 * 1024
    layer_param_size: int = 512
    lut_size: int = 4 * 1024
    weight_budget: int = 20 * 1024  # 由 TileAnalysis 的 weight_bytes_per_tile 决定
    # 剩余空间自动分配给激活和输出
```

- 不硬编码绝对地址，所有区域由 L1Layout 计算
- 未来 L1 扩容到 128KB 只改 `total_half`

## Pass 4: DmaInsertion

### 职责

在需要权重的 op 前插入 DMA 指令，安排双缓冲流水重叠。

### 双缓冲流水模型

计算用 buf_A 的权重时，DMA 同时预取下一块权重到 buf_B:

```
时间 →
DMA:    [Load K0→A]     [Load K2→A]
DMA:         [Load K1→B]
MAC:         [MAC K0 A]  [MAC K1 B]  [MAC K2 A]
                  swap        swap
```

### 指令序列

```
// 冷启动: 第一块严格同步
pllu_high.dma_load {src, dst, size, base_sel, buf=current}
pllu_high.dma_wait {}

// 流水循环
pllu_high.tile_loop {dim="k", count=K_tiles} {
    pllu_high.dma_prefetch {src_next, dst, size}   // 预取下一块(非最后一块)
    pllu_high.tiled_gemm {...}                      // MAC 计算当前块
    pllu_high.dma_wait {}                           // 等预取完成
    pllu_high.swap_buffer {}                        // 切换缓冲
}
```

### 投影间切换

每个投影的第一个 K 块冷启动，投影间不需要 swap_buffer:

```
// Q 投影
dma_load(W_q[0]) → dma_wait → [K 块流水循环] → 输出 Q
// K 投影 (复用同一 L1 权重区)
dma_load(W_k[0]) → dma_wait → [K 块流水循环] → 输出 K
// ... 以此类推
```

### 新增 PlluHigh Ops

| Op | 语义 | 属性 |
|----|------|------|
| `pllu_high.dma_load` | 同步 DMA (DRAM→L1) | src, dst, size, base_sel |
| `pllu_high.dma_prefetch` | 异步 DMA 预取 | 同上，写入非活跃半区 |
| `pllu_high.dma_wait` | 等待 DMA 完成 | - |
| `pllu_high.dma_store` | L1→DRAM/L2 写回 | src, dst, size, base_sel |

### DRAM 权重地址计算

```
DMA src = weight_base + projection_offset + k_idx * tile_weight_bytes
  weight_base:        RISC-V 启动时写入 DMA 基址寄存器
  projection_offset:  编译时确定，per-PLLU 不同 (tensor parallel)
  k_idx 偏移:         循环变量，寄存器运算生成
```

### 通信抽象 (多芯片预留)

```python
class DataTransfer(ABC):
    """统一数据传输接口"""
    def emit_load(self, src, dst, size, scope) -> list[PlluHighOp]: ...
    def emit_wait(self) -> list[PlluHighOp]: ...

class DramToL1Transfer(DataTransfer):   # 本地 DRAM → L1
class L2ToL1Transfer(DataTransfer):     # 本地 L2 → L1
# 未来: class GbeTransfer(DataTransfer) # 跨芯片 GbE
```

## Pass 5: OpLowering

### 职责

PlluHigh ops → PlluLow ops 的 1:1 机械映射。此时所有分块/地址/DMA 信息已完备。

### 关键映射规则

**tiled_gemm:**
```
mac_config {mode, accum=not is_first_k, dequant=is_last_k}
load_imm R8, weight_addr >> 4
load_imm R9, activation_addr >> 4
mac_start R8, R9, k_size
```

**tile_loop:**
```
loop_start R13, count    // R13-R15 作循环计数器
  ...body...
loop_end R13
```

**dma_load / dma_prefetch:**
```
load_imm R3, src_offset
load_imm R4, dst_addr >> 4
dma_req R3, R4, {length | base_sel<<10 | direction<<12}
```

### 寄存器约定

```
R0  = 0 (硬件)          R8  = 权重 L1 地址
R1  = pllu_id            R9  = 激活 L1 地址
R2  = current_position   R10 = LUT 输出地址
R3  = DMA src / 临时     R11 = 输出 L1 地址
R4  = DMA dst / 临时     R12 = 通用临时
R5  = VEC dst            R13 = 循环计数器 (K 内层)
R6  = M 块偏移           R14 = 循环计数器 (M 外层)
R7  = K 块 DRAM 偏移     R15 = 循环计数器 (层循环)
```

### 与现有代码关系

- `_lower_single_op()` 的映射逻辑大部分可复用，从文本拼接改为 MLIR API
- 非 gemm ops (elementwise, softmax, layernorm 等) 映射规则不变
- 文本级路径废弃，MLIR API 成为唯一路径

## PlluLow Dialect

### 当前状态

PlluLow 没有独立 dialect 定义，是 lowering.py 中拼接的字符串。

### 新建结构化 Dialect

```python
# compiler/python/pllu_compiler/dialects/pllu_low.py

class PlluLowOp:
    """所有 PlluLow ops 的基类"""
    op_name: str
    operands: dict[str, int]
    attributes: dict[str, Any]

# 现有 ops (从字符串升级):
# MacConfigOp, MacStartOp, LoadImmOp, VecOpOp, SetLutOp,
# LutExecOp, ReduceOpOp, LoopStartOp, LoopEndOp, SwapBufferOp,
# BarrierOp, HaltOp, NopOp, DmaReqOp, DmaWaitOp, L2LoadVOp

# 新增 ops:
# AddRegOp   - 寄存器地址运算 (K 循环中更新 DRAM 偏移)
# AddImmOp   - 立即数地址偏移 (M 循环中更新输出地址)
```

### ISA Encoder 适配

```python
# 保留文本解析接口 (向后兼容)
def encode_text(line: str) -> int

# 新增结构化接口
def encode_op(op: PlluLowOp) -> int

def encode_module(module) -> list[int]:
    if isinstance(module, PlluLowModule):
        return [encode_op(op) for op in module.ops]
    else:
        return [encode_text(line) for line in module.lines]
```

## 测试策略

### 分层架构

```
Level 4 (E2E)     模型推理精度验证 (cosine_similarity > 0.99)
Level 3 (集成)    完整 pipeline: PlluHigh → 5 pass → ISA → 仿真器
Level 2 (单 pass) 每个 pass 独立测试
Level 1 (单元)    L1Layout, DataTransfer, PlluLowOp, 分块公式
```

### Level 1: 单元测试

- L1Layout 地址不重叠验证
- K_tile/M_tile 计算公式参数化测试
- PlluLowOp 编码正确性

### Level 2: 单 Pass 测试

- TileAnalysis: 不同 K/M/precision 组合的分块结果
- TileExpansion: 循环展开结构验证 (无循环/单循环/嵌套循环)
- L1Allocation: 地址分配正确性
- DmaInsertion: 同步/2块流水/3块流水/投影序列
- OpLowering: 每种 op 的映射正确性

### Level 3: 集成测试

- 参数化测试覆盖多种模型配置:
  - (256, 4, "w4a4") — tiny
  - (896, 14, "w4a4") — Qwen 0.5B
  - (4096, 32, "w4a4") — Llama 7B 规模
  - (4096, 32, "fp16") — FP16 模式
- 验证: 无 L1 溢出、DMA 在 MAC 之前、swap_buffer 数量正确

### Level 4: E2E 精度验证

- tiny 模型输出 vs numpy 参考: cosine_similarity > 0.99
- Qwen 单层 vs HuggingFace 参考: cosine_similarity > 0.99
- Qwen 完整模型生成可读文本

### 新增测试文件

约 6 个测试文件，预估 1500-2000 行测试。现有 test_lowering.py (878行) 的场景迁移到 test_op_lowering.py。

## 迁移策略

### 四阶段迁移

```
阶段 1: 新建 5 个 pass + PlluLow dialect，新路径可运行
阶段 2: 新旧路径并行，测试结果对比验证
阶段 3: 新路径测试全部通过，切换默认路径
阶段 4: 删除旧文本级路径
```

### 切换机制

```python
# compile_pipeline.py
def compile_high_module_to_pllu(high_module, output_path, use_new_lowering=True):
    if use_new_lowering:
        module = lowering_pipeline.run(module)
    else:
        module = lowering.lowering_module(module)  # 旧路径
```

### 兼容性

- 新增 PlluHigh ops 只出现在 TileExpansion 之后，不影响上游 pass
- ISA encoder 同时支持结构化和文本输入
- 阶段 2 中小模型新旧路径语义等价验证

## 文件结构

```
compiler/python/pllu_compiler/
  dialects/
    pllu_high.py          # 现有，新增 tile_loop/tiled_gemm/store_tile_result/dma_* ops
    pllu_low.py            # 新建，结构化 PlluLow dialect
    data_transfer.py       # 新建，DataTransfer 抽象接口
  passes/
    lowering.py            # 现有，保留旧路径直到阶段 4
    tile_analysis.py       # 新建
    tile_expansion.py      # 新建
    l1_allocation.py       # 新建
    dma_insertion.py       # 新建
    op_lowering.py         # 新建
    lowering_pipeline.py   # 新建，组装 5 pass pipeline
  core/
    l1_layout.py           # 新建，L1 地址空间模型

compiler/tests/pytest/
    test_lowering.py            # 现有，保留
    test_l1_layout.py           # 新建
    test_tile_calc.py           # 新建
    test_tile_analysis.py       # 新建
    test_tile_expansion.py      # 新建
    test_l1_allocation.py       # 新建
    test_dma_insertion.py       # 新建
    test_op_lowering.py         # 新建
    test_lowering_pipeline.py   # 新建
    test_e2e_inference.py       # 新建
```

## 多芯片扩展预留

不实现多芯片逻辑，但在架构上预留:

1. **DataTransfer 抽象**: DMA 调度器调用统一接口，本地 DRAM→L1 / L2→L1 / 未来 GbE 是不同实现
2. **AllGather scope 参数化**: `scope = {pllu, chip, cluster}`，lowering 根据 scope 生成不同指令序列
3. **L1Layout 可配置**: 未来芯片 L1 扩容，只改参数
4. **分块参数含 num_pllus/tile_id**: 不硬编码单芯片假设

## 硬件约束参考

- `docs/hardware_spec.md` §3.2: ISA 编码表 (42 条指令)
- `docs/hardware_spec.md` §4.1: MAC Array (8x8 脉动阵列)
- `docs/hardware_spec.md` §4.5: L1 SRAM (64KB 单端口 8-bank 双缓冲)
- `docs/hardware_spec.md` §5: DMA (DMA_REQ 指令格式)
- `docs/hardware_spec.md` §19: 多芯片板卡
