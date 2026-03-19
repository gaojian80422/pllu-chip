# pllu-chip 项目进度

## 当前状态

Phase 0 仿真器开发 — Step 7 完成，准备开始 Step 8

## 下一步

Step 8: message.py + barrier.py + test对应测试
- 消息发送/接收/路由表匹配
- WAIT_MSG挂起直到匹配消息到达
- Barrier: 64个"完成"信号全到达后释放

## 待办

- Phase 0 Step 8-10 待实现

## 已完成

- Step 7: Feedback+L1+DMA — 反馈总线路由、L1双缓冲、DMA传输, 13个测试通过
- Step 6: Reduce+PQ — 6种归约+top-k队列, 22个测试通过
- Step 5: LUT — 256条目查表+插值, 13个测试通过
- Step 4: VEC ALU — 15种操作, 44个测试通过
- Step 3: MAC Array — W4A4/W4A8/FP16+dequant, 16个测试通过
- Step 2: Sequencer — 40条指令, 3级嵌套循环, 31个测试通过
- Step 1: ISA编解码 — 40条指令往返一致, 35个测试通过
