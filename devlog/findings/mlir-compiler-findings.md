# MLIR 编译器开发发现

## 关键技术发现

### F1: MLIR Python bindings 不可用，pybind11 自建替代
- Ubuntu 24.04 apt 的 MLIR 19 包不含 Python bindings，pip 的 `mlir` 包需要 Python 3.11+
- 解决方案: 用 pybind11 自建 `pllu_mlir_ext.so`，仅暴露必要接口（parse/print/get_op_names/get_attr）
- 构建需全局 `-fPIC`（`CMAKE_POSITION_INDEPENDENT_CODE ON`），否则静态库链接 `.so` 报 relocation 错误

### F2: Lowering 和优化 Pass 工作在 IR 文本层面
- 设计 spec 预想用 MLIR C++ pass infrastructure，但 Python bindings 不支持 IR 修改
- 务实选择: 所有 Pass（lowering/peephole/scheduling/regalloc/verify/fusion）用 Python 实现，操作 IR 文本
- 正则解析 + 文本重组，可靠性通过 pllu_mlir_ext roundtrip 验证保证
- 后续 Phase 可用 C++ MLIR pass 替换性能关键 Pass

### F3: ISA 编码器用正则解析而非 MLIR 属性提取
- pllu_mlir_ext 的 `get_i32_attr(idx, name)` 按全局 op 索引查找，多条同名 op（如多个 load_imm）会互相干扰
- 正则解析逐行提取 op 名和参数，保持顺序独立性，更可靠
- 关键: 行尾 `}` 可能混入参数字符串，用 `re.finditer(r'-?\d+', ...)` 替代 `int(part)` 解决

### F4: Peephole 固定点迭代顺序影响优化效果
- 规则执行顺序: 常量折叠 → 强度削减 → 冗余MAC_CONFIG → 双SWAP → 重复LOAD_IMM → VEC拷贝标记
- 常量折叠先于强度削减，因为折叠可能产生新的 2 的幂常量供 MUL→SHL 转换
- 最多 10 轮迭代，通常 2-3 轮收敛

### F5: 指令调度的 NOP 插入策略
- BRANCH/LOOP_END 后的延迟槽: 简单插入 NOP（不做指令重排，避免改变语义）
- VEC_OP 2 周期 / LUT_EXEC 3 周期: 检查后续指令是否读写同一目标寄存器
- 已有 NOP 时幂等（不重复插入）
- Phase 后续可添加指令重排优化，用独立指令填充延迟槽替代 NOP

### F6: ONNX 前端直接解析而非通过 onnx-mlir
- onnx-mlir 需从源码编译 LLVM（1-2小时），过重
- 直接用 `onnx` Python 库解析图，从 initializer 名称推断模型结构
- 对 LLM 模型（结构已知）足够，但对任意 ONNX 图的通用性有限
- 生成模板化 PlluHigh IR，而非从图拓扑推导

### F7: 寄存器活跃性分析的"无使用点"边界情况
- 仅定义但从未使用的寄存器，活跃区间为 [def, def]（单点），不参与压力计算
- 这导致"加载 10 个寄存器但不使用"的峰值压力为 1 而非 10
- 只有加载后被后续指令引用的寄存器才真正贡献压力

## 架构决策记录

### D1: 文本 IR Pass vs C++ MLIR Pass
选择文本 IR Pass。理由: Python 开发速度快 5-10x，IRAM 256 条指令规模下性能不是瓶颈，后续可渐进替换。

### D2: GGUF 不走 MLIR 管线
GGUF 是权重包（无计算图），直接模板选择 + 权重重打包 → .pllu。与 ONNX/PyTorch 路径共享后端。

### D3: prog_type=4 扩展
为 Dense Prefill 新增 prog_type=4，是对 dev_guide.md §8 的正式扩展。Prefill 微程序从 L1 参数表读 seq_len。

## 重构阶段发现

### F8: PYTHONPATH 环境变量污染 venv
系统设置了 `PYTHONPATH=/usr/local/lib/python3.10/site-packages`，导致 Python 3.12 venv 中 `import numpy` 加载 3.10 版本的 C 扩展而崩溃。解决: 运行编译器测试前必须 `unset PYTHONPATH`，或在测试入口清理 sys.path。

### F9: mlir-wheels 与 apt LLVM 19 ABI 兼容
mlir-python-bindings 22.0 (mlir-wheels) 与 apt libmlir-19-dev 在同一 Python 3.12 进程中共存无冲突。`allow_unregistered_dialects` 模式下自定义 op 的 parse/build/属性读取全部正常。无需从源码编译 LLVM。

### F10: unregistered dialect IR 格式限制
`Module.parse()` + `allow_unregistered_dialects` 只支持 generic assembly format: op 名必须用双引号包裹 (`"pllu_low.nop"() : () -> ()`)，不支持自定义语法。`Operation.create()` 构建 op 不受此限制。这意味着测试中的 IR 字符串需要用 generic 格式。

### D4: Python wrapper 类替代 C++ Python dialect extension
原计划用 `AddMLIRPython.cmake` 构建 C++ Python dialect extension，但这需要与 mlir-wheels ABI 完全匹配且构建复杂。改用纯 Python wrapper 类 + `Operation.create()`，提供等效的类型安全接口（build/isa/属性getter），零 C++ 依赖。
