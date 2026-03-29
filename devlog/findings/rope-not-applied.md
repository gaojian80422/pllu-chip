# RoPE 未应用 — "床前明"错误输出的根因

## 问题

"床前明" PLLU 输出 "火候"，CPU 参考 "月光"。

## 根因

**RoPE (旋转位置编码) 完全未被应用。**

### 证据

1. **cos_sim 匹配无 RoPE 的 CPU**:
   - cos_sim(PLLU vs CPU_with_RoPE) = 0.9808
   - cos_sim(CPU_with_RoPE vs CPU_without_RoPE) = 0.9829
   - PLLU norm (6.73) ≈ CPU_noRoPE norm (6.72) ≠ CPU_rope norm (6.48)

2. **_try_match_rope 从未匹配**: debug 输出显示 RopeOp 和 _lower_rope 都未被调用。

### 原因链

1. **torch-mlir 导出 Qwen2.5 时，RoPE 用 `math.cos/sin` 内联计算**:
   ```
   linalg.batch_matmul → math.cos → math.sin → truncf → extf → fpowi → addf(reduction)
   ```

2. **`_try_match_rope` 期望预计算乘法模式** (4 mulf + 1 subf + 1 addf):
   ```
   mulf(x1,cos), mulf(x2,sin), subf, mulf(x2,cos), mulf(x1,sin), addf
   ```

3. **模式不匹配**: 第一个特征是 `linalg.batch_matmul` 而非 `linalg.generic{mulf}`，直接跳过。

4. **内联 `math.cos/sin` 被静默丢弃**: PLLU 没有三角函数硬件，这些操作无法编译。

5. **结果**: Q 和 K 向量没有旋转位置编码。pos=0 因 cos(0)=1, sin(0)=0 不受影响，pos>=1 全部错误。

## 影响

- pos=0: 正确（RoPE 是恒等变换）
- pos>=1: 注意力分数无位置信息，24 层误差积累导致输出偏差 5.2+ logit

## 修复方案

**预计算 cos/sin → L2 表查找** (已有基础设施):
- cos/sin 表已由 `rope_gen.py` 生成并存入 .pllu 文件
- `setup_tile()` 已将表写入 L2[0x700000]
- 需要: 修改 linalg_to_pllu_high 或 torch-mlir 导出，用 L2 表查找替代内联 cos/sin

### 深层机制 (第二轮调查)

`_try_match_attention` → `_match_raw_qk_rope_identity_block` 显式匹配
`mulf+negf+mulf+addf × 2` 作为 "identity block" 消费。
`attention_full` 代码生成完全不含 RoPE 操作。

### 修复方案 (已确认可行)

在 `attention_full` 代码生成中插入 RopeOp:
- Q: InputLoadOp(q_head_buf) 后、Q*K^T 前
- K: InputLoadOp(k_head_buf) 后、KV cache store 前

此时每个 PLLU 已有完整 head (64 元素), rotate_half 可本地完成。
`_lower_rope` 重写: L2[rope_base + R2*stride] 加载 cos/sin + VEC 旋转。
