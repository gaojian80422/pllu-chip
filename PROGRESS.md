# pllu-chip 项目进度

## 当前状态

Phase 0 仿真器开发 — Step 1 完成，准备开始 Step 2

## 下一步

Step 2: sequencer.py + test_sequencer.py
- NOP/LOAD_IMM/MOVE/ADD_R/BRANCH_IF/LOOP正确执行
- 3级嵌套循环(10×5×3=150次)计数正确

## 待办

- P2: hardware_spec.md 指令计数"35条"应为"40条"（文档错误，不阻塞开发）
- Phase 0 Step 2-10 待实现

## 已完成

- Step 1: ISA编解码 — 40条指令encode/decode/assemble/disassemble往返一致，35个测试全部通过
- 项目骨架 + Python venv 环境
