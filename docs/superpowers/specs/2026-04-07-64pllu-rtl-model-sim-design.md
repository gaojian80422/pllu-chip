# 64-PLLU 全 RTL 模型级仿真设计

> 目标：在 64-PLLU 全配置 RTL 仿真上跑通所有已验证模型（6个），实现 hidden state + token 输出 + 多 token 自回归与 Python sim 完全一致。

## 1. 设计原则

**sim / FPGA / ASIC 只换配置，不改代码。** 差异仅体现在平台层（PlluSimTop / PlluFpgaTop / PlluAsicTop），核心逻辑层（PlluSocCore / PlluCluster）完全共享。

## 2. 配置层

新增 `PlluConfig.fullSim`，直接继承 `asic` 配置，保证参数永远同步：

```scala
// Config.scala
def fullSim = asic  // 与 asic 完全一致，差异仅在平台层（PlluSimTop 单时钟域 + SimDram）
```

| 参数 | sim(现有) | fullSim(新增) | fpga | asic |
|------|-----------|---------------|------|------|
| numPllus | 4 | 64 | 8 | 64 |
| mesh | 2×2 | 8×8 | 2×4 | 8×8 |
| L1 | 32KB | 64KB | 32KB | 64KB |
| L2 | 256KB | 8MB | 256KB | 8MB |
| l2Banks | 1 | 32 | 8 | 32 |
| dmaQueue | 8 | 32 | 8 | 32 |
| rxFifoDepth | 8 | 16 | 8 | 16 |

## 3. DRAM 仿真模型

新增 `SimDram.scala`，替代现有 `LiteDramBlackBox`（1KB）：

- SpinalHDL 原生组件，参数化容量（默认 2GB）
- Verilator 编译后映射为主机内存（mmap）
- 接口匹配 DmaController 的 DRAM 端口协议（req/wr/addr/wrData/rdData/grant）
- 额外提供 RISC-V AXI Lite4 slave 端口（复用现有 rvDramAxi 路径）
- 读延迟 1 拍（req 后 1 拍返回 grant + rdData）
- 双端口仲裁：DMA 端口优先级高于 RISC-V AXI 端口（RISC-V 在模型推理中几乎不访问 DRAM，冲突概率极低；冲突时 RISC-V AXI ready 拉低等待）
- 权重预加载：cocotb 直接写入 Verilator 内部数组，零仿真时钟消耗
- 容量策略：不固定 2GB。SimDram 内部用 C++ DPI-C 回调（`$readmemh` 或 mmap），避免 Verilator 为大数组生成 C++ 代码。实际只分配模型权重使用的地址范围

对接关系：
```
DmaController.io.dram → PlluSocCore.io.dram → PlluSimTop: SimDram
                                              PlluFpgaTop: DDR4 MIG
                                              PlluAsicTop: LPDDR5 PHY
```

## 4. PlluSimTop 参数化

`PlluSimTop` 已经是参数化的（`case class PlluSimTop(cfg: PlluConfig)`），无需修改签名。需要修改的是内部 DRAM 模型：将 `LiteDramBlackBox` 替换为 `SimDram`，并将 `io.dramXxx` 外部信号内化（DMA DRAM 端口不再引出到 cocotb，由内部 SimDram 直接服务）。

```scala
// PlluSimTop.scala 改动：
// 1. LiteDramBlackBox → SimDram（同时服务 DMA + RISC-V）
// 2. 移除 io.dramReq/Wr/Addr/WrData/RdData/Grant 六个外部信号
//    （fullSim 配置下 DMA DRAM 完全内部闭合）
// 3. 其余不变：UART/LED/GPIO 直通，GbE/SPI stub
```

**注意**：这意味着 `PlluFullSimTop` 的 IO 接口与 `PlluSimTop` 不同（少了 6 个 DRAM 外部信号）。现有 4-PLLU 测试依赖这些外部信号由 cocotb 驱动，因此两个变体需要共存：
- `PlluSimTop(PlluConfig.sim)` — 保留现有 IO，向后兼容
- `PlluSimTop(PlluConfig.fullSim)` — DRAM 内化，新 IO

## 5. Verilog 生成

`GenerateVerilog.scala` 新增一行：

```scala
outCfg.generate(PlluSimTop(PlluConfig.fullSim).setDefinitionName("PlluFullSimTop"))
```

与现有 `PlluSimTop`（4-PLLU）并存。

## 6. 模型编译到 RTL 仿真 Pipeline

```
阶段 1: 模型编译（复用 compile_hf）
  compile_hf(model_id, output_dir, verify_target="sim")
  → model.pllu, weights.bin, embed.npy, lm_head.npy, metadata.json

阶段 2: RTL 初始化文件生成（新增 prepare_rtl_fixture）
  复用 run_inference.py 的 setup_tile(num_pllus=64) + prepare_pllu_l1
  参数化支持 64 PLLU（setup_tile 已支持 num_pllus 参数）
  导出: dram_data, l2_data, l1_data[64], iram, regs[64], dma_bases[64]
  同时运行 Python sim 获取参考结果

阶段 3: RTL 仿真（cocotb 驱动 PlluFullSimTop）
  预加载（零时钟）: DRAM/L2/L1/IRAM 直接写内部数组
  配置（MMIO）: 寄存器/DMA基址 通过 debug bridge
  启动: GlobalCtrl.plluStart
  等待: 所有 PLLU HALT
  读回: 各 PLLU L1 hidden state 拼接
  LM Head: cocotb 侧 numpy matmul → argmax

阶段 4: 验证
  每 token hidden state bit-exact 匹配 Python sim
  每 token argmax 输出一致
  多 token 序列完全一致
```

## 7. 测试框架

新增 `test/cocotb_tests/test_model_rtl.py`：

### 核心组件

- `RtlModelFixture`: 封装编译 → Python sim 参考 → RTL 初始化
- `preload_*_direct()`: 零时钟预加载（直接写 Verilator 内部数组）
- `run_single_token_rtl()`: 单 token RTL 前向
- `run_multi_token_rtl()`: 多 token 自回归循环
- `lm_head_argmax()`: cocotb 侧 LM Head 采样

### 模型矩阵

| 模型 | prompt | max_tokens |
|------|--------|------------|
| Qwen2.5-0.5B | "1+1=" | 3 |
| Qwen2.5-0.5B-Instruct | "1+1=" | 3 |
| SmolLM2-135M-Instruct | "The capital of France is" | 3 |
| SmolLM2-360M-Instruct | "Hello, my name is" | 3 |
| Pythia-70m | "The capital of France is" | 3 |
| TinyLlama-1.1B-Chat | "What is the meaning of life?" | 3 |

验证标准：RTL 输出 token 序列与 Python sim 100% 一致（TinyLlama 允许 ≥50% 匹配，与现有标准一致）。

## 8. 预加载策略

### 首 token（全量）

| 数据 | 方式 | 时间 |
|------|------|------|
| DRAM 权重 | 直接写 SimDram.mem | 零时钟 |
| L2 RoPE/初始数据 | 直接写 L2Sram.mem | 零时钟 |
| 各 PLLU L1 | 直接写 L1Sram.mem | 零时钟 |
| 各 PLLU IRAM | 直接写 Sequencer.iram | 零时钟 |
| 寄存器 / DMA 基址 | debug bridge MMIO | 少量周期 |
| PLLU 启动 | GlobalCtrl | 1 周期 |

### 后续 token（增量）

仅更新 embedding 分片（L1）+ position 寄存器（R2）+ PC 重置。

首选方案：后续 token 也用直接内存访问更新 L1 和寄存器（与首 token 一致，零时钟）。仅 PC 重置和 PLLU 重启通过 GlobalCtrl MMIO（几个周期）。

## 9. 信号路径

SpinalHDL 将层次结构展平为 `_` 连接的信号名：

```
Scala: socCore.plluCluster.plluUnits(3).l1Sram.mem
Verilog: socCore_plluCluster_plluUnits_3_l1Sram_mem
cocotb: dut.socCore_plluCluster_plluUnits_3_l1Sram_mem
```

Verilator 默认不暴露内部信号。需要在 Makefile 中添加 `--public-flat-rw` 使所有 `Mem()` 内部数组可访问：

```makefile
ifeq ($(TOPLEVEL),PlluFullSimTop)
EXTRA_ARGS += --public-flat-rw
endif
```

**tradeoff**：`--public-flat-rw` 会增加编译时间和二进制大小。如不可接受，fallback 方案：在 `L1Sram`、`Sequencer`（IRAM）、`L2Sram`、`SimDram` 四个组件上添加 `GenerationFlags.simulation` 条件后门端口，FPGA/ASIC 生成时自动消失。

实现阶段先用 smoke test 验证 `--public-flat-rw` 的可行性和编译时间影响，再决定使用哪种方案。

## 10. 性能预估

### Verilator 编译

| 阶段 | 首次 | 增量 |
|------|------|------|
| SpinalHDL → Verilog | 2-5 分钟 | 同 |
| Verilator → C++ | 30-60 分钟 | <5 分钟 |
| C++ → 二进制 | 15-30 分钟 | <2 分钟 |

首次编译预留 1-2 小时。使用 `-O2`（而非 `-O3`，大设计 `-O3` 可能更慢）。

### RTL 仿真速度

| 模型 | 层数 | 估算 cycles/token | 仿真时间/token | 3 token |
|------|------|-------------------|---------------|---------|
| Pythia-70m | 6 | ~30K | 0.3-1s | 1-3s |
| SmolLM2-135M | 30 | ~150K | 1.5-5s | 5-15s |
| SmolLM2-360M | 32 | ~250K | 2.5-8s | 8-25s |
| Qwen2.5-0.5B | 24 | ~200K | 2-7s | 6-20s |
| TinyLlama-1.1B | 22 | ~400K | 4-13s | 12-40s |

全矩阵日常回归（RTL 已编译）：~30-45 分钟（瓶颈在模型编译和 Python sim 参考生成）。

**性能风险**：以上仿真时间未计入 DMA 仲裁排队开销。64 个 PLLU 共享单个 DmaController，当所有 PLLU 同时请求权重加载时，DMA 成为串行瓶颈。实际 cycles/token 可能高于上表估算。同理，64 个 PLLU 在 barrier 后同时请求 L2（通过 PlluL2Bridge 轮询仲裁）也会增加延迟。这些是 ASIC 真实行为，不是仿真缺陷。

### Verilator 优化参数

```makefile
EXTRA_ARGS += --threads 4 -O2 --unroll-count 256
EXTRA_ARGS += --public-flat-rw    # 暴露内部 Mem 用于直接预加载
COMPILE_ARGS += -j8
```

## 11. 运行命令

```bash
# 快速烟雾（现有 4-PLLU，不变）
make SIM=verilator TOPLEVEL=PlluClusterModelSim MODULE=test_pllu_cluster_model

# 全量 64-PLLU 模型 RTL 回归
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl

# 单模型调试
make SIM=verilator TOPLEVEL=PlluFullSimTop MODULE=test_model_rtl TESTCASE=test_pythia_70m_rtl
```

## 12. 文件清单

### 新增（3 个）

| 文件 | 说明 |
|------|------|
| `rtl/src/main/scala/pllu/SimDram.scala` | 仿真 DRAM 模型 |
| `test/cocotb_tests/test_model_rtl.py` | 64-PLLU 模型级 RTL 测试 |
| `scripts/prepare_rtl_fixture.py` | RTL 初始化文件导出 |

### 修改（4 个，小幅）

| 文件 | 改动 |
|------|------|
| `rtl/src/main/scala/pllu/Config.scala` | +3 行 `fullSim` 配置 |
| `rtl/src/main/scala/pllu/platform/PlluSimTop.scala` | LiteDramBlackBox → SimDram；fullSim 配置下移除 DRAM IO 外部信号（IO 接口变化） |
| `rtl/src/main/scala/pllu/GenerateVerilog.scala` | +2 行生成 PlluFullSimTop |
| `test/cocotb_tests/Makefile` | Verilator 64-PLLU 优化参数 |

### 不改动（核心层）

PlluSocCore / PlluCluster / PlluUnit / DmaController / L1Sram / L2Sram / compile_model.py / run_inference.py / test_pllu_cluster_model.py — 全部零改动。
