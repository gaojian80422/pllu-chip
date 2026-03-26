# pllu-chip 项目进度

## 当前状态

**三个 bug 已修复，E2E 中文验证通过，ISA+Overlay 设计完成待实施**

- Qwen 0.5B E2E 首 token 正确: "Hello" → "," ✓, "你好" → "，" ✓（与 HF 参考一致）
- inst_scheduling 无条件启用（BRANCH 偏移自动修复）
- subroutine_extraction 在新 lowering 管线中启用
- 新管线单层指令数: 2249 条（旧管线 3037 条，减少 26%）
- Prefill: 77309 cycles, Decode: 76569 cycles
- IRAM 默认大小: 4096（从 1024 扩容）
- 全量 2222 测试通过

## 下一步

**实施 ISA 扩展 + Overlay 设计（一起写，分别测+集成测）**

设计文档: `docs/superpowers/specs/2026-03-26-iram-isa-overlay-design.md`

4 条新 ISA 指令:
- `LOAD_L1_R` (0x15): 寄存器间接读 L1, `(R[src1]+R[src2])*2`
- `STORE_L1_R` (0x16): 寄存器间接写 L1
- `LOAD_IMM16` (0x17): 16-bit 立即数加载, imm16 在 bit[21:6]
- `OVERLAY_LOAD` (0x30): L2→IRAM 代码段加载

编译器改动:
- L2 reduce 循环化（702→~15 条，间接寻址）
- l2_reduce_max/sum 合并为 1 个参数化子程序
- LOAD_IMM16 替代 SHL+OR（节省 58 条）
- overlay_split_pass（按 phase 切分程序）

预估: 2249 → ~1300 条（节省 ~950 条）

E2E 验证: "你好" → 2 token [3837, 35946]（"，我"）

## 待解决问题

- RTL Config.scala iramDepth 需同步 1024→4096
- hardware_spec.md Sequencer iram_wr_addr 位宽 10→12
- P2 V4 barrier reachability warning

## 已完成

- **IRAM 4K 扩容**: 仿真器+编译器+测试+hardware_spec 同步更新
- **IRAM CALL 地址掩码修复**: 扩容到 2^n 对齐，修复非 2^n 时 CALL 地址损坏
- **层间 RAS 重置**: run_inference.py 层间重置补充 ras.clear()
- **P0 修复: inst_scheduling BRANCH 偏移**: NOP 插入后自动重算偏移，移除 sim 模式跳过
- **P0 修复: subroutine_extraction InsertionPoint bug**: 重新启用子程序提取
- **IRAM 1024 扩容**: 硬件 IRAM 256→1024 + CALL/RET 子程序指令
- **PlluLow CallOp/RetOp**: 编译器方言定义 + ISA encoder 映射
- **子程序提取框架**: subroutine_extraction_pass + call_resolution_pass
- **子程序边界标记**: op_lowering 中 RMSNorm/L2Reduce 标记
- **代码质量重构**: 详见 git log
- **E2E 精度验证**: 详见 git log
