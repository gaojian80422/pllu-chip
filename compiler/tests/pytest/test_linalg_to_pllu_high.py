"""linalg → PlluHigh 模式匹配单元测试。"""
import pytest

# 公共辅助：解析 linalg IR 并运行 linalg_to_pllu_high，返回简单格式 IR 文本
def _run_pass(linalg_ir: str) -> str:
    from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
    from pllu_compiler.backend.ir_format import module_to_simple_high_ir
    from pllu import register_pllu_dialects
    from mlir.ir import Context, Module

    with Context() as ctx:
        ctx.allow_unregistered_dialects = True
        register_pllu_dialects(ctx)
        linalg_module = Module.parse(linalg_ir, ctx)
        pllu_high_module = linalg_to_pllu_high(linalg_module)
        return module_to_simple_high_ir(pllu_high_module)


class TestMatmulPattern:
    def test_single_matmul(self):
        """单个 linalg.matmul → pllu_high.gemm"""
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.backend.ir_format import module_to_simple_high_ir
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x64xf16>, %arg1: tensor<64x64xf16>) -> tensor<1x64xf16> {
    %init = tensor.empty() : tensor<1x64xf16>
    %0 = linalg.matmul ins(%arg0, %arg1 : tensor<1x64xf16>, tensor<64x64xf16>)
                        outs(%init : tensor<1x64xf16>) -> tensor<1x64xf16>
    return %0 : tensor<1x64xf16>
  }
}
"""
        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            linalg_module = Module.parse(linalg_ir, ctx)
            pllu_high_module = linalg_to_pllu_high(linalg_module)
            result_ir = module_to_simple_high_ir(pllu_high_module)

        assert "pllu_high.gemm" in result_ir
        assert "1, 64, 64" in result_ir

    def test_unrecognized_op_raises(self):
        """未知 op 应报错（使用 math.log 作为不支持的 body op）"""
        from pllu_compiler.passes.linalg_to_pllu_high import (
            linalg_to_pllu_high, UnmatchedLinalgOpsError,
        )
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x8xf32>) -> tensor<1x8xf32> {
    %init = tensor.empty() : tensor<1x8xf32>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%arg0 : tensor<1x8xf32>) outs(%init : tensor<1x8xf32>) {
    ^bb0(%a: f32, %out: f32):
      %r = math.log %a : f32
      linalg.yield %r : f32
    } -> tensor<1x8xf32>
    return %0 : tensor<1x8xf32>
  }
}
"""
        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            linalg_module = Module.parse(linalg_ir, ctx)
            with pytest.raises(UnmatchedLinalgOpsError):
                linalg_to_pllu_high(linalg_module)


class TestElementwisePattern:
    """linalg.generic 逐元素操作 → pllu_high.elementwise"""

    _EW_TEMPLATE = """\
module {{
  func.func @main(%arg0: tensor<1x64xf16>, %arg1: tensor<1x64xf16>) -> tensor<1x64xf16> {{
    %init = tensor.empty() : tensor<1x64xf16>
    %0 = linalg.generic {{
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    }} ins(%arg0, %arg1 : tensor<1x64xf16>, tensor<1x64xf16>)
      outs(%init : tensor<1x64xf16>) {{
    ^bb0(%a: f16, %b: f16, %c: f16):
      %r = {arith_op} %a, %b : f16
      linalg.yield %r : f16
    }} -> tensor<1x64xf16>
    return %0 : tensor<1x64xf16>
  }}
}}
"""

    def test_add(self):
        """linalg.generic with arith.addf → pllu_high.elementwise add"""
        ir = self._EW_TEMPLATE.format(arith_op="arith.addf")
        result = _run_pass(ir)
        assert "pllu_high.elementwise" in result
        assert "add" in result

    def test_mul(self):
        """linalg.generic with arith.mulf → pllu_high.elementwise mul"""
        ir = self._EW_TEMPLATE.format(arith_op="arith.mulf")
        result = _run_pass(ir)
        assert "pllu_high.elementwise" in result
        assert "mul" in result

    def test_sub(self):
        """linalg.generic with arith.subf → pllu_high.elementwise sub"""
        ir = self._EW_TEMPLATE.format(arith_op="arith.subf")
        result = _run_pass(ir)
        assert "pllu_high.elementwise" in result
        assert "sub" in result

    def test_bias_broadcast_add(self):
        """最后一维 1D 广播 add 应单独识别为 bias_add，而不是 residual add。"""
        ir = """\
module {
  func.func @main(%arg0: tensor<1x1x64xf16>, %bias: tensor<64xf16>) -> tensor<1x1x64xf16> {
    %init = tensor.empty() : tensor<1x1x64xf16>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%arg0, %bias : tensor<1x1x64xf16>, tensor<64xf16>)
      outs(%init : tensor<1x1x64xf16>) {
    ^bb0(%a: f16, %b: f16, %c: f16):
      %r = arith.addf %a, %b : f16
      linalg.yield %r : f16
    } -> tensor<1x1x64xf16>
    return %0 : tensor<1x1x64xf16>
  }
}
"""
        result = _run_pass(ir)
        assert "pllu_high.bias_add" in result
        assert "64, 1" in result
        assert 'pllu_high.elementwise "add"' not in result


class TestActivationPattern:
    """SiLU body pattern → pllu_high.activation silu"""

    def test_silu_pattern(self):
        """SiLU body (negf+exp+addf+divf+mulf) → pllu_high.activation silu"""
        # SiLU(x) = x * sigmoid(x) = x * (1 / (1 + exp(-x)))
        # 分解为: negf → exp → addf(1, exp) → divf(1, sum) → mulf(x, sigmoid)
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x64xf16>) -> tensor<1x64xf16> {
    %init = tensor.empty() : tensor<1x64xf16>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%arg0 : tensor<1x64xf16>) outs(%init : tensor<1x64xf16>) {
    ^bb0(%x: f16, %out: f16):
      %cst = arith.constant 1.0 : f16
      %neg = arith.negf %x : f16
      %exp = math.exp %neg : f16
      %sum = arith.addf %cst, %exp : f16
      %sig = arith.divf %cst, %sum : f16
      %res = arith.mulf %x, %sig : f16
      linalg.yield %res : f16
    } -> tensor<1x64xf16>
    return %0 : tensor<1x64xf16>
  }
}
"""
        result = _run_pass(linalg_ir)
        assert "pllu_high.activation" in result
        assert "silu" in result

    def test_silu_not_confused_with_elementwise(self):
        """SiLU body 不应被误匹配为 elementwise（虽然包含 mulf）"""
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x64xf16>) -> tensor<1x64xf16> {
    %init = tensor.empty() : tensor<1x64xf16>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%arg0 : tensor<1x64xf16>) outs(%init : tensor<1x64xf16>) {
    ^bb0(%x: f16, %out: f16):
      %cst = arith.constant 1.0 : f16
      %neg = arith.negf %x : f16
      %exp = math.exp %neg : f16
      %sum = arith.addf %cst, %exp : f16
      %sig = arith.divf %cst, %sum : f16
      %res = arith.mulf %x, %sig : f16
      linalg.yield %res : f16
    } -> tensor<1x64xf16>
    return %0 : tensor<1x64xf16>
  }
}
"""
        result = _run_pass(linalg_ir)
        # 应该是 activation silu，不是 elementwise
        assert "pllu_high.activation" in result
        assert "pllu_high.elementwise" not in result


# ============================================================
# 复合 pattern 匹配函数单元测试（直接测试 feature 匹配逻辑）
# ============================================================

class TestTryMatchRmsNorm:
    """_try_match_rms_norm 函数：基于 feature list 匹配 RMSNorm 序列"""

    def test_classic_3op_rmsnorm(self):
        """经典 3-op RMSNorm: x*x → reduce(addf) → rsqrt"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_rms_norm
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"math.rsqrt"}, "has_reduction": False},
        ]
        result = _try_match_rms_norm(features, 0)
        assert result == 3

    def test_4op_rmsnorm_with_gamma(self):
        """4-op RMSNorm: x*x → reduce(addf) → rsqrt → mulf(gamma)"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_rms_norm
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"math.rsqrt"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
        ]
        # rsqrt 在 index 2, 后续 mulf(gamma) 也应被消费 → 共 4 个 op
        result = _try_match_rms_norm(features, 0)
        assert result == 4

    def test_rsqrt_without_reduction_no_match(self):
        """只有 rsqrt 没有 reduction → 不匹配"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_rms_norm
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"math.rsqrt"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
        ]
        result = _try_match_rms_norm(features, 0)
        assert result is None

    def test_too_few_ops(self):
        """不足 3 个 op → 不匹配"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_rms_norm
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"math.rsqrt"}, "has_reduction": False},
        ]
        result = _try_match_rms_norm(features, 0)
        assert result is None

    def test_start_offset(self):
        """从非 0 位置开始匹配"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_rms_norm
        features = [
            {"op": None, "name": "linalg.matmul", "body_ops": set(), "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"math.rsqrt"}, "has_reduction": False},
        ]
        result = _try_match_rms_norm(features, 1)
        assert result == 3

    def test_rsqrt_plus_reduction_without_self_mul(self):
        """rsqrt + reduction（无显式 self_mul）→ 应匹配（self_mul 可能被吸收）"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_rms_norm
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf", "arith.addf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"math.rsqrt"}, "has_reduction": False},
        ]
        result = _try_match_rms_norm(features, 0)
        assert result == 3

    def test_plain_addf_prefix_not_swallowed_as_rmsnorm(self):
        """普通 residual add 不应作为 RMSNorm 起点被吞掉。"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_rms_norm
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"math.rsqrt"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
        ]
        assert _try_match_rms_norm(features, 0) is None
        assert _try_match_rms_norm(features, 1) == 4


class TestTryMatchSoftmax:
    """_try_match_softmax 函数：基于 feature list 匹配 Softmax 序列"""

    def test_classic_4op_softmax(self):
        """经典 4-op Softmax: max_reduce → sub+exp → sum_reduce → divf（全部消费）"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_softmax
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.maximumf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.subf", "math.exp"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.divf"}, "has_reduction": False},
        ]
        result = _try_match_softmax(features, 0)
        assert result == 4  # 3 核心 op + 1 trailing divf 归一化

    def test_3op_minimal_softmax(self):
        """最小 3-op Softmax: maximumf_reduce → exp → addf_reduce"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_softmax
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.maximumf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"math.exp"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": True},
        ]
        result = _try_match_softmax(features, 0)
        assert result == 3

    def test_no_maximumf_reduce_no_match(self):
        """缺少 maximumf reduction → 不匹配"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_softmax
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"math.exp"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.divf"}, "has_reduction": False},
        ]
        result = _try_match_softmax(features, 0)
        assert result is None

    def test_too_few_ops(self):
        """不足 3 个 op → 不匹配"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_softmax
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.maximumf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"math.exp"}, "has_reduction": False},
        ]
        result = _try_match_softmax(features, 0)
        assert result is None

    def test_start_offset(self):
        """从非 0 位置开始匹配"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_softmax
        features = [
            {"op": None, "name": "linalg.matmul", "body_ops": set(), "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.maximumf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"math.exp"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": True},
        ]
        result = _try_match_softmax(features, 1)
        assert result == 3


class TestCollectOpFeatures:
    """_collect_op_features 函数：从 MLIR block 提取 op 特征"""

    def test_elementwise_add_features(self):
        """linalg.generic addf → body_ops={'arith.addf'}, has_reduction=False"""
        from pllu_compiler.passes.linalg_to_pllu_high import _collect_op_features
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x64xf16>, %arg1: tensor<1x64xf16>) -> tensor<1x64xf16> {
    %init = tensor.empty() : tensor<1x64xf16>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%arg0, %arg1 : tensor<1x64xf16>, tensor<1x64xf16>)
      outs(%init : tensor<1x64xf16>) {
    ^bb0(%a: f16, %b: f16, %c: f16):
      %r = arith.addf %a, %b : f16
      linalg.yield %r : f16
    } -> tensor<1x64xf16>
    return %0 : tensor<1x64xf16>
  }
}
"""
        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            m = Module.parse(linalg_ir, ctx)
            func_op = None
            for op in m.body.operations:
                if op.operation.name == "func.func":
                    func_op = op
                    break
            block = func_op.regions[0].blocks[0]
            features = _collect_op_features(block)

        # 应只有 1 个特征（linalg.generic），tensor.empty 和 func.return 被过滤
        assert len(features) == 1
        f = features[0]
        assert f["name"] == "linalg.generic"
        assert "arith.addf" in f["body_ops"]
        assert f["has_reduction"] is False

    def test_matmul_features(self):
        """linalg.matmul → name='linalg.matmul', body_ops 为空（非 generic）"""
        from pllu_compiler.passes.linalg_to_pllu_high import _collect_op_features
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x64xf16>, %arg1: tensor<64x64xf16>) -> tensor<1x64xf16> {
    %init = tensor.empty() : tensor<1x64xf16>
    %0 = linalg.matmul ins(%arg0, %arg1 : tensor<1x64xf16>, tensor<64x64xf16>)
                        outs(%init : tensor<1x64xf16>) -> tensor<1x64xf16>
    return %0 : tensor<1x64xf16>
  }
}
"""
        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            m = Module.parse(linalg_ir, ctx)
            func_op = None
            for op in m.body.operations:
                if op.operation.name == "func.func":
                    func_op = op
                    break
            block = func_op.regions[0].blocks[0]
            features = _collect_op_features(block)

        assert len(features) == 1
        assert features[0]["name"] == "linalg.matmul"


class TestRmsNormIR:
    """完整 IR 级别 RMSNorm 测试（linalg IR → pllu_high.rms_norm）"""

    def test_rmsnorm_sequence(self):
        """3-op RMSNorm linalg 序列 → pllu_high.rms_norm"""
        # RMSNorm(x) = x * rsqrt(mean(x²) + eps)
        # Op 1: x*x （逐元素平方）
        # Op 2: reduce sum （求和/均值）
        # Op 3: rsqrt  （含 eps 的逆平方根）
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x256xf16>) -> tensor<1x256xf16> {
    %init_sq = tensor.empty() : tensor<1x256xf16>
    %sq = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%arg0 : tensor<1x256xf16>) outs(%init_sq : tensor<1x256xf16>) {
    ^bb0(%x: f16, %out: f16):
      %r = arith.mulf %x, %x : f16
      linalg.yield %r : f16
    } -> tensor<1x256xf16>

    %cst = arith.constant dense<0.0> : tensor<1xf16>
    %reduce_init = tensor.empty() : tensor<1xf16>
    %sum = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0)>],
      iterator_types = ["parallel", "reduction"]
    } ins(%sq : tensor<1x256xf16>) outs(%cst : tensor<1xf16>) {
    ^bb0(%a: f16, %acc: f16):
      %s = arith.addf %a, %acc : f16
      linalg.yield %s : f16
    } -> tensor<1xf16>

    %init_out = tensor.empty() : tensor<1x256xf16>
    %rsqrt_out = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%sum : tensor<1xf16>) outs(%init_out : tensor<1x256xf16>) {
    ^bb0(%v: f16, %out: f16):
      %r = math.rsqrt %v : f16
      linalg.yield %r : f16
    } -> tensor<1x256xf16>

    return %rsqrt_out : tensor<1x256xf16>
  }
}
"""
        result = _run_pass(linalg_ir)
        assert "pllu_high.rms_norm" in result
        assert "256" in result  # hidden_dim = 256


class TestSoftmaxIR:
    """完整 IR 级别 Softmax 测试（linalg IR → pllu_high.softmax）"""

    def test_softmax_sequence(self):
        """4-op Softmax linalg 序列 → pllu_high.softmax"""
        # Softmax(x) = exp(x - max(x)) / sum(exp(x - max(x)))
        # Op 1: reduce max
        # Op 2: sub + exp
        # Op 3: reduce sum
        # Op 4: div
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x64xf16>) -> tensor<1x64xf16> {
    %cst_neg_inf = arith.constant dense<0xFC00> : tensor<1xf16>
    %max_val = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0)>],
      iterator_types = ["parallel", "reduction"]
    } ins(%arg0 : tensor<1x64xf16>) outs(%cst_neg_inf : tensor<1xf16>) {
    ^bb0(%a: f16, %acc: f16):
      %m = arith.maximumf %a, %acc : f16
      linalg.yield %m : f16
    } -> tensor<1xf16>

    %init_exp = tensor.empty() : tensor<1x64xf16>
    %exp_val = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%arg0, %max_val : tensor<1x64xf16>, tensor<1xf16>)
      outs(%init_exp : tensor<1x64xf16>) {
    ^bb0(%x: f16, %mx: f16, %out: f16):
      %diff = arith.subf %x, %mx : f16
      %e = math.exp %diff : f16
      linalg.yield %e : f16
    } -> tensor<1x64xf16>

    %cst_zero = arith.constant dense<0.0> : tensor<1xf16>
    %sum_val = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0)>],
      iterator_types = ["parallel", "reduction"]
    } ins(%exp_val : tensor<1x64xf16>) outs(%cst_zero : tensor<1xf16>) {
    ^bb0(%a: f16, %acc: f16):
      %s = arith.addf %a, %acc : f16
      linalg.yield %s : f16
    } -> tensor<1xf16>

    %init_div = tensor.empty() : tensor<1x64xf16>
    %result = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%exp_val, %sum_val : tensor<1x64xf16>, tensor<1xf16>)
      outs(%init_div : tensor<1x64xf16>) {
    ^bb0(%e: f16, %s: f16, %out: f16):
      %d = arith.divf %e, %s : f16
      linalg.yield %d : f16
    } -> tensor<1x64xf16>

    return %result : tensor<1x64xf16>
  }
}
"""
        result = _run_pass(linalg_ir)
        assert "pllu_high.softmax" in result


class TestMixedSequence:
    """混合序列：matmul + rms_norm + matmul + softmax → 正确识别全部"""

    def test_matmul_rmsnorm_matmul(self):
        """matmul → rms_norm → matmul 混合序列"""
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x256xf16>, %w1: tensor<256x256xf16>, %w2: tensor<256x256xf16>) -> tensor<1x256xf16> {
    %init1 = tensor.empty() : tensor<1x256xf16>
    %mm1 = linalg.matmul ins(%arg0, %w1 : tensor<1x256xf16>, tensor<256x256xf16>)
                          outs(%init1 : tensor<1x256xf16>) -> tensor<1x256xf16>

    %init_sq = tensor.empty() : tensor<1x256xf16>
    %sq = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%mm1 : tensor<1x256xf16>) outs(%init_sq : tensor<1x256xf16>) {
    ^bb0(%x: f16, %out: f16):
      %r = arith.mulf %x, %x : f16
      linalg.yield %r : f16
    } -> tensor<1x256xf16>

    %cst0 = arith.constant dense<0.0> : tensor<1xf16>
    %sum = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0)>],
      iterator_types = ["parallel", "reduction"]
    } ins(%sq : tensor<1x256xf16>) outs(%cst0 : tensor<1xf16>) {
    ^bb0(%a: f16, %acc: f16):
      %s = arith.addf %a, %acc : f16
      linalg.yield %s : f16
    } -> tensor<1xf16>

    %init_rsqrt = tensor.empty() : tensor<1x256xf16>
    %normed = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%sum : tensor<1xf16>) outs(%init_rsqrt : tensor<1x256xf16>) {
    ^bb0(%v: f16, %out: f16):
      %r = math.rsqrt %v : f16
      linalg.yield %r : f16
    } -> tensor<1x256xf16>

    %init2 = tensor.empty() : tensor<1x256xf16>
    %mm2 = linalg.matmul ins(%normed, %w2 : tensor<1x256xf16>, tensor<256x256xf16>)
                          outs(%init2 : tensor<1x256xf16>) -> tensor<1x256xf16>

    return %mm2 : tensor<1x256xf16>
  }
}
"""
        result = _run_pass(linalg_ir)
        lines = result.strip().split("\n")
        op_names = [l.split()[0] for l in lines if l.strip()]
        assert op_names == [
            "pllu_high.gemm",
            "pllu_high.rms_norm",
            "pllu_high.gemm",
            "pllu_high.halt",
        ]


# ============================================================
# batch_matmul 测试
# ============================================================

class TestBatchMatmulPattern:
    """linalg.batch_matmul（torch-mlir 3D tensor）→ pllu_high.gemm"""

    def test_batch_matmul(self):
        """linalg.batch_matmul [1,4,64] × [1,64,64] → pllu_high.gemm"""
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x4x64xf32>, %arg1: tensor<1x64x64xf32>) -> tensor<1x4x64xf32> {
    %cst = arith.constant 0.000000e+00 : f32
    %init = tensor.empty() : tensor<1x4x64xf32>
    %0 = linalg.fill ins(%cst : f32) outs(%init : tensor<1x4x64xf32>) -> tensor<1x4x64xf32>
    %1 = linalg.batch_matmul ins(%arg0, %arg1 : tensor<1x4x64xf32>, tensor<1x64x64xf32>)
                              outs(%0 : tensor<1x4x64xf32>) -> tensor<1x4x64xf32>
    return %1 : tensor<1x4x64xf32>
  }
}
"""
        result = _run_pass(linalg_ir)
        assert "pllu_high.gemm" in result
        # M=4, K=64, N=64
        assert "4, 64, 64" in result


# ============================================================
# broadcast/identity generic 测试
# ============================================================

class TestBroadcastGeneric:
    """torch-mlir 产生的 broadcast identity generic 应被静默跳过"""

    def test_broadcast_skipped(self):
        """broadcast generic（body 只有 yield）不应报错"""
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<64x64xf32>) -> tensor<1x64x64xf32> {
    %init = tensor.empty() : tensor<1x64x64xf32>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%arg0 : tensor<64x64xf32>) outs(%init : tensor<1x64x64xf32>) {
    ^bb0(%in: f32, %out: f32):
      linalg.yield %in : f32
    } -> tensor<1x64x64xf32>
    return %0 : tensor<1x64x64xf32>
  }
}
"""
        # 应不报错，broadcast 被跳过，只有 halt
        result = _run_pass(linalg_ir)
        assert "pllu_high.halt" in result
        assert "pllu_high.gemm" not in result


# ============================================================
# divf generic 测试
# ============================================================

class TestDivfGeneric:
    """单独的 divf generic → pllu_high.elementwise div"""

    def test_divf_to_elementwise(self):
        """linalg.generic with arith.divf → pllu_high.elementwise div"""
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x4x4x4xf32>) -> tensor<1x4x4x4xf32> {
    %cst = arith.constant 4.000000e+00 : f32
    %init = tensor.empty() : tensor<1x4x4x4xf32>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2, d3) -> (d0, d1, d2, d3)>,
                       affine_map<(d0, d1, d2, d3) -> (d0, d1, d2, d3)>],
      iterator_types = ["parallel", "parallel", "parallel", "parallel"]
    } ins(%arg0 : tensor<1x4x4x4xf32>) outs(%init : tensor<1x4x4x4xf32>) {
    ^bb0(%in: f32, %out: f32):
      %d = arith.divf %in, %cst : f32
      linalg.yield %d : f32
    } -> tensor<1x4x4x4xf32>
    return %0 : tensor<1x4x4x4xf32>
  }
}
"""
        result = _run_pass(linalg_ir)
        assert "pllu_high.elementwise" in result
        assert "div" in result


# ============================================================
# SiLU 2-op pattern 测试（torch-mlir 风格）
# ============================================================

class TestSilu2OpPattern:
    """torch-mlir SiLU 拆分为 sigmoid(generic) + mulf(generic)"""

    def test_silu_2op_feature_match(self):
        """sigmoid + mulf 两个特征 → 被 _try_match_silu_2op 匹配"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_silu_2op
        features = [
            {
                "op": None, "name": "linalg.generic",
                "body_ops": {"arith.negf", "math.exp", "arith.addf", "arith.divf"},
                "has_reduction": False,
            },
            {
                "op": None, "name": "linalg.generic",
                "body_ops": {"arith.mulf"},
                "has_reduction": False,
            },
        ]
        result = _try_match_silu_2op(features, 0)
        assert result == 2

    def test_silu_2op_ir(self):
        """torch-mlir 风格 SiLU IR（sigmoid + mul）→ pllu_high.activation silu"""
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x4x256xf32>) -> tensor<1x4x256xf32> {
    %cst = arith.constant 1.000000e+00 : f32
    %init = tensor.empty() : tensor<1x4x256xf32>
    %sigmoid = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%arg0 : tensor<1x4x256xf32>) outs(%init : tensor<1x4x256xf32>) {
    ^bb0(%in: f32, %out: f32):
      %neg = arith.negf %in : f32
      %exp = math.exp %neg : f32
      %sum = arith.addf %exp, %cst : f32
      %sig = arith.divf %cst, %sum : f32
      linalg.yield %sig : f32
    } -> tensor<1x4x256xf32>
    %result = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%sigmoid, %arg0 : tensor<1x4x256xf32>, tensor<1x4x256xf32>)
      outs(%init : tensor<1x4x256xf32>) {
    ^bb0(%s: f32, %x: f32, %out: f32):
      %r = arith.mulf %s, %x : f32
      linalg.yield %r : f32
    } -> tensor<1x4x256xf32>
    return %result : tensor<1x4x256xf32>
  }
}
"""
        result = _run_pass(linalg_ir)
        assert "pllu_high.activation" in result
        assert "silu" in result


# ============================================================
# RoPE pattern 测试
# ============================================================

class TestRopePattern:
    """RoPE feature matching"""

    def test_rope_feature_match(self):
        """4 mulf + 1 subf + 1 addf → _try_match_rope"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_rope
        # 模拟 torch-mlir RoPE: mulf, mulf, subf, mulf, mulf, addf
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.subf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": False},
        ]
        # 需要 mock op.results[0].type
        class FakeType:
            def __str__(self):
                return "tensor<1x4x32xf32>"
        class FakeResult:
            def __init__(self):
                self.type = FakeType()
        class FakeOp:
            def __init__(self):
                self.results = [FakeResult()]
        features[0]["op"] = FakeOp()
        result = _try_match_rope(features, 0)
        assert result is not None
        length, params = result
        assert length == 6
        assert params["head_dim"] == 64  # 32 * 2

    def test_rope_too_few_mulf(self):
        """只有 2 个 mulf + subf + addf → 不匹配"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_rope
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.subf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": False},
        ]
        features[0]["op"] = None
        result = _try_match_rope(features, 0)
        assert result is None

    def test_rope_interrupted_by_reduction(self):
        """mulf 序列被 reduction 中断 → 不匹配"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_rope
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.subf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": False},
        ]
        features[0]["op"] = None
        result = _try_match_rope(features, 0)
        assert result is None


class TestRopeIR:
    """完整 IR 级别 RoPE 测试"""

    def test_rope_sequence(self):
        """torch-mlir 风格 RoPE IR → pllu_high.rope"""
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<4x32xf32>, %arg1: tensor<4x32xf32>,
                   %arg2: tensor<1x4x64xf32>) -> tensor<1x4x64xf32> {
    %slice1 = tensor.extract_slice %arg2[0, 0, 0] [1, 4, 32] [1, 1, 1]
      : tensor<1x4x64xf32> to tensor<1x4x32xf32>
    %slice2 = tensor.extract_slice %arg2[0, 0, 32] [1, 4, 32] [1, 1, 1]
      : tensor<1x4x64xf32> to tensor<1x4x32xf32>
    %init = tensor.empty() : tensor<1x4x32xf32>

    %m1 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%slice1, %arg0 : tensor<1x4x32xf32>, tensor<4x32xf32>)
      outs(%init : tensor<1x4x32xf32>) {
    ^bb0(%in: f32, %cos: f32, %out: f32):
      %r = arith.mulf %in, %cos : f32
      linalg.yield %r : f32
    } -> tensor<1x4x32xf32>

    %m2 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%slice2, %arg1 : tensor<1x4x32xf32>, tensor<4x32xf32>)
      outs(%init : tensor<1x4x32xf32>) {
    ^bb0(%in: f32, %sin: f32, %out: f32):
      %r = arith.mulf %in, %sin : f32
      linalg.yield %r : f32
    } -> tensor<1x4x32xf32>

    %sub = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%m1, %m2 : tensor<1x4x32xf32>, tensor<1x4x32xf32>)
      outs(%init : tensor<1x4x32xf32>) {
    ^bb0(%a: f32, %b: f32, %out: f32):
      %r = arith.subf %a, %b : f32
      linalg.yield %r : f32
    } -> tensor<1x4x32xf32>

    %m3 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%slice2, %arg0 : tensor<1x4x32xf32>, tensor<4x32xf32>)
      outs(%init : tensor<1x4x32xf32>) {
    ^bb0(%in: f32, %cos: f32, %out: f32):
      %r = arith.mulf %in, %cos : f32
      linalg.yield %r : f32
    } -> tensor<1x4x32xf32>

    %m4 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%slice1, %arg1 : tensor<1x4x32xf32>, tensor<4x32xf32>)
      outs(%init : tensor<1x4x32xf32>) {
    ^bb0(%in: f32, %sin: f32, %out: f32):
      %r = arith.mulf %in, %sin : f32
      linalg.yield %r : f32
    } -> tensor<1x4x32xf32>

    %add = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%m3, %m4 : tensor<1x4x32xf32>, tensor<1x4x32xf32>)
      outs(%init : tensor<1x4x32xf32>) {
    ^bb0(%a: f32, %b: f32, %out: f32):
      %r = arith.addf %a, %b : f32
      linalg.yield %r : f32
    } -> tensor<1x4x32xf32>

    %concat = tensor.concat dim(2) %sub, %add
      : (tensor<1x4x32xf32>, tensor<1x4x32xf32>) -> tensor<1x4x64xf32>
    return %concat : tensor<1x4x64xf32>
  }
}
"""
        result = _run_pass(linalg_ir)
        assert "pllu_high.rope" in result
        assert "64" in result  # head_dim


# ============================================================
# torch-mlir 风格 RMSNorm 测试（6-op：含 divf 和 gamma）
# ============================================================

class TestTorchMlirRmsNorm:
    """torch-mlir 产出的 RMSNorm 6-op 序列"""

    def test_rmsnorm_6op_with_divf_and_gamma(self):
        """6-op RMSNorm: x*x → reduce → divf(mean) → rsqrt → mulf(x*rsqrt) → mulf(gamma)"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_rms_norm
        features = [
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.addf"}, "has_reduction": True},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.divf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"math.rsqrt"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
            {"op": None, "name": "linalg.generic", "body_ops": {"arith.mulf"}, "has_reduction": False},
        ]
        result = _try_match_rms_norm(features, 0)
        assert result == 6  # 消费全部 6 个 op

    def test_rmsnorm_6op_ir(self):
        """torch-mlir 风格 RMSNorm IR（含 divf 和 gamma）→ pllu_high.rms_norm"""
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x4x64xf32>, %gamma: tensor<64xf32>) -> tensor<1x4x64xf32> {
    %cst_zero = arith.constant 0.000000e+00 : f32
    %cst_dim = arith.constant 6.400000e+01 : f32
    %init = tensor.empty() : tensor<1x4x64xf32>
    %sq = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%arg0, %arg0 : tensor<1x4x64xf32>, tensor<1x4x64xf32>)
      outs(%init : tensor<1x4x64xf32>) {
    ^bb0(%in: f32, %in2: f32, %out: f32):
      %r = arith.mulf %in, %in2 : f32
      linalg.yield %r : f32
    } -> tensor<1x4x64xf32>

    %reduce_init = tensor.empty() : tensor<1x4x1xf32>
    %fill = linalg.fill ins(%cst_zero : f32) outs(%reduce_init : tensor<1x4x1xf32>) -> tensor<1x4x1xf32>
    %sum = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, 0)>],
      iterator_types = ["parallel", "parallel", "reduction"]
    } ins(%sq : tensor<1x4x64xf32>) outs(%fill : tensor<1x4x1xf32>) {
    ^bb0(%in: f32, %out: f32):
      %r = arith.addf %in, %out : f32
      linalg.yield %r : f32
    } -> tensor<1x4x1xf32>

    %mean_init = tensor.empty() : tensor<1x4x1xf32>
    %mean = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%sum : tensor<1x4x1xf32>) outs(%mean_init : tensor<1x4x1xf32>) {
    ^bb0(%in: f32, %out: f32):
      %r = arith.divf %in, %cst_dim : f32
      linalg.yield %r : f32
    } -> tensor<1x4x1xf32>

    %rsqrt_out = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%mean : tensor<1x4x1xf32>) outs(%mean_init : tensor<1x4x1xf32>) {
    ^bb0(%in: f32, %out: f32):
      %r = math.rsqrt %in : f32
      linalg.yield %r : f32
    } -> tensor<1x4x1xf32>

    %normed = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, 0)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%arg0, %rsqrt_out : tensor<1x4x64xf32>, tensor<1x4x1xf32>)
      outs(%init : tensor<1x4x64xf32>) {
    ^bb0(%in: f32, %rs: f32, %out: f32):
      %r = arith.mulf %in, %rs : f32
      linalg.yield %r : f32
    } -> tensor<1x4x64xf32>

    %result = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%normed, %gamma : tensor<1x4x64xf32>, tensor<64xf32>)
      outs(%init : tensor<1x4x64xf32>) {
    ^bb0(%in: f32, %g: f32, %out: f32):
      %r = arith.mulf %in, %g : f32
      linalg.yield %r : f32
    } -> tensor<1x4x64xf32>

    return %result : tensor<1x4x64xf32>
  }
}
"""
        result = _run_pass(linalg_ir)
        assert "pllu_high.rms_norm" in result
        assert "64" in result

    def test_rmsnorm_truncf_then_gamma_mul(self):
        """x*rsqrt 后插入 truncf，再乘 gamma 时仍应整体匹配为 rms_norm。"""
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x4x64xf32>, %gamma: tensor<64xf16>) -> tensor<1x4x64xf16> {
    %cst_zero = arith.constant 0.000000e+00 : f32
    %cst_dim = arith.constant 6.400000e+01 : f32
    %init = tensor.empty() : tensor<1x4x64xf32>
    %init_f16 = tensor.empty() : tensor<1x4x64xf16>
    %sq = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%arg0, %arg0 : tensor<1x4x64xf32>, tensor<1x4x64xf32>)
      outs(%init : tensor<1x4x64xf32>) {
    ^bb0(%in: f32, %in2: f32, %out: f32):
      %r = arith.mulf %in, %in2 : f32
      linalg.yield %r : f32
    } -> tensor<1x4x64xf32>

    %reduce_init = tensor.empty() : tensor<1x4x1xf32>
    %fill = linalg.fill ins(%cst_zero : f32) outs(%reduce_init : tensor<1x4x1xf32>) -> tensor<1x4x1xf32>
    %sum = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, 0)>],
      iterator_types = ["parallel", "parallel", "reduction"]
    } ins(%sq : tensor<1x4x64xf32>) outs(%fill : tensor<1x4x1xf32>) {
    ^bb0(%in: f32, %out: f32):
      %r = arith.addf %in, %out : f32
      linalg.yield %r : f32
    } -> tensor<1x4x1xf32>

    %mean_init = tensor.empty() : tensor<1x4x1xf32>
    %mean = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%sum : tensor<1x4x1xf32>) outs(%mean_init : tensor<1x4x1xf32>) {
    ^bb0(%in: f32, %out: f32):
      %r = arith.divf %in, %cst_dim : f32
      linalg.yield %r : f32
    } -> tensor<1x4x1xf32>

    %rsqrt_out = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%mean : tensor<1x4x1xf32>) outs(%mean_init : tensor<1x4x1xf32>) {
    ^bb0(%in: f32, %out: f32):
      %r = math.rsqrt %in : f32
      linalg.yield %r : f32
    } -> tensor<1x4x1xf32>

    %normed = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, 0)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%arg0, %rsqrt_out : tensor<1x4x64xf32>, tensor<1x4x1xf32>)
      outs(%init : tensor<1x4x64xf32>) {
    ^bb0(%in: f32, %rs: f32, %out: f32):
      %r = arith.mulf %in, %rs : f32
      linalg.yield %r : f32
    } -> tensor<1x4x64xf32>

    %normed_f16 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%normed : tensor<1x4x64xf32>) outs(%init_f16 : tensor<1x4x64xf16>) {
    ^bb0(%in: f32, %out: f16):
      %r = arith.truncf %in : f32 to f16
      linalg.yield %r : f16
    } -> tensor<1x4x64xf16>

    %result = linalg.generic {
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    } ins(%normed_f16, %gamma : tensor<1x4x64xf16>, tensor<64xf16>)
      outs(%init_f16 : tensor<1x4x64xf16>) {
    ^bb0(%in: f16, %g: f16, %out: f16):
      %r = arith.mulf %in, %g : f16
      linalg.yield %r : f16
    } -> tensor<1x4x64xf16>

    return %result : tensor<1x4x64xf16>
  }
}
"""
        result = _run_pass(linalg_ir)
        assert result.count("pllu_high.rms_norm") == 1
        assert 'pllu_high.elementwise "mul"' not in result


# ============================================================
# torch-mlir 风格 Softmax 测试（含 argmax tracking）
# ============================================================

class TestTorchMlirSoftmax:
    """torch-mlir Softmax 含 linalg.index / arith.select 追踪 argmax"""

    def test_softmax_with_argmax_tracking(self):
        """torch-mlir softmax max reduce 含 argmax → 仍被 softmax 匹配"""
        from pllu_compiler.passes.linalg_to_pllu_high import _try_match_softmax
        features = [
            # max reduce 含 argmax（maximumf + cmpf + select + index_cast）
            {
                "op": None, "name": "linalg.generic",
                "body_ops": {"arith.maximumf", "arith.cmpf", "arith.select",
                             "arith.index_cast", "linalg.index"},
                "has_reduction": True,
            },
            # subf
            {
                "op": None, "name": "linalg.generic",
                "body_ops": {"arith.subf"},
                "has_reduction": False,
            },
            # exp
            {
                "op": None, "name": "linalg.generic",
                "body_ops": {"math.exp"},
                "has_reduction": False,
            },
            # sum reduce
            {
                "op": None, "name": "linalg.generic",
                "body_ops": {"arith.addf"},
                "has_reduction": True,
            },
            # divf normalize
            {
                "op": None, "name": "linalg.generic",
                "body_ops": {"arith.divf"},
                "has_reduction": False,
            },
        ]
        result = _try_match_softmax(features, 0)
        assert result == 5  # 4 核心 + 1 divf


# ============================================================
# _PASSTHROUGH_OPS 测试
# ============================================================

class TestPassthroughOps:
    """验证新增的 passthrough ops 不会引发 UnmatchedLinalgOpsError"""

    def test_fill_transpose_expand_collapse(self):
        """linalg.fill, linalg.transpose, expand_shape, collapse_shape 都被跳过"""
        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x64xf32>, %arg1: tensor<64x64xf32>) -> tensor<1x64xf32> {
    %cst = arith.constant 0.000000e+00 : f32
    %0 = tensor.empty() : tensor<64x64xf32>
    %transposed = linalg.transpose ins(%arg1 : tensor<64x64xf32>)
                                    outs(%0 : tensor<64x64xf32>)
                                    permutation = [1, 0]
    %init = tensor.empty() : tensor<1x64xf32>
    %1 = linalg.fill ins(%cst : f32) outs(%init : tensor<1x64xf32>) -> tensor<1x64xf32>
    %2 = linalg.matmul ins(%arg0, %transposed : tensor<1x64xf32>, tensor<64x64xf32>)
                        outs(%1 : tensor<1x64xf32>) -> tensor<1x64xf32>
    return %2 : tensor<1x64xf32>
  }
}
"""
        result = _run_pass(linalg_ir)
        assert "pllu_high.gemm" in result


# ============================================================
# torch-mlir 集成测试（需要 torch-mlir 环境）
# ============================================================

def _has_torch_mlir():
    try:
        import torch_mlir
        return True
    except ImportError:
        return False


@pytest.mark.skipif(not _has_torch_mlir(), reason="torch-mlir not installed")
class TestTorchMlirIntegration:
    """使用真实 torch-mlir 导出的 linalg IR 进行端到端测试"""

    def test_linear_model(self):
        """torch-mlir Linear → linalg → PlluHigh gemm"""
        import torch
        from torch_mlir.fx import export_and_import
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.backend.ir_format import module_to_simple_high_ir
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        model = torch.nn.Linear(64, 64, bias=False).eval()
        x = torch.randn(1, 64)
        linalg_module = export_and_import(model, x, output_type="linalg-on-tensors")

        ir_text = str(linalg_module)
        # 截取 IR 主体（去掉 dialect_resources 大量权重数据）
        idx = ir_text.find("{-#")
        if idx > 0:
            ir_text = ir_text[:idx].rstrip() + "\n"

        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            m = Module.parse(ir_text, ctx)
            result = linalg_to_pllu_high(m)
            result_ir = module_to_simple_high_ir(result)

        assert "pllu_high.gemm" in result_ir

    def test_rmsnorm_linear_model(self):
        """torch-mlir RMSNorm+Linear → linalg → PlluHigh rms_norm + gemm"""
        import torch
        from torch_mlir.fx import export_and_import
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.backend.ir_format import module_to_simple_high_ir
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        class TinyModel(torch.nn.Module):
            def __init__(self):
                super().__init__()
                self.norm = torch.nn.RMSNorm(64)
                self.linear = torch.nn.Linear(64, 64, bias=False)
            def forward(self, x):
                return self.linear(self.norm(x))

        model = TinyModel().eval()
        x = torch.randn(1, 64)
        linalg_module = export_and_import(model, x, output_type="linalg-on-tensors")

        ir_text = str(linalg_module)
        idx = ir_text.find("{-#")
        if idx > 0:
            ir_text = ir_text[:idx].rstrip() + "\n"

        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            m = Module.parse(ir_text, ctx)
            result = linalg_to_pllu_high(m)
            result_ir = module_to_simple_high_ir(result)

        assert "pllu_high.rms_norm" in result_ir
        assert "pllu_high.gemm" in result_ir

    def test_softmax_model(self):
        """torch-mlir Softmax → linalg → PlluHigh softmax"""
        import torch
        import torch.nn.functional as F
        from torch_mlir.fx import export_and_import
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.backend.ir_format import module_to_simple_high_ir
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        class SoftmaxModel(torch.nn.Module):
            def forward(self, x):
                return F.softmax(x, dim=-1)

        model = SoftmaxModel().eval()
        x = torch.randn(1, 8, 64)
        linalg_module = export_and_import(model, x, output_type="linalg-on-tensors")

        ir_text = str(linalg_module)
        idx = ir_text.find("{-#")
        if idx > 0:
            ir_text = ir_text[:idx].rstrip() + "\n"

        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            m = Module.parse(ir_text, ctx)
            result = linalg_to_pllu_high(m)
            result_ir = module_to_simple_high_ir(result)

        assert "pllu_high.softmax" in result_ir

    def test_rope_model(self):
        """torch-mlir RoPE → linalg → PlluHigh rope"""
        import torch
        from torch_mlir.fx import export_and_import
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.backend.ir_format import module_to_simple_high_ir
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        class RoPEModel(torch.nn.Module):
            def __init__(self):
                super().__init__()
                dim = 64
                seq_len = 4
                freqs = 1.0 / (10000 ** (torch.arange(0, dim, 2).float() / dim))
                t = torch.arange(seq_len).float()
                freqs = torch.outer(t, freqs)
                self.register_buffer("cos_cached", freqs.cos())
                self.register_buffer("sin_cached", freqs.sin())

            def forward(self, x):
                x1 = x[..., :32]
                x2 = x[..., 32:]
                cos = self.cos_cached
                sin = self.sin_cached
                out1 = x1 * cos - x2 * sin
                out2 = x2 * cos + x1 * sin
                return torch.cat([out1, out2], dim=-1)

        model = RoPEModel().eval()
        x = torch.randn(1, 4, 64)
        linalg_module = export_and_import(model, x, output_type="linalg-on-tensors")

        ir_text = str(linalg_module)
        idx = ir_text.find("{-#")
        if idx > 0:
            ir_text = ir_text[:idx].rstrip() + "\n"

        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            m = Module.parse(ir_text, ctx)
            result = linalg_to_pllu_high(m)
            result_ir = module_to_simple_high_ir(result)

        assert "pllu_high.rope" in result_ir


class TestPrecisionCastPassthrough:
    """精度转换（truncf/extf）应被静默跳过，不生成 PlluHigh op。"""

    def test_truncf_passthrough(self):
        """arith.truncf (f32→f16) 应被跳过"""
        ir = _run_pass("""\
module {
  func.func @main(%arg0: tensor<1x8xf32>) -> tensor<1x8xf16> {
    %init = tensor.empty() : tensor<1x8xf16>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%arg0 : tensor<1x8xf32>) outs(%init : tensor<1x8xf16>) {
    ^bb0(%a: f32, %out: f16):
      %r = arith.truncf %a : f32 to f16
      linalg.yield %r : f16
    } -> tensor<1x8xf16>
    return %0 : tensor<1x8xf16>
  }
}
""")
        # truncf 被跳过，只应有 halt
        assert "pllu_high.halt" in ir
        assert "pllu_high.gemm" not in ir
        assert "pllu_high.elementwise" not in ir

    def test_extf_passthrough(self):
        """arith.extf (f16→f32) 应被跳过"""
        ir = _run_pass("""\
module {
  func.func @main(%arg0: tensor<1x8xf16>) -> tensor<1x8xf32> {
    %init = tensor.empty() : tensor<1x8xf32>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%arg0 : tensor<1x8xf16>) outs(%init : tensor<1x8xf32>) {
    ^bb0(%a: f16, %out: f32):
      %r = arith.extf %a : f16 to f32
      linalg.yield %r : f32
    } -> tensor<1x8xf32>
    return %0 : tensor<1x8xf32>
  }
}
""")
        assert "pllu_high.halt" in ir
        assert "pllu_high.gemm" not in ir
        assert "pllu_high.elementwise" not in ir

    def test_truncf_between_matmuls(self):
        """matmul + truncf + matmul → 两个 gemm，truncf 被跳过"""
        ir = _run_pass("""\
module {
  func.func @main(%arg0: tensor<1x8xf32>, %w1: tensor<8x8xf16>,
                   %w2: tensor<8x8xf16>) -> tensor<1x8xf16> {
    %init0 = tensor.empty() : tensor<1x8xf32>
    %m1 = linalg.matmul ins(%arg0, %w1 : tensor<1x8xf32>, tensor<8x8xf16>)
                         outs(%init0 : tensor<1x8xf32>) -> tensor<1x8xf32>
    %init_cast = tensor.empty() : tensor<1x8xf16>
    %cast = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%m1 : tensor<1x8xf32>) outs(%init_cast : tensor<1x8xf16>) {
    ^bb0(%a: f32, %out: f16):
      %r = arith.truncf %a : f32 to f16
      linalg.yield %r : f16
    } -> tensor<1x8xf16>
    %init1 = tensor.empty() : tensor<1x8xf16>
    %m2 = linalg.matmul ins(%cast, %w2 : tensor<1x8xf16>, tensor<8x8xf16>)
                         outs(%init1 : tensor<1x8xf16>) -> tensor<1x8xf16>
    return %m2 : tensor<1x8xf16>
  }
}
""")
        assert ir.count("pllu_high.gemm") == 2


class TestPrecomputePassthrough:
    """主机预计算 op（cos/sin/fpowi）应被跳过。"""

    def test_cos_passthrough(self):
        """math.cos 应被跳过（RoPE 预计算）"""
        ir = _run_pass("""\
module {
  func.func @main(%arg0: tensor<1x64xf32>) -> tensor<1x64xf32> {
    %init = tensor.empty() : tensor<1x64xf32>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%arg0 : tensor<1x64xf32>) outs(%init : tensor<1x64xf32>) {
    ^bb0(%a: f32, %out: f32):
      %r = math.cos %a : f32
      linalg.yield %r : f32
    } -> tensor<1x64xf32>
    return %0 : tensor<1x64xf32>
  }
}
""")
        assert "pllu_high.halt" in ir
        assert "pllu_high.elementwise" not in ir

    def test_sin_passthrough(self):
        """math.sin 应被跳过（RoPE 预计算）"""
        ir = _run_pass("""\
module {
  func.func @main(%arg0: tensor<1x64xf32>) -> tensor<1x64xf32> {
    %init = tensor.empty() : tensor<1x64xf32>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%arg0 : tensor<1x64xf32>) outs(%init : tensor<1x64xf32>) {
    ^bb0(%a: f32, %out: f32):
      %r = math.sin %a : f32
      linalg.yield %r : f32
    } -> tensor<1x64xf32>
    return %0 : tensor<1x64xf32>
  }
}
""")
        assert "pllu_high.halt" in ir
        assert "pllu_high.elementwise" not in ir

    def test_fpowi_passthrough(self):
        """math.fpowi 应被跳过（RMSNorm x^2 被复合 op 吸收）"""
        ir = _run_pass("""\
module {
  func.func @main(%arg0: tensor<1x8xf32>) -> tensor<1x8xf32> {
    %init = tensor.empty() : tensor<1x8xf32>
    %c2 = arith.constant 2 : i64
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%arg0 : tensor<1x8xf32>) outs(%init : tensor<1x8xf32>) {
    ^bb0(%a: f32, %out: f32):
      %r = math.fpowi %a, %c2 : f32, i64
      linalg.yield %r : f32
    } -> tensor<1x8xf32>
    return %0 : tensor<1x8xf32>
  }
}
""")
        assert "pllu_high.halt" in ir
        assert "pllu_high.elementwise" not in ir

    def test_scalar_broadcast_batch_matmul_passthrough(self):
        """[B,M,1]×[B,1,1] 的退化 batch_matmul 应视为预计算而非 GEMM。"""
        ir = _run_pass("""\
module {
  func.func @main(%a: tensor<1x32x1xf32>, %b: tensor<1x1x1xf32>) -> tensor<1x32x1xf32> {
    %init = tensor.empty() : tensor<1x32x1xf32>
    %0 = linalg.batch_matmul ins(%a, %b : tensor<1x32x1xf32>, tensor<1x1x1xf32>)
                             outs(%init : tensor<1x32x1xf32>) -> tensor<1x32x1xf32>
    return %0 : tensor<1x32x1xf32>
  }
}
""")
        assert "pllu_high.halt" in ir
        assert "pllu_high.gemm" not in ir


class TestNegfElementwise:
    """arith.negf 应匹配为 elementwise neg op。"""

    def test_negf_elementwise(self):
        """arith.negf → pllu_high.elementwise neg"""
        ir = _run_pass("""\
module {
  func.func @main(%arg0: tensor<1x8xf16>) -> tensor<1x8xf16> {
    %init = tensor.empty() : tensor<1x8xf16>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%arg0 : tensor<1x8xf16>) outs(%init : tensor<1x8xf16>) {
    ^bb0(%a: f16, %out: f16):
      %r = arith.negf %a : f16
      linalg.yield %r : f16
    } -> tensor<1x8xf16>
    return %0 : tensor<1x8xf16>
  }
}
""")
        assert "pllu_high.elementwise" in ir
        assert "neg" in ir

    def test_negf_with_matmul(self):
        """matmul + negf → gemm + elementwise neg"""
        ir = _run_pass("""\
module {
  func.func @main(%arg0: tensor<1x8xf16>, %w: tensor<8x8xf16>) -> tensor<1x8xf16> {
    %init0 = tensor.empty() : tensor<1x8xf16>
    %m = linalg.matmul ins(%arg0, %w : tensor<1x8xf16>, tensor<8x8xf16>)
                        outs(%init0 : tensor<1x8xf16>) -> tensor<1x8xf16>
    %init1 = tensor.empty() : tensor<1x8xf16>
    %neg = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%m : tensor<1x8xf16>) outs(%init1 : tensor<1x8xf16>) {
    ^bb0(%a: f16, %out: f16):
      %r = arith.negf %a : f16
      linalg.yield %r : f16
    } -> tensor<1x8xf16>
    return %neg : tensor<1x8xf16>
  }
}
""")
        assert "pllu_high.gemm" in ir
        assert "pllu_high.elementwise" in ir


class TestBatchMatmulField:
    """_match_matmul 返回 batched 字段"""

    def test_matmul_not_batched(self):
        """linalg.matmul 返回 batched=False"""
        from pllu_compiler.passes.linalg_to_pllu_high import _match_matmul
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        ir_text = """\
module {
  func.func @f(%a: tensor<1x64xf16>, %b: tensor<64x8xf16>) -> tensor<1x8xf16> {
    %init = tensor.empty() : tensor<1x8xf16>
    %0 = linalg.matmul ins(%a, %b : tensor<1x64xf16>, tensor<64x8xf16>)
                        outs(%init : tensor<1x8xf16>) -> tensor<1x8xf16>
    return %0 : tensor<1x8xf16>
  }
}"""
        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            mod = Module.parse(ir_text, ctx)
            func = list(mod.body.operations)[0]
            ops = [op for op in func.regions[0].blocks[0].operations
                   if str(op.name) == "linalg.matmul"]
            result = _match_matmul(ops[0])
        assert result is not None
        assert result["batched"] is False
        assert "batch_dim" not in result
        assert result["m"] == 1
        assert result["k"] == 64
        assert result["n"] == 8

    def test_batch_matmul_batched(self):
        """linalg.batch_matmul 返回 batched=True + batch_dim"""
        from pllu_compiler.passes.linalg_to_pllu_high import _match_matmul
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        ir_text = """\
module {
  func.func @f(%a: tensor<16x1x64xf16>, %b: tensor<16x64x512xf16>) -> tensor<16x1x512xf16> {
    %init = tensor.empty() : tensor<16x1x512xf16>
    %0 = linalg.batch_matmul ins(%a, %b : tensor<16x1x64xf16>, tensor<16x64x512xf16>)
                              outs(%init : tensor<16x1x512xf16>) -> tensor<16x1x512xf16>
    return %0 : tensor<16x1x512xf16>
  }
}"""
        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            mod = Module.parse(ir_text, ctx)
            func = list(mod.body.operations)[0]
            ops = [op for op in func.regions[0].blocks[0].operations
                   if str(op.name) == "linalg.batch_matmul"]
            result = _match_matmul(ops[0])
        assert result is not None
        assert result["batched"] is True
        assert result["batch_dim"] == 16
        assert result["m"] == 1
        assert result["k"] == 64
        assert result["n"] == 512


# ============================================================
# Attention 图模式匹配测试
# ============================================================

class TestAttentionPattern:
    """attention 子图匹配: batch_matmul → scale → softmax → batch_matmul"""

    # 模型配置
    MODEL_CONFIG = {
        "num_heads": 16, "num_kv_heads": 2, "head_dim": 64,
        "max_seq_len": 512, "hidden_dim": 1024,
    }

    @staticmethod
    def _build_attention_ir(num_heads=16, head_dim=64, seq_len=512):
        """构造 attention 子图的 linalg IR。

        bmm1: [num_heads x 1 x seq_len] = [num_heads x 1 x head_dim] × [num_heads x head_dim x seq_len]
        scale: divf (non-reduction, 3D parallel)
        softmax: max_reduce + exp + sum_reduce + divf
        bmm2: [num_heads x 1 x head_dim] = [num_heads x 1 x seq_len] × [num_heads x seq_len x head_dim]
        """
        nh = num_heads
        hd = head_dim
        sl = seq_len
        return f"""\
module {{
  func.func @main(
      %q: tensor<{nh}x1x{hd}xf32>,
      %k: tensor<{nh}x{hd}x{sl}xf32>,
      %v: tensor<{nh}x{sl}x{hd}xf32>) -> tensor<{nh}x1x{hd}xf32> {{
    %cst = arith.constant 0.000000e+00 : f32
    %cst_scale = arith.constant 8.000000e+00 : f32
    %cst_ninf = arith.constant 0xFF800000 : f32

    // bmm1: Q @ K^T → [nh x 1 x sl]
    %bmm1_init = tensor.empty() : tensor<{nh}x1x{sl}xf32>
    %bmm1_fill = linalg.fill ins(%cst : f32) outs(%bmm1_init : tensor<{nh}x1x{sl}xf32>) -> tensor<{nh}x1x{sl}xf32>
    %bmm1 = linalg.batch_matmul ins(%q, %k : tensor<{nh}x1x{hd}xf32>, tensor<{nh}x{hd}x{sl}xf32>)
                                 outs(%bmm1_fill : tensor<{nh}x1x{sl}xf32>) -> tensor<{nh}x1x{sl}xf32>

    // scale: scores / sqrt(head_dim)
    %scale_init = tensor.empty() : tensor<{nh}x1x{sl}xf32>
    %scaled = linalg.generic {{
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    }} ins(%bmm1 : tensor<{nh}x1x{sl}xf32>) outs(%scale_init : tensor<{nh}x1x{sl}xf32>) {{
    ^bb0(%in: f32, %out: f32):
      %d = arith.divf %in, %cst_scale : f32
      linalg.yield %d : f32
    }} -> tensor<{nh}x1x{sl}xf32>

    // softmax: max_reduce
    %max_init = tensor.empty() : tensor<{nh}x1x1xf32>
    %max_fill = linalg.fill ins(%cst_ninf : f32) outs(%max_init : tensor<{nh}x1x1xf32>) -> tensor<{nh}x1x1xf32>
    %max_val = linalg.generic {{
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, 0)>],
      iterator_types = ["parallel", "parallel", "reduction"]
    }} ins(%scaled : tensor<{nh}x1x{sl}xf32>) outs(%max_fill : tensor<{nh}x1x1xf32>) {{
    ^bb0(%in: f32, %out: f32):
      %m = arith.maximumf %in, %out : f32
      linalg.yield %m : f32
    }} -> tensor<{nh}x1x1xf32>

    // softmax: exp(x - max)
    %exp_init = tensor.empty() : tensor<{nh}x1x{sl}xf32>
    %exp_val = linalg.generic {{
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, 0)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    }} ins(%scaled, %max_val : tensor<{nh}x1x{sl}xf32>, tensor<{nh}x1x1xf32>)
      outs(%exp_init : tensor<{nh}x1x{sl}xf32>) {{
    ^bb0(%x: f32, %mx: f32, %out: f32):
      %sub = arith.subf %x, %mx : f32
      %e = math.exp %sub : f32
      linalg.yield %e : f32
    }} -> tensor<{nh}x1x{sl}xf32>

    // softmax: sum_reduce
    %sum_init = tensor.empty() : tensor<{nh}x1x1xf32>
    %sum_fill = linalg.fill ins(%cst : f32) outs(%sum_init : tensor<{nh}x1x1xf32>) -> tensor<{nh}x1x1xf32>
    %sum_val = linalg.generic {{
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, 0)>],
      iterator_types = ["parallel", "parallel", "reduction"]
    }} ins(%exp_val : tensor<{nh}x1x{sl}xf32>) outs(%sum_fill : tensor<{nh}x1x1xf32>) {{
    ^bb0(%in: f32, %out: f32):
      %s = arith.addf %in, %out : f32
      linalg.yield %s : f32
    }} -> tensor<{nh}x1x1xf32>

    // softmax: div (归一化)
    %div_init = tensor.empty() : tensor<{nh}x1x{sl}xf32>
    %softmax = linalg.generic {{
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, 0)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    }} ins(%exp_val, %sum_val : tensor<{nh}x1x{sl}xf32>, tensor<{nh}x1x1xf32>)
      outs(%div_init : tensor<{nh}x1x{sl}xf32>) {{
    ^bb0(%e: f32, %sv: f32, %out: f32):
      %r = arith.divf %e, %sv : f32
      linalg.yield %r : f32
    }} -> tensor<{nh}x1x{sl}xf32>

    // bmm2: scores @ V → [nh x 1 x hd]
    %bmm2_init = tensor.empty() : tensor<{nh}x1x{hd}xf32>
    %bmm2_fill = linalg.fill ins(%cst : f32) outs(%bmm2_init : tensor<{nh}x1x{hd}xf32>) -> tensor<{nh}x1x{hd}xf32>
    %bmm2 = linalg.batch_matmul ins(%softmax, %v : tensor<{nh}x1x{sl}xf32>, tensor<{nh}x{sl}x{hd}xf32>)
                                 outs(%bmm2_fill : tensor<{nh}x1x{hd}xf32>) -> tensor<{nh}x1x{hd}xf32>

    return %bmm2 : tensor<{nh}x1x{hd}xf32>
  }}
}}
"""

    def test_attention_matched(self):
        """完整 attention 子图被匹配，输出包含 symbolic GemmOp + SoftmaxOp + InputLoadOp + DmaStoreResultOp"""
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.backend.ir_format import module_to_simple_high_ir
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        linalg_ir = self._build_attention_ir(
            num_heads=16, head_dim=64, seq_len=512)

        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            linalg_module = Module.parse(linalg_ir, ctx)
            pllu_high_module = linalg_to_pllu_high(
                linalg_module, model_config=self.MODEL_CONFIG)
            result = module_to_simple_high_ir(pllu_high_module)

        # 应该包含 attention 子图产出的 ops
        assert "pllu_high.dma_store_result" in result  # KV cache store
        assert "pllu_high.input_load" in result         # K/V cache load
        assert "pllu_high.softmax" in result            # softmax

        # 检查 GemmOp 带有非零 symbolic 维度
        # Q@K^T: m_symbolic=2 → 位置参数格式 "512, 64, 1, 2, 2, 0"
        lines = [l for l in result.strip().split("\n") if l.strip()]
        gemm_lines = [l for l in lines if l.startswith("pllu_high.gemm")]
        assert len(gemm_lines) == 2  # attention 内部生成 2 个 gemm

        # 第一个 gemm（Q@K^T）: m=512, k=64, n=1, precision=2, m_symbolic=2, k_symbolic=0,
        #   dma_direction=2, dma_base_sel=1
        assert "512, 64, 1, 2, 2, 0, 2, 1" in gemm_lines[0]
        # 第二个 gemm（scores@V）: m=1, k=512, n=64, precision=2, m_symbolic=0, k_symbolic=2,
        #   dma_direction=2, dma_base_sel=1
        assert "1, 512, 64, 2, 0, 2, 2, 1" in gemm_lines[1]

        # softmax 带 length_symbolic=2
        softmax_lines = [l for l in lines if l.startswith("pllu_high.softmax")]
        assert len(softmax_lines) == 1
        assert "2" in softmax_lines[0]  # length_symbolic=2

        # 验证 dma_store_result 带 kv_store 属性（K→L2 kv_store=1, V→L2 kv_store=2）
        dsr_lines = [l for l in lines if l.startswith("pllu_high.dma_store_result")]
        assert len(dsr_lines) == 2
        # 格式: src_addr, dst_offset, size, base_sel, kv_store
        # K store: kv_store=1 → 末尾 "... 1"
        assert dsr_lines[0].endswith(", 1")  # kv_store=1
        # V store: kv_store=2 → 末尾 "... 2"
        assert dsr_lines[1].endswith(", 2")  # kv_store=2

        # 验证 input_load 带 kv_read 属性（K-cache kv_read=1, V-cache kv_read=2）
        il_lines = [l for l in lines if l.startswith("pllu_high.input_load")]
        assert len(il_lines) == 2
        # 格式: l2_offset, size, kv_read
        assert il_lines[0].endswith(", 1")  # kv_read=1 (K-cache)
        assert il_lines[1].endswith(", 2")  # kv_read=2 (V-cache)

    def test_attention_with_truncf_before_second_bmm(self):
        """softmax 后插入 truncf，再接第二个 bmm 时仍应匹配 attention composite。"""
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.backend.ir_format import module_to_simple_high_ir
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        nh = 16
        hd = 64
        sl = 512
        linalg_ir = self._build_attention_ir(num_heads=nh, head_dim=hd, seq_len=sl)
        linalg_ir = linalg_ir.replace(
            f"      %v: tensor<{nh}x{sl}x{hd}xf32>) -> tensor<{nh}x1x{hd}xf32> {{",
            f"      %v: tensor<{nh}x{sl}x{hd}xf16>) -> tensor<{nh}x1x{hd}xf32> {{",
        )
        linalg_ir = linalg_ir.replace(
            f"""    // bmm2: scores @ V → [nh x 1 x hd]
    %bmm2_init = tensor.empty() : tensor<{nh}x1x{hd}xf32>
    %bmm2_fill = linalg.fill ins(%cst : f32) outs(%bmm2_init : tensor<{nh}x1x{hd}xf32>) -> tensor<{nh}x1x{hd}xf32>
    %bmm2 = linalg.batch_matmul ins(%softmax, %v : tensor<{nh}x1x{sl}xf32>, tensor<{nh}x{sl}x{hd}xf32>)
                                 outs(%bmm2_fill : tensor<{nh}x1x{hd}xf32>) -> tensor<{nh}x1x{hd}xf32>""",
            f"""    %softmax_f16_init = tensor.empty() : tensor<{nh}x1x{sl}xf16>
    %softmax_f16 = linalg.generic {{
      indexing_maps = [affine_map<(d0, d1, d2) -> (d0, d1, d2)>,
                       affine_map<(d0, d1, d2) -> (d0, d1, d2)>],
      iterator_types = ["parallel", "parallel", "parallel"]
    }} ins(%softmax : tensor<{nh}x1x{sl}xf32>) outs(%softmax_f16_init : tensor<{nh}x1x{sl}xf16>) {{
    ^bb0(%in: f32, %out: f16):
      %r = arith.truncf %in : f32 to f16
      linalg.yield %r : f16
    }} -> tensor<{nh}x1x{sl}xf16>

    // bmm2: scores @ V → [nh x 1 x hd]
    %bmm2_init = tensor.empty() : tensor<{nh}x1x{hd}xf32>
    %bmm2_fill = linalg.fill ins(%cst : f32) outs(%bmm2_init : tensor<{nh}x1x{hd}xf32>) -> tensor<{nh}x1x{hd}xf32>
    %bmm2 = linalg.batch_matmul ins(%softmax_f16, %v : tensor<{nh}x1x{sl}xf16>, tensor<{nh}x{sl}x{hd}xf16>)
                                 outs(%bmm2_fill : tensor<{nh}x1x{hd}xf32>) -> tensor<{nh}x1x{hd}xf32>""",
        )

        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            linalg_module = Module.parse(linalg_ir, ctx)
            pllu_high_module = linalg_to_pllu_high(
                linalg_module, model_config=self.MODEL_CONFIG)
            result = module_to_simple_high_ir(pllu_high_module)

        assert "pllu_high.dma_store_result" in result
        assert "pllu_high.input_load" in result
        assert "pllu_high.softmax 2" in result
        gemm_lines = [l for l in result.strip().split("\n") if l.startswith("pllu_high.gemm")]
        assert len(gemm_lines) == 2
        assert "512, 64, 1, 2, 2, 0, 2, 1" in gemm_lines[0]
        assert "1, 512, 64, 2, 0, 2, 2, 1" in gemm_lines[1]

    def test_no_model_config_fallback(self):
        """model_config=None 时 batch_matmul fallback 为普通 GemmOp"""
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.backend.ir_format import module_to_simple_high_ir
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        linalg_ir = self._build_attention_ir(
            num_heads=16, head_dim=64, seq_len=512)

        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            linalg_module = Module.parse(linalg_ir, ctx)
            # model_config=None → 不匹配 attention composite
            pllu_high_module = linalg_to_pllu_high(
                linalg_module, model_config=None)
            result = module_to_simple_high_ir(pllu_high_module)

        # batch_matmul 应 fallback 为普通 gemm（不含 symbolic）
        assert "pllu_high.gemm" in result
        # softmax 被独立匹配（不是 attention composite 的一部分）
        assert "pllu_high.softmax" in result
        # 不应有 attention 特有的 ops
        assert "pllu_high.dma_store_result" not in result
        assert "pllu_high.input_load" not in result
        # 不应有 symbolic 标记
        assert "m_symbolic" not in result or "m_symbolic = 0" in result

    def test_wrong_batch_dim_no_match(self):
        """batch_dim != num_heads 时不匹配 attention，fallback 为独立 ops"""
        from pllu_compiler.passes.linalg_to_pllu_high import linalg_to_pllu_high
        from pllu_compiler.backend.ir_format import module_to_simple_high_ir
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        # num_heads=16 但 IR 中 batch_dim=8（不匹配）
        linalg_ir = self._build_attention_ir(
            num_heads=8, head_dim=64, seq_len=512)
        config_wrong_heads = {
            "num_heads": 16, "num_kv_heads": 2, "head_dim": 64,
            "max_seq_len": 512, "hidden_dim": 1024,
        }

        with Context() as ctx:
            ctx.allow_unregistered_dialects = True
            register_pllu_dialects(ctx)
            linalg_module = Module.parse(linalg_ir, ctx)
            pllu_high_module = linalg_to_pllu_high(
                linalg_module, model_config=config_wrong_heads)
            result = module_to_simple_high_ir(pllu_high_module)

        # attention composite 不应匹配
        assert "pllu_high.dma_store_result" not in result
        assert "pllu_high.input_load" not in result
        # 应 fallback 为独立 gemm + softmax
        assert "pllu_high.gemm" in result


class TestSwiGLUPattern:
    def test_swiglu_individual_matching(self):
        """SwiGLU 各组件被独立匹配：matmul + silu + matmul + mulf + matmul"""
        ir_text = """\
module {
  func.func @f(%x: tensor<1x64xf16>,
               %gate_w: tensor<64x128xf16>,
               %up_w: tensor<64x128xf16>,
               %down_w: tensor<128x64xf16>) -> tensor<1x64xf16> {
    %init0 = tensor.empty() : tensor<1x128xf16>
    %gate = linalg.matmul ins(%x, %gate_w : tensor<1x64xf16>, tensor<64x128xf16>)
                           outs(%init0 : tensor<1x128xf16>) -> tensor<1x128xf16>
    %init1 = tensor.empty() : tensor<1x128xf16>
    %silu = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%gate : tensor<1x128xf16>) outs(%init1 : tensor<1x128xf16>) {
    ^bb0(%a: f16, %out: f16):
      %neg = arith.negf %a : f16
      %exp = math.exp %neg : f16
      %one = arith.constant 1.0 : f16
      %denom = arith.addf %one, %exp : f16
      %sig = arith.divf %a, %denom : f16
      %r = arith.mulf %a, %sig : f16
      linalg.yield %r : f16
    } -> tensor<1x128xf16>
    %init2 = tensor.empty() : tensor<1x128xf16>
    %up = linalg.matmul ins(%x, %up_w : tensor<1x64xf16>, tensor<64x128xf16>)
                          outs(%init2 : tensor<1x128xf16>) -> tensor<1x128xf16>
    %init3 = tensor.empty() : tensor<1x128xf16>
    %mul = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%silu, %up : tensor<1x128xf16>, tensor<1x128xf16>)
       outs(%init3 : tensor<1x128xf16>) {
    ^bb0(%a: f16, %b: f16, %out: f16):
      %r = arith.mulf %a, %b : f16
      linalg.yield %r : f16
    } -> tensor<1x128xf16>
    %init4 = tensor.empty() : tensor<1x64xf16>
    %down = linalg.matmul ins(%mul, %down_w : tensor<1x128xf16>, tensor<128x64xf16>)
                           outs(%init4 : tensor<1x64xf16>) -> tensor<1x64xf16>
    return %down : tensor<1x64xf16>
  }
}"""
        result = _run_pass(ir_text)
        assert result.count("pllu_high.gemm") == 3
        assert "pllu_high.activation" in result
        assert "pllu_high.elementwise" in result
