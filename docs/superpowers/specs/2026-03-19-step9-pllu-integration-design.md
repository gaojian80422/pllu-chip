# Step 9 设计文档：单 PLLU 完整集成

## 概述

创建 `sim/pllu.py`（Pllu 类），将 Step 1-8 实现的全部 12 个子模块连接到 Sequencer 的 22 个回调，实现单 PLLU 的完整功能仿真。同时创建 `sim/l2_sram.py`（L2 共享存储），删除 `sim/pllu_node.py` 并迁移其测试。

### 关键决策

| 决策 | 选择 | 理由 |
|------|------|------|
| L2 SRAM | Step 9 一起做 | 极简实现(~30行)，DMA 已预留 L2 接口 |
| pllu_node.py | 删除替代 | Pllu 是 PLLUNode 的超集，避免维护两份 |

### 验收标准（dev_guide.md）

1. 手写 GEMM 微程序（8×8 矩阵乘）→ 结果正确
2. 手写 activation 微程序（LUT 查 GELU）→ 结果正确

---

## 1. L2 SRAM

```python
class L2Sram:
    SIZE = 8 * 1024 * 1024  # 8MB

    def __init__(self):
        self.data = np.zeros(self.SIZE, dtype=np.uint8)

    def read_block(self, addr: int, size: int) -> np.ndarray
    def write_block(self, addr: int, data: bytes | np.ndarray) -> None
```

极简实现，与 L1Sram 的 `read_block`/`write_block` 接口对齐。无双缓冲、无 bank 冲突仿真。功能仿真阶段足够。

---

## 2. Pllu 类

### 构造函数

```python
class Pllu:
    def __init__(self, pllu_id: int,
                 dram_read=None, dram_write=None,
                 message_unit=None, barrier_unit=None,
                 l2=None):
```

**内部创建的模块**（每 PLLU 独立拥有）：
- `L1Sram` — 64KB 双缓冲
- `MacArray` — 8×8 脉动阵列
- `LutUnit` — 256 条目查找表
- `PriorityQueue` — top-k
- `FeedbackBus` — 4:4 mux
- `DmaController` — 连接 L1、L2、DRAM 回调

**外部注入的模块**（由 Tile 层共享）：
- `message_unit: MessageUnit` — 由 MeshNetwork 管理
- `barrier_unit: BarrierUnit` — 全局共享
- `l2: L2Sram` — 64 PLLU 共享

### 回调绑定（全部 24 个）

| 回调 | 绑定目标 | 数据流 |
|------|---------|--------|
| `mac_start` | `_on_mac_start` | L1 读权重+激活 → mac.compute() → 结果写回 L1(input_addr处，FP16=16B) |
| `mac_config` | `mac.configure(imm)` | 直接配置 |
| `mac_set_scale` | `_on_mac_set_scale` | L1 读 8×FP16 scale → mac.set_scales() |
| `vec_op` | `_on_vec_op` | L1 读 A/B(各16B) → vec_execute(opcode, a, b) → 结果写回 L1(lane_mask 功能仿真忽略) |
| `lut_exec` | `_on_lut_exec` | L1 读输入 → lut.lookup() → 结果写回 L1 |
| `set_lut` | `_on_set_lut` | L1 读 range_min/max + 表数据 → lut.load_table() |
| `reduce_op` | `_on_reduce_op` | L1 读数据 → reduce_execute(op, data) → 返回 tuple(Sequencer 自行写入寄存器) |
| `pq_push` | `_on_pq_push` | L1 读 src_addr 处 FP16 值作 value, 第二参数 index → pq.push(value, index) |
| `pq_pop` | `pq.pop()` | 返回 (value, index) |
| `pq_reset` | `pq.reset(k)` | 重置队列 |
| `set_route` | `feedback.configure()` | 配置反馈总线路由 |
| `set_prec` | `_on_set_prec` | 设置全局默认精度 imm[1:0]（功能仿真中记录供后续使用） |
| `load_l1_v` | `_on_load_l1_v` | 从 L1 读 128-bit(16B) 向量数据到寄存器 |
| `config_msg` | `_on_config_msg` | 交换参数顺序后调用 message_unit.config_route(entry, config) |
| `send_msg` | `_on_send_msg` | send_msg(payload_addr, length, target, msg_type) → message_unit.send() |
| `wait_msg` | `_on_wait_msg` | 记录等待类型 |
| `barrier` | `barrier_unit.arrive()` | PLLU 到达 barrier |
| `dma_req` | `dma.transfer()` | DMA 传输 |
| `dma_req_2d` | `_on_dma_2d` | 2D DMA（预留） |
| `dma_wait` | 空操作 | 功能仿真中 DMA 同步完成 |
| `swap_buffer` | `l1.swap_buffer()` | 翻转双缓冲 |
| `l1_read_word` | `l1.read_word()` | 16-bit 读 |
| `l1_write_word` | `l1.write_word()` | 16-bit 写 |
| `wait_done` | 空操作 | 功能仿真中计算同步完成 |

### 关键回调实现细节

**`_on_mac_start(weight_addr, input_addr, k_count)`**：
1. 从 L1 读取权重：`k_count` 组 8×8 数据（FP16: k_count×128B, W4A4: k_count×32B, W4A8: k_count×64B）
2. 从 L1 读取激活：`k_count` 组 8 元素（FP16: k_count×16B, W4A4/W4A8: k_count×8B）
3. 调用 `mac.compute(weights, activations, k_count)`
4. 结果 8×FP16 (16B) 写回 L1 at input_addr（设计决策：覆盖输入区域，FP16 dequant 模式下输出与输入等大）

**`_on_vec_op(out_addr, a_addr, b_addr, opcode, lane_mask)`**：
1. 从 L1 读 A 向量 (8×FP16 = 16B at a_addr)
2. 从 L1 读 B 向量 (16B at b_addr)
3. 调用 `vec_execute(opcode, a, b)`
4. 结果写回 L1 at out_addr

**`_on_set_lut(addr, count)`**：
1. 从 L1 读 range_min (2B FP16) + range_max (2B FP16) at addr
2. 从 L1 读 count 个 FP16 条目（紧跟其后）
3. 调用 `lut.load_table(table_data, range_min, range_max)`

**`_on_lut_exec(out_addr, in_addr, count)`**：
1. 从 L1 读 count 个 FP16 输入
2. 调用 `lut.lookup(inputs)`
3. 结果写回 L1 at out_addr

### 构造函数参数说明

所有外部注入参数均可为 None（单 PLLU 单元测试场景）：
- `dram_read=None` → DMA DRAM 方向不可用
- `dram_write=None` → 同上
- `message_unit=None` → 消息回调为空操作
- `barrier_unit=None` → barrier 回调为空操作
- `l2=None` → DMA L2 方向不可用

### check_wakeup()

与 PLLUNode 相同的逻辑：
- `wait_msg` → 检查 RX 缓冲匹配消息
- `barrier` → 检查 barrier 已释放
- `send_busy` → 检查 TX FIFO 有空位

---

## 3. 测试

### test_pllu.py

**测试 1：GEMM 8×8 FP16 矩阵乘**

微程序流程：
```
MAC_CONFIG imm=0b10100  # FP16模式, dequant输出
MAC_START R1, R2, 1     # weight_addr=R1×16, input_addr=R2×16, k_count=1
HALT
```

测试：
1. 在 L1 写入 8×8 FP16 权重矩阵和 8 元素 FP16 输入向量
2. 设置 R1、R2 指向权重和输入地址
3. 执行微程序
4. 从 L1 读取结果，与 `numpy.dot()` 对比

**测试 2：GELU 激活**

微程序流程：
```
SET_LUT R1, 8     # 从R1×16加载8个FP16值的LUT（简化测试）
LUT_EXEC R3, R2, 8  # 对R2×16处的8个输入查表，结果写R3×16
HALT
```

实际测试用 256 条目 GELU 表：
1. 在 L1 写入 range_min/max + 256 条目 GELU 表
2. 在 L1 写入 8 个 FP16 测试输入
3. 执行微程序
4. 结果与 numpy GELU 对比（FP16 精度内 ≈ 2-3 ULP 误差）

**测试 3：VEC ADD 通路验证**

```
VEC_OP R3, R1, R2, 0  # out=R3×16, a=R1×16, b=R2×16, op=ADD
HALT
```

**测试 4：DMA + MAC 流水线**

验证 DMA 从 DRAM 加载数据到 L1，然后 MAC 使用该数据：
```
DMA_REQ R1, R2, imm   # DRAM→L1
MAC_CONFIG ...
MAC_START ...
HALT
```

**测试 5：L2 DMA 通路验证**

验证 L2↔L1 双向 DMA：
```
DMA_REQ R1, R2, imm   # L2→L1 (direction=2)
DMA_REQ R3, R4, imm   # L1→L2 (direction=3)
HALT
```
L2 写入数据 → DMA 到 L1 → 读取验证 → DMA 回 L2 → 读取验证

### pllu_node.py 迁移

- 删除 `sim/pllu_node.py`
- 修改 `sim/test/test_integration_msg.py`：`from sim.pllu import Pllu` 替代 `PLLUNode`
- Pllu 类提供兼容的 `check_wakeup()` 方法

---

## 文件清单

| 文件 | 类型 | 内容 |
|------|------|------|
| `sim/l2_sram.py` | 新增 | L2Sram 8MB 共享存储 |
| `sim/pllu.py` | 新增 | Pllu 完整集成类 |
| `sim/pllu_node.py` | 删除 | 被 Pllu 替代 |
| `sim/test/test_pllu.py` | 新增 | GEMM/GELU/VEC/DMA 验收测试 |
| `sim/test/test_integration_msg.py` | 修改 | PLLUNode → Pllu 迁移 |
