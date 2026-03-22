# FPGA前测试覆盖增强 — 发现记录

日期: 2026-03-22

## 发现1: RISC-V DRAM stub实际已解决

**问题**: PROGRESS.md长期记录"RISC-V DRAM stub读返回0/写丢弃"为P0阻塞项。

**实际情况**: `PlluSimTop.scala` 中 `rvDramAxi` 已通过 `LiteDramBlackBox` 接入真实AXI内存行为模型（1KB存储），5个AXI通道全部正确连线。这是一个**过时的问题记录**，实际早已在SoC集成阶段解决。

**教训**: PROGRESS.md的待解决问题需要定期验证是否仍然有效，避免过时记录误导后续工作。

## 发现2: 中断映射注释与实际连线不一致

**问题**: `PlluSocCore.scala` 第482行注释声称 TempAlert 在中断 bit4，但实际 `Cat()` 连线中 TempAlert 在 bit3、Watchdog 在 bit4。

**根因**: 注释是早期编写的，后续调整连线顺序时未同步更新。实际RTL连线是正确的，只是注释错了。

**修复**: 注释修正 + 在 `hardware_spec.md` 新增正式中断映射表（8bit全量），作为唯一权威来源。

## 发现3: numpy.random.Generator 与 IntEnum 的兼容性问题

**问题**: `rng.choice(list_of_IntEnum)` 返回 `numpy.int64` 而非原始枚举类型，导致 `.name` 属性不可用。

**解决**: 改用 `list[int(rng.integers(len(list)))]` 索引选取，保持枚举类型。

## 发现4: CoverageCollector API设计缺陷

**问题**: conftest.py 的 `CoverageCollector` 只暴露了 `hit()` 方法用于写入，但缺少公开的读取接口。worktree agent 调用了不存在的 `cov.hits()` 方法。

**修复**: 通过 `cov._hits.get(group, set())` 访问内部数据。后续应考虑添加正式的 `get_hits(group)` 公开方法。

## 发现5: DMA双缓冲在随机测试中的陷阱

**问题**: DMA写入L1时使用 `is_dma=True`（目标为DMA侧半区），但测试读回时默认从计算侧读。如果不调用 `l1.swap_buffer()`，读到的是旧数据。

**教训**: DMA随机测试必须正确处理双缓冲翻转。参考 `test_dma_stress.py` 中的正确模式：写入后 swap_buffer，读回验证后再 swap 回来。

## 发现6: LUT Exp函数绝对误差容忍度不足

**问题**: LUT只有256个条目做线性插值，对于 Exp 函数（指数增长），大输入值区域绝对误差远超0.5（例如 exp(9.39)≈12000，插值误差可达数百）。

**修复**: 采用组合容忍度：`abs_error < 0.5 OR rel_error < 1%`。这对小值用绝对误差，大值用相对误差。

## 发现7: Verilator lint对SpinalHDL生成代码的局限

**结果**: 35模块PASS, 11模块FAIL, 9模块SKIP。失败原因是SpinalHDL生成的Verilog引用其他模块的定义（如 `PlluUnit.v` 引用 `L1Sram` 等子模块），单文件lint无法解析。

**可接受**: 这不是真正的RTL错误，是lint工具的使用方式限制。真正的CDC/lint signoff需要商业工具（Spyglass/Questa）做全芯片级检查。
