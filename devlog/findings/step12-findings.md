# Step 12 发现

## P0 新 blocker: broad matcher 已打通 compile，但 runtime 仍按 `64` 路 hidden-shard 执行 attention，和规格里的 `num_heads` 活跃 PLLU 调度不一致

### 证据 1: `K/V cache` 在进入 attention 前就已经是错的

对新编译产物 `/tmp/qwen_func_check17` 做单步探针：

- 到 `pc138`（`q_temp` reload 前）时，`K/V` store 已全部完成
- 此时直接读 L2 KV cache：
  - `cos(sim_k, ref_k_local) ≈ -0.009`
  - `cos(sim_v, ref_v_local) ≈ -0.001`
  - `max_abs` 都在 `1e2` 量级

也就是说，当前 attention 误差已经不需要等到 `qk/softmax/value` 才暴露，**K/V 写入进 L2 的那一刻就已经错了**。

### 证据 2: 当前 microprogram 对 attention 仍按 `64` 路 hidden shard 在运行

反汇编可见：

1. `q_temp` store / reload 只有 `32B`
   - 对应 `896 / 64 = 14` 个 FP16 本地输出（16B 对齐后 `32B`）
2. 但紧接着 `qk` dynamic gemm 仍是 `k=64`
   - `MAC_START ... imm=8`
   - 语义上要求完整 `64` 维 head 向量

这两件事不能同时为真：

- 如果当前程序真的按 `64` 路 hidden shard 分配 `q_proj`
- 那么单个 PLLU 手里只有 `14` 维 `Q`
- 就不可能直接喂给 `head_dim=64` 的 `qk`

所以 broad matcher 这轮虽然把 `Q` 的 live-range 保住了，但**保住的是 14 维 local shard，不是 attention 真正需要的 64 维 head-local tensor**。

### 证据 3: `kv_store` 本身也仍沿用“同一条全局 head offset + full vector size”的旧假设

当前 lowering / 参数表仍有两个关键旧假设：

1. `layer_params.bin` 对所有 PLLU 写的是同一份 `KV_K_HEAD_OFFSET / KV_V_HEAD_OFFSET`
2. broad matcher 生成的 `kv_store` size 仍是 `kv_dim * 2 = 256B`

实际运行时看到的 ISA 也对应这一点：

- `pc114` / `pc135` 的 `kv_store` DMA 都是 `16 units = 256B`
- 但在当前 `64` 路 hidden shard 下，每个 PLLU 的 `k/v` 本地输出只有 `2` 个 FP16（`4B`）

所以现在不是简单“某个 PLLU 写偏 1 个 head”，而是：

- **写入粒度**就和本地 shard 粒度不匹配
- **head offset** 也不是 per-PLLU / per-head 调度出来的

## 结论

这一步说明 broad matcher 之后的主 blocker 已经升级为**attention 调度层级不对齐**，而不再是单个 pass 的局部 bug：

- 编译侧现在能把整段 attention 编出来
- 但运行时仍按 `64` 路 hidden shard 去执行 attention
- 而规格/设计文档里 attention 本来就假定：
  - **只有 `num_heads` 个 PLLU 活跃**
  - 通过 `CondBranchOp` 跳过非活跃 PLLU

当前 runtime / 新 lowering 并没有真正实现这条调度假设。

## 下一步

下一轮不应继续在 `kv_store` 上堆局部补丁，而应按正确层级修：

1. attention 阶段的 active PLLU 调度
   - 对齐规格里的 `num_heads` 活跃 PLLU 模式
2. 让 tiling / packed weights / bias slice / 参数表 一起服从这套 attention-phase 调度
3. 只有在这一步对齐后，再判断是否还需要继续修：
   - dynamic softmax `length_symbolic`
   - KV cache store/load 细节
   - `RMSNorm` global 统计
