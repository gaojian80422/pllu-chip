# 深度验证总发现汇总

日期: 2026-03-22
范围: Phase 0.5-12, 504→1359 tests (+855)

## Spec 文档缺陷 (5处已修复)

| # | 问题 | 严重度 | 修复 |
|---|------|--------|------|
| 1 | TIMER_COUNT 标注 @500MHz, 实际在 clk_io(125MHz) | P2 | spec §5 改为 @clk_io(125MHz) |
| 2 | TEMP_THRESHOLD 寄存器 RTL 有 spec 无 | P2 | spec §5 补充 +0x038 定义 |
| 3 | LOOP_END "非零跳回" 与 RTL `count-1>0` 不一致 | P1 | spec 改为"若>0跳回" |
| 4 | LOOP_START "正整数(0-16383)" 自相矛盾 | P2 | 改为"1-16383, imm=0为do-while" |
| 5 | SEND_MSG "最大256B" 但 header length 4-bit 限 240B | P2 | spec 改为"最大240B", sim 加 clamp |

## RTL 设计问题 (2处已修复)

| # | 问题 | 严重度 | 修复 |
|---|------|--------|------|
| 6 | MAC 双缓冲 PlluUnit 预加载时序 | P2 | MacArrayV2 新增 COMPUTE 期间 shadow 写入通路 + PlluUnit slot 1-2 自动预加载 |
| 7 | L2 ECC sim 模型缺失 | P3 | l2_sram.py 新增 SEC-DED ECC (单 bit 纠正 + 双 bit 检测) |

## 设计行为确认 (非 bug, 但值得记录)

| # | 行为 | 分类 | 说明 |
|---|------|------|------|
| 8 | LOOP count=0 do-while 语义 | P3 | 循环体至少执行1次, RTL/sim 一致 |
| 9 | VEC ALU opcode 3(DIV)/15 保留 | P3 | 安全拒绝(返回全零), 设计意图 |
| 10 | Reduce CUSTOM(110) 映射到 SUM | P3 | 默认行为, 非安全拒绝 |
| 11 | LUT Reciprocal log10域 相对误差15% | P3 | 设计权衡(覆盖更大动态范围) |
| 12 | 路由表 8 条目限制 | P3 | 全对全需分批, 实际固件按需配置足够 |
| 13 | 消息 length 4-bit(0-15) 最大 240B | P3 | R[src2] 有效最大值 15 而非 16 |
| 14 | Barrier mask=0 立即触发 | P3 | 数学正确(空集), 建议固件 guard |
| 15 | Sequencer.reset() 保留 IRAM | P3 | 设计意图: reset 后可重跑同一程序 |
| 16 | LOAD_IMM 14-bit 无法编码 0x7E00 | P3 | 需 LOAD_IMM + SHL_R 拆分构造, 编译器约束 |
| 17 | send_busy 恢复检查任意 FIFO | P3 | 需填满全部 4 个 TX FIFO 才能持续 stall |
| 18 | Verilator lint 11模块FAIL | P3 | SpinalHDL 单文件 lint 限制, waiver |

## 验证覆盖统计

| 维度 | 数值 |
|------|------|
| sim tests PASS | 1359 |
| sim tests SKIP (RTL/工具依赖) | 40 |
| RTL cocotb tests | 367 (未本轮增加) |
| 形式验证 BMC | 12 模块 PASS |
| spec 自动对比 | 28P/0F/1W |
| 功能覆盖率模型 | 42 opcode + 3 MAC + 16 DMA + 14 VEC + 7 Reduce + 56 Mesh + 8 int + 5 error |
| Mutation testing | 17 突变体全部被测试捕获 |
| 确定性验证 | 10 次运行完全一致 |
| 长稳测试 | 1000 token 连续生成稳定 |
