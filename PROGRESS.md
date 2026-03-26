# pllu-chip 项目进度

## 当前状态

**Qwen 0.5B E2E 首 token 预测正确！输入 "Hello" → 输出 ","，与 HF 参考完全一致。**

- 修复: `final RMSNorm` 缺失 → 编译侧导出 `final_norm.npy`，推理侧 LM Head 前应用 RMSNorm
- 修复: `_export_weights_fp16` 字符串排序 → 数字排序
- 修复: `SiLU` LUT 改为 `sigmoid(x)` + `VEC_MUL(x)` 避免范围截断
- Prefill: 74964 cycles (767.85s sim), Decode: 74340 cycles
- 单层程序 `3025` 条指令

## 下一步

**P1: 多 token 生成测试** — 验证 KV cache 正确性和持续生成能力

**P1: 收敛 global RMSNorm 的实现成本与后续性能债**

- 当前实现是功能优先版：`L2_STORE_V + Barrier + 64×L2_LOAD_V` 做全局归约

## 待解决问题

- P2 V4 barrier reachability warning 仍存在（单层程序第 `472` 条附近）
- P2 IRAM 超出 asic 256 条上限（当前 3025 条，sim 模式可用）

## 已完成

- **权重导出层顺序修复**: `_export_weights_fp16` 的 `sorted(state.keys())` 字符串排序导致层 10 排在层 2 前面；改为按 `(layer_num, param_name)` 数字排序
- **SiLU 激活修复**: `SiLU(x) = x * sigmoid(x)` 改为 sigmoid LUT + VEC_MUL，避免 SiLU LUT 固定范围 [-12,12] 截断
- **动态 pre-square prescale**: RMSNorm `x*x` 根据运行时 `global max(abs(x))` 动态选择缩放因子，避免深层 FP16 overflow
- **global RMSNorm 修复**: `RmsNormOp` 现先做局部 `sum(x²)`，再经 `L2_STORE_V + Barrier + L2_LOAD_V` 汇聚全局标量；同时 `rsqrt` LUT 预缩放按 `num_pllus` 折算，避免全局 sum 把 LUT 输入顶到饱和区
- **per-PLLU output base 参数化修复**: `OUTPUT_BASE_UNITS` 写入 layer params；`TileLoop(dim="m")` 改为从参数表重装 `R15`；`down_proj` 的 L2 store/readback 不再误用被 loop counter 污染后的 `R13`
- **E2E 9 bug 修复**: compile_hf→新lowering, halt/nop, R3×3, R13/R14冲突, num_pllus=64, IRAM溢出, DMA direction, L2_STORE_V, readback L2_LOAD_V/DMA+SWAP 混合
- **运行时权重路径修复**: per-PLLU DRAM 权重按参数表投影顺序打包；attention 逐层执行时同步更新 `DMA_BASE_WEIGHT`
- **compile 侧首个 GEMM 修复**: 跳过退化 `batch_matmul [*,M,1]×[*,1,1]`，首个 `DMA_REQ/MAC_START` 不再是 `16B / imm=0`
- **RMSNorm gamma 路径修复**: matcher 吞掉 `truncf+gamma mul`；gamma 改为 packed layer 前缀；参数表 offset 与 DMA 长度改为 per-PLLU local slice
- **Q/K/V bias add 路径修复**: 高层新增 `BiasAddOp`；packed layer 前缀加入 q/k/v bias slice；参数表新增 bias offset；lowering 改为 bias DMA + chunked tail mask
- **真实 Qwen compile 路径对齐**: 单层 wrapper 透传 HF `config`，bias lowering 不再退化为 `bias_add *, 1`；同时通过寄存器复用把单层重新压回 254 条 IRAM 内
- **LUT 地址路径修复**: `SET_LUT` 现在显式使用 `l1.lut_addr`；不再误从输出缓冲读取假表头
- **FP16 GEMM 指令预算回收**: 跳过 FP16 模式下无效的 `MAC_SET_SCALE`，Qwen 单层重新压到 241 条
- **sim IRAM 功能模式**: 新增 `verify_target=sim` + `Sequencer` 动态扩容，Qwen `375` 条单层程序可直接装载执行
- **RMSNorm local 语义修复**: `14` 维 tail、`local mean + eps`、`rsqrt` 预缩放/回缩放、以及 `gamma` DMA half 可见性均已修通
- **bias/gamma 参数 DMA 可见性修复**: 参数仍 DMA 到低 half scratch，但 VEC 改为读取对应高 half logical slot，避免读到旧 scratch
- **full-input refresh 框架**: `input_refresh_insertion_pass + Tile barrier-release gather` 已让 `q_proj` 不再读取 raw embedding broadcast
- **RMSNorm LUT 低端分辨率修复**: 改为 `sum(x^2)` 等价预缩放后，`pllu32/63` 这类 shard 不再出现 `rsqrt` 数千倍放大
- **peephole stale `load_imm` 修复**: 同一寄存器改装新常量时会失效旧 `imm→reg` 映射，`q/k` bias 不再被错误替换成 `move`
- **attention tail matcher 扩展**: `softmax -> truncf -> bmm2` 现在可识别为 attention composite，不再直接回退成 generic `gemm-softmax-gemm`
- **dynamic attention 基础链路修复**: 小 `n` per-PLLU tiling 不再塌成 0；symbolic gemm 不再被 `dma_insertion` 二次包 DMA；普通 `InputLoadOp` / KV load-store / KV dynamic gemm 改为使用局部 scratch，不再踩共享寄存器约定；`attention output -> o_proj` 链路已从全零恢复到非零
- **L2 输入加载语义修正**: 普通 `InputLoadOp` 改为 `L2_DIRECT` 绝对偏移，不再偷用 `base_sel=0`
- **attention broad matcher + `Q` 临时物化**: `linalg_to_pllu_high` 现匹配 `q/k/v + raw RoPE DAG + tail` 整段；保持 `q/k/v` Gemm 顺序不变，通过 `DMA_BASE_ACT` 临时区显式保存/回读 `Q`，真实 Qwen 单层 compile gate 已转绿
- **dynamic gemm activation 源显式化**: `GemmOp/TiledGemmOp` 新增 `activation_source`；不再靠隐式寄存器约定猜测 dynamic gemm 应读 `R9` 还是 `R5`
- **ACT 临时区 DMA 语义打通**: `InputLoadOp` 新增 `base_sel`，普通 `dma_store_result(base_sel=2/3)` 支持 `L1->L2`，运行时初始化 `DMA_BASE_ACT`
- **attention head remap + per-PLLU KV offset 已落地**: broad attention 现通过特殊 barrier marker 将 `Q/K/V` full vector 重排到 per-PLLU head buffer；`layer_params` 同步写入各 PLLU 对应的 KV head offset
- **寄存器污染两处实修**: `m` loop 外的 `DmaLoadWeightOp` 现在显式清零 `R11`；`BiasAddOp` 现在显式重装 `R4` scratch 基址
- **head-local `score@V` 完整输出已修通**: `tile_analysis/tile_expansion/op_lowering` 现显式标记 attention value 路径；dynamic value 改为沿 token-major `V cache` 做逐 token `DMA 16B + VEC SCALE/ADD`，不再复用 generic symbolic gemm 的 tiny shard 语义
- **softmax 标量广播链已修正**: `reduce(max/sum)` 的标量现在先 materialize 到 L1 scratch，再做 `x-max` / `reciprocal(sum)` / `scale`；不再把寄存器标量误当作 `LUT_EXEC` 的 L1 输入地址
- **attention concat 已回正**: `/tmp/qwen_stage14_compiled` + `position=0` probe 下，14 个 active heads 全部达到完整 `64` 维输出，concat cosine 已升到 `≈0.9834`
- Chunk 1-4, 架构重构, Task 1-2, 精度验证 — 详见 git log
