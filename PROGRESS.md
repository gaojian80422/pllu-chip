# pllu-chip 项目进度

## 当前状态

- 2855 sim+compiler 测试通过
- RTL cocotb 362 测试通过 (11 轮, 45 模块全覆盖)
- **Fused Attention (Online Softmax)**: 突破 8-token 限制，支持任意长度序列
- E2E: Qwen2.5-0.5B-Instruct "你是？" (21 token chat template) CPU vs PLLU **完全一致**
- E2E: Qwen2.5-0.5B "1+1=" CPU vs PLLU 完全一致
- 仿真器性能优化: 15.8x 加速, ~24s/token (vs 原 ~780s)
- FP16 饱和截断: 匹配硬件行为, 防止 inf 雪崩
- V6 验证修复: VEC_OP/LUT_EXEC/REDUCE_OP imm 按无符号范围检查

- **Phase 1 回归基础设施完成**: 4级回归(smoke/nightly/long_run/pre_release)、CoverageDb持久化、CoverPoint/CoverCross建模、失败收集插件、统一回归入口run_regression.py、Verilator覆盖率收集
- **Phase 2 随机验证体系完成**: RandomGen框架、9个域升级/新增(ISA/DMA/L2/Reduce/VEC/LUT/MAC/Barrier/Message/Exception)、覆盖率驱动运行脚本

- **Phase 3 T5+T6 完成**: Llama OnnxImporter 适配 + E2E 编译/仿真测试（19 个新测试）
  - OnnxImporter.detect_model_config() 新增 head_dim_hint 参数解决推断歧义
  - 缩小版 Llama GQA 2:1/4:1 配置编译到 .pllu 通过验证
  - numpy 参考实现（有限输出、确定性、多层稳定性）通过验证
- **Phase 3 编译器功能补全**: 算子审计(29 op 全覆盖)、GQA pattern 12 测试通过、边界维度 46 测试、错误诊断改进(3 类 silent fail 修复)、Llama 缩小版编译+E2E 19 测试通过

- **Phase 4 形式验证扩展**: 属性登记表(26 proven + 6 deferred)、4 个新 SVA 属性(SEQ-L1/DMA-P1/L1-S4/BAR-L1) BMC PASS、2 个 k-induction 无界证明(SeqLoopStack/MsgFifo)、批量运行脚本 run_formal_all.py、12 模块全 PASS、pytest 2976 passed 无回退
- **Phase 5 CDC/RDC+Lint Signoff**: 时钟域映射表、跨域路径清单、Lint/CDC/RDC 检查全 PASS、signoff 报告归档
- **Phase 6 收敛与 FPGA 前验证闭环**: 全量回归 2976 passed/0 failed、nightly 93 passed、功能覆盖 305 bins/19 域全覆盖、signoff 证据包入库（regression/coverage/model_validation/open_issues）、5 个 P2 遗留问题记录在案、FPGA 前验证条件满足

## 下一步（FPGA 方向）

- 修复 OI-COMP-1: 旧 lowering 14-bit imm 溢出
- 实现 OI-COMP-2: CondBranchOp（attention 阶段跳过非活跃 PLLU）
- 修复 OI-RTL-2: GbE 中断 Sync2FF 补充
- DDR PHY 集成 + OI-RTL-1 CDC-1 时序验证
- 大模型（7B+）E2E 测试
