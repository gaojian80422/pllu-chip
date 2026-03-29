# pllu-chip 项目进度

## 当前状态

**P0 attention Q*K^T 4 重 bug 已修复，精度问题待优化**

- 全量 2266 测试通过
- Q*K^T 完全重写: VEC MUL + REDUCE SUM + 零初始化 + FP32累加 + ÷sqrt(head_dim)
- "床前明": 修复前→"的光" / 修复后→"火候" / CPU参考→"月光"
- pos=0 精确匹配 CPU; pos>=1 得 CPU top2/3 (FP16 精度限制)

## 待解决问题

- **P1 FP16 精度**: score*V 仍用 FP16 VEC SCALE+ADD，需升级 FP32 以进一步缩小 PLLU 与 CPU 的差距
- RTL weightWrRow 编译错误（P2）
- hardware_spec + RTL 需同步 VEC/LUT FP32 模式

## 已完成

- **Q*K^T VEC-based 重写**: 4 个 bug 修复 (详见 devlog/findings/attention-pos1-debug.md)
- **混合精度架构**: MAC FP32累加器 + Reduce FP32 SUM + VEC内部FP32计算
- **PUSH/POP 栈指令**: ISA + Sequencer + 编译器 + RTL 全链路
- **Overlay 机制**: 仿真器+编译器+推理框架+集成测试
- **RTL FP32**: MAC FP32累加器 + Reduce FP32 SUM + Fp16Ops FP32运算库
- 历史修复详见 git log

## 关键排查线索 (供下次会话使用)

Q*K^T 已修复的 4 个 bug:
1. **双缓冲错位**: DMA 写 K 到 DMA 半区，MAC 从计算半区读旧数据 → 改用 `_dma_visible_slot`
2. **权重布局不匹配**: KV cache token-major 与 MAC (k_count,8,8) 不兼容 → 改用 VEC MUL 逐 token 点积
3. **stale score 泄漏**: lane R2+1..7 未清零，被 score*V 当 weight → 循环前清零全 8 lane
4. **÷sqrt(head_dim) 遗漏**: attention pattern matching 吞掉 scale op → REDUCE 后 FP16 指数减法

精度差 (P1) 下一步: score*V 的 VEC SCALE+ADD 升级 FP32 (参考 `_lower_attention_value_head_local`)
修改文件: tile_analysis.py, tile_expansion.py, op_lowering.py
详见 devlog/findings/attention-pos1-debug.md
