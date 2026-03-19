# pllu-chip 项目进度

## 当前状态

Phase 0 仿真器开发 — Step 2 完成，准备开始 Step 3

## 下一步

Step 3: mac.py + test_mac.py
- 8×8 W4A4矩阵乘 = numpy参考值(INT32累加)
- W4A8模式正确
- FP16模式 vs numpy.float16差异<1ULP
- dequant: INT32×FP16 scale → FP16结果正确

## 待办

- Phase 0 Step 3-10 待实现

## 已完成

- Step 2: Sequencer — 40条指令执行, 3级嵌套循环150次正确, 31个测试通过
- Step 1: ISA编解码 — 40条指令encode/decode/assemble/disassemble往返一致, 35个测试通过
- 项目骨架 + Python venv 环境
