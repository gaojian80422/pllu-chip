# Step 10 设计文档：Tile 级 64 PLLU 协作 + 完整 Transformer 验证

## 概述

创建 `sim/tile.py`（Tile 类），将 64 个 Pllu 实例通过 Mesh + L2 + Barrier 组装成完整 Tile，暴露 RISC-V 视角接口。编写手写微程序（模拟编译器输出）验证 GEMM、LayerNorm、Attention、FFN、完整 Transformer 层的端到端正确性。Python 测试代码充当 RISC-V 固件角色（编排加载和启动）。

### 验收标准（dev_guide.md）

1. GEMM [4096×4096]×[4096×1] → 结果 vs numpy 余弦相似度 > 0.99
2. 单头 attention（含 online softmax, KV Cache）→ 正确
3. LayerNorm（含 L2 全局归约）→ 正确
4. 完整单层 Transformer → vs llama.cpp 参考余弦相似度 > 0.99

### 系统分层

```
ONNX 模型 → 编译器(MLIR, 未来) → .pllu 文件
                                      ↓
Python 测试代码 = 模拟 RISC-V 固件（加载、配置、启动、采样）
                                      ↓
Tile 类 = 模拟硬件容器（64 PLLU + Mesh + L2 + DRAM）
```

---

## 1. Tile 类

### 构造函数

```python
class Tile:
    def __init__(self, rows=8, cols=8, dram_size=256*1024*1024):
        self.rows = rows
        self.cols = cols
        self.num_pllus = rows * cols
        self.dram = bytearray(dram_size)
        self.l2 = L2Sram()
        self.barrier = BarrierUnit(num_pllus=self.num_pllus)
        self.mesh = MeshNetwork(rows, cols)
        self.pllus = [
            Pllu(i,
                 dram_read=self._dram_read,
                 dram_write=self._dram_write,
                 message_unit=self.mesh.units[i],
                 barrier_unit=self.barrier,
                 l2=self.l2)
            for i in range(self.num_pllus)
        ]
```

### RISC-V 视角接口

| 方法 | 对应 RISC-V 操作 |
|------|----------------|
| `load_program(program)` | 加载微程序到所有 64 PLLU 的 IRAM |
| `set_dma_bases(weight, kv, act)` | 配置 3 个 DMA 基地址寄存器 |
| `write_position(pos)` | 写 R2=current_position 到所有 PLLU |
| `write_pllu_ids()` | 写 R1=pllu_id 到各 PLLU（加载时一次性） |
| `run(max_cycles)` | 顶层 tick 驱动循环 |
| `dram_write_block(addr, data)` | RISC-V/Host 写入 DRAM（权重加载） |
| `dram_read_block(addr, size)` | RISC-V/Host 从 DRAM 读取（结果收集） |

### 顶层 tick 循环

```
每周期:
  1. 每个 pllu.sequencer.step()
  2. mesh.tick()
  3. barrier.tick()
  4. 每个 pllu.check_wakeup()
  5. barrier 自动 reset（所有 PLLU 已 resume 后）
  6. all_halted → return
```

与 `test_integration_msg.py` 中的 `run_system()` 相同逻辑，封装在 Tile 类中。

---

## 2. GEMM [4096×4096]×[4096×1]

### 分工策略：按行分布

- 每 PLLU 负责 64 行（4096/64）
- 权重 W4A4 量化：4096×4096×0.5B = 8MB 存 DRAM
- 激活 FP16：4096×2B = 8KB 存 DRAM，每 PLLU 独立 DMA 加载
- MAC 使用 W4A4+dequant 模式
- K 维循环：4096/8 = 512 次 MAC_START(k_count=1)
- 双缓冲：DMA 预取下一块权重的同时 MAC 计算当前块

### 微程序伪代码

```
; R1 = pllu_id (0-63)
; 计算 weight 偏移: pllu_id × 64行 × 4096列 × 0.5B = pllu_id × 131072B
; 激活基地址: 固定偏移

MAC_CONFIG W4A4 + dequant
MAC_SET_SCALE scales_addr

; 外层循环: 8轮 (64输出行 / 8行per MAC)
LOOP_START 8
  ; 内层K维循环: 512次 (4096/8)
  MAC_CONFIG W4A4 + clear_accum  ; 每轮清零累加器
  LOOP_START 512
    DMA_REQ weight_block(32B) → L1
    DMA_REQ activation_block(4B) → L1
    SWAP_BUFFER
    MAC_START weight, activation, 1  ; accum_mode=续累加
  LOOP_END
  ; 本轮8行结果(8×FP16=16B)写L1, 更新weight偏移
LOOP_END

; 结果(64行=8轮×8行, 64×FP16=128B) DMA写回DRAM
DMA_REQ L1 → DRAM
HALT
```

### 测试 test_gemm.py

1. numpy 生成随机 4096×4096 INT4 权重 + FP16 scales + 4096 FP16 激活
2. 权重打包存 DRAM，激活存 DRAM
3. Tile 加载微程序 → run()
4. 从 DRAM 收集 64 PLLU 的结果 → 拼接 4096 维输出
5. vs `numpy.dot(weights_dequant, activation)` 余弦相似度 > 0.99

---

## 3. LayerNorm（L2 全局归约）

### 64 PLLU 协作流程

每 PLLU 持有 64 元素（4096/64），分布在各自 L1 中。

```
; 1. 本地归约
REDUCE_OP SUM, local_data       → local_sum (循环8次覆盖64元素)
REDUCE_OP SUM, local_data²      → local_sum_sq

; 2. 写L2 (每PLLU写2个FP32到自己的slot, 避免FP16精度损失)
;    L2[TEMP_BASE + pllu_id*8]     = local_sum (FP32, 通过2个FP16拼接)
;    L2[TEMP_BASE + pllu_id*8 + 4] = local_sum_sq (FP32)
DMA_REQ L1→L2

; 3. Barrier — 等所有PLLU写完
BARRIER 0

; 4. 每个PLLU从L2读回所有64个partial sum (256B)
DMA_REQ L2→L1
; 本地计算 global_mean = Σ(partial_sum) / 4096
; 本地计算 global_var = Σ(partial_sum_sq) / 4096 - mean²
; (每PLLU独立算, 无需额外同步)

; 5. 归一化 + gamma/beta
VEC SUB x, mean
; rsqrt 分解: sqrt(x) = exp(0.5 * log(x)), rsqrt = reciprocal(sqrt)
; 实现: SET_LUT exp表 → LUT_EXEC log(var+eps) → VEC MUL 0.5 → LUT_EXEC exp → SET_LUT reciprocal表 → LUT_EXEC
VEC MUL normalized, rsqrt_var
VEC MUL result, gamma
VEC ADD result, beta
```

### 测试 test_layernorm.py

1. 随机 4096 维 FP16 向量 + gamma/beta
2. 分布到 64 PLLU（各 64 元素）
3. 执行 LayerNorm 微程序
4. 收集结果 vs numpy 参考实现

---

## 4. Attention（GQA 4:1 + Online Softmax + KV Cache）

### 分组策略

- `pllu_id % 4 == 0` 规则 → 16 个 KV writer（PLLU 0,4,8,...,60）
- 64 PLLU 分为 16 组，每组 4 个 PLLU 共享 1 个 KV 头
- 对应模型配置：16 KV 头，64 Q 头（GQA 4:1），head_dim=64
- 每 PLLU 负责 1 个 Q 头（head_dim=64, MAC 8 次覆盖 64 维）

### 微程序流程

```
; 1. QKV 投影
MAC_START W_q, input → Q(8元素)
MAC_START W_k, input → K(8元素)
MAC_START W_v, input → V(8元素)

; 2. RoPE（用R2=position）
DMA_REQ L2(RoPE表, offset=R2×dim) → L1
VEC MUL Q, cos; VEC MUL Q_rot, sin; VEC ADD/SUB → Q_rotated

; 3. KV Cache 写入 (仅 pllu_id%4==0)
AND_R R_tmp, R1, R_mask(=3)
BRANCH_IF R_tmp, skip
DMA_REQ K,V → DRAM(KV Cache 区域)
skip:
BARRIER 0  ; 等KV写完

; 4. Online Softmax Attention (流式读KV Cache)
SET_LUT exp表  ; 加载exp LUT, 用于softmax
; 初始化 max=-inf, sum=0, output=0
LOOP_START seq_len
  DMA_REQ KV_cache[t] → L1
  VEC MUL Q, K_t → products
  REDUCE_OP SUM products → score
  ; online update: max, sum, output
  ; max_new = max(max_old, score)
  ; correction = exp(max_old - max_new)
  ; sum = sum * correction + exp(score - max_new)
  ; output = output * correction + V_t * exp(score - max_new)
LOOP_END
; 最终: output = output / sum

; 5. Output 投影
; 各PLLU部分结果 → L2 all-gather → BARRIER → MAC W_o
```

### 测试 test_attention.py

1. 小规模配置：hidden=256, heads=16, kv_heads=4, head_dim=16, seq_len=16, 使用 16 PLLU(4×4 Mesh)
2. 随机 Q/K/V 权重 + KV Cache
3. 执行微程序
4. vs numpy 参考（标准 scaled dot-product attention）

---

## 5. FFN（L2 All-Gather）

### 流程

```
; gate = MAC(W_gate, x)    ; 每PLLU独立计算部分隐藏维度
; up   = MAC(W_up, x)
SET_LUT SiLU表             ; 加载SiLU LUT
; gate_act = LUT_EXEC(gate) ; SiLU激活
; hidden = VEC MUL(gate_act, up)

; L2 all-gather: 各PLLU写自己的hidden到L2
DMA_REQ L1→L2(offset=pllu_id × chunk_size)
BARRIER 0

; 读回完整hidden用于down投影
DMA_REQ L2→L1
; output = MAC(W_down, full_hidden_chunk)
```

### 测试 test_ffn.py

1. 随机 FFN 权重（gate/up/down）
2. 执行微程序
3. vs numpy 参考 `down(silu(gate(x)) * up(x))`

---

## 6. 完整 Transformer 层

### 流程

```
LayerNorm1(input)
→ Attention(QKV投影 + RoPE + KV Cache + Online Softmax + Output投影)
→ 残差 ADD
→ LayerNorm2
→ FFN(gate + up + SiLU + mul + all-gather + down)
→ 残差 ADD
```

### 测试 test_transformer.py

1. 小型配置（hidden=256 或 512 以控制测试速度）
2. 随机权重 + 输入
3. 执行完整单层微程序
4. vs numpy 参考实现余弦相似度 > 0.99

---

## 文件清单

| 文件 | 类型 | 内容 |
|------|------|------|
| `sim/tile.py` | 重写 | Tile 类 + RISC-V 视角接口 + tick 循环 |
| `sim/test/test_gemm.py` | 重写 | 64 PLLU GEMM [4096×4096]×[4096×1] |
| `sim/test/test_layernorm.py` | 重写 | LayerNorm + L2 全局归约 |
| `sim/test/test_attention.py` | 重写 | Attention GQA + online softmax |
| `sim/test/test_ffn.py` | 重写 | FFN + L2 all-gather |
| `sim/test/test_transformer.py` | 重写 | 完整单层 Transformer |

### 微程序辅助

测试中的微程序使用 `sim/assembler.py` 的 `assemble()` 函数编写（助记符文本），不手动调用 `encode(Instruction(...))`。这更接近真实编译器输出，也更易读。

**伪代码约定**：文档中 `VEC ADD/SUB/MUL` 是 `VEC_OP(imm=对应操作码)` 的简写，`LUT(func)` 是 `SET_LUT + LUT_EXEC` 的简写。实际实现时使用 ISA 标准助记符。
