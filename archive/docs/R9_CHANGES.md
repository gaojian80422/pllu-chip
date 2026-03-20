# PLLU-T1 变更单 — R9 (ONNX/多模态/多芯片板卡)

> 将此文件放入 pllu-chip/ 根目录，让 Claude Code 读取并应用所有变更。
> 变更完成后可删除此文件。

---

## 变更1: hardware_spec.md — LUT增加范围配置

**位置:** §3.2 指令编码表中的 SET_LUT 指令

**旧内容:**
```
010001  SET_LUT    src1,imm LUT表加载: 从L1[R[src1]×16]加载imm个条目
```

**替换为:**
```
010001  SET_LUT    src1,imm LUT表加载: 从L1[R[src1]×16]加载数据
                            数据格式: range_min(2B FP16) + range_max(2B FP16) + imm个FP16条目
                            查表时: idx = clamp((input - range_min) * inv_range, 0, 1) × (imm-1)
                            输出 = lerp(table[floor(idx)], table[ceil(idx)], frac(idx))
                            inv_range = 1/(range_max - range_min), 由硬件在SET_LUT时预计算
```

**位置:** §4.1 MAC Array 之后，新增 §4.X LUT Unit 接口

**新增内容:**
```
### 4.X LUT Unit

信号名                方向  位宽  说明
───────────────────────────────────────────────────
clk, rst_n            I     1
// 配置 (from Sequencer)
lut_load              I     1     加载脉冲
lut_load_addr         I     16    L1中LUT数据地址(×16B)
lut_load_count        I     8     条目数(最大256)
// 执行
lut_exec              I     1     执行脉冲
lut_in_addr           I     16    输入数据L1地址(×16B)
lut_out_addr          I     16    输出数据L1地址(×16B)
lut_count             I     8     处理元素数
lut_done              O     1     完成
// 反馈
fb_out                O     128
fb_in                 I     128

内部:
  256 × FP16 查表存储
  range_min, range_max, inv_range: 3个FP16寄存器(SET_LUT时从数据头部加载)
  归一化逻辑: (x - range_min) × inv_range → [0,1]
  线性插值: 1个FP16乘法器 + 1个FP16加法器
  延迟: 2周期(归一化+查表 | 插值)

预置LUT表(固件启动时加载到L1, 按需SET_LUT到各PLLU):
  GELU:    range [-8, 8],  256条目
  SiLU:    range [-12, 12], 256条目
  Sigmoid: range [-12, 12], 256条目
  Exp:     range [-17, 11], 256条目 (FP16不溢出范围)
  Tanh:    range [-4, 4],  256条目
  Reciprocal(1/x): range [0.001, 1000], 256条目 (对数间距)
```

---

## 变更2: hardware_spec.md — VEC DIV实现澄清

**位置:** §3.3 VEC ALU操作码

**旧内容:**
```
0011 DIV      out[i] = A[i] / B[i] (FP16)
```

**替换为:**
```
0011 (保留，不实现硬件除法器)
```

**位置:** §8 关键时序 之后或 §15 微程序空间验证 中

**新增说明:**
```
FP16除法实现:
  不设硬件除法器。编译器将所有除法分解为:
    LUT_EXEC(reciprocal_table, divisor) → VEC_OP(MUL, dividend, reciprocal)
  即 a/b = a × (1/b), 其中 1/b 通过 LUT 查表得到。
  Reciprocal LUT: range [0.001, 1000], 对数间距256条目, 精度匹配FP16。
  延迟: 2周期(LUT) + 1周期(MUL) = 3周期, vs 假设的硬件除法器1周期。
  面积节省: 每PLLU省~5K gates(无除法器)。
```

---

## 变更3: hardware_spec.md — 新增 §18 ONNX算子覆盖

**位置:** §17 封装和板卡 之后

**新增整节:**
```
## 18. ONNX算子覆盖 (LLM推理)

PLLU支持的ONNX算子映射(opset 23+):

计算密集:
  MatMul/Gemm           → MAC Array (GEMM微程序模板)
  Attention (opset23)   → 完整attention微程序模板 (含GQA/KV Cache)
  RotaryEmbedding(op23) → VEC(GATHER+MUL+ADD) 模板

激活函数 (全部通过LUT查表):
  Relu                  → VEC MAX(x, 0)
  Gelu/Silu/Sigmoid/Tanh/Exp/Sqrt → LUT(带范围配置)
  Softmax               → Reduce MAX + LUT(exp) + Reduce SUM + LUT(reciprocal) + VEC MUL

归一化:
  LayerNormalization    → Reduce SUM + VEC + L2全局归约 + Barrier (2次归约)
  RMSNorm(常见于Llama/Qwen) → Reduce SUM(x²) + LUT(rsqrt) + VEC MUL (1次归约, 比LayerNorm简单)

形状操作 (编译器处理, 不生成指令):
  Reshape/Squeeze/Unsqueeze/Expand/Flatten/Slice/Split → 地址重映射
  Transpose → 大多被编译器消除; 必要时用DMA 2D strided copy
  Concat(KV Cache) → 追加写入, 更新seq_len, 不移动数据

逐元素算术:
  Add/Sub/Mul         → VEC ADD/SUB/MUL
  Div                 → LUT(reciprocal) + VEC MUL (无硬件除法器)
  Neg/Abs/Clip        → VEC NEG/ABS/CLAMP
  Where               → VEC SELECT
  Cast                → VEC CAST_I4_F16 / CAST_F16_I4
  Pow(x²)             → VEC MUL(x, x)

归约:
  ReduceSum/Mean/Max/Min → Reduce单元对应模式
  ArgMax/ArgMin          → Reduce ARGMAX/ARGMIN

量化:
  QuantizeLinear      → VEC SCALE + CAST
  DequantizeLinear    → MAC内置dequant
  MatMulInteger       → MAC INT4/INT8模式

MoE:
  TopK                → PriorityQueue (k≤8, MoE通常top-2)
  Gather(专家选择)     → DMA从L2读专家权重
  Scatter(combine)    → DMA写回L2 (编译器生成地址序列)

不支持(LLM不需要):
  Conv2D/MaxPool等视觉算子 → Patch Embedding可分解为MatMul
  If/Loop控制流 → MoE用标准算子分解
  
多模态(Vision):
  Patch Embedding的Conv2D(kernel=stride=16) → 等价MatMul, MAC直接执行
  ViT Transformer层 → 复用标准Transformer微程序模板
  Host端做图片预处理, Tile端只看到更长的token序列, 零硬件改动
```

---

## 变更4: hardware_spec.md — 新增 §19 多芯片板卡规格

**位置:** §18 之后

**新增整节:**
```
## 19. 多芯片板卡 (PLLU-T1 ×4)

PLLU-T1芯片不需要任何改动。多芯片板卡是纯PCB集成。

板载互联: GbE交换芯片(RTL8367S, 5端口L2交换, ~$3)
  4端口连4颗PLLU-T1, 1端口连外部RJ45(上行)
  板内chip-to-chip延迟: ~140μs (和外部交换机一样, GbE协议栈主导)
  板间扩展: 外部RJ45连交换机, 无限扩展, 和单Tile板完全一样

供电: USB-C PD 20V/2A (40W) 或 12V DC
功耗: 4 × 5.8W = 23.2W
散热: 大面积散热片(热阻2°C/W), 被动散热可行

软件影响: 零
  每颗芯片独立启动/DHCP/通信, 固件不感知同板/跨板
  Host Runtime通过Discovery发现4个Tile, 自动分配PP/EP

产品线:
  PLLU-T1单Tile:  $149-249, 5.8W,  1-3B模型甜区
  PLLU-T1四合一:  $499-799, 23.2W, 8-14B模型, 或4路独立1-3B服务
  多板集群:       $1K-3K, 30B+ MoE
```

---

## 变更5: dev_guide.md — 编译器路径修正

**位置:** §2 项目目录结构中 host/tools/ 部分

**旧内容:**
```
│   ├── gguf_to_pllu.py       # GGUF→.pllu格式转换
```

**替换为:**
```
│   ├── gguf_to_pllu.py       # GGUF→.pllu (Phase 2, 最快落地路径)
│   ├── onnx_to_pllu.py       # ONNX→.pllu (Phase 3, 通用路径)
```

**位置:** §8 .pllu模型文件格式 之后，新增 §9

**新增整节:**
```
## 9. 编译器路径

三条路径, 分阶段实现, 输出相同的.pllu文件:

Phase 2: GGUF直转 (gguf_to_pllu.py, ~1000行Python)
  输入: llama.cpp量化好的GGUF文件(Q4_K_M/Q4_K_S)
  方法: 读GGUF权重+元数据, 按模型结构(Llama/Qwen/Phi)选择微程序模板
  覆盖: 结构已知的模型(Llama 1-8B, Qwen 0.5-3B, Phi-2/3)
  优点: 最快能跑, 量化已做好, 不依赖ONNX/PyTorch

Phase 3: ONNX编译器 (onnx_to_pllu.py, ~3000行Python)
  输入: ONNX模型文件(推荐opset 23+, 含Attention/RotaryEmbedding高级算子)
  方法: 遍历ONNX图, 每种算子映射到PLLU微程序模板
  覆盖: 任何能导出为ONNX的模型
  优点: 通用; opset23高级算子免去模式匹配
  限制: MoE动态路由需分解为标准算子; INT4量化需编译时处理或GGUF辅助

Phase 4+: MLIR后端 (需团队, 3-6人月)
  输入: torch-mlir或onnx-mlir的Linalg IR
  方法: PLLU MLIR Dialect + 自动tiling/fusion
  优点: 全局优化, 最高性能
  限制: 需要MLIR专业知识和更多人力

三条路径共享:
  .pllu文件格式(§8)
  微程序模板库(sim/中验证过的GEMM/Attention/FFN/LayerNorm模板)
  量化scale格式
```

---

## 变更6: dev_guide.md — 多模态支持说明

**位置:** §5 关键设计约束 末尾

**新增:**
```
### 5.7 多模态(图片/视频)支持
- 硬件和ISA零改动。多模态LLM的Vision Encoder输出是标准token序列。
- Patch Embedding (Conv2D kernel=stride) 等价于MatMul, MAC直接执行。
- ViT Transformer层复用标准微程序模板。
- v1推荐: Host端做图片预处理+Patch Embedding, 传embedding给Tile。
  Tile不感知文本/视觉token区别, 只看到更长的序列。
- 协议扩展: Host端可选新增消息类型传原始patch数据, 或直接在
  INFERENCE_START中传token embedding而非token ID。

### 5.8 多芯片板卡
- PLLU-T1芯片零改动。板载GbE交换芯片($3)实现chip-to-chip互联。
- 板内延迟和外部交换机一样(~140μs, GbE协议栈主导)。
- 固件/Host Runtime不感知同板/跨板, 每颗芯片独立IP。
- v2如加SerDes, 板内通信可加速70×(对4+Tile长prompt Prefill有意义)。
```

---

## 变更7: dev_guide.md — LUT预置表列表

**位置:** §4 Phase 0 Step 5 验收标准

**旧内容:**
```
Step 5:  sim/lut.py + sim/test/test_lut.py
  验收: 加载GELU/SiLU/Sigmoid表 → 查表+线性插值
        vs numpy实现的最大绝对误差 < 2^-10 (FP16精度)
```

**替换为:**
```
Step 5:  sim/lut.py + sim/test/test_lut.py
  验收: 实现带范围配置的LUT (range_min, range_max, 256条FP16)
        预置表:
          GELU:       range [-8, 8]
          SiLU:       range [-12, 12]
          Sigmoid:    range [-12, 12]
          Exp:        range [-17, 11]
          Tanh:       range [-4, 4]
          Reciprocal: range [0.001, 1000] (对数间距)
        每种函数: 查表+线性插值 vs numpy, 最大绝对误差 < 2^-10 (FP16精度)
        边界测试: 输入超出range时正确clamp到边界table值
```

---

## 变更8: CLAUDE.md — 新增ONNX和多模态摘要

**位置:** "关键设计约束" 列表末尾

**新增:**
```
10. **LUT范围配置**: SET_LUT同时加载range_min/range_max/table, 不同激活函数用不同范围
11. **无硬件除法器**: VEC DIV通过LUT(reciprocal)+MUL实现, 编译器自动分解
12. **ONNX支持**: opset23+ Attention/RotaryEmbedding高级算子直接映射; 36个LLM算子全覆盖
13. **多模态**: 零硬件改动, Vision Encoder的Patch Embedding=MatMul, ViT层复用Transformer模板
14. **多芯片板卡**: 零芯片改动, 板载GbE交换芯片, 软件完全透明
```

---

## 变更9: sim/lut.py 的实现要求变更

旧的LUT stub只需要256条目查表。新要求:

```python
"""
LUT实现要求 (R9变更):
  - 每个LUT实例持有: range_min(FP16), range_max(FP16), inv_range(FP16预计算), table[256](FP16)
  - SET_LUT加载时: 从数据头部读range_min/max, 然后读256条目, 预计算inv_range
  - 查表: normalized = clamp((input - range_min) * inv_range, 0, 1)
          index = normalized * 255
          output = lerp(table[floor(index)], table[ceil(index)], frac(index))
  - 预置表生成函数: generate_gelu_table(), generate_silu_table(), etc.
"""
```

---

## 变更汇总

```
文件                    变更类型    变更内容
──────────────────────────────────────────────────────────
docs/hardware_spec.md   修改        SET_LUT指令加范围配置
docs/hardware_spec.md   修改        VEC DIV操作码改为保留
docs/hardware_spec.md   新增        §4.X LUT Unit接口信号
docs/hardware_spec.md   新增        §18 ONNX算子覆盖表
docs/hardware_spec.md   新增        §19 多芯片板卡规格
docs/dev_guide.md       修改        host/tools/加onnx_to_pllu.py
docs/dev_guide.md       新增        §9 编译器路径(GGUF→ONNX→MLIR)
docs/dev_guide.md       新增        §5.7 多模态支持说明
docs/dev_guide.md       新增        §5.8 多芯片板卡说明
docs/dev_guide.md       修改        Step 5 LUT验收标准(加范围配置)
CLAUDE.md               新增        约束10-14(LUT/DIV/ONNX/多模态/多芯片)
sim/lut.py              (stub)     实现要求变更说明
```

所有变更不影响ISA指令数(仍35条)、不影响硬件面积、不改变开发顺序(Phase 0 Step 1-10不变)。
