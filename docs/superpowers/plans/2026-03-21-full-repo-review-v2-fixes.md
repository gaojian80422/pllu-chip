# 全仓库审查V2修复 实施计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 修复全仓库审查确认的38项问题（P0×2 + P1×8 + P2×6 + P3×4 + Minor×18），分3批按严重性递减实施。

**Architecture:** 分3批独立commit: 第1批P0+P1核心修复(10项)、第2批P2+P3改进(10项)、第3批Minor(18项)。每批内Python sim和RTL修复可并行，但需串行验证。

**Tech Stack:** Python 3.10+ / numpy / pytest (sim层), Scala / SpinalHDL / sbt (RTL层), C / riscv-gcc (固件)

**Spec:** `docs/superpowers/specs/2026-03-21-full-repo-review-v2-fixes-design.md`

---

## Chunk 1: 第1批 P0+P1 核心修复 (10项)

### Task 1: I1 — DMA_REQ_2D 参数语义修复 (P0, sim)

**Files:**
- Modify: `sim/dma.py:105-131`
- Modify: `sim/sequencer.py:270-274`
- Modify: `sim/pllu.py:189-197`
- Test: `sim/test/test_dma.py`, `sim/test/test_bugfix_f4_f5_f6.py`

- [ ] **Step 1: 修改 dma.py transfer_2d 签名和实现**

将打包编码改为独立参数:

```python
def transfer_2d(self, row_width: int, src_stride: int, dst_stride: int,
                num_rows: int, src_addr: int, dst_addr: int,
                base_sel: int, direction: int) -> str | None:
    """2D DMA 传输 — 参数语义对齐 spec v2.1

    Args:
        row_width: 每行传输字节数 (R[src1]*16)
        src_stride: 源地址行间步长字节数 (R[src2]*16)
        dst_stride: 目标地址行间步长字节数 (R[dst]*16)
        num_rows: 行数
        src_addr: 起始源地址 (继承上次DMA_REQ)
        dst_addr: 起始目标地址 (继承上次DMA_REQ)
        base_sel: 基地址选择 (继承上次DMA_REQ)
        direction: 传输方向 (继承上次DMA_REQ)
    """
    for row in range(num_rows):
        src = src_addr + row * src_stride
        dst = dst_addr + row * dst_stride
        error = self.transfer(read_offset=src, write_offset=dst,
                              length=row_width, base_sel=base_sel,
                              direction=direction)
        if error:
            return error
    return None
```

- [ ] **Step 2: 修改 pllu.py _on_dma_req_2d 回调**

在 `_on_dma_req` 中保存起始地址, 在 `_on_dma_req_2d` 中使用独立参数:

```python
# 在 _on_dma_req 中追加保存 (约第185行后):
self.dma.last_src_addr = src_offset
self.dma.last_dst_addr = dst_offset

# 重写 _on_dma_req_2d:
def _on_dma_req_2d(self, dst_val, src1_val, src2_val, imm):
    """DMA_REQ_2D 回调 — direction/base_sel/起始地址从最近DMA_REQ继承"""
    num_rows = imm & 0x7F
    row_width = src1_val * 16
    src_stride = src2_val * 16
    dst_stride = dst_val * 16
    direction = self.dma.last_direction
    base_sel = self.dma.last_base_sel
    src_addr = self.dma.last_src_addr
    dst_addr = self.dma.last_dst_addr
    error = self.dma.transfer_2d(row_width, src_stride, dst_stride,
                                 num_rows, src_addr, dst_addr,
                                 base_sel, direction)
    if error == "dma_bounds":
        self.error_status |= 0x01
```

- [ ] **Step 3: 修改 sequencer.py DMA_REQ_2D 回调参数**

```python
elif op == Opcode.DMA_REQ_2D:
    cb = self.callbacks.get("dma_req_2d")
    if cb:
        cb(self._read_reg(dst), self._read_reg(src1),
           self._read_reg(src2), imm)
```

注意: 不再乘以16 — 乘法移到 pllu.py 回调中统一处理。

- [ ] **Step 4: 在 dma.py __init__ 中初始化 last_src_addr/last_dst_addr**

```python
self.last_src_addr = 0
self.last_dst_addr = 0
```

- [ ] **Step 5: 运行测试验证**

Run: `pytest sim/test/test_dma.py sim/test/test_bugfix_f4_f5_f6.py -v`
Expected: PASS (如有失败需适配测试中的2D DMA调用)

- [ ] **Step 6: 运行全量测试**

Run: `pytest sim/test/ -v`
Expected: 331 PASS

- [ ] **Step 7: Commit**

```bash
git add sim/dma.py sim/sequencer.py sim/pllu.py
git commit -m "fix(sim): I1 DMA_REQ_2D参数语义对齐spec — 打包编码改独立寄存器"
```

---

### Task 2: C1 — PREFIX_SUM 写回路径修复 (P1, sim)

**Files:**
- Modify: `sim/sequencer.py:205-214`
- Modify: `sim/pllu.py:166-171`
- Test: `sim/test/test_reduce.py`

- [ ] **Step 1: 在 sim/test/test_reduce.py 新增集成测试**

```python
def test_prefix_sum_via_sequencer():
    """PREFIX_SUM 通过 Sequencer 执行不崩溃, 结果写回L1"""
    from sim.pllu import Pllu
    pllu = Pllu(pllu_id=0, num_pllus=1)
    # 在L1写入测试数据: 4个FP16值
    import numpy as np
    data = np.array([1.0, 2.0, 3.0, 4.0], dtype=np.float16)
    addr = 0x100
    pllu.l1.write_block(addr, data.tobytes())
    # 组装微程序: LOAD_IMM R1, addr/16; REDUCE_OP R1, R1, PREFIX_SUM, len=4
    from sim.isa import Opcode, encode
    prog = [
        encode(Opcode.LOAD_IMM, dst=1, imm=addr // 16),
        encode(Opcode.REDUCE_OP, dst=1, src1=1, imm=(5 | (4 << 3))),  # op=5(PREFIX_SUM), len=4
        encode(Opcode.HALT),
    ]
    for i, instr in enumerate(prog):
        pllu.sequencer.iram[i] = instr
    pllu.sequencer.run()
    # 验证L1中的前缀和
    result_bytes = pllu.l1.read_block(addr, 8)
    result = np.frombuffer(result_bytes, dtype=np.float16)
    expected = np.cumsum(data).astype(np.float16)
    np.testing.assert_array_equal(result, expected)
```

- [ ] **Step 2: 运行测试确认失败**

Run: `pytest sim/test/test_reduce.py::test_prefix_sum_via_sequencer -v`
Expected: FAIL (TypeError on ndarray & 0xFFFF)

- [ ] **Step 3: 修改 sequencer.py REDUCE_OP 处理**

```python
elif op == Opcode.REDUCE_OP:
    cb = self.callbacks.get("reduce_op")
    if cb:
        reduce_op = imm & 0x7
        length = (imm >> 3) & 0xF
        result = cb(dst, self._read_reg(src1) * 16, reduce_op, length)
        if result is not None:
            if isinstance(result[0], np.ndarray):
                # PREFIX_SUM: 结果是数组, 通过回调写回L1
                prefix_cb = self.callbacks.get("reduce_prefix_write")
                if prefix_cb:
                    prefix_cb(self._read_reg(src1) * 16, result[0])
            else:
                self._write_reg(dst, result[0])
                if len(result) > 1 and dst + 1 < self.NUM_REGS:
                    self._write_reg(dst + 1, result[1])
```

需要在文件顶部确认 `import numpy as np` 已存在。

- [ ] **Step 4: 在 pllu.py 注册 reduce_prefix_write 回调**

在 `__init__` 的回调注册区域添加:

```python
self.sequencer.callbacks["reduce_prefix_write"] = self._on_reduce_prefix_write
```

添加回调方法:

```python
def _on_reduce_prefix_write(self, addr: int, data_array):
    """PREFIX_SUM 结果写回L1"""
    self.l1.write_block(addr, data_array.astype(np.float16).tobytes())
```

- [ ] **Step 5: 运行测试确认通过**

Run: `pytest sim/test/test_reduce.py::test_prefix_sum_via_sequencer -v`
Expected: PASS

- [ ] **Step 6: 全量测试**

Run: `pytest sim/test/ -v`
Expected: 331+ PASS

- [ ] **Step 7: Commit**

```bash
git add sim/sequencer.py sim/pllu.py sim/test/test_reduce.py
git commit -m "fix(sim): C1 PREFIX_SUM写回L1而非寄存器 — 避免ndarray TypeError"
```

---

### Task 3: I2 — Tile.run() 同步 error_status (P1, sim)

**Files:**
- Modify: `sim/tile.py:79-113`

- [ ] **Step 1: 在 tile.py run() 循环末尾添加 sync_error_status()**

在 `sim/tile.py` 第91行（`pllu.check_wakeup()` 之后的循环结束处），添加:

```python
        for pllu in self.pllus:
            pllu.check_wakeup()
        # 同步各PLLU的错误状态
        for pllu in self.pllus:
            pllu.sync_error_status()
```

- [ ] **Step 2: 全量测试**

Run: `pytest sim/test/ -v`
Expected: 331+ PASS

- [ ] **Step 3: Commit**

```bash
git add sim/tile.py
git commit -m "fix(sim): I2 Tile.run()每轮调用sync_error_status"
```

---

### Task 4: I9 — 2D DMA dstRowBase 初始化修复 (P0, RTL)

**Files:**
- Modify: `rtl/src/main/scala/pllu/DmaController.scala:491-511`

- [ ] **Step 1: 修复方向01 dstRowBase**

在 DmaController.scala 约第496行, 将:
```scala
dstRowBase  := latchedL1Addr  // dstRowBase 跟踪L1侧
```
改为:
```scala
dstRowBase  := latchedDramAddr.resize(16)  // 目标侧是DRAM
```

- [ ] **Step 2: 修复方向11 dstRowBase**

在 DmaController.scala 约第510行, 将:
```scala
dstRowBase := latchedL1Addr
```
改为:
```scala
dstRowBase := latchedL2Addr.resize(16)  // 目标侧是L2
```

- [ ] **Step 3: Verilog编译验证**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5`
Expected: 编译成功

- [ ] **Step 4: Commit**

```bash
git add rtl/src/main/scala/pllu/DmaController.scala
git commit -m "fix(rtl): I9 2D DMA dstRowBase用目标侧地址初始化"
```

---

### Task 5: C3 — L2_STORE_V 数据竞争修复 (P1, RTL)

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala:378-402`

- [ ] **Step 1: 修改stall期间L2请求驱动逻辑**

在 Sequencer.scala stall状态5中(约第380行), 将:
```scala
io.l2.req    := l2ReqReg
```
改为:
```scala
io.l2.req    := l2ReqReg && (!l2WrReg || l2WrDataLatched)
```

这确保写操作必须等L1数据锁存完成后才向L2发请求。

- [ ] **Step 2: Verilog编译验证**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5`
Expected: 编译成功

- [ ] **Step 3: Commit**

```bash
git add rtl/src/main/scala/pllu/Sequencer.scala
git commit -m "fix(rtl): C3 L2_STORE_V等L1数据锁存后再发L2请求"
```

---

### Task 6: I5 — int32ToFp16 CLZ 提取到 Fp16Ops (P1, RTL)

**Files:**
- Modify: `rtl/src/main/scala/pllu/Fp16Ops.scala`
- Modify: `rtl/src/main/scala/pllu/MacArrayV1.scala`
- Modify: `rtl/src/main/scala/pllu/MacArrayV2.scala`

- [ ] **Step 1: 在 Fp16Ops.scala 添加 CLZ 和 int32ToFp16 方法**

在 `Fp16Ops` object 末尾添加从 MacArrayV2 提取的方法:
- `def clz4(x: UInt): UInt`
- `def clz8(x: UInt): UInt`
- `def clz16(x: UInt): UInt`
- `def clz32(x: UInt): UInt`
- `def int32ToFp16(x: SInt): Bits`

代码直接从 MacArrayV2.scala 第153-240行复制，保持不变。

- [ ] **Step 2: MacArrayV1 删除本地 int32ToFp16, 改调用 Fp16Ops**

删除 MacArrayV1.scala 中的 `int32ToFp16` 方法定义(约第188-266行)，将所有调用改为 `Fp16Ops.int32ToFp16(...)`.

- [ ] **Step 3: MacArrayV2 删除本地 CLZ 和 int32ToFp16, 改调用 Fp16Ops**

删除 MacArrayV2.scala 中的 `clz4/clz8/clz16/clz32/int32ToFp16` 方法定义(约第153-240行)，将所有调用改为 `Fp16Ops.int32ToFp16(...)` 和 `Fp16Ops.clz32(...)`.

- [ ] **Step 4: Verilog编译验证**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5`
Expected: 编译成功

- [ ] **Step 5: Commit**

```bash
git add rtl/src/main/scala/pllu/Fp16Ops.scala rtl/src/main/scala/pllu/MacArrayV1.scala rtl/src/main/scala/pllu/MacArrayV2.scala
git commit -m "refactor(rtl): I5 int32ToFp16 CLZ提取到Fp16Ops — V1/V2共用"
```

---

### Task 7: I7 — ReduceUnit 流水线化 (P1, RTL)

**Files:**
- Modify: `rtl/src/main/scala/pllu/ReduceUnit.scala`

- [ ] **Step 1: 添加输出寄存器**

在 ReduceUnit.scala 中, 将第159行:
```scala
io.done := io.start
```
改为:
```scala
// 1级输出寄存器: 2周期完成
val doneReg      = RegNext(io.start) init(False)
val resultReg    = RegNextWhen(resultIdx.resize(16).asBits ## resultVal, io.start)
val prefixOutReg = RegNextWhen(prefixOut, io.start)

io.done       := doneReg
```

同时修改第194-195行的输出:
```scala
io.result     := resultReg
io.prefix_out := prefixOutReg
```

注意: 需要将原来的 `io.result := resultIdx.resize(16).asBits ## resultVal` 和 `io.prefix_out := prefixOut` 删除或替换为寄存器版本。

- [ ] **Step 2: Verilog编译验证**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5`
Expected: 编译成功

- [ ] **Step 3: Commit**

```bash
git add rtl/src/main/scala/pllu/ReduceUnit.scala
git commit -m "fix(rtl): I7 ReduceUnit添加输出寄存器 — 2周期完成"
```

---

### Task 8: I10 — L2 SRAM 优先级修正 (P1, RTL)

**Files:**
- Modify: `rtl/src/main/scala/pllu/L2Sram.scala:99-104`

- [ ] **Step 1: 修改仲裁逻辑**

在 L2Sram.scala 约第102行, 将:
```scala
val dmaGrant  = dmaHit && !forceRvGrant
```
改为:
```scala
val dmaGrant  = dmaHit  // DMA无条件最高优先级
```

- [ ] **Step 2: Verilog编译验证**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5`
Expected: 编译成功

- [ ] **Step 3: Commit**

```bash
git add rtl/src/main/scala/pllu/L2Sram.scala
git commit -m "fix(rtl): I10 L2仲裁DMA无条件最高优先级"
```

---

### Task 9: I15 — TimerCtrl W1C 机制 (P1, RTL)

**Files:**
- Modify: `rtl/src/main/scala/pllu/soc/TimerCtrl.scala`

- [ ] **Step 1: 添加 W1C 清除逻辑**

在 TimerCtrl.scala 的 `when(writeToCTRL)` 块内(约第74行后)添加:

```scala
when(writeToCTRL) {
    enable  := axiWData(0)
    autoRld := axiWData(1)
    when(axiWData(2)) { matched := False }  // W1C: bit[2]写1清除matched
}
```

- [ ] **Step 2: 更新读回值**

将 factory.read 改为包含 matched 位:
```scala
factory.read(matched.asBits ## autoRld.asBits ## enable.asBits, 0x08)
```

- [ ] **Step 3: Verilog编译验证**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5`
Expected: 编译成功

- [ ] **Step 4: Commit**

```bash
git add rtl/src/main/scala/pllu/soc/TimerCtrl.scala
git commit -m "fix(rtl): I15 TimerCtrl添加W1C清除matched机制"
```

---

### Task 10: I17 — InterruptCtrl 源数修正 (P1, RTL)

**Files:**
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala:43`

- [ ] **Step 1: 修改独立生成参数**

在 GenerateVerilog.scala 第43行, 将:
```scala
outCfg.generate(InterruptCtrl())
```
改为:
```scala
outCfg.generate(InterruptCtrl(numSources = 9))
```

- [ ] **Step 2: Verilog编译验证**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5`
Expected: 编译成功

- [ ] **Step 3: Commit**

```bash
git add rtl/src/main/scala/pllu/GenerateVerilog.scala
git commit -m "fix(rtl): I17 GenerateVerilog InterruptCtrl传numSources=9"
```

---

### Task 11: 第1批验收

- [ ] **Step 1: 全量Python测试**

Run: `pytest sim/test/ -v`
Expected: 331+ PASS

- [ ] **Step 2: 全量Verilog编译**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog" 2>&1 | tail -5`
Expected: 成功生成所有模块

- [ ] **Step 3: 更新 PROGRESS.md**

添加第1批修复摘要。

- [ ] **Step 4: Commit**

```bash
git add PROGRESS.md
git commit -m "docs: 第1批P0+P1核心修复完成(10项)"
```

---

## Chunk 2: 第2批 P2+P3 改进 (10项)

### Task 12: C4 — IRAM 写保护 (P2, RTL)

**Files:**
- Modify: `rtl/src/main/scala/pllu/Sequencer.scala:218-221`

- [ ] **Step 1: 添加 !running guard**

将:
```scala
when(io.iramWr) {
  iram.write(io.iramWrAddr, io.iramWrData)
}
```
改为:
```scala
when(io.iramWr && !running) {
  iram.write(io.iramWrAddr, io.iramWrData)
}
```

- [ ] **Step 2: Verilog编译 + Commit**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog"
git add rtl/src/main/scala/pllu/Sequencer.scala
git commit -m "fix(rtl): C4 IRAM写入添加!running guard"
```

---

### Task 13: I4 — CAST_F16_I4 packed INT4 (P2, sim)

**Files:**
- Modify: `sim/pllu.py` (CAST_F16_I4 写L1逻辑)

- [ ] **Step 1: 修改 CAST_F16_I4 写回格式**

在 `sim/pllu.py` 的 `_on_vec_op` 中, 找到 CAST_F16_I4 分支(约第145行):

```python
if opcode == VecOp.CAST_F16_I4:
    # 打包为4字节: 每字节存2个INT4 nibble
    raw = np.asarray(result, dtype=np.int8)
    packed = np.zeros(4, dtype=np.uint8)
    for i in range(4):
        lo = int(raw[2*i]) & 0x0F
        hi = int(raw[2*i+1]) & 0x0F
        packed[i] = lo | (hi << 4)
    self.l1.write_block(out_addr, packed.tobytes())
```

- [ ] **Step 2: 检查并适配相关测试**

Run: `pytest sim/test/test_vec.py -v -k cast`
如有测试依赖旧的8字节布局, 需适配为4字节packed格式。

- [ ] **Step 3: 全量测试 + Commit**

```bash
pytest sim/test/ -v
git add sim/pllu.py
git commit -m "fix(sim): I4 CAST_F16_I4打包为4字节packed INT4"
```

---

### Task 14: I8 — MacArray 遗留删除 (P2, RTL)

**Files:**
- Delete: `rtl/src/main/scala/pllu/MacArray.scala`
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala:20`

- [ ] **Step 1: 删除 MacArray.scala**

```bash
git rm rtl/src/main/scala/pllu/MacArray.scala
```

- [ ] **Step 2: 移除 GenerateVerilog 中的 MacArray 生成**

删除第20行: `outCfg.generate(new MacArray(cfg))`

- [ ] **Step 3: Verilog编译 + Commit**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog"
git add rtl/src/main/scala/pllu/GenerateVerilog.scala
git commit -m "refactor(rtl): I8 删除遗留MacArray.scala — 仅保留V1/V2"
```

---

### Task 15: I18+I19 — 文档修正 (P2, doc)

**Files:**
- Modify: `docs/hardware_spec.md`

- [ ] **Step 1: 更新DMA MMIO说明**

在 hardware_spec.md 的DMA寄存器表中, DMA_REQ_SRC/DST/LEN/CTRL 添加注释:
"由ISA DMA_REQ指令触发，RISC-V不通过MMIO暴露。保留地址空间。"

- [ ] **Step 2: 更新面积数据**

Section 1 的面积从 `~38.4 mm²` 改为 `~40.8 mm² (6.4mm × 6.4mm)`。

- [ ] **Step 3: 补充 TIMER_CTRL W1C 说明**

在 TIMER_CTRL 寄存器描述中添加 bit[2]=matched(W1C)。

- [ ] **Step 4: Commit**

```bash
git add docs/hardware_spec.md
git commit -m "docs: I18+I19 DMA MMIO说明+面积统一+TimerCtrl W1C"
```

---

### Task 16: C7 — 固件文件清理 (P3, firmware)

**Files:**
- Modify: `firmware/src/main.c`, `firmware/include/mmio.h`, `firmware/Makefile`
- Delete: `firmware/main.c`, `firmware/mmio.h`

- [ ] **Step 1: 合并main.c到src/main.c**

读取 `firmware/main.c` 内容, 合并到 `firmware/src/main.c` (保留功能代码)。

- [ ] **Step 2: 统一mmio.h类型为uint32_t***

在 `firmware/include/mmio.h` 中, 所有 `volatile uint8_t*` 改为 `volatile uint32_t*`。

- [ ] **Step 3: 更新Makefile**

将 `main.o: main.c mmio.h` 改为 `main.o: src/main.c include/mmio.h`, 添加 `-I include/`。

- [ ] **Step 4: 删除旧文件 + Commit**

```bash
git rm firmware/main.c firmware/mmio.h
git add firmware/src/main.c firmware/include/mmio.h firmware/Makefile
git commit -m "refactor(firmware): C7 清理重复文件 — 统一到src/+include/"
```

---

### Task 17: I6+I11+I13+C5 — RTL注释/断言/防御 (P3, RTL)

**Files:**
- Modify: `rtl/src/main/scala/pllu/LutUnit.scala` (注释)
- Modify: `rtl/src/main/scala/pllu/MsgInterface.scala` (注释)
- Modify: `rtl/src/main/scala/pllu/soc/AxiCdcBridge.scala` (formal断言)
- Modify: `rtl/src/main/scala/pllu/platform/PlluAsicTop.scala` (stub防御)

- [ ] **Step 1: LutUnit注释修正 (I6)**

文件头"2拍延迟"改为"3拍延迟(P0+RAM readSync+P1)"。

- [ ] **Step 2: MsgInterface仲裁文档化 (I11)**

RX仲裁逻辑前添加注释: `// 固定优先级: port 0最高, port N-1最低 (有意设计)`

- [ ] **Step 3: AxiCdcBridge formal断言 (I13)**

在 `GenerationFlags.formal` 块中添加:
```scala
assert(!awArea.valid || stable(awDataHold))
```

- [ ] **Step 4: PlluAsicTop DRAM stub防御 (C5)**

补B通道DECERR响应:
```scala
socCore.io.rvDramAxi.b.valid := socCore.io.rvDramAxi.aw.valid
socCore.io.rvDramAxi.b.payload.resp := B"10"  // DECERR
```
R通道同理。

- [ ] **Step 5: Verilog编译 + Commit**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog"
git add rtl/src/main/scala/pllu/LutUnit.scala rtl/src/main/scala/pllu/MsgInterface.scala rtl/src/main/scala/pllu/soc/AxiCdcBridge.scala rtl/src/main/scala/pllu/platform/PlluAsicTop.scala
git commit -m "fix(rtl): I6+I11+I13+C5 注释修正+formal断言+stub防御"
```

---

### Task 18: 第2批验收

- [ ] **Step 1: 全量Python测试**

Run: `pytest sim/test/ -v`

- [ ] **Step 2: 全量Verilog编译**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog"`

- [ ] **Step 3: Commit**

```bash
git add PROGRESS.md
git commit -m "docs: 第2批P2+P3改进完成(10项)"
```

---

## Chunk 3: 第3批 Minor (18项)

### Task 19: M1+M3 — sim小修 (lut/pllu)

**Files:**
- Modify: `sim/lut.py:22`
- Modify: `sim/pllu.py`

- [ ] **Step 1: M1 — LUT inv_range 类型统一**

`sim/lut.py` 第22行: `np.float16(1.0 / 16.0)` 改为 `np.float32(1.0 / 16.0)`

- [ ] **Step 2: M3 — 添加 clear_error() 方法**

在 `sim/pllu.py` 的 `Pllu` 类中添加:
```python
def clear_error(self):
    """清除错误状态"""
    self.error_status = 0
    self.sequencer.error_illegal_inst = False
    if self.message_unit:
        self.message_unit.error_route_fail = False
    if self.barrier_unit:
        self.barrier_unit.error_barrier_timeout = False
```

- [ ] **Step 3: 测试 + Commit**

```bash
pytest sim/test/ -v
git add sim/lut.py sim/pllu.py
git commit -m "fix(sim): M1 LUT inv_range类型 + M3 clear_error方法"
```

---

### Task 20: M4+M5+M6+M11+M12 — RTL注释/断言/命名 (5项)

**Files:**
- Modify: `rtl/src/main/scala/pllu/VecAlu.scala` (M4注释)
- Modify: `rtl/src/main/scala/pllu/LutUnit.scala` (M5 formal断言)
- Modify: `rtl/src/main/scala/pllu/Fp16Ops.scala` (M6 FTZ文档)
- Modify: `rtl/src/main/scala/pllu/soc/Watchdog.scala` (M11文档修正)
- Modify: `rtl/src/main/scala/pllu/GenerateVerilog.scala` (M12 L2SramSim命名)

- [ ] **Step 1: 逐一添加注释/断言**

- M4: VecAlu.scala 运算结果选择前添加: `// 所有操作并行计算, 综合器可优化未选路径`
- M5: LutUnit.scala formal块添加: `assert(!io.load_en || !io.exec_en)`
- M6: Fp16Ops.scala 文件头添加: `// FTZ (flush-to-zero): denormalized数flush为0, 匹配GPU FTZ模式`
- M11: Watchdog.scala 注释从"触发系统复位"改为"触发中断, 由软件决定是否复位"
- M12: GenerateVerilog.scala sim版L2Sram改名: `.setDefinitionName("L2SramSim")`

- [ ] **Step 2: Verilog编译 + Commit**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog"
git add rtl/src/main/scala/pllu/VecAlu.scala rtl/src/main/scala/pllu/LutUnit.scala rtl/src/main/scala/pllu/Fp16Ops.scala rtl/src/main/scala/pllu/soc/Watchdog.scala rtl/src/main/scala/pllu/GenerateVerilog.scala
git commit -m "chore(rtl): M4+M5+M6+M11+M12 注释/断言/命名修正"
```

---

### Task 21: M7 — DmaController 1D/2D 去重 (RTL)

**Files:**
- Modify: `rtl/src/main/scala/pllu/DmaController.scala`

- [ ] **Step 1: 提取共享传输逻辑**

将1D TRANSFER/WAIT_DATA 和2D ROW_TRANSFER/ROW_WAIT_DATA 中的方向switch逻辑提取为共享方法或Area。实施时需先读取完整代码确认重复段的精确范围。

- [ ] **Step 2: Verilog编译 + Commit**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog"
git add rtl/src/main/scala/pllu/DmaController.scala
git commit -m "refactor(rtl): M7 DmaController 1D/2D传输逻辑去重"
```

---

### Task 22: M8+M9+M10 — RTL防御/去重/复位

**Files:**
- Modify: `rtl/src/main/scala/pllu/DmaController.scala` (M8溢出检测)
- Create: `rtl/src/main/scala/pllu/soc/AxiStubs.scala` (M9提取)
- Modify: 3个平台文件 (M9调用 + M10 syncReset)

- [ ] **Step 1: M8 — 2D DMA地址溢出检测**

ROW_CHECK中添加: 若计算后地址超范围, 置error flag并中止。

- [ ] **Step 2: M9 — gbeAxiStub提取**

创建 `pllu.soc.AxiStubs` object, 将 gbeAxiStub 方法移入。三个平台文件改为调用 `AxiStubs.gbeAxiStub(axi)`。

- [ ] **Step 3: M10 — syncReset使用**

PlluFpgaTop/PlluAsicTop 的 coreClockDomain 使用 syncReset_1 替代 resetRaw。

- [ ] **Step 4: Verilog编译 + Commit**

```bash
cd rtl && sbt "runMain pllu.GenerateVerilog"
git add rtl/src/main/scala/pllu/DmaController.scala rtl/src/main/scala/pllu/soc/AxiStubs.scala rtl/src/main/scala/pllu/platform/
git commit -m "fix(rtl): M8溢出检测+M9 AxiStubs去重+M10 syncReset"
```

---

### Task 23: M13+M14+M15 — cocotb/firmware/doc小修

**Files:**
- Modify: `test/cocotb_tests/axi_helpers.py` (M13超时)
- Modify: `firmware/Makefile` (M14工具链)
- Modify: `docs/dev_guide.md` (M15命名)

- [ ] **Step 1: M13 — axi_helpers超时**

`axi_write`/`axi_read` 添加 timeout 参数(默认1000), while循环改为带计数的for循环。

- [ ] **Step 2: M14 — Makefile CROSS可覆盖**

`CROSS = riscv64-linux-gnu-` 改为 `CROSS ?= riscv64-linux-gnu-`。添加注释。

- [ ] **Step 3: M15 — dev_guide命名**

`docs/dev_guide.md` 中 `linker.ld` 改为 `link.ld`。

- [ ] **Step 4: Commit**

```bash
git add test/cocotb_tests/axi_helpers.py firmware/Makefile docs/dev_guide.md
git commit -m "chore: M13 axi超时+M14 Makefile CROSS+M15 link.ld命名"
```

---

### Task 24: M16+M17 — 测试迁移和modernize

**Files:**
- Modify: `sim/test/test_pllu.py`, `sim/test/test_gemm.py`, `sim/test/test_layernorm.py`, `sim/test/test_ffn.py`, `sim/test/test_attention.py`, `sim/test/test_e2e.py` (M16)
- Modify: `sim/test/test_sequencer.py`, `sim/test/test_dma.py`, `sim/test/test_pllu.py` (M17)

- [ ] **Step 1: M16 — np.random.seed迁移**

6个文件中 `np.random.seed(N)` 替换为:
```python
rng = np.random.default_rng(N)
```
所有 `np.random.xxx()` 调用改为 `rng.xxx()`。

- [ ] **Step 2: M17 — 测试文件归位**

从 `test_sequencer.py` 迁移:
- L1/L2 OOB测试 → `test_dma.py`
- Pllu error_status测试 → `test_pllu.py`

- [ ] **Step 3: 全量测试 + Commit**

```bash
pytest sim/test/ -v
git add sim/test/
git commit -m "chore(test): M16 default_rng迁移+M17测试归位"
```

---

### Task 25: M2+M18 — Loader/pyproject (低优先级)

**Files:**
- Modify: `sim/loader.py` (M2)
- Modify: `pyproject.toml` (M18)

- [ ] **Step 1: M2 — Loader边界检测改进**

实施前先读 `sim/loader.py` 确认启发式检测是否真的有问题。如果所有现有.pllu文件都使用256条目,则添加注释说明限制即可。

- [ ] **Step 2: M18 — pyproject注释**

添加注释: `# host/pllu_runtime: Phase 2-3预留, 当前不打包`

- [ ] **Step 3: Commit**

```bash
git add sim/loader.py pyproject.toml
git commit -m "chore: M2 Loader注释+M18 pyproject说明"
```

---

### Task 26: 第3批验收 + 最终汇总

- [ ] **Step 1: 全量Python测试**

Run: `pytest sim/test/ -v`
Expected: 全PASS

- [ ] **Step 2: 全量Verilog编译**

Run: `cd rtl && sbt "runMain pllu.GenerateVerilog"`
Expected: 成功

- [ ] **Step 3: 更新 PROGRESS.md**

添加全仓库审查V2修复完成摘要。

- [ ] **Step 4: Final Commit**

```bash
git add PROGRESS.md
git commit -m "docs: 全仓库审查V2 — 38项修复全部完成(3批)"
```
