"""ONNX 模型 → PlluHigh IR

支持的模型结构:
- Llama/Qwen/Phi 系列 (decoder-only Transformer)
- Dense 和 MoE 变体

输入: .onnx 文件路径
输出: PlluHigh IR 文本 + CompilerModel 元数据

策略: 直接用 onnx Python 库解析图，不依赖 onnx-mlir。
对 LLM 模型的典型 initializer 命名做模式匹配，推断模型配置。
"""

import re
from pathlib import Path

import numpy as np
import onnx
from onnx import numpy_helper

from pllu_compiler.common.model import (
    CompilerHeader,
    CompilerLayerWeights,
    CompilerModel,
    CompilerProgram,
    CompilerWeightBlock,
)


# ============================================================
# 权重命名模式：支持 HuggingFace 导出的常见格式
# ============================================================

# 层序号提取：匹配 "layers.N." 或 "model.layers.N."
_LAYER_IDX_RE = re.compile(r'(?:model\.)?layers\.(\d+)\.')

# 各投影权重的正则，用于推断维度
_ATTN_Q_RE = re.compile(r'self_attn\.q_proj\.weight$')
_ATTN_K_RE = re.compile(r'self_attn\.k_proj\.weight$')
_ATTN_V_RE = re.compile(r'self_attn\.v_proj\.weight$')
_FFN_GATE_RE = re.compile(r'mlp\.gate_proj\.weight$')
_FFN_UP_RE = re.compile(r'mlp\.up_proj\.weight$')
_FFN_DOWN_RE = re.compile(r'mlp\.down_proj\.weight$')

# 单层 FFN（无 gate）：
#   通用 fc1/fc2 (GPT-2, Phi, BERT 变体)
#   GPT-NeoX/Pythia 专属 dense_h_to_4h / dense_4h_to_h (HuggingFace 官方命名)
_FFN_FC1_RE = re.compile(r'mlp\.(?:fc1|dense_h_to_4h)\.weight$')
_FFN_FC2_RE = re.compile(r'mlp\.(?:fc2|dense_4h_to_h)\.weight$')

# 每 PLLU 处理的 hidden_dim 份额（64 个 PLLU 分担）
_NUM_PLLUS = 64

# L2 基地址（硬件规格 §3.4）
_L2_TEMP_BASE = 0x7_8000  # 480KB 处的暂存区


class OnnxImporter:
    """ONNX 模型导入器

    工作流:
    1. 加载 ONNX 模型并做基本合法性检查
    2. 扫描所有 initializer（权重 tensor）的名称/形状
    3. 通过命名模式匹配推断模型配置（层数、维度等）
    4. 按 Transformer 模板生成 PlluHigh IR
    5. 将权重封装为 CompilerLayerWeights 列表
    """

    def __init__(self, model_path: Path):
        """初始化导入器，加载并初步校验 ONNX 模型

        参数:
            model_path: .onnx 文件路径

        抛出:
            onnx.checker.ValidationError: ONNX 格式不合法
            FileNotFoundError: 文件不存在
        """
        model_path = Path(model_path)
        if not model_path.exists():
            raise FileNotFoundError(f"ONNX 文件不存在: {model_path}")

        self.model = onnx.load(str(model_path))
        # full_check=False：跳过完整张量数据校验（允许外部数据文件缺失）
        onnx.checker.check_model(self.model, full_check=False)
        self.graph = self.model.graph
        self._model_path = model_path

        # 缓存：initializer name → (shape, dtype)
        self._init_meta: dict[str, tuple] = {}
        for init in self.graph.initializer:
            shape = tuple(init.dims)
            self._init_meta[init.name] = (shape, init.data_type)

    # ----------------------------------------------------------
    # 属性
    # ----------------------------------------------------------

    @property
    def opset_version(self) -> int:
        """返回主域（ai.onnx）opset 版本号"""
        for opset in self.model.opset_import:
            if opset.domain in ("", "ai.onnx"):
                return opset.version
        return 0

    # ----------------------------------------------------------
    # FFN 类型检测（SwiGLU vs GELU）
    # ----------------------------------------------------------

    def detect_ffn_type(self) -> str:
        """按权重命名推断 FFN 类型

        返回 "swiglu" 或 "gelu":
          - SwiGLU (LLaMA/Qwen/Mistral/TinyLlama): 见到 gate_proj 或 up_proj + down_proj
              y = down(SiLU(gate(x)) * up(x))   — 3 个投影 + silu + elementwise mul
          - GELU (GPT-NeoX/Pythia, GPT-2, Phi 变体): 只见 fc1/fc2 或 dense_h_to_4h/dense_4h_to_h
              y = fc2(GELU(fc1(x)))             — 2 个投影 + gelu (无 mul)

        检测优先级:
          1. 任何层找到 gate_proj/up_proj   → swiglu
          2. 任何层找到 fc1/fc2 或 dense_h_to_4h/dense_4h_to_h → gelu
          3. 都未见                          → swiglu (保留旧行为, 向后兼容合成测试模型)
        """
        has_gate = False
        has_fc = False
        for name in self._init_meta.keys():
            if _FFN_GATE_RE.search(name) or _FFN_UP_RE.search(name):
                has_gate = True
            if _FFN_FC1_RE.search(name) or _FFN_FC2_RE.search(name):
                has_fc = True

        if has_gate:
            return "swiglu"
        if has_fc:
            return "gelu"
        return "swiglu"   # 兜底: 旧行为

    # ----------------------------------------------------------
    # 模型配置检测
    # ----------------------------------------------------------

    def detect_model_config(self, head_dim_hint: int = 0) -> CompilerHeader:
        """从 ONNX 图中的权重 tensor 名称推断模型配置

        检测逻辑:
        - 扫描所有 initializer 名称
        - 提取最大层序号 → num_layers
        - 从 q_proj.weight shape 推断 hidden_dim / num_heads
        - 从 k_proj.weight shape 推断 num_kv_heads（GQA）
        - 从 gate_proj/up_proj.weight shape 推断 ffn_dim

        参数:
            head_dim_hint: 可选的 head_dim 提示值（>0 时直接使用，跳过自动推断）。
                           当模型配置已知时传入，避免从形状推断的歧义。

        返回:
            填充好的 CompilerHeader（无法推断的字段保持默认值）
        """
        num_layers = 0
        hidden_dim = 0
        num_heads = 0
        num_kv_heads = 0
        head_dim = 0
        ffn_dim = 0

        # 第一遍：找最大层号和各类权重
        for name, (shape, _) in self._init_meta.items():
            # ---- 层号 ----
            m_layer = _LAYER_IDX_RE.search(name)
            if m_layer:
                idx = int(m_layer.group(1))
                num_layers = max(num_layers, idx + 1)

            # ---- q_proj → hidden_dim, num_heads ----
            if _ATTN_Q_RE.search(name) and len(shape) == 2:
                # shape: [out_dim, in_dim]，out_dim = num_heads * head_dim，
                # in_dim = hidden_dim
                hidden_dim = shape[1]
                # head_dim 稍后从 k_proj 或 head_dim = hidden_dim/num_heads 推断

            # ---- k_proj → num_kv_heads ----
            if _ATTN_K_RE.search(name) and len(shape) == 2:
                # shape: [num_kv_heads * head_dim, hidden_dim]
                kv_out = shape[0]
                hidden_dim_check = shape[1]
                if hidden_dim == 0:
                    hidden_dim = hidden_dim_check
                # 先暂存 kv_out，后面和 q_out 一起计算 head_dim
                if hidden_dim > 0 and kv_out > 0:
                    # 假设 head_dim 和 q_proj 的一致，先估算
                    pass

            # ---- gate_proj / up_proj → ffn_dim ----
            if _FFN_GATE_RE.search(name) and len(shape) == 2:
                # shape: [ffn_dim, hidden_dim]
                ffn_dim = shape[0]
            if _FFN_UP_RE.search(name) and len(shape) == 2:
                if ffn_dim == 0:
                    ffn_dim = shape[0]

            # ---- 单层 FFN (fc1) → ffn_dim ----
            if _FFN_FC1_RE.search(name) and len(shape) == 2:
                if ffn_dim == 0:
                    ffn_dim = shape[0]

        # 第二遍：计算 head_dim / num_heads / num_kv_heads
        q_out_dim = 0
        kv_out_dim = 0
        for name, (shape, _) in self._init_meta.items():
            if _ATTN_Q_RE.search(name) and len(shape) == 2:
                q_out_dim = shape[0]
            if _ATTN_K_RE.search(name) and len(shape) == 2:
                kv_out_dim = shape[0]

        if q_out_dim > 0 and hidden_dim > 0:
            if head_dim_hint > 0 and q_out_dim % head_dim_hint == 0:
                # 用户提供了可信的 head_dim，直接使用（绕过推断歧义）
                head_dim = head_dim_hint
                num_heads = q_out_dim // head_dim
            else:
                # 自动推断：从常见候选（从大到小）中选第一个能同时整除 q_out_dim 和 kv_out_dim 的值。
                # 注意：从权重形状推断存在歧义（如 q_out=64 可以是 4×16 或 2×32），
                #       此处选较大的 head_dim（与主流 7B+ LLM 的 64/128 head_dim 对齐）。
                _COMMON_HEAD_DIMS = (256, 128, 80, 64, 32, 16, 8)
                best_head_dim = 0
                best_num_heads = 0
                for candidate_head_dim in _COMMON_HEAD_DIMS:
                    if q_out_dim % candidate_head_dim != 0:
                        continue
                    if kv_out_dim > 0 and kv_out_dim % candidate_head_dim != 0:
                        continue
                    best_head_dim = candidate_head_dim
                    best_num_heads = q_out_dim // candidate_head_dim
                    break  # 从大到小，第一个满足的就是最大值

                if best_head_dim > 0:
                    head_dim = best_head_dim
                    num_heads = best_num_heads
                else:
                    # 兜底：head_dim = q_out_dim，num_heads = 1
                    head_dim = q_out_dim
                    num_heads = 1

        if kv_out_dim > 0 and head_dim > 0:
            num_kv_heads = kv_out_dim // head_dim
        elif num_heads > 0:
            num_kv_heads = num_heads  # 无 GQA 时 kv_heads == num_heads

        # rope_dim：通常等于 head_dim（部分模型用一半）
        rope_dim = head_dim if head_dim > 0 else 64

        # local_dim = hidden_dim / num_pllus（每 PLLU 处理的份额）
        # 该信息写入 CompilerHeader 供 IR 生成使用

        return CompilerHeader(
            model_name=self._model_path.stem,
            num_layers=num_layers,
            hidden_dim=hidden_dim,
            num_heads=num_heads,
            num_kv_heads=num_kv_heads,
            head_dim=head_dim,
            ffn_dim=ffn_dim,
            vocab_size=0,       # ONNX 中通常无直接嵌入层权重命名规律，保持 0
            quant_type=2,       # 默认 FP16（ONNX 导出通常是 float32/float16）
            num_experts=0,
            top_k_experts=0,
            rope_dim=rope_dim,
            max_seq_len=4096,
        )

    # ----------------------------------------------------------
    # 权重提取
    # ----------------------------------------------------------

    def extract_weights(self) -> list:
        """将 ONNX initializer 按层分组，转换为 CompilerLayerWeights 列表

        返回:
            list[CompilerLayerWeights]，每个元素对应一个 Transformer 层；
            若无法识别层结构，返回空列表。
        """
        # 按层号分组：layer_idx → [(name, tensor)]
        layer_buckets: dict[int, list] = {}
        misc_blocks: list[CompilerWeightBlock] = []  # 非层级权重

        for init in self.graph.initializer:
            m = _LAYER_IDX_RE.search(init.name)
            if m:
                idx = int(m.group(1))
                layer_buckets.setdefault(idx, [])
                layer_buckets[idx].append(init)
            else:
                # 非层级权重（embedding、lm_head 等）
                arr = numpy_helper.to_array(init).astype(np.float32)
                block = CompilerWeightBlock(
                    name=init.name,
                    shape=tuple(init.dims),
                    scale_type=0,   # per-tensor
                    scales=np.array([1.0], dtype=np.float16),
                    data=arr.view(np.uint8).flatten(),
                )
                misc_blocks.append(block)

        # 按层序号排序，转换为 CompilerLayerWeights
        result: list[CompilerLayerWeights] = []
        for idx in sorted(layer_buckets.keys()):
            blocks: list[CompilerWeightBlock] = []
            for init in layer_buckets[idx]:
                arr = numpy_helper.to_array(init).astype(np.float32)
                block = CompilerWeightBlock(
                    name=init.name,
                    shape=tuple(init.dims),
                    scale_type=0,
                    scales=np.array([1.0], dtype=np.float16),
                    data=arr.view(np.uint8).flatten(),
                )
                blocks.append(block)
            result.append(CompilerLayerWeights(layer_type=0, blocks=blocks))

        return result

    # ----------------------------------------------------------
    # IR 生成
    # ----------------------------------------------------------

    def generate_pllu_high_ir(self, header: CompilerHeader,
                              ffn_type: str | None = None) -> str:
        """根据检测到的模型配置生成 PlluHigh IR 文本

        生成模板化的 decoder-only Transformer IR：
          layer_loop → [rms_norm → q/k/v/o gemm → rope → softmax → 残差
                        → rms_norm → FFN(SwiGLU 或 GELU) → 残差 → barrier]

        FFN 模板分为两种 (由 detect_ffn_type 推断, 可用 ffn_type 参数显式覆盖):
          - SwiGLU (LLaMA/Qwen/Mistral):
              gate_gemm + up_gemm + silu + elementwise mul + down_gemm
          - GELU (GPT-NeoX/Pythia/GPT-2):
              fc1_gemm + gelu + fc2_gemm   (无 elementwise mul, 只 2 个投影)

        参数:
            header:   detect_model_config() 返回的配置
            ffn_type: "swiglu" | "gelu" | None (None=自动检测)

        返回:
            合法的 PlluHigh IR 文本（可被 lowering pass 处理）
        """
        num_layers = max(header.num_layers, 1)
        hidden_dim = max(header.hidden_dim, 32)
        head_dim = max(header.head_dim, 32)
        ffn_dim = max(header.ffn_dim, hidden_dim * 2)
        rope_dim = max(header.rope_dim, head_dim)

        # 每 PLLU 处理的份额（64 个 PLLU 均分 hidden_dim）
        local_dim = max(hidden_dim // _NUM_PLLUS, 1)

        # eps 和 L2 基地址（来自硬件规格 §5.3）
        norm_eps = 1e-5
        l2_base = _L2_TEMP_BASE

        # 自动检测 FFN 类型（显式参数优先）
        if ffn_type is None:
            ffn_type = self.detect_ffn_type()
        ffn_type = ffn_type.lower()
        if ffn_type not in ("swiglu", "gelu"):
            raise ValueError(
                f"ffn_type 必须是 'swiglu' 或 'gelu', 实际 {ffn_type!r}"
            )

        # FFN 子图 (两种模板二选一)
        if ffn_type == "swiglu":
            # SwiGLU: gate + up + SiLU + mul + down (3 个投影)
            ffn_lines = [
                f"    // --- FFN sublayer (SwiGLU) ---",
                f"    pllu_high.rms_norm {hidden_dim}, {norm_eps}, {_NUM_PLLUS}, {l2_base}",
                f"    pllu_high.gemm {local_dim}, {ffn_dim}, 1, 2     // gate 投影",
                f"    pllu_high.gemm {local_dim}, {ffn_dim}, 1, 2     // up 投影",
                f"    pllu_high.activation \"silu\"",
                f"    pllu_high.elementwise \"mul\"                    // gate * up",
                f"    pllu_high.gemm {local_dim}, {hidden_dim}, 1, 2  // down 投影",
                f"    pllu_high.elementwise \"add\"                    // 残差",
            ]
        else:  # gelu
            # GELU: fc1 + GELU + fc2 (2 个投影, 无 elementwise mul)
            ffn_lines = [
                f"    // --- FFN sublayer (GELU) ---",
                f"    pllu_high.rms_norm {hidden_dim}, {norm_eps}, {_NUM_PLLUS}, {l2_base}",
                f"    pllu_high.gemm {local_dim}, {ffn_dim}, 1, 2     // fc1 投影 (h → 4h)",
                f"    pllu_high.activation \"gelu\"",
                f"    pllu_high.gemm {local_dim}, {hidden_dim}, 1, 2  // fc2 投影 (4h → h)",
                f"    pllu_high.elementwise \"add\"                    // 残差",
            ]

        # 拼装 IR body（每层的指令模板）
        body_lines = [
            f"    // ---- Transformer decode: {num_layers} 层 ({ffn_type.upper()}) ----",
            f"    pllu_high.layer_loop {num_layers}",
            f"",
            f"    // --- Attention sublayer ---",
            f"    pllu_high.rms_norm {hidden_dim}, {norm_eps}, {_NUM_PLLUS}, {l2_base}",
            f"    pllu_high.gemm {local_dim}, {hidden_dim}, 1, 2  // Q 投影",
            f"    pllu_high.gemm {local_dim}, {hidden_dim}, 1, 2  // K 投影",
            f"    pllu_high.gemm {local_dim}, {hidden_dim}, 1, 2  // V 投影",
            f"    pllu_high.rope {head_dim}, {rope_dim}",
            f"    pllu_high.softmax",
            f"    pllu_high.gemm {local_dim}, {hidden_dim}, 1, 2  // O 投影",
            f"    pllu_high.elementwise \"add\"                    // 残差",
            f"",
        ]
        body_lines.extend(ffn_lines)
        body_lines.extend([
            f"",
            f"    // --- 层间同步 ---",
            f"    pllu_high.barrier 0",
            f"    pllu_high.swap_buffer",
        ])

        # 最终 norm + halt
        body_lines += [
            f"",
            f"    // --- 最终 norm + 结束 ---",
            f"    pllu_high.rms_norm {hidden_dim}, {norm_eps}, {_NUM_PLLUS}, {l2_base}",
            f"    pllu_high.halt",
        ]

        body = "\n".join(body_lines)
        ir = (
            f"func.func @transformer_decode() {{\n"
            f"{body}\n"
            f"    return\n"
            f"}}"
        )
        return ir

    # ----------------------------------------------------------
    # 主入口
    # ----------------------------------------------------------

    def import_model(self) -> tuple:
        """主入口：ONNX 模型 → (PlluHigh IR 文本, CompilerModel)

        返回:
            (ir: str, model: CompilerModel)
            ir 可直接传入 compile_high_ir_to_pllu()
        """
        # step1: 推断模型配置
        header = self.detect_model_config()

        # step2: 生成 PlluHigh IR
        ir = self.generate_pllu_high_ir(header)

        # step3: 提取权重（按层组织）
        layer_weights = self.extract_weights()

        # step4: 封装为 CompilerModel（不含编译后指令，IR 阶段还不需要）
        model = CompilerModel(
            header=header,
            programs=[],        # 编译后由 compile_pipeline 填充
            cos_table=None,
            sin_table=None,
            layers=layer_weights,
        )

        return ir, model
