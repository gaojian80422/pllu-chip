# E2E 推理 Demo：输入提示词，输出文字

## 背景

编译器 torch-mlir 路径已通（PyTorch → linalg → PlluHigh → .pllu），仿真器能运行编译后的微程序。但从未做过"输入提示词 → 输出文字"的端到端推理演示。

Qwen2.5-0.5B 单层编译因 GQA attention 的 19 个 reshape/transpose pattern 未覆盖而 xfail。需先修复此阻塞。

## 目标

```bash
python scripts/run_inference.py --model Qwen/Qwen2.5-0.5B --prompt "1+1=" --max-tokens 20
```

输出有意义的文字。PLLU 仿真器自治执行全部 24 层（layer_loop），Python 仅在 token 间介入。

## 两步验证

| 步骤 | 模型 | 维度 | 速度 | 目的 |
|------|------|------|------|------|
| Step 1 | Tiny (随机权重) | hidden=64, 2 层, 8 PLLU, vocab=256 | 分钟级 | 验证全链路流程 |
| Step 2 | Qwen2.5-0.5B | hidden=896, 24 层, 64 PLLU, vocab=151936 | 过夜 | 真实推理生成文字 |

## 架构

```
run_inference.py  (推理驱动, 充当 RISC-V 固件)
  │
  ├─ 1. 加载编译产物
  │    compiled = PlluModelLoader.load("model.pllu")  ← 含微程序 + RoPE 表
  │    weights  = load_weights("weights.bin")          ← 24 层权重
  │    embed    = load_embedding("embed.bin")           ← embedding 表 [vocab, hidden]
  │    lm_head  = load_lm_head("lm_head.bin")          ← LM Head 权重
  │    tokenizer = AutoTokenizer("Qwen/Qwen2.5-0.5B")
  │
  ├─ 2. 初始化仿真器
  │    tile = Tile(8, 8, dram_size=256*1024*1024)  ← 256MB DRAM
  │    tile.dram_write_block(WEIGHT_BASE, weights)  ← 权重写入 DRAM
  │    tile.l2.write_block(ROPE_BASE, rope_tables)  ← RoPE 表写入 L2
  │    write_layer_param_table(tile, num_layers)     ← L1 0x7E00 层参数表
  │    tile.load_program(compiled.instructions)      ← 微程序加载到 IRAM
  │    write_pllu_ids(tile)                          ← R1 = pllu_id
  │
  ├─ 3. Token 循环 (自回归)
  │    token_ids = tokenizer.encode(prompt)
  │    generated = []
  │    for pos in range(len(token_ids) + max_tokens):
  │      if pos < len(token_ids):
  │        current_token = token_ids[pos]      ← Prefill
  │      else:
  │        current_token = next_token           ← Decode
  │
  │      # Embedding 查表 (numpy, 不走仿真器)
  │      embedding = embed[current_token]        ← [hidden] FP16
  │
  │      # 写入仿真器
  │      tile.dram_write_block(INPUT_ADDR, embedding.tobytes())
  │      write_position(tile, pos)               ← R2 = pos
  │
  │      # PLLU 自治执行 24 层
  │      cycles = tile.run(max_cycles=100_000_000)
  │      assert cycles < 100_000_000, "仿真超时"
  │
  │      # 读回最终 hidden state
  │      hidden = read_final_hidden(tile)        ← 从 64 PLLU L1 gather
  │
  │      # LM Head (numpy, RISC-V 侧)
  │      logits = (hidden.astype(np.float32) @ lm_head.T).astype(np.float16)
  │      next_token = int(np.argmax(logits))
  │
  │      if pos >= len(token_ids):
  │        generated.append(next_token)
  │        print(tokenizer.decode([next_token]), end="", flush=True)
  │        if next_token == tokenizer.eos_token_id:
  │          break
  │
  └─ 4. 完成
```

### 微程序内部 (PLLU 自治执行)

```
; 微程序由 "微程序组装器" 生成 (compile_model.py)
; 结构: layer_loop 包装 + 单层编译指令 + 层间控制

LOOP_START R13, 24              ← 24 层循环 (imm=N 执行 N 次)
  ; --- 权重 DMA (从参数表读偏移) ---
  LOAD_L1 R3, 0x7E00            ← 从 L1 参数表读当前层权重偏移
  DMA_REQ R3, ...               ← DRAM → L1 权重加载
  DMA_WAIT

  ; --- 编译器产出的单层指令 (来自 linalg_to_pllu_high → lowering) ---
  ; Attention sublayer:
  ;   RMSNorm → Q/K/V GEMM → RoPE → Softmax → O GEMM → Residual
  ; FFN sublayer (SwiGLU):
  ;   RMSNorm → gate GEMM → SiLU → mul(up GEMM) → down GEMM → Residual

  BARRIER                       ← 64 PLLU 同步
  SWAP_BUFFER                   ← 双缓冲切换
LOOP_END R13

; --- 最终 RMSNorm + 输出到 DRAM ---
RMSNorm (final norm)
DMA_REQ (hidden → DRAM output region)
DMA_WAIT
HALT
```

**关键**: 编译器产出单层指令，"微程序组装器"(compile_model.py 中) 负责:
1. 用 LOOP_START/LOOP_END 包装
2. 在循环头部插入权重 DMA 指令
3. 在循环尾部插入 BARRIER + SWAP_BUFFER
4. 循环后追加 final RMSNorm + 输出 DMA + HALT
5. 生成 L1 参数表 (0x7E00, 每层 8B: weight_offset + kv_offset + act_offset + pad)

### 内存布局

```
DRAM (仿真器, 256MB):
  0x0000_0000 - 权重区 (24层, 每层 ~3.5MB, 共 ~84MB)
  0x0600_0000 - KV Cache (动态增长)
  0x0800_0000 - 输入 activation (embedding, [hidden] FP16)
  0x0800_1000 - 输出 activation (final hidden, [hidden] FP16)

L2 SRAM (8MB, hardware_spec §4.6):
  0x000000-0x6FFFFF : 临时激活区 (7MB, dense 模型复用 expert cache 区)
  0x700000-0x77FFFF : RoPE cos/sin 表 (512KB, 编译器预计算)
  0x780000-0x7EFFFF : all-gather 临时区 (448KB)
  0x7F0000-0x7FFFFF : 输出 buffer (64KB)

L1 SRAM (每 PLLU 64KB, 双缓冲):
  0x0000-0x7DFF : 计算/DMA 双缓冲区
  0x7E00-0x7FFF : 层参数表 (32 层 × 8B = 256B, hardware_spec §4.5)
                  每层: weight_offset(2B) + kv_offset(2B) + act_offset(2B) + pad(2B)
```

### LM Head + Embedding

均在 Python/numpy 中执行（符合硬件规格: embedding 查表和采样由 RISC-V/Host 负责）:

- **Embedding**: `embed_table[token_id]` → [hidden] FP16, 表大小 ~260MB 存 Host 内存
- **LM Head**: `hidden @ lm_head_weight.T` → [vocab] FP16, 在 numpy 中计算
- **采样**: `argmax(logits)`

### 读回最终 hidden state

微程序在 HALT 前将最终 hidden state DMA 到 DRAM output region。Python 从 DRAM 读回:

```python
def read_final_hidden(tile, hidden_dim=896):
    """从 DRAM output region 读回最终 hidden state"""
    raw = tile.dram_read_block(OUTPUT_ADDR, hidden_dim * 2)
    return np.frombuffer(raw, dtype=np.float16)
```

## Phase 1: GQA Pattern 修复

### 问题

Qwen 的 GQA attention 在 torch-mlir linalg IR 中产生:

```
Q: [1,896] → expand_shape [1,14,64] → linalg.generic(transpose) [14,1,64]
K: [1,896] → expand_shape [1,2,64]  → linalg.generic(transpose) [2,1,64]
K_expanded: broadcast [2,1,64] → [14,1,64]   ← GQA repeat
scores: batch_matmul [14,1,64] × [14,64,1]   ← 已匹配
out: transpose [14,1,64] → [1,14,64] → collapse_shape [1,896]
```

19 个未匹配 op 主要是:
- `linalg.generic` body 为 identity (transpose/broadcast/copy)
- `tensor.expand_shape` / `tensor.collapse_shape` (reshape)

### 修复策略

这些操作在 PLLU 硬件上是零成本（L1 内数据不移动, 只是地址解释不同）。

1. 新增 `_is_passthrough_generic(op)` — 识别 body 为纯 identity/copy 的 linalg.generic
2. 将 `tensor.expand_shape`, `tensor.collapse_shape` 加入 `_PASSTHROUGH_OPS`
3. 对需要真实数据移动的 transpose, 新增 `pllu_high.reshape` op 占位

### 验收

- `test_real_model_e2e.py::test_single_layer_linalg_to_pllu_high` 从 xfail → pass
- `test_real_model_e2e.py::test_single_layer_full_compile` 从 xfail → pass

## Phase 2: 微程序组装器 + Tiny 全链路

### 微程序组装器

编译器当前产出单层指令序列。需要新增"微程序组装器"将单层指令包装为完整推理微程序:

```python
# compiler/python/pllu_compiler/backend/program_assembler.py

def assemble_inference_program(
    single_layer_instructions: list[int],
    num_layers: int,
    config: CompilerHeader,
) -> list[int]:
    """将单层指令包装为完整推理微程序。

    输出结构:
    1. LOOP_START R13, num_layers
    2. 权重 DMA 加载 (从 L1 参数表读偏移)
    3. [单层指令] (去掉末尾 HALT)
    4. BARRIER + SWAP_BUFFER
    5. LOOP_END R13
    6. Final RMSNorm
    7. 输出 DMA (hidden → DRAM)
    8. HALT
    """
```

同时生成 L1 层参数表 (每层 8B, 共 32 层 × 8B = 256B):

```python
def generate_layer_param_table(
    num_layers: int,
    weight_base: int,
    weight_size_per_layer: int,
) -> bytes:
    """生成 L1 参数表 (0x7E00-0x7FFF)。"""
```

### Tiny 模型配置

| 参数 | 值 |
|------|-----|
| hidden_dim | 64 |
| num_heads | 4 |
| num_kv_heads | 2 |
| head_dim | 16 |
| ffn_dim | 128 |
| num_layers | 2 |
| vocab_size | 256 |
| num_pllus | 8 (Tile(2, 4)) |
| 权重 | 随机 N(0, 0.02) |

### 流程

1. 构建 tiny PyTorch Transformer (自定义 nn.Module, 不依赖 HuggingFace)
2. 编译单层: torch-mlir → PlluHigh → PlluLow → ISA 指令
3. 微程序组装: 单层指令 → 完整 2 层推理微程序
4. 导出权重 + embedding 表
5. run_inference.py 加载 → token 循环 → 输出 (随机文字, 但流程完整)

### 验收

```bash
python scripts/run_inference.py --model tiny --prompt "hello" --max-tokens 5
# 输出 5 个 token (随机文字), < 5 分钟
```

仿真器输出 vs numpy 参考: cosine > 0.99 (逐层)

注意: Tile(2, 4) 的 Barrier 同步需验证兼容性 (8 PLLU vs 64 PLLU)。

## Phase 3: Qwen2.5-0.5B 全链路

### 离线编译

```bash
python scripts/compile_model.py --model Qwen/Qwen2.5-0.5B --output qwen_compiled/
# 产出:
#   qwen_compiled/model.pllu      ← 微程序 (单层编译 + 组装为 24 层 loop)
#   qwen_compiled/weights.bin     ← 24 层权重 (FP16)
#   qwen_compiled/embed.bin       ← embedding 表 [151936, 896] FP16
#   qwen_compiled/lm_head.bin     ← LM Head 权重 [151936, 896] FP16
#   qwen_compiled/layer_params.bin ← L1 参数表 (256B)
```

编译单层微程序，组装器包装为 24 层自治循环。

### 在线推理

```bash
python scripts/run_inference.py \
  --model-dir qwen_compiled/ \
  --tokenizer Qwen/Qwen2.5-0.5B \
  --prompt "1+1=" \
  --max-tokens 20
```

进度报告: 每层 BARRIER 事件时打印进度（"Layer 12/24, cycle 450000"）。

### 验收

- 输出有意义的文字
- 单 token 仿真时间记录并报告（预期 30-60 分钟）
- 可选: 与 HuggingFace generate() 输出对比

## Phase 4: 测试 + 精度验证

### 新增测试

```
compiler/tests/pytest/test_inference_e2e.py:
  - test_tiny_model_e2e:       tiny 编译+仿真+5 token 生成 (< 5 min)
  - test_qwen_single_layer:    Qwen 单层仿真 vs HF forward, cosine > 0.99
  - test_qwen_full_inference:  Qwen 24 层 1 token 生成 (@slow, 过夜)

compiler/tests/pytest/test_program_assembler.py:
  - test_loop_wrapping:        单层指令 → 组装 → 包含 LOOP_START/END
  - test_param_table:          参数表格式正确 (每层 8B)
  - test_barrier_insertion:    组装后包含 BARRIER + SWAP_BUFFER
```

### 精度验证矩阵

| 检查项 | 阈值 | 说明 |
|--------|------|------|
| Tiny 逐层 | cosine > 0.99 | 仿真器 vs numpy 参考 |
| Qwen 单层 | cosine > 0.99 | 仿真器 vs HF 单层 forward |
| Qwen 全量 | 语义合理 | 生成文字有意义（非乱码） |

## 文件清单

### 新增

| 文件 | 用途 |
|------|------|
| `compiler/python/pllu_compiler/backend/program_assembler.py` | 微程序组装器 (单层→多层loop) |
| `scripts/compile_model.py` | 离线编译入口 (编译+组装+导出) |
| `scripts/run_inference.py` | 推理驱动 (token 循环, 充当 RISC-V) |
| `compiler/tests/pytest/test_inference_e2e.py` | 推理 E2E 测试 |
| `compiler/tests/pytest/test_program_assembler.py` | 微程序组装器测试 |

### 修改

| 文件 | 变更 |
|------|------|
| `compiler/python/pllu_compiler/passes/linalg_to_pllu_high.py` | GQA pattern 修复 |
| `compiler/tests/pytest/test_linalg_to_pllu_high.py` | 新 pattern 测试 |
| `compiler/tests/pytest/test_real_model_e2e.py` | xfail → pass |
| `sim/tile.py` | dram_size 参数支持更大值 (验证无 wrap) |

## 风险与缓解

| 风险 | 概率 | 缓解 |
|------|------|------|
| GQA pattern 比预期复杂 | 中 | 先全部 passthrough, 逐步精细化 |
| 微程序组装后指令数超 IRAM 256 限制 | 高 | 单层指令已较多; 需评估是否需分段执行 |
| 24 层 layer_loop 仿真不稳定 | 低 | 先 2 层验证, 渐进扩展 |
| 单 token 仿真超 2 小时 | 中 | progress bar; 可先跑少量层验证 |
| DRAM 地址 wrap (默认 1MB) | 高 | Tile 构造时指定 256MB; 加越界检查 |
| Tile(2,4) Barrier 不兼容 | 低 | 先验证 8-PLLU barrier 行为 |
| Qwen 输出无意义文字 | 低 | FP16 精度足够; 有 bug 则逐层 debug |
| 仿真器 DMA/Barrier 长期运行有隐藏 bug | 中 | tiny 模型先验证, 暴露问题 |

## 依赖

- Python 3.11 (compiler/.venv311/)
- torch-mlir (已安装)
- transformers + tokenizers (已安装)
- Qwen/Qwen2.5-0.5B (HuggingFace, ~1GB 下载)
- 现有仿真器 + 编译器基础设施
