# pllu-chip 项目进度

## 当前状态

Phase 0 仿真器开发 — Step 6 完成，准备开始 Step 7

## 下一步

Step 7: feedback.py + l1_sram.py + dma.py + test_dma.py
- SET_ROUTE配置后数据正确路由
- L1双缓冲: SWAP_BUFFER后地址映射正确切换
- DMA: 模拟DRAM→L1传输, 数据一致

## 待办

- Phase 0 Step 7-10 待实现

## 已完成

- Step 6: Reduce+PQ — SUM/MAX/ARGMAX/PREFIX_SUM+top-k优先队列, 22个测试通过
- Step 5: LUT — 256条目查表+线性插值, 13个测试通过
- Step 4: VEC ALU — 15种操作, 44个测试通过
- Step 3: MAC Array — W4A4/W4A8/FP16+dequant, 16个测试通过
- Step 2: Sequencer — 40条指令, 3级嵌套循环, 31个测试通过
- Step 1: ISA编解码 — 40条指令往返一致, 35个测试通过
- 项目骨架 + Python venv 环境
