# pllu-chip 项目进度

## 当前状态

Phase 0 仿真器开发 — 准备开始 Step 1

## 下一步

Step 1: isa.py + assembler.py + disassembler.py + test_isa.py
- 35条指令编解码往返一致
- 汇编/反汇编往返正确

## 待办

- Phase 0 Step 1-10 全部待实现（详见 docs/dev_guide.md §4）

## 已完成

- 项目骨架创建（目录结构、空模块、文档）
- Python venv 环境搭建（pyproject.toml 修复 build-backend + packages 配置）
- 环境验证通过：sim 可导入，pytest 可运行
