# pllu-chip 项目进度

## 当前状态

Phase 0 仿真器开发 — Step 5 完成，准备开始 Step 6

## 下一步

Step 6: reduce.py + priority_queue.py + test_reduce.py
- SUM/MAX/ARGMAX对8个随机值正确
- PREFIX_SUM正确
- 多轮归约(256个值做全局ARGMAX)
- 优先队列: push 100个值, pop得到top-8, 排序正确

## 待办

- Phase 0 Step 6-10 待实现

## 已完成

- Step 5: LUT — 256条目查表+线性插值, GELU/SiLU/Sigmoid精度达标, 13个测试通过
- Step 4: VEC ALU — 15种操作, 44个测试通过
- Step 3: MAC Array — W4A4/W4A8/FP16+dequant, 16个测试通过
- Step 2: Sequencer — 40条指令, 3级嵌套循环, 31个测试通过
- Step 1: ISA编解码 — 40条指令往返一致, 35个测试通过
- 项目骨架 + Python venv 环境
