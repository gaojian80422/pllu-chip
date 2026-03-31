# pllu-chip 项目进度

## 当前状态

**仿真 + RTL 测试大规模扩展完成 (8 轮)**

- 2815 sim+compiler 测试通过 (sim 1748 + compiler 1067)
- RTL cocotb 新增 362 测试 (11 轮累计):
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
- 修复 3 个预存缺陷: LutUnit 端口宽度 + ReduceUnit X/Z 处理 + PREFIX_SUM 容差
- Qwen2.5-0.5B-Instruct "1+1=" → CPU vs PLLU 完全一致

## 已完成

- Qwen2.5-0.5B-Instruct 对比验证通过
- "床前明月光" E2E: 4/4 token 匹配
- RoPE / Q*K^T / score*V / SwapBuffer / FP32 累加全链路修复
- **RTL FP32 实现**:
  - Fp16Ops: fp32_mul, fp32_sub, fp32_gt
  - VecAlu: FP32 I/O + 8-lane FP32 计算路径 (ADD/SUB/MUL/MAX/MIN/ABS/NEG/SCALE)
  - LutUnit: FP32 内部插值 + FP32 范围参数 + FP32 输出
  - Sequencer: VEC_OP imm[12:13] + LUT_EXEC imm[8:9] 解码
  - PlluUnit: FP32 状态机 + 多周期 L1 读写 + VecAlu/LutUnit 连线
  - hardware_spec.md 同步更新
  - SpinalHDL 48模块 + 全芯片 Verilog 生成成功

## 已完成 (本轮测试扩展)

- **FP32 仿真测试**: test_vec_fp32.py(56), test_lut_fp32.py(31) — 全通过
- **FP32 RTL cocotb**: test_vec_alu_fp32.py(25), test_lut_unit_fp32.py(9) — 全通过
- **扩展 RTL cocotb**: test_reduce_unit_extended.py(16), test_mesh_interconnect_extended.py(8) — 全通过
- **缺陷修复**:
  - LutUnit cocotb: range 端口 FP16(16b) → FP32(32b) 适配
  - ReduceUnit cocotb: X/Z 位安全转换 (safe_to_unsigned)
  - ReduceUnit cocotb: PREFIX_SUM/SUM 树形归约 vs 线性归约容差修正
- **轮2 RTL cocotb**: test_dma_controller_extended.py(8), test_priority_queue_extended.py(9), test_sequencer_extended.py(13)
- **轮3 RTL cocotb**: test_l1_sram_extended.py(8), test_msg_fifo_extended.py(8), test_seq_regfile_extended.py(9), test_seq_loopstack_extended.py(8)
- **轮4 RTL cocotb**: test_feedback_mux_extended.py(8), test_mac_array_extended.py(10), test_interrupt_ctrl_extended.py(9), test_pllu_l2_bridge_extended.py(8)
- **轮5 RTL cocotb**: test_async_fifo_extended.py(8), test_global_ctrl_extended.py(9), test_watchdog_extended.py(8), test_timer_ctrl_extended.py(8)
- **轮6 RTL cocotb**: test_gpio_ctrl_extended.py(8), test_spi_flash_ctrl_extended.py(8), test_temp_alert_extended.py(8), test_mmio_decoder_extended.py(7)
- **轮7 RTL cocotb**: test_dma_arbiter_extended.py(7), test_axi4_to_axilite4_extended.py(8), test_riscv_sram_extended.py(7), test_pllu_debug_bridge_extended.py(7)
- **轮8 RTL cocotb**: test_uart_ctrl_extended.py(8), test_l2_sram_extended.py(8), test_barrier_tree_extended.py(8), test_axi_cdc_bridge_extended.py(7)
- **轮9 RTL cocotb**: test_vec_alu_extended.py(8), test_msg_interface_extended.py(8), test_axi_interconnect_extended.py(8), test_axi4_arbiter_extended.py(7)
- **轮10 RTL cocotb**: test_lut_unit_extended.py(8), test_seq_integration_extended.py(7), test_riscv_subsystem_extended.py(7), test_pllu_cluster_extended.py(8)
- **轮11 RTL cocotb**: test_pllu_unit_extended.py(8), test_vec_alu_fp32_extended.py(8), test_lut_unit_fp32_extended.py(7), test_sim_top_extended.py(7)
- run_cocotb_all.py 注册 45 个新模块（所有可测模块全覆盖）
- **轮12 sim 扩展测试**: 5 个 ML 模块 extended 测试 (75 函数/87 items)
  - test_gemm_extended.py(15): MAC 边界/精度 + Tile 全微码 GEMM
  - test_attention_extended.py(15/19): softmax 数值/硬件 attention/online softmax/多PLLU
  - test_ffn_extended.py(15/19): SiLU 激活/MAC 组件/集成 FFN 精度
  - test_layernorm_extended.py(15): numpy 参考/VEC 4步管线/精度边界
  - test_transformer_extended.py(15/19): 组件交互/全参考计算/属性验证
- **轮13 sim 扩展测试**: 5 个模块 extended 测试 (75 函数/83 items)
  - test_moe_extended.py(15/20): 参考模型/sim阶段/L2布局/E2E多配置
  - test_pllu_extended.py(15/18): 计算管线/DMA内存/精度模式/错误处理
  - test_call_ret_extended.py(15): 算术/分支/循环/边界/确定性
  - test_loader_extended.py(15): 多层模型/权重完整性/RoPE/程序段/错误边界
  - test_input_refresh_extended.py(15): 基本gather/数据模式/多维/L2地址/边界
- **轮14 sim 扩展测试**: 5 个 E2E/集成/故障模块 (75 函数/79 items)
  - test_e2e_attention_extended.py(15): QKV投影/attention分数/多头/全链路
  - test_e2e_backpressure_extended.py(15): DMA压力/Barrier压力/L1内存/集成
  - test_integration_msg_extended.py(15): 消息模式/Barrier模式/组合/边界
  - test_fault_injection_extended.py(15): ISA/MAC/VEC/LUT/DMA故障场景
  - test_e2e_stability_extended.py(15): 多token/层深/精度链/全Transformer稳定性
- **轮15 compiler 扩展测试**: 5 个编译器 Pass extended 测试 (86 函数)
  - test_regalloc_extended.py(15): 复杂活跃区间/多约束组合/大程序边界
  - test_isa_encoder_extended.py(15): 算术逻辑指令/边界立即数/特殊编码/大序列
  - test_operator_fusion_extended.py(15): 链式融合/融合阻断/激活变体/边界格式
  - test_inst_scheduling_extended.py(15): 连续控制冒险/数据冒险/安全间隔/报告一致性
  - test_lowering_extended.py(15+): rms_norm展开/DMA方向/attention展开/FFN/复合Transformer
- **轮16 compiler 扩展测试**: 5 个编译器模块 extended 测试 (68 函数)
  - test_peephole_extended.py(15): 多规则交互/常量折叠/强度削减边界/循环边界
  - test_static_verify_extended.py(15): 多error组合/target差异/循环约束/结果结构
  - test_l2_layout_extended.py(15): region完整性/64 PLLU偏移/KV cache多配置/溢出检测
  - test_weight_packer_extended.py(15): FP16多形状/INT4边界/per-channel/精度往返
  - test_lowering_pipeline_extended.py(15): 混合op管线/K分块/分布式M-tiling/精度模式
- **轮17 compiler 扩展测试**: 5 个编译器模块 extended 测试 (59 函数)
  - test_tile_analysis_extended.py(15): 精度变种/极端K维/M分块/属性完整性
  - test_dma_insertion_extended.py(10): K2/K3分块DMA流水/swap_buffer/passthrough
  - test_l1_layout_extended.py(15): K/M分块边界/自定义布局/区域完整性
  - test_subroutine_extraction_extended.py(10): 签名比较/标记识别/重复提取/sentinel
  - test_l1_allocation_extended.py(10): 地址一致性/非gemm分配/自定义布局

## 下一步

- 编译器 SET_LUT 数据格式升级 (FP16 → FP32 范围参数打包)
- 性能优化（当前每 token ~780s 仿真时间）
