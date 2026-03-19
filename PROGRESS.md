# pllu-chip 项目进度

## 当前状态

Phase 0 仿真器开发 — Step 3 完成，准备开始 Step 4

## 下一步

Step 4: vec.py + test_vec.py
- 16种操作码各3个测试用例, 含边界值(overflow/zero/negative)
- GATHER/SCATTER索引正确
- SCALE广播乘正确

## 待办

- Phase 0 Step 4-10 待实现

## 已完成

- Step 3: MAC Array — W4A4/W4A8/FP16三模式+dequant+续累加, 16个测试通过
- Step 2: Sequencer — 40条指令执行, 3级嵌套循环, 31个测试通过
- Step 1: ISA编解码 — 40条指令往返一致, 35个测试通过
- 项目骨架 + Python venv 环境
