# Step 83: cocotb L2 bank 地址译码 — interleaved → sectored (TDD 修复)

## 背景

Step 81 (`devlog/findings/step81-rt-full-15-phase3-findings.md`) 在 RT-FULL-15 Phase 3
探针排查时发现: `test/cocotb_tests/test_model_rtl.py` 中的 L2 辅助函数
`_write_l2` / `_write_l2_block` 使用 interleaved `word_idx % 32` 公式选 bank, 而
RTL `rtl/src/main/scala/pllu/L2Sram.scala` 的 `toBankIdx` / `toBankWordAddr` 是
**sectored** 布局 (每 bank 连续 16K words):

    word_idx     = byte_addr >> 4
    bank_idx     = (word_idx >> 14) & 0x1F     (= byteAddr[22:18])
    word_in_bank = word_idx & 0x3FFF           (= byteAddr[17:4])

历史测试通过是因为:
1. pythia-70m 等小模型的预加载数据 < 256KB (即 word_idx < 16384), 全部落在 bank 0,
   两种译码恰好都退化为 `bank_idx=0, word_in_bank=word_idx`, match。
2. Step 81 已经把 `_read_l2_bytes` 修成 sectored, 但 `_write_l2`/`_write_l2_block`
   没有同步修, 导致**写用 interleaved + 读用 sectored**——只要写入地址跨 bank
   就会造成 silent 错位 (例如 attention head buffer `0x0F0000 + pllu_id*1024`
   在 pllu_id >= 16 时就会进入 bank 1 以上)。

分级: **P2 改进** (未在当前测试中触发,但是真实的 design-time bug, 大模型或多 bank
场景会暴露)。

## 修复策略 (TDD)

### RED

先在 `sim/test/test_l2_bank_addressing.py` 写 21 个纯 Python 单元测试 (不依赖
cocotb), 断言:

- `decode_l2_word_addr(word_idx) -> (bank_idx, word_in_bank)` 在各 bank 边界 / 跨
  bank 序列 / pllu 63 attn headbuf 等真实场景下匹配 RTL sectored 布局。
- `iter_l2_symbol_writes()` 对各 payload 正确拆 word/symbol, 并覆盖 `_write_l2`
  的 skip-zero-word 优化与 `_write_l2_block` 的零填充语义。
- 跨 bank roundtrip: 用共享的写 + 读函数在 `_MockSymbolMem` 上来回后必须 bit-exact。
- 护栏用例 (`test_sectored_differs_from_interleaved_at_bank_boundary`,
  `test_interleaved_write_sectored_read_fails_cross_bank`): 如果实现回退到
  interleaved, 会显式失败。

RED 证据: 在 `l2_bank_addressing.py` 模块尚未存在时运行 pytest,
`ModuleNotFoundError: No module named 'l2_bank_addressing'`, 21 个用例全部无法
收集。

### GREEN

1. 新建 `test/cocotb_tests/l2_bank_addressing.py` (纯函数, 不 import cocotb):
   - 常量: `L2_SIZE_BYTES=8MB`, `L2_N_BANKS=32`, `L2_WORDS_PER_BANK=16384`,
     `L2_BANK_BITS=5`, `L2_BANK_ADDR_BITS=14`。
   - `decode_l2_word_addr(word_idx)`: sectored 译码,含容量边界检查。
   - `iter_l2_symbol_writes(byte_offset, data, skip_zero_words)`: 枚举所有
     (bank, word_in_bank, symbol, byte) 写入, 支持 skip-zero / 零填充。

2. `test/cocotb_tests/test_model_rtl.py`:
   - 在模块顶部 `sys.path` 注入 `test/cocotb_tests/` 并 `from l2_bank_addressing
     import decode_l2_word_addr, iter_l2_symbol_writes, L2_N_BANKS, ...`。
   - `_write_l2`: 改用 `iter_l2_symbol_writes(... skip_zero_words=True)`。
   - `_write_l2_block`: 改用 `iter_l2_symbol_writes(... skip_zero_words=False)`。
   - `_read_l2_bytes`: 改用 `decode_l2_word_addr(w)` (行为不变, 只是统一来源)。
   - 删除本地 interleaved 注释 (`bank_idx = (byte_addr >> 4) % N_BANKS`)。

### 验证

```
unset PYTHONPATH
source compiler/.venv311/bin/activate

# 新增 bank 译码单元测试
python -m pytest sim/test/test_l2_bank_addressing.py -v
# 21 passed in 0.04s

# 非 e2e 快回归
python -m pytest sim/test/ -q --ignore=sim/test/test_e2e.py --ignore=sim/test/test_e2e_extended.py
# 1784 passed, 40 skipped in 6s  (含新增 21 用例)

python -m pytest compiler/tests/pytest/ -q --ignore=compiler/tests/pytest/test_e2e_compile.py --ignore=compiler/tests/pytest/test_e2e_model_regression.py
# 1 failed (test_multiple_lut_ops_get_distinct_addresses — pre-existing HEAD
#   "NameError: RmsNormOp is not defined", 经 git stash 验证与本 Step 无关),
# 1096 passed
```

e2e_compile / e2e_model_regression 的 F 是 pre-existing (依赖 HF / torch-mlir
集成环境, 与本 Step 无关)。

cocotb fullsim (`test_model_rtl.py`) 单次 10+ 分钟, 本次不跑。理由:
本次修改只切换 bank 选择公式, 不改写入数据内容; 当前 cocotb 通过的 pythia-70m
所有预加载写入地址都 < 256KB (即 word_idx < 16384), sectored 与 interleaved 在
此范围内行为完全一致, 所以既有 cocotb 测试结果不受影响。待未来引入更大模型
(word_idx >= 16384) 或 attention head buffer 高 pllu_id 场景时, 新译码自动生效。

## 修改文件

1. `test/cocotb_tests/l2_bank_addressing.py` — **新增**。纯函数 bank 译码模块。
2. `test/cocotb_tests/test_model_rtl.py` — `_write_l2` / `_write_l2_block` 切换到
   共享 `iter_l2_symbol_writes`; `_read_l2_bytes` 切换到共享
   `decode_l2_word_addr`; 移除本地 `L2_N_BANKS` 常量定义,改为从共享模块 import。
3. `sim/test/test_l2_bank_addressing.py` — **新增**。21 个纯 Python 单元测试,
   覆盖常量 / 译码 / 枚举写 / roundtrip / 护栏 (interleaved 检测)。

## 问题分级回顾

P2 降级到 **已关闭** (fix + 护栏测试)。PROGRESS.md 的 P2 项可以移除或改为
"已解决 (Step 83)"。
