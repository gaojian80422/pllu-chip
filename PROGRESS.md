# pllu-chip 项目进度

## 当前状态

**P0 attention Q*K^T 多重 bug 已修复**

- 混合精度架构已实现: MAC FP32累加 + Reduce FP32 SUM + VEC FP32内部计算
- 全量 2266 测试通过
- Q*K^T 修复: VEC MUL+REDUCE SUM + 零初始化 + FP32累加 + sqrt(head_dim)缩放
- "床前明": 修复前→"的光" / 修复后→"火候" / CPU参考→"月光" (FP16精度差)

## 待解决问题

- **P1 FP16 精度**: attention 输出仍有精度差 (PLLU 得 CPU top2/3 而非 top1)，需 score*V 升级 FP32
- RTL 预存在 weightWrRow 编译错误（P2）
- hardware_spec + RTL 需同步 VEC/LUT FP32 模式

## 已完成

- **混合精度架构**: MAC FP32累加器 + Reduce FP32 SUM + VEC内部FP32计算
- **PUSH/POP 栈指令**: ISA + Sequencer + 编译器 + RTL 全链路
- **L2 reduce 循环化**: PUSH/POP 保存 R8/R9
- **peephole 3 个 bug 修复**: imm16 丢失 + 常量折叠循环计数器 + BRANCH_IF 偏移
- **symbolic loop BRANCH_IF 偏移修复**: pos>=2 无限循环
- **Q*K^T VEC-based 修复**: 解决双缓冲+权重布局双重 bug (详见 devlog/findings/attention-pos1-debug.md)
- **Overlay 机制**: 仿真器+编译器+推理框架+集成测试
- **RTL FP32**: MAC FP32累加器 + Reduce FP32 SUM + Fp16Ops FP32运算库
- 历史修复详见 git log

## 关键排查线索 (供下次会话使用)

Q*K^T 根因已确认并修复:
- **Bug 1 双缓冲**: DMA 写 K 到 DMA 半区，MAC 从计算半区读旧数据
- **Bug 2 权重布局**: KV cache token-major 与 MAC 的 (k_count,8,8) reshape 不兼容
- **修复**: 用 VEC MUL + REDUCE SUM 逐 token 计算点积（同 score*V 方案），用 _dma_visible_slot 解决双缓冲
- 修改文件: tile_analysis.py, tile_expansion.py, op_lowering.py
- 详见 devlog/findings/attention-pos1-debug.md
