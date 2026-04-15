# Step 72 — RT-FULL-11 first attempt: VEC_OP (input_fp32=1, output_fp32=0) 写回路径修复

## 目标

Step 71 fix4 跑 fullSim Pythia-70m 单层后, layer 0 attention concat 阶段
出现交替 NaN 模式 (head0 word0=zeros, word1=nan, word2=zeros, word3=nan, ...),
softmax scale[0]=nan, FFN 区域 hang。本 step 调查这个 RT-FULL-11 新问题。

## 调查

### 静态分析: VEC_OP imm 解码

阅读 attention 微码 (pc 425-700) 发现 8 条 VEC_OP 用 `imm=0x1004` (4100):
```
656: VEC_OP R12, R12, R12, 4100   # MAX, all lanes, input_fp32=1, output_fp32=0
660, 664, 668, 672, 676, 680, 684: 同样
```

这是**FP32→FP16 in-place 降精度**: 读 8 个 fp32 (2 个 L1 word), MAX 自身,
输出 8 个 fp16 (1 个 L1 word) 写回到同一地址。

另外还有 2 条相似 (lane_mask=1 标量版本) 在 pc=579/636: `imm=0x1014`。

### Bug: PlluUnit FSM 这条路径无写回

`PlluUnit.scala::VecFp32State.COMPUTE` 完成时:

```scala
when(vfOutputFp32) {
    vfState := VecFp32State.WRITE_LO   // FP32 输出: 写 2 个 word
} .otherwise {
    vfState := VecFp32State.IDLE       // <-- BUG: (input_fp32=1, output_fp32=0) 直接回 IDLE
}
```

而:

```scala
when(vecAlu.io.done && !isFp32Vec) {
    vecFp16WritePending := True   // 普通 FP16 路径
}
// 注意 isFp32Vec = inputFp32 || outputFp32, 我们的 (1,0) 走的是 FP32 路径
// 所以这里也不触发
```

**结果**: VEC_OP `(1,0)` 完成计算后 `vecResultLo` 持有 8 个 fp16 结果, 但
状态机直接回 IDLE, **没有任何写回触发**。L1[dst] 保持 stale (downcast 之前
的 fp32 字节, 被后续 FP16 op 误读为 garbage)。

Step 67 误判 1 已经发现过这个 bug (`devlog/findings/step67-findings.md` 误判
1 部分), 当时尝试修复后 fullSim 反而更糟 — 现在明白原因: 当时还没修 RT-FULL-6
(DMA cross-pllu 污染), 数据本身就乱, 修这个写回会暴露其他错误。Step 71 修完
RT-FULL-6 后, 这条路径必须修。

## 修复

`rtl/src/main/scala/pllu/PlluUnit.scala`:

```scala
is(VecFp32State.COMPUTE) {
    when(vecAlu.io.done) {
        vecResultLo := vecAlu.io.result
        vecResultHi := vecAlu.io.result_hi
        when(vfOutputFp32) {
            vfState := VecFp32State.WRITE_LO
        } .elsewhen(vfInputFp32) {
            // RT-FULL-11 修复: (1,0) FP32→FP16 downcast 也要写回, 8 fp16 = 1 word
            vfState := VecFp32State.WRITE_LO
        } .otherwise {
            vfState := VecFp32State.IDLE
        }
    }
}
is(VecFp32State.WRITE_LO) {
    when(l1Sram.io.slotCounter === 6 && ...) {
        when(vfOutputFp32) {
            vfState := VecFp32State.WRITE_HI    // FP32 输出: 还要写 HI
        } .otherwise {
            vfState := VecFp32State.IDLE        // FP16 输出: 1 个 word 写完即返
        }
    }
}
```

复用 WRITE_LO 状态 (已经把 vecResultLo 写到 vfOutAddr), 只是在 fp16 输出模式下
不进 WRITE_HI 直接回 IDLE。

## 验证

### tiny-4 回归: PASS
```
test_pllu_cluster_model.test_tiny_single_token_matches_python_sim PASS
78432.00 ns, 40 s
```
无回退。

### fullSim Pythia-70m 单层

**改善**:
- attention concat NaN 模式**完全消除**: 从 `[0,0,...nan,nan,...0,0,nan,nan]`
  交替, 变成 `[0,0,...,0,0,...,0,0]` 全零
- softmax scale[0] 从 `nan` 变成 `1.0` (这是 seq_len=1 时正确的归一化值)
- 运行不再因 NaN 卡死, sim 推进到 cycle 250000+ 进入 FFN 区域 (Step 71 fix4
  在 attention 区域就 hang 了)

**仍然不对**:
- attention concat output: pllu0..7 head0 全为 `[0, 0, ...0]`, nz=0/64
  应该是 V[0] (因 seq_len=1, softmax weight=1.0, output = V[0])
- post-V dump 显示 `pllu0 head0 V = [-0.0053, 0.0384, 0.0123, ...]`, **存在非零**
- 但 SCALE × FP32→FP16 downcast 流过来后变 0

**推测**: pc=656 的 fp32 输入 (words 286-287 fp32 = attention scores) 在我修复
前是 stale 字节, 被读为 nan; 修复后这些 fp32 数据被正确 downcast 但**本身
就是 0** — 表示 attention scoring loop (pc=425-495) 还有 bug, 没产生有效 scores。

具体来说: 用 `dst=src1=src2` 模式调用 SUB/MUL 时, 如 `VEC_OP R4=286, R5=0,
R5=0, 8193` (SUB), 实际语义是 `L1[word 0 fp32] - L1[word 0 fp32] = 0`, 写到
word 286 fp32。所有 8 个 SUB 都自我相减得 0, 然后后续 MUL 也是 0×x=0, 最终
softmax LUT 输入是 0, 输出 1/N, 然后 ×V 写 fp16 也是 0。

需要更深入查 attention scoring 的实际语义 (软件应该是 `VEC_OP R4, R_q, R_k`
而不是 `VEC_OP R4, R_5, R_5`), 怀疑微码生成器把 src1/src2 都用了 R5 (固定为
0 的特殊寄存器), 而不是真正的 Q/K 偏移寄存器。

## 走过的弯路

1. **Step 67 误判 1 重新出现**: 我在 step 71 前期间也忽略了 step 67 的笔记,
   直到这次再次通过反汇编 + FSM 阅读发现同一个 (1,0) 路径无写回。**lesson**:
   commit message + findings 必须明确写出"为什么当时回退", 否则下次重新发现
   会浪费时间。
2. **以为 NaN 一定来自 softmax FP16 溢出**: 实际是 stale L1 字节被读为
   FP16 garbage, 不是 exp/scale 计算的数学溢出。**lesson**: 看 NaN 不要只想
   "数学 NaN", 也要想 "未初始化内存被错误解释"。

## 下一步 (Step 73)

1. ✅ **提交 Step 72 修复** (commit e13c7ee7): NaN 消除 + tiny-4 回归绿 + 3 个 PlluUnit
   单元测试 (commit 9877f435) bit-exact 验证 VEC_OP (1,0) downcast 路径。
2. **RT-FULL-12 (新)**: attention scoring 输出全 0 调查。已澄清 `VEC_OP src1=src2=R5` 是
   compiler 故意用 self-SUB(R5=0) 来归零 fp32 槽位的初始化 trick (`zero_fp32_1lane` =
   `_encode_vec_imm("sub", active_lanes=1, output_fp32=True)`), 不是 bug。真正的零
   一定是来自:
   - (a) 1-iter loop 内 exp(weight=score-new_max=0) LUT 返回 0 而不是 1
   - (b) f32→f16 downcast 内某个值实际就是 0 (上游问题)
   - (c) 某个 SCALE 或 MUL 路径有 race
   下一步: 在 fullSim 加 attention 中段 trace, dump max_fp32_slot / qk_acc_slot /
   sum_exp_fp32_slot / out_acc_base 各 fp32 标量, 找首次为 0 的位置。
3. RT-FULL-11 残留: pc=234 L1[0] 还有 ~0.5% embed×gamma 残差, 单独跟踪。
