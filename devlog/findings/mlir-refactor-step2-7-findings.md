# MLIR Pass 重构 Step 2-7 发现

## F1: `str(module)` 输出格式与旧 Pass 不兼容

**发现**: 设计 spec 中 shim 模式描述为 `str(module)` / `Module.parse()` 桥接旧 Pass。实际 `str(module)` 输出通用汇编格式（`"pllu_low.halt"() : () -> ()`），而旧 Pass 期望简单格式（`pllu_low.halt`）。两种格式不兼容，旧 Pass 的正则无法解析通用汇编。

**解决**: 自建 `module_to_simple_ir()` / `simple_ir_to_module()` 双向转换器，利用 `_OP_FIELDS` 字典在两种格式间映射。转换器是 Step 3 shim 模式的核心基础设施。

**影响级别**: P0（阻塞 Step 3 实现）

## F2: LoadL1VOp 命名不一致

**发现**: pllu_low.py wrapper 中 `LoadL1VOp.OPERATION_NAME = "pllu_low.load_l1v"`（无下划线），但 ISA 编码器和所有 Pass 使用 `"pllu_low.load_l1_v"`（有下划线）。如果不修复，Module 编码器从 wrapper 构建的 op 将无法找到对应 Opcode。

**修复**: 统一为 `"pllu_low.load_l1_v"`，Step 0-1 的 34 个 dialect 测试全部通过。

## F3: 旧文本编码器测试的格式缺陷

**发现**: `TestIsaEncoder` 中 6 个测试使用单行 IR 格式（如 `'func.func @t() { pllu_low.mac_config 2 return }'`），末尾 `return }` 污染最后一个参数的 `int()` 解析。这些测试从创建起就是失败的。

**影响**: 不影响功能（编码器本身工作正常，只是测试格式不对）。不修复——Step 8 清理时可统一处理。

## F4: 分析 Pass 可完全复用旧逻辑

**发现**: `verify_module` 和 `allocate_registers_module` 只需替换数据提取层（正则→Module 遍历），内部所有 `_check_*` / `_compute_*` 函数可原样复用。关键技巧：构造与旧解析器相同格式的中间数据（如 `(op_name, args_list, idx)` 元组），旧函数完全无需修改。

**意义**: 分析 Pass 迁移几乎零风险，可作为迁移起点快速验证 Module 基础设施。

## F5: 算子融合注释未被下游消费

**发现**: `operator_fusion` Pass 注入的融合标记注释（如 `// fused: gemm_silu`）不被 lowering Pass 消费——lowering 逐 op 映射，跳过所有注释行。Module 版 `fuse_operators_module` 直接返回原 Module（no-op），Pipeline 行为完全一致。

**含义**: 当前的融合标记只有调试价值。如果未来 lowering 需要利用融合信息优化生成代码（如 GEMM+Activation 合并为更紧凑的指令序列），应改为 Module 属性（如 `fused = "gemm_silu"`）而非注释。

## F6: PlluHigh 格式转换的类型复杂度

**发现**: PlluLow ops 全部使用 i32 属性，格式转换简单。PlluHigh ops 混合 i32/str/f32 三种类型（如 `LayerNormOp` 有 `eps: f32`），需要为每个 op 定义类型化字段 schema（`_HIGH_OP_FIELDS`），转换器需处理引号包裹的字符串参数和科学计数法浮点数。

## F7: 变换 Pass 的 Module 构建策略

**发现**: 就地修改 Module（erase/insert ops）容易触发 MLIR 迭代器失效。所有变换 Pass（peephole、inst_scheduling、lowering）统一采用"构建新 Module"策略：遍历旧 Module 收集/变换 op 列表，然后用 `InsertionPoint` + `Operation.create` 构建全新 Module。虽然多一次复制，但安全性远高于就地修改。
