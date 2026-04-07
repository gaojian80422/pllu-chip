# RTL 模型 bring-up：trace 对 trace 收口计划

> 目标：对 `tiny-4` 路径使用统一、可复用的事件 trace 调试法，定位 Python sim 与 RTL `PlluClusterModelSim` 的首个行为分叉点。

## 背景

- 当前已完成：
  - debug bootstrap（IRAM/L1/寄存器）
  - `modelSim` 专用配置
  - `tiny-4` 编译产物与 RTL 装载链
  - 缺失 ISA：`PUSH/POP/LOAD_IMM16/LOAD_L1_R/STORE_L1_R`
- 当前状态：
  - `tiny-4` 能在 RTL 上执行到 `HALT`
  - barrier 生命周期与 refresh 基本补齐
  - 但最终 hidden state 仍未与 Python sim 对齐

## 调试原则

1. 不继续凭感觉补 testbench glue
2. 先记录事件序列，再比较首个分叉
3. 优先比较：
   - `DMA_REQ`
   - `L2_LOAD_V`
   - `L2_STORE_V`
   - `BARRIER imm`

## 执行步骤

- [ ] 在 Python sim fixture 生成脚本中加入 trace 记录，导出 `dma/l2/barrier` 事件序列
- [ ] 在 `test_pllu_cluster_model.py` 的 RTL 外设模型中记录对应 trace
- [ ] 对比两侧 trace，找出第一处地址/长度/次序不一致
- [ ] 若 trace 一致但 hidden 仍错，继续下钻到算子级输出（MAC/VEC/LUT/Reduce）
- [ ] 把首个失真点和结论回写 `devlog/findings`

## 验收

- 能明确回答“tiny-4 首个行为分叉发生在什么事件”
- 后续修复以该分叉点为唯一入口，不再靠全链路猜测
