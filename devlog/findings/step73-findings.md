# Step 73 — RT-FULL-12 根因: VEC (0,1) 路径不读 L1 + REDUCE 缺 FP32 扩展

## 目标

调查 fullSim attention 输出全零 (RT-FULL-12)。Step 72 已排除 `VEC_OP src1=src2=R5`
(编译器零初始化 trick)，聚焦于 fp32 标量中段路径。

## Phase 1: 定位

1. **Python sim 验证**: ref_hidden_4.npy 全非零 (range [-10.77, 9.59])，确认**微码正确，bug 在 RTL 执行层**。
2. **代码分析**: 阅读 PlluUnit.scala VEC FP32 FSM、L1 地址驱动、数据锁存、VecAlu 接口。

## Bug 1 (主要原因): VEC (input_fp32=0, output_fp32=1) 路径跳过 L1 READ

**位置**: `PlluUnit.scala` vfState FSM

**机制**:
```
isFp32Vec = inputFp32 || outputFp32
当 isFp32Vec=True 进入 vfState 机制:
  - inputFp32=True  → READ (4 word) → COMPUTE → WRITE
  - inputFp32=False → 直接 COMPUTE (跳过 READ!)  ← BUG
```

影响的操作 (attention 微码):
- `mul_imm = _encode_vec_imm("mul", output_fp32=True)` — Q·K 点积
- `scale_to_fp32 = _encode_vec_imm("scale", output_fp32=True)` — V × weight
- `_encode_vec_imm("sub", output_fp32=True)` — 零初始化 (无影响，因 SUB(x,x)=0)

**VecAlu 数据来源 (bug 状态)**:
- `a_data = fbVecIn` (反馈总线上一操作的陈旧结果)
- `b_data = l1Sram.io.macRdData` (上一次 MAC 读端口的陈旧数据)

**致零链**:
1. 在 attention SCALE `V[c] * weight` 之前，最后一次 MAC 读来自 (1,0) downcast
   的 slot 4: `L1[qk_acc_slot+16]` = FP32 高半 = 全零
2. SCALE 广播 `b[lane0] = 0` → 结果 = 0
3. `acc += 0` → acc 保持为 0 → attention output 全零

**修复**: 让 (0,1) 也进入 READ 状态，但只读 2 word (A_Lo at slot 0, B_Lo at slot 1)，
预设 `vfGotAHi=True, vfGotBHi=True` 跳过 Hi 读取。修改地址驱动和数据锁存逻辑。

## Bug 2 (次要): REDUCE 接口缺少 inputFp32 / outputFp32ToL1

**位置**: `SeqInterfaces.scala:ReduceInterface`, `Sequencer.scala`

`_encode_reduce_imm()` 编码 imm[8]=inputFp32, imm[9]=outputFp32ToL1，
但 ReduceInterface 没有这两个字段，Sequencer 只解码 imm[0:7]。

影响:
- `reduce_sum_fp32_to_l1` 编码中的 FP32 读取和 L1 写回在 RTL 完全无效
- REDUCE 始终读 FP16 (1 word)，即使数据是 FP32 (2 word)
- 对 seq_len=1 不直接致零 (weight=score-max 仍为 0)
- **会影响 seq_len>1 (score 错误 → softmax 分布错误)**

**修复**: 接口已添加字段，Sequencer 已解码。ReduceUnit 内部 FP32 读取和 L1 写回
实现推迟到后续 step (需要扩展 ReduceUnit 和 PlluUnit REDUCE FSM)。

## Bug 3 (潜在): LUT FP32 输入只读低 16 位

**位置**: `PlluUnit.scala:390` `lutInputWordReg := l1Sram.io.macRdData(15 downto 0)`

LutUnit `exec_in` 是 16 bit，内部先做 `fp16_to_fp32(exec_in)` 再归一化查表。
当 `inputFp32=True` 时，L1 word 低 32 位是 FP32 值，但代码只读 bits[15:0]
（FP32 低半），当作 FP16 解释。

对 seq_len=1 无影响: exp(0) 正确（FP32(0) 低 16 位 = FP16(0)），exp(very_negative)
近似为 0。但对一般 FP32 输入值会产生错误结果，影响 seq_len>1。

**修复方向**: LUT READ 状态读 32 bit，LutUnit 增加 `input_fp32` 标志，
跳过 FP16→FP32 upcast。

## 验证

- tiny-4 RTL: PASS (78432.00 ns, 48s)
- cocotb 回归: 运行中

## 疑问: 为什么 tiny-4 之前也能 PASS？

tiny-4 使用相同的 fused attention 代码 (ATTENTION_FP32_ACCUM=True)，也有 (0,1)
VEC 操作。但 PASS。分析:
- 零初始化 SUB(x,x)=0 不受影响 (结果恒零)
- MUL Q·K 使用陈旧数据导致 score 错误，但 seq_len=1 时 softmax 恒为 1.0
- V × weight SCALE 的 b_data 来自 macRdData:
  - 陈旧值取决于之前操作序列，tiny-4 的操作时序可能恰好在 macRdData 上留下非零有效数据
  - 或者更可能: **tiny-4 可能是靠巧合 PASS，实际 attention 中间值不正确但最终 hidden 恰好匹配**
  
  这需要后续逐层 attention 输出对比来确认。

## 下一步

1. 等 cocotb 回归完成
2. 运行 fullSim Pythia-70m 单层验证 attention 全零是否修复
3. 实现 Bug 2 REDUCE FP32 扩展 (影响 seq_len>1)
