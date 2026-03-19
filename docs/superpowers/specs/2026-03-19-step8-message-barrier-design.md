# Step 8 设计文档：消息接口 + Barrier 同步

## 概述

为 PLLU-T1 仿真器实现消息接口（4 端口 Mesh 邻居直连）和 Barrier 同步（树形归约），包括完整 8×8 Mesh 网络的周期精确仿真。

### 关键决策

| 决策 | 选择 | 理由 |
|------|------|------|
| Mesh 仿真粒度 | 完整逐跳路由 | 反映真实硬件拓扑 |
| Barrier 精度 | 精确树形归约（6 周期） | 与项目周期精确风格一致 |
| 测试规模 | 参数化 Mesh（2×2 到 8×8） | 单元测试快，集成测试验证完整规模 |
| 模块架构 | 分层 5 类 | 职责单一，可独立测试 |

### ISA 指令（已在 isa.py 中定义）

- **CONFIG_MSG (0x13)**：配置 8 条目路由表，src1=配置值, imm[2:0]=条目号
- **SEND_MSG (0x1F)**：发送消息，src1=L1 数据地址(R[src1]×16), src2=长度(R[src2]×16B, 最大256B), imm[5:0]=目标 ID, imm[8:6]=消息类型
- **WAIT_MSG (0x1D)**：等待特定类型消息到达，imm[2:0]=消息类型
- **BARRIER (0x1E)**：同步屏障，imm=0 全局，imm>0 分组

---

## 1. 消息数据结构与端口

### Message 数据结构

每个 flit 为 144-bit（16-bit header + 128-bit payload），完整消息由 1-16 个 flit 组成，payload 最大 256B：

```python
@dataclass
class Message:
    msg_type: int    # [2:0] 消息类型 0-7
    src_id: int      # [8:3] 发送者 PLLU ID
    length: int      # [12:9] payload 长度（16B 单位，0-15）
    payload: bytes   # 最大 256B（length × 16）
```

### MessagePort

单个方向的发送/接收 FIFO：

- 发送缓冲：4 slot FIFO，满时 `tx_full=True`
- 接收侧由 MessageUnit 统一管理
- 4 个端口映射：Port 0=North, 1=East, 2=South, 3=West

### MessageUnit

单 PLLU 的消息控制器：

- **4 个发送 FIFO**（每端口 4 slot）
- **1 个共享接收缓冲**（4 slot，所有端口合并入队）
- **8 条目路由表**：`(match_type[2:0], match_src[5:0], output_port[2:0], enable)`
- `send(payload_addr, length, target_id, msg_type, l1_sram) -> bool`：从 L1 读数据，查路由表选端口，入队 TX。返回 True 成功，False 表示 TX FIFO 满。路由表无匹配条目时设置 `error_status[2]=route_fail`
- `check_wait(msg_type) -> Message | None`：检查接收缓冲中是否有匹配消息，有则出队返回
- `config_route(entry, config_value)`：写路由表条目
- 统计：`ctr_stall_msg`（等待消息的周期数）

---

## 2. Mesh 网络

### MeshNetwork

参数化 N×M 网格：

```python
class MeshNetwork:
    def __init__(self, rows=8, cols=8):
        self.rows = rows
        self.cols = cols
        self.units: list[MessageUnit]  # rows × cols 个消息单元
```

### 邻居连接

- 非环绕（非 torus），边界端口无连接
- 节点 (r, c) 的邻居：
  - North: (r-1, c) — Port 0
  - East: (r, c+1) — Port 1
  - South: (r+1, c) — Port 2
  - West: (r, c-1) — Port 3
- PLLU ID = r × cols + c

### 消息转发

- `tick()`：每次调用 = 1 个时钟周期
- 每个节点的每个 TX FIFO 非空时，取队首消息投递到邻居 RX
- 中间节点收到非自身目标的消息，再次查本地路由表转发
- 延迟：1 周期/hop（Manhattan distance）
- 路由完全由软件配置（CONFIG_MSG），仿真器不做自动路由

---

## 3. Barrier 单元

### BarrierUnit

```python
class BarrierUnit:
    def __init__(self, num_pllus=64):
        self.arrived: set[int] = set()
        self.barrier_mask: int = (1 << num_pllus) - 1  # 默认全部参与
        self.timeout_threshold: int = 100_000
        self.cycle_count: int = 0
        self.release_countdown: int = 0  # 6 周期归约延迟
```

### 同步流程

1. PLLU 执行 BARRIER → `arrive(pllu_id, imm)`
2. `imm=0`：使用 `barrier_mask` 寄存器中的掩码（默认全部 PLLU 参与，可由 RISC-V MMIO 配置）
3. `imm>0`：分组 barrier，仅检查 `barrier_mask` 中置位的 PLLU
4. 到达的 PLLU 进入挂起状态（Sequencer PC 不前进）
5. 所有参与者到达 → 启动 6 周期倒计时 → 倒计时结束统一释放

### 超时

- 从第一个 `arrive()` 开始计数
- 超过 100K 周期未全部到达 → `error_status[3]=barrier_timeout`
- 释放所有已挂起的 PLLU

### 状态

- `is_waiting(pllu_id) -> bool`
- `ctr_stall_barrier`：每 PLLU 独立统计等待周期

---

## 4. Sequencer 集成

### 挂起逻辑（修改 sim/sequencer.py）

新增状态字段：
```python
self.stalled = False
self.stall_reason = None  # "wait_msg" | "barrier" | "send_busy"
```

行为变更：
- `step()` 入口：`if self.stalled: return`（PC 不前进）
- `WAIT_MSG`：回调后设置 `stalled=True, stall_reason="wait_msg"`
- `BARRIER`：回调后设置 `stalled=True, stall_reason="barrier"`
- `SEND_MSG`：如果 TX FIFO 满（回调返回 False），设置 `stalled=True, stall_reason="send_busy"`。需将 sequencer.py 中 `send_msg` 回调签名从 `-> None` 改为 `-> bool`
- `resume()`：外部调用，清除 stalled 状态

### PLLUNode（sim/pllu_node.py）

测试用集成容器，组装各模块：

```python
class PLLUNode:
    def __init__(self, pllu_id, message_unit, barrier_unit):
        self.pllu_id = pllu_id
        self.l1_sram = L1Sram()
        self.sequencer = Sequencer(callbacks={...})
        self.message_unit = message_unit
        self.barrier_unit = barrier_unit
```

职责：
- 绑定 Sequencer 回调到 MessageUnit/BarrierUnit 方法
- 在每周期检查唤醒条件（消息到达 → resume；barrier 释放 → resume）

### 顶层 tick 驱动（测试中使用）

```
每周期:
  1. 每个 PLLUNode.sequencer.step()
  2. mesh.tick()      — 转发所有端口消息
  3. barrier.tick()   — 推进归约/超时计数
  4. 每个 PLLUNode 检查唤醒条件
```

---

## 5. 测试策略

### 第 1 层：单元测试（无 Mesh）

- Message 构造与序列化
- TX FIFO 入队出队、满/空判断
- 路由表配置、匹配逻辑、enable/disable
- BarrierUnit 到达计数、分组掩码、超时检测

### 第 2 层：小规模集成（2×2 Mesh）

- 直连消息发送接收
- WAIT_MSG 挂起 + 消息到达后唤醒
- CONFIG_MSG 路由表配置后发送
- 多跳路由（A→D 经 B 或 C 转发）
- SEND_MSG TX 满时挂起 + 空位后恢复

### 第 3 层：完整规模验证（8×8 Mesh）

- 64 PLLU 全局 barrier：全部到达后 6 周期释放
- 分组 barrier：部分 PLLU 参与
- barrier 超时：缺少一个 PLLU 触发超时错误
- 多跳延迟验证：对角线节点 delay = manhattan_distance

### 验收标准映射

| 验收标准 | 测试层 |
|---------|--------|
| 消息发送/接收/路由表匹配 | 第 1+2 层 |
| WAIT_MSG 挂起直到匹配消息到达 | 第 2 层 |
| 64 PLLU barrier 全到达后释放 | 第 3 层 |

预估测试数量：20-25 个

---

## 文件清单

| 文件 | 类型 | 内容 |
|------|------|------|
| `sim/message.py` | 新增 | Message, MessagePort, MessageUnit |
| `sim/mesh.py` | 新增 | MeshNetwork |
| `sim/barrier.py` | 新增 | BarrierUnit |
| `sim/pllu_node.py` | 新增 | PLLUNode 测试集成容器 |
| `sim/sequencer.py` | 修改 | 新增 stalled/resume 挂起逻辑 |
| `sim/test/test_message.py` | 新增 | 消息单元+集成测试 |
| `sim/test/test_barrier.py` | 新增 | Barrier 单元+集成测试 |
| `sim/test/test_mesh.py` | 新增 | Mesh 网络+完整规模测试 |
