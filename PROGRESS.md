# pllu-chip 项目进度

## 当前状态

- 2815 sim+compiler 测试通过 (sim 1748 + compiler 1067)
- RTL cocotb 362 测试通过 (11 轮, 45 模块全覆盖)
- E2E: Qwen2.5-0.5B-Instruct "1+1=" CPU vs PLLU 完全一致

## 下一步

- 编译器 SET_LUT 数据格式升级 (FP16 → FP32 范围参数打包)
- 性能优化（当前每 token ~780s 仿真时间）
