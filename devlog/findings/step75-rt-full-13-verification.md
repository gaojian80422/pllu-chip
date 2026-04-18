# Step 75: RT-FULL-13 验证 + VEC FP32 路径确认

## 执行内容

### 1. cocotb PlluUnit 验证 — PASS
- test_pllu_unit: 36/36 PASS (Verilator)
- test_pllu_unit_extended: 8/8 PASS
- RT-FULL-13 seqGrant 修复在单元测试中确认有效

### 2. 新增 VEC FP32 (0,1)/(1,1) cocotb 测试 — PASS
- `test_vec_scale_fp16_input_fp32_output`: SCALE (0,1) — max|diff| = 0.0
- `test_vec_add_fp32_input_fp32_output`: ADD (1,1) — max|diff| = 2.38e-07

**关键发现**: VecFp32 WRITE_LO/WRITE_HI 路径完全正确。直接 SRAM 读取确认：
- `vecResultHi` 寄存器值正确
- L1 SRAM word 33 (WRITE_HI 目标) 包含正确 FP32 数据
- 之前的测试误报是因为 `_debug_read_l1_word32` 读取高位 128-bit word 时存在 RMW 地址自增 bug

### 3. 64-PLLU fullSim — attention concat 仍然全零

尽管 VEC FP32 写入路径正确，fullSim attention concat 依然为零。

#### 已确认正确的：
- Q/K/V MAC 投影: 非零数据
- Q remap: nz=22/64
- K remap: nz=22/64
- V remap: nz=8/64
- softmax weight: [1.0, 0, 0, ...] (seq_len=1 正确)
- VEC FP32 (0,1) SCALE 写入
- VEC FP32 (1,1) ADD 写入
- RT-FULL-13 seqGrant 修复

#### 仍然为零的：
- scratch@0x011e (FP32 累加器): nz=0/32
- head0 concat: nonzero=0/64
- 所有 PLLU (pllu0-7) concat: 全零

### 4. 剩余根因假设

**优先假设: DMA V 加载未到达正确 L1 位置**
- attention loop 中 V 通过 DMA 从 L2 加载到 L1[v_dma_slot_base]
- VEC SCALE 从 `_dma_visible_slot(v_dma_slot_base)` 读取
- 如果 DMA 没有实际写入（L2 KV cache 为空或地址错误），V 数据为零
- SCALE: 0 × 1.0 = 0，ACC: 0 + 0 = 0 → 全零输出

**次要假设: RT-FULL-12b (REDUCE FP32) 导致的间接影响**
- attention loop 中 Q·K 点积使用 REDUCE with outputFp32ToL1（未实现）
- REDUCE 结果不写回 L1 → 后续 VEC 操作读到 MUL 向量而非 reduced scalar
- 虽然 softmax 仍正确（因 exp(x-x)=1.0），但可能影响 DMA offset 计算

**需要验证:**
1. 在 fullSim 中添加 V DMA 目标地址探针，确认 DMA 是否实际写入数据
2. 检查 KV cache 写入是否正确（pllu_id % 4 == 0 写入约束）
3. 检查 attention loop 中的 register 值（R7, R9 = K/V offset）

### 5. 根因定位: KV STORE 双缓冲半区不匹配 (RT-FULL-14)

**根因**: 编译器 `_lower_kv_store` 生成的 DMA L1→L2 指令缺少 SWAP_BUFFER。

L1 双缓冲机制: MAC 计算结果写入**计算半区**，DMA 读写访问**DMA 半区**。两者是不同的物理内存。Python sim 验证:
```
activeBuf=0: compute write → DMA read = 全零 (不同半区)
SWAP_BUFFER: DMA read = 正确数据 (半区交换后可见)
```

**影响**: K 和 V 的 KV cache 全部写入零到 L2。Attention loop 从 L2 读回零。

**修复**: 在 `_lower_kv_store` 的 DMA body 中添加 SWAP_BUFFER:
- DMA_REQ 前: `SWAP_BUFFER` (计算结果→DMA 可见)
- DMA_WAIT 后: `SWAP_BUFFER` (恢复原始 activeBuf)
- 仅 writer PLLUs 执行 (在 guard 内部)，非 writer 跳过

验证: sim 1795 passed + compiler 1096 passed (0 regression)。

## 下一步

1. 重新运行 fullSim 验证 KV STORE 修复
2. RT-FULL-12b: 实现 REDUCE FP32 读取 + L1 写回
3. 将测试的 `_read_l1_block_fp32` debug 端口 bug 记录为 P2
