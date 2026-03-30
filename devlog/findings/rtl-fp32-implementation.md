# RTL VEC/LUT FP32 实现发现

## 日期: 2026-03-30

## 发现 1: 仿真器与 RTL 的 FP32 支持差距

**问题**: 仿真器和编译器已完整实现 VEC/LUT FP32 模式，但 RTL 完全缺失。

| 模块 | 仿真器 | 编译器 | RTL (修改前) |
|------|--------|--------|-------------|
| MAC FP32 累加 | ✅ | ✅ | ✅ |
| Reduce FP32 | ✅ | ✅ | ✅ |
| VEC FP32 模式 | ✅ | ✅ | ❌ |
| LUT FP32 模式 | ✅ | ✅ | ❌ |

编译器生成的 FP32 指令 (imm[12:13] 和 imm[8:9]) 在 RTL 中被静默忽略。

## 发现 2: RTL 数据通路与仿真器模型的根本差异

**仿真器**: VEC 读写 L1 (a_data 和 b_data 都从 L1 读取，结果写回 L1)。
**RTL**: VEC a_data 来自 feedback bus，b_data 来自 L1 macRdData，结果只到 feedback bus。

这意味着 FP32 模式 (256-bit 数据) 不能用 128-bit feedback bus，必须新增 L1 多周期读写路径。FP16 模式两者等价是因为 SET_ROUTE 机制确保 feedback bus 有正确数据。

## 发现 3: L1 时隙调度可复用 MAC 端口

FP32 需要 4 次 128-bit 读取。利用 L1 固定时隙调度 (slot 0/1/2/4 是 macRd)，一个 8 周期轮转可完成全部 4 次读取。写回用 slot 6 的 seqWrVec 通道。

## 发现 4: stallWait 是类型选择器，不是计数器

`stallWait` 是 3-bit 枚举 (0=无, 1=DMA, 2=WAIT_DONE, ..., 6=VEC, 7=LUT)，不是周期计数。Sequencer 在 stall 期间轮询 done 信号退出。FP32 模式不需要改 stallWait 值，只需延迟 done 信号到整个 FP32 周期完成。

## 发现 5: 预存在的 RTL 构建问题

- MacArrayWrapper 缺少 `weightWrRow` 端口转发 (编译失败)
- SeqDecode 的 `isCall`/`isRet` 缺少默认值初始化 (LATCH 警告)
- 这两个 bug 存在于 master 分支，本次一并修复。

## 发现 6: LUT 内部精度提升的简化方案

LUT FP32 升级的关键简化：FP32 归一化后截断为 FP16 来复用现有的 idx/frac 提取逻辑 (那段代码是手写的 FP16 位域解析，200+ 行)。FP16 精度对 0-255 的索引映射足够。精度提升主要来自 FP32 插值 (表条目 fp16_to_fp32 后在 FP32 域做线性插值)。
