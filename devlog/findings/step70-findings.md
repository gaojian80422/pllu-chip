# Step 70 — RT-FULL-6 根因闭环: DmaController plluId 跨 pllu 污染

## 目标 & 方法

Step 69 锁定 pc=234 → pc=247 之间 pllu0 L1[0..16] 偏差, 但不知是 LayerNorm
计算错还是 src2 (bias) L1 地址本身错。本 step 把 trace 覆盖扩到 10 个 PC
(pc=10/13/234/235/237/239/240/242/244/247), 每点额外 dump `L1[R12*16..+16]`
(VEC_OP src2 区域), 与 Python sim 同点逐字节比对。

## 结果 (trace4)

**pc=234 (pre-ADD, VEC_OP R5, R5, R12, 0 即将执行)** L1 状态:

```
L1[0]   RTL=[0.2069, -0.2544, -0.0376, -0.1959, 1.0,    -0.1488, -0.0601, -0.0897]
L1[0]   ref=[0.2015, -0.2478, -0.0367, -0.1909, 0.9741, -0.1450, -0.0586, -0.0874]
                                  ^^^ RTL ≈ ref + embed[510][0..8] (小偏差)

L1[R12=2320*16] RTL=[1.0264, 0.9497, 1.1113, 0.9653, 0.9551, 0.9653, 1.1338, 0.9551]
L1[R12=2320*16] ref=[0.0760, -0.0006, -0.0372, 0.4167, -0.0535, 0.2020, 0.0388, 0.1830]
                    ^^^ 完全错位 — ref 是 input_layernorm.bias, RTL 是什么?
```

**L1[R12=2320] 的 RTL 值 `[1.0264, 0.9497, 1.1113, ...]` 在 DRAM 里只有一个
出现位置: `DRAM[0x874920..+16] = pllu15 weight_base + 0`**。

而 pllu15 的 weight_base = `0x874920`, 且该位置的内容正好是
`layers.0.input_layernorm.weight + pllu15_shard_offset` = **pllu15 的 LayerNorm
gamma 分片**。

### 即 pllu0 的 L1[word 2320 物理] 里落着的是 pllu15 的 DRAM 读回数据!

后续验证: post-pc=234 ADD 的 RTL L1[0] = `[1.2334, 0.6953, 1.0732, 0.7695,
1.9551, 0.8164, 1.0732, 0.8652]` 完全等于 `pllu0_pre_ADD + pllu15_gamma`,
FP16 bit-exact。**VEC_OP ADD 本身没有 bug**, 它只是读到了 pllu15 的数据。

## 根因

`DmaController.DmaDescriptor` 的字段是:

```scala
case class DmaDescriptor() extends Bundle {
    val srcOffset, dstAddr, length, baseSel, direction, baseAddr
}
```

**没有 plluId**。而 L1 demux 路由在 `PlluSocCore.scala` 使用的是
`ctrl.io.plluId` (透传自 `arb.io.outPlluId = arb.io.selId` 的**实时** winner):

```scala
ctrl.io.plluId := arb.io.outPlluId.resize(6)
...
val localPlluId = ctrl.io.plluId(log2Up(pllus_per_ch) - 1 downto 0)
for (j <- 0 until pllus_per_ch) {
    plluCluster.io.dmaScatterReq(gi) := ctrl.io.l1Req && (localPlluId === U(j, ...))
}
```

所以当 pllu15 的请求已经入队并正在 DRAM→L1 拷贝时 (DmaController TRANSFER 状态),
如果 pllu0 也发出新的 DMA_REQ, arbiter 的 `selId` 会切换到 pllu0, 而
DmaController 正在写 pllu15 数据的 L1 端口就会被路由到 pllu0 的 L1 端口 B
(scatter)。

**结果**: pllu15 的 gamma/bias/weights 写入 pllu0 的 L1。反向也成立 (pllu0
数据写入其他 pllu), 所以 64-PLLU 并发时**所有 pllu 的 L1 内容都会被
随机污染**。

这是为什么 Step 67 看到 Q/K/V 全都错: 不是单点 MAC bug, 是 DMA 上游 64 路并发
时跨 pllu 数据漏入。

## 修复

给 DmaDescriptor 加 `plluId`, 入队时锁存 `io.plluId` (当时 arbiter winner),
出队后通过新的 output `io.curPlluId` 透传给 PlluSocCore 的 L1 demux 逻辑:

1. `rtl/src/main/scala/pllu/DmaController.scala`:
   - `DmaDescriptor` 新增 `plluId: UInt(6 bits)`
   - 入队 `desc.plluId := io.plluId`
   - 新增 `io.curPlluId = out UInt(6 bits)`
   - 驱动 `io.curPlluId := Mux(state === IDLE, io.plluId, curDesc.plluId)`
2. `rtl/src/main/scala/pllu/soc/PlluSocCore.scala`:
   - 单通道 (numDmaCh < 4) 路径: `val dmaPlluId = dmaController.io.curPlluId`
   - 4 通道 scatter 路径 (每 ch): `val localPlluId = ctrl.io.curPlluId(...)`

## 走过的弯路

1. **误判 1**: Step 67 看到 pllu0 attention Q 投影 `post-q nz=15/64 w0=[37.875,
   0,0,...]`, 先怀疑 MAC FP16 状态机 race — Step 68 用 PlluUnit cocotb
   3 档 (k=1/8/64) 验证 bit-exact, 排除。
2. **误判 2**: Step 69 看到 L1[R8=0x2000+] 全零, 以为是权重 DMA 数据通路
   broken — 其实是**同一根因** (pllu0 的权重数据被 DMA 路由到其他 pllu, pllu0
   自己拿不到)。
3. **验证时踩到 dev harness 对齐 bug**: 第一版 Python sim dump 用了 `pos=4`
   (最后一个 prompt token), 而 RTL fixture 是 `pos=0` (第一个 token),
   比对时 R2 直接显示 mismatch。改回 `pos=0` + first token 后才能对齐比对。
4. **R14 寄存器噪音**: 贯穿所有 trace 点 RTL R14=32768 ref=491520, 初看像真 bug,
   实际是 R13-R15 loop counter ABI 差异 — Python sim 的 LOOP_START 把 counter
   写回 regfile, RTL 用 SeqLoopStack 不写。P3 观察记入 PROGRESS.md。

## 受影响组件

- 所有 DRAM ↔ L1 DMA
- 所有 L2 ↔ L1 DMA (pc=237 类 broadcast load 也受影响, 所幸 Python sim 的 host
  gather/broadcast 是串行的, 实际测试看起来 pc=237 "偶然"没错)
- **只在 64 PLLU 并发下触发** — tiny-4 (4 PLLU) 没触发, 因为 4 个 PLLU 共享
  1 个 DmaController, 且 DMA 请求基本串行, queue race 罕见。fullSim 的
  64 PLLU × 4 通道 DmaController (16 per ch) 是高概率并发场景。

## 下一步 (Step 71)

1. 编译修好的 Scala → 重生成 Verilog → 重新 Verilator 编译 Vtop。
2. 跑 `FULLSIM_MAX_LAYERS=1 test_pythia_70m_single_token`, 验证:
   - pre-Q trace probe 的 L1[R12=2320] 是否等于 ref bias
   - L1[R8=512] 是否有真实 Q 投影权重
   - L1[0] 是否等于 Py ref post-LayerNorm
3. 若 layer 0 过了, 跑 6 层 + `ref_hidden_0.npy` 比对, 验证 fullSim token
   输出等于 Python sim。
4. 若通过, 回归 tiny-4 (确保无回归), 然后提交。
