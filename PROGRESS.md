# pllu-chip 项目进度

## 当前状态

**排查 attention Q*K^T score 接近零的 bug — 已定位为 lowering 逻辑问题，非精度问题**

- 混合精度架构已实现: MAC FP32累加 + Reduce FP32 SUM + VEC FP32内部计算
- 全量 2266 测试通过
- **P0 bug**: attention pos>=1 时 Q*K^T score ≈ 0（应该 ~150），导致 softmax 50/50 均分，输出乱码
- pos=0 完全正确（不涉及 KV cache 读取），pos>=1 单层 cos_sim 从 0.9998 降到 0.845

## 待解决问题

- **P0 attention score 接近零**: K 迭代循环中 MAC Q*K^T 输出 ~1e-4（CPU ~150），差 100 万倍。KV cache L2 写入正确，问题在 MAC 输入（Q/K 向量可能被覆盖或地址错误）或 MAC 配置
- **下一步**: dump K 迭代循环中 MAC 的 L1 输入数据（R8=权重地址, R9=激活地址），对比 Q 和 K 的实际值
- RTL 预存在 weightWrRow 编译错误（P2）
- hardware_spec + RTL 需同步 VEC/LUT FP32 模式

## 已完成

- **混合精度架构**: MAC FP32累加器 + Reduce FP32 SUM + VEC内部FP32计算
- **PUSH/POP 栈指令**: ISA + Sequencer + 编译器 + RTL 全链路
- **L2 reduce 循环化**: PUSH/POP 保存 R8/R9
- **peephole 3 个 bug 修复**: imm16 丢失 + 常量折叠循环计数器 + BRANCH_IF 偏移
- **symbolic loop BRANCH_IF 偏移修复**: pos>=2 无限循环
- **Overlay 机制**: 仿真器+编译器+推理框架+集成测试
- **RTL FP32**: MAC FP32累加器 + Reduce FP32 SUM + Fp16Ops FP32运算库
- 历史修复详见 git log

## 关键排查线索 (供下次会话使用)

attention score 接近零的排查数据:
- KV cache L2 写入正确（PLLU K 值和 CPU 匹配，FP16 精度内）
- K 迭代循环: PC 110-120, MAC_START(R8, R9, imm=8)
- 循环前 R7=0(K DMA src), R8=512(L1 weight), R9=0(L1 activation)
- MAC 输出 scores: [-9e-5, -1e-4, 0, 0, 0, 0, 0, 0]（应该 ~150）
- **怀疑**: Q 向量在 L1[R9=0] 可能被覆盖，或 K 向量 DMA 加载地址错误
- 对比脚本: scripts/debug_pos2_fast.py (可改造为 attention dump)
