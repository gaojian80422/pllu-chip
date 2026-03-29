# pllu-chip 项目进度

## 当前状态

**P0 RoPE 双重执行 — 新 RoPE cos/sin 正确，但旧 identity ops 先损坏数据**

- 2266 测试通过
- "床前明": NaN 输出（旧 identity RoPE + 新 RoPE 冲突）

## RoPE 关键发现

### 当前问题
编译后微程序同时包含两套 RoPE 操作:
1. **旧 identity ops**: `_match_raw_qk_rope_identity_block` 消费了特征但 elementwise (mulf/negf/addf 带常量权重 cos=1,sin=0) 仍被编译
2. **新 RoPE ops**: attention_full 插入的 RopeOp (VEC MUL/SUB/ADD 从 L1 cos/sin)

旧 ops 先执行，将 Q/K 乘以常量权重(位于 0x9100 等地址)，新 RoPE 在损坏的数据上操作。

### 修复方案
`_match_raw_qk_rope_identity_block` 应该不仅消费特征还要阻止旧 ops 编译。
或者: 在 attention_full 分支中不需要 _match_raw_qk_rope_identity_block 消费 — 直接用新的 RopeOp 替代所有 RoPE 功能。

## 已完成 (本会话)
- 根因定位: RoPE 未应用 (identity block 消费)
- score*V FP32 升级 + 寄存器冲突修复
- _lower_rope VEC 旋转实现 (数学验证正确)
- cos/sin L1 注入 (值与 CPU 匹配, base=1e6 修复)
- SWAP_BUFFER 双缓冲时序
- rope_theta 存入 metadata
