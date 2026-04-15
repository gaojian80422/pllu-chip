# Step 69 — RT-FULL-6: pre-Q MAC L1 dump, 上游分叉点定位

## 目标

按 Step 68 收尾计划: 在 fullSim 中 `pllu0` PC=247 (Pythia-70m 第一个
`MAC_START R8, R9, 64` Q 投影) hook 处 dump 整个 L1 + 寄存器, 与 Python sim
同点参考逐字节对比, 判断 RT-FULL-6 是 (a) MAC 上游 DMA 加载错, 还是 (b)
64-PLLU 并发下 L1 端口被抢占。

## 方法

1. 写 `scripts/dump_python_sim_q_mac.py`: 复用 `setup_tile`/`prepare_pllu_l1`,
   走自定义 tick 循环, 在 `pllu0.sequencer.pc == 247` 之前一拍捕获 L1 全镜像
   + R0..R15 + activeBuf, 存为 npz。**关键**: 必须用 `first_tok=token_ids[0]`
   + `position=0`, 与 `prepare_rtl_fixture.py` 的 `prepare_pllu_l1(init_tile,
   model, first_embed, 0)` 完全对齐 (我第一版误用 `last_tok` + `pos=4` 导致整张
   表的 ref 都跑偏, 需注意未来重构 fixture 时统一)。
2. `test_model_rtl.py` 加 `_pre_q_mac_probe` 协程: 监听 `pllu0.seq.pc`, 命中
   `target_pc=247` 时 dump 整 L1 + 16 个 regfile + activeBuf, 与 npz ref 做
   compute-side 字节差异统计 + 关键区域 (R8 weight, R9 activation, L1[0])
   首 8 FP16 打印。Hook 通过 `cocotb.start_soon` 在 `test_pythia_70m_single_token`
   开层前注入。
3. 用 `FULLSIM_MAX_LAYERS=1 PRE_Q_REF_NPZ=/tmp/q_mac_ref.npz` 跑单层。

## 结果

`pllu0 pc=247 ab=1` 命中, 与参考 `ab=1, R2=0, R3=16128, R5=0, R8=512, R9=0,
R12=512` 配齐 (R2 与微码使用相同 position=0 后修正)。

### 寄存器差异

仅 R10、R14:

| reg | RTL | ref | 备注 |
|-----|-----|-----|------|
| R10 | 22194 | 22151 | small diff (43)，scratch reg, 可能 PLLU 分支差异 |
| R14 | 32768 | 491520 | RTL 保留预加载初值, Python sim 在 rmsnorm 子程序循环里被多次写入 |

R14 差异是 **R13-R15 loop counter ABI 差异**: Python sim 的 LOOP_START 把
counter 写回 regfile, RTL 用 SeqLoopStack 不写 regfile。这是历史已知差异,
不直接引起 RT-FULL-6, 但要记入 P3 观察。

### L1 compute-side 字节差异: 9209 / 32768 (28%)

首个差异 byte 在 `0x0000` —— **从 L1 起点开始就不对**。

#### A. R9=0 / L1[0] activation 区域 (16 字节, 全部不同)

```
RTL : [1.2334, 0.6953, 1.0732, 0.7695, 1.9551, 0.8164, 1.0732, 0.8652]
ref : [0.2776, -0.2484, -0.0739, 0.2258, 0.9204, 0.0570, -0.0197, 0.0956]
```

- ref 是 token=510 / pos=0 的 LayerNorm 输出, 符号有正有负, 数值在
  `[-0.92, 0.92]` 范围
- RTL 是 **全部正、范围 0.69~1.96**, 完全不像 LayerNorm 输出
- rel#5 的 host gather 已经先把这串数字从 pllu0 L1[0..16] 收集到 L2,
  pc=237 DMA 再广播回 L1 phys 0x8000+ — 即 RTL 从 LayerNorm 写回时就已经错。

注: RTL `compute_side first8` 在 rel#5 (pc=236, ab=0) 与 pre-Q probe 在
pc=247 (ab=1, 读 phys 0x8000+) 的字面值完全一致 — 说明数据是
`gather → L2 → DMA 广播` 全程透明的, 错的是上游 LayerNorm 自身。

#### B. R8=512 / L1[0x2000+] weight_block (8KB, 全部为 0)

64 × 128B 权重块全部为零。Python sim 同点为典型 gpt_neox W_q FP16 权重
(量级 ±0.02)。

```
RTL k=0  : [0, 0, 0, 0, 0, 0, 0, 0]
ref k=0  : [-0.0202, -0.0152, 0.0039, 0.0050, -0.0113, -0.0147, 0.0063, 0.0011]
ref k=8  : [0.0209, -0.0257, -0.0307, 0.0236, -0.0201, 0.0036, 0.0127, 0.0229]
ref k=63 : [0.0015, -0.0139, -0.0132, -0.0145, 0.0011, -0.0018, -0.0173, 0.0061]
```

- pc=242 `DMA_REQ R7, R8, 512` (size imm=0x0200) 应该把 W_q 从 L2/DRAM 搬到
  L1 logical 0x2000 (= phys 0xA000 因 ab=0 时写 DMA 侧)
- pc=243 DMA_WAIT 已经等过, pc=244 SWAP_BUFFER 已经翻转 ab→1 (compute 侧
  现在落 phys 0xA000)
- 但 phys 0xA000+ 全零 → **W_q 根本没写进来**

## 推断

两条 RTL 路径都已经分叉, 但**最早的分叉点在 LayerNorm 输出**:

- (A) LayerNorm bug 是首因: RTL 的 LayerNorm 没有正确的输入或 (`x - mean) /
  sqrt(var) * gamma + bias`, 写回的是 *看起来像 gamma + bias 一类的常量序列*
  `[1.23, 0.69, 1.07, ...]`。Python sim 同输入产出符号正确的归一化值。
- (B) Q 投影权重 DMA 没把 W_q 从 L2/DRAM 搬到 L1[0x2000]。pc=242 DMA_REQ
  执行了 (有 DMA_WAIT 不会跳, 否则后续也跑不到 pc=247) 但 L1 是零。

(A) 与 (B) 是不是同一根因, 暂时不能确定。两个怀疑方向:

1. **per-PLLU base 寄存器 / DMA arbiter 仍然有 bug**: Step 61 修过 per-PLLU
   base regs, Step 65-66 修过 DMA srcOffset 截断。若 W_q 的 base + window
   计算路径上还有一处旧 truncation 或 base 复用错误, DMA 会从 L2 错地址
   读到全零空洞。
2. **LayerNorm 子程序中 SHL/SHR/CMP_R 的 16-bit 截断或 imm32 解析差异**:
   pc=1086 的 rmsnorm/layernorm 子程序内部用了 LOAD_IMM16 / SHL_R 等做地址
   计算, 与 Python sim 的 `int` 语义可能 16-bit 差异。

## 走过的弯路

1. **fixture 不同导致 ref 全跑偏**: 第一版 `dump_python_sim_q_mac.py` 用
   `last_tok` + `position=4` (因为 Python sim run_inference 默认对 last
   prompt token 做最后 decode), 但 RTL fixture 是 `first_tok` + `position=0`
   (`prepare_rtl_fixture.py:131`)。对比时 R2 直接显示 `RTL=0 ref=4`, 我才
   发现。修正后 R2 一致, 但 L1 仍然不一致 (真 bug)。
2. **iram 长度不一致**: 老 fixture `/tmp/tmpt2jxojgv` 的 `iram.bin` 只有 1024
   word (旧 iramDepth=1024 时代留下), 新 fixture 是 4096 word。我用 dump
   script 的 `--compiled-dir` 复用了老 compiled/ 但跑的还是新 microcode (因为
   compile_hf 又编了一次), 没有触发问题。
3. **fixture per-layer ref 与 RTL 初始 state 不一致**: `prepare_rtl_fixture.py`
   的 Python sim 跑到 pos_idx=4 才做 `capture_per_layer=True`, 但 RTL fixture
   把 init_tile 复位回 pos=0 才 dump 各 PLLU 状态。**也就是说 cocotb 的 per-layer
   hidden state 比对很可能本来就是错位**: RTL 跑 token0/pos0, ref 是 token4/pos4。
   这个未确认, 但应该列入 P2/P3 观察。

## 暂存状态

- `scripts/dump_python_sim_q_mac.py` (新文件, 保留)
- `test/cocotb_tests/test_model_rtl.py`: 新增 `_pre_q_mac_probe` 协程 + 在
  `test_pythia_70m_single_token` 启动前 `cocotb.start_soon`. 保留作为后续
  RT-FULL-6 调试探针。
- 无 RTL 改动
- `/tmp/q_mac_ref.npz`: position=0 的 Python sim 参考 (重要, 后续比对沿用)

## 下一步 (Step 70)

1. **决定优先攻 LayerNorm 还是 weight DMA**:
   - 优先 LayerNorm: 它是首因, 修好后 rel#5 host gather 输入也会变正确,
     避免后续 propagation 噪音。
   - 但 weight DMA 完全 0 这条 *独立于 LayerNorm*: 即使 LayerNorm 对了,
     pc=242 DMA 还是不会写 L1[0x2000]。**得分别独立验证**。
2. LayerNorm 首攻: 在 fullSim 加 pc=233/pc=234 hook (rmsnorm/layernorm 完成
   后立即写 L1[0]), dump pllu0 L1[0..16], 再往前推 pc=10 (REDUCE_OP 算 sum)
   和 CALL 1086 子程序入口, 看哪一步先和 Python sim 分叉。
3. weight DMA 平行验证: 在 fullSim pc=243 DMA_WAIT 后立刻 dump L1[R8*16..],
   确认 DMA 写回是否真的 0。同时 dump pc=242 时 R7 (= L2 src offset) 与
   Python sim 同点 R7 对比, 如果 R7 一致, 说明 DMA 数据通路本身是 broken;
   如果 R7 不一致, 说明上游 (LayerNorm 内部 LOAD_IMM/ADD) 把 R7 算错了 —
   两条 bug 可能是同一根因。
