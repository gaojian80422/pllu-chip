# Step 9: 单 PLLU 完整集成 实现计划

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 创建 Pllu 类将 12 个子模块连接到 Sequencer 的 24 个回调，通过手写 GEMM 和 GELU 微程序验证端到端正确性。

**Architecture:** Pllu 类在构造时创建内部模块（L1/MAC/LUT/PQ/Feedback/DMA）并接收外部共享模块（MessageUnit/BarrierUnit/L2），将全部 24 个 Sequencer 回调绑定到对应模块方法。同时创建 L2Sram 极简实现，并删除 PLLUNode 迁移其测试。

**Tech Stack:** Python 3.10+, numpy, pytest

**Spec:** `docs/superpowers/specs/2026-03-19-step9-pllu-integration-design.md`

---

## Chunk 1: L2 SRAM + Pllu 核心

### Task 1: L2 SRAM

**Files:**
- Create: `sim/l2_sram.py`
- Test: `sim/test/test_pllu.py`（先写 L2 测试部分）

- [ ] **Step 1: 写 L2 SRAM 失败测试**

在 `sim/test/test_pllu.py` 中：

```python
"""单PLLU完整集成测试"""
import numpy as np
import pytest
from sim.l2_sram import L2Sram


class TestL2Sram:
    def test_read_write_block(self):
        l2 = L2Sram()
        data = np.array([1, 2, 3, 4], dtype=np.uint8)
        l2.write_block(0x1000, data)
        result = l2.read_block(0x1000, 4)
        np.testing.assert_array_equal(result, data)

    def test_size_8mb(self):
        l2 = L2Sram()
        assert l2.SIZE == 8 * 1024 * 1024
```

- [ ] **Step 2: 运行测试确认失败**

Run: `pytest sim/test/test_pllu.py::TestL2Sram -v`
Expected: FAIL (ModuleNotFoundError)

- [ ] **Step 3: 实现 sim/l2_sram.py**

```python
"""PLLU-T1 L2 SRAM仿真: 8MB 共享存储

hardware_spec.md §4.6:
- 8MB SRAM, 32-bank, 4端口
- 功能仿真不模拟bank冲突, 直接读写
"""
import numpy as np


class L2Sram:
    """8MB L2 共享SRAM"""

    SIZE = 8 * 1024 * 1024  # 8MB

    def __init__(self):
        self.data = np.zeros(self.SIZE, dtype=np.uint8)

    def read_block(self, addr: int, size: int) -> np.ndarray:
        """读取连续字节块"""
        addr = addr % self.SIZE
        return self.data[addr:addr + size].copy()

    def write_block(self, addr: int, data: bytes | np.ndarray) -> None:
        """写入连续字节块"""
        addr = addr % self.SIZE
        d = np.frombuffer(data, dtype=np.uint8) if isinstance(data, bytes) else data
        self.data[addr:addr + len(d)] = d
```

- [ ] **Step 4: 运行测试确认通过**

Run: `pytest sim/test/test_pllu.py::TestL2Sram -v`
Expected: ALL PASS

- [ ] **Step 5: 提交**

```bash
git add sim/l2_sram.py sim/test/test_pllu.py
git commit -m "feat(l2): L2Sram 8MB共享存储"
```

### Task 2: Pllu 核心类 + 基本回调

**Files:**
- Create: `sim/pllu.py`
- Test: `sim/test/test_pllu.py`（追加）

- [ ] **Step 1: 写 Pllu 基本测试**

在 `sim/test/test_pllu.py` 追加：

```python
from sim.pllu import Pllu
from sim.isa import Opcode, Instruction, encode


class TestPlluBasic:
    """Pllu 基本功能测试"""

    def test_create(self):
        """创建 Pllu 实例"""
        pllu = Pllu(pllu_id=0)
        assert pllu.pllu_id == 0
        assert pllu.sequencer is not None
        assert pllu.mac is not None
        assert pllu.lut is not None

    def test_halt(self):
        """执行 HALT 指令"""
        pllu = Pllu(pllu_id=0)
        pllu.sequencer.load_program([encode(Instruction(Opcode.HALT))])
        pllu.sequencer.run()
        assert pllu.sequencer.halted is True

    def test_load_store_l1(self):
        """LOAD_IMM + STORE_L1 + LOAD_L1 通路"""
        pllu = Pllu(pllu_id=0)
        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=42)),
            encode(Instruction(Opcode.STORE_L1, src2=1, src1=0, imm=0)),  # L1[0]=42
            encode(Instruction(Opcode.LOAD_L1, dst=2, src1=0, imm=0)),   # R2=L1[0]
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()
        assert pllu.sequencer.regs[2] == 42

    def test_vec_add(self):
        """VEC ADD 通路验证"""
        pllu = Pllu(pllu_id=0)
        a = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)
        b = np.array([10, 20, 30, 40, 50, 60, 70, 80], dtype=np.float16)
        pllu.l1.write_block(0x100, a.tobytes())  # a at 0x100
        pllu.l1.write_block(0x200, b.tobytes())  # b at 0x200

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x100 // 16)),  # R1=a_addr/16
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x200 // 16)),  # R2=b_addr/16
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x300 // 16)),  # R3=out_addr/16
            # VEC_OP: dst=R3(out), src1=R1(a), src2=R2(b), imm=ADD(0)
            encode(Instruction(Opcode.VEC_OP, dst=3, src1=1, src2=2, imm=0)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = np.frombuffer(pllu.l1.read_block(0x300, 16), dtype=np.float16)
        expected = a + b
        np.testing.assert_array_equal(result, expected)
```

- [ ] **Step 2: 运行测试确认失败**

Run: `pytest sim/test/test_pllu.py::TestPlluBasic -v`
Expected: FAIL (ModuleNotFoundError: No module named 'sim.pllu')

- [ ] **Step 3: 实现 sim/pllu.py**

```python
"""PLLU-T1 单PLLU完整集成

将所有子模块(Sequencer/MAC/VEC/LUT/Reduce/PQ/Feedback/L1/DMA/Message/Barrier)
连接在一起, 绑定全部24个Sequencer回调。
"""
import numpy as np
from sim.sequencer import Sequencer
from sim.mac import MacArray, MacMode
from sim.vec import vec_execute
from sim.lut import LutUnit
from sim.reduce import reduce_execute
from sim.priority_queue import PriorityQueue
from sim.feedback import FeedbackBus
from sim.l1_sram import L1Sram
from sim.dma import DmaController
from sim.message import MessageUnit, Message, TX_FIFO_DEPTH


class Pllu:
    """单PLLU完整功能仿真"""

    def __init__(self, pllu_id: int,
                 dram_read=None, dram_write=None,
                 message_unit=None, barrier_unit=None,
                 l2=None):
        self.pllu_id = pllu_id

        # 内部模块
        self.l1 = L1Sram()
        self.mac = MacArray()
        self.lut = LutUnit()
        self.pq = PriorityQueue()
        self.feedback = FeedbackBus()
        self.dma = DmaController(
            l1=self.l1, l2=l2,
            dram_read=dram_read, dram_write=dram_write,
        )
        self.precision = 0  # SET_PREC 全局默认精度

        # 外部共享模块
        self.message_unit = message_unit
        self.barrier_unit = barrier_unit
        self.l2 = l2

        # 消息等待状态
        self.last_received_msg: Message | None = None
        self._wait_msg_type: int | None = None

        # Sequencer + 全部24个回调
        self.sequencer = Sequencer(callbacks={
            # 计算单元
            "mac_start": self._on_mac_start,
            "mac_config": lambda imm: self.mac.configure(imm),
            "mac_set_scale": self._on_mac_set_scale,
            "vec_op": self._on_vec_op,
            "lut_exec": self._on_lut_exec,
            "reduce_op": self._on_reduce_op,
            "pq_push": self._on_pq_push,
            "pq_pop": lambda: self.pq.pop(),
            "pq_reset": lambda k: self.pq.reset(k),
            # 配置
            "set_route": lambda config: self.feedback.configure(config),
            "set_lut": self._on_set_lut,
            "set_prec": self._on_set_prec,
            "load_l1_v": self._on_load_l1_v,
            # 消息/同步
            "config_msg": self._on_config_msg,
            "send_msg": self._on_send_msg,
            "wait_msg": self._on_wait_msg,
            "barrier": self._on_barrier,
            # DMA
            "dma_req": lambda src, dst, length, base_sel, direction: (
                self.dma.transfer(src, dst, length, base_sel, direction)
            ),
            "dma_req_2d": lambda dst_val, s1, s2, imm: None,  # 预留
            "dma_wait": lambda: None,  # 功能仿真同步完成
            "swap_buffer": lambda: self.l1.swap_buffer(),
            # L1 SRAM
            "l1_read_word": lambda addr: self.l1.read_word(addr),
            "l1_write_word": lambda addr, val: self.l1.write_word(addr, val),
            "wait_done": lambda mask: None,  # 功能仿真同步完成
        })

    # --- 计算回调 ---

    def _on_mac_start(self, weight_addr: int, input_addr: int, k_count: int):
        """MAC_START: L1读权重+激活 → compute → 结果写回L1"""
        if self.mac.mode == MacMode.FP16:
            # FP16: 权重(k,8,8)=k×128B, 激活(k,8)=k×16B
            w_bytes = self.l1.read_block(weight_addr, k_count * 128)
            weights = np.frombuffer(w_bytes, dtype=np.float16).reshape(k_count, 8, 8)
            a_bytes = self.l1.read_block(input_addr, k_count * 16)
            activations = np.frombuffer(a_bytes, dtype=np.float16).reshape(k_count, 8)
        elif self.mac.mode == MacMode.W4A4:
            # W4A4: 权重(k,8,8) INT4=k×32B, 激活(k,8) INT4=k×4B
            w_bytes = self.l1.read_block(weight_addr, k_count * 32)
            weights = self._unpack_int4_weights(w_bytes, k_count)
            a_bytes = self.l1.read_block(input_addr, k_count * 4)
            activations = self._unpack_int4_activations(a_bytes, k_count)
        else:  # W4A8
            w_bytes = self.l1.read_block(weight_addr, k_count * 32)
            weights = self._unpack_int4_weights(w_bytes, k_count)
            a_bytes = self.l1.read_block(input_addr, k_count * 8)
            activations = np.frombuffer(a_bytes, dtype=np.int8).reshape(k_count, 8)

        result = self.mac.compute(weights, activations, k_count)

        # 结果写回L1 at input_addr (8×FP16 = 16B)
        out = np.asarray(result, dtype=np.float16)
        self.l1.write_block(input_addr, out.tobytes())

    def _unpack_int4_weights(self, data: np.ndarray, k_count: int) -> np.ndarray:
        """解包INT4权重: 每字节含2个INT4值"""
        raw = np.frombuffer(data, dtype=np.uint8)
        lo = (raw & 0x0F).astype(np.int8)
        hi = ((raw >> 4) & 0x0F).astype(np.int8)
        # 符号扩展: 4-bit有符号 (-8~7)
        lo[lo > 7] -= 16
        hi[hi > 7] -= 16
        # 交织: 每32B = 64 INT4 = 8×8矩阵
        interleaved = np.empty(len(raw) * 2, dtype=np.int8)
        interleaved[0::2] = lo
        interleaved[1::2] = hi
        return interleaved.reshape(k_count, 8, 8)

    def _unpack_int4_activations(self, data: np.ndarray, k_count: int) -> np.ndarray:
        """解包INT4激活: 每字节含2个INT4值"""
        raw = np.frombuffer(data, dtype=np.uint8)
        lo = (raw & 0x0F).astype(np.int8)
        hi = ((raw >> 4) & 0x0F).astype(np.int8)
        lo[lo > 7] -= 16
        hi[hi > 7] -= 16
        interleaved = np.empty(len(raw) * 2, dtype=np.int8)
        interleaved[0::2] = lo
        interleaved[1::2] = hi
        return interleaved.reshape(k_count, 8)

    def _on_mac_set_scale(self, addr: int):
        """MAC_SET_SCALE: L1读8×FP16 scale"""
        data = self.l1.read_block(addr, 16)
        scales = np.frombuffer(data, dtype=np.float16)[:8]
        self.mac.set_scales(scales)

    def _on_vec_op(self, out_addr: int, a_addr: int, b_addr: int,
                   opcode: int, lane_mask: int):
        """VEC_OP: L1读A/B → vec_execute → 结果写回L1"""
        a = np.frombuffer(self.l1.read_block(a_addr, 16), dtype=np.float16)
        b = np.frombuffer(self.l1.read_block(b_addr, 16), dtype=np.float16)
        result = vec_execute(opcode, a, b)
        self.l1.write_block(out_addr, np.asarray(result, dtype=np.float16).tobytes())

    def _on_lut_exec(self, out_addr: int, in_addr: int, count: int):
        """LUT_EXEC: L1读输入 → lookup → 结果写回L1"""
        data = self.l1.read_block(in_addr, count * 2)
        inputs = np.frombuffer(data, dtype=np.float16)[:count]
        result = self.lut.lookup(inputs)
        self.l1.write_block(out_addr, result.tobytes())

    def _on_set_lut(self, addr: int, count: int):
        """SET_LUT: L1读range_min/max + 表数据 → load_table"""
        header = self.l1.read_block(addr, 4)
        range_min = float(np.frombuffer(header[0:2], dtype=np.float16)[0])
        range_max = float(np.frombuffer(header[2:4], dtype=np.float16)[0])
        table_data = self.l1.read_block(addr + 4, count * 2)
        table = np.frombuffer(table_data, dtype=np.float16)[:count]
        self.lut.load_table(table, range_min, range_max)

    def _on_reduce_op(self, dst_reg: int, src_addr: int, op: int, length: int):
        """REDUCE_OP: L1读数据 → reduce_execute → 返回tuple"""
        count = max(1, length) if length > 0 else 8
        data = self.l1.read_block(src_addr, count * 2)
        values = np.frombuffer(data, dtype=np.float16)[:count]
        return reduce_execute(op, values)

    def _on_pq_push(self, src_addr: int, index: int):
        """PQ_PUSH: L1读FP16值 → push(value, index)"""
        data = self.l1.read_block(src_addr, 2)
        value = float(np.frombuffer(data, dtype=np.float16)[0])
        self.pq.push(value, index)

    # --- 配置回调 ---

    def _on_set_prec(self, imm: int):
        """SET_PREC: 记录全局默认精度"""
        self.precision = imm & 0x3

    def _on_load_l1_v(self, addr: int):
        """LOAD_L1_V: 从L1读128-bit向量(功能仿真中返回第一个FP16值)"""
        return self.l1.read_word(addr)

    # --- 消息/同步回调 ---

    def _on_config_msg(self, config: int, entry: int):
        if self.message_unit:
            self.message_unit.config_route(entry, config)

    def _on_send_msg(self, addr: int, length: int, target: int, msg_type: int):
        if self.message_unit:
            return self.message_unit.send(addr, length, target, msg_type, self.l1)
        return True

    def _on_wait_msg(self, msg_type: int):
        self._wait_msg_type = msg_type

    def _on_barrier(self, imm: int):
        if self.barrier_unit:
            self.barrier_unit.arrive(self.pllu_id, imm)

    # --- 唤醒检查 ---

    def check_wakeup(self):
        """检查唤醒条件, 满足则resume sequencer"""
        if not self.sequencer.stalled:
            return

        reason = self.sequencer.stall_reason

        if reason == "wait_msg" and self._wait_msg_type is not None:
            if self.message_unit:
                msg = self.message_unit.check_wait(self._wait_msg_type)
                if msg is not None:
                    self.last_received_msg = msg
                    self._wait_msg_type = None
                    self.sequencer.resume()

        elif reason == "barrier":
            if self.barrier_unit and self.barrier_unit.is_released():
                self.sequencer.resume()

        elif reason == "send_busy":
            if self.message_unit:
                has_space = any(
                    len(f) < TX_FIFO_DEPTH for f in self.message_unit.tx_fifos
                )
                if has_space:
                    self.sequencer.resume()
```

- [ ] **Step 4: 运行测试确认通过**

Run: `pytest sim/test/test_pllu.py -v`
Expected: ALL PASS

- [ ] **Step 5: 提交**

```bash
git add sim/pllu.py sim/test/test_pllu.py
git commit -m "feat(pllu): Pllu完整集成类 — 24个回调绑定"
```

---

## Chunk 2: 验收测试 (GEMM + GELU)

### Task 3: GEMM 8×8 FP16 矩阵乘测试

**Files:**
- Test: `sim/test/test_pllu.py`（追加）

- [ ] **Step 1: 写 GEMM 测试**

在 `sim/test/test_pllu.py` 追加：

```python
class TestGemm:
    """GEMM 8×8 FP16 矩阵乘验收测试"""

    def test_gemm_8x8_fp16(self):
        """手写GEMM微程序: 8×8矩阵乘"""
        pllu = Pllu(pllu_id=0)

        # 准备数据: 8×8 权重 + 8 元素输入
        np.random.seed(42)
        weights = np.random.randn(8, 8).astype(np.float16)
        inputs = np.random.randn(8).astype(np.float16)
        expected = (weights.astype(np.float32) @ inputs.astype(np.float32)).astype(np.float16)

        # 写入L1: 权重at 0x000 (128B), 输入at 0x100 (16B)
        pllu.l1.write_block(0x000, weights.tobytes())
        pllu.l1.write_block(0x100, inputs.tobytes())

        # 微程序
        prog = [
            # MAC_CONFIG: FP16(mode=2), 不续累加(0), dequant输出不需要(FP16直接累加)
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),  # mode=2(FP16)
            # R1=权重地址/16, R2=输入地址/16
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x000 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),
            # MAC_START: weights=R1×16, inputs=R2×16, k_count=1
            encode(Instruction(Opcode.MAC_START, src1=1, src2=2, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        # 结果在 input_addr(0x100) 处, 8×FP16
        result = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)

        # FP16精度对比
        np.testing.assert_allclose(result.astype(float), expected.astype(float),
                                   rtol=1e-2, atol=1e-2)

    def test_gemm_identity(self):
        """单位矩阵乘 → 输出=输入"""
        pllu = Pllu(pllu_id=0)

        weights = np.eye(8, dtype=np.float16)
        inputs = np.array([1, 2, 3, 4, 5, 6, 7, 8], dtype=np.float16)

        pllu.l1.write_block(0x000, weights.tobytes())
        pllu.l1.write_block(0x100, inputs.tobytes())

        prog = [
            encode(Instruction(Opcode.MAC_CONFIG, imm=0b00010)),
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),
            encode(Instruction(Opcode.MAC_START, src1=1, src2=2, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = np.frombuffer(pllu.l1.read_block(0x100, 16), dtype=np.float16)
        np.testing.assert_array_equal(result, inputs)
```

- [ ] **Step 2: 运行测试确认通过**

Run: `pytest sim/test/test_pllu.py::TestGemm -v`
Expected: ALL PASS

- [ ] **Step 3: 提交**

```bash
git add sim/test/test_pllu.py
git commit -m "test(pllu): GEMM 8×8 FP16矩阵乘验收测试"
```

### Task 4: GELU 激活测试

**Files:**
- Test: `sim/test/test_pllu.py`（追加）

- [ ] **Step 1: 写 GELU 测试**

在 `sim/test/test_pllu.py` 追加：

```python
from sim.lut import make_silu_table


class TestGelu:
    """GELU/SiLU 激活验收测试"""

    def test_silu_activation(self):
        """手写activation微程序: LUT查SiLU"""
        pllu = Pllu(pllu_id=0)

        # 准备SiLU表 (不依赖scipy, GELU依赖scipy)
        table, x_min, x_max = make_silu_table(256)

        # 写入L1: range_min(2B) + range_max(2B) + 256条目(512B) at 0x000
        header = np.array([x_min, x_max], dtype=np.float16).tobytes()
        pllu.l1.write_block(0x000, header + table.tobytes())

        # 测试输入 at 0x300 (8×FP16 = 16B)
        test_input = np.array([-2.0, -1.0, -0.5, 0.0, 0.5, 1.0, 2.0, 3.0],
                              dtype=np.float16)
        pllu.l1.write_block(0x300, test_input.tobytes())

        # 微程序
        prog = [
            # SET_LUT R1, 256: 从R1×16加载, count=256
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x000 // 16)),
            encode(Instruction(Opcode.SET_LUT, src1=1, imm=256)),
            # LUT_EXEC: out=R3×16, in=R2×16, count=8
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x300 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=3, imm=0x400 // 16)),
            encode(Instruction(Opcode.LUT_EXEC, dst=3, src1=2, imm=8)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        # 读结果
        result = np.frombuffer(pllu.l1.read_block(0x400, 16), dtype=np.float16)

        # numpy SiLU参考: x * sigmoid(x)
        x = test_input.astype(np.float32)
        expected = x / (1.0 + np.exp(-x))

        np.testing.assert_allclose(result.astype(float), expected,
                                   rtol=0.05, atol=0.05)
```

- [ ] **Step 2: 运行测试确认通过**

Run: `pytest sim/test/test_pllu.py::TestGelu -v`
Expected: ALL PASS

- [ ] **Step 3: 提交**

```bash
git add sim/test/test_pllu.py
git commit -m "test(pllu): SiLU激活验收测试"
```

### Task 5: DMA 通路测试

**Files:**
- Test: `sim/test/test_pllu.py`（追加）

- [ ] **Step 1: 写 DMA 测试**

在 `sim/test/test_pllu.py` 追加：

```python
from sim.l2_sram import L2Sram


class TestDma:
    """DMA 通路测试"""

    def test_dram_to_l1(self):
        """DMA DRAM→L1"""
        dram = bytearray(1024 * 1024)
        dram[0:16] = bytes([0xAB] * 16)

        def dram_read(addr, size):
            return bytes(dram[addr:addr + size])

        pllu = Pllu(pllu_id=0, dram_read=dram_read)
        pllu.dma.set_base(0, 0)  # WEIGHT base=0

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0)),      # src offset
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x100 // 16)),  # L1 dst
            # DMA_REQ: src=R1×16, dst=R2×16, imm=length/16|base_sel|direction
            # length=1(×16=16B), base_sel=0(WEIGHT), direction=0(DRAM→L1)
            encode(Instruction(Opcode.DMA_REQ, src1=1, src2=2, imm=1)),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = pllu.l1.read_block(0x100, 16, is_dma=True)
        assert bytes(result) == bytes([0xAB] * 16)

    def test_l2_to_l1(self):
        """DMA L2→L1"""
        l2 = L2Sram()
        l2.write_block(0x1000, bytes([0xCD] * 32))

        pllu = Pllu(pllu_id=0, l2=l2)

        prog = [
            encode(Instruction(Opcode.LOAD_IMM, dst=1, imm=0x1000 // 16)),
            encode(Instruction(Opcode.LOAD_IMM, dst=2, imm=0x200 // 16)),
            # direction=2(L2→L1), base_sel=0, length=2(×16=32B)
            encode(Instruction(Opcode.DMA_REQ, src1=1, src2=2,
                               imm=2 | (0 << 10) | (2 << 12))),
            encode(Instruction(Opcode.HALT)),
        ]
        pllu.sequencer.load_program(prog)
        pllu.sequencer.run()

        result = pllu.l1.read_block(0x200, 32, is_dma=True)
        assert bytes(result) == bytes([0xCD] * 32)
```

- [ ] **Step 2: 运行测试确认通过**

Run: `pytest sim/test/test_pllu.py::TestDma -v`
Expected: ALL PASS

- [ ] **Step 3: 提交**

```bash
git add sim/test/test_pllu.py
git commit -m "test(pllu): DMA DRAM→L1 + L2→L1通路测试"
```

---

## Chunk 3: PLLUNode 迁移 + 收尾

### Task 6: 删除 pllu_node.py 并迁移测试

**Files:**
- Delete: `sim/pllu_node.py`
- Modify: `sim/test/test_integration_msg.py`

- [ ] **Step 1: 修改 test_integration_msg.py**

替换导入和创建方式：

将文件中所有 `from sim.pllu_node import PLLUNode` 改为 `from sim.pllu import Pllu`。

将所有 `PLLUNode(i, mesh.units[i], barrier)` 改为 `Pllu(i, message_unit=mesh.units[i], barrier_unit=barrier)`。

将 `nodes[0].l1_sram` 改为 `nodes[0].l1`。

将类型注解 `list[PLLUNode]` 改为 `list[Pllu]`。

- [ ] **Step 2: 运行迁移后的集成测试**

Run: `pytest sim/test/test_integration_msg.py -v`
Expected: ALL PASS

- [ ] **Step 3: 删除 pllu_node.py**

```bash
git rm sim/pllu_node.py
```

- [ ] **Step 4: 运行全部测试**

Run: `pytest sim/test/ -v`
Expected: ALL PASS (除3个预存在的scipy失败)

- [ ] **Step 5: 提交**

```bash
git add sim/test/test_integration_msg.py
git commit -m "refactor: PLLUNode→Pllu迁移, 删除pllu_node.py"
```

### Task 7: 更新 PROGRESS.md + sequencer 文档

**Files:**
- Modify: `PROGRESS.md`
- Modify: `sim/sequencer.py` (回调文档补充 set_prec/load_l1_v)

- [ ] **Step 1: 更新 PROGRESS.md**

当前状态改为 "Step 9完成, 准备开始 Step 10"。

- [ ] **Step 2: 补充 sequencer.py 回调文档注释**

在 docstring 的回调列表中补充：
```
"set_prec": (imm) -> None  # 设置全局精度
"load_l1_v": (addr) -> int  # 128-bit向量读取
```

- [ ] **Step 3: 提交**

```bash
git add PROGRESS.md sim/sequencer.py
git commit -m "docs: Step 9完成 — 单PLLU完整集成"
```
