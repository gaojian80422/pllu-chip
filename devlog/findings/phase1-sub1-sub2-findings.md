# Phase 1 Sub1+Sub2 RTL 开发发现

## SpinalHDL 工具链

- SpinalHDL 1.12.0 + Scala 2.12.18 稳定运行
- Verilator 5.020 低于 cocotb 2.0 最低要求 5.036+，**改用 Icarus Verilog 12.0** 作为仿真后端
- cocotb 2.0 API 变更: `dut.signal.value = val` (非 `<=`), `Timer(unit="ns")` (非 `units`)
- Bool 信号读取: `int(dut.signal.value)` (无 `to_unsigned()`)

## FP16 运算

- SpinalHDL `Floating(5,10)` 只是数据容器，**无内建运算**
- VecAlu 中完全手动实现了 FP16 ADD/SUB/MUL（`Fp16Ops.scala`）
- FP16 ADD 归一化用 14-bit 前导零计数 + when/elsewhen 链（SpinalHDL 不支持变量位移）
- 生成的 VecAlu.v 达 434KB，主要是 FP16 运算逻辑

## Sequencer 复杂度

- 最终 ~600 行 Scala → ~5937 行 Verilog
- 2级流水线 Fetch|Decode+Execute，分支 penalty 1 cycle
- SeqRegFile 需要 3 个读端口（src1, src2, dst 用于 VEC_OP/DMA_REQ_2D）
- LOOP_END pop 时直接在 Sequencer 中写 0 到计数器寄存器，而非依赖 LoopStack

## 形式验证

- SymbiYosys + z3: SeqLoopStack 和 MsgFifo 的 BMC 通过
- **Sequencer BMC 超时**: 含 256×32bit IRAM，SMT2 模型 555KB，z3 无法处理
- 需要 boolector/bitwuzla 求解器，或缩小 IRAM 到 16 条目做形式验证专用配置
- 形式断言采用手动 `ifdef FORMAL` 注入（SpinalHDL GenerationFlags.formal 需在组件内调用）

## cocotb 经验

- 纯组合逻辑模块（FeedbackMux/ReduceUnit）用 `Timer(1, unit="ns")` 即可
- 时序模块用 `Clock + RisingEdge`
- 128-bit 信号传递: `int.from_bytes(np.array.tobytes(), 'little')` ↔ `np.frombuffer(int.to_bytes(16, 'little'), dtype=np.float16)`
- SpinalHDL 生成的端口名: `io_` 前缀 + camelCase（如 `io_macStart`）
