# pllu-chip 项目进度

## 当前状态

**RTL VEC/LUT FP32 模式实现完成，SpinalHDL 构建通过**

- 2266 测试通过 (sim 1412 + compiler 854)
- Qwen2.5-0.5B-Instruct "1+1=" → CPU vs PLLU 完全一致
- RTL VEC ALU + LUT FP32 数据通路已实现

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

## 下一步

- cocotb RTL 测试: VecAlu FP32 / LutUnit FP32
- 编译器 SET_LUT 数据格式升级 (FP16 → FP32 范围参数打包)
- 性能优化（当前每 token ~780s 仿真时间）
