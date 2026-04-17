# PLLU AI推理加速芯片 · 硬件规格冻结文档

> 文档版本：v3.0 | 日期：2026-04-07 | 状态：**规格更新 — DMA 架构升级**
>
> 本文档是RTL设计和Python仿真器的唯一输入。所有架构决策已最终确认。
> 与其他文档冲突时以本文档为准。如需修改，必须在本文档中先更新，然后同步到代码。
>
> v3.0 变更: DMA 从单通道 128-bit 升级为 4 通道 × 512-bit scatter DMA;
> L1 SRAM 从单端口升级为双端口 (计算端口 + DMA 专用端口)。

---

## 1. 芯片总览

```
芯片名称:    PLLU-T1 (Tile 1)
制程:        28nm
面积:        ~47 mm² (6.9mm × 6.9mm) [v3.0: +6mm² L1双端口+scatter DMA]
封装:        FCBGA-400, 20×20, 0.8mm pitch
核心时钟:    500 MHz
IO时钟:      125 MHz
DRAM:        4颗LPDDR5-6400, 各21.75 GB/s, 总87 GB/s
DMA:         4通道×512-bit scatter DMA, 有效~70 GB/s (80% LPDDR5)
算力:        W4A4 16.4 TOPS | W4A8 8.2 TOPS | FP16 4.1 TFLOPS
功耗:        ~5.8W (全载) / ~2W (省电) / ~0.3W (深度待机)
电源:        0.9V (核心) + 1.1V (DRAM VDD) + 1.8V (DRAM VDDQ) + 3.3V (IO)

推理性能 (W4A8 decode, 单芯片):
  Pythia-70m:        ~2000 tok/s   (compute-bound)
  Qwen2.5-0.5B:      ~280 tok/s   (近平衡)
  TinyLlama-1.1B:    ~150 tok/s   (memory-bound, LPDDR5 87GB/s 极限 ~158)
  Llama-3.2-3B:       ~44 tok/s   (memory-bound)

带宽平衡: 算术强度 8 FLOPS/byte (W4A8) vs 需要 47 FLOPS/byte (compute-bound)
  → ≥0.5B 模型天然 memory-bound, 这是 LPDDR5 物理极限, 非设计缺陷
  → 更大模型通过多芯片板卡 (§19) 线性扩展
```

---

## 2. 顶层模块层次

```
pllu_tile_top
├── pllu_cluster                      # 64 PLLUs + Mesh互联
│   ├── pllu_unit[0:63]              # 单PLLU (×64)
│   │   ├── sequencer                # 指令执行引擎 (4096×32-bit IRAM, 2级流水线)
│   │   ├── mac_array                # 8×8 weight-stationary脉动阵列 (含dequant+权重双缓冲)
│   │   ├── vec_alu                  # 8-lane 16-bit向量ALU
│   │   ├── lut_unit                 # 256条目查找表 (含插值)
│   │   ├── reduce_unit              # 归约单元 (sum/max/argmax/prefix_scan)
│   │   ├── feedback_mux             # 反馈总线 4:4 mux 128-bit
│   │   ├── l1_sram                  # 64KB 双端口SRAM (8-bank: 计算端口+DMA端口, 双缓冲)
│   │   ├── l1_scheduler             # L1计算端口时隙调度器
│   │   ├── msg_interface            # 4端口消息接口 (控制信号专用, <256B)
│   │   ├── debug_unit               # 调试 (单步/断点/性能计数器/错误检测)
│   │   └── priority_queue           # top-k硬件队列 (k≤8)
│   ├── mesh_interconnect            # 8×8邻居直连 128-bit 1周期/hop
│   └── barrier_tree                 # 硬件树形归约 (6周期, 64-bit mask分组)
├── l2_sram                          # 8MB共享SRAM (32-bank, 3端口: DMA+PLLU+RISC-V AXI)
├── dma_scatter_engine[0:3]           # 4通道×512-bit scatter DMA (各连1颗LPDDR5, 服务16 PLLUs)
│   ├── dram_port                    # 512-bit LPDDR5 native接口
│   ├── scatter_crossbar             # 16路128-bit L1 DMA写入端口分发
│   └── descriptor_queue             # 32条目描述符队列 + 3个32-bit基地址寄存器
├── riscv_subsys                     # RISC-V子系统
│   ├── vexriscv_core                # RV32IMC CPU
│   ├── sram_96kb                    # 固件+lwIP SRAM
│   ├── interrupt_ctrl               # 8源优先级中断控制器
│   └── watchdog                     # 1秒超时硬件看门狗
├── axi_interconnect                 # AXI-Lite crossbar
├── dram_ctrl                        # LiteDRAM LPDDR5控制器 (DFI接口)
├── gbe_mac                          # LiteEth GbE MAC (RGMII接口)
├── spi_flash_ctrl                   # SPI Flash控制器
├── uart                             # UART控制器
├── gpio_ctrl                        # GPIO + LED×3 + 温度ADC
├── timer                            # 32-bit自由运行定时器 + 比较中断
├── pll_core                         # 500MHz PLL
├── pll_io                           # 125MHz PLL
└── pad_ring                         # IO pad环 (含ESD保护)
```

---

## 3. ISA完整编码表

### 3.1 指令格式

```
31  26 25  22 21  18 17  14 13          0
┌──────┬──────┬──────┬──────┬────────────┐
│opcode│ dst  │ src1 │ src2 │ immediate  │
│6-bit │4-bit │4-bit │4-bit │ 14-bit     │
└──────┴──────┴──────┴──────┴────────────┘

寄存器文件: 16 × 16-bit
  R0  = 零寄存器 (读=0, 写忽略)
  R1  = PLLU ID (RISC-V加载微程序时第0条LOAD_IMM填入, 0-63)
  R2  = current_position (RISC-V每token通过MMIO写入, decode位置)
  R3-R12 = 通用寄存器
  R13 = 循环计数器0 (LC0, LOOP_START/END自动操作)
  R14 = 循环计数器1 (LC1)
  R15 = 循环计数器2 (LC2)
```

### 3.2 指令编码表 (42条)

```
opcode  助记符              语义
──────────────────────────────────────────────────────────────────
=== 数据移动 (0x00-0x07) ===
000000  NOP                 空操作
000001  LOAD_IMM  dst,imm   R[dst] = sign_extend(imm[13:0])
000010  LOAD_L1   dst,src1,imm   R[dst] = L1[(R[src1]+imm)×2] (读16-bit word, 地址单位2B)
000011  STORE_L1  src2,src1,imm  L1[(R[src1]+imm)×2] = R[src2] (写16-bit word)
000100  LOAD_L1_V dst,src1  从L1[R[src1]×16]读128-bit到VEC输入寄存器, R[dst]=状态
000101  MOVE      dst,src1  R[dst] = R[src1]
000110  L2_LOAD_V  dst,src1,imm  L1[R[dst]×16] ← L2[(R[src1]+sext(imm))×16]
                                 从L2读128-bit写入L1, Sequencer stall等完成
000111  L2_STORE_V src2,src1,imm L2[(R[src1]+sext(imm))×16] ← L1[R[src2]×16]
                                 从L1读128-bit写入L2, Sequencer stall等完成

=== 计算触发 (0x08-0x0F) ===
001000  MAC_START  src1,src2,imm  启动MAC: 权重L1起始=R[src1]×16, 激活L1起始=R[src2]×16, K迭代数=imm
001001  MAC_CONFIG imm      配置MAC:
                              imm[1:0]=精度(00=W4A4, 01=W4A8, 10=FP16)
                              imm[3:2]=累加(00=清零, 01=续累加)
                              imm[4]=输出模式(0=RAW INT32, 1=DEQUANT FP16)
                              注: FP16模式使用FP32累加器(FP16×FP16→FP32累加→截断FP16输出)
                              与A100/H100 Tensor Core行为一致, 避免FP16累积溢出
001010  VEC_OP    dst,src1,src2,imm  VEC: out=L1[R[dst]×16], A=L1[R[src1]×16], B=L1[R[src2]×16]
                              imm[3:0]=操作码(见§3.3), imm[11:4]=lane掩码(8-bit, 向后兼容)
                              imm[12]=input_fp32(1=FP32输入从2个连续L1 slot读取8×FP32)
                              imm[13]=output_fp32(1=FP32输出写2个连续L1 slot)
001011  LUT_EXEC  dst,src1,imm  LUT查表: 输出L1[R[dst]×16], 输入L1[R[src1]×16]
                              imm[7:0]=count, imm[8]=input_fp32, imm[9]=output_fp32
001100  REDUCE_OP dst,src1,imm  归约: 结果→R[dst](+R[dst+1]含索引), 输入L1[R[src1]×16]
                              imm[2:0]=操作码(见§3.4), imm[6:3]=输入长度(1-8), imm[7]=fp32累积
                              imm[8]=inputFp32(1=L1 读 2 words/8×FP32), imm[9]=outputFp32ToL1(1=FP32 写回 L1[srcAddr])
001101  PQ_PUSH   src1      优先队列推入: {value=L1[R[src1]×16], index=R[src1]}
001110  PQ_POP    dst       优先队列弹出: R[dst]=value, R[dst+1]=index
001111  PQ_RESET  imm       优先队列重置: imm[2:0]=k编码值(0-7)，实际k=编码值+1(1-8)

=== 配置 (0x10-0x14) ===
010000  SET_ROUTE  src1     反馈总线: R[src1]低8位配置4个mux
                              [1:0]=MAC_in源, [3:2]=VEC_in源, [5:4]=LUT_in源, [7:6]=Reduce_in源
                              每2bit: 00=MAC_out, 01=VEC_out, 10=LUT_out, 11=Reduce_out
010001  SET_LUT    src1,imm LUT表加载: 从L1[R[src1]×16]加载数据
                            数据格式: range_min(4B FP32) + range_max(4B FP32) + inv_range(4B FP32) + imm个FP16条目
                            查表时: idx = clamp((input - range_min) * inv_range, 0, 1) × (imm-1)
                            输出 = lerp(table[floor(idx)], table[ceil(idx)], frac(idx))
                            inv_range = 1/(range_max - range_min), 由软件预计算后随表数据一起加载
010010  SET_PREC   imm      全局默认精度: imm[1:0]
010011  CONFIG_MSG src1,imm 消息路由表: 条目imm[2:0]的配置 = R[src1]
010100  MAC_SET_SCALE src1  MAC dequant scale: 从L1[R[src1]×16]加载8×FP16 scale到MAC

=== DMA (0x18-0x1B) ===
011000  DMA_REQ   src1,src2,imm  DMA请求:
                              约定: src1=读端偏移, src2=写端偏移
                              读端地址 = DMA_BASE[imm[11:10]] + R[src1] × 16 (DRAM方向)
                                       或 R[src1] × 16 (L2/L1方向)
                              写端地址 = R[src2] × 16
                              长度 = imm[9:0] × 16 bytes (最大16KB)
                              基地址选择 imm[11:10]: 00=WEIGHT, 01=KV, 10=ACT, 11=L2直接
                              方向 imm[13:12]: 00=DRAM→L1, 01=L1→DRAM, 10=L2→L1, 11=L1→L2
011001  DMA_REQ_2D dst,src1,src2,imm  2D DMA: 行数=imm[6:0], R[src1]=行宽, R[src2]=源步长, R[dst]=目标步长, direction/base_sel继承上一次DMA_REQ (v2.1变更)
                              imm[6:0]=行数(1-128), imm[13:7]=保留(必须为0)
                              注: rowLength/srcStride/dstStride 到达 DmaController 时已被 Sequencer 乘以 16
                              (R[src1] << 4)，单位为字节数（应为16的倍数）。cocotb 测试直接驱动 DmaController
                              端口时必须自行完成 x16 转换。
011010  SWAP_BUFFER -        L1双缓冲切换(翻转active_buf位)
011011  DMA_WAIT   -         等待所有DMA完成

=== 同步 (0x1C-0x1F) ===
011100  WAIT_DONE  imm      等待计算完成: imm[0]=MAC,[1]=VEC,[2]=LUT,[3]=Reduce
011101  WAIT_MSG   imm      等待消息: 匹配类型imm[2:0] (无超时, RISC-V watchdog兜底)
011110  BARRIER    imm      全局/分组barrier: imm=0用全局mask
011111  SEND_MSG   src1,src2,imm  发消息: 目标PLLU=imm[5:0], 类型=imm[8:6],
                              数据L1起始=R[src1]×16, 长度=R[src2]×16 (最大240B, header length 4-bit限R[src2]≤15)

=== 控制流 (0x20-0x24) ===
100000  LOOP_START imm      硬件循环: 计数=imm, 自动选最内层空闲LC(R13/R14/R15)
                              注: imm应为1-16383(正整数), imm=0时循环体执行1次(do-while语义)
100001  LOOP_END   -        LC-1, 若>0跳回LOOP_START后一条指令, 否则出栈. 三级嵌套.
100010  BRANCH_IF  src1,imm 条件跳转: if R[src1]!=0 then PC += sign_extend(imm)
100011  BRANCH     imm      无条件跳转: PC += sign_extend(imm)
                              注: 分支目标自动环绕(wrap @ IRAM_DEPTH=4096)
100100  HALT       -        停止Sequencer

=== 寄存器算术 (0x28-0x2F) ===
101000  ADD_R      dst,src1,src2  R[dst] = R[src1] + R[src2]
101001  SUB_R      dst,src1,src2  R[dst] = R[src1] - R[src2]
101010  MUL_R      dst,src1,src2  R[dst] = (R[src1] * R[src2])[15:0]
101011  SHL_R      dst,src1,imm   R[dst] = R[src1] << imm[3:0]
101100  SHR_R      dst,src1,imm   R[dst] = R[src1] >> imm[3:0] (逻辑右移)
101101  AND_R      dst,src1,src2  R[dst] = R[src1] & R[src2]
101110  OR_R       dst,src1,src2  R[dst] = R[src1] | R[src2]
101111  CMP_R      dst,src1,src2,imm  比较/选择:
                              imm[1:0]=00: R[dst] = (R[src1] < R[src2]) ? 1 : 0
                              imm[1:0]=01: R[dst] = (R[src1] == R[src2]) ? 1 : 0
                              imm[1:0]=10: R[dst] = max(R[src1], R[src2])
                              imm[1:0]=11: R[dst] = min(R[src1], R[src2])

指令总数: 44条 (opcode空间69%)
保留: 0x15-0x17, 0x27, 0x30-0x3F
```

### 3.3 VEC ALU操作码 (imm[3:0])

```
0000 ADD      out[i] = A[i] + B[i]
0001 SUB      out[i] = A[i] - B[i]
0010 MUL      out[i] = A[i] * B[i]
0011 (保留，不实现硬件除法器)
0100 MAX      out[i] = max(A[i], B[i])
0101 MIN      out[i] = min(A[i], B[i])
0110 ABS      out[i] = |A[i]|
0111 NEG      out[i] = -A[i]
1000 SELECT   out[i] = (B[i]!=0) ? A[i] : 0
1001 GATHER   out[i] = A[B[i]]
1010 SCATTER  out[B[i]] = A[i]
1011 CLAMP    out[i] = clamp(A[i], B[0], B[1])
1100 CAST_I4_F16  INT4→FP16
1101 CAST_F16_I4  FP16→INT4
1110 SCALE    out[i] = A[i] × B[0] (标量广播乘)
1111 (保留)
```

### 3.4 Reduce操作码与精度控制

```
imm[2:0] = op_code        操作码
imm[6:3] = length         操作的元素数量 (1-8)
imm[7]   = fp32_accum     累积精度 (0=FP16, 1=FP32累积后截断FP16输出)
imm[8]   = inputFp32      FP32 输入模式 (1=L1 读 2 words / 8×FP32, 0=1 word / 8×FP16)
imm[9]   = outputFp32ToL1 结果写回 (1=FP32 标量写回 L1[srcAddr] 16 字节, 0=写 regfile)
imm[13:10]                保留

操作码:
000 SUM       R[dst] = sum(input[0:N-1])
001 MAX       R[dst] = max(input[0:N-1])
010 MIN       R[dst] = min(input[0:N-1])
011 ARGMAX    R[dst] = argmax index, R[dst+1] = max value
100 ARGMIN    R[dst] = argmin index, R[dst+1] = min value
101 PREFIX_SUM  output[i] = sum(input[0:i]) (写回L1)
                  注: 索引>=length的元素值未定义
110 CUSTOM    使用R[src2]指定的结合函数
111 (保留)

fp32_accum 模式 (imm[7]=1):
  SUM/PREFIX_SUM: FP16输入 → FP32累加器 → 截断FP16输出
  MAX/MIN/ARGMAX/ARGMIN: 忽略此位 (无累积，精度不受影响)
  建议: RMSNorm sum(x²) 和 Softmax sum(exp) 始终使用 FP32 模式

inputFp32 模式 (imm[8]=1):
  从 L1[srcAddr] 和 L1[srcAddr+16] 读取 8×FP32 元素 (2 words, 32 字节)
  全运算走 FP32 路径 (不论 fp32_accum). SUM/PREFIX_SUM 用 FP32 加法树,
  MAX/MIN/ARGMAX/ARGMIN 用独立的 FP32 比较树 (fp32_gt)
  输入为 FP32 时 fp32_accum 位冗余 (始终 FP32 算术)

outputFp32ToL1 模式 (imm[9]=1):
  标量结果 (SUM/MAX/MIN) 以 FP32 格式写回 L1[srcAddr] 第 1 个 word (16 字节)
  lane 0 = FP32 标量值, lane 1-3 = 0. 不写 regfile (skipRegWrite)
  用于 attention score FP32 累加: Q·K → REDUCE SUM 写 L1, 后续 VEC 读 FP32 继续累加
  PREFIX_SUM 不支持 (结果走反馈总线, 非 L1)
  ARGMAX/ARGMIN + outputFp32ToL1 不推荐 (index 语义上非 FP32)
```

---

## 4. 模块接口信号

### 4.1 MAC Array

```
信号名                方向  位宽  说明
───────────────────────────────────────────────────
clk, rst_n            I     1     clk_core
// 控制 (from Sequencer)
mac_start             I     1     启动脉冲
mac_mode              I     2     00=W4A4, 01=W4A8, 10=FP16
mac_accum             I     1     0=清零, 1=续累加
mac_output_mode       I     1     0=RAW INT32, 1=DEQUANT FP16
mac_weight_addr       I     16    L1权重起始地址(×16B)
mac_input_addr        I     16    L1激活起始地址(×16B)
mac_k_count           I     14    K维迭代次数
// Scale (for dequant)
mac_scale_wr          I     1     写scale寄存器
mac_scale_addr        I     16    L1中scale数据地址(×16B)
// L1读请求 (to L1调度器)
l1_rd_req             O     1     读请求
l1_rd_addr            O     16    读地址
l1_rd_data            I     128   读数据
l1_rd_grant           I     1     时隙授权
// 输出
mac_done              O     1     完成脉冲
mac_result_fp16       O     128   8×FP16 dequant输出 (output_mode=1)
mac_result_raw        O     256   8×INT32 原始输出 (output_mode=0)
// 反馈总线
fb_out                O     128   反馈输出(结果的FP16)
fb_in                 I     128   反馈输入

内部结构:
  8×8 PE阵列, 每PE含乘法器+累加器
  权重寄存器双缓冲: Buffer X(当前) + Buffer Y(预加载), 每块结束时切换
  Output dequant: 8×(INT32 × FP16_scale → FP16), 在累加完成后1周期执行
  INT4×INT4模式: 每PE 4个4-bit乘法器, 4×打包
  流水线: 权重加载(2周期, 隐藏在上一块计算中) + 计算流水(8周期) = 8周期/块(持续态)
```

### 4.1b LUT Unit

```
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
  range_min, range_max, inv_range: 3个FP32寄存器(SET_LUT时从数据头部加载)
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

### 4.2 Sequencer

```
信号名                方向  位宽  说明
───────────────────────────────────────────────────
clk, rst_n            I     1
// 指令RAM写 (from RISC-V via MMIO)
iram_wr_en            I     1     指令RAM写使能
iram_wr_addr          I     10    地址(0-1023)
iram_wr_data          I     32    指令数据
// 计算触发 (to MAC/VEC/LUT/Reduce)
mac_trigger           O     struct
vec_trigger           O     struct
lut_trigger           O     struct
reduce_trigger        O     struct
// 计算完成 (from units)
mac_done, vec_done, lut_done, reduce_done  I  1 each
// DMA接口
dma_req               O     struct  DMA请求
dma_done              I     1
// 消息接口
msg_send_req          O     struct
msg_send_busy         I     1
msg_recv_valid        I     1
msg_recv_type         I     3
// 同步
barrier_req           O     1
barrier_done          I     1
swap_buffer           O     1     双缓冲切换脉冲
// 调试
debug_halt            I     1     外部暂停
debug_step            I     1     单步执行
debug_pc              O     10    当前PC
debug_state           O     4     状态机
error_illegal_inst    O     1     非法指令

内部: 1024条×32-bit指令RAM, 2级流水线(Fetch|Decode+Execute)
     16×16-bit寄存器文件, 3个硬件循环计数器
     门数: ~25K gates(含4KB IRAM)
```

### 4.3 L1 SRAM

```
信号名                方向  位宽  说明
───────────────────────────────────────────────────
clk                   I     1     clk_core
// 端口A: 计算端口 (时隙复用, MAC/VEC/Reduce/Sequencer)
l1a_addr              I     16    地址 (bit15被active_buf XOR)
l1a_wdata             I     128   写数据
l1a_rdata             O     128   读数据
l1a_wen               I     1     写使能
l1a_ren               I     1     读使能
// 端口B: DMA专用端口 (scatter DMA 写入, 无时隙限制)
l1b_addr              I     16    地址 (bit15被active_buf XOR, DMA侧)
l1b_wdata             I     128   写数据
l1b_wen               I     1     写使能
l1b_ren               I     1     读使能 (DMA 回读, L1→DRAM/L2方向)
l1b_rdata             O     128   读数据
// 双缓冲
active_buf            I     1     0=计算用A(低32KB)/DMA用B(高32KB), 1=反转
// 调试 (端口A 时隙7)
dbg_addr              I     16
dbg_rdata             O     128
dbg_en                I     1

类型: 双端口SRAM, 8 banks × 8KB/bank
  端口A (计算): 固定时隙调度 (每8周期一轮)
    周期0: MAC读激活
    周期1: MAC读权重(双缓冲预加载行1)
    周期2: MAC读权重(行2)
    周期3: VEC/Reduce 读
    周期4: MAC读激活(下一128-bit)
    周期5: VEC/Reduce 写
    周期6: Sequencer读写
    周期7: 调试回读/空闲
  端口B (DMA): 无时隙限制, scatter DMA 控制器独占
    每cycle可写128-bit, 带宽 8 GB/s per PLLU
    scatter模式: 4个PLLU的端口B同时写入 → 32 GB/s per DMA通道

面积: 双端口64KB SRAM ≈ 单端口 × 1.6 (28nm成熟IP)
  单PLLU L1面积: ~0.15 mm² → ~0.24 mm²
  64 PLLUs: ~9.6 mm² → ~15.4 mm² (+5.8 mm², 芯片总面积+14%)

双缓冲: active_buf XOR地址bit15实现。计算侧和DMA永远访问不同半区。
  端口A和端口B的active_buf相反: A用计算半区, B用DMA半区。

参数表区域: Buffer A 最高512B (0x7E00-0x7FFF) 存32层DMA偏移参数
  每层: weight_offset(2B) + kv_offset(2B) + act_offset(2B) + pad(2B) = 8B
  32层 × 8B = 256B (使用LOAD_L1逐字段读取)
```

### 4.4 DMA Scatter Engine (×4)

4 个独立 DMA 通道，各连接 1 颗 LPDDR5，各服务 16 个 PLLUs。
支持两种模式: scatter (DRAM→多L1) 和传统 (L2↔L1, L1↔DRAM 单点)。

```
每通道信号:
信号名                方向  位宽  时钟域    说明
───────────────────────────────────────────────────
clk_core              I     1     clk_core
clk_dram              I     1     clk_dram
rst_n                 I     1
// 请求 (clk_core, 来自本通道16个PLLUs的仲裁器)
req_valid             I     1     请求有效
req_pllu_id           I     4     请求来源PLLU (0-15, 通道内编号)
req_src_offset        I     16    源偏移(×16B)
req_dst_addr          I     16    目标L1/L2地址(×16B)
req_length            I     10    长度(×16B, 最大16KB)
req_base_sel          I     2     基地址: 00=WEIGHT,01=KV,10=ACT,11=L2
req_direction         I     2     00=DRAM→L1,01=L1→DRAM,10=L2→L1,11=L1→L2
req_ready             O     1
req_done              O     1     完成脉冲
req_done_pllu_id      O     4     完成的PLLU ID
// DRAM端口 (clk_dram, 连对应LPDDR5 chip的native port)
dram_cmd_valid        O     1
dram_cmd_ready        I     1
dram_cmd_we           O     1
dram_cmd_addr         O     32    DRAM物理地址
dram_wdata_valid      O     1
dram_wdata_ready      I     1
dram_wdata            O     512   4×128-bit (LPDDR5 BL16 对齐)
dram_rdata_valid      I     1
dram_rdata            I     512   4×128-bit
// L1 DMA端口 (clk_core, scatter crossbar → 16个PLLU的L1端口B)
l1_wr_valid[0:15]     O     1     各PLLU L1端口B写使能
l1_wr_addr[0:15]      O     16    各PLLU L1端口B写地址
l1_wr_data[0:15]      O     128   各PLLU L1端口B写数据
l1_rd_valid[0:15]     O     1     各PLLU L1端口B读使能 (L1→DRAM方向)
l1_rd_addr[0:15]      O     16
l1_rd_data[0:15]      I     128
// L2端口 (clk_core, 共享)
l2_addr               O     20
l2_wdata              O     128
l2_rdata              I     128
l2_wen, l2_ren        O     1 each

内部:
  32条目描述符队列
  3个32-bit基地址寄存器(DMA_BASE_WEIGHT/KV/ACT, RISC-V MMIO配置)
  DRAM地址计算: DMA_BASE[base_sel] + src_offset × 16

  Scatter模式 (DRAM→L1):
    1. DRAM burst读取512-bit (4×128-bit)
    2. 按编译器排布的PLLU交错顺序, 分发到4个PLLU的L1端口B
    3. 每cycle写入4个PLLU (512-bit → 4×128-bit L1), 4 cycles轮转完16 PLLUs
    4. 有效带宽: 512-bit/cycle × 500MHz = 32 GB/s per通道 (>21.75 GB/s LPDDR5, 有余量)

  传统模式 (L2↔L1, L1→DRAM):
    单个PLLU请求, 通过对应L1端口B读写
    与scatter模式共享描述符队列, 按请求顺序调度

  CDC边界: req端口(clk_core) ↔ dram端口(clk_dram) 通过async_fifo

通道分配 (编译器/固件配置):
  通道0: PLLU 0-15  ↔ LPDDR5 chip 0
  通道1: PLLU 16-31 ↔ LPDDR5 chip 1
  通道2: PLLU 32-47 ↔ LPDDR5 chip 2
  通道3: PLLU 48-63 ↔ LPDDR5 chip 3

编译器权重排布:
  权重按PLLU分片交错存放到对应LPDDR5:
    chip0: [PLLU0_shard | PLLU1_shard | ... | PLLU15_shard] per projection
    chip1: [PLLU16_shard | ... | PLLU31_shard]
    ...
  每4个相邻分片(128-bit each)打包为512-bit, 对齐DRAM burst
```

### 4.5 消息接口 (每PLLU)

```
// 4个邻居端口 (连Mesh)
port_tx[0:3]_valid    O     1     发送有效
port_tx[0:3]_data     O     144   16-bit header + 128-bit payload
port_tx[0:3]_ready    I     1     邻居可接收
port_rx[0:3]_valid    I     1     接收有效
port_rx[0:3]_data     I     144
port_rx[0:3]_ready    O     1
// Sequencer接口
seq_send_req          I     struct
seq_send_busy         O     1
seq_recv_valid        O     1
seq_recv_type         O     3
seq_recv_data         O     128

消息头(16-bit): type[2:0] + src_pllu_id[5:0] + length[3:0] + reserved[3:0]
最大payload: 16 × 128-bit = 256B
路由表: 8条目 × {match_type[2:0], match_src[5:0], output_port[2:0], enable[0]}
发送buffer: 4 slot/端口
接收buffer: 4 slot (所有端口共享)

设计约束: 消息接口仅用于控制信号(<256B)。
大数据传输(hidden state等)通过L2共享。MoE dispatch/combine通过L2。
```

### 4.6 L2共享SRAM

```
容量: 8MB
Bank: 32 × 256KB/bank
端口: 3个访问源(bank级仲裁, 优先级: DMA > PLLU > RISC-V)
  Port 1: DMA读写 (clk_core)
  Port 2: PLLU读写 (通过Mesh-L2桥, clk_core)
  Port 3: RISC-V AXI读写 (clk_core, 低优先级)
延迟: 无冲突5-10周期, 同bank冲突+1周期/等待者

空间划分 (编译器/固件管理):
  0x000000 - 0x6FFFFF  专家缓存区 (7MB, 3个热点专家×2.36MB)
  0x700000 - 0x77FFFF  RoPE cos/sin表 (512KB, 模型加载时从DRAM DMA)
  0x780000 - 0x7EFFFF  临时激活区 (448KB, FFN all-gather/LayerNorm归约)
  0x7F0000 - 0x7FFFFF  Logits缓冲区 (64KB, RISC-V采样用)
  Dense模型: 专家缓存区可全部作临时区(7MB+448KB)
```

### 4.7 Debug Unit (每PLLU)

```
// 单步/断点
debug_ctrl: halt(1-bit), step(1-bit), run(1-bit)
breakpoint_addr: 8-bit (指令地址, 命中时挂起)
// 回读
pc, status, reg[0:15]: 通过MMIO读取
l1_dbg_read: 暂停后可读L1任意地址 (时隙7)
// 性能计数器 (5×32-bit)
ctr_cycles, ctr_mac, ctr_stall_dma, ctr_stall_msg, ctr_stall_barrier
// 活跃检测
alive_counter: 32-bit, 每活跃周期(非stall)+1. RISC-V每10ms采样. (v2.1: 语义从"指令数"改为"活跃周期数")
// 错误检测 → 中断 + error_status寄存器
error_status[7:0]: [0]=dma_bounds, [1]=illegal_inst, [2]=route_fail,
                   [3]=barrier_timeout(>100K周期), [4]=l2_ecc_double

硬件代价: ~600 gates/PLLU (总~38K gates, 0.3%面积)
```

---

## 5. RISC-V MMIO寄存器映射

```
=== 全局控制 (0x8000_0000) ===
+0x000 CHIP_ID          R    32  芯片ID和版本
+0x004 CHIP_STATUS      R    32  [0]=running,[1]=error
+0x008 PLLU_ENABLE      RW   64  每bit使能1个PLLU时钟
+0x010 PLLU_START       W    64  写1启动Sequencer
+0x018 PLLU_STOP        W    64  写1停止Sequencer
+0x020 ERROR_MAP        R    64  哪些PLLU有错误
+0x028 BARRIER_MASK     RW   64  Barrier参与掩码
+0x030 TEMPERATURE      R    16  °C×16
+0x034 WDT_RELOAD       W    32  喂狗
+0x038 TEMP_THRESHOLD   RW   16  温度告警阈值(°C×16, 超过则触发中断3)

=== PLLU调试 (0x8000_1000 + n×0x100, n=0..63) ===
+0x00 PLLUn_DEBUG_CTRL  RW    8  [0]=halt,[1]=step,[2]=run
+0x04 PLLUn_BREAKPOINT  RW    8  断点指令地址
+0x08 PLLUn_PC          R     8  当前PC
+0x0C PLLUn_STATUS      R     8  [0]=run,[1]=halt,[2]=err,[3]=wait_msg,[4]=wait_dma,[5]=barrier
+0x10 PLLUn_REG[0..15]  R    16each  寄存器文件(+0x10到+0x2E)
+0x30 PLLUn_ERROR_STATUS R/W1C 8  错误位(写1清除)
+0x40 PLLUn_CTR_CYCLES  R    32  总周期
+0x44 PLLUn_CTR_MAC     R    32  MAC活跃周期
+0x48 PLLUn_CTR_STALL_DMA R  32  等DMA周期
+0x4C PLLUn_CTR_STALL_MSG R  32  等消息周期
+0x50 PLLUn_CTR_STALL_BAR R  32  等Barrier周期
+0x54 PLLUn_ALIVE_CTR   R    32  活跃计数
+0x80 PLLUn_IRAM_ADDR   RW   16  指令RAM写地址(低10位有效)
+0x84 PLLUn_IRAM_DATA   W    32  指令RAM写数据(写触发)
+0x90 PLLUn_ROUTE[0..7] RW   16each  消息路由表(+0x90到+0x9E)

=== DMA控制 (0x8000_5000) ===
+0x000 DMA_STATUS       R    32  [15:0]=pending,[16]=busy
+0x004 DMA_ERROR        R/W1C 32
+0x010 DMA_REQ_SRC      W    32  源地址 (由ISA DMA_REQ指令触发，RISC-V不通过MMIO暴露)
+0x014 DMA_REQ_DST      W    32  目标地址 (由ISA DMA_REQ指令触发，RISC-V不通过MMIO暴露)
+0x018 DMA_REQ_LEN      W    16  长度(bytes) (由ISA DMA_REQ指令触发，RISC-V不通过MMIO暴露)
+0x01C DMA_REQ_CTRL     W     8  [1:0]=方向,[2]=触发 (由ISA DMA_REQ指令触发，RISC-V不通过MMIO暴露)
+0x020 DMA_BASE_WEIGHT  RW   32  权重区DRAM基地址
+0x024 DMA_BASE_KV      RW   32  KV Cache区DRAM基地址
+0x028 DMA_BASE_ACT     RW   32  激活值区DRAM基地址

=== GbE MAC (0x8000_6000) ===
(LiteEth标准寄存器, 参见LiteEth文档)

=== SPI Flash (0x8000_8000) ===
(标准SPI Flash控制器寄存器)

=== UART (0x8000_9000) ===
+0x000 UART_TX_DATA     W     8
+0x004 UART_RX_DATA     R     8
+0x008 UART_STATUS      R     8  [0]=tx_ready,[1]=rx_valid
+0x00C UART_BAUD_DIV    RW   16

=== GPIO (0x8000_A000) ===
+0x000 GPIO_OUT         RW    8  [0]=LED_PWR,[1]=LED_RUN,[2]=LED_ERR
+0x004 GPIO_IN          R     8  [0]=card_detect,[1]=reset_btn
+0x008 GPIO_DIR         RW    8

=== 中断控制器 (0x8000_B000) ===
+0x000 INT_PENDING      R     8
+0x004 INT_ENABLE       RW    8
+0x008 INT_CLEAR        W     8
中断源: 0=DMA完成, 1=GbE接收, 2=GbE发送, 3=温度告警,
       4=Watchdog超时, 5=定时器(1ms tick), 6=PLLU异常, 7=UART接收
```

### 中断源映射表 (InterruptCtrl)

| Bit | 源 | 触发条件 | 清除方式 |
|-----|-----|---------|---------|
| 0 | DMA完成 | DMA传输完成脉冲 | W1C |
| 1 | GbE_rx | 接收帧就绪 | W1C |
| 2 | GbE_tx | 发送完成 | W1C |
| 3 | 温度告警 | 温度超阈值 | W1C |
| 4 | Watchdog超时 | 看门狗计数器归零 | W1C |
| 5 | Timer | 定时器比较匹配 | W1C |
| 6 | PLLU异常 | 任一PLLU error_status非零 | W1C |
| 7 | UART RX | UART接收FIFO非空 | W1C |

```

=== 定时器 (0x8000_C000) ===
+0x000 TIMER_COUNT      R    32  自由运行@clk_io(125MHz)
+0x004 TIMER_CMP        RW   32  比较值→中断6
+0x008 TIMER_CTRL       RW    8  [0]=使能,[1]=自动重装,[2]=matched(W1C,写1清除中断标志)
```

---

## 6. 存储地址映射

```
RISC-V地址空间 (32-bit):
  0x0000_0000 - 0x0001_7FFF  RISC-V SRAM (96KB)
    0x0000_0000 - 0x0000_7FFF  固件代码 (32KB)
    0x0000_8000 - 0x0000_FFFF  lwIP堆 (32KB)
    0x0001_0000 - 0x0001_7FFF  堆栈+变量 (32KB)
  0x2000_0000 - 0x207F_FFFF  L2 SRAM (8MB, AXI Slave)
  0x4000_0000 - 0x7FFF_FFFF  DRAM (通过AXI→LiteDRAM, 低优先级)
  0x8000_0000 - 0x8FFF_FFFF  外设MMIO

DMA地址空间:
  DRAM: DMA_BASE_xxx + offset×16 (32-bit基地址+16-bit偏移, 覆盖4GB)
  L1: PLLU_ID(6-bit) + L1内地址(16-bit)
  L2: 23-bit地址 (8MB)

DRAM分区 (固件管理):
  0x0000_0000 ~ 模型权重末尾    权重区
  权重末尾 ~ DRAM末尾-256KB     KV Cache区
  DRAM末尾256KB                 RISC-V DRAM缓冲(固件从SPI Flash加载后跳转此处)
```

---

## 7. 时钟域和CDC

```
时钟域:
  clk_core  500MHz  PLL_core    PLLUs/Mesh/L2/DMA(core侧)/RISC-V/AXI/Barrier/调试
  clk_dram  PHY驱动 DRAM PHY    DRAM控制器DFI侧/DMA(dram侧)
  clk_io    125MHz  PLL_io      GbE MAC/UART/GPIO/定时器

CDC边界(~50条路径, 可人工审查):
  CDC-1: clk_core ↔ clk_dram (DMA控制器内)
    数据流: async_fifo (16×128-bit数据 + 4×48-bit命令)
  CDC-2: clk_core ↔ clk_io (AXI桥内)
    控制: handshake_sync (AXI请求/响应)
    中断: sync_2ff (GbE/UART/定时器中断 → clk_core)

CDC标准模块库(全项目复用):
  async_fifo   — 参数化深度异步FIFO, Gray码指针
  sync_2ff     — 2级同步器, 仅单bit/Gray码
  handshake_sync — 4相握手, 低速控制信号
  pulse_sync   — toggle同步脉冲传递

设计规则(RTL第一天起执行):
  所有CDC只通过以上4种模块穿越, 禁止直接连线
```

---

## 8. 关键时序

```
内部 (clk_core 500MHz = 2ns):
  MAC: 8周期/块(持续态, 权重加载被双缓冲隐藏)
  VEC ALU: 2周期(运算+输出, v2.1变更)
  LUT: 3周期(减法+乘法+插值, v2.1变更)
  Reduce: 1-2周期
  反馈总线: 1周期(mux)
  Sequencer: 2级流水线(Fetch|Decode+Execute)
  L1 SRAM: 1周期读延迟
  Mesh消息: 1周期/hop
  Barrier: 6周期(树形归约)
  L2: 5-10周期(含bank仲裁)

外部:
  LPDDR5 DFI: PHY IP定义
  GbE RGMII: 125MHz DDR
  UART: 波特率可编程
```

```
FP16除法实现:
  不设硬件除法器。编译器将所有除法分解为:
    LUT_EXEC(reciprocal_table, divisor) → VEC_OP(MUL, dividend, reciprocal)
  即 a/b = a × (1/b), 其中 1/b 通过 LUT 查表得到。
  Reciprocal LUT: range [0.001, 1000], 对数间距256条目, 精度匹配FP16。
  延迟: 3周期(LUT) + 2周期(MUL) = 5周期, vs 假设的硬件除法器1周期。(v2.1: LUT 2→3周期, VEC MUL 1→2周期)
  面积节省: 每PLLU省~5K gates(无除法器)。
```

---

## 9. 电源状态

```
状态         活跃PLLU  DRAM          功耗    触发
──────────────────────────────────────────────────
FULL_SPEED   64        4ch活跃       ~5.8W   Prefill
STANDARD     16        4ch活跃       ~3.5W   Decode batch=1
LOW_POWER    16        1ch+3ch自刷新 ~2W     轻量模型
DEEP_IDLE    0(门控)   全自刷新      ~0.3W   无推理请求

控制: RISC-V写PLLU_ENABLE寄存器. DRAM自刷新由LiteDRAM配置.
温度保护: >85°C降低活跃PLLU数, >100°C关闭所有PLLU.
```

---

## 10. 启动序列

```
0ms     USB-C供电 → PMIC上电时序(3.3V→1.8V→1.1V→0.9V)
5ms     POR释放 → PLL锁定 → 时钟稳定
10ms    SPI Flash bootloader执行 (不可覆写区域)
20ms    DRAM初始化+训练
200ms   固件从SPI Flash加载到DRAM → 跳转
260ms   lwIP初始化 → DHCP (超时5秒→fallback link-local 169.254.x.x)
5.5s    GbE就绪 → LED绿 → 等待Host

Host连接后:
+0ms    Discovery(UDP广播) → Tile回复
+50ms   模型加载(GbE→DRAM, 4GB@100MB/s≈40s)
+40s    模型就绪 → 等待推理
```

---

## 11. 推理数据流

### 11.1 Decode (每token)

```
1. Host→Tile: TCP发送token_id (4B)
2. RISC-V:
   更新DMA_BASE(WEIGHT/KV/ACT) →
   写R2=current_position到64个PLLU(64次MMIO写, ~0.3μs) →
   交错启动PLLUs
3. PLLUs自主执行32层(参数表在L1, 不需RISC-V层间介入):
   每层:
     a. 从DRAM DMA权重→L1(双缓冲)
     b. QKV投影(MAC W4A4+dequant) → Q/K/V向量
     b2. RoPE: 微程序用R2(position)算L2偏移, DMA cos/sin值(128B each)从L2→L1, VEC MUL执行旋转
     c. KV写入DRAM(仅pllu_id%4==0的PLLU, DMA L1→DRAM)
     d. Attention: Q@KV(流式读KV Cache) + online softmax + V加权
     e. Output投影(MAC)
     f. LayerNorm(本地Reduce → L2汇聚 → Barrier → 读回)
     g. FFN: gate/up(MAC) → SiLU(LUT) → 元素乘(VEC) → L2 all-gather → down(MAC)
     h. 残差(VEC ADD)
4. PLLU HALT → RISC-V中断
5. DMA logits DRAM→L2(64KB) → RISC-V从L2做top-k → 采样
6. Tile→Host: TCP返回token_id (4B)
```

### 11.2 Prefill

同一微程序, seq_len参数控制循环次数。RISC-V配置seq_len后启动PLLUs。

### 11.3 多Tile PP

```
Tile0完成 → RISC-V中断 → 从DRAM/L2取激活值(8KB)
→ 封装UDP包(6包×1472B) → GbE发送到Tile1 IP
→ Tile1 GbE接收 → RISC-V写入DRAM → 启动PLLUs
单hop延迟: ~140μs (占decode 46ms的0.3%)
```

### 11.4 MoE (单Tile)

```
Router: 1个PLLU做dense(hidden)→expert_scores → top-2选择
Dispatch: Router写hidden_state到L2 → 专家PLLU从L2读
Expert: 各PLLU执行FFN
Combine: 专家PLLU写输出到L2 → 1个PLLU从L2读+加权求和
消息接口仅传控制信号("专家N已完成"), 不传大数据。
```

---

## 12. Host-Tile通信协议

```
TCP:7777 Host↔Tile控制+推理
UDP:7778 Tile间PP

Header(8B): magic(2B "PL") + version(1B) + type(1B) + payload_len(4B LE)

Host→Tile:
  0x01 DISCOVER         {}
  0x02 LOAD_MODEL       {path_len(2B), path(N)}
  0x03 INFERENCE_START  {seq_len(2B), token_ids(N×4B), max_gen(2B),
                         temperature(2B FP16), top_k(1B), top_p(2B FP16)}
  0x04 INFERENCE_STOP   {}
  0x05 STATUS_QUERY     {}

Tile→Host:
  0x81 DISCOVER_RESP    {tile_id(4B), num_pllu(1B), dram_mb(2B),
                         model_loaded(1B), model_name_len(1B), model_name(N)}
  0x82 MODEL_LOADED     {status(1B)}
  0x83 TOKEN_GENERATED  {token_id(4B)}
  0x84 INFERENCE_DONE   {total_tokens(2B), total_ms(4B)}
  0x85 STATUS_RESP      {temp(2B), power_mw(2B), pllu_active(1B),
                         error_map(8B), uptime_sec(4B)}
  0x86 ERROR            {code(2B), msg_len(1B), msg(N)}

Tile→Tile(UDP):
  0xC1 PP_FORWARD       {layer_id(1B), activation(hidden_dim×2B)}
```

---

## 13. CDC标准模块

```
async_fifo #(WIDTH, DEPTH)   — 双端口RAM+Gray码指针+2级同步器
sync_2ff #(WIDTH)            — 两个串联DFF, mark async_reg
handshake_sync #(WIDTH)      — 4相握手(req/ack各经sync_2ff), ~8慢周期/传输
pulse_sync                   — toggle同步+边沿检测, 跨域脉冲
```

---

## 14. 参数化配置

```
参数名            满血版(ASIC)   FPGA验证版
────────────────────────────────────────────
NUM_PLLU          64            8
MESH_ROWS         8             2
MESH_COLS         8             4
L1_SIZE_KB        64            32
L2_SIZE_KB        8192          256
L2_BANKS          32            8
IRAM_DEPTH        4096          512
NUM_REG           16            16
MAC_SIZE          8             8
DMA_QUEUE_DEPTH   32            8
HAS_BARRIER       1             1
HAS_DEBUG         1             1
HAS_PERF_CTR      1             0
DRAM_TYPE         "LPDDR5"      "DDR4"
GBE_ENABLE        1             1
```

---

## 15. 微程序空间验证

```
单层Transformer指令估算:
  QKV投影(×3, 含DMA循环):    45条
  KV Cache写入+GQA判断:       6条
  Attention score(含KV流式):  20条
  Online softmax:              20条
  V加权+Output投影:           30条
  LayerNorm(×2, L2汇聚):     60条
  FFN(gate+up+down+SiLU+mul): 50条
  残差+层参数加载:             5条
  ─────────────────────────
  总计: ~236条/4096 (余量3860条, 94%)

注: IRAM从1024扩至4096后, CALL/RET子程序机制可压缩代码密度,
    将重复模式(RMSNorm/softmax)提取为子程序。

32层执行: 外层LOOP_START 31 ... LOOP_END (不展开, 复用同一段代码)
PLLU ID: 第0条指令LOAD_IMM R1, <pllu_id> (RISC-V加载时填入)
```

---

## 16. 芯片面积 (28nm)

```
64×PLLU逻辑 (含MAC dequant+权重双缓冲+调试):  ~16.2 mm²
L1 SRAM (64×64KB, 双端口):                      ~10.2 mm²  [v3.0: ×1.6]
L2 SRAM (8MB, 32-bank):                         ~5.8 mm²
LPDDR5 PHY (4ch):                                ~6.0 mm²
GbE MAC + UART + GPIO + 其他:                     ~1.3 mm²
RISC-V + 96KB SRAM + 中断/WDT:                   ~0.8 mm²
DMA scatter engine ×4 + AXI + Barrier + PLL:      ~2.0 mm²  [v3.0: DMA +1.2]
I/O ring:                                         ~4.0 mm²
─────────────────────────────────────────
总计:                                             ~46.3 mm²  [v3.0: +5.0 from v2.1]
```

---

## 17. 封装和板卡

```
封装: FCBGA-400, 20×20, 0.8mm pitch, ~16mm×16mm

引脚分配:
  LPDDR5 PHY 8ch:  ~192 pins
  GbE RGMII:       ~16 pins
  SPI Flash:       ~6 pins
  UART:            ~2 pins
  GPIO:            ~10 pins
  PLL/时钟:        ~6 pins
  电源+地:         ~120 pins (30%)
  保留:            ~40 pins
  合计:            ~400 pins

板卡接口:
  RJ45 GbE ×1 (含PHY芯片RTL8211, $1.5)
  USB-C ×1 (仅供电5V/2A)
  SPI Flash 16MB ×1 (焊贴, bootloader写保护)
  UART排针 ×1 (3.3V TTL)
  LED ×3 (电源/运行/错误)
  复位按钮 ×1
  25MHz晶振 ×1 (GbE PHY)
  PMIC (DC-DC/LDO: 5V→3.3V/1.8V/1.1V/0.9V)

模组尺寸: 60mm × 40mm, 8层PCB
```

---

## 18. ONNX算子覆盖 (LLM推理)

PLLU支持的ONNX算子映射(opset 23+):

```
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

多模态(Vision):
  Patch Embedding的Conv2D(kernel=stride=16) → 等价MatMul, MAC直接执行
  ViT Transformer层 → 复用标准Transformer微程序模板
  Host端做图片预处理, Tile端只看到更长的token序列, 零硬件改动
```

---

## 19. 多芯片板卡 (PLLU-T1 ×4)

PLLU-T1芯片不需要任何改动。多芯片板卡是纯PCB集成。

```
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

*文档结束。本文档是Python仿真器和SpinalHDL RTL的唯一规范来源。*
