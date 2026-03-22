# PLLU-T1 FPGA前测试覆盖增强 — 设计规格

> 日期: 2026-03-22
> 状态: 审查通过（已修复5个Issue + 6个Important）
> 范围: 测试增强 + RTL修复 + 静态检查（不含FPGA板级适配）

## 1. 背景与目标

当前测试基础设施共842个测试，三层全绿：
- Python sim: 475测试（33个文件）
- RTL cocotb: 367测试（38模块×Verilator+Icarus双仿真器）
- 形式验证: 12个模块BMC（async_fifo, axi_interconnect, barrier_tree, dma_fsm, interrupt_ctrl, l1_timeslot, msg_fifo, pllu_cluster, pllu_unit, seq_loop_stack, sequencer_fsm, watchdog）

T01-T92覆盖矩阵100%完成。

问题：842个测试全是**定向测试**，验证的是"设计者想到的场景"。FPGA前需要增强"设计者没想到的场景"的发现能力。

### 目标

1. 修复已知的RTL功能缺陷（RISC-V DRAM stub、中断映射）
2. 建立系统化随机验证体系
3. 扩展形式验证属性集
4. 增加SoC级长workload测试
5. 建立CDC/Lint静态检查流程
6. 建立覆盖率度量体系
7. 统一测试命令行文档
8. 修复PROMPT.md Ralph Loop无法停止问题

## 2. 优先级排序

排序原则：**先修"假绿"→再补"测不到"→最后建"度量体系"**。

| 优先级 | 类别 | 理由 |
|--------|------|------|
| 基础设施 | 测试命令行文档 | 后续所有阶段的命令统一入口 |
| P0 | RTL修复 | DRAM stub=启动链路断裂，中断映射=spec/RTL分裂 |
| P1 | 随机验证体系 | FPGA前ROI最高，找"没想到的场景" |
| P2 | 形式验证扩展 | 数学证明"所有可达状态"安全 |
| P3 | SoC级长workload | 发现系统级交互bug |
| P4 | CDC/Lint signoff | 开源工具做80%价值 |
| P5 | 覆盖率度量 | 量化回答"够不够" |
| 尾部 | PROMPT.md Ralph Loop修复 | 不影响测试，最后处理 |

## 3. 基础设施：测试命令行文档

### 3.1 新建 `docs/test_guide.md`

统一测试命令行参考，涵盖：

- 快速回归（smoke）：`pytest sim/test/ -m smoke`
- 全量Python sim：`pytest sim/test/ -v`
- RTL双仿真器：完整TOPLEVEL↔MODULE映射表 + 批量脚本
- 形式验证：`cd test/formal && sby -f <module>.sby bmc`
- Lint/CDC检查：`make lint` / `make check-cdc`
- 覆盖率收集：`make coverage` / `make coverage-rtl`
- 随机种子控制：`PLLU_RANDOM_SEED=42 PLLU_RANDOM_ROUNDS=100 pytest ...`
- 测试标签：smoke / nightly / slow

### 3.2 更新 `CLAUDE.md`

"运行测试"小节保留最常用命令，增加指向 `docs/test_guide.md`。

### 3.3 更新 `PROMPT.md`

RTL映射表保留（自动循环仍需要），加注释指向 `docs/test_guide.md`。

## 4. P0: RTL修复

### 4.1 RISC-V DRAM stub 真实化

**现状**: `PlluSocCore.scala` 的 `dramAxiAdapter` 读返回0/写丢弃。

**修复方案**: RISC-V通过 `AxiInterconnect` 的slave端口访问DRAM地址空间(0x2000_0000)，与DMA共享仲裁。

**仲裁策略**: RISC-V优先级低于DMA（RISC-V访问DRAM为低频操作：读logits/写配置，DMA为高吞吐数据搬运）。使用已有的 `AxiLite4SimpleArbiter` 轮转仲裁，RISC-V端口接入最低优先级slot。测试需验证：DMA高负载下RISC-V请求仍能在有限周期内完成（不被永久饿死）。

**修改文件**:
- `rtl/src/main/scala/pllu/soc/PlluSocCore.scala` — 替换stub为真实AXI连接
- 重新生成Verilog

**新增测试**:
- cocotb `test_riscv_subsystem` 增加DRAM读写验证（写入→读回→对比）
- cocotb `test_sim_top` 增加RISC-V经AXI读写DRAM场景
- cocotb `test_sim_top` 增加DMA高负载+RISC-V并发读DRAM场景（验证不饿死）

### 4.2 中断映射修正

**现状**: RTL bit4=Watchdog, bit3=TempAlert，注释声称TempAlert在bit4。

**修复方案**:
- `docs/hardware_spec.md` 新增中断映射表（bit0-bit7），作为唯一权威来源
- RTL注释与实际映射对齐（不改映射顺序，改注释和文档）
- cocotb `test_interrupt_ctrl` 增加全8位源映射验证

**新增测试**: ~8个

## 5. P1: 随机验证体系

### 5.1 基础设施

**conftest.py 扩展**:

```python
# 环境变量控制
PLLU_RANDOM_SEED  = int(os.environ.get("PLLU_RANDOM_SEED", "2026"))
PLLU_RANDOM_ROUNDS = int(os.environ.get("PLLU_RANDOM_ROUNDS", "20"))

@pytest.fixture
def rng(request):
    """提供可复现的随机数生成器，失败时打印种子"""
    # 用 hashlib 确保跨运行确定性（Python hash() 受 PYTHONHASHSEED 影响）
    import hashlib
    h = int(hashlib.sha256(request.node.nodeid.encode()).hexdigest(), 16)
    seed = (PLLU_RANDOM_SEED + h) % (2**32)
    gen = np.random.default_rng(seed)
    request.node.user_properties.append(("seed", seed))
    return gen

@pytest.fixture
def rounds():
    return PLLU_RANDOM_ROUNDS
```

**pytest marker 定义** (pyproject.toml):

```toml
[tool.pytest.ini_options]
markers = [
    "smoke: <10s, CI每次跑",
    "nightly: <5min, 每日跑",
    "slow: >5min, 手动/周末跑",
]
addopts = "-v --tb=short -m 'not slow and not nightly'"
```

### 5.2 新增随机测试

| 文件 | 模块 | 随机化维度 | 默认轮数 |
|------|------|-----------|---------|
| test_isa_random.py | ISA编解码 | 全42条opcode随机字段+往返一致性 | 100 |
| test_sequencer_random.py | Sequencer | 随机合法指令流+寄存器状态验证 | 50 |
| test_mac_random.py | MAC | 3精度×随机权重×激活×scale | 50 |
| test_vec_random.py | VEC ALU | 16种op×随机FP16输入(含subnormal/inf/nan) | 100 |
| test_lut_random.py | LUT | 6函数×随机范围×随机输入×插值精度 | 100 |
| test_dma_random.py | DMA | 方向×长度×对齐×并发队列深度 | 50 |
| test_barrier_random.py | Barrier | 到达延迟×掩码×超时竞争 | 30 |
| test_l2_random.py | L2 SRAM | 3端口争用(DMA+PLLU+RISC-V)×bank地址×突发长度×交错访问 | 30 |
| test_axi_random.py | AXI握手 | 反压延迟×突发暂停×多端口并发 | 30 |

**约束随机策略**（不是纯随机）:
- ISA: opcode在42条范围内，寄存器索引0-15，立即数合法范围
- Sequencer: PC不越界、循环正确嵌套、DMA参数在L1范围内
- DMA: 长度对齐到16B、偏移在L1/L2范围内

### 5.3 异常注入测试

在随机框架上叠加，集成到对应模块的随机测试文件中：

| 注入类型 | 验证目标 |
|---------|---------|
| 非法opcode | Sequencer进入错误态而非死锁 |
| DMA溢出 | bounds check拦截，不corrupt L1 |
| MAC INT32溢出 | dequant输出inf而非corruption |
| 消息超256B | 接口拒绝，不corrupt FIFO |

## 6. P2: 形式验证扩展

### 6.1 新增属性

**Sequencer (4条)**:

| 属性 | 类型 | 描述 |
|------|------|------|
| PC不越界 | safety | `0 ≤ PC < 256` 恒成立 |
| stall终将释放 | liveness | stall后50周期内释放或进入错误态 |
| loop stack不溢出不下溢 | safety | `0 ≤ sp ≤ 3` |
| HALT可达 | liveness | 非错误状态存在路径到达HALT |

**DMA (3条)**:

| 属性 | 类型 | 描述 |
|------|------|------|
| 请求不丢失 | data integrity | 入队 = 完成 + 当前队列深度 |
| 完成脉冲一一对应 | protocol | done数 = 完成传输数 |
| 队列不溢出 | safety | 保留并增加BMC深度到50 |

**L1 SRAM (2条)**:

| 属性 | 类型 | 描述 |
|------|------|------|
| 双缓冲隔离 | safety | addr[15] XOR active_buf 保证不同半区 |
| 时隙无冲突 | safety | 同一时隙不双授权 |

**Barrier (2条)**:

| 属性 | 类型 | 描述 |
|------|------|------|
| mask正确性 | safety | 未mask的PLLU不影响done |
| 6周期延迟 | protocol | 全到达后恰好6周期done |

**L2 SRAM (1条)**:

| 属性 | 类型 | 描述 |
|------|------|------|
| 无永久饥饿 | liveness | 每个端口的请求在N周期内被服务（3端口轮转仲裁） |

**AXI/MMIO (2条)**:

| 属性 | 类型 | 描述 |
|------|------|------|
| 握手不悬挂 | liveness | valid后BMC深度内见ready |
| 响应完整 | protocol | AW/AR请求必有B/R响应 |

**CDC同步模块 (2条)**:

| 属性 | 类型 | 描述 |
|------|------|------|
| handshake_sync正确性 | protocol | req/ack四相握手完整，数据在稳定期采样 |
| pulse_sync正确性 | protocol | toggle同步+边沿检测，脉冲不丢不重 |

> 注: async_fifo已有BMC(.sby)，sync_2ff为纯组合逻辑无需单独BMC。

### 6.2 与已有BMC的关系

已有12个.sby中部分属性与新增有重叠：
- `sequencer_fsm.sby` 已有FSM状态合法性 → 新增PC不越界、stall释放（扩展）
- `seq_loop_stack.sby` 已有栈深度 → 新增溢出/下溢边界（扩展）
- `dma_fsm.sby` 已有队列不溢出 → 新增请求不丢失、完成脉冲对应（扩展）
- `l1_timeslot.sby` 已有时隙轮转 → 新增双缓冲隔离（扩展）

实施时先审查已有属性，避免重复。

### 6.3 实施

- SpinalHDL `GenerationFlags.formal` 块中添加 `assert()`/`assume()`
- 新增 .sby 文件，BMC深度提升到50
- 对 liveness 用有限深度 cover+assert 模式

**新增**: ~10个 .sby 文件, 16条属性

## 7. P3: SoC级长workload

### 7.1 新增测试

**test_e2e_attention.py — 完整Transformer层**:
- 配置: 8 PLLU(2×4 Mesh), hidden_dim=64, num_heads=4, GQA 4:1
- 覆盖: QKV→RoPE→GQA Attention(softmax via LUT+Reduce)→Output→FFN→LayerNorm→残差
- 验证: vs NumPy cosine_similarity > 0.99
- 关键: pllu_id%4==0 负责KV-cache写入

**test_e2e_multi_token.py — 多token连续推理**:
- prefill 4 token + decode 8 token
- 每token: RISC-V更新R2→PLLUs执行32层→logits到L2
- 验证: KV-cache累积、RoPE递增、参数表切换
- 连续12 token不重置，验证无状态泄漏

**test_e2e_backpressure.py — 背压/拥塞**:
- DMA队列满时提交 → stall正确 + 恢复不丢数据
- L2仲裁冲突 → 轮转公平 + 无饿死
- Barrier超时后恢复 → 错误标志置位 + 后续可用
- 消息FIFO满时发送 → 反压 + 不丢消息

**test_e2e_long_stability.py — 长时间稳定性** (`@pytest.mark.slow`):
- 32层×10轮，随机权重
- 每轮独立验证余弦相似度
- 验证无状态泄漏、无累积误差漂移
- 预估运行时间: ~2-5分钟（Python sim，视CPU性能）

**新增**: ~15个测试

### 7.2 回归层级

| 层级 | 命令 | 内容 | 触发时机 |
|------|------|------|---------|
| smoke | `pytest -m smoke` | 核心功能快速验证 | 每次CI |
| default | `pytest` | 全量sim（不含slow/nightly） | 每次提交 |
| nightly | `pytest -m "not slow"` | 含随机100轮 | 每日 |
| pre-release | `make pre-release` | 全量sim+RTL双仿真+formal+lint+CDC+RDC+覆盖率 | FPGA前/版本发布 |

## 8. P4: CDC/Lint signoff

### 8.1 层1: Verilator严格Lint

- `test/lint/run_lint.sh` — 全38模块 `verilator --lint-only --Wall`
- `test/lint/lint_waivers.txt` — SpinalHDL允许的已知warning + 理由
- 目标: zero error, warning全部有waiver

### 8.2 层2: CDC直连检测

- `test/lint/check_cdc.py` — 解析Verilog，识别跨域信号
- 检查: 每条跨域路径经过 async_fifo/sync_2ff/handshake_sync/pulse_sync
- 输出: 违规路径 + 合规清单
- 局限: 基于命名约定，非形式化证明

### 8.3 层3: RDC (Reset Domain Crossing) 检测

- `test/lint/check_rdc.py` — 解析Verilog，识别异步复位信号跨域
- 检查: 所有异步复位释放经过同步器（sync_2ff或专用reset synchronizer）
- 检查: 多电压域（0.9V/1.1V/1.8V/3.3V）间的复位顺序依赖
- 输出: 复位域列表 + 跨域路径 + 同步策略
- 局限: 同CDC检测，基于命名约定分析

### 8.4 层4: Yosys综合检查

- 核心模块 `yosys -p "read_verilog; synth; stat"`
- 检查: 无 `$latch`、面积基线记录

### 8.5 集成

```bash
make lint        # Verilator --Wall
make check-cdc   # CDC直连检测
make check-rdc   # RDC复位域检测
make synth-check # Yosys综合
```

## 9. P5: 覆盖率度量

### 9.1 功能覆盖 (Python sim)

conftest.py 中轻量 CoverageCollector:

| 组 | 覆盖点 | bin数 |
|----|--------|-------|
| isa_opcode | 42条指令 | 42 |
| mac_mode | W4A4/W4A8/FP16 | 3 |
| vec_op | 16种操作 | 16 |
| lut_func | 6种激活函数 | 6 |
| reduce_op | SUM/MAX/MIN/ARGMAX/ARGMIN/PREFIX_SUM | 6 | CUSTOM(opcode 110)未实现，显式排除 |
| dma_direction | 4方向×3基地址 | 12 | |
| dma_size | small(<64B)/med/large(>2KB)/max(4KB) | 4 | |
| stall_type | DMA/L2/MAC/Barrier | 4 | |
| interrupt_src | 8个中断源 | 8 | |
| fp16_edge | zero/subnormal/inf/nan/max/min | 6 | |
| barrier_mask | 全掩/部分/单PLLU | 3 | |
| error_path | 非法opcode/DMA越界/队列溢出/超时/l2_ecc_double | 5 | 匹配hardware_spec error_status[7:0] |
| mmio_register | 各外设关键寄存器读写 | ~20 | 按模块统计 |

**合计**: ~130个bin（精确数量视MMIO寄存器统计），目标100%命中。

### 9.2 代码覆盖 (Python sim)

- `pytest-cov`: `pytest sim/test/ --cov=sim --cov-branch --cov-report=html`
- 目标: 核心模块行覆盖 >95%, 分支覆盖 >85%

### 9.3 RTL覆盖 (可选)

- Verilator `--coverage` 对5个核心模块
- 目标: toggle >80%, line >90%

### 9.4 集成

```bash
make coverage        # Python功能覆盖+代码覆盖
make coverage-rtl    # Verilator覆盖率(可选)
make coverage-report # 汇总报告
```

## 10. 尾部: PROMPT.md Ralph Loop 修复

Ralph Loop在最终迭代后无法自行停止。需分析PROMPT.md中的退出条件逻辑，添加明确的终止判断（如连续N轮全绿且无新增测试时自动停止）。

## 11. 预期产出汇总

| 阶段 | 新增/修改文件 | 新增测试数 |
|------|-------------|-----------|
| 基础设施 | 3 (test_guide.md + CLAUDE.md + PROMPT.md) | 0 |
| P0 RTL修复 | ~5 RTL/spec文件 | ~8 |
| P1 随机验证 | 9个测试文件 + conftest扩展 | ~450+ (轮次×模块) |
| P2 形式验证 | ~10个.sby + SpinalHDL属性 | 16条属性 |
| P3 长workload | 4个测试文件 | ~15 |
| P4 CDC/Lint/RDC | 4个脚本 + Makefile | 静态检查 |
| P5 覆盖率 | conftest扩展 + 报告脚本 | ~130个覆盖点bin |
| 尾部 | PROMPT.md | 0 |

## 12. 验收标准

- P0: RISC-V可通过AXI读写DRAM（含DMA并发不饿死），中断映射文档/RTL/测试三方一致
- P1: 随机测试默认轮数下全绿，种子可复现（hashlib确定性hash）
- P2: 16条新属性BMC全部PASS（含L2无饿死、CDC同步模块正确性）
- P3: 完整Transformer层 cosine_similarity > 0.99，多token无状态泄漏
- P4: Lint zero error, CDC/RDC命名约定检查零未waiver违规（已知局限已文档化）
- P5: ~130个功能覆盖bin 100%命中，核心模块行覆盖 >95%
- 尾部: Ralph Loop可在全绿条件下自行终止
