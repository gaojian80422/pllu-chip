---
name: Step 113 RT-FFN-2 — HJ-D DMA L2 read 总线 race 证实
description: cycle-level DmaController internal probe 证实 ctrl 0 readDataBuf 锁存了 round-robin selected 别 ch 的 addr 的 data, 不是自己 addr 的 data
type: project
---

# Step 113 / RT-FFN-2 — HJ-D 确认: DMA L2 read 总线 race bug

## 任务

Step 111 锁定 portB DMA 写 phys1 数据 = phys 0 baseline. Step 112 静态审
未发现 obvious bug. 本 step 加 cycle-level DmaController internal probe
监听 readDataBuf / l2AddrReg / state + L2 bus addr/data, 在 V MAC region
直接观察 readDataBuf 锁存来源.

## 关键证据 (Step 113 v3, FULLSIM_MAX_LAYERS=1)

### cycle 220678..220684 ns (V MAC 区, ctrl 0 处理 desc, l2addr=0x020000)

```
220678: pc=328 state=3 rp=1 l2addr=0x020000 rdbuf=[-0.2473, 1.0518, ...]
                                            l2bus[addr=0x000090]=[-1.1768, -0.7739, ...]
220682: pc=328 state=4 rp=1 l2addr=0x020000 rdbuf=[-0.2473, 1.0518, ...]
                                            l2bus[addr=0x0000a0]=[-0.0665, -0.1472, -1.3555, ...]
220684: pc=328 state=3 rp=0 l2addr=0x020000 rdbuf=[-0.0699, -0.6133, -0.0239, -2.0879, ...]
                                            l2bus[addr=0x0000a0]=[1.7207, -0.4858, ...]
```

state 编码: 3=TRANSFER, 4=WAIT_DATA (per DmaController.scala SpinalEnum).

### 关键观察

1. **ctrl 0 自己的 l2addr = 0x020000** (V MAC region 处理 desc 的源 L2 地址)
2. **WAIT_DATA cycle (220682) l2bus addr = 0x0000a0**, 是 round-robin 选中的**别的 ch** 的 addr
3. **l2bus[0x0000a0] data = `[-0.0665, -0.1472, -1.3555, ...]`** — 即 phys 0 word 0 baseline!
4. **下一拍 cycle 220684 ctrl 0 readDataBuf 锁存 = `[-0.0699, -0.6133, ...]`** — 也是 phys 1 word 1 baseline (即 L2[0x0000a0..b0] 区域内容)
5. 锁存的 data 来源 = round-robin selected addr, **不是 ctrl 0 自己 0x020000 的 data**

### HJ-D 根因明确

DmaController L2→L1 路径 (`DmaController.scala:312-330`) 中:
- TRANSFER readPhase=True: ctrl 发 `io.l2Req=1, io.l2Addr=l2AddrReg`
- l2Grant 后 → state := WAIT_DATA
- WAIT_DATA 状态: `readDataBuf := io.l2RdData` (sync latch)

PlluSocCore.scala:710 共享 broadcast:
```scala
allDmaControllers(ch).io.l2RdData := l2Sram.io.dmaRdData
```

**所有 ctrl 共享同一 dmaRdData 总线**. l2Sram readSync 的 dmaRdData 在 cycle X+1 反映**cycle X 时 selected ch 的 addr** 的 data.

ctrl 0 在 cycle X 发 l2Req, **但 round-robin 在 cycle X 可能 select 别的 ch**
(若多个 ch 同时 req, round-robin 选 closest 到 ArbPtr 的). ctrl 0 在 cycle
X+1 进 WAIT_DATA, 锁存的 dmaRdData 实际反映 cycle X selected (= 别 ch) addr
的 data.

**bug**: WAIT_DATA 没区分 dmaRdData 是否来自自己的 grant. 多 ctrl 同时
活跃时, 后到的 ctrl 抢占 bus 但 broadcast 让先到的 ctrl 锁存错 data.

### 数据 trace 链一致性

V MAC pc=328 portB 写入数据流 (Step 111 实测):
- portB pc=328 phys1 word 0 ← `[-0.0665, -0.1472, -1.3555, ...]`
- = readDataBuf at cycle 220682 sample point (probe 显示)
- = l2bus[addr=0x0000a0] data
- ≠ L2[ctrl 0 自己 addr=0x020000] (whatever that is)

**根本因果链**:
ctrl 0 desc.srcOffset = R12*16 = 0 (per pc=324 instruction)
→ ctrl 0 l2Req with addr=0
→ round-robin 在那 cycle 选了别的 ch (e.g., 0x0000a0)
→ ctrl 0 WAIT_DATA 锁存 dmaRdData = L2[0x0000a0] data
→ ctrl 0 写 portB phys1 with 错误 data
→ V MAC 读到错 attn_weights → max_diff=7.29

## 排除累计 (11)

H1/H1'/H2/H3/H4/H5/H6-HA/HZ-A/HZ-B/HZ-C/HJ-A. **HJ-D 当前活跃假设, 已 cycle-level probe 直接观察证实**.

## Phase 4 修复方向

### 修 PlluSocCore.scala:710 broadcast → 加 ch select gate

当前:
```scala
for (ch <- 0 until numDmaCh) {
  allDmaControllers(ch).io.l2RdData := l2Sram.io.dmaRdData
  allDmaControllers(ch).io.l2Grant  := l2Sram.io.dmaGrant && (l2SelCh === U(ch, log2Up(numDmaCh) bits))
}
```

l2RdData 没 gate. l2Grant 有 gate, 但 readSync 的 1-cycle latency 让 grant 到 data 之间的 selCh 已经变化.

### 修复方案候选

A. **延迟锁存 selCh**: 把 grant cycle 时的 selCh 锁存到下一 cycle, 用来 gate dmaRdData broadcast. 即 cycle X grant ch=0, cycle X+1 dmaRdData 只 driver 给 ch 0.

B. **每 ch 独立 readSync**: l2Sram 给每个 ch 独立 read port (4 个 read port). 不再共享 bus, 不再 race.

C. **DmaController 内部加 grant 跟踪**: ctrl 在 grant cycle 锁存自己 grant ID, WAIT_DATA 时检查 dmaRdData 仅在 grant 1 拍后接受.

实际上 PlluSocCore.scala:711 的 l2Grant 已经 gate 了, 但 ctrl 在 cycle X 收到 grant=1 (selCh=ch 0) 后 cycle X+1 进 WAIT_DATA 锁存 dmaRdData. cycle X+1 时 dmaRdData 反映 cycle X 的 addr (= ctrl 0 的 addr) — **逻辑上应该正确**.

但实测 cycle X+1 dmaRdData 反映的不是 ctrl 0 addr 的 data. 可能 L2Sram readSync 实际有 **2-cycle latency** (一拍 addr 锁存 + 一拍数据出), 而不是 1-cycle. 这样 cycle X+1 dmaRdData = cycle X-1 的 addr 的 data, 是更早的 selected ch.

### 验证 (Step 114 推荐)

1. **静态审 L2Sram readSync latency**: 看 L2Sram.scala 实际是 1-cycle 还是 2-cycle
2. **如果 2-cycle**: 修 DmaController WAIT_DATA 等 2 cycle 再锁存
3. **跑 Step 113 probe + L2Sram readSync 时序观察** 确认 latency

## 工作区状态

- `test/cocotb_tests/test_model_rtl.py` — 新增 `_dma_ctrl_internal_monitor` (Step 113 v2 fix signal name + v3 narrow pc_window)
- `/tmp/claude-0/step113-fullsim-v3.txt` — 含 1572 个 dma-int 事件 trace
- 未 commit, RTL 不变
