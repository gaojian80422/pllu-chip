# pllu-chip 项目进度

## 当前状态

Phase 0 仿真器开发 — Step 4 完成，准备开始 Step 5

## 下一步

Step 5: lut.py + test_lut.py
- 加载GELU/SiLU/Sigmoid表 → 查表+线性插值
- vs numpy实现的最大绝对误差 < 2^-10 (FP16精度)

## 待办

- Phase 0 Step 5-10 待实现

## 已完成

- Step 4: VEC ALU — 15种操作(含GATHER/SCATTER/SCALE/CAST), 44个测试通过
- Step 3: MAC Array — W4A4/W4A8/FP16+dequant, 16个测试通过
- Step 2: Sequencer — 40条指令, 3级嵌套循环, 31个测试通过
- Step 1: ISA编解码 — 40条指令往返一致, 35个测试通过
- 项目骨架 + Python venv 环境
