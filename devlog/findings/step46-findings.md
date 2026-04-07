# Step 46: tiny-4 RTL bring-up 进一步收口到指令级 `L2_STORE_V` 半程缺失

## 本轮目标

继续沿 Step 45 的 `trace 对 trace` 方法，把分叉点从“外部 L2 请求”进一步前移到“指令是否真的执行到”。

## 新增验证

在 `test/cocotb_tests/test_pllu_cluster_model.py` 中新增：

- RTL 指令级 `L2_STORE_V` trace（基于内部 `decoder_io_decoded_isL2StoreV + deValid + !stalled`）
- barrier 生命周期计数：
  - `barrier_request_imms`
  - `barrier_release_count`
  - `refresh_events`
- `L2_STORE_V / L2_LOAD_V` trace 地址改为读取内部锁存寄存器，而不是组合输出

## 关键结果

### 1. barrier 生命周期已基本跑通

本轮 RTL 观测：

- `barrier_request_imms=[7696, 7696, 64, 128, 0, 7696, 7696, 64, 128, 0]`
- `barrier_release_count=10`
- `refresh_events=[64, 128, 64, 128]`

说明：

- barrier reset 修复后，release 不再卡死在第一次
- `64/128` full-input refresh 也已稳定触发
- 当前主问题已不再是 barrier 生命周期

### 2. 分叉点已从“请求级”前移到“指令级”

当前 RTL 指令级 `L2_STORE_V` trace 为：

`[[0,16], [1,16], [2,16], [3,16], [0,171], [1,171], [2,171], [3,171], [0,16], [1,16], [2,16], [3,16], [0,171], [1,171], [2,171], [3,171]]`

而 Python sim 参考期望在此基础上**还应再出现一组相同的 16 条**。

也就是说：

- RTL **不是**“执行到了 `L2_STORE_V` 但外部请求被吞掉”
- 而是 **后半段 `L2_STORE_V` 指令本身就没有再次进入执行**

这是当前最重要的收口点。

### 3. `L2_STORE_V` 握手修复并未改变“只执行前半段”这一事实

本轮已对 RTL `Sequencer` 中 `L2_STORE_V` 做了正规修复：

- stall 期间持续申请 L1 向量读
- 命中 `seqGrant` 后再等一拍锁存 `readSync` 数据
- 数据锁存完成后才发 L2 写请求

修复后：

- `L2_STORE_V` 的地址/握手语义更合理
- 但“总共只执行前 16 条、后 16 条未再出现”仍然存在

因此主问题已更倾向于：

> **控制流 / 条件分支 / 循环计数语义分叉**

而非单纯的 `L2_STORE_V` 接口握手。

## 进一步观察

通过 Python sim 的额外脚本可见：

- 程序静态只有两个 `L2_STORE_V` PC：`16` 和 `171`
- 但 Python 动态 trace 中，这两个 PC 的事件序列会重复 **4 轮**
- RTL 当前只复现出 **2 轮**

这说明两边在“重复进入同一静态路径的次数”上已经分叉。

## 当前判断

当前最可能的问题链是：

1. 某个控制流/循环/条件寄存器语义在 RTL 与 Python sim 不一致
2. 导致后半程再次进入 `PC=16/171` 的路径没有发生
3. 最终表现为：
   - barrier 仍能跑完
   - 程序仍能 HALT
   - 但 `L2_STORE_V` 只出现前半段
   - hidden state 明显失配

## 下一步

1. 直接对比 Python sim 与 RTL 在关键控制点的指令级 trace：
   - `PC=0 (outer LOOP_START)`
   - `PC=500 (outer LOOP_END)`
   - `PC=69..151 / 234 / 259` 这些条件分支链
2. 补充分支级 trace：
   - `pc`
   - 相关条件寄存器值
   - 分支是否 taken
3. 以“为何 Python 会再次回到 `PC=16/171`，而 RTL 不会”为唯一调试入口
