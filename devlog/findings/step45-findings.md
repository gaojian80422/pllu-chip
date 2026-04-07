# Step 45: tiny-4 RTL bring-up 收口到首个 trace 分叉

## 本轮目标

不再用最终 hidden state 猜问题，而是把 Python sim 与 RTL 的关键事件序列直接对比，找到**首个行为分叉点**。

## 新增方法

在 `test/cocotb_tests/test_pllu_cluster_model.py` 中加入：

- Python sim fixture trace 导出
  - `dma_req`
  - `l2_load_v`
  - `l2_store_v`
  - `barrier`
- RTL cocotb 侧对应 trace 记录
- 优先比较 `L2_STORE_V / L2_LOAD_V / DMA_REQ`

同时补齐/修正了 testbench 中的系统 glue：

- barrier marker 捕获不再依赖瞬时 `barrierImm`
- barrier 生命周期对齐 Python `Tile.run()`：
  - 记录 request marker
  - 统计 release
  - 在 PLLU 退出 barrier stall 后脉冲 `io_barrierReset`
- full-input refresh (`64/128`) 已确认触发

## 关键发现

### F1: barrier 生命周期现在已基本对齐

RTL 侧实际观测到：

- `barrier_request_imms = [7696, 7696, 64, 128, 0, 7696, 7696, 64, 128, 0]`
- `barrier_release_count = 10`
- `refresh_events = [64, 128, 64, 128]`

说明：

1. tiny-4 两层路径的 barrier 序列已经完整出现
2. `64/128` 对应的 full-input refresh 已被 testbench 正确执行
3. barrier 不再停留在“只 release 一次不 reset”的错误状态

### F2: 当前最早可确认的分叉已经收口到 `L2_STORE_V` trace

当前测试最早失败点不是最终 hidden，而是：

`l2_store_v trace mismatch at 16`

现象：

- Python sim 期望的 `l2_store_v` 共 32 条
- RTL 实际只出现前 16 条
- 前 16 条事件本身是匹配的

这说明：

1. bring-up 前半段的 `L2_STORE_V` 语义和地址形成**不是完全错的**
2. 问题更像是：
   - 某段后续控制流/循环没有按预期再次触发 `L2_STORE_V`
   - 或某个 RTL 请求/stall 生命周期导致中段后的 `L2_STORE_V` 被吞掉

### F3: 之前看到的 `DMA_REQ` 分叉不是最终首差

在把 trace 格式统一为字节语义、并补齐 `L2_STORE_V` 的 `l1_addr` 后，
更早的分叉点前移到了 `L2_STORE_V` 数量缺失。

也就是说，当前应优先盯：

> **为什么 RTL 只执行了前 16 条 `L2_STORE_V`，而 Python sim 执行了完整 32 条。**

## 当前判断

这更像是以下两类问题之一：

1. **控制流/循环语义差异**
   - 某段 `LOOP_START/END / BRANCH_IF / CMP_R` 在 RTL 与 Python sim 仍有偏差
   - 结果是后半段 `L2_STORE_V` 未再进入执行

2. **L2 请求生命周期差异**
   - 某次 `L2_STORE_V` 后，RTL `req/done/stall` 没有像 Python sim 那样完成下一次请求切换
   - 导致后续同类请求未被发出

## 下一步

1. 给 `L2_STORE_V` trace 加上对应的 `debugPc` / 指令索引，确认缺的是哪一条微程序路径
2. 比较 Python sim 与 RTL 在第 16 条 `L2_STORE_V` 前后的：
   - `pc`
   - `stallType`
   - 相关分支寄存器
3. 若 PC 流开始分叉，优先查控制流/循环
4. 若 PC 流未分叉但 `l2Req` 生命周期分叉，优先查 `L2_STORE_V` 的 RTL 握手语义
