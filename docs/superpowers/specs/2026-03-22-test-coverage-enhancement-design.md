# 测试覆盖增强设计

## 概述

基于"模块×测试类型"矩阵驱动方法，系统性补齐 PLLU-T1 项目的测试空白。同时建立 `docs/test_coverage_matrix.md` 作为长期维护的测试覆盖文档。

### 现状

| 层级 | 文件数 | 测试数 | 代码行 |
|------|--------|--------|--------|
| 仿真器 (sim/test/) | 23 | 331 | ~7,700 |
| RTL (test/cocotb_tests/) | 42 | ~370 | ~14,000 |
| **合计** | **65** | **~700** | **~21,700** |

### 目标

- 新增 85 个测试用例，填补矩阵空白格
- 建立 `docs/test_coverage_matrix.md` 测试覆盖文档
- 所有新增测试通过 pytest / cocotb+verilator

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

## 核心矩阵（现状，✓=已有，空=缺失）

| 模块 | F | B | E | I | S | R |
|------|---|---|---|---|---|---|
| ISA | ✓✓ | ✓ | ✓ | | | |
| Sequencer | ✓✓ | ✓ | ✓ | ✓ | | |
| MAC Array | ✓✓ | ✓(sim) | | | ✓(部分) | |
| VEC ALU | ✓✓ | ✓ | ✓(部分) | | | |
| LUT | ✓✓ | ✓ | | | ✓(部分) | |
| Reduce/PQ | ✓✓ | ✓(rtl) | | | ✓(部分) | |
| L1 SRAM | ✓ | ✓(部分) | | | | |
| L2 SRAM | ✓ | | | | | |
| DMA | ✓✓ | ✓ | ✓(部分) | ✓(部分) | | |
| Feedback Mux | ✓ | | | | | |
| Mesh | ✓ | ✓(部分) | | ✓(部分) | | |
| Barrier | ✓ | ✓ | ✓(sim) | | | |
| Message | ✓ | ✓(部分) | | | | |
| PLLU Unit | ✓ | | | ✓✓ | | |
| PLLU Cluster | ✓ | | ✓(部分) | ✓(部分) | | |
| SimTop | ✓ | | | ✓ | | |
| RISC-V | ✓ | | ✓(部分) | | | |
| 中断控制 | ✓ | ✓(部分) | | | | |
| AXI 总线 | ✓ | ✓(部分) | | | | |
| Attention | ✓ | ✓(部分) | | ✓✓ | | |
| Transformer | ✓ | | | ✓ | | |
| FFN/LayerNorm | ✓ | | | ✓ | | |
| MoE | ✓ | ✓(部分) | | ✓ | | |

**空白格约 85 个，即为本次填补目标。**

---

## 新增测试用例清单

### P0 — 必须补（40 个）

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
| T15 | 并发 DMA 请求队列满（8 条）连续提交 | DMA | B |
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

### P1 — 应该补（24 个）

#### 6. 计算单元 Sequencer 驱动集成（8 个，RTL）

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T41 | 微程序驱动 MAC: LOAD_IMM→SET_PREC→MAC_START→WAIT_DONE | PlluUnit | I |
| T42 | 微程序驱动 VEC: 数据加载→VEC_OP→结果写回 L1 | PlluUnit | I |
| T43 | 微程序驱动 LUT: SET_LUT→LUT_APPLY→反馈到 VEC | PlluUnit | I |
| T44 | 微程序驱动 Reduce: SUM→结果写回寄存器 | PlluUnit | I |
| T45 | MAC→VEC→LUT→Reduce 全流水线（单 PLLU） | PlluUnit | I |
| T46 | 循环内重复 MAC 累加（LOOP_START/END 驱动） | PlluUnit | I |
| T47 | 非法指令 opcode→error flag 并停机 | PlluUnit | E |
| T48 | IRAM 满载 256 条指令长程序执行 | PlluUnit | S |

#### 7. AXI 总线异常（5 个，RTL）

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T49 | 未映射地址访问→DECERR 响应 | AXI Interconnect | E |
| T50 | 双 master 同时访问同 slave→仲裁正确 | AXI Arbiter | S |
| T51 | 突发传输中途 slave ready 拉低→反压 | AXI | B |
| T52 | CDC 桥跨时钟域 100 轮随机读写一致性 | AXI CDC | S |
| T53 | AXI4→AXILite 长突发正确分拆 | AXI 转换 | B |

#### 8. 中断控制压力（4 个，RTL）

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T54 | 8 源同时触发→优先级正确 | IntCtrl | S |
| T55 | 快速连续中断（clear 后立即再触发） | IntCtrl | B |
| T56 | enable mask 动态切换期间中断行为 | IntCtrl | B |
| T57 | 随机中断风暴 100 轮 | IntCtrl | S |

#### 9. 消息系统压力（7 个，sim 3 + RTL 4）

| 编号 | 测试 | 层级 | 类型 |
|------|------|------|------|
| T58 | TX FIFO 满时 send 阻塞，drain 后恢复 | sim+rtl | E |
| T59 | RX buffer 满丢弃行为 | rtl | E |
| T60 | 4 端口同时收发无数据丢失 | rtl | S |
| T61 | 最大 payload 256B 边界 | sim+rtl | B |
| T62 | 多跳消息（Manhattan distance=4）数据正确 | sim+rtl | I |
| T63 | 路由表 miss 时行为 | rtl | E |
| T64 | Mesh 边界节点（corner/edge）收发 | rtl | B |

### P2 — 值得补（21 个）

#### 10. 高层算法边界（5 个，sim）

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T65 | Attention 全零 Q→softmax 均匀分布 | Attention | B |
| T66 | Attention 极大 QK^T→softmax 数值稳定性 | Attention | B |
| T67 | FFN 全零输入→输出全零 | FFN | B |
| T68 | LayerNorm 常数输入（variance≈0）→除零处理 | LayerNorm | E |
| T69 | Transformer 随机权重 10 轮 cosine>0.99 | Transformer | S |

#### 11. PLLU Unit/Cluster 异常恢复（5 个，RTL）

| 编号 | 测试 | 模块 | 类型 |
|------|------|------|------|
| T70 | 单 PLLU error→cluster 其余不受影响 | Cluster | E |
| T71 | 看门狗超时→系统复位→重新启动 | SimTop | E |
| T72 | PLLU halt 后寄存器状态可读 | PlluUnit | B |
| T73 | 64 PLLU 部分启动（mask 控制） | Cluster | B |
| T74 | debug bridge 读取运行中 PLLU 状态 | Debug | I |

#### 12. 随机化回归（7 个，sim+RTL）

| 编号 | 测试 | 层级 | 类型 |
|------|------|------|------|
| T75 | ISA 随机指令编解码往返 1000 轮 | sim | S |
| T76 | Sequencer 随机算术指令序列 vs 参考 | sim+rtl | S |
| T77 | MAC 随机矩阵 3 种精度 20 轮 bit-exact | sim+rtl | S |
| T78 | VEC 全操作码随机输入 50 轮 | sim+rtl | S |
| T79 | LUT 6 种函数随机点 100 轮精度验证 | sim+rtl | S |
| T80 | Reduce 随机长度/数据 30 轮 | rtl | S |
| T81 | DMA 随机参数 50 轮数据一致性 | rtl | S |

#### 13. 补充杂项（4 个）

| 编号 | 测试 | 层级 | 模块 | 类型 |
|------|------|------|------|------|
| T82 | MoE router 全专家同分→tie-breaking | sim | MoE | B |
| T83 | MoE 不活跃专家零计算验证 | sim | MoE | B |
| T84 | loader 畸形 .pllu 文件各种损坏模式 | sim | Loader | E |
| T85 | e2e 4 层推理随机权重 3 轮 | sim | E2E | S |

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
| T21-T28 (L1 时隙) | sim/test/test_dma.py + test/cocotb_tests/test_l1_sram.py |
| T29-T34 (Barrier) | sim/test/test_barrier.py + test/cocotb_tests/test_barrier_tree.py |
| T35-T40 (L2+Feedback) | test/cocotb_tests/test_l2_sram.py + test/cocotb_tests/test_feedback_mux.py |
| T41-T48 (Seq 驱动集成) | test/cocotb_tests/test_pllu_unit.py |
| T49-T53 (AXI) | test/cocotb_tests/test_axi_interconnect.py 等 |
| T54-T57 (中断) | test/cocotb_tests/test_interrupt_ctrl.py |
| T58-T64 (消息) | sim/test/test_message.py + test/cocotb_tests/test_msg_interface.py |
| T65-T69 (算法边界) | sim/test/test_attention.py 等 |
| T70-T74 (Cluster 异常) | test/cocotb_tests/test_pllu_cluster.py + test/cocotb_tests/test_sim_top.py |
| T75-T81 (随机化) | 各对应文件 |
| T82-T85 (杂项) | sim/test/test_moe.py 等 |

---

## 测试覆盖文档 (docs/test_coverage_matrix.md)

作为独立交付物，包含：

1. **概述** — 测试体系简介、双层架构说明、统计摘要
2. **模块×测试类型矩阵** — 核心表格，每格标注具体测试函数名
3. **测试清单索引** — 按文件列出所有测试函数及类型标签
4. **空白填补跟踪** — 85 个新测试的实现状态
5. **维护规则** — 新增测试时必须更新矩阵和索引

---

## 验收标准

1. 85 个新测试全部实现
2. sim 层新测试通过 `pytest sim/test/ -v`
3. RTL 层新测试通过 cocotb+verilator（已有 RTL 的模块）
4. `docs/test_coverage_matrix.md` 完成并更新矩阵
5. 矩阵中所有核心模块（ISA~Cluster）的 6 种测试类型至少有 1 个 ✓
