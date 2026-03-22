# 测试覆盖增强设计

## 概述

基于"模块×测试类型"矩阵驱动方法，系统性补齐 PLLU-T1 项目的测试空白。同时建立 `docs/test_coverage_matrix.md` 作为长期维护的测试覆盖文档。

### 现状

| 层级 | 文件数 | 测试数 | 代码行 |
|------|--------|--------|--------|
| 仿真器 (sim/test/) | 24 | 331 | ~7,700 |
| RTL (test/cocotb_tests/) | 41 | 293 | ~14,000 |
| **合计** | **65** | **624** | **~21,700** |

### 目标

- 新增约 95 个测试用例，填补矩阵空白格
- 建立 `docs/test_coverage_matrix.md` 测试覆盖文档
- 所有新增测试通过 pytest / cocotb+verilator
- 现有 624 个测试全部继续通过（无回归）

---

## 测试类型定义

| 类型 | 代号 | 含义 |
|------|------|------|
| 正常功能 | F | 基本功能、典型用例 |
| 边界值 | B | 极值(0/MAX/MIN)、临界条件、特殊值 |
| 异常/错误 | E | 非法输入、溢出、冲突、恢复 |
| 集成 | I | 多模块协作、数据流、控制流 |
| 压力/随机 | S | 大数据量、随机输入、并发、长运行 |
| 回归 | R | 特定 bug 修复验证 |

---

## 核心矩阵（现状，✓=已有，△=部分覆盖，空=缺失）

### 计算/控制单元

| 模块 | F | B | E | I | S | R |
|------|---|---|---|---|---|---|
| ISA | ✓✓ | ✓ | ✓ | | △ | |
| Sequencer | ✓✓ | ✓ | ✓ | ✓ | | |
| MAC Array | ✓✓ | ✓ | △ | | △ | |
| VEC ALU | ✓✓ | ✓ | △ | | | |
| LUT | ✓✓ | ✓ | | | △ | |
| Reduce/PQ | ✓✓ | △ | | | △ | |

### 存储/互联

| 模块 | F | B | E | I | S | R |
|------|---|---|---|---|---|---|
| L1 SRAM | ✓ | △ | | | | |
| L2 SRAM | ✓ | | | | | |
| DMA | ✓✓ | ✓ | △ | △ | | △ |
| Feedback Mux | ✓ | | | | | |
| Mesh | ✓ | △ | | △ | | |
| Barrier | ✓ | ✓ | △ | | | △ |
| Message | ✓ | △ | | | | |

### 集成/系统

| 模块 | F | B | E | I | S | R |
|------|---|---|---|---|---|---|
| PLLU Unit | ✓ | | | ✓✓ | | |
| PLLU Cluster | ✓ | | △ | △ | | |
| SimTop | ✓ | | | ✓ | | |

### SoC 基础设施

| 模块 | F | B | E | I | S | R |
|------|---|---|---|---|---|---|
| RISC-V | ✓ | | △ | | | |
| 中断控制 | ✓ | △ | | | | |
| AXI 总线 | ✓ | △ | | | | |
| CDC 桥/异步 FIFO | ✓ | | | | | |
| Watchdog | ✓ | | | | | |
| Timer | ✓ | | | | | |
| Global Ctrl | ✓ | | | | | |
| MMIO Decoder | ✓ | | | | | |
| DMA Arbiter | ✓ | | | | | |
| Debug Bridge | ✓ | | | | | |

### 外设 IP 包装层（覆盖要求较低）

| 模块 | F | B | E | I | S | R |
|------|---|---|---|---|---|---|
| UART | ✓ | | | | | |
| SPI Flash | ✓ | | | | | |
| GbE (LiteEth) | ✓ | | | | | |
| GPIO/Temp Alert | ✓ | | | | | |
| LiteDRAM | ✓ | | | | | |

### 算法验证

| 模块 | F | B | E | I | S | R |
|------|---|---|---|---|---|---|
| Attention/GQA/RoPE | ✓ | △ | | ✓✓ | | |
| Transformer | ✓ | | | ✓ | | |
| FFN/LayerNorm | ✓ | | | ✓ | | |
| MoE | ✓ | △ | | ✓ | | |

**空白格（含需补充的 △）约 95 处，即为本次填补目标。**

> 注：sim 层 test_bugfix_f4_f5_f6.py / test_bugfix_f7_f8.py 提供了 DMA/VEC/Barrier 的回归测试(R)，
> 已在矩阵中标为 △。ISA 的 test_roundtrip_all_opcodes 等覆盖了部分压力测试(S)，标为 △。

---

## 新增测试用例清单

### P0 — 必须补（46 个）

#### 1. FP16 特殊值全链路（12 个，sim+rtl 各 6）

| 编号 | 测试 | 层级 | 模块 | 类型 |
|------|------|------|------|------|
| T01 | MAC FP16 NaN 输入→输出应为 NaN | sim+rtl | MAC | E |
| T02 | MAC FP16 Inf×0→NaN 传播 | sim+rtl | MAC | E |
| T03 | MAC dequant scale=0/Inf/NaN | sim+rtl | MAC | B |
| T04 | VEC ADD/MUL Inf 传播 | sim+rtl | VEC | E |
| T05 | VEC denormal 精度（最小正数运算） | sim+rtl | VEC | B |
| T06 | LUT NaN/Inf 输入 clamp 行为 | sim+rtl | LUT | E |
| T07 | Reduce SUM 含 NaN 元素 | sim+rtl | Reduce | E |
| T08 | Reduce MAX/ARGMAX 含 Inf/-Inf | sim+rtl | Reduce | B |
| T09 | PQ push NaN/Inf 值排序正确性 | sim+rtl | Reduce | B |
| T10 | MAC W4A4 INT32 累加溢出边界（127轮×极值） | sim+rtl | MAC | B |
| T11 | VEC DIV-by-zero（LUT reciprocal(0)） | sim+rtl | VEC+LUT | E |
| T12 | dequant FP16→输出 denormal 截断 | sim+rtl | MAC | B |

#### 2. DMA 完整链路压力（8 个，RTL）

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T13 | 随机 1D 传输 50 轮（大小/方向/地址随机） | DMA | S |
| T14 | 随机 2D 传输 30 轮（stride/行数随机） | DMA | S |
| T15 | 并发 DMA 请求队列满连续提交（ASIC 32 条 / FPGA 8 条，按 DMA_QUEUE_DEPTH 参数化） | DMA | B |
| T16 | DRAM→L2→L1 三级搬运数据一致性 | DMA+L1+L2 | I |
| T17 | L1→L2→DRAM 反向链路一致性 | DMA+L1+L2 | I |
| T18 | 双缓冲切换期间 DMA 写入隔离 | DMA+L1 | B |
| T19 | 2D DMA 行溢出检测触发 error flag | DMA | E |
| T20 | DMA 超时恢复后继续下一请求 | DMA | E |

#### 3. L1 SRAM 时隙与越界（8 个，RTL 5 + sim 3）

| 编号 | 测试 | 层级 | 类型 |
|------|------|------|------|
| T21 | 非授权时隙写入被拒绝 | rtl | E |
| T22 | 8 周期时隙轮转完整验证 | rtl | F |
| T23 | 地址越界（>64KB）返回错误 | sim+rtl | E |
| T24 | bank 边界对齐写入正确性 | rtl | B |
| T25 | 双缓冲 addr[15] XOR 隔离随机验证 | sim+rtl | S |
| T26 | param_table 区域（0x7E00-0x7FFF）读写保护 | sim | B |
| T27 | L1 满载 64KB 写入后全读回一致性 | rtl | S |
| T28 | MAC 读和 DMA 写同周期不同 bank 无冲突 | rtl | I |

#### 4. Barrier 死锁/超时（6 个，sim 3 + RTL 3）

| 编号 | 测试 | 层级 | 类型 |
|------|------|------|------|
| T29 | 超时阈值精确周期验证 | sim+rtl | B |
| T30 | 部分 PLLU 永不 arrive→超时错误 | sim+rtl | E |
| T31 | 连续 barrier 快速重入 | rtl | S |
| T32 | mask=0（无参与者）行为 | sim | B |
| T33 | 64 PLLU 全局 barrier 随机延迟 arrive | rtl | S |
| T34 | barrier 超时后恢复，下一次正常工作 | rtl | E |

#### 5. L2 SRAM + Feedback Mux 补充（6 个，RTL）

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T35 | L2 地址边界（0 / 最大地址）读写 | L2 | B |
| T36 | L2 三端口同时访问同 bank 仲裁 | L2 | S |
| T37 | L2 满载 8MB 大块写入读回一致性 | L2 | S |
| T38 | Feedback mux 全 4 种路由配置组合 | Feedback | B |
| T39 | Feedback 路由切换期间数据不丢失 | Feedback | E |
| T40 | L2 DMA/PLLU/RV 优先级随机并发 50 轮 | L2 | S |

#### 6. CDC 时钟域交叉专项（4 个，RTL）— 芯片 ECO 头号原因

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T41 | CDC 桥跨时钟域 100 轮随机读写一致性 | AXI CDC | S |
| T42 | 异步 FIFO 快写慢读 100 轮数据不丢失 | Async FIFO | S |
| T43 | 异步 FIFO 慢写快读 100 轮数据不丢失 | Async FIFO | S |
| T44 | 复位域交叉：异步复位释放后功能正确 | CDC | E |

#### 7. GQA KV Cache 写入约束（2 个，sim+rtl）

| 编号 | 测试 | 层级 | 类型 |
|------|------|------|------|
| T45 | pllu_id % 4 == 0 的 PLLU 可执行 KV 写入 | sim+rtl | F |
| T46 | pllu_id % 4 != 0 的 PLLU KV 写入被正确拒绝/跳过 | sim+rtl | E |

### P1 — 应该补（27 个）

#### 8. 计算单元 Sequencer 驱动集成（8 个，RTL）

> 注：现有 test_pllu_unit.py 中 test_mac_trigger 等测试仅验证信号触发，不检查数据正确性。
> 以下测试为完整数据路径验证：加载真实数据→执行→校验输出值 bit-exact。

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T47 | 微程序驱动 MAC: 加载权重+激活→MAC_START→WAIT_DONE→校验 FP16 输出 bit-exact | PlluUnit | I |
| T48 | 微程序驱动 VEC: L1 数据加载→VEC_OP→结果写回 L1→校验数据正确 | PlluUnit | I |
| T49 | 微程序驱动 LUT: SET_LUT→LUT_APPLY→反馈到 VEC→校验插值精度 | PlluUnit | I |
| T50 | 微程序驱动 Reduce: 数据加载→SUM→校验结果写回寄存器值 | PlluUnit | I |
| T51 | MAC→VEC→LUT→Reduce 全流水线（单 PLLU 内完整数据流） | PlluUnit | I |
| T52 | 循环内重复 MAC 累加（LOOP_START/END 驱动） | PlluUnit | I |
| T53 | 非法指令 opcode→error flag 并停机 | PlluUnit | E |
| T54 | IRAM 满载 256 条指令长程序执行 | PlluUnit | S |

#### 9. AXI 总线异常（4 个，RTL）

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T55 | 未映射地址访问→DECERR 响应 | AXI Interconnect | E |
| T56 | 双 master 同时访问同 slave→仲裁正确 | AXI Arbiter | S |
| T57 | 突发传输中途 slave ready 拉低→反压 | AXI | B |
| T58 | AXI4→AXILite 长突发正确分拆 | AXI 转换 | B |

#### 10. 中断控制压力（4 个，RTL）

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T59 | 8 源（0-7）同时触发→优先级正确 | IntCtrl | S |
| T60 | 快速连续中断（clear 后立即再触发） | IntCtrl | B |
| T61 | enable mask 动态切换期间中断行为 | IntCtrl | B |
| T62 | 随机中断风暴 100 轮 | IntCtrl | S |

#### 11. 消息系统压力（7 个，sim 3 + RTL 4）

| 编号 | 测试 | 层级 | 类型 |
|------|------|------|------|
| T63 | TX FIFO 满时 send 阻塞，drain 后恢复 | sim+rtl | E |
| T64 | RX buffer 满丢弃行为 | rtl | E |
| T65 | 4 端口同时收发无数据丢失 | rtl | S |
| T66 | 最大 payload 256B 边界 | sim+rtl | B |
| T67 | 多跳消息（Manhattan distance=4）数据正确 | sim+rtl | I |
| T68 | 路由表 miss 时行为 | rtl | E |
| T69 | Mesh 边界节点（corner/edge）收发 | rtl | B |

#### 12. Transformer 随机权重验证（1 个，sim）— 项目验收标准

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T70 | Transformer 随机权重 10 轮 cosine>0.99（对应验收标准） | Transformer | S |

### P2 — 值得补（22 个）

#### 13. 高层算法边界（4 个，sim）

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T71 | Attention 全零 Q→softmax 均匀分布 | Attention | B |
| T72 | Attention 极大 QK^T→softmax 数值稳定性 | Attention | B |
| T73 | FFN 全零输入→输出全零 | FFN | B |
| T74 | LayerNorm 常数输入（variance≈0）→除零处理 | LayerNorm | E |

#### 14. PLLU Unit/Cluster 异常恢复（5 个，RTL）

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T75 | 单 PLLU error→cluster 其余不受影响 | Cluster | E |
| T76 | 看门狗超时→系统复位→重新启动 | SimTop | E |
| T77 | PLLU halt 后寄存器状态可读 | PlluUnit | B |
| T78 | 64 PLLU 部分启动（mask 控制） | Cluster | B |
| T79 | debug bridge 读取运行中 PLLU 状态 | Debug | I |

#### 15. 随机化回归（7 个，sim+RTL）

| 编号 | 测试 | 层级 | 类型 |
|------|------|------|------|
| T80 | ISA 随机指令编解码往返 1000 轮 | sim | S |
| T81 | Sequencer 随机算术指令序列 vs 参考 | sim+rtl | S |
| T82 | MAC 随机矩阵 3 种精度 20 轮 bit-exact | sim+rtl | S |
| T83 | VEC 全操作码随机输入 50 轮 | sim+rtl | S |
| T84 | LUT 6 种函数随机点 100 轮精度验证 | sim+rtl | S |
| T85 | Reduce 随机长度/数据 30 轮 | rtl | S |
| T86 | DMA 随机参数 50 轮数据一致性 | rtl | S |

#### 16. 补充杂项（6 个）

| 编号 | 测试 | 层级 | 模块 | 类型 |
|------|------|------|------|------|
| T87 | MoE router 全专家同分→tie-breaking | sim | MoE | B |
| T88 | MoE 不活跃专家零计算验证 | sim | MoE | B |
| T89 | loader 畸形 .pllu 文件各种损坏模式 | sim | Loader | E |
| T90 | loader 畸形 .pllu 通过 RISC-V 固件加载（RTL 层） | rtl | Loader+RV | E |
| T91 | e2e 4 层推理随机权重 3 轮 | sim | E2E | S |
| T92 | 看门狗精确超时周期验证 | rtl | Watchdog | B |

---

## 新测试文件组织

原则：追加到现有文件，不创建新文件。超过 800 行的拆分为 `_extended.py`。

| 新测试范围 | 追加到 |
|-----------|--------|
| T01-T03, T10, T12 (MAC 特殊值) | sim/test/test_mac.py + test/cocotb_tests/test_mac_array.py |
| T04-T05, T11 (VEC 特殊值) | sim/test/test_vec.py + test/cocotb_tests/test_vec_alu.py |
| T06 (LUT 特殊值) | sim/test/test_lut.py + test/cocotb_tests/test_lut_unit.py |
| T07-T09 (Reduce 特殊值) | sim/test/test_reduce.py + test/cocotb_tests/test_reduce_unit.py |
| T13-T20 (DMA 压力) | test/cocotb_tests/test_dma_controller.py |
| T21-T28 (L1 时隙) | **新建 sim/test/test_l1.py**（sim 层无独立 L1 测试文件）+ test/cocotb_tests/test_l1_sram.py |
| T29-T34 (Barrier) | sim/test/test_barrier.py + test/cocotb_tests/test_barrier_tree.py |
| T35-T40 (L2+Feedback) | test/cocotb_tests/test_l2_sram.py + test/cocotb_tests/test_feedback_mux.py |
| T41-T44 (CDC 专项) | test/cocotb_tests/test_axi_cdc_bridge.py + test/cocotb_tests/test_async_fifo.py |
| T45-T46 (GQA KV Cache) | sim/test/test_attention.py + test/cocotb_tests/test_pllu_unit.py |
| T47-T54 (Seq 驱动集成) | test/cocotb_tests/test_pllu_unit.py |
| T55-T58 (AXI) | test/cocotb_tests/test_axi_interconnect.py 等 |
| T59-T62 (中断) | test/cocotb_tests/test_interrupt_ctrl.py |
| T63-T69 (消息) | sim/test/test_message.py + test/cocotb_tests/test_msg_interface.py |
| T70 (Transformer 随机) | sim/test/test_transformer.py |
| T71-T74 (算法边界) | sim/test/test_attention.py 等 |
| T75-T79 (Cluster 异常) | test/cocotb_tests/test_pllu_cluster.py + test/cocotb_tests/test_sim_top.py |
| T80-T86 (随机化) | 各对应文件 |
| T87-T92 (杂项) | sim/test/test_moe.py 等 |

---

## 测试覆盖文档 (docs/test_coverage_matrix.md)

作为独立交付物，包含：

1. **概述** — 测试体系简介、双层架构说明、统计摘要
2. **模块×测试类型矩阵** — 核心表格，每格标注具体测试函数名
3. **测试清单索引** — 按文件列出所有测试函数及类型标签
4. **空白填补跟踪** — 92 个新测试的实现状态
5. **维护规则** — 新增测试时必须更新矩阵和索引

---

## 验收标准

1. 92 个新测试全部实现（T01-T92）
2. **无回归**：现有 624 个测试全部继续通过
3. sim 层新测试通过 `pytest sim/test/ -v`
4. RTL 层新测试通过 cocotb+verilator（已有 RTL 的模块）
5. `docs/test_coverage_matrix.md` 完成并更新矩阵
6. 矩阵中所有核心模块（ISA~Cluster）的 6 种测试类型至少有 1 个 ✓

## 统计汇总

| 优先级 | 测试数 | 说明 |
|--------|--------|------|
| P0 | 46 | FP16 特殊值(12) + DMA 压力(8) + L1 时隙(8) + Barrier(6) + L2/Feedback(6) + CDC(4) + GQA(2) |
| P1 | 24 | Seq 驱动集成(8) + AXI(4) + 中断(4) + 消息(7) + Transformer 随机(1) |
| P2 | 22 | 算法边界(4) + Cluster 异常(5) + 随机化(7) + 杂项(6) |
| **合计** | **92** | |
