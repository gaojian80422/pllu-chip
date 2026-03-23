# MLIR Pass 重构设计 — 从文本处理迁移到官方 MLIR Python API

> 日期: 2026-03-23
> 状态: 设计文档
> 前置: MLIR 编译器 Phase 1-4 完成 (398 tests), MLIR Python bindings 环境就绪

## 1. 概述

### 1.1 问题

当前编译器的 6 个 Pass + pipeline + encoder 基于文本 IR 处理（正则解析 + 字符串拼接），原因是开发时 MLIR Python bindings 不可用。现在官方 `mlir-python-bindings` 已安装（Python 3.12 + mlir-wheels），需要重构为使用官方 MLIR Python API。

### 1.2 目标

- 全量重构所有 Pass 到官方 MLIR Python API
- 为 PlluLow/PlluHigh Dialect 构建注册式 Python bindings
- Pass 采用 Python 函数式（`Module → Module`），用 MLIR API 操作 IR
- 移除 pybind11 自建的 `pllu_mlir_ext`
- 保持 398 个现有测试全部通过

### 1.3 设计决策

| 决策 | 选择 | 理由 |
|------|------|------|
| 重构范围 | 全量（6 Pass + pipeline + encoder） | 统一接口，消除文本处理技术债 |
| Dialect 注册 | 注册式 Python bindings | 类型安全、verifier、标准 MLIR 做法 |
| Pass 实现 | Python 函数式（Module → Module） | 灵活性高、调试方便、无需 C++ pass 注册胶水 |

## 2. C++ Dialect Python Bindings 构建

### 2.1 目标

```python
from pllu.dialects import pllu_low, pllu_high
from pllu.dialects.pllu_low import NopOp, LoadImmOp, HaltOp, MacStartOp
from pllu.dialects.pllu_high import GemmOp, AttentionOp, SoftmaxOp
```

### 2.2 文件结构

```
compiler/
├── include/pllu/Dialect/
│   ├── PlluLow/PlluLowOps.td          # 已有 TableGen (42 ops)
│   └── PlluHigh/PlluHighOps.td         # 已有 TableGen (20 ops)
├── python/                              # 新增 Python dialect 包装
│   ├── PlluDialectPython.cpp            # C++ Python bindings 入口
│   ├── pllu/
│   │   ├── __init__.py                  # register_pllu_dialects(ctx)
│   │   └── dialects/
│   │       ├── __init__.py
│   │       ├── PlluLowOps.td           # Python ODS bindings 定义
│   │       ├── pllu_low.py              # 自动生成 + 手写扩展
│   │       ├── PlluHighOps.td           # Python ODS bindings 定义
│   │       └── pllu_high.py             # 自动生成 + 手写扩展
│   └── CMakeLists.txt                   # AddMLIRPython targets
└── CMakeLists.txt                       # 更新: 加入 Python bindings target
```

### 2.3 CMake 配置

使用 MLIR 的 `AddMLIRPython.cmake` 基础设施：

```cmake
# compiler/python/CMakeLists.txt
declare_mlir_dialect_python_bindings(
  ADD_TO_PARENT PlluPythonSources
  ROOT_DIR "${CMAKE_CURRENT_SOURCE_DIR}/pllu"
  TD_FILE pllu/dialects/PlluLowOps.td
  SOURCES pllu/dialects/pllu_low.py
  DIALECT_NAME pllu_low
)

declare_mlir_dialect_python_bindings(
  ADD_TO_PARENT PlluPythonSources
  ROOT_DIR "${CMAKE_CURRENT_SOURCE_DIR}/pllu"
  TD_FILE pllu/dialects/PlluHighOps.td
  SOURCES pllu/dialects/pllu_high.py
  DIALECT_NAME pllu_high
)

declare_mlir_python_extension(PlluPythonExtension
  MODULE_NAME _plluDialects
  ADD_TO_PARENT PlluPythonSources
  SOURCES PlluDialectPython.cpp
  LINK_LIBS PRIVATE PlluLowDialect PlluHighDialect
)
```

### 2.4 兼容性（关键风险）

C++ Dialect 链接 apt 的 LLVM 19.1.1 静态库，而 mlir-python-bindings (mlir-wheels) 自带 `libMLIR*.so`。两者在同一 Python 进程中加载可能符号冲突。

**Step 0 环境验证**必须在任何实现工作前完成：
1. 构建自定义 Dialect `.so`，在 `.venv312` 中 `import` 测试
2. 同时 `from mlir.ir import Context` + 加载自定义 Dialect，验证无 segfault
3. 如果冲突，**改为从源码构建 MLIR Python bindings**（60-120min，系统资源足够: 40GB 磁盘 + 32GB 内存），确保自定义 Dialect 和 Python bindings 链接同一 LLVM

这是本次重构的**单一最大技术风险**。

### 2.5 安装

编译产物安装到 `compiler/.venv312/`：
```bash
cd compiler/build
cmake .. -G Ninja \
  -DMLIR_DIR=/usr/lib/llvm-19/lib/cmake/mlir \
  -DLLVM_DIR=/usr/lib/llvm-19/lib/cmake/llvm \
  -DMLIR_ENABLE_BINDINGS_PYTHON=ON \
  -DPython3_EXECUTABLE=$(which python3)
ninja pllu-python-bindings
pip install -e python/  # 安装到 venv
```

## 3. Pass 重构架构

### 3.1 Pass 函数签名

所有 Pass 统一为 `Module → Module`（或 `Module → Report` 对分析型 Pass）：

```python
from mlir.ir import Context, Module, Location, InsertionPoint, IntegerAttr

def lowering_pass(module: Module) -> Module:
    """PlluHigh ops → PlluLow ops"""
    ...
    return new_module

def peephole_pass(module: Module) -> Module:
    """冗余消除"""
    ...
    return new_module

def regalloc_pass(module: Module) -> RegAllocReport:
    """分析型，不修改 IR"""
    ...
    return report
```

### 3.2 七个 Pass 的重构方式

**范围说明**: 本文档覆盖当前已实现的 7 个 Pass。原始设计 spec 中的 15 个 Pass 中，PatternMatch/GenericLowering/ModelValidation 已融入 OnnxImporter，DistributionPass/MemoryPlanningPass/TilingPass/DmaSchedulingPass/InstructionSelectionPass 尚未实现，不在本次重构范围内。

| Pass | 当前（文本） | 重构后（MLIR API） |
|------|-------------|-------------------|
| **lowering** | 正则匹配 op 名 + 文本生成 | `isinstance(op, pllu_high.GemmOp)` 类型匹配 + OpBuilder 构造 PlluLow 序列 |
| **peephole** | 文本行列表模式匹配 | 遍历 Block 内相邻 op，`op.attributes` 读值，`op.erase()` 删除 + 插入新 op |
| **inst_scheduling** | 文本行插入 NOP 字符串 | `block.operations` 遍历 + `NopOp()` 插入 |
| **regalloc** | 正则提取寄存器号 | `IntegerAttr(op.attributes["dst"]).value` 直接读，返回 `tuple[Module, RegAllocReport]` |
| **static_verify** | 正则计数 | `len(list(block.operations))` + 属性值范围检查 |
| **operator_fusion** | 文本注释标记 | 相邻 op pattern 检测 + 合并为带 fused 属性的新 op |
| **prefill_decode** | 文本函数名替换 + 行插入 | Module 遍历 + FuncOp 克隆/修改 + op 插入 |

### 3.3 IR 修改模式

MLIR Python API 支持两种修改模式：

**模式 A: 构建新 Module**（lowering 用）
```python
def lowering_pass(module: Module) -> Module:
    ctx = module.context
    with ctx, Location.unknown(ctx):
        new_module = Module.create()
        for func_op in module.body.operations:
            new_func = func.FuncOp(name, type)
            with InsertionPoint(new_func.body.blocks[0]):
                for op in func_op.body.blocks[0].operations:
                    if isinstance(op, pllu_high.GemmOp):
                        pllu_low.MacConfigOp(imm=op.precision)
                        pllu_low.LoadImmOp(dst=8, imm=0)
                        pllu_low.MacStartOp(src1=8, src2=9, imm=op.k)
                    elif isinstance(op, pllu_high.ActivationOp):
                        pllu_low.SetLutOp(src1=9, imm=256)
                        pllu_low.LutExecOp(dst=10, src1=5, imm=8)
            new_module.body.append(new_func)
    return new_module
```

**模式 B: 就地修改 Block**（peephole/scheduling 用）
```python
def peephole_pass(module: Module) -> Module:
    for func_op in module.body.operations:
        block = func_op.body.blocks[0]
        ops = list(block.operations)
        for i, op in enumerate(ops):
            if should_remove(op):
                op.erase()
            elif should_replace(op):
                with InsertionPoint.before(op):
                    new_op = create_replacement(op)
                op.erase()
    return module
```

### 3.4 ISA 编码器

```python
def encode_module(module: Module) -> list[int]:
    """PlluLow Module → 32-bit 机器码列表"""
    from sim.isa import Opcode, Instruction, encode

    instructions = []
    for func_op in module.body.operations:
        for op in func_op.body.blocks[0].operations:
            if op.name.startswith("pllu_low."):
                inst = _op_to_instruction(op)
                instructions.append(encode(inst))
    return instructions

def _op_to_instruction(op) -> Instruction:
    opcode = _OP_NAME_MAP[op.name]
    dst = _get_i32(op, "dst", 0)
    src1 = _get_i32(op, "src1", 0)
    src2 = _get_i32(op, "src2", 0)
    imm = _get_i32(op, "imm", 0)
    return Instruction(opcode=opcode, dst=dst, src1=src1, src2=src2, imm=imm)

def _get_i32(op, name: str, default: int) -> int:
    try:
        return IntegerAttr(op.attributes[name]).value
    except (KeyError, IndexError):
        return default
```

### 3.5 编译管线

```python
def compile(high_ir_text: str, output: Path):
    ctx = Context()
    register_pllu_dialects(ctx)

    with ctx:
        module = Module.parse(high_ir_text)

        # PlluHigh → PlluHigh 优化
        module = operator_fusion_pass(module)
        module = prefill_decode_pass(module)

        # PlluHigh → PlluLow lowering
        module = lowering_pass(module)

        # PlluLow → PlluLow 优化
        module = peephole_pass(module)
        module = inst_scheduling_pass(module)

        # 分析
        regalloc_report = regalloc_pass(module)
        verify_result = static_verify_pass(module)

        # 编码 + 输出
        instructions = encode_module(module)
        write_pllu(instructions, output)
```

## 4. 迁移策略

### 4.1 迁移顺序（8 步）

按依赖关系从底层向上，每步保持测试通过：

| Step | 内容 | 验收标准 | 依赖 |
|------|------|---------|------|
| 0 | 环境验证 — ABI 兼容性 | 同一 Python 进程加载 mlir + 自定义 Dialect .so 无冲突 | 无 |
| 1 | Python Dialect bindings 构建 | `from pllu.dialects.pllu_low import NopOp` 成功 + 42 ops 全部 roundtrip + 所有 I32Attr 可编程读取 | Step 0 |
| 2 | ISA 编码器重构 | Module → encode → decode 往返正确（注意: `str(op.name)` 获取 op 名字符串） | Step 1 |
| 3 | compile_pipeline 重构 — **shim 模式** | 管线用 Module 流转，旧 Pass 通过 `str(module)` / `Module.parse()` shim 包装调用 | Step 2 |
| 4 | lowering pass 重构 | PlluHigh Module → PlluLow Module，移除 shim | Step 3 |
| 5 | peephole pass 重构 | 6 条优化规则移除 shim | Step 4 |
| 6 | inst_scheduling + regalloc + static_verify | 移除 shim | Step 5 |
| 7 | operator_fusion + prefill_decode | 移除 shim | Step 3 |
| 8 | 清理 — 删除 shim + pllu_mlir_ext + 旧代码 | 398 测试全通过，无旧代码 | Step 4-7 |

**Step 3 Shim 模式说明**：Pipeline 内部用 `Module` 流转，但旧 Pass 仍是 `str → str` 接口。每次调用旧 Pass 前 `ir_text = str(module)`，调用后 `module = Module.parse(result_text)`。这样 Step 3 不需要等所有 Pass 重构完，而是先建立新管线框架，再逐步移除 shim。

**Step 0 环境验证说明**：在同一 Python 进程中同时 `import mlir`（mlir-wheels）和加载自定义 PlluDialect `.so`（链接 apt LLVM 19），验证无符号冲突。如果失败，改为从 LLVM 源码构建全部 Python bindings。

### 4.2 测试策略

**现有 398 测试全部保留，适配后继续通过。**

需要的适配：
- **IR 格式**：注册式 Dialect 格式 `pllu_low.nop` 替代 unregistered 的 `"pllu_low.nop"() : () -> ()`。用自动化脚本批量替换测试中的 IR 字符串（`sed` 或 Python 脚本处理约 390 个测试函数中的 IR 字面量）。
- **Pass 接口**：`str → str` 改为 `Module → Module`，测试先 parse 再调用
- **regalloc 返回值**：统一为 `tuple[Module, RegAllocReport]`，保持现有调用约定
- **op.name 类型**：MLIR Python API 中 `op.name` 返回 `OperationName`，需 `str(op.name)` 转为字符串
- **新增测试**：每个 Step 增加 MLIR API 特有测试（类型检查、属性安全）

### 4.3 清理范围

Step 8 删除：
- `compiler/lib/Bindings/PythonBindings.cpp` + CMakeLists
- `compiler/build/lib/Bindings/pllu_mlir_ext.*.so`
- `compiler/tests/pytest/test_mlir_bindings.py`
- 各 Pass 中的 `_parse_ops()`、正则表达式、文本拼接辅助函数

### 4.4 环境依赖

```toml
# compiler/pyproject.toml
[project]
dependencies = [
    "numpy>=1.24",
    "mlir-python-bindings>=22.0",
]
```

## 5. 风险与应对

| 风险 | 影响 | 应对 |
|------|------|------|
| mlir-wheels 与 apt LLVM 19 ABI 不兼容 | Python dialect extension 加载失败 | 从源码构建 MLIR Python bindings (60-120min) |
| MLIR Python API 不支持某些 IR 修改 | Pass 实现受限 | 回退到 parse-print 模式（构建新 Module） |
| 398 测试适配工作量大 | 迁移周期延长 | 逐 Pass 迁移，每步完整回归 |
| 自定义 Dialect Python wrapper 生成复杂 | Step 1 耗时 | 先用 unregistered 模式验证 API 可行性，再补注册 |
