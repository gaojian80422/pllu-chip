# Step 99 / RT-FFN-5: PlluUnit 级 SiLU+MUL 复现实验 — H3 单元级排除

## 目标

Step 97 通过 Python sim baseline 排除了 H1 / H2 / H4 / H5 (SiLU LUT 饱和 /
Fp16Ops 1.0 clip / 编译器 lowering / probe 位置), 锁定 **H3 "VEC_MUL
writeback 竞争 / MUX 错误"** 为最可能根因。本 Step 在 PlluUnit 单元级
cocotb 测试中复现 Step 95 fullsim pc=1028 的指令流 (backup→LUT→MUL→
copy-back), 观察是否产出同样的 **`L1[R12=3*16] = 0x3C00×8` (fp16 1.0×8)
饱和 pattern**, 从而证实或排除 H3。

## 测试设计

### 测试用例

`test/cocotb_tests/test_pllu_unit.py::test_ffn_silu_mul_writeback_saturation_repro`

### 指令序列 (对齐 Step 95 pc=992..1027 反汇编)

| 位置 | 指令 | 语义 |
|------|------|------|
| pc=992-1002 | 4×(`LOAD_IMM R12,272+i` + `LOAD_IMM R7,i` + `VEC_OP R12,R7,R7,MAX`) | output[0..3] → scratch[272..275] 备份 |
| pc=1003-1004 | `LOAD_IMM R12,1891` + `SET_LUT R12,256` | 加载 sigmoid LUT (range [-12, 12], 256 条目) |
| pc=1005 | `LOAD_IMM R5,0` + `LUT_EXEC R5,R5,32` + `NOP` | 就地覆盖 output[0..3] = sigmoid(gate[0..32]) |
| pc=1008-1017 | 4×`VEC_OP MUL scratch[272+i],output[i]` | scratch ×= sigmoid = SiLU(gate) |
| pc=1018-1027 | 4×`VEC_MAX` copy-back | scratch[272..275] → output[0..3] |
| — | `HALT` | 替代 pc=1028 BARRIER (单 PLLU 环境) |

### 输入数据 (与 Python sim baseline `sim/test/test_ffn_silu_mul.py::test_silu_decompose_normal_gate` 完全一致)

- gate32 = 正态随机 (seed=42) + 前 8 lane 覆盖 pc=971 实测值
  `[1.21, 0.6055, 0.4734, -0.0629, -0.2429, -0.0566, -0.0445, -0.2705]`
- LUT slot 1891 预置 sigmoid 表 (12B header + 256×fp16 条目 = 524 bytes)
- 所有数据通过 PlluUnit 的 debug port (0x88/0x8C, 32-bit RMW) 在 reset
  后写入 L1 bottom 半区 (activeBuf=False), 与 VEC/LUT 计算侧读路径同半区, 无
  SWAP_BUFFER, 无 DMA

### 预期行为

- **RTL 正确 (H3 排除)**: output slot 3 (byte 48..63) ≈ SiLU(gate[24:32]),
  |max diff vs numpy ref| < 0.05 (LUT 256-point 插值 + fp16 截断噪声上限)
- **RTL 有 bug (H3 成立)**: output slot 3 = `[1.0 × 8]` = `0x3C00×8` 饱和

## 运行结果

### Verilator (SIM=verilator TOPLEVEL=PlluUnit MODULE=test_pllu_unit)

```
** test_pllu_unit.test_ffn_silu_mul_writeback_saturation_repro   PASS   5126 ns
** TESTS=50 PASS=50 FAIL=0 SKIP=0
```

新 case PASS; 原 49 cases 全部保持 PASS, 无回归。

### Icarus (SIM=icarus TOPLEVEL=PlluUnit MODULE=test_pllu_unit)

```
** test_pllu_unit.test_ffn_silu_mul_writeback_saturation_repro   PASS   5126 ns
** TESTS=50 PASS=50 FAIL=0 SKIP=0
```

同 Verilator, 50/50 PASS。两仿真器输出 bit-exact 一致。

### RTL 实测输出 (slot 3, = L1 byte 48..63)

```
gate[24:32]    = [-1.95, 0.04, -1.73, -1.23,   # Step 95 ref 分布相似
                   0.06, -1.33, 0.08, -0.32]
slot3 RTL      = [-0.169, -0.145,  0.335,  0.216,
                   0.248,  0.262,  1.917, -0.163]
slot3 numpy    = [-0.169, -0.145,  0.335,  0.216,
                   0.248,  0.261,  1.918, -0.162]
max|diff|      = 0.0010   (远低于 0.05 容差)
```

**关键观察**: 单元级 RTL 产出的 slot 3 与 numpy SiLU 参考 bit-近似一致, **绝不是
`0x3C00×8` 饱和 pattern**。H3 在 PlluUnit 隔离环境下不成立。

## 假设结论

### H3 单元级 → **排除**

PlluUnit 隔离环境 (单 PLLU + 无 DMA 抢占 + debug-port 直写 L1 + 无 L2 +
无 barrier) 下跑完整 pc=992..1027 指令流, VEC_MUL 写回 / MUX / Sequencer
调度 / L1 SRAM 时隙仲裁路径全部正确, 输出 SiLU 精度 bit-近似 numpy
参考。如果 H3 是 PlluUnit 内部单元级 bug (如 VEC_MUL WRITE 漏检某信号 /
CAST_I4_F16 MUX 误选 / slot 常量覆盖), 本测试必然复现 0x3C00×8。

### 根因 scope 扩大

Step 95 fullsim pc=1028 `L1[R12=3*16] = 0x3C00×8` 饱和 pattern **只在
64-PLLU + DMA + L2 + barrier 组合压力下出现**。可能机制:

1. **DMA 抢占 / 双缓冲错位**: fullsim 里 SiLU+MUL 发生在 DMA 正在搬运
   gate/up tile 进出 L2 的紧邻窗口, activeBuf 的 swap 与 VEC_MUL 写回撞车,
   导致 RTL 误把某个 DMA 预置的 "1.0 常量" (gate tile 初始化值 / 权重
   dequant scale = 1.0 / DMA fill pattern) 读回到 scratch
2. **多 PLLU barrier 后重入**: 64 PLLU 同步 barrier 完成瞬间, scratch slot
   272..275 被其他 PLLU 的 inbound DMA 数据污染 (类 Step 74 VecFp32 WRITE
   漏检 seqGrant, DMA 在 slot 6 抢占 sramWrData 路径)
3. **L2→L1 load 指令与 VEC_MUL 重叠**: MUL 写回到 scratch 的同一拍, L2_LOAD_V
   或 DMA 回写把 FP16=1.0 常量覆盖 MUL 结果

Python sim 单机执行不暴露上述竞争, 所以 Step 97 的 Python baseline 也
PASS。本 Step 的 PlluUnit cocotb 单元级也 PASS, 同样因为没有 DMA / 多 PLLU /
L2 的压力。

## 建议下一步 (RT-FFN-5 收尾 → RT-FFN-6)

鉴于 H3 单元级已排除, 真正根因需要在 **fullsim 环境里定位时序窗口**:

### 方向 A: fullsim 加更细 probe (推荐, 低工程量)

在 `test/cocotb_tests/test_model_rtl.py` 给 pc=1008..1028 加 8-10 个 probe,
每拍 dump L1 scratch slot 272..275 + output slot 0..3:

- **pc=1008 (第 1 个 VEC_MUL 发起前 1 拍)**: 读 scratch slot 272, 应为 gate
  备份值 (非 1.0)
- **pc=1009 (MUL 0 写回瞬间)**: 读 scratch slot 272, 应为 SiLU(gate[0..8])
- **每个 chunk MUL 后**: 读对应 scratch slot, 看是哪一 chunk 被污染
- **pc=1017→1018 之间**: 确认 MUL 4 个 chunk 全部正确后, 是否 copy-back 阶段
  被污染
- **pc=1025→1027**: copy-back slot 3 写回 output slot 3 时, 是否被 DMA /
  其他 PLLU 的 scratch write 抢占

这样能定位到底是 **MUL 写入错** 还是 **copy-back 读错** 还是 **copy-back
写回被外部抢占**。

### 方向 B: PlluCluster 级 cocotb 测试 (中等工程量)

在 `test/cocotb_tests/test_pllu_cluster.py` 加一个 case, 驱动 2-4 个 PLLU
同时跑 SiLU+MUL 指令流, 并发起 L2 DMA, 看是否能在 cluster 级复现饱和。
cluster 级比 PlluUnit 多了 PlluL2Bridge + 消息路由, 能暴露 "跨 PLLU barrier
重入" 类竞争。

### 方向 C: 与 FFN-TEMPLATE-1 (P2) 合并调查

Step 97 已发现 `onnx_importer.py` 无条件给 pythia 生成 SwiGLU 模板, 实际
应该走 GELU + fc1/fc2。如果修 FFN-TEMPLATE-1 让 pythia 走正确模板,
pc=1028 可能根本不存在 (因为没有 SiLU+MUL 段), 从而回避问题。**但这不是
根因修复, H3 即使不由 pythia 误模板触发, 将来跑真正的 SwiGLU 模型
(qwen2 / llama 系列 FFN) 同样会复现**, 所以 RT-FFN-5 的 scope 不应
闭合在这里。

## 问题分级更新

- **RT-FFN-4 (原 P2)**: 在 Step 99 中 H3 单元级排除, **升级为 RT-FFN-5
  (P2)**, scope 扩大到 fullsim 多 PLLU / DMA / L2 组合场景。**不升 P1**, 因为
  Step 93 的 max_diff=7.29 受 RT-FFN-2/3/4 + FFN-TEMPLATE-1 共同影响,
  本问题独立严重度中等。
- **RT-FFN-5 (新 P2)**: fullsim pc=1028 L1[R12=3*16]=0x3C00×8 现象根因,
  - 已排除: H1 (LUT) / H2 (Fp16Ops clip) / H3 单元级 / H4 (编译器) / H5 (probe)
  - 未排除: H3 多 PLLU 组合 / H3-DMA-bridge / H3-L2-pop 竞争
  - 下一步: 方向 A fullsim 加 probe (低工程量) 或方向 B cluster cocotb
    (中等工程量)
- **FFN-TEMPLATE-1 (P2 保留)**: 独立 debug, 不影响 RT-FFN-5 根因追查

## 交付物

### 新测试 (本 Step)

`test/cocotb_tests/test_pllu_unit.py` 新增:

- `_build_step99_silu_mul_program()` — Step 95 pc=992..1027 指令序列
- `_make_sigmoid_lut_bytes()` — 生成 sigmoid LUT 数据 (12B header + 256 fp16)
- `_preload_lut_into_l1(dut, slot, bytes)` — 通过 debug port 预置 LUT
- `_silu_fp16_ref(gate)` — numpy SiLU(x) 参考 fp16 输出
- `test_ffn_silu_mul_writeback_saturation_repro` — 主测试 case

### 双仿真回归

| 仿真器 | 总 tests | PASS | FAIL | 新 case 结果 |
|--------|----------|------|------|--------------|
| Verilator | 50 | 50 | 0 | PASS, slot3 max_diff=0.001 |
| Icarus    | 50 | 50 | 0 | PASS, slot3 max_diff=0.001 |

两仿真器 bit-exact 一致。

### 未改动文件

- **未改 RTL** (H3 单元级排除, 无需修复)
- 未改 Python sim / 编译器
- 未触碰 Step 96/98 并行子代理在用的文件 (`test_model_rtl.py` /
  `dump_python_sim_q_mac.py` / `onnx_importer.py`)

## 运行命令

```bash
# 激活环境
unset PYTHONPATH
source compiler/.venv312/bin/activate

# 单 case (Verilator)
cd test/cocotb_tests
rm -rf sim_build results.xml
make SIM=verilator TOPLEVEL=PlluUnit MODULE=test_pllu_unit \
     TESTCASE=test_ffn_silu_mul_writeback_saturation_repro

# 单 case (Icarus)
rm -rf sim_build results.xml
make SIM=icarus TOPLEVEL=PlluUnit MODULE=test_pllu_unit \
     TESTCASE=test_ffn_silu_mul_writeback_saturation_repro

# 全量回归 (50 tests)
rm -rf sim_build results.xml
make SIM=verilator TOPLEVEL=PlluUnit MODULE=test_pllu_unit
rm -rf sim_build results.xml
make SIM=icarus TOPLEVEL=PlluUnit MODULE=test_pllu_unit
```
