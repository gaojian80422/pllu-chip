# FP32 算子 IEEE 754 RNE 舍入修复设计

**日期**: 2026-04-17  
**作者**: Claude (RT-FULL-15 Phase 4)  
**相关**: Step 79-81 (Phase 1-3 调查), `devlog/findings/step81-rt-full-15-phase3-findings.md`

## 背景

`rtl/src/main/scala/pllu/Fp16Ops.scala` 自研的 FP32 原语在 pythia-70m fullsim 中暴露 5% 精度损失。Phase 3 定位根因:

1. **`fp32_to_fp16` 过早 FTZ**: 当 fp32 biased exponent e=102 (值在 [2^-25, 2^-24) = (2.98e-8, 5.96e-8)) 时直接 flush 到 0; 正确行为是输出 fp16 subnormal bit 1 = 5.96e-8.
2. **所有 FP32 算子缺 sticky bit**: 仅用 guard bit 做 round-half-up, 未实现 IEEE 754 round-to-nearest-even (RNE).
3. **`fp32_add` 对 subnormal 结果 FTZ**: `final_exp <= 0` 直接归零, 应产出 fp32 subnormal.

实测影响: fullsim layer 0 pllu0 所在 PLLU 正常, 其余 45/64 PLLU 的本地 `REDUCE_OP SUM(x²)` 丢 1-2 ulp fp16 subnormal bit, 累加至 global sum ratio=0.9499, 最终 hidden state max_diff=5.34.

## 目标

1. 让 `Fp16Ops.fp32_to_fp16` / `fp32_add` / `fp32_mul` 符合 IEEE 754 binary32 / binary16 round-to-nearest-even 语义, bit-exact 等于 numpy (`np.float32` 运算 + `.astype(np.float16)` 转换).
2. fullsim layer 0 单层回归: 期望 pc=144 R11 从 1441 → 1517 (match ref), hidden state max_diff 显著下降.
3. 不破坏现有 1795 Python sim tests + cocotb 双仿真 (Verilator+Icarus) 套件.

## 非目标

- 不修 `fp16_add`/`fp16_mul`/`fp16_to_fp32`/`fp32_sub`/`fp32_gt` 的实现 (未观察到 bug; `fp32_sub = fp32_add(a, -b)` 自动受益于 fp32_add 修复; `fp32_gt` 是比较不涉及舍入).
- 不引入外部 Verilog IP (Berkeley HardFloat 等), 保持纯 SpinalHDL.
- 不改变现有算子的周期延迟 (保持组合逻辑, 不加 pipeline 级).

## 设计

### IEEE 754 RNE 核心规则

对任一待舍入结果: 分解为 `[result_bits | G | R | S]`:
- **G (guard)**: 结果 LSB 下一位.
- **R (round)**: 再下一位.
- **S (sticky)**: 剩余所有低位的 OR.

**进位条件**: `round_up = G && (R || S || result_LSB)`.

精确 tie (G=1, R=0, S=0) 时只在 LSB=1 时进位 → round-to-nearest-even.

---

### 模块 1: `fp32_to_fp16` 重写

**输入**: `a: Bits(32)` (fp32 raw).  
**输出**: `Bits(16)` (fp16 raw).

算法:

1. **特殊值短路**: NaN → 0x7E00; Inf → s##11111##0; Zero → s##0.

2. **通用 subnormal + normal 路径统一 RNE**:
   ```
   sig24 = 1 ## m           // 24 bits with implicit 1
   fp16_exp_raw = e - 112   // signed
   
   case:
     fp16_exp_raw >= 31     → overflow to Inf
     fp16_exp_raw in [1, 30] → normal path:
       result_man = sig24[22:13]  (10 bits)
       G = sig24[12]
       R = sig24[11]
       S = sig24[10:0].orR
       result_exp = fp16_exp_raw
     
     fp16_exp_raw in [-9, 0] → subnormal path:
       shift = 1 - fp16_exp_raw  (range 1..10)
       shifted = (sig24 << 3) |>> (shift + 3)  // 保 result+G+R bit 位置
       result_man = shifted[23:14]
       G = shifted[13]
       R = shifted[12]
       S = (shifted[11:0] != 0) OR (被 shift 丢掉的位 OR)
       result_exp = 0
     
     fp16_exp_raw < -9        → all underflow, result_man=0, G=0, R=0,
                                S = sig24.orR (整个有效数成为 sticky)
                                result_exp = 0
   ```

3. **RNE 进位**:
   ```
   round_up = G && (R || S || result_man[0])
   man_plus = result_man + round_up  (11 bits 防溢出)
   man_carry = man_plus[10]
   final_exp = result_exp + man_carry
   final_man = man_carry ? 0 : man_plus[9:0]
   ```

4. **输出合成**:
   ```
   if final_exp >= 31         → s ## 11111 ## 0       (溢出 → Inf)
   elif final_exp == 0        → s ## 00000 ## final_man (subnormal 或 zero)
   elif final_exp > 0         → s ## final_exp[4:0] ## final_man (normal)
   else                       → s ## 0 ## 0           (真正 underflow)
   ```

**关键点**: 
- 唯一舍入发生在第 3 步, 对 normal/subnormal 统一.
- subnormal path 的 shift 量最大到 `1 - (-9) = 10`, sig24 << 3 后总宽 27 bits, shift 后保留 result (10) + G (1) + R (1) + inherent_sticky (12) = 足够.
- 对 fp16_exp_raw < -9 的 "深 underflow" 不再无脑 FTZ, 允许通过 sticky 激活进位产出 bit 1 (例如值 4e-8 → fp16 bit 1).

---

### 模块 2: `fp32_add` 重写

**输入**: `a, b: Bits(32)`. **输出**: `Bits(32)`.

算法:

1. **特殊值短路** (不变): NaN / ±Inf / ±0 / 同号零处理保持.

2. **swap 保证 large_exp >= small_exp** (不变).

3. **对齐保留 GRS**:
   ```
   large_ext = large_man ## 000          (27 bits: 24 mantissa + 3 GRS)
   small_ext = small_man ## 000          (27 bits)
   
   if exp_diff >= 27:
     small_aligned = 0
     sticky_align = small_ext.orR        (全被移出)
   else:
     small_aligned = small_ext |>> exp_diff
     sticky_align = (small_ext & mask_low[exp_diff]).orR  (被移出位 OR)
   
   small_final = small_aligned | sticky_align.resize(27)   // 注入最低位
   ```

4. **加/减** (28 bits 防溢出):
   ```
   man_sum = eff_sub ? (large_ext - small_final) : (large_ext + small_final)
   ```

5. **归一化**: clz48 查 MSB, 右移或左移使最高 1 在 bit[26] (即隐含位位置):
   ```
   msb_pos = 47 - lz
   normalized = man_sum shifted so MSB at bit[26]
   res_exp = large_exp + (msb_pos - 26)
   ```

6. **提取 GRS + RNE**:
   ```
   result_man = normalized[25:3]     (23 bits)
   G = normalized[2]
   R = normalized[1]
   S = normalized[0] | sticky_align   // 原 sticky + 归一化右移新产生的 sticky
   // 注意: 归一化左移不丢位, 不影响 sticky
   round_up = G && (R || S || result_man[0])
   man_plus = result_man + round_up
   man_carry = man_plus[23]
   final_exp = res_exp + man_carry
   final_man = man_carry ? 0 : man_plus[22:0]
   ```

7. **结果合成 (含 fp32 subnormal)**:
   ```
   if final_exp >= 255        → s ## 11111111 ## 0             (Inf)
   elif final_exp >= 1        → s ## final_exp[7:0] ## final_man (normal)
   elif final_exp >= -22      → fp32 subnormal:
     sub_shift = 1 - final_exp
     sub_sig = (1 ## final_man) |>> sub_shift    (24 bits)
     sub_sticky = ((1 ## final_man) & mask).orR
     sub_man = sub_sig[22:0]
     sub_G = sub_sig_below_bit_0 ? ...           // 需再次 RNE
     // 简化: 这层 RNE 在 final_exp 边界 (-22..0) 影响极小, 
     //       单独实现确保 bit-exact IEEE 754
   else                       → s ## 0           (underflow to zero)
   ```

**关键点**:
- 对齐阶段 sticky_align 捕获丢位.
- 归一化左移不会引入新 sticky (已经在 bits 2..0 里).
- subnormal 输出路径新增, 需要二次 RNE. 考虑到 final_exp 接近 0 时基本都是 cancellation (same-mag subtract), 生产中罕见, 但为 bit-exact 必须实现.

---

### 模块 3: `fp32_mul` 重写

**输入**: `a, b: Bits(32)`. **输出**: `Bits(32)`.

算法:

1. **特殊值** (不变): NaN / Inf / Zero.

2. **有效数乘**:
   ```
   a_full = 1 ## a_man           (24 bits)
   b_full = 1 ## b_man           (24 bits)
   product = a_full * b_full     (48 bits)
   res_sign = a_sign ^ b_sign
   res_exp_raw = a_exp + b_exp - 127
   ```

3. **归一化**: product MSB 在 bit[47] 或 bit[46].
   ```
   if product[47]:
     prod_norm = product
     exp_adj = 1
   else:
     prod_norm = product << 1
     exp_adj = 0
   final_exp_raw = res_exp_raw + exp_adj
   ```

4. **提取 GRS + RNE**:
   ```
   result_man = prod_norm[46:24]   (23 bits)
   G = prod_norm[23]
   R = prod_norm[22]
   S = prod_norm[21:0].orR
   round_up = G && (R || S || result_man[0])
   man_plus = result_man + round_up
   man_carry = man_plus[23]
   final_exp = final_exp_raw + man_carry
   final_man = man_carry ? 0 : man_plus[22:0]
   ```

5. **结果合成** (同 fp32_add, 含 subnormal).

---

### 模块 4: 不修改项

- `fp32_sub`: 实现为 `fp32_add(a, -b)`, 自动受益.
- `fp32_gt`: 纯比较, 无舍入, 保持.
- `fp16_add`/`fp16_mul`: 内部已经是 `fp32_to_fp16(fp32_op(fp16_to_fp32(a), fp16_to_fp32(b)))`, 随上层修复自动 bit-exact.
- `fp16_to_fp32`: 扩精度, 不涉及舍入. 保持.

---

## 验证

### 单元测试: 新增 `test/cocotb_tests/test_fp16ops_rne.py`

构造一个 BlackBox wrapper (纯组合逻辑):
```scala
case class Fp16OpsTestHarness() extends Component {
  val io = new Bundle {
    val a32, b32       = in  Bits(32 bits)
    val sum32, prod32  = out Bits(32 bits)
    val a32_to_fp16    = out Bits(16 bits)
  }
  io.sum32        := Fp16Ops.fp32_add(io.a32, io.b32)
  io.prod32       := Fp16Ops.fp32_mul(io.a32, io.b32)
  io.a32_to_fp16  := Fp16Ops.fp32_to_fp16(io.a32)
}
```

Python 侧对 10000+ 样本 bit-exact 验证:
```python
# 覆盖面:
# - 随机 normal fp32
# - 随机 subnormal fp32 (指数 0)
# - 边界: ±0, ±Inf, NaN, 最小/最大 normal, 最小/最大 subnormal
# - RNE tie cases: 精确半分 (mantissa 低位 100...0)
# - Underflow 到 fp16 subnormal 的临界值 (e=102, 103 附近)
# - Overflow 到 Inf

for i in range(N):
    a = random_fp32_sample()
    b = random_fp32_sample()
    rtl_sum  = int(dut.sum32.value)
    rtl_prod = int(dut.prod32.value)
    rtl_f16  = int(dut.a32_to_fp16.value)
    
    ref_sum  = float32_to_bits(np.float32(a_float) + np.float32(b_float))
    ref_prod = float32_to_bits(np.float32(a_float) * np.float32(b_float))
    ref_f16  = fp16_bits(np.float32(a_float).astype(np.float16))
    
    assert rtl_sum == ref_sum,   f"fp32_add bit-exact fail: a={a:x} b={b:x}"
    assert rtl_prod == ref_prod, f"fp32_mul bit-exact fail"
    assert rtl_f16 == ref_f16,   f"fp32_to_fp16 bit-exact fail"
```

NaN 比较允许任何 qNaN 形式 (IEEE 754 允许多种 qNaN bit pattern).

### 回归

1. **cocotb 单模块**: ReduceUnit / VecAlu / LutUnit / MacArrayV2 全部 Verilator + Icarus 跑. 预期 all pass (可能原 test golden value 需更新为新 RNE 结果).
2. **Python sim 非模型全量**: `pytest sim/test/ -v` (1795 tests). 若 fp16_add/mul 相关 golden 值变化需识别是 "RTL 变更好" 还是 "新 bug".
3. **fullsim layer 0**: 重跑 `test_pythia_70m_single_token` FULLSIM_MAX_LAYERS=1, 期望:
   - pc=144 R11 → 1517 (match ref)
   - pc=1219 packed L1 bit-exact ref
   - hidden state max_diff 从 5.34 → < 0.1 (或原 P2/P3 级)

### 性能/时序

新增 sticky OR 链 (最多 22-24 bit OR for fp32) 会让关键路径延长。在 28nm 目标 500MHz 下, 24-bit OR tree ≈ 3-4 门延 (log2(24)), 应可吸收. 若综合报 timing violation, 考虑:
- 把 sticky 计算做成寄存器 (加 1 cycle pipeline) — 需改 ReduceUnit/VecAlu 的状态机
- 或接受 RNE only on critical paths (REDUCE 的 SUM 树), 保留其他路径简化舍入

本 spec 不处理 pipeline 拆分, 假设组合逻辑可收敛. 若综合阶段发现问题, 单独做 timing closure patch.

---

## 风险

1. **Python sim 1795 tests 某些 fp16_* golden 值微变**: 预期少量. 逐一 review, 新 bit pattern 应等于 numpy. 若 golden 是 hand-written 旧值可能需要更新.
2. **cocotb MacArrayV2 / VecAlu fp32 路径测试**: 同上.
3. **综合时序收敛**: sticky OR 链延长 critical path, 28nm 500MHz 可能需要后端 ECO. 优先实现验证正确性, 时序单独处理.
4. **fp32 subnormal 产出增加逻辑复杂度**: `fp32_add` subnormal 边界 (final_exp ∈ [-22, 0]) 二次 RNE 实现繁琐, 需完善测试覆盖.

---

## 交付

1. `rtl/src/main/scala/pllu/Fp16Ops.scala`: 三个函数重写.
2. `test/cocotb_tests/test_fp16ops_rne.py`: 新增 10000+ 样本 bit-exact 测试.
3. `devlog/findings/step82-fp32-rne-fix.md`: 实施记录 + 回归数据 + 精度前后对比.
4. `PROGRESS.md`: RT-FULL-15 从 P1 移至已完成, 记录 Phase 4 完成.
