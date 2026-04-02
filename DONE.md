# pllu-chip 已完成项目

## SmolLM2 精度修复 + 编译器清理 (2026-04-02)

- **K-tile 寄存器冲突修复**: `_lower_input_load` epilogue 用 R12 存 L2 偏移覆盖 DmaPrefetch step → 改用 R4。SmolLM2 cosine 0.94→0.999996
- **Attention head remap**: bias 可选 + attention_full IR 条件化 BiasAddOp。SmolLM2 cosine 0.27→0.94
- **删除旧 lowering 路径**: lowering.py (978行) + 3 测试文件删除，compile_pipeline 始终走 5-pass pipeline
- **CondBranchOp 实现**: 支持 pllu_active_lt / pllu_mod 条件，生成 CMP_R+BRANCH_IF 序列
- **GbE 中断 Sync2FF**: PlluSocCore 的 gbe_irq_rx/tx 插入 CDC 同步器
- Weight manifest 重构: 导出时写入权重清单，消除硬编码模型结构
- Phase 1-6 验证路线图全部完成

## E2E 验证

- Qwen2.5-0.5B-Instruct 对比验证通过
- "床前明月光" E2E: 4/4 token 匹配
- RoPE / Q*K^T / score*V / SwapBuffer / FP32 累加全链路修复
- Qwen2.5-0.5B-Instruct "1+1=" → CPU vs PLLU 完全一致

## RTL FP32 实现

- Fp16Ops: fp32_mul, fp32_sub, fp32_gt
- VecAlu: FP32 I/O + 8-lane FP32 计算路径 (ADD/SUB/MUL/MAX/MIN/ABS/NEG/SCALE)
- LutUnit: FP32 内部插值 + FP32 范围参数 + FP32 输出
- Sequencer: VEC_OP imm[12:13] + LUT_EXEC imm[8:9] 解码
- PlluUnit: FP32 状态机 + 多周期 L1 读写 + VecAlu/LutUnit 连线
- hardware_spec.md 同步更新
- SpinalHDL 48模块 + 全芯片 Verilog 生成成功

## FP32 仿真/RTL 测试

- test_vec_fp32.py(56), test_lut_fp32.py(31) — 全通过
- test_vec_alu_fp32.py(25), test_lut_unit_fp32.py(9) — 全通过

## 缺陷修复

- LutUnit cocotb: range 端口 FP16(16b) → FP32(32b) 适配
- ReduceUnit cocotb: X/Z 位安全转换 (safe_to_unsigned)
- ReduceUnit cocotb: PREFIX_SUM/SUM 树形归约 vs 线性归约容差修正

## RTL cocotb 扩展测试 (轮1-11, 累计362测试)

- 轮1: VecAlu FP32(25) + LutUnit FP32(9) + ReduceUnit(16) + Mesh(8)
- 轮2: DMA Controller(8) + PriorityQueue(9) + Sequencer(13)
- 轮3: L1 SRAM(8) + MsgFifo(8) + SeqRegFile(9) + SeqLoopStack(8)
- 轮4: FeedbackMux(8) + MacArrayV2(10) + InterruptCtrl(9) + PlluL2Bridge(8)
- 轮5: AsyncFifo(8) + GlobalCtrl(9) + Watchdog(8) + TimerCtrl(8)
- 轮6: GpioCtrl(8) + SpiFlashCtrl(8) + TempAlert(8) + MmioDecoder(7)
- 轮7: DmaRequestArbiter(7) + Axi4ToAxiLite4(8) + RiscvSram(7) + PlluDebugBridge(7)
- 轮8: UartCtrl(8) + L2Sram(8) + BarrierTree(8) + AxiCdcBridge(7)
- 轮9: VecAlu(8) + MsgInterface(8) + AxiInterconnect(8) + AxiLite4SimpleArbiter(7)
- 轮10: LutUnit(8) + SeqIntegration(7) + RiscvSubsystem(7) + PlluCluster(8)
- 轮11: PlluUnit(8) + VecAlu-FP32(8) + LutUnit-FP32(7) + SimTop(7)
- run_cocotb_all.py 注册 45 个新模块（所有可测模块全覆盖）

## sim 扩展测试 (轮12-14, 累计225函数)

- 轮12: test_gemm(15), test_attention(15/19), test_ffn(15/19), test_layernorm(15), test_transformer(15/19)
- 轮13: test_moe(15/20), test_pllu(15/18), test_call_ret(15), test_loader(15), test_input_refresh(15)
- 轮14: test_e2e_attention(15), test_e2e_backpressure(15), test_integration_msg(15), test_fault_injection(15), test_e2e_stability(15)

## compiler 扩展测试 (轮15-17, 累计213函数)

- 轮15: test_regalloc(15), test_isa_encoder(15), test_operator_fusion(15), test_inst_scheduling(15), test_lowering(15+)
- 轮16: test_peephole(15), test_static_verify(15), test_l2_layout(15), test_weight_packer(15), test_lowering_pipeline(15)
- 轮17: test_tile_analysis(15), test_dma_insertion(10), test_l1_layout(15), test_subroutine_extraction(10), test_l1_allocation(10)

## SET_LUT 数据格式升级 (FP16 → FP32 范围参数)

- RTL 已有 FP32 端口，本次同步 sim/compiler/spec
- sim/lut.py: range_min/range_max 存储改为 FP32
- sim/pllu.py: _on_set_lut 读 8B FP32 头部 (原 4B FP16)
- compiler/backend/lut_gen.py: generate_lut_table 返回 FP32 范围参数
- docs/hardware_spec.md: SET_LUT 格式描述更新
- 8 个测试文件 12 处 header 打包同步更新
- 数据格式: 旧 516B (4+512) → 新 520B (8+512), L1 slot 数不变 (33)
