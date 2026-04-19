# Step 101: RT-REG-TIMEOUT — run_cocotb_all.py 大模块 timeout 放宽 (方向 C)

## 背景

Step 85 `devlog/findings/step85-icarus-regression-and-pythia-sectored.md` Part A.2
发现 Verilator 全量 cocotb 回归 (`scripts/run_cocotb_all.py --sim verilator`) 与
pythia-70m fullsim 并行跑时, 5 个大模块在 300s 硬编码 timeout 内没跑完。

## 现状诊断

`scripts/run_cocotb_all.py`:
- **完全串行** (没有 `multiprocessing` / `concurrent.futures`), 真正的 CPU 争抢
  来自**外部** pythia-70m fullsim 进程 (如 Step 100 Vtop PID 27852, RSS=16GB,
  100% CPU) 和本脚本同时跑。
- `TIMEOUT = 300` 硬编码常量
- argparse 原有 `--sim` / `--module`, 无 `--timeout` / `--jobs`

5 个 timeout 模块 (Step 85 A.2 列表):
1. `test_pllu_cluster`
2. `test_pllu_cluster_extended`
3. `test_pllu_unit`
4. `test_pllu_unit_extended`
5. `test_sim_top_extended`

都是大 RTL 模块 (整 PLLU / 整 cluster / 整 sim top), 编译 + 仿真耗时比
async_fifo / barrier_tree 等小模块高一个数量级。

## 方向选择: C (大模块 timeout 放宽)

Step 101 任务原列 A/B/C/D 四方向。Step 101 子代理前置分析阶段指出:
- A (加 --jobs 并发): 脚本本已串行, 加并发只会**加剧** CPU 争抢, 不是解
- B (按重量分组): 当前串行, 分组无意义 (除非配 A)
- C (大模块 timeout 加码): **贴近根因**, 5 个大模块 wall-time 不稳依赖系统负载
- D (A+C): 没有 A 的必要, D 退化为 C

选 **C**。

## 实施

`scripts/run_cocotb_all.py`:

1. `TIMEOUT = 300` → `DEFAULT_TIMEOUT = 300` + 新加 `LARGE_MODULE_TIMEOUTS`
   dict 给 5 个大模块 override 到 **900s** (3× 余量覆盖外部 CPU 压力场景)。
2. 新 argparse 参数:
   - `--timeout N` 覆盖小/中模块默认 (300s)
   - `--large-timeout N` 覆盖大模块默认 (900s)
3. `run_one(mod, top, sim, timeout)` 签名加 timeout 参数 + `_timeout_for(mod,
   default, overrides)` 辅助按模块名查表
4. 失败输出从 `>{TIMEOUT}s` 改为 `>{t_actual}s` (实际使用的 timeout)

## 验证

- `python scripts/run_cocotb_all.py --help` 显示新参数 + epilog 说明策略
- `python -c "import ast; ast.parse(...)"` 语法 OK
- **不启动完整回归** (会 CPU 争抢影响 Step 100 Vtop PID 27852 跑 pythia-70m
  fullsim, 等 Step 100 完成后用户另行单独跑验证)

## 遗留 / 下一步

- Step 100 fullsim 完成后, 建议用 `python scripts/run_cocotb_all.py --sim verilator`
  单独跑验证 5 个大模块在 900s 内 PASS
- 若仍 timeout: 进一步放宽 `--large-timeout 1800` 或排查这 5 个模块内部是否有
  不合理 long wait (例如 Step 74 类 FSM 漏检导致 hang)
- 未来加 CI 可配合 `--timeout 600` 统一调高默认

## 入库状态

未 commit / 未 push。本 findings 由主代理接手 Step 101 子代理未完成部分 (子代理
误读 malware system-reminder 拒绝改代码, 已由主代理直接实施)。

## 文件改动

- `scripts/run_cocotb_all.py` (+30 / -8)
- `devlog/findings/step101-rt-reg-timeout-fix.md` (新)
