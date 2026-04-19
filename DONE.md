# pllu-chip 已完成项目

## 64-PLLU fullSim 逐步 bring-up (Step 40–72, 2026-04-16)

- Step 40: 全量验证收口, 主线回到稳定绿态
- Step 41–43: TinyLlama raw short prompt 修复 (subnormal FP16 标量路径)
- Step 44–46: tiny-4 RTL bring-up 基础设施, Python sim vs RTL 事件 trace 对比框架
- Step 47–49: 指令级 trace 对齐, FP16 VEC_OP 写回/subnormal/REDUCE_OP/L2_LOAD_V 补齐
- Step 50–51: SET_LUT 装表通路 + LUT_EXEC 对齐
- Step 52–53: MAC FP16 读算写状态机, MAC_CONFIG 持久锁存
- Step 54–55: lane_mask=0 兼容语义修复, tiny-4 RTL 回归稳定 PASS
- Step 56–57: 64-PLLU fullSim 基础设施 (PlluFullSimTop 705K 行), DMA 4 通道架构设计
- Step 58: L1SramDualPort + 4×DmaController RTL 实现
- Step 59: DMA arbiter bring-up (pending 锁存/outReq 脉冲/L2 DMA 4 通道仲裁)
- Step 60: REDUCE/LUT dispatch 嵌套修复, 64 PLLU 全 HALT
- Step 61: per-PLLU DMA base regs 架构修复
- Step 62: fullSim 测试架构完整对齐 (iramDepth=4096, per-layer driver, BarrierRefreshService)
- Step 63: RT-FULL-7 PlluL2Bridge 组合 selId 路由重写, 64-PLLU 6 层完成
- Step 64–66: DMA 地址双重左移/16-bit 截断修复, srcOffset/dstAddr 扩宽到 20-bit
- Step 67–68: RT-FULL-6 排查 — MAC FP16 排除, 上游 DMA 路由确认
- Step 69–70: RT-FULL-6 上游分叉定位 — L1 LayerNorm 输出错 + Q 权重 DMA 未写入
- Step 71: RT-FULL-6 根因闭环 — DmaDescriptor plluId + 删除 IDLE rescue done
- Step 72: RT-FULL-11 部分修复 — VEC_OP (input_fp32=1, output_fp32=0) 写回路径补全, NaN 消除

### 已修复 fullSim 问题

- RT-FULL-6: DMA plluId 跨 PLLU 路由污染 + DMA_WAIT 提前释放 (Step 71)
- RT-FULL-7: PlluL2Bridge selId 路由 (Step 63)
- RT-FULL-11 (部分): VEC_OP fp32→fp16 写回 (Step 72)

## 稳定回归收口与进度归档 (2026-04-06)

- **Step 36 — Qwen 长 chat 修复**: `rope_theta` 已正确传入 RoPE 表生成，`Qwen2.5-0.5B-Instruct` 长 chat `"What is 1+1?"` 恢复严格 E2E `3/3 token` 对齐。
- **Step 39 — TinyLlama 打通**: 修复 residual half 镜像写入、双 weight window、静态 `dma_base_sel` 传递，以及 attention head buffer 与第二个 weight window 的地址冲突。
- **Step 40 — 全量验证收口**: Python 非模型全量 `2895 passed, 40 skipped, 7 deselected`；模型 E2E 回归矩阵 `7 passed`；RTL cocotb 双仿真 Verilator / Icarus 均 `81/81` 全通过。

### 已验证模型矩阵

- `Qwen2.5-0.5B`: `raw_greedy + float32`，严格 E2E `3/3 token`
- `Qwen2.5-0.5B-Instruct`: 短 prompt 主回归 + 长 chat slow case，严格 E2E `3/3 token`
- `SmolLM2-135M-Instruct`: `raw_greedy + float32`，严格 E2E `3/3 token`
- `SmolLM2-360M-Instruct`: `raw_greedy + float32`，严格 E2E `3/3 token`
- `Pythia-70m`: 默认 `use_parallel_residual=True`，严格 E2E `3/3 token`
- `TinyLlama-1.1B-Chat`: 长 chat prompt `"What is the meaning of life?"`，严格 E2E `3/3 token`

### Pythia-70m 已修复问题链

- fused QKV pattern match
- LayerNorm 窗口吞掉 O projection
- GPT-NeoX fused QKV per-head interleave 拆分
- LayerNorm 后缺 `refresh_dim512`
- LayerNorm 从 O bias / residual add 起匹配
- standalone GELU 结果只留在 scratch
- ActivationOp 后缺 `refresh_dim2048`
- KV head offset `signed16` 溢出
- partial RoPE 表语义与 HF 不一致
- `Reduce SUM(fp32_accum)` 溢出成 `inf/NaN`
- fused attention `score/max/sum_exp` 走 FP16 标量路径
- 默认 parallel residual 语义丢失双分支数据流

- 当前阶段性结论：Qwen2.5 / SmolLM2 / Pythia / TinyLlama 当前已下载模型均恢复 CPU 对齐，主线处于稳定绿态。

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

## 64-PLLU fullSim 收尾 + BUG 清零 (Step 73–101, 2026-04-16 ~ 2026-04-19)

### Step 73–82: fullSim bring-up + FP16 RNE 修复
- Step 73a: LUT header 12B 对齐 + VEC mask=0=0xFF 语义修正 (sim 1792/1795 passed)
- Step 73b: RT-FULL-12 fullSim VEC (0,1) 修复验证 PASS
- Step 74: RT-FULL-13 根因修复 — VecFp32 WRITE 漏检 seqGrant, DMA 抢占 slot 6
- Step 75: KV STORE 双缓冲修复 (DMA 前后插 SWAP_BUFFER)
- Step 76: RT-FULL-14 fullSim 验证 PASS — V DMA nz=8/8, concat 0→11/64
- Step 77: RT-FULL-12b REDUCE FP32 实施 (ReduceUnit FP32 端口 + PlluUnit FSM READ_HI/WRITE_BACK)
- Step 78: RT-FULL-12b fullSim 验证 — FP32 scratch 0→24/32, concat 11→312/512, max_diff=5.34 基线
- Step 79: RT-FULL-15 Phase 1 — 定位 pc=225 + ratio 1.0261 = sqrt(20/19)
- Step 80: RT-FULL-15 Phase 2 — global SUM(x²) L2 归约丢失 ~5% (pc=144 R11 ratio=0.9499)
- Step 81: RT-FULL-15 Phase 3 — Fp16Ops.fp32_add 舍入缺 R/S sticky + cocotb L2 probe bank 地址 sectored
- Step 82: RT-FULL-15 Phase 4 — Fp16Ops IEEE 754 RNE 修复 (fp32_to_fp16/fp32_add/fp32_mul 全重写), pc=144 R11 1441→1517 match ref

### Step 83–101: 系统化 BUG 清零
- Step 83a: RT-FULL-16 关闭 (探针时序 artifact, 非 bug)
- Step 83b: cocotb L2 bank sectored 修正 (TDD, 21 单测), interleaved %32 → (word_idx>>14)&0x1F
- Step 84: test_multiple_lut_ops_get_distinct_addresses 修复 (补 RmsNormOp import + 参数)
- Step 85: Icarus 全量回归 + pythia-70m bank sectored 冒烟 — 72/81 模块 / 688/737 tests
- Step 86: RT-TESTPORT-1 修复 — test_l1_sram_extended io_dbgRdAddr → io_dbgAddr (8/8 → 8/8 PASS)
- Step 87: RT-REG-SHARED 修复 — 5 模块 11 case 跨仿真器同步 RTL 演进 (BarrierTree/DmaArbiter/DmaController/PlluL2Bridge/Sequencer)
- Step 88: RT-ICARUS-XINIT 修复 — ~29 case T 类 (测试侧补驱动 + X→0 掩蔽)
- Step 89: RT-TEST-1 修复 — _debug_read_l1_word32 slot 对齐 (非地址自增, 是采样时序 race)
- Step 90: RT-FIXTURE-1 静态修复 — per-layer ref capture pos_idx len-1 → 0 对齐 RTL init_tile
- Step 91: fullsim 1-layer smoke pending runtime (2:25h kill 未 halt)
- Step 92: RT-HALT-1 关闭 (pc=953-969 合法 FFN K-tile loop) + cocotb probe 加强
- Step 93: pythia-70m 1-layer fullsim HALT + max_diff=7.2871 取值 (Step 78 的 5.34 是 ref 错位巧合抵消的伪指标, RT-FIXTURE-1 关闭)
- Step 94: narrow-loop stuck subroutine 锁死修复 (方向 C: barrier liveness, TDD 6 单测)
- Step 95: RT-FFN-1 FFN probe + fullsim — 11 probe 定位 pc=713 已发散, pc=942 SUM 9× 偏大 (RT-FFN-3), pc=1028 0x3C00×8 饱和 (RT-FFN-4)
- Step 96: attention 后半 probe 设置 + fullsim 启动 (子代理因 token 退出 subprocess 被 kill)
- Step 97: RT-FFN-4 假设排除 (H1/H2/H4/H5 排除, H3 最可能) + FFN-TEMPLATE-1 发现
- Step 98: FFN-TEMPLATE-1 修复 — onnx_importer 架构检测 SwiGLU vs GELU (对 pythia fullsim 无影响, fullsim 走 linalg 路径)
- Step 99: RT-FFN-5 PlluUnit 单元级 H3 排除 — RTL SiLU max|diff|=0.001, 未复现 0x3C00×8, 根因在 64-PLLU+DMA+L2 组合
- Step 100: RT-FFN-6 方向 A attention 后半 + pc=1008..1028 probe 叠加 + nohup detach fullsim (运行中)
- Step 101: RT-REG-TIMEOUT 修复 — run_cocotb_all.py 大模块 timeout 300s → 900s + --timeout/--large-timeout argparse
