# MacArrayV2 cocotb 测试失败根因分析

## 现象

MacArrayV2 cocotb 测试 11/14 FAIL，RTL 输出全零。3 个通过的测试（NaN/Inf/scale特殊值）仅因断言宽松（接受 0 作为输出）而未报错。

## 根因 1：测试 harness 不匹配 V2 逐行加载接口

V1 在 IDLE→COMPUTE 单周期内一次性读取 256-bit `io.weights`。
V2 改为 LOAD_WEIGHT 阶段 8 周期逐行加载，每周期从 `io.weights` 低位读取一行：
- INT4: 低 32 bits（8×4-bit）
- FP16: 低 128 bits（8×16-bit）

测试写 V1 时一次性 pack 全部 256 bits，V2 每周期只读低位，导致所有行加载了 row 0 的数据。

## 根因 2：双缓冲机制未处理

V2 使用 pe/shadow 双缓冲。LOAD_WEIGHT 写入**非活跃组**（shadow），COMPUTE 读**活跃组**（pe）。
复位后 pe 组全零，首次 LOAD_WEIGHT 写入 shadow，COMPUTE 读 pe（全零）→ 输出全零。

必须用 `kCount=1` 触发两轮计算：第一轮加载到 shadow + swap，第二轮才从 active 组读到正确权重。

## 修复

- `run_mac_int()`: 逐行喂权重 + kCount=1 两轮策略
- `run_mac_fp16_matmul()`: 单次 start + 8 周期逐行送 FP16 权重 + kCount=1
- 不改 RTL

## 影响

14/14 PASS（Verilator + Icarus 双仿真器确认）。
