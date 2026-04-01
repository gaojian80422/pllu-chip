# Phase 1-6 验证路线图执行发现

## 日期: 2026-04-01

## 关键发现

### 1. Weight manifest 解决多模型兼容（Phase 3/推理驱动修复）

**问题**: `run_inference.py` 硬编码 Qwen2 权重结构（含 q/k/v bias），SmolLM2/TinyLlama 等无 bias 模型 reshape 崩溃。

**根因**: 导出端（compile_model.py）按 sorted(state_dict.keys()) 通用导出，但导入端按硬编码结构解析。

**修复**: 导出时在 metadata.json 写入 `weight_manifest`（每个 tensor 的 name+shape），导入时按 manifest 解析。同时记录 `dma_projection_order`、`dma_gamma_order`、`dma_bias_order`。

**教训**: 二进制格式必须自描述。"谁导出谁负责描述格式"是通用原则。

### 2. SmolLM2 暴露 PLLU 数据分片硬约束

**现象**: SmolLM2-135M (hidden=576, kv_heads=3) 编译+运行通过，但 PLLU 输出全错（"mingmingming..."）。

**根因**: 
- `local_dim = 576 / 64 = 9`，不是 8 的倍数。MAC 8-wide 阵列在 9 元素分片上映射不对。
- `kv_heads=3` 不整除 64 PLLU，GQA head 分配产生不均匀。

**影响**: 当前 PLLU 架构隐含假设 `hidden_dim % (num_pllus * 8) == 0` 且 `kv_heads % (num_pllus / heads_per_group) == 0`。

**下一步**: 需要在编译器 tile_analysis 或 deploy_gen 中处理非对齐情况（padding 或调整 PLLU 数量）。

### 3. GQA pattern matching 已在之前 session 实现

Phase 3 Task 2 发现 linalg_to_pllu_high 的 GQA support 已完整实现但未提交测试。补充了 12 个专项测试后确认 GQA 2:1 到 7:1 全部工作。

### 4. 编译器 silent fail 三处修复

- `lowering.py`: 未知 op → nop（无警告）→ 加 warnings.warn
- `lowering.py`: 参数解析 ValueError → 默认值（无警告）→ 加 warnings.warn
- `compile_pipeline.py`: 验证 error → print stderr（不中断）→ 改为抛 ValueError

### 5. 形式验证 k-induction 成功

SeqLoopStack `depth ≤ 3` 和 MsgFifo `count ≤ depth` 两个 safety 属性通过 k-induction 获得无界证明。这意味着这两个属性在任意深度下恒成立，不受 BMC 深度限制。

### 6. 已验证模型矩阵

| 模型 | hidden | heads/kv | 编译 | PLLU E2E | CPU 一致 |
|------|--------|----------|------|---------|---------|
| Qwen2.5-0.5B | 896 | 14/2 | ✅ | ✅ | 100% |
| Qwen2.5-0.5B-Instruct | 896 | 14/2 | ✅ | ✅ | 100% |
| TinyLlama-1.1B-Chat | 2048 | 32/4 | ✅ | ✅ | 待验证 |
| SmolLM2-135M-Instruct | 576 | 9/3 | ✅ | ❌ | 0% |

## 数据变化

| 指标 | 开始 | 结束 |
|------|------|------|
| pytest 测试 | 2855 | 2976 |
| 形式验证属性 | 18 BMC | 26 proven (含2 induction) |
| 随机测试域 | 7 | 10 |
| 覆盖率 bins | ~60% | 305/19域 |
| 支持模型 | Qwen2.5 | + TinyLlama, SmolLM2(编译) |
