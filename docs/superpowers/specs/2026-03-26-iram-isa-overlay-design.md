# IRAM 根本性解决：ISA 间接寻址 + LOAD_IMM16 + Overlay 代码加载

## 问题

Qwen 0.5B 单层微程序 2249 条指令。核心膨胀原因：

1. **L2 reduce 展开**（702 条/42%）：LOAD_IMM R12=281,282,...,354 连续递增 slot 索引，因无间接寻址无法循环化。l2_reduce_max 和 l2_reduce_sum 结构相同（仅 reduce mode 不同）但各 351 条。
2. **FP16 常量加载**（87 条）：14-bit imm 不够，需 LOAD_IMM+SHL+OR 三条拼 16-bit。
3. **主程序未充分子程序化**（708 条 FFN/attention 大块）。

## 目标

- 系统性压缩指令数（2249 → ~1300），确保未来更大模型也能放得下
- 新增 overlay 机制彻底解除 IRAM 容量限制

## 前置条件

- IRAM 已从 1024 扩容到 4096（仿真器已完成，RTL Config.scala 的 iramDepth 需同步更新为 4096）
- hardware_spec.md Sequencer 接口的 iram_wr_addr 位宽需从 10 扩至 12 位（与参数表 IRAM_DEPTH=4096 一致）

## 设计

### 1. ISA 扩展（4 条新指令）

现有 44 条指令（不含 RESERVED），19 个空闲 opcode 槽。

| Opcode | 指令 | 编码格式 | 语义 |
|--------|------|---------|------|
| 0x15 | `LOAD_L1_R` | dst, src1, src2 | `R[dst] = L1[(R[src1] + R[src2]) * 2]` 寄存器间接读 |
| 0x16 | `STORE_L1_R` | dst, src1, src2 | `L1[(R[src1] + R[src2]) * 2] = R[dst]` 寄存器间接写 |
| 0x17 | `LOAD_IMM16` | dst, imm16 | `R[dst] = imm16` 加载完整 16-bit 立即数 |
| 0x30 | `OVERLAY_LOAD` | imm | 从 L2 加载代码段到 IRAM，完成后 PC=0 继续执行 |

**编码：**

```
LOAD_L1_R:    [31:26]=0x15 [25:22]=dst [21:18]=src1(base_reg) [17:14]=src2(offset_reg) [13:0]=reserved
STORE_L1_R:   [31:26]=0x16 [25:22]=dst [21:18]=src1(base_reg) [17:14]=src2(offset_reg) [13:0]=reserved
LOAD_IMM16:   [31:26]=0x17 [25:22]=dst [21:6]=imm16(无符号)   [5:0]=reserved
OVERLAY_LOAD: [31:26]=0x30 [25:22]=0   [21:18]=0              [17:14]=0 [13:0]=overlay_id
```

**间接寻址说明：**

LOAD_L1_R/STORE_L1_R 的地址计算为 `byte_addr = (R[src1] + R[src2]) * 2`。这与现有 LOAD_L1/STORE_L1 的 `(R[src1] + imm) * 2` 结构一致，仅将立即数偏移替换为寄存器偏移。寻址粒度为 2 字节（16-bit word），与现有指令统一。

对于 L2 reduce 循环化场景，编译器将 slot 索引预乘 8 存入基址寄存器（slot*8 = 该 slot 在 word 寻址空间的起始位置），word 偏移存入偏移寄存器。

**LOAD_IMM16 编码说明：**

imm16 占用 bit[21:6]，跨越标准格式的 src1/src2/imm 字段。软件表示采用方案：`Instruction` dataclass 新增 `imm16` 字段，encode/decode 对 LOAD_IMM16 opcode 特殊处理——encode 时将 imm16 写入 bit[21:6]，decode 时从 bit[21:6] 提取 imm16。标准字段 src1/src2/imm 在此 opcode 下无意义。

**OVERLAY_LOAD overlay_id：**

使用 imm[2:0]（3 bits），范围 0-7，与段表 8 个条目对应。imm[13:3] 保留为 0。

### 2. Overlay 硬件机制

**段表（Overlay Table）：** RISC-V 初始化时通过 MMIO 配置，每 PLLU 本地存储。模型加载时一次性配置，层间不更新（同一模型所有层共享相同的代码段布局）。

```
MMIO 寄存器 (每 PLLU):
  +0xA0  OVERLAY_TABLE[0].L2_ADDR   RW  32  段 0 在 L2 中的字节地址
  +0xA4  OVERLAY_TABLE[0].LENGTH    RW  16  段 0 的指令条数
  +0xA8  OVERLAY_TABLE[1].L2_ADDR   RW  32
  +0xAC  OVERLAY_TABLE[1].LENGTH    RW  16
  ...共 8 个段 (overlay_id 0-7)
```

**执行流程：**

```
Sequencer 取到 OVERLAY_LOAD:
  1. stall = true，停止取指
  2. 读段表: l2_addr = table[imm].l2_addr, len = table[imm].length
  3. 若 len == 0 或 overlay_id >= 8: 设置 error_illegal_inst, HALT
  4. 向 L2 发起 burst 读: 从 l2_addr 读 len 个 32-bit word
  5. 逐字写入 IRAM[0..len-1]（复用 iram_wr 端口，Sequencer 已暂停不取指）
  6. 写完: PC = 0, stall = false，从新代码头执行
```

设计决策：加载完成后 PC 固定归零。当前 phase-based 切分（attention → FFN → norm）只需从段头执行，不需要跳转到任意偏移。未来若需可在段表中增加 entry_point 字段扩展。

**IRAM 端口仲裁：** RISC-V MMIO 写和 overlay 写不会同时发生（overlay 时 PLLU 在运行，RISC-V 写时 PLLU 已 HALT），用 mux 选择即可：

```
iram_wr_en   = risc_v_wr_en | overlay_wr_en
iram_wr_addr = risc_v_wr ? risc_v_addr : overlay_addr
iram_wr_data = risc_v_wr ? risc_v_data : overlay_data
```

**L2 读通道复用与仲裁：**

现有 L2_LOAD_V 通过 L2 读端口读数据到 L1。OVERLAY_LOAD 复用同一读端口，响应数据路由到 IRAM 而非 L1：

```
if overlay_loading:
  l2_read_data → IRAM 写端口
else:
  l2_read_data → L1 写端口 (现有路径)
```

L2 是 32-bank SRAM，每 bank 独立仲裁。64 个 PLLU 同时 OVERLAY_LOAD（层边界同步到达）时，每个 PLLU 读 ~500×4B = 2KB，总计 128KB。L2 有 8MB 容量和 32 bank，每 bank 服务 2 个 PLLU（128KB/32=4KB/bank），不构成带宽瓶颈。仲裁延迟会叠加，worst case 每个 PLLU 多等 ~64 cycles（L2 仲裁队列深度），总加载延迟从 500 cycles 增到 ~564 cycles，可接受。

**加载延迟：** 500 条 × 1 cycle/word + ~64 cycles 仲裁 ≈ 564 cycles ≈ 1.1μs（一层计算 ~3000 cycles ≈ 6μs，开销 ~19%）。

### 3. 编译器改动

**3.1 间接寻址消除 L2 reduce 展开**

当前展开（72 × 3 = 216 条/子程序）：
```
LOAD_IMM R12, slot_base+0;  REDUCE_OP R11, R12, mode;  STORE_L1 R11, 0, imm_0
LOAD_IMM R12, slot_base+1;  REDUCE_OP R11, R12, mode;  STORE_L1 R11, 0, imm_1
... × 72
```

循环化（~8 条）：
```
LOAD_IMM  R12, slot_base * 8  // 起始 word 地址 (slot_base * 8 words/slot)
LOAD_IMM  R13, 0              // word 偏移 = 0
LOAD_IMM  R4, 1               // 常量 1 (循环外加载，避免重复)
LOOP_START 71                  // 循环 72 次
  REDUCE_OP R11, R12, mode     // reduce (R12 用作 slot 参数)
  STORE_L1_R R11, R12, R13    // 间接写: L1[(R12 + R13) * 2] = R11
  ADD_R R12, R12, R4           // R12 += 1 (下一 word 位置)
LOOP_END
```

注: STORE_L1_R 在 LOOP 内每次执行时会等待 L1 写时隙（8 周期固定调度中 Sequencer 占周期 6）。72 次迭代的总 stall 周期与展开版相同（展开版的 STORE_L1 也要等时隙），循环化不引入额外性能惩罚。

l2_reduce_max 和 l2_reduce_sum 仅 REDUCE_OP imm 不同（{65,9} vs {64,8}），合并为 1 个参数化子程序，reduce mode 通过寄存器传入。

**节省：702 → ~15 条 ≈ 687 条**

**3.2 LOAD_IMM16 消除 SHL+OR 模式**

当前 3 条拼 FP16：`LOAD_IMM high + SHL + OR` → 1 条 `LOAD_IMM16 dst, fp16_bits`

**节省：29 处 × 2 条 = 58 条**

**3.3 Overlay split pass**

新增 `overlay_split_pass`：
- 输入：完整单层 PlluLow Module
- 按功能边界切分为多个 overlay 段（attention / FFN / norm）
- 每段尾部插入 OVERLAY_LOAD 或 HALT
- 生成段表元数据写入 .pllu 文件

编译产出结构：
```
.pllu:
  Program 0: bootstrap (常驻 ~30 条) → OVERLAY_LOAD 0
  Overlay 0: attention (~600 条)     → OVERLAY_LOAD 1
  Overlay 1: FFN (~400 条)           → OVERLAY_LOAD 2
  Overlay 2: norm/residual (~200 条) → HALT
```

**3.4 预估**

| 项目 | 当前 | 优化后 | 节省 |
|------|------|--------|------|
| L2 reduce (×2 合并+循环化) | 702 | ~15 | 687 |
| FP16 常量 (LOAD_IMM16) | 87 | ~29 | 58 |
| 主程序体 (间接寻址循环化) | 1311 | ~1100 | ~200 |
| **总计** | **2249** | **~1300** | **~950** |

无 overlay 时 1300 条已远在 4K 以内。Overlay 机制为未来更大模型兜底。

### 4. RTL 改动范围

**Sequencer：**
- 新增 4 条指令解码
- 间接寻址：L1 地址 mux（imm vs reg），计算 `(R[src1]+R[src2])*2`
- LOAD_IMM16：bit[21:6] 提取 → regFile
- Overlay FSM：IDLE → LOADING → DONE
- IRAM 写仲裁 mux
- iram_wr_addr 位宽 10 → 12

**L2 Bridge：**
- L2 响应数据路由 mux：L1 / IRAM

**MMIO：**
- Overlay 段表寄存器 (+0xA0 ~ +0xDF，8 段 × 6 bytes）

**Config.scala：**
- iramDepth: 1024 → 4096（与仿真器/hardware_spec 同步）

**不改动：** MAC/VEC/LUT/Reduce 数据通路、L1 SRAM 接口、DMA to DRAM、Barrier/消息接口。

### 5. 测试策略

**5.1 仿真器单元测试（pytest）**

ISA 编解码往返：
- LOAD_L1_R / STORE_L1_R / LOAD_IMM16 / OVERLAY_LOAD 编码→解码→编码一致
- LOAD_IMM16 特殊编码路径：imm16 字段 bit[21:6] 正确

Sequencer 指令执行：
- LOAD_L1_R: 间接读 L1，验证 `(R[src1]+R[src2])*2` 地址计算
- STORE_L1_R: 间接写 L1，回读验证
- LOAD_L1_R/STORE_L1_R 边界: base=0, base=max, offset=0..7
- LOAD_IMM16: 验证 0x0000, 0x7FFF, 0x8000, 0xFFFF
- LOAD_IMM16 写 R0（零寄存器）: 写后 R0 仍为 0
- OVERLAY_LOAD: 段表配置→触发→IRAM 内容正确→PC=0 恢复执行
- OVERLAY_LOAD 连续切换: phase0 → phase1 → phase2
- OVERLAY_LOAD 段长度为 0: 触发 error
- OVERLAY_LOAD overlay_id 越界: 触发 error
- OVERLAY_LOAD 过程中不能再次 OVERLAY_LOAD（Sequencer 已 stall）

间接寻址循环化验证：
- LOOP_START + STORE_L1_R + ADD_R 循环写 N 个 slot，与展开写 bit-exact 对比

Overlay 集成：
- 多段程序: 段 0 写 R5=111 + OVERLAY_LOAD 1; 段 1 读 R5=111 + 写 R6=222 + HALT
- 寄存器状态跨 overlay 保留
- L1 数据跨 overlay 保留

**5.2 RTL cocotb 测试**

Sequencer 模块：
- test_load_l1_r: 间接读，与直接读对比
- test_store_l1_r: 间接写+回读
- test_load_l1_r_boundary: 边界地址测试
- test_load_imm16: 各种 16-bit 值写入寄存器
- test_load_imm16_zero_reg: 写 R0 无效
- test_overlay_fsm: OVERLAY_LOAD → stall → IRAM 写入 → PC=0 恢复
- test_overlay_iram_content: overlay 后 IRAM 内容与 L2 源一致
- test_overlay_back_to_back: 连续 OVERLAY_LOAD 覆盖
- test_overlay_error_invalid_id: overlay_id >= 8 触发 error
- test_overlay_error_zero_length: 段长度 0 触发 error
- test_iram_port_arbitration: overlay 期间与 RISC-V 写互斥

PlluUnit 集成：
- test_indirect_l1_loop: 循环+间接寻址写 L1，读回验证
- test_overlay_full_flow: 配段表 → 段0 → OVERLAY_LOAD → 段1 → HALT

**5.3 编译器测试**

- LOAD_IMM16 lowering: 产出 1 条而非 3 条，ISA 编码 bit[21:6] 正确
- l2_reduce 循环化: LOOP + STORE_L1_R，指令数 < 20
- l2_reduce_max/sum 合并为 1 个子程序
- overlay_split_pass: 切分正确，段表元数据正确

**5.4 E2E token 验证**

- Qwen 0.5B 编译+仿真，提示词 "你好"
- 验证 2 个输出 token: 期望 [3837, 35946]（"，我"），与 HF 参考硬编码对比
- 可通过参数指定验证 token 数（默认 2）
- overlay 模式 vs 非 overlay 模式输出 bit-exact
- 最终打印 PASS/FAIL + 实际 vs 期望 token 文本

### 6. 约束与风险

- OVERLAY_LOAD 期间不能执行计算（Sequencer stall），加载延迟是纯开销（~19%）
- 寄存器和 L1 在 overlay 切换时保留，但 IRAM 被覆盖——CALL/RET 返回地址在 overlay 后失效，编译器确保不跨 overlay 边界使用 CALL/RET
- Overlay 段数上限 8（段表条目数），当前设计足够（Transformer 层 3-4 个 phase）
- 间接寻址的 L1 地址仍受 64KB 限制，word 地址值由编译器保证合法
- L1 固定时隙调度：LOAD_L1_R/STORE_L1_R 等待时隙的行为与现有 LOAD_L1/STORE_L1 相同，循环化不引入额外性能惩罚
