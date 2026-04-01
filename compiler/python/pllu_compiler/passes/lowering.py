"""PlluHigh → PlluLow lowering pass

策略：工作在 IR 文本层面（不依赖 C++ MLIR pass infrastructure）。
Phase 1 务实选择——后续 Phase 3 将用 C++ MLIR pass 替换。

流程：
  1. 用正则从 PlluHigh IR 文本中逐行提取 op 名和参数
  2. 按映射规则翻译为 PlluLow 指令序列
  3. 重建 func.func 包装，生成合法 PlluLow IR 文本
  4. 可选：用 pllu_mlir_ext 验证输出合法性

参考: hardware_spec.md §4.5 (PlluHigh op 语义), §5.7b (PlluLow 指令编码)
"""

import re
import sys
import os
import warnings
from typing import Optional

# ============================================================
# 常量：elementwise op → VEC_OP op_code
# 来源: hardware_spec.md, VEC ALU 16种操作编码
# ============================================================

# VEC_OP op_code 对应关系（imm[3:0]）
_ELEMENTWISE_OP_CODE = {
    "add": 0,    # 向量加法
    "sub": 1,    # 向量减法
    "mul": 2,    # 向量乘法
    "max": 3,    # 逐元素最大值
    "min": 4,    # 逐元素最小值
    "abs": 5,    # 绝对值
    "neg": 6,    # 取反
    "select": 7, # 条件选择
    "gather": 8, # 向量聚集
    "scatter": 9,# 向量分散
    "clamp": 10, # 截断
    "scale": 11, # 标量缩放
    "cast_i4_f16": 13,  # INT4 → FP16 反量化
    "cast_f16_i4": 14,  # FP16 → INT4 量化
}

# reduce_op imm 编码: imm[2:0]=op_code, imm[6:3]=length
_REDUCE_OP_CODE = {
    "sum": 0,
    "max": 1,
    "argmax": 2,
    "prefix_scan": 3,
}

# LUT 槽位地址（L1 固定布局：每种激活函数预分配）
# 格式: func_name → L1 基址寄存器默认值（编译器约定，0x200=512）
_LUT_SLOT = {
    "gelu": 9,
    "silu": 9,
    "sigmoid": 9,
    "tanh": 9,
    "exp": 9,     # softmax 用到
    "reciprocal": 9,  # softmax 归一化用到
}

# gemm precision 参数 → mac_config imm 映射
_GEMM_PRECISION = {
    0: 0,   # W4A4
    1: 1,   # W4A8
    2: 2,   # FP16
}


# ============================================================
# 内部工具函数
# ============================================================

def _encode_reduce_imm(op_name: str, length: int) -> int:
    """将 reduce op 名称和长度编码为 imm 字段
    imm[2:0] = op_code, imm[6:3] = length（长度编码为实际值）
    """
    op_code = _REDUCE_OP_CODE.get(op_name, 0)
    # length 编码为 imm[6:3]，直接存实际长度（硬件负责解码）
    return op_code | (length << 3)


def _parse_high_op_line(line: str) -> Optional[tuple]:
    """解析一行 PlluHigh op，返回 (op_name, args_str) 或 None

    仅匹配 pllu_high. 开头的指令行，忽略注释、缩进、空行等。
    返回示例：
      ("pllu_high.barrier", "0")
      ("pllu_high.elementwise", '"add"')
      ("pllu_high.gemm", "64, 128, 1, 2")
      ("pllu_high.softmax", "")
    """
    # 去除行内注释（// ...）和首尾空白
    line = re.sub(r'//.*$', '', line).strip()
    if not line:
        return None

    # 匹配 pllu_high.<op_name> [可选参数]
    m = re.match(r'^(pllu_high\.\w+)\s*(.*?)\s*$', line)
    if not m:
        return None

    op_name = m.group(1)
    args_str = m.group(2).strip()
    return (op_name, args_str)


def _extract_func_info(high_ir: str) -> tuple:
    """从 PlluHigh IR 文本中提取 func 名称和 body 行

    返回 (func_name, body_lines)
    若找不到 func，返回 ("pllu_main", [])

    使用括号平衡算法找到 func.func @name() { ... } 的精确范围，
    避免 module { } 外层包装干扰 brace 查找。
    同时处理单行 IR 格式（多个 op 写在一行）。
    """
    # 匹配 func.func @name() { 的位置
    func_m = re.search(r'func\.func\s+@(\w+)\s*\(\s*\)\s*\{', high_ir)
    func_name = func_m.group(1) if func_m else "pllu_main"

    if not func_m:
        return func_name, []

    # 从 func { 之后的位置开始，用括号平衡找到对应的 }
    body_start = func_m.end()  # 紧跟在 { 后面的位置
    depth = 1
    pos = body_start
    while pos < len(high_ir) and depth > 0:
        if high_ir[pos] == '{':
            depth += 1
        elif high_ir[pos] == '}':
            depth -= 1
        pos += 1
    func_body = high_ir[body_start:pos - 1]  # 去掉最后的 }

    # 将 body 按 op 边界拆分：
    # 先按换行拆，再按空格分割单行中的多个 op（单行格式）
    # 策略：收集所有匹配 pllu_high.xxx 开头的 token 序列
    body_lines = []
    for raw_line in func_body.splitlines():
        raw_line = re.sub(r'//.*$', '', raw_line).strip()
        if not raw_line:
            continue
        # 单行可能包含多个 op，例如：
        #   pllu_high.swap_buffer pllu_high.barrier 0 return
        # 用正则找出所有 pllu_high.xxx 的起始位置，把各 op 切分开
        tokens = re.split(r'(?=pllu_high\.)', raw_line)
        for tok in tokens:
            tok = tok.strip()
            if not tok or tok.startswith('return'):
                continue
            # 去掉 token 末尾可能残留的 "return"（单行 IR 格式时出现）
            tok = re.sub(r'\s+return\s*$', '', tok).strip()
            if tok:
                body_lines.append(tok)

    return func_name, body_lines


# ============================================================
# 单 op 映射函数
# ============================================================

def _lower_op(op_name: str, args_str: str) -> list:
    """将单个 PlluHigh op 映射为 PlluLow 指令序列（字符串列表）

    每条返回的字符串为一行 pllu_low.xxx 指令（不含换行符）。
    映射规则参考 hardware_spec.md §4.5 + §5.7b
    """
    indent = "    "  # 4空格缩进，符合MLIR惯例

    # ---- 1:1 直接映射 ----

    if op_name == "pllu_high.swap_buffer":
        return [f"{indent}pllu_low.swap_buffer"]

    if op_name == "pllu_high.halt":
        return [f"{indent}pllu_low.halt"]

    if op_name == "pllu_high.nop":
        return [f"{indent}pllu_low.nop"]

    # ---- barrier: mask 参数透传 ----

    if op_name == "pllu_high.barrier":
        # args_str = "0" 等掩码值
        mask = int(args_str.strip()) if args_str.strip().isdigit() else 0
        return [f"{indent}pllu_low.barrier {mask}"]

    # ---- layer_loop: loop_start + loop_end（保持语义对称）----

    if op_name == "pllu_high.layer_loop":
        # args_str = "32" 等层数
        try:
            num_layers = int(args_str.strip())
        except ValueError:
            warnings.warn(
                f"lowering: pllu_high.layer_loop 参数解析失败（args={args_str!r}），"
                f"使用默认值 num_layers=1。",
                category=UserWarning,
                stacklevel=3,
            )
            num_layers = 1
        return [
            f"{indent}pllu_low.loop_start {num_layers}",
            # loop_end 在 PlluHigh 无显式结束符——lowering 插入对应 loop_end
            f"{indent}pllu_low.loop_end",
        ]

    # ---- elementwise: op 属性 → vec_op op_code ----

    if op_name == "pllu_high.elementwise":
        # args_str = '"add"' 等
        op_val = args_str.strip().strip('"')
        op_code = _ELEMENTWISE_OP_CODE.get(op_val, 0)
        # 固定使用 R5=dst, R3=src1, R4=src2（编译器寄存器约定）
        return [f"{indent}pllu_low.vec_op 5, 3, 4, {op_code}"]

    # ---- activation: set_lut + lut_exec ----

    if op_name == "pllu_high.activation":
        # args_str = '"silu"' 等
        func_name_val = args_str.strip().strip('"')
        lut_slot = _LUT_SLOT.get(func_name_val, 9)
        return [
            # SET_LUT：src1=LUT数据地址寄存器R9（指向L1中的LUT区域），imm=256条目
            f"{indent}pllu_low.set_lut {lut_slot}, 256",
            # LUT_EXEC：dst=R10, src1=R5（输入向量基址），imm=8（向量长度）
            f"{indent}pllu_low.lut_exec 10, 5, 8",
        ]

    # ---- softmax: reduce_max + exp(LUT) + reduce_sum + reciprocal(LUT) + mul ----

    if op_name == "pllu_high.softmax":
        # 参考 hardware_spec.md §4.5 softmax 展开步骤
        # step1: reduce_max（imm = op_MAX(1) | length=8）
        reduce_max_imm = _encode_reduce_imm("max", 8)
        # step2: exp(x - max) 通过 LUT 实现
        # step3: reduce_sum（imm = op_SUM(0) | length=8）
        reduce_sum_imm = _encode_reduce_imm("sum", 8)
        # step4: 1/sum 通过 reciprocal LUT 实现
        # step5: MUL（op_code=2）
        return [
            # step1: 求最大值，结果存 R6
            f"{indent}pllu_low.reduce_op 6, 5, {reduce_max_imm}",
            # step2a: 加载 exp LUT 表
            f"{indent}pllu_low.set_lut 9, 256",
            # step2b: exp(x - max)，结果存 R10
            f"{indent}pllu_low.lut_exec 10, 5, 8",
            # step3: 求和（对 exp 结果），结果存 R6
            f"{indent}pllu_low.reduce_op 6, 10, {reduce_sum_imm}",
            # step4a: 加载 reciprocal LUT 表（1/x）
            f"{indent}pllu_low.set_lut 9, 256",
            # step4b: 1/sum，结果存 R11
            f"{indent}pllu_low.lut_exec 11, 6, 8",
            # step5: exp / sum = softmax，结果存 R5（MUL op_code=2）
            f"{indent}pllu_low.vec_op 5, 10, 11, 2",
        ]

    # ---- gemm: mac_config + load_imm(权重地址) + load_imm(输入地址) + mac_start ----

    if op_name == "pllu_high.gemm":
        # args_str = "M, K, N, precision"
        parts = [p.strip() for p in args_str.split(',')]
        try:
            # M = parts[0], K = parts[1], N = parts[2], precision = parts[3]
            k_val = int(parts[1]) if len(parts) > 1 else 1
            precision = int(parts[3]) if len(parts) > 3 else 0
        except (ValueError, IndexError):
            warnings.warn(
                f"lowering: pllu_high.gemm 参数解析失败（args={args_str!r}），"
                f"使用默认值 k=1, precision=0。请检查 gemm 参数格式 'M,K,N,precision'。",
                category=UserWarning,
                stacklevel=3,
            )
            k_val = 1
            precision = 0
        mac_imm = _GEMM_PRECISION.get(precision, 0)
        return [
            # mac_config：精度配置
            f"{indent}pllu_low.mac_config {mac_imm}",
            # 权重基地址加载到 R8（固定约定：L1 offset 0）
            f"{indent}pllu_low.load_imm 8, 0",
            # 输入激活地址加载到 R9（固定约定：L1 offset 16，一行 FP16 × 8 = 16 bytes）
            f"{indent}pllu_low.load_imm 9, 16",
            # 启动 MAC：src1=R8（权重），src2=R9（激活），imm=K（内积维度）
            f"{indent}pllu_low.mac_start 8, 9, {k_val}",
        ]

    # ---- reduce: reduce_op（op + length 编码为 imm）----

    if op_name == "pllu_high.reduce":
        # args_str = '"sum", 8' 或 '"max", 16'
        m = re.match(r'"(\w+)"\s*,\s*(\d+)', args_str)
        if m:
            op_val = m.group(1)
            length = int(m.group(2))
        else:
            op_val = "sum"
            length = 8
        reduce_imm = _encode_reduce_imm(op_val, length)
        return [f"{indent}pllu_low.reduce_op 6, 5, {reduce_imm}"]

    # ---- layer_norm: reduce(sum) + vec_sub + vec_mul(square) + reduce(sum,var) + vec_mul(scale) ----

    if op_name == "pllu_high.layer_norm":
        # args_str = "hidden_dim, eps, num_pllus, l2_temp_base"
        # 简化的 5 指令序列（分布式统计量收集在 Barrier 层完成）
        reduce_sum_imm = _encode_reduce_imm("sum", 8)
        return [
            # step1: 局部 SUM for mean，结果存 R6
            f"{indent}pllu_low.reduce_op 6, 5, {reduce_sum_imm}",
            # step2: x - mean（SUB op_code=1），R5 = R5 - R6
            f"{indent}pllu_low.vec_op 5, 5, 6, 1",
            # step3: (x - mean)^2（MUL op_code=2），R7 = R5 * R5
            f"{indent}pllu_low.vec_op 7, 5, 5, 2",
            # step4: SUM for variance，R8 = sum(R7)
            f"{indent}pllu_low.reduce_op 8, 7, {reduce_sum_imm}",
            # step5: 乘以 scale（MUL op_code=2，简化：scale 在 R8 的归一化值）
            f"{indent}pllu_low.vec_op 5, 5, 8, 2",
        ]

    # ---- rms_norm: 类似 layer_norm 但省去均值步骤 ----

    if op_name == "pllu_high.rms_norm":
        # RMSNorm: x / sqrt(mean(x^2) + eps) × γ
        reduce_sum_imm = _encode_reduce_imm("sum", 8)
        return [
            # step1: x^2（MUL op_code=2），R7 = R5 * R5
            f"{indent}pllu_low.vec_op 7, 5, 5, 2",
            # step2: SUM(x^2)，R6 = sum(R7)
            f"{indent}pllu_low.reduce_op 6, 7, {reduce_sum_imm}",
            # step3: 通过 reciprocal sqrt LUT：R9=LUT地址，R10=rsqrt(R6)
            f"{indent}pllu_low.set_lut 9, 256",
            f"{indent}pllu_low.lut_exec 10, 6, 8",
            # step4: x × rsqrt(rms)，R5 = R5 * R10
            f"{indent}pllu_low.vec_op 5, 5, 10, 2",
        ]

    # ---- dma_load: dma_req（方向 L2->L1 或 DRAM->L1）----

    if op_name == "pllu_high.dma_load":
        # args_str = "base_sel, direction"
        parts = [p.strip() for p in args_str.split(',')]
        try:
            base_sel = int(parts[0]) if parts else 0
            direction = int(parts[1]) if len(parts) > 1 else 0
        except ValueError:
            base_sel, direction = 0, 0
        # dma_req imm: [9:0]=len=256, [11:10]=base_sel, [13:12]=dir
        dma_imm = 256 | (base_sel << 10) | (direction << 12)
        return [
            f"{indent}pllu_low.dma_req 3, 4, {dma_imm}",
            f"{indent}pllu_low.dma_wait",
        ]

    # ---- dma_store: dma_req（方向 L1->L2 或 L1->DRAM）----

    if op_name == "pllu_high.dma_store":
        # args_str = "base_sel, direction"
        parts = [p.strip() for p in args_str.split(',')]
        try:
            base_sel = int(parts[0]) if parts else 0
            direction = int(parts[1]) if len(parts) > 1 else 0
        except ValueError:
            base_sel, direction = 0, 0
        # dir=1 表示 L1->L2，dir=2 表示 L1->DRAM（store 方向）
        store_dir = direction + 1  # 0=L1->L2, 1=L1->DRAM
        dma_imm = 256 | (base_sel << 10) | (store_dir << 12)
        return [
            f"{indent}pllu_low.dma_req 3, 4, {dma_imm}",
            f"{indent}pllu_low.dma_wait",
        ]

    # ---- attention: 展开为 Q@K^T + scale + softmax + @V ----

    if op_name == "pllu_high.attention":
        # args_str = "num_heads, num_kv_heads, head_dim, max_seq_len, mode"
        parts = [p.strip() for p in args_str.split(',')]
        try:
            head_dim = int(parts[2]) if len(parts) > 2 else 64
        except ValueError:
            head_dim = 64
        reduce_max_imm = _encode_reduce_imm("max", 8)
        reduce_sum_imm = _encode_reduce_imm("sum", 8)
        return [
            # QK^T: mac_config FP16 + mac_start
            f"{indent}pllu_low.mac_config 2",
            f"{indent}pllu_low.load_imm 8, 0",
            f"{indent}pllu_low.load_imm 9, 16",
            f"{indent}pllu_low.mac_start 8, 9, {head_dim}",
            # scale: VEC_MUL（op_code=2），用预加载的 scale 因子
            f"{indent}pllu_low.vec_op 5, 5, 12, 2",
            # softmax: reduce_max + exp + reduce_sum + reciprocal + mul
            f"{indent}pllu_low.reduce_op 6, 5, {reduce_max_imm}",
            f"{indent}pllu_low.set_lut 9, 256",
            f"{indent}pllu_low.lut_exec 10, 5, 8",
            f"{indent}pllu_low.reduce_op 6, 10, {reduce_sum_imm}",
            f"{indent}pllu_low.set_lut 9, 256",
            f"{indent}pllu_low.lut_exec 11, 6, 8",
            f"{indent}pllu_low.vec_op 5, 10, 11, 2",
            # @V: mac_start（V 权重地址约定在 R8+偏移）
            f"{indent}pllu_low.mac_start 8, 5, {head_dim}",
        ]

    # ---- ffn: 两次 gemm + 激活 (+ 门控乘法 for SwiGLU) ----

    if op_name == "pllu_high.ffn":
        # args_str = "ffn_dim, \"activation\", has_gate"
        m = re.match(r'(\d+)\s*,\s*"(\w+)"\s*,\s*(\d+)', args_str)
        if m:
            ffn_dim = int(m.group(1))
            act_name = m.group(2)
            has_gate = int(m.group(3))
        else:
            ffn_dim = 4096
            act_name = "silu"
            has_gate = 0
        lut_slot = _LUT_SLOT.get(act_name, 9)
        ops = [
            # FFN up projection: W1 @ x
            f"{indent}pllu_low.mac_config 2",
            f"{indent}pllu_low.load_imm 8, 0",
            f"{indent}pllu_low.load_imm 9, 16",
            f"{indent}pllu_low.mac_start 8, 9, {ffn_dim}",
            # 激活函数（通过 LUT）
            f"{indent}pllu_low.set_lut {lut_slot}, 256",
            f"{indent}pllu_low.lut_exec 10, 5, 8",
        ]
        if has_gate:
            # SwiGLU: gate projection W3 @ x, 然后门控乘法
            ops += [
                f"{indent}pllu_low.mac_start 8, 9, {ffn_dim}",
                # 门控激活
                f"{indent}pllu_low.set_lut {lut_slot}, 256",
                f"{indent}pllu_low.lut_exec 11, 5, 8",
                # 逐元素乘（MUL op_code=2）：act(up) × gate
                f"{indent}pllu_low.vec_op 10, 10, 11, 2",
            ]
        # down projection: W2 @ activated
        ops += [
            f"{indent}pllu_low.mac_start 8, 10, {ffn_dim}",
        ]
        return ops

    # ---- rope: LUT 查表 cos/sin + 旋转变换 ----

    if op_name == "pllu_high.rope":
        # args_str = "head_dim, rope_dim"
        parts = [p.strip() for p in args_str.split(',')]
        try:
            rope_dim = int(parts[1]) if len(parts) > 1 else 128
        except ValueError:
            rope_dim = 128
        return [
            # 从 L2 加载 cos/sin 表（R2=current_position，R9=L2偏移）
            f"{indent}pllu_low.load_imm 9, 0",
            f"{indent}pllu_low.l2_load_v 10, 9, 0",  # cos 值
            f"{indent}pllu_low.l2_load_v 11, 9, 1",  # sin 值
            # 旋转变换：x_new = x*cos - x_rot*sin（简化为两次 MUL + SUB）
            f"{indent}pllu_low.vec_op 12, 5, 10, 2",   # x * cos
            f"{indent}pllu_low.vec_op 13, 5, 11, 2",   # x * sin
            f"{indent}pllu_low.vec_op 5, 12, 13, 1",   # x*cos - x*sin
        ]

    # ---- topk: pq_reset + pq_push + pq_pop ----

    if op_name == "pllu_high.topk":
        try:
            k_val = int(args_str.strip())
        except ValueError:
            warnings.warn(
                f"lowering: pllu_high.topk 参数解析失败（args={args_str!r}），"
                f"使用默认值 k=4。",
                category=UserWarning,
                stacklevel=3,
            )
            k_val = 4
        ops = [
            f"{indent}pllu_low.pq_reset {k_val - 1}",  # imm=k-1（硬件约定 k=imm+1）
        ]
        # push 循环（简化：展开 k 次 push/pop，实际应生成 loop）
        ops.append(f"{indent}pllu_low.pq_push 5")
        for i in range(k_val):
            ops.append(f"{indent}pllu_low.pq_pop {3 + i}")
        return ops

    # ---- quantize: cast op（VEC ALU op 13/14）----

    if op_name == "pllu_high.quantize":
        # args_str = '"w4a4", "per_channel"' 等
        m = re.match(r'"(\w+)"\s*,\s*"(\w+)"', args_str)
        if m:
            quant_type = m.group(1)
        else:
            quant_type = "fp16"
        if quant_type in ("w4a4", "w4a8"):
            # FP16 → INT4 量化（VEC_OP op_code=14）
            return [f"{indent}pllu_low.vec_op 5, 5, 6, 14"]
        else:
            # INT4 → FP16 反量化（VEC_OP op_code=13）
            return [f"{indent}pllu_low.vec_op 5, 5, 6, 13"]

    # ---- all_gather: dma_store + barrier + dma_load ----

    if op_name == "pllu_high.all_gather":
        # args_str = "num_pllus, l2_temp_base"
        parts = [p.strip() for p in args_str.split(',')]
        try:
            l2_base = int(parts[1]) if len(parts) > 1 else 0
        except ValueError:
            l2_base = 0
        return [
            # 写本地结果到 L2 暂存区（dir=1 即 L1->L2）
            f"{indent}pllu_low.dma_req 3, 4, {256 | (1 << 12)}",
            f"{indent}pllu_low.dma_wait",
            # Barrier 同步（所有 PLLU 都写完才读）
            f"{indent}pllu_low.barrier 0",
            # 从 L2 读回全部数据
            f"{indent}pllu_low.dma_req 3, 4, 256",
            f"{indent}pllu_low.dma_wait",
        ]

    # ---- cond_branch: cmp_r + branch_if ----

    if op_name == "pllu_high.cond_branch":
        # 简化：生成基于 R1(pllu_id) 的条件检测序列
        return [
            # R14 = R1 & 0x3（低2位 = pllu_id % 4）
            f"{indent}pllu_low.load_imm 14, 3",
            f"{indent}pllu_low.and_r 14, 1, 14",
            # 若 R14 != 0 则跳过后续（branch_if 跳转偏移=1，跳过下一条）
            f"{indent}pllu_low.branch_if 14, 1",
        ]

    # ---- moe_ffn: 路由 + 稀疏 FFN（简化展开）----

    if op_name == "pllu_high.moe_ffn":
        # args_str = "num_experts, top_k, ffn_dim, \"activation\""
        m = re.match(r'(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*"(\w+)"', args_str)
        if m:
            top_k = int(m.group(2))
            ffn_dim = int(m.group(3))
            act_name = m.group(4)
        else:
            top_k = 2
            ffn_dim = 4096
            act_name = "silu"
        lut_slot = _LUT_SLOT.get(act_name, 9)
        return [
            # Router GEMM（计算 expert logits）
            f"{indent}pllu_low.mac_config 2",
            f"{indent}pllu_low.load_imm 8, 0",
            f"{indent}pllu_low.load_imm 9, 16",
            f"{indent}pllu_low.mac_start 8, 9, {ffn_dim}",
            # Softmax 路由分数（复用 softmax 序列）
            f"{indent}pllu_low.reduce_op 6, 5, {_encode_reduce_imm('max', 8)}",
            f"{indent}pllu_low.set_lut 9, 256",
            f"{indent}pllu_low.lut_exec 10, 5, 8",
            f"{indent}pllu_low.reduce_op 6, 10, {_encode_reduce_imm('sum', 8)}",
            # Expert FFN（每个被选中的 Expert）
            f"{indent}pllu_low.mac_start 8, 10, {ffn_dim}",
            f"{indent}pllu_low.set_lut {lut_slot}, 256",
            f"{indent}pllu_low.lut_exec 10, 5, 8",
        ]

    # ---- 未知 op：发出警告并生成 nop 占位，避免 IR 断裂 ----
    # 保守策略: 不崩溃，但必须让调用方感知到有 op 未被处理
    warnings.warn(
        f"lowering: 未识别的 PlluHigh op '{op_name}'（参数: {args_str!r}），"
        f"已替换为 nop 占位。请检查 op 名称或为其添加 lowering 规则。",
        category=UserWarning,
        stacklevel=3,
    )
    return [f"{indent}pllu_low.nop  // UNHANDLED: {op_name} {args_str}"]


# ============================================================
# 主 lowering 函数
# ============================================================

def lower_high_to_low(high_ir: str) -> str:
    """将 PlluHigh IR 文本转换为 PlluLow IR 文本。

    Args:
        high_ir: 包含 pllu_high.xxx ops 的 MLIR 文本（func.func 包装）

    Returns:
        包含对应 pllu_low.xxx ops 的 MLIR 文本（func.func 包装，末尾含 return）

    Raises:
        ValueError: 如果输入 IR 无法找到任何 func.func 结构

    Notes:
        - 当前版本是 Phase 1 文本级 lowering，不走 C++ MLIR pass infrastructure
        - get_i32_attr/get_str_attr API 在多个相同 op 时只返回第一个，
          因此我们通过 to_string() 文本解析提取每行参数，更可靠
        - Phase 3 将替换为 C++ PatternRewriter 实现
    """
    # step1: 规范化输入——用 pllu_mlir_ext 解析并 pretty-print，确保格式统一
    # 这样可以处理各种空白格式变体
    # 路径：passes/ → pllu_compiler/ → python/ → compiler/build/lib/Bindings
    try:
        build_dir = os.path.join(
            os.path.dirname(__file__), '..', '..', '..', 'build', 'lib', 'Bindings'
        )
        sys.path.insert(0, os.path.abspath(build_dir))
        import pllu_mlir_ext
        mod_in = pllu_mlir_ext.PlluModule()
        if mod_in.parse(high_ir):
            # 用 MLIR 规范化后的文本，确保每行格式统一
            normalized = mod_in.to_string()
        else:
            # 解析失败：直接用原始文本（可能是纯 PlluLow 或格式问题）
            normalized = high_ir
    except Exception:
        # bindings 不可用时直接用原始文本
        normalized = high_ir

    # step2: 提取 func 名称和 body 行
    func_name, body_lines = _extract_func_info(normalized)

    # step3: 逐行解析 PlluHigh op，生成 PlluLow 指令序列
    low_instructions = []
    for line in body_lines:
        parsed = _parse_high_op_line(line)
        if parsed is None:
            # 非 pllu_high op（func 声明、注释等）——跳过
            continue
        op_name, args_str = parsed
        low_instructions.extend(_lower_op(op_name, args_str))

    # step4: 组装输出 IR
    # 格式要求：MLIR func.func 包装，末尾 return，PlluLow ops 4空格缩进
    body_text = "\n".join(low_instructions)
    low_ir = (
        f"func.func @{func_name}() {{\n"
        f"{body_text}\n"
        f"    return\n"
        f"}}"
    )

    return low_ir


# ============================================================
# Module-based lowering: PlluHigh Module → PlluLow Module
# ============================================================

def lowering_module(module):
    """将 PlluHigh Module 转换为 PlluLow Module

    遍历输入 Module 中的每个 PlluHigh op，根据 _lower_op 中的映射规则
    生成对应的 PlluLow ops，构建一个全新的 PlluLow Module。

    Args:
        module: 包含 pllu_high.* ops 的 MLIR Module

    Returns:
        包含对应 pllu_low.* ops 的新 MLIR Module
    """
    from mlir.ir import Module, Location, InsertionPoint, StringAttr
    from mlir.ir import FunctionType
    from mlir.dialects import func as func_dialect
    from pllu.dialects import pllu_high, pllu_low

    ctx = module.context
    with ctx, Location.unknown():
        new_module = Module.create()
        ip_module = InsertionPoint(new_module.body)

        for func_op in module.body.operations:
            func_name = StringAttr(func_op.attributes["sym_name"]).value

            # 创建新的 func.func op
            func_type = FunctionType.get([], [])
            new_func = func_dialect.FuncOp(func_name, func_type, ip=ip_module)
            entry_block = new_func.add_entry_block()

            # 使用 InsertionPoint 上下文管理器：build() 不接受 ip 参数，
            # 但 Operation.create() 会自动使用活跃的 InsertionPoint
            with InsertionPoint(entry_block):
                # 先收集所有 ops 引用避免迭代中修改问题
                ops_list = list(func_op.regions[0].blocks[0].operations)
                for op in ops_list:
                    op_name = str(op.name)
                    if op_name == "func.return":
                        continue
                    _lower_op_module(op, op_name, pllu_high, pllu_low)

                # 插入 return
                func_dialect.ReturnOp([])

    return new_module


def _lower_op_module(op, op_name, pllu_high, pllu_low):
    """将单个 PlluHigh op 转换为 PlluLow ops（Module 版本）

    使用 pllu_high wrapper 读取属性，pllu_low wrapper 构建 ops。
    映射逻辑与 _lower_op() 完全一致。

    注意：调用时必须处于 InsertionPoint 上下文中。
    """
    # ---- 1:1 直接映射 ----

    if pllu_high.SwapBufferHighOp.isa(op):
        pllu_low.SwapBufferOp.build()
        return

    if op_name == "pllu_high.halt":
        pllu_low.HaltOp.build()
        return

    if op_name == "pllu_high.nop":
        pllu_low.NopOp.build()
        return

    # ---- barrier: mask 参数透传 ----

    if pllu_high.BarrierHighOp.isa(op):
        mask = pllu_high.BarrierHighOp.mask(op)
        pllu_low.BarrierOp.build(imm=mask)
        return

    # ---- layer_loop: loop_start + loop_end ----

    if pllu_high.LayerLoopOp.isa(op):
        num_layers = pllu_high.LayerLoopOp.num_layers(op)
        pllu_low.LoopStartOp.build(imm=num_layers)
        pllu_low.LoopEndOp.build()
        return

    # ---- elementwise: op 属性 → vec_op op_code ----

    if pllu_high.ElementwiseOp.isa(op):
        op_val = pllu_high.ElementwiseOp.op_name(op)
        op_code = _ELEMENTWISE_OP_CODE.get(op_val, 0)
        pllu_low.VecOpOp.build(dst=5, src1=3, src2=4, imm=op_code)
        return

    # ---- activation: set_lut + lut_exec ----

    if pllu_high.ActivationOp.isa(op):
        func_name_val = pllu_high.ActivationOp.func_name(op)
        lut_slot = _LUT_SLOT.get(func_name_val, 9)
        pllu_low.SetLutOp.build(src1=lut_slot, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=5, imm=8)
        return

    # ---- softmax ----

    if pllu_high.SoftmaxOp.isa(op):
        reduce_max_imm = _encode_reduce_imm("max", 8)
        reduce_sum_imm = _encode_reduce_imm("sum", 8)
        pllu_low.ReduceOpOp.build(dst=6, src1=5, imm=reduce_max_imm)
        pllu_low.SetLutOp.build(src1=9, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=5, imm=8)
        pllu_low.ReduceOpOp.build(dst=6, src1=10, imm=reduce_sum_imm)
        pllu_low.SetLutOp.build(src1=9, imm=256)
        pllu_low.LutExecOp.build(dst=11, src1=6, imm=8)
        pllu_low.VecOpOp.build(dst=5, src1=10, src2=11, imm=2)
        return

    # ---- gemm ----

    if pllu_high.GemmOp.isa(op):
        k_val = pllu_high.GemmOp.k(op)
        precision = pllu_high.GemmOp.precision(op)
        mac_imm = _GEMM_PRECISION.get(precision, 0)
        pllu_low.MacConfigOp.build(imm=mac_imm)
        pllu_low.LoadImmOp.build(dst=8, imm=0)
        pllu_low.LoadImmOp.build(dst=9, imm=16)
        pllu_low.MacStartOp.build(src1=8, src2=9, imm=k_val)
        return

    # ---- reduce ----

    if pllu_high.ReduceHighOp.isa(op):
        op_val = pllu_high.ReduceHighOp.op_name(op)
        length = pllu_high.ReduceHighOp.length(op)
        reduce_imm = _encode_reduce_imm(op_val, length)
        pllu_low.ReduceOpOp.build(dst=6, src1=5, imm=reduce_imm)
        return

    # ---- layer_norm ----

    if pllu_high.LayerNormOp.isa(op):
        reduce_sum_imm = _encode_reduce_imm("sum", 8)
        pllu_low.ReduceOpOp.build(dst=6, src1=5, imm=reduce_sum_imm)
        pllu_low.VecOpOp.build(dst=5, src1=5, src2=6, imm=1)
        pllu_low.VecOpOp.build(dst=7, src1=5, src2=5, imm=2)
        pllu_low.ReduceOpOp.build(dst=8, src1=7, imm=reduce_sum_imm)
        pllu_low.VecOpOp.build(dst=5, src1=5, src2=8, imm=2)
        return

    # ---- rms_norm ----

    if pllu_high.RmsNormOp.isa(op):
        reduce_sum_imm = _encode_reduce_imm("sum", 8)
        pllu_low.VecOpOp.build(dst=7, src1=5, src2=5, imm=2)
        pllu_low.ReduceOpOp.build(dst=6, src1=7, imm=reduce_sum_imm)
        pllu_low.SetLutOp.build(src1=9, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=6, imm=8)
        pllu_low.VecOpOp.build(dst=5, src1=5, src2=10, imm=2)
        return

    # ---- dma_load ----

    if pllu_high.DmaLoadHighOp.isa(op):
        base_sel = pllu_high.DmaLoadHighOp.base_sel(op)
        direction = pllu_high.DmaLoadHighOp.direction(op)
        dma_imm = 256 | (base_sel << 10) | (direction << 12)
        pllu_low.DmaReqOp.build(src1=3, src2=4, imm=dma_imm)
        pllu_low.DmaWaitOp.build()
        return

    # ---- dma_store ----

    if pllu_high.DmaStoreHighOp.isa(op):
        base_sel = pllu_high.DmaStoreHighOp.base_sel(op)
        direction = pllu_high.DmaStoreHighOp.direction(op)
        store_dir = direction + 1
        dma_imm = 256 | (base_sel << 10) | (store_dir << 12)
        pllu_low.DmaReqOp.build(src1=3, src2=4, imm=dma_imm)
        pllu_low.DmaWaitOp.build()
        return

    # ---- attention ----

    if pllu_high.AttentionOp.isa(op):
        head_dim = pllu_high.AttentionOp.head_dim(op)
        reduce_max_imm = _encode_reduce_imm("max", 8)
        reduce_sum_imm = _encode_reduce_imm("sum", 8)
        # QK^T
        pllu_low.MacConfigOp.build(imm=2)
        pllu_low.LoadImmOp.build(dst=8, imm=0)
        pllu_low.LoadImmOp.build(dst=9, imm=16)
        pllu_low.MacStartOp.build(src1=8, src2=9, imm=head_dim)
        # scale
        pllu_low.VecOpOp.build(dst=5, src1=5, src2=12, imm=2)
        # softmax
        pllu_low.ReduceOpOp.build(dst=6, src1=5, imm=reduce_max_imm)
        pllu_low.SetLutOp.build(src1=9, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=5, imm=8)
        pllu_low.ReduceOpOp.build(dst=6, src1=10, imm=reduce_sum_imm)
        pllu_low.SetLutOp.build(src1=9, imm=256)
        pllu_low.LutExecOp.build(dst=11, src1=6, imm=8)
        pllu_low.VecOpOp.build(dst=5, src1=10, src2=11, imm=2)
        # @V
        pllu_low.MacStartOp.build(src1=8, src2=5, imm=head_dim)
        return

    # ---- ffn ----

    if pllu_high.FfnOp.isa(op):
        ffn_dim = pllu_high.FfnOp.ffn_dim(op)
        act_name = pllu_high.FfnOp.activation(op)
        has_gate = pllu_high.FfnOp.has_gate(op)
        lut_slot = _LUT_SLOT.get(act_name, 9)
        # up projection
        pllu_low.MacConfigOp.build(imm=2)
        pllu_low.LoadImmOp.build(dst=8, imm=0)
        pllu_low.LoadImmOp.build(dst=9, imm=16)
        pllu_low.MacStartOp.build(src1=8, src2=9, imm=ffn_dim)
        # activation
        pllu_low.SetLutOp.build(src1=lut_slot, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=5, imm=8)
        if has_gate:
            # SwiGLU gate
            pllu_low.MacStartOp.build(src1=8, src2=9, imm=ffn_dim)
            pllu_low.SetLutOp.build(src1=lut_slot, imm=256)
            pllu_low.LutExecOp.build(dst=11, src1=5, imm=8)
            pllu_low.VecOpOp.build(dst=10, src1=10, src2=11, imm=2)
        # down projection
        pllu_low.MacStartOp.build(src1=8, src2=10, imm=ffn_dim)
        return

    # ---- rope ----

    if pllu_high.RopeOp.isa(op):
        pllu_low.LoadImmOp.build(dst=9, imm=0)
        pllu_low.L2LoadVOp.build(dst=10, src1=9, imm=0)
        pllu_low.L2LoadVOp.build(dst=11, src1=9, imm=1)
        pllu_low.VecOpOp.build(dst=12, src1=5, src2=10, imm=2)
        pllu_low.VecOpOp.build(dst=13, src1=5, src2=11, imm=2)
        pllu_low.VecOpOp.build(dst=5, src1=12, src2=13, imm=1)
        return

    # ---- topk ----

    if pllu_high.TopkOp.isa(op):
        k_val = pllu_high.TopkOp.k(op)
        pllu_low.PqResetOp.build(imm=k_val - 1)
        pllu_low.PqPushOp.build(src1=5)
        for i in range(k_val):
            pllu_low.PqPopOp.build(dst=3 + i)
        return

    # ---- quantize ----

    if pllu_high.QuantizeOp.isa(op):
        quant_type = pllu_high.QuantizeOp.quant_type(op)
        if quant_type in ("w4a4", "w4a8"):
            pllu_low.VecOpOp.build(dst=5, src1=5, src2=6, imm=14)
        else:
            pllu_low.VecOpOp.build(dst=5, src1=5, src2=6, imm=13)
        return

    # ---- all_gather ----

    if pllu_high.AllGatherOp.isa(op):
        pllu_low.DmaReqOp.build(src1=3, src2=4, imm=256 | (1 << 12))
        pllu_low.DmaWaitOp.build()
        pllu_low.BarrierOp.build(imm=0)
        pllu_low.DmaReqOp.build(src1=3, src2=4, imm=256)
        pllu_low.DmaWaitOp.build()
        return

    # ---- cond_branch ----

    if pllu_high.CondBranchOp.isa(op):
        pllu_low.LoadImmOp.build(dst=14, imm=3)
        pllu_low.AndROp.build(dst=14, src1=1, src2=14)
        pllu_low.BranchIfOp.build(src1=14, imm=1)
        return

    # ---- moe_ffn ----

    if pllu_high.MoeFfnOp.isa(op):
        ffn_dim = pllu_high.MoeFfnOp.ffn_dim(op)
        act_name = pllu_high.MoeFfnOp.activation(op)
        lut_slot = _LUT_SLOT.get(act_name, 9)
        # Router GEMM
        pllu_low.MacConfigOp.build(imm=2)
        pllu_low.LoadImmOp.build(dst=8, imm=0)
        pllu_low.LoadImmOp.build(dst=9, imm=16)
        pllu_low.MacStartOp.build(src1=8, src2=9, imm=ffn_dim)
        # Softmax routing
        pllu_low.ReduceOpOp.build(dst=6, src1=5, imm=_encode_reduce_imm('max', 8))
        pllu_low.SetLutOp.build(src1=9, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=5, imm=8)
        pllu_low.ReduceOpOp.build(dst=6, src1=10, imm=_encode_reduce_imm('sum', 8))
        # Expert FFN
        pllu_low.MacStartOp.build(src1=8, src2=10, imm=ffn_dim)
        pllu_low.SetLutOp.build(src1=lut_slot, imm=256)
        pllu_low.LutExecOp.build(dst=10, src1=5, imm=8)
        return

    # ---- 未知 op：生成 nop 占位 ----
    pllu_low.NopOp.build()


def lower_and_validate(high_ir: str) -> tuple:
    """执行 lowering 并用 pllu_mlir_ext 验证输出合法性。

    Returns:
        (low_ir: str, is_valid: bool, error_msg: str)
        若 bindings 不可用，is_valid 为 None（无法验证）
    """
    low_ir = lower_high_to_low(high_ir)

    try:
        build_dir = os.path.join(
            os.path.dirname(__file__), '..', '..', '..', 'build', 'lib', 'Bindings'
        )
        sys.path.insert(0, os.path.abspath(build_dir))
        import pllu_mlir_ext
        mod_out = pllu_mlir_ext.PlluModule()
        is_valid = mod_out.parse(low_ir)
        error_msg = "" if is_valid else "MLIR 解析失败（详见 stderr）"
    except Exception as e:
        is_valid = None
        error_msg = f"bindings 不可用: {e}"

    return low_ir, is_valid, error_msg
