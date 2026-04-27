# Step 104 / RT-FFN-2 — H1' 累加器残留 vs H2' scatter DMA 污染 判定

## 任务

承接 Step 103 (H1 MAC writeback 竞争 RTL 级不成立, Step 74 `seqGrant` guard
已正确应用, 单元级 FP16 MAC + 间歇 DMA bit-exact)。

本 Step 新增 RTL-侧 MAC 内部状态 probe, fullsim 跑完后区分两个残留假设:

- **H1'** 累加器残留 — pc=335 MAC_START FP16 V × attn_weights 开始前,
  `macFp16AccumRegs(0..7)` 应全 0. 若非 0 → 上一个 MAC 的结果未被清零,
  V MAC 结果 = 真实值 + 残留, 恰好可以解释 pc=340 每 lane 0.05-0.3 偏差.
- **H2'** port B scatter DMA 污染 MAC activeBuf 半区 — Step 102 的
  pc=331/338 小 DMA_REQ 是普通 DMA (本地 DMA), 走 port A; `mapAddr(isDma=true)`
  把地址 XOR ~activeBuf → 写非激活半区, 与 MAC 读激活半区物理隔离.
  需要 fullsim 实际看 pc=331/338 的 direction/baseSel 才能排除 "极端情况下
  activeBuf XOR 被绕过".

## 关键 RTL / 编译器对照

**编译器 `_lower_tiled_gemm` (op_lowering.py L866-916)**

```python
mac_imm = _PRECISION_TO_MAC_IMM[FP16]  # = 2
if not is_first_k:
    mac_imm |= (1 << 2)   # accumulate bit
if is_last_k:
    mac_imm |= (1 << 4)   # dequant bit
lo.MacConfigOp.build(mac_imm)
```

`PRECISION_TO_MAC_IMM[FP16] = 2` → `mac_imm = 0b00010 | (accum<<2) | (last<<4)`

**Sequencer `MAC_CONFIG` 解码 (Sequencer.scala L725-730)**

```scala
macModeReg       := d.imm(1 downto 0)
macAccumReg      := d.imm(3 downto 2).orR   // bit[3:2] 非零即续累加
macOutputModeReg := d.imm(4)
```

**PlluUnit 累加器清零 (PlluUnit.scala L594-608)**

```scala
when(macFp16Start) {                          // MAC_START && mode==2 触发
  ...
  when(!seq.io.mac.accum) {                   // accum=0 才清零
    for (i <- 0 until 8) {
      macFp16AccumRegs(i) := B(0, 32 bits)
    }
  }
  macFp16State := MacFp16State.ACT_REQ
}
```

关键观察: 清零发生在 `macFp16Start` 的同一拍 (进入 ACT_REQ). V MAC 是
**独立 MAC** (非 K-tile 累加), 因此编译器 `is_first_k=True` 应该产出
`accum=0`, RTL 清零, `accumRegs = 0` 进入 ACT_REQ.

## probe 设计 (叠加在 Step 102 的 19 点基础上)

新增 3 个 pc (332/333/334) + 扩展读 RTL 特有 MAC 信号:

| pc | 反汇编 | 在此采样 | 新 dump 字段 | 判定 |
|----|---|---|---|---|
| **332** | LOAD_L1 R12, R3, 66 (MAC_CONFIG imm 的 load base) | DMA_REQ (pc=331, 1B) 完成后, MAC_CONFIG 前 | `mac_mode`/`mac_accum`/`mac_outmode` (Sequencer 侧, 上一次 MAC_CONFIG 遗留), `mac_fp16_accum[0..7]`, `mac_pllu_mode`/`mac_pllu_kcount` | baseline 上次 MAC 累加残留 + Sequencer macConfig 状态 |
| **333** | (MAC_CONFIG 后第 1 指令) | MAC_CONFIG 已执行, macModeReg 应变 | 同上 | pc=333 读出的 `mac_mode` 应 = 2 (FP16), `mac_accum` 应 = 0 (V MAC 独立, 非 accum) |
| **334** | MAC_START 前一指令 | Sequencer macConfig 已稳定, PlluUnit.macFp16AccumRegs 尚未被 MAC_START 清零 | 同上 | **H1' 决定性判定点**: 若 `mac_accum=0` 但 `mac_fp16_accum` 任一非 0 → 残留. 此时应关注 pc=335 的 `macFp16Start` 触发时是否会 clear (期望 clear, 但看 fullsim 实际数据) |

### RTL 信号访问路径

Verilator 从 SpinalHDL 展开名称:

- `dut.socCore.plluCluster_1.pllus_0.seq.macModeReg`
- `dut.socCore.plluCluster_1.pllus_0.seq.macAccumReg`
- `dut.socCore.plluCluster_1.pllus_0.seq.macOutputModeReg`
- `dut.socCore.plluCluster_1.pllus_0.macFp16AccumRegs_0` .. `_7`
  (Vec(Reg(Bits(32 bits)), 8) 展开为 _0..\_7)
- `dut.socCore.plluCluster_1.pllus_0.macModeReg` (PlluUnit 内本地副本)
- `dut.socCore.plluCluster_1.pllus_0.macFp16KCountReg`
- `dut.socCore.plluCluster_1.pllus_0.macWriteEnableReg`

probe 函数 `_multi_pc_trace_probe` 已扩展: pc ∈ {332,333,334} 时
三段 try/except 读上述信号, 失败则标记 "N/A". 不影响其他 pc probe.

### H1' / H2' 判定表 (fullsim 完成后填写)

| 观察量 | H1' 累加器残留 | H2' scatter 污染 | 两者都不是 |
|---|---|---|---|
| pc=334 `mac_fp16_accum[0..7]` | **任一非 0** | 全 0 | 全 0 |
| pc=333 `mac_mode` | 2 | 2 | 2 |
| pc=333 `mac_accum` | ? (若=1 编译器 bug; 若=0 但 pc=334 非 0 → RTL clear 时序 bug) | 0 | 0 |
| pc=333 `mac_outmode` | ? (FP16 V MAC 应 = 0) | 0 | 0 |
| pc=340 L1[0] | 显示与 "真实值+上次 MAC 残留" 一致 | 显示污染特征 (某些 lane=0 或 = DMA 数据) | 偏差仍在, 根因是第三假设 |

## H2' 补充 (由 RTL 架构推导, 不需新 probe)

port B scatter 地址映射 `mapAddr(dmaB_addr, isDma=true)` 执行
`physAddr[MSB] := addr[MSB] XOR ~activeBuf`. 意思: 若 `activeBuf=1`,
port B 物理映射到 `addr[MSB]=0` 半区 (非激活). MAC port A `isDma=false`
XOR `activeBuf` → 物理映射到 `addr[MSB]=1`. **天然物理隔离**.

要使 port B 污染 MAC 区, 需同时满足:
1. `activeBuf` swap 恰好在 port B 写入周期发生 (activeBuf 跳变, 已写入的数据
   变成激活半区的一部分). 但 L1SramDualPort L74-76 `when(io.swap) {
   activeBuf := ~activeBuf }` 是寄存器 (下一拍生效), 不会影响本拍写入.
2. dmaB_addr 的 MSB 刻意设成 0 (不做 XOR). 检查 SoC 级 DmaRequestArbiter
   生成 dmaScatterAddr 的路径即可.

若 pc=334 `mac_fp16_accum` 全 0 且 L1[R12 (attn_weights)] / L1[R8 (V)]
字节级 match ref, 则 H2' 也被排除, 需要转向第三假设 (例如 MAC 内部
组合逻辑的 rounding / Fp16Ops.fp16_fma 累加链).

## fullsim 启动

- **命令脚本**: `/tmp/claude-0/step104-launch.sh` (exec make, ensure SID self)
- **启动方式**: `setsid nohup <script> > <log> 2>&1 < /dev/null & disown`
- **启动时间**: 2026-04-20 17:12 UTC
- **PID**:
  - `make` pid 3386, **PPID=1**, **SID=3386** (已 orphan 到 init, 独立 session)
  - `Vtop` pid 3453, PPID=3421 (make -f Makefile results.xml), SID=3386
  - 父链独立, 不受本代理/主代理/claude 进程退出影响
- **预计完成**: 按 Step 102 经验 4:47h, 即约 **2026-04-20 22:00 UTC 前后**
- **日志**: `/tmp/claude-0/step104-fullsim.txt` (fixture 编译阶段进行中)

## 主代理接力命令集 (5h 后执行)

### 1) 检查 Vtop 是否完成 / PASS

```bash
pgrep -af Vtop    # 若为空说明已完成
tail -60 /tmp/claude-0/step104-fullsim.txt
# 关键行:
#   "TESTS=1 PASS=1" (cocotb summary)
#   "wall time" / cycle natural HALT
#   "layer 0 max_diff=..." (期望: 若 H1' 真修前应仍 7.29)
```

### 2) 拉取 pc=332/333/334 新 probe 结果

```bash
grep -E "trace pc=(332|333|334)" /tmp/claude-0/step104-fullsim.txt
# 期待看到:
#   [trace pc=332] Sequencer macConfig: mode=X accum=X outMode=X
#   [trace pc=332] macFp16AccumRegs[0..7] = [...] → (NON-ZERO / zero)
#   [trace pc=332] PlluUnit mac: mode=X kCount=X writeEnable=X
#   (同 333/334)
```

### 3) 对比 pc=340 L1[0] 偏差 (Step 102 已知)

```bash
grep -E "trace pc=340" /tmp/claude-0/step104-fullsim.txt
# 期望仍是 [0.18,-0.35,-0.03,-0.68,0.08,-0.16,0.93,-0.15] vs ref
```

### 4) 判定分支

- **若 pc=334 `mac_fp16_accum` 全 0** → H1' 排除 (与 Step 102/103 单元级
  一致). 需要 Step 105 扩展 probe 看 MAC **中间态** (ACT_REQ/RESP/
  WEIGHT_REQ/RESP) 的累加过程数据.
- **若 pc=334 `mac_fp16_accum` 非 0** 且 `pc=333 mac_accum=0`  → **H1' 确认**:
  RTL clear 条件 (`when(!seq.io.mac.accum)` at `macFp16Start`) 时序问题,
  clear 应发生在 MAC_CONFIG 时 (不是 MAC_START). Step 105 修 RTL:
  `macFp16AccumRegs` clear 提前到 `d.isMacConfig && imm[3:2]=00` 或
  在 MAC_CONFIG 后立即无条件 clear.
- **若 pc=333 `mac_accum=1`** (但应 = 0) → **编译器 bug**: V MAC 被错标成
  续累加. 查 frontend `LowerAttentionPass` 的 V @ attn_weights 是否
  生成了 is_first_k=0.
- **pc=334 `mac_pllu_mode` 与 Sequencer `mac_mode` 不一致** → 说明 MAC_CONFIG
  到 PlluUnit 本地副本有延迟, MAC_START 时错用旧 mode (第三假设).

### 5) 接力写 Step 105

新 `devlog/findings/step105-rt-ffn-2-{h1p|h2p|third}-{confirmed|fix}.md`
根据判定分支展开.

## 约束

- **本 Step 只加 probe, 不改 RTL/编译器**. 判定结果出来前不做实际修复.
- 不 commit, 不 push. (工作区当前含 probe 代码改动 + 本 findings 未入库)

## 文件改动列表

- `test/cocotb_tests/test_model_rtl.py` — `_multi_pc_trace_probe` 的
  `trace_pcs` 默认值追加 332/333/334; 新增 MAC 内部寄存器读取分支
  (pc ∈ {332,333,334} 时 dump `mac_mode`/`mac_accum`/`mac_outmode`/
  `mac_fp16_accum[0..7]`/`mac_pllu_mode`/`mac_pllu_kcount`/`mac_pllu_write_en`)
- `scripts/dump_python_sim_q_mac.py` — TRACE_PCS dict 追加
  `332/333/334: attn_pre_mac_config/attn_post_mac_config/attn_pre_mac_start`
  label (Python sim 只提供 L1/regs 参考, RTL 特有 MAC 内部寄存器不存)
- `devlog/findings/step104-rt-ffn-2-accumulator-vs-scatter.md` — 本 findings
- `/tmp/q_mac_ref.npz` 已重生成 (54 trace points, 含 pc=332/333/334)
- `/tmp/claude-0/step104-fullsim.txt` — fullsim 原始日志 (不入 git)
- `/tmp/claude-0/step104-launch.sh` — setsid+nohup 启动脚本 (不入 git)

## 时间花费

35 分钟: 读 Step 102/103 findings → 审 RTL MAC 路径 (macFp16Start, 清零,
port A/B 路由, MAC_CONFIG 解码, 编译器 mac_imm 生成) → 编写 3 个 probe
(pc=332/333/334, RTL signal 读取分支) → Python sim 重生成 ref.npz →
setsid+nohup 启动 fullsim + 验证独立 SID → 写 findings.
