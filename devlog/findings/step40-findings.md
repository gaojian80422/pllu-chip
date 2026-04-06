# Step 40: 最新代码状态全量验证收口

## 验证范围

本轮在最新修复（包含 Qwen rope_theta、TinyLlama residual half、TinyLlama dual weight window）之后，
重新执行了三组全量验证：

1. **Python 非模型 E2E 套件**
2. **全部模型 E2E 回归矩阵**
3. **RTL cocotb 双仿真全量批量**

## 结果

### 1. Python 非模型 E2E 套件

命令：

```bash
python -m pytest sim/test/ compiler/tests/pytest/ -v -m "not e2e"
```

结果：

- `2895 passed`
- `40 skipped`
- `7 deselected`

说明：

- 编译器核心 pass
- 仿真器功能模型
- 新增的 `compile_model` helper / input refresh insertion 等护栏

在当前代码状态下全部通过。

### 2. 全部模型 E2E 回归矩阵

命令：

```bash
python -m pytest compiler/tests/pytest/test_e2e_model_regression.py -v --tb=short
```

结果：

- `7 passed`
- `1 warning`

覆盖模型：

1. `Qwen2.5-0.5B`
2. `Qwen2.5-0.5B-Instruct`（短 prompt）
3. `Qwen2.5-0.5B-Instruct`（长 chat slow case）
4. `SmolLM2-135M-Instruct`
5. `SmolLM2-360M-Instruct`
6. `Pythia-70m`
7. `TinyLlama-1.1B-Chat-v1.0`

说明：

- 所有当前已下载模型均已恢复 CPU 对齐
- `TinyLlama` 也已从失败状态恢复到正式回归通过

### 3. RTL cocotb 双仿真全量批量

命令：

```bash
python scripts/run_cocotb_all.py
```

结果：

- **Verilator**: `81/81` 模块通过，`719` tests passed
- **Icarus**: `81/81` 模块通过，`719` tests passed

说明：

- 上一轮唯一剩下的 `PlluSimTop` reset 期失败已被完全清除
- 最新代码状态下 RTL 双仿真已全绿

## 结论

在当前代码状态下：

1. Python 功能/编译器全量测试通过
2. 全部已下载模型的严格 E2E 回归通过
3. RTL 双仿真全量通过

因此当前仓库已进入一个新的稳定收口状态。

## 剩余项

当前仍保留的主要遗留项不再是功能正确性，而是工程推进项：

- `OI-RTL-1`: DDR PHY CDC 集成
- 后续更大模型 / 新模型验证（若继续扩矩阵）
