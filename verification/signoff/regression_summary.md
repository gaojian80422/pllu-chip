# 全量回归结果摘要

**芯片**: PLLU-T1  
**日期**: 2026-04-01  
**阶段**: Phase 6 Signoff

---

## 测试结果

| 套件 | passed | skipped | xfailed | failed | 耗时 |
|------|--------|---------|---------|--------|------|
| sim/test/ + compiler/tests/pytest/ (全量) | **2976** | 40 | 1 | **0** | 150s |
| sim/test/ -m nightly | **93** | — | — | **0** | 1.1s |

**结论**: 全量回归 0 失败，绿灯通过。

---

## 测试套件覆盖范围

### 仿真器测试 (sim/test/)

| 模块 | 测试文件数 | 覆盖内容 |
|------|-----------|---------|
| ISA/Sequencer | 4 | 44条指令编解码、循环栈、FSM |
| MAC Array | 3 | W4A4/W4A8/FP16 三模式 bit-exact |
| VEC ALU | 4 | 16种操作、FP16边界、随机验证 |
| LUT | 4 | 256条目、插值、随机验证 |
| Reduce | 3 | sum/max/argmax/prefix_scan |
| DMA | 5 | L1↔L2↔DRAM 传输、边界、随机 |
| L1 SRAM | 3 | 时隙调度、双缓冲、OOB |
| L2 | 2 | 地址解码、ECC、随机 |
| Barrier | 3 | 同步、超时、随机 |
| Message | 3 | 邻居直连、队列、随机 |
| E2E | 10 | 多token、背压、稳定性、Attention |
| 异常 | 2 | 非法指令、ECC纠错、随机 |
| Transformer | 2 | FFN、LayerNorm、Transformer层 |
| 随机验证 | 16 | 9个域全随机 (nightly标记) |
| 回归基础设施 | 3 | CoverageDb、随机生成器、失败收集 |

### 编译器测试 (compiler/tests/pytest/)

| 模块 | 测试数 | 覆盖内容 |
|------|-------|---------|
| ONNX Importer | ~50 | 算子映射、Qwen/Llama 模型配置检测 |
| GQA Patterns | 12 | GQA 2:1/4:1 编译 |
| Linalg to PlluHigh | 4 | torch-mlir 集成 |
| PlluHigh Lowering | ~200 | 算子到 ISA 的完整 Lowering |
| E2E 模型编译 | 19 | Llama 缩小版 E2E + Qwen E2E |
| 边界维度 | 46 | 极端维度、对齐边界 |
| 错误诊断 | ~30 | 3类 silent fail 修复验证 |

---

## 历史回归对比

| 里程碑 | 测试数 | 失败 |
|--------|-------|------|
| Phase 1 完成 | ~800 | 0 |
| Phase 2 完成 | ~1200 | 0 |
| Phase 3 完成 | 2855 | 0 |
| Phase 4 完成 | 2976 | 0 |
| Phase 5 完成 | 2976 | 0 |
| **Phase 6 (本次)** | **2976** | **0** |

---

## 运行命令

```bash
unset PYTHONPATH && source compiler/.venv311/bin/activate
python -m pytest sim/test/ compiler/tests/pytest/ -v --tb=short -q
```

*原始输出最后行: `2976 passed, 40 skipped, 1 xfailed, 37 warnings in 150.29s`*
