# R10 变更单 — RoPE预计算 + 算子限制清单

---

## 变更1: CLAUDE.md 约束补充

**位置:** 约束14之后新增

```
15. **RoPE sin/cos预计算**: 表由编译器生成存入.pllu文件, 模型加载时DMA到L2(512KB)。RISC-V每token写R2=current_position到各PLLU, 微程序用R2算L2偏移取cos/sin值。无需硬件三角函数。
16. **PLLU寄存器约定**: R0=0(硬件), R1=pllu_id(加载时写入), R2=current_position(每token由RISC-V更新), R3-R12=通用, R13-R15=循环计数器
```

---

## 变更2: hardware_spec.md §3.1 寄存器约定

**位置:** 寄存器文件定义

**旧内容:**
```
寄存器文件: 16 × 16-bit
  R0  = 零寄存器 (读=0, 写忽略)
  R1-R12 = 通用寄存器
  R13 = 循环计数器0 (LC0, LOOP_START/END自动操作)
  R14 = 循环计数器1 (LC1)
  R15 = 循环计数器2 (LC2)

PLLU ID: RISC-V在加载微程序时, 第0条指令的立即数填入该PLLU的ID(0-63)
```

**替换为:**
```
寄存器文件: 16 × 16-bit
  R0  = 零寄存器 (读=0, 写忽略)
  R1  = PLLU ID (RISC-V加载微程序时第0条LOAD_IMM填入, 0-63)
  R2  = current_position (RISC-V每token通过MMIO写入, decode位置)
  R3-R12 = 通用寄存器
  R13 = 循环计数器0 (LC0, LOOP_START/END自动操作)
  R14 = 循环计数器1 (LC1)
  R15 = 循环计数器2 (LC2)
```

---

## 变更3: hardware_spec.md §11.1 Decode数据流

**位置:** 步骤2 "RISC-V: 更新DMA_BASE_ACT..." 

**替换为:**
```
2. RISC-V: 
   更新DMA_BASE(WEIGHT/KV/ACT) → 
   写R2=current_position到64个PLLU(64次MMIO写, ~0.3μs) → 
   交错启动PLLUs
```

**位置:** 步骤3 每层内 "b. QKV投影" 之后

**新增:**
```
     b2. RoPE: 微程序用R2(position)算L2偏移, DMA cos/sin值(128B each)从L2→L1, VEC MUL执行旋转
```

---

## 变更4: hardware_spec.md §4.6 L2空间划分

**旧内容:**
```
空间划分 (编译器/固件管理):
  0x000000 - 0x6FFFFF  专家缓存区 (7MB, 3个热点专家×2.36MB)
  0x700000 - 0x7EFFFF  临时激活区 (960KB, FFN all-gather/LayerNorm归约)
  0x7F0000 - 0x7FFFFF  Logits缓冲区 (64KB, RISC-V采样用)
```

**替换为:**
```
空间划分 (编译器/固件管理):
  0x000000 - 0x6FFFFF  专家缓存区 (7MB, 3个热点专家×2.36MB)
  0x700000 - 0x77FFFF  RoPE cos/sin表 (512KB, 模型加载时从DRAM DMA)
  0x780000 - 0x7EFFFF  临时激活区 (448KB, FFN all-gather/LayerNorm归约)
  0x7F0000 - 0x7FFFFF  Logits缓冲区 (64KB, RISC-V采样用)
  Dense模型: 专家缓存区可全部作临时区(7MB+448KB)
```

---

## 变更5: hardware_spec.md §18 ONNX末尾追加已知限制

**位置:** §18 末尾, "不支持(LLM不需要)" 之后

**新增:**
```
已知限制(不影响LLM推理, 记录供参考):
  conv1d/conv2d通用:  需im2col+MatMul分解, 效率~25%。Patch Embedding(kernel=stride)除外=全效率
  sort/argsort:       无全排序。仅PQ top-k(k≤8)。采样top-40+由RISC-V处理
  topk(k>8):          PQ限k≤8, 更大k由RISC-V辅助(堆排序)
  sin/cos:            无硬件三角函数。RoPE用预计算表(L2存储, DMA加载)
  pow(一般n):         n=2用MUL(x,x); 其他用LUT(log)+MUL(n)+LUT(exp)链。LLM只用n=2
  floor/ceil/round:   无硬件取整。量化round在MAC dequant内完成
  bitwise(VEC级):     无向量位运算。寄存器级AND_R/OR_R可用
  cumprod/nonzero/unique: 不支持, LLM不需要
  Mamba/SSM:          可运行(conv1d分解+循环scan)但效率低, 非v1目标
```

---

## 变更6: dev_guide.md §8 .pllu文件格式

**位置:** Header字段列表末尾, padding之前

**新增字段:**
```
    rope_dim[2]       = RoPE维度 (通常=head_dim/2)
    max_seq_len[4]    = 最大序列长度
```

**位置:** Weight Section之后

**新增:**
```
  RoPE Table Section:
    cos_table[max_seq_len × rope_dim × 2B]  FP16
    sin_table[max_seq_len × rope_dim × 2B]  FP16
    (由编译工具预计算: cos/sin(pos × freq[i]), freq[i]=1/10000^(2i/head_dim))
```

---

## 变更7: sim/lut.py 预置表新增 reciprocal

确认sim/lut.py的预置表列表(Step 5)包含reciprocal(1/x):
```
  Reciprocal: range [0.001, 1000], 256条目, 对数间距
  用途: 替代硬件除法(a/b = a × reciprocal(b))
```
这在R9已列入但再次确认, 确保实现时不遗漏。

---

## 变更汇总

```
文件                    变更
────────────────────────────────────────────
CLAUDE.md               +约束15(RoPE预计算), +约束16(寄存器约定)
hardware_spec.md §3.1   R1=pllu_id, R2=position 约定
hardware_spec.md §4.6   L2空间划分加RoPE表区(512KB)
hardware_spec.md §11.1  Decode流程加RoPE步骤
hardware_spec.md §18    追加已知算子限制清单
dev_guide.md §8         .pllu格式加rope_dim/max_seq_len/RoPE表
```

核心信息: R2寄存器被约定为position, RISC-V每token更新, 微程序直接使用。
