# 覆盖率状态摘要

**芯片**: PLLU-T1  
**日期**: 2026-04-01  
**数据来源**: `.coverage_db/coverage.json`

---

## 功能覆盖率汇总

| 覆盖域 | 已覆盖 bins | 说明 |
|--------|------------|------|
| `barrier_mask` | 4 | full/partial/single/timeout 全覆盖 |
| `boundary_value` | 9 | 边界值全覆盖 |
| `dma_alignment` | 4 | 对齐模式全覆盖 |
| `dma_direction` | 20 | L1↔L2↔DRAM 双向全覆盖（含 KV/权重/激活分类） |
| `dma_size` | 4 | tiny/small/medium/large 全覆盖 |
| `error_path` | 38 | 非法指令(13种 opcode)、ECC、OOB、溢出等 |
| `fp16_edge` | 6 | inf/nan/max/min/零/subnormal |
| `interrupt_src` | 32 | 中断源全覆盖 |
| `isa_opcode` | 50 | ISA 44条指令 + 保留 opcode 覆盖 |
| `l2_addr_region` | 4 | L2 地址分区全覆盖 |
| `l2_size` | 4 | L2 传输大小全覆盖 |
| `loop_depth` | 4 | 循环嵌套深度 1-4 层全覆盖 |
| `lut_func` | 6 | SiLU/GELU/ReLU/Reciprocal/Sigmoid/Exp |
| `mac_mode` | 3 | W4A4/W4A8/FP16 全覆盖 |
| `mesh_pair` | 56 | Mesh 8×8 邻居对覆盖 |
| `reduce_op` | 7 | sum/max/argmax/prefix_scan 全覆盖 |
| `reg_pair` | 15 | 寄存器对覆盖 |
| `stall_type` | 25 | Stall 类型全覆盖 |
| `vec_op` | 14 | VEC ALU 14种操作覆盖 |
| **总计** | **305 bins** | **19 个覆盖域** |

---

## Nightly 覆盖率运行结果

```
python -m pytest sim/test/ -m nightly -q --tb=short
```

| 文件 | 测试数 | 覆盖域 |
|------|-------|-------|
| test_barrier_random.py | 3 | barrier_mask |
| test_dma_random.py | 2 | dma_direction/size/alignment |
| test_e2e.py | 3 | isa_opcode/mac_mode/dma_direction |
| test_e2e_attention.py | 2 | fp16_edge/mac_mode |
| test_e2e_backpressure_extended.py | 15 | stall_type/dma_direction |
| test_e2e_extended.py | 29 | mesh_pair/reduce_op/vec_op |
| test_e2e_multi_token.py | 1 | loop_depth/isa_opcode |
| test_e2e_stability_extended.py | 15 | error_path/interrupt_src |
| test_exception_random.py | 4 | error_path |
| test_isa_random.py | 4 | isa_opcode/reg_pair |
| test_l2_random.py | 3 | l2_addr_region/l2_size |
| test_lut_random.py | 2 | lut_func |
| test_mac_random.py | 2 | mac_mode/boundary_value |
| test_message_random.py | 3 | mesh_pair |
| test_reduce_random.py | 1 | reduce_op |
| test_vec_random.py | 4 | vec_op/fp16_edge |
| **合计** | **93** | **全部 19 域** |

*原始输出: `93 passed, 1733 deselected in 1.10s`*

---

## 形式验证属性覆盖

| 状态 | 数量 | 说明 |
|------|------|------|
| proven (BMC) | 22 | 有界模型检验通过 |
| proven (k-induction) | 2 | 无界证明通过 (SeqLoopStack/MsgFifo) |
| proven (Phase 4新增) | 2 | SEQ-L1/L1-S4/DMA-P1/BAR-L1 |
| **deferred** | **6** | SEQ-D1/DMA-L1/BAR-S3/AXI-P1/CDC-D1/RED-D1+RED-S1 |
| **合计** | **32** | 26 proven + 6 deferred |

Deferred 原因: 需要约束环境假设或工具支持无界 liveness 证明，非功能缺陷。

---

## RTL 覆盖率（cocotb）

| 指标 | 数值 |
|------|------|
| cocotb 测试总数 | 362 |
| 测试轮次 | 11 |
| 覆盖模块数 | 45 |
| 失败数 | 0 |

---

## Lint/CDC/RDC Signoff

| 检查项 | 结果 | 说明 |
|--------|------|------|
| Lint (Verilator) | PASS (11 waiver) | DECLFILENAME 结构性误报，已 waiver |
| CDC 分析 | PASS (1 waiver) | PlluFpgaTop 全展开文件工具局限误报 |
| RDC 分析 | PASS | 0 实际违例 |
| 时钟域数 | 3 | clk_core/clk_io/clk_dram |
| CDC 边界数 | 2 | core↔dram, core↔io |
