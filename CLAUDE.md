# PLLU-T1 AI推理加速芯片项目

## 项目简介

PLLU-T1是一颗28nm AI推理加速芯片。64个可编程处理单元(PLLU)通过8×8 Mesh互联，配合4颗LPDDR5-6400 DRAM(87GB/s)，通过GbE连接Host PC进行LLM推理。

## 语言要求
- 交互语言用中文
- 除代码外其他用中文，文档，代码注释等

## 任何时候忽略 `archive` 归档目录，除代码入库外

## **所有代码/脚本/文档等都需要按照常规设计做，临时调试除外**

## 工作流

- 新会话先读 `PROGRESS.md`
- 简单明确的任务直接做，
  复杂任务使用 superpowers skills（brainstorming → writing-plans → executing-plans）
  调试类任务使用superpowers skills调试技能
- 重要发现立即写入 `devlog/findings/phaseN-name-stepN-name.md`，不攒到最后
- Step 完成后更新 `PROGRESS.md` + 如有值得记录的方法论洞见，不要为写而写，值得记录的简洁描述进入 `devlog/methodology.md`
- 阶段性达成则代码入库

## 问题管理

实验验证后必须显式执行问题识别与分级，确保重要问题不被埋没在 findings 中。

| 级别 | 含义 | 处理时机 | 示例 |
|------|------|---------|------|
| **P0 阻塞** | 阻止当前 Step 继续 | 立即解决 | 核心机制不工作、测试无法通过 |
| **P1 重要** | 影响设计/架构 | 当前 Step 内解决 | 阈值跨域失效、机制触发条件不合理 |
| **P2 改进** | 设计债务 | 记录到 PROGRESS.md | 性能优化、边界情况处理 |
| **P3 观察** | 有价值的观察 | 记录到 devlog | 非预期但不影响功能的现象 |

## PROGRESS.md 防膨胀规则

PROGRESS.md 是状态快照，不是 devlog 副本。

**只允许包含**：当前阶段、每 Step 一行状态摘要、待解决问题（P2+）、已完成列表、下一步规划。

**禁止包含**：详细发现、数据表格、文件列表、已解决问题的历史。超过 50 行需审查，把已经完成的任务移到 `DONE.md`

## 入库相关
- 使用 git mv 可跟踪，除非该文件确实要删除
- 永远不要使用 git push -f
- 入库时候 commit 代码然后 push

## 关键文档

- `docs/hardware_spec.md` — **硬件规格冻结文档**（唯一技术规范，812行）。ISA编码、模块接口、寄存器映射、时钟域、数据流全部在此。任何编码问题先查此文档。
- `docs/dev_guide.md` — **开发指南**（开发方法，396行）。目录结构、开发顺序、验收标准、设计约束。
- `docs/pre-tapeout-checklist.md` — **流片前检查列表**
- `archive` — 所有归档文件存放在此

### 验收标准

- ISA：44条指令编解码往返一致
- MAC：W4A4/W4A8/FP16三种模式 vs numpy参考值bit-exact
- 完整Transformer层：vs llama.cpp参考余弦相似度 > 0.99
- 所有测试用 `pytest sim/test/` 运行

## 编译器架构约束（核心，必须遵守）

### 分层原则

| 层 | 职责 | 允许 | 禁止 |
|----|------|------|------|
| **PlluHigh Op** | 纯数学语义 | M/K/N/precision 等数学参数 | 数据位置、硬件寄存器、DMA 策略 |
| **数据搬运 Op** | 显式内存操作 | 通用的 L2Load/DramLoad/L2Store | 以算法命名的搬运（如 ~~KvCacheStoreOp~~） |
| **Lowering Pass** | 硬件决策 | 根据 op 参数决定 tiling/DMA/循环策略 | 根据"这是哪个算法"做不同处理 |
| **Frontend** | 语义知识 | 模型结构、算子图分析、标注生成 | 生成硬件指令 |

### 具体规则

1. **计算 Op 纯数学**: GemmOp(m,k,n,precision) 不携带 data_source 等硬件标注。数据来自哪里由**前后的数据搬运 Op** 决定，不是 GemmOp 自身的属性。
2. **数据搬运与计算分离**: "从 L2 加载数据"是独立的 Op（如 InputLoadOp），不是 GemmOp 的标注。Lowering pass 独立编译每个 Op。
3. **硬件决策在 lowering**: 静态循环（LOOP_START）vs 动态循环（BRANCH_IF）、DMA 路由、寄存器分配——全部由 lowering pass 根据 op 参数推导，不由 frontend 直接指定。
4. **禁止算法命名 Op**: Op 名不含算法名（如 ~~AttentionScoreOp~~、~~KvCacheStoreOp~~）。判断标准：把 Op 用在完全不同的算法中，名字是否还合理？
5. **符号维度表达运行时变量**: GemmOp 的 K 维可以是符号值（运行时确定），tile_expansion 据此生成动态循环。不需要专用 Op。
6. **设计审查检查点**: 新增 PlluHigh Op 前必须回答——(a) 能否用现有 Op + 数据搬运 Op 组合表达？(b) 名字放到其他算法中是否仍然合理？(c) 是否把硬件决策放进了 Op 定义？

## 技术栈

- **仿真器/测试**: Python 3.10+, numpy, pytest
- **RTL**: SpinalHDL (Scala 2.12, sbt), Verilator, cocotb, SymbiYosys
- **编译器**: Python 3.12 (venv: `compiler/.venv312/`), LLVM/MLIR 19.1.1
  - MLIR Python bindings: `mlir-python-bindings` **22.x** (预编译 wheel, mlir-wheels 社区项目)
  - MLIR C++ Dialect: TableGen/ODS + pybind11, CMake 构建 (`compiler/build/`)
  - 前端依赖: onnx 1.20+ (opset 25), torch 2.12+ (CPU nightly), torch-mlir (nightly)
  - HuggingFace: transformers 5.x (真实模型 E2E 测试)
  - 编译器测试: `python -m pytest compiler/tests/pytest/ -v` (需先 `source compiler/.venv312/bin/activate`)
  - **注意**: 激活 venv 前需 `unset PYTHONPATH` 以避免系统 site-packages 干扰
- **环境版本锁定**: `docker/versions.toml` (唯一真源) + `docker/Dockerfile` (可复现镜像)
  - MLIR Python bindings 必须 22.x: 项目代码假设 `op.attributes` 迭代产出属性名字符串,
    该语义仅 MLIR 22 提供 (17~21 产出 NamedAttribute 对象)
  - 容器化开发: `docker run -it -v <工程目录>:/workspace/pllu-chip pllu-chip:env-20261105 bash`

## 架构速览

```
芯片: 64 PLLUs (8×8 Mesh) + 8MB L2 SRAM + 4颗LPDDR5 + GbE + RV32IMC
时钟: 500MHz | 功耗: 5.8W | 面积: ~40mm² | 封装: FCBGA-400

每PLLU内部:
  Sequencer (44条指令, 1024条IRAM, 16×16-bit寄存器)
  → MAC Array (8×8脉动阵列, W4A4/W4A8/FP16, 含dequant+权重双缓冲)
  → VEC ALU (8-lane, 16种操作)
  → LUT (256条目, 插值)
  → Reduce (sum/max/argmax/prefix_scan)
  ↑——— 反馈总线 4:4 mux 128-bit ———↑
  L1 SRAM: 64KB 单端口 8-bank 双缓冲 固定时隙调度
  消息接口: 4端口邻居直连, 仅控制信号(<256B), 大数据走L2
```

## 关键设计约束

1. **ISA**: 32-bit固定宽度, 6-bit opcode, 16个16-bit寄存器, 14-bit立即数
2. **DMA地址**: 16-bit偏移 × 16 + 32-bit基地址寄存器(RISC-V MMIO配置)
3. **MAC输出**: INT32累加 → dequant(×FP16 scale) → FP16输出
4. **L1 SRAM**: 单端口, 固定8周期时隙轮转(MAC读/权重读/DMA写/调试)
5. **双缓冲**: addr[15] XOR active_buf, 计算和DMA永远不同半区
6. **消息接口**: 最大256B, 仅控制信号。大数据通过L2共享。
7. **KV Cache写入**: 仅 pllu_id % 4 == 0 的PLLU写(GQA 4:1)
8. **采样**: logits DMA到L2, RISC-V从L2(AXI 0x2000_0000)读取做top-k
9. **层循环**: PLLUs自主执行32层(参数表在L1 0x7E00-0x7FFF), 不需RISC-V层间介入
10. **LUT范围配置**: SET_LUT同时加载range_min/range_max/table, 不同激活函数用不同范围
11. **无硬件除法器**: VEC DIV通过LUT(reciprocal)+MUL实现, 编译器自动分解
12. **ONNX支持**: opset23+ Attention/RotaryEmbedding高级算子直接映射; 36个LLM算子全覆盖
13. **多模态**: 零硬件改动, Vision Encoder的Patch Embedding=MatMul, ViT层复用Transformer模板
14. **多芯片板卡**: 零芯片改动, 板载GbE交换芯片, 软件完全透明
15. **RoPE sin/cos预计算**: 表由编译器生成存入.pllu文件, 模型加载时DMA到L2(512KB)。RISC-V每token写R2=current_position到各PLLU, 微程序用R2算L2偏移取cos/sin值。无需硬件三角函数。
16. **PLLU寄存器约定**: R0=0(硬件), R1=pllu_id(加载时写入), R2=current_position(每token由RISC-V更新), R3-R12=通用, R13-R15=循环计数器

## 运行测试

**统一环境：Python 3.12 venv**（sim + compiler + cocotb 全部使用同一环境）

```bash
# 激活环境（所有测试前必须执行）
unset PYTHONPATH  # 避免系统 site-packages 干扰
source compiler/.venv312/bin/activate

# 仿真器 + 编译器测试（1807 tests）
python -m pytest sim/test/ compiler/tests/pytest/ -v

# RTL cocotb 测试（单模块）
cd test/cocotb_tests
make SIM=verilator TOPLEVEL=Sequencer MODULE=test_sequencer

# RTL cocotb 批量测试（38 模块 × 双仿真器）
python scripts/run_cocotb_all.py

# 编译器MLIR构建 (首次需要)
cd compiler/build
cmake .. -G Ninja -DMLIR_DIR=/usr/lib/llvm-19/lib/cmake/mlir -DLLVM_DIR=/usr/lib/llvm-19/lib/cmake/llvm -DCMAKE_EXPORT_COMPILE_COMMANDS=ON
ninja
```

环境版本以 `docker/versions.toml` 为准；容器化开发见 `docker/Dockerfile`。

详见 docs/test_guide.md 获取完整命令参考(随机种子、RTL双仿真器映射表、形式验证、静态检查、覆盖率收集)

