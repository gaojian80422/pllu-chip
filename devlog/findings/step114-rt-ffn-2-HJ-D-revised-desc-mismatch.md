---
name: Step 114 RT-FFN-2 HJ-D 修正 — desc src mismatch, 不是 bus race
description: 静态审 L2Sram readSync 时序无 race; ctrl 0 处理的 desc src=0x020000 不是 pc=324 期望的 src=0, 真正 bug 在编译器/DmaArbiter
type: project
---

# Step 114 / RT-FFN-2 — HJ-D 修正: ctrl 0 处理的 desc src ≠ pc=324 的 src=0

## 任务

Step 113 finding 写"DMA L2 read 总线 race"是误读 probe 输出. Step 114 静态
审 L2Sram readSync 时序 + 重读 Step 113 trace, 修正根因.

## 静态审: L2Sram readSync 没 race

**`L2Sram.scala:148`** mem.readSync 是 1-cycle latency.

**多 bank** (`L2Sram.scala:200`):
```scala
val dmaRdBankIdx = RegNext(toBankIdx(io.dmaAddr)) init(0)
```

dmaRdBankIdx 锁存 cycle X 的 bank idx, cycle X+1 用来选 rdData. 即:
- cycle X: io.dmaAddr=A, sramAddr 锁存 (dmaGrant 触发), readSync 接收 sramAddr
- cycle X+1: dmaRdBankIdx = bank of A. io.dmaRdData = banks(bank of A).rdData = readSync 输出 = L2[A] data ✓

**没有 race**. ctrl 在 cycle X+1 WAIT_DATA 锁存 readDataBuf = L2[ctrl 自己 addr 在 cycle X 时] data.

## 重读 Step 113 trace 错误

**probe label**: `l2bus[addr=0x0000a0]=[-0.0665, ...]` 把 cycle Y 当前的 io.dmaAddr (selected addr) 与 io.dmaRdData (上一拍 readSync 结果, 反映 cycle Y-1 selected addr) **拼在同一行**, 误导.

实际 cycle Y io.dmaRdData 反映**cycle Y-1 时**的 selected addr 的 L2 data. 不是 cycle Y addr 的 data.

所以 ctrl 0 在 WAIT_DATA cycle 锁存的 readDataBuf 实际 = ctrl 0 自己 addr 在 grant cycle 的 L2 data. **正确**.

## 真正 bug 锁定: ctrl 0 处理的 desc src=0x020000, 不是 pc=324 的 src=0

Step 113 v3 trace 显示:
- ctrl 0 (dmaController_4) 在 V MAC region (cycle ~110k) 处理的 desc.l2AddrReg 一直是 `0x020000`
- 早期 (pc=240..244) 处理 desc 时 l2addr=0x000400 → 0x000000 → 0x000010 ...
- pc=320 (V MAC entry SWAP 后) ctrl 0 l2addr=0x0f18a0 (ATTN_HEADBUF region)
- pc=324 后 ctrl 0 l2addr=0x020000

**期望**: pc=324 DMA_REQ R12, R9, 11328 (R12=0 by LOAD_IMM at pc=323) 应让 ctrl 0 desc.srcOffset=0. **实际 desc.srcOffset=0x020000**.

bug 不是 race, 是 **ctrl 0 接收的 desc src 字段 ≠ R12*16=0**.

### 候选子假设

1. **HJ-D2 编译器 instr encoding**: pc=324 instruction 0x60326c40 解码错位, srcOffset 实际不是 R12. 但 sim/disassembler.py 显示 `DMA_REQ R12, R9, 11328` (src1=R12). RTL Sequencer.scala:716 `io.dma.srcOffset := (src1Val.asUInt.resize(16) << 4)`. 一致.

2. **HJ-D3 R12 寄存器 hazard**: pc=323 `LOAD_IMM R12, 0` 应该让 R12=0. 但 pc=324 读 R12 时如果 register file 有 read-after-write hazard 没正确 forward, 可能读到 R12 旧值 (= 0x2000 即 8192 bytes / 16 = 512 = 0x200 word, src offset = 0x200 * 16 = 0x2000 ≠ 0x020000).
   等等 0x020000 / 16 = 0x2000 = 8192. R12 旧值如果 = 0x2000 = 8192, 那 src offset = R12 * 16 = 0x20000. 与实测吻合!
   pc=323 LOAD_IMM R12, 0 should clear, but RAW hazard could preserve old.

3. **HJ-D4 DmaRequestArbiter 路由错**: pllu 0 desc 入 ctrl 0 queue, 但 ctrl 0 当前 busy 处理别 desc, 后到的 pc=324 desc 排队. Step 113 trace 没看到 ctrl 0 处理 src=0 的 desc, 说明 pc=324 desc **可能始终未被 ctrl 0 处理** (queue 拥塞 / drop).

### HJ-D3 (RAW hazard) 静态审证伪

`SeqRegFile.scala`: combinational read + sync write. 写在 cycle X 末 commit, cycle X+1 读看到新值.

`Sequencer.scala:247-249, 326-328`: 1-cycle forwarding 用 RegNext 锁存 wbPrev*. cycle X+1 DE pc=324 读 R12 时, wbPrevEn=1 (来自 cycle X 的 wen), forwarding mux 替换为 wbPrevData=0.

两条路径都给出 R12=0 在 pc=324. **RAW 不是 bug**.

### HJ-D7 推定 — DMA_WAIT 错位

ctrl 0 处理 desc src=0x020000 (R12=512 from 别 pllu 或 pllu 0 早期 desc).

pllu 0 反汇编 pc=290..323 没有任何指令让 R12=512. **所以 src=0x020000 desc 不是 pllu 0 当前 instruction stream 产生**.

唯一可能: **pllu 0 的 layer setup 阶段 (pc<240) 发了多条 DMA_REQ, 入 ch 0 queue**. ctrl 0 在 V MAC region 仍在处理 backlog desc (e.g., src=0x020000 是某 layer setup desc).

`DMA_WAIT` 解 stall 条件 (Sequencer.scala): `when(io.dma.done) stallWait := 0`. **不区分 specific desc id**, 任何 done 都触发. 

如果 pllu 0 queue 有 backlog, pc=322 DMA_WAIT 接收的是 backlog desc 的 done, 不是 pc=321 desc 的. pc=325 DMA_WAIT 同样. pc=325 误放行 → sequencer pc 推进到 326+, V MAC 跑, 但 pc=324 期望的 L2[0]→L1[0] DMA 还没由 ctrl 0 执行.

实测时序吻合: ctrl 0 在 V MAC region 写 phys1 word 0..10+ 用 src=0x020000 desc data (= 早期 backlog desc data), V MAC 读到这数据 → 错 attn_weights → max_diff=7.29.

## Phase 4 修复方向

### 候选

1. **修 Sequencer 的 RAW hazard**: 检查 RegFile 是否有 write→next-cycle-read forwarding. 如果没有, 编译器需在 LOAD_IMM 和 read 之间插 NOP.
2. **审编译器**: `op_lowering.py` 检查是否生成 LOAD_IMM 后立即用同 reg 的 DMA_REQ 模式, 在两者间插 NOP.
3. **静态审 RegFile.scala**: 看 forwarding 行为.

### Step 115 推荐

A. 静态审 `Sequencer.scala` 的 wbPrev forwarding mux + RegFile 的 read-write 行为.
B. 加 unit test 验证 LOAD_IMM 后立即用 src 的指令是否 RAW-correct.
C. 若是 RAW bug, 修 Sequencer forwarding 或 编译器加 NOP.

## 排除累计

H1/H1'/H2/H3/H4/H5/H6-HA/HZ-A/HZ-B/HZ-C/HJ-A/HJ-D-bus-race (12 假设).

HJ-D3 (RAW hazard) 当前活跃, 待 Step 115 静态审验证.

## 工作区状态

- Step 113 finding `step113-...md` 描述的 "bus race" 已修正为本 step 的 "desc mismatch / RAW hazard".
- 不需重跑 fullsim — Step 113 trace 已含足够证据.

## 时间花费

- 静态审 L2Sram readSync: 5 min
- 重读 trace + 推理 RAW hazard: 15 min
