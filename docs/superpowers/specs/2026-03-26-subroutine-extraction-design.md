# 子程序提取 + 指令压缩设计

## 背景

Qwen 2.5-0.5B 单层编译产出 3025 条指令，IRAM 硬件上限 1024 条。
CALL/RET 指令已在 ISA/仿真/RTL 完整实现（RAS 4 级深度），但编译器未使用。
需要设计子程序提取 pass + 指令压缩策略，将 3025 压到 ≤1024。

## 问题 0: skip_scheduling 修复

`scripts/compile_model.py:648` 硬编码 `skip_scheduling=True`，跳过流水线
hazard NOP 插入。此为调试遗留，ASIC/FPGA target 必须启用。

**修复**: 删除 `skip_scheduling=True`，所有 target 均启用 NOP 插入。
仿真器也需要正确的流水线时序行为，跳过 NOP 是调试遗留。

注意：启用后实际指令数会增加（NOP 插入），子程序提取设计需考虑此因素。

## 设计概览

三层策略叠加：

```
[1] 子程序提取 ─── 将重复指令序列提取为 CALL/RET 子程序
[2] 分支压缩   ─── RMSNorm prescale/softmax 用循环+查表替代多分支展开
[3] NOP 修复   ─── skip_scheduling 按 target 区分
```

预期效果：3025 → ≤1024（含 NOP 开销）

## 第一部分: PlluLow CALL/RET Op 定义

### 新增 Op

在 `compiler/python/pllu/dialects/pllu_low.py` 中新增：

```python
class CallOp:
    OPERATION_NAME = "pllu_low.call"
    @staticmethod
    def build(target_addr):
        """CALL imm — 压入 PC+1 到 RAS，跳转到 target_addr"""

class RetOp:
    OPERATION_NAME = "pllu_low.ret"
    @staticmethod
    def build():
        """RET — 弹出 RAS 栈顶，恢复 PC"""
```

`isa_encoder.py` 已有映射（line 59-60），无需修改。

## 第二部分: 子程序提取 Pass

### 位置

新文件: `compiler/python/pllu_compiler/passes/subroutine_extraction.py`

在编译管线中位于 `op_lowering_pass` 之后、`peephole` 之前：

```
tile_analysis → tile_expansion → dma_insertion → l1_allocation
→ op_lowering → subroutine_extraction → peephole → inst_scheduling
→ regalloc → static_verify → isa_encode
```

### 核心算法

**模板匹配方式**（非通用模式匹配）：

1. 遍历 PlluLow IR 的指令序列
2. 按已知模板标记可提取区域（如 "RMSNorm body", "L2 global reduce"）
3. 相同模板的多个实例合并为一个子程序
4. 替换原位指令为参数设置 + CALL

**关键**: op_lowering 在生成指令时，用特殊标记（MLIR attribute）标注子程序
边界。subroutine_extraction 读取这些标记来识别可提取区域。

### op_lowering 标记方式

在 `_lower_rms_norm` 等函数中，用 attribute 标注子程序区域：

```python
def _lower_rms_norm(op, ip):
    with ip:
        # 参数设置（调用者负责，不进入子程序）
        lo.LoadImmOp.build(11, norm_idx)  # R11 = gamma slot index

        # 标记子程序开始
        marker = lo.NopOp.build()
        marker.attributes["sub.id"] = StringAttr.get("rmsnorm")
        marker.attributes["sub.role"] = StringAttr.get("begin")

        # ... RMSNorm 指令体 ...

        # 标记子程序结束
        end = lo.NopOp.build()
        end.attributes["sub.id"] = StringAttr.get("rmsnorm")
        end.attributes["sub.role"] = StringAttr.get("end")
```

### subroutine_extraction pass 逻辑

```python
def subroutine_extraction_pass(module):
    ops = list(module.body.operations)

    # 1. 扫描标记，收集子程序区域
    regions = find_subroutine_regions(ops)
    #    → [("rmsnorm", [op_start..op_end], first_occurrence_idx), ...]

    # 2. 按 sub.id 分组，验证所有实例指令序列相同
    groups = group_identical_regions(regions)

    # 3. 为每个 group 生成子程序体 + RET
    subroutines = []
    for group_id, instances in groups.items():
        body = instances[0].ops  # 取第一个实例的指令
        subroutines.append(Subroutine(id=group_id, body=body))

    # 4. 替换所有实例为 CALL
    for group_id, instances in groups.items():
        for inst in instances[1:]:  # 第一个实例变成子程序体
            replace_with_call(inst, subroutines[group_id].address)

    # 5. 重排 IRAM: 主程序在前，子程序区在后
    return rewrite_module(module, main_ops, subroutines)
```

### 嵌套子程序

RAS 深度 4，设计使用最多 2 级嵌套（保留 2 级余量）：

```
Level 0 (主程序):
  CALL sub_rmsnorm         ← Level 1
  CALL sub_rmsnorm         ← Level 1 (第二次)
  ...

Level 1 (sub_rmsnorm):
  ... 局部计算 ...
  CALL sub_l2_reduce       ← Level 2 (max 归约)
  ... prescale ...
  CALL sub_l2_reduce       ← Level 2 (sum 归约)
  ... gamma + scale ...
  RET

Level 2 (sub_l2_reduce):
  L2_STORE_V + BARRIER
  64× (LoadImm + L2_LOAD_V)
  reduce 归约树
  RET
```

### 可提取的子程序模板

| 子程序 ID | 来源函数 | 预估指令数 | 出现次数 | 嵌套层级 |
|-----------|---------|-----------|---------|---------|
| `l2_reduce_max` | `_emit_l2_global_reduce(max)` | ~140 | 2 | Level 2 |
| `l2_reduce_sum` | `_emit_l2_global_reduce(sum)` | ~140 | 2 | Level 2 |
| `rmsnorm` | `_lower_rms_norm` | ~200 (含CALL) | 2 | Level 1 |
| `bias_add` | `_lower_bias_add` | ~30 | 3 | Level 1 |

## 第三部分: 分支压缩

### RMSNorm prescale 分支压缩

**当前**: 4 个阈值 × (6 比较 + 16 case 体) = 88 条指令

**优化**: 将 4 个 threshold 和 4 个 scale 存入参数表，用循环遍历：

```
# 将 4 个 threshold/scale 对存入 L1 参数表（编译时写入）
LOAD_IMM R15, 4            # 循环 4 次
LOAD_IMM R14, threshold_table_base
loop:
  LOAD_L1 R7, [R14]        # threshold
  CMP_R R4, R12, R7        # sum < threshold?
  BRANCH_IF R4, found
  ADD_R R14, R14, 1        # next entry
  LOOP_END R15, loop
found:
  LOAD_L1 R4, [R14+4]      # 对应的 scale 值
  ... apply scale ...
```

**预估**: 88 → ~15 条指令，每个 RMSNorm 节省 73 条，2 个 RMSNorm 节省 146 条

### Softmax 分支压缩

**当前**: 8 case × 21 条/case + 分支逻辑 = ~185 条

**优化**: softmax 的 active_lanes 可通过寄存器参数化 VEC_OP 的 lane_mask：

```
# active_lanes 由前序 op 设置到寄存器
# 直接用 active_lanes 构造 lane_mask，无需 8 路分支
REDUCE max, R11, active_lanes
VEC_OP sub, ...
SET_LUT exp
LUT_EXEC
REDUCE sum, R11, active_lanes
SET_LUT reciprocal
LUT_EXEC
VEC_OP scale, ...
```

**前提**: VEC_OP/REDUCE 的 lane_mask 支持寄存器传参（需验证硬件是否支持
运行时 lane_mask，如不支持则保留分支方式）

**保守预估**: 185 → ~25 条（如硬件支持），否则保持现状

## 第四部分: IRAM 预算估算

### 基线 (当前, skip_scheduling=True)

| 组件 | 指令数 |
|------|-------|
| RMSNorm × 2 | ~1700 |
| Attention (softmax + score@V) | ~400 |
| GEMM/BiasAdd/FFN | ~300 |
| 其他 (RoPE, init, loop) | ~200 |
| **合计** | **~2600** (粗估) |

### 优化后预算

| 组件 | 主程序区 | 子程序区 | 说明 |
|------|---------|---------|------|
| RMSNorm × 2 | 4 (2×CALL) | ~200 (body) | sub_rmsnorm 含 2×CALL to reduce |
| L2 reduce | 0 | ~280 (max+sum) | sub_l2_reduce_max + _sum |
| Prescale 分支 | 0 (在 sub 内) | 含在 rmsnorm | 循环替代展开，节省~146 |
| BiasAdd × 3 | 6 (3×CALL) | ~30 | sub_bias_add |
| Softmax | ~25-185 | 0 | 视硬件是否支持 lane_mask |
| Attention | ~300 | 0 | 无重复，保持内联 |
| GEMM/FFN | ~200 | 0 | 大部分用硬件循环 |
| 其他 | ~200 | 0 | init, RoPE, residual |
| **合计** | **~735-895** | **~510** | **总计 ~1245-1405** |

### 风险与缓解

- 如果仍超 1024：可进一步将 attention head-local value 也提取为子程序
- NOP 插入会增加指令数：子程序提取应在 NOP 插入之前执行
- RAS 嵌套深度：设计使用 2 级，保留 2 级余量给未来扩展

## 第五部分: 实现步骤

1. **修复 skip_scheduling** — `compile_model.py` 按 target 区分
2. **新增 PlluLow CallOp/RetOp** — `pllu_low.py`
3. **op_lowering 添加子程序标记** — NOP attribute 标注边界
4. **实现 subroutine_extraction_pass** — 识别标记 → 提取 → CALL 替换
5. **RMSNorm prescale 循环化** — 查表替代 4 路分支
6. **集成到 compile_pipeline** — op_lowering 之后插入新 pass
7. **验证** — Qwen E2E 推理结果不变，指令数 ≤1024

## 验证方案

```bash
# 编译 + 检查指令数
python scripts/compile_model.py --model Qwen/Qwen2.5-0.5B \
    --output /tmp/qwen_sub --target asic
# 应看到: 指令数 ≤1024, 无 V1 error

# 推理验证
python scripts/run_inference.py --model-dir /tmp/qwen_sub \
    --tokenizer Qwen/Qwen2.5-0.5B --prompt "Hello" --max-tokens 1
# 应输出: ","

# 全量测试
python -m pytest compiler/tests/pytest/ sim/test/ -v
```
