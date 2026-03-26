# pllu-chip 项目进度

## 当前状态

**三个 bug 已修复，子程序提取 + 指令调度全面启用，E2E 中文验证通过**

- Qwen 0.5B E2E 首 token 正确: "Hello" → "," ✓, "你好" → "，" ✓（与 HF 参考一致）
- inst_scheduling 无条件启用（BRANCH 偏移自动修复）
- subroutine_extraction 在新 lowering 管线中启用
- 新管线单层指令数: 2249 条（旧管线 3037 条，减少 26%）
- Prefill: 77309 cycles, Decode: 76569 cycles
- 全量 2222 测试通过

## 下一步

**P1: IRAM 超出 asic 1024 条上限（当前 2249 条）**

- 子程序提取已节省 ~800 条，但距 1024 仍需大幅压缩
- 可能方向: ISA 扩展间接寻址、更多子程序提取、指令融合

## 待解决问题

- P1 IRAM 超出 asic 1024 条上限（当前 2249 条）
- P2 V4 barrier reachability warning

## 已完成

- **IRAM CALL 地址掩码修复**: 扩容到 2^n 对齐，修复 `imm & (IRAM_SIZE-1)` 在非 2^n 时损坏地址
- **层间 RAS 重置**: run_inference.py 层间重置补充 ras.clear()
- **P0 修复: inst_scheduling BRANCH 偏移**: NOP 插入后自动重算 BRANCH/BRANCH_IF 相对偏移，移除 sim 模式跳过
- **P0 修复: subroutine_extraction InsertionPoint bug**: 修复 `InsertionPoint.at_block_end` API 不存在的问题，重新启用子程序提取
- **IRAM 1024 扩容**: 硬件 IRAM 256→1024 + CALL/RET 子程序指令 (ISA/仿真/RTL/编译器)
- **PlluLow CallOp/RetOp**: 编译器方言定义 + ISA encoder 映射
- **子程序提取框架**: subroutine_extraction_pass + call_resolution_pass
- **子程序边界标记**: op_lowering 中 RMSNorm/L2Reduce 标记 (sub.id/sub.role)
- **代码质量重构**: Precision 枚举 / branch_span 动态计数 / _iter_chunks / LoweringContext / magic number 注释 / slot_index 越界检查 / aligned_slice_bytes 共享 / debug 前缀清理
- **E2E 精度验证** — 详见 git log
