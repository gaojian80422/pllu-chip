# 自主验证循环 迭代1 发现

## DMA L1 边界检查 bug (P1)

**问题**: `DmaController.transfer()` 使用 `l1.check_bounds(offset, length)` 检查 L1 地址越界，
但 `check_bounds` 对比的是 `SIZE`(64KB), 而 DMA 始终只访问一个半区(32KB, `HALF`)。

**影响**: 当 DMA 传输的 offset+length 在 32KB-64KB 范围时，bounds check 通过但物理写入溢出。
例如 `transfer(0, 0, 32769, ...)` 逻辑上 32769 < 65536 通过检查，但 DMA 映射后
物理地址 0x8000+32769 超过 64KB，触发 write_block 的 assert。

**修复**: 将4个方向的 L1 bounds check 统一改为 `(offset + length) > self.l1.HALF`。

**教训**: 双缓冲设计中，边界检查必须基于半区大小而非总容量。

## cocotb 测试 axi_helpers 导入失败

8个 cocotb 测试使用 `from axi_helpers import ...` 但 conftest.py 只添加了项目根到 sys.path,
未添加 test/cocotb_tests/ 自身。在纯 pytest 收集阶段就失败。
