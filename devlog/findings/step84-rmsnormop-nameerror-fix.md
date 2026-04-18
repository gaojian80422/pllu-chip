# Step 84: RmsNormOp NameError 修复

## 背景

Step 83b (bank 修复) 的代理在运行编译器测试时复现到 `NameError: name 'RmsNormOp' is not defined`。
`git stash` 掉 Step 83 所有改动后仍然复现，确认是 HEAD 上的 pre-existing bug，与 bank 修复无关。独立修。

## 失败测试

```
compiler/tests/pytest/test_l1_allocation_extended.py::TestNonGemmOps::test_multiple_lut_ops_get_distinct_addresses
```

原始错误：

```
compiler/tests/pytest/test_l1_allocation_extended.py:156: in test_multiple_lut_ops_get_distinct_addresses
    RmsNormOp.build()
    ^^^^^^^^^
E   NameError: name 'RmsNormOp' is not defined
```

## 根因

**import 遗漏** (+ 顺带一个 args 遗漏)：

1. `test_l1_allocation_extended.py` 顶部 import 只拿了 `TiledGemmOp, ElementwiseOp, ActivationOp`，漏了 `RmsNormOp`。
2. `RmsNormOp.build()` 被无参调用，而 dialect 签名是
   `build(hidden_dim, eps, num_pllus, l2_temp_base=0)` (见 `compiler/python/pllu/dialects/pllu_high.py:313`)，就算 import 修好也会抛 TypeError。

`RmsNormOp` 本身在 dialect 里存在并且正常注册
(`compiler/python/pllu/dialects/pllu_high.py:308`，还从模块顶层 re-export:1082)，
l1_allocation pass 也识别它并分配 `l1.lut_addr`
(`compiler/python/pllu_compiler/passes/l1_allocation.py:52`)，功能无缺。
纯粹是测试文件本身漏写 import + 漏传参数。

**不需要新增 Op**，不违反编译器架构约束。

## 修复

单文件改动，2 处小 edit:

**`compiler/tests/pytest/test_l1_allocation_extended.py`**

- Line 12: import 列表加入 `RmsNormOp`
  ```diff
  -from pllu.dialects.pllu_high import TiledGemmOp, ElementwiseOp, ActivationOp
  +from pllu.dialects.pllu_high import TiledGemmOp, ElementwiseOp, ActivationOp, RmsNormOp
  ```
- Line 156: `RmsNormOp.build()` 传入标准参数（参考同仓其它 15 处调用，全部用
  `hidden_dim=896/1024/4096, eps=1e-5/1e-6, num_pllus=64`）
  ```diff
  -                RmsNormOp.build()
  +                RmsNormOp.build(hidden_dim=896, eps=1e-5, num_pllus=64)
  ```

## 验证

### 目标测试 RED → GREEN

```
compiler/tests/pytest/test_l1_allocation_extended.py  11 passed in 0.19s
  ... TestNonGemmOps::test_multiple_lut_ops_get_distinct_addresses PASSED
```

### 无回归

- 编译器 (排除 e2e 重量级)：`1059 passed, 55 deselected, 5 warnings in 41.20s`
- 仿真器 `sim/test/`: `1816 passed, 40 skipped, 32 warnings in 6.35s`

## 改动清单

| 文件 | 说明 |
|---|---|
| `compiler/tests/pytest/test_l1_allocation_extended.py` | 补 `RmsNormOp` import + 补 `build()` 三个必填参数 |

## 与 Step 83 的关系

无。Step 83a/b 改动未动，本 Step 仅改一个测试文件。可独立入库。
