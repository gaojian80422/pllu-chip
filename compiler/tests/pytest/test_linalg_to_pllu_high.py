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
        """未知 op 应报错"""
        from pllu_compiler.passes.linalg_to_pllu_high import (
            linalg_to_pllu_high, UnmatchedLinalgOpsError,
        )
        from pllu import register_pllu_dialects
        from mlir.ir import Context, Module

        linalg_ir = """\
module {
  func.func @main(%arg0: tensor<1x8xf16>) -> tensor<1x8xf16> {
    %init = tensor.empty() : tensor<1x8xf16>
    %0 = linalg.generic {
      indexing_maps = [affine_map<(d0, d1) -> (d0, d1)>,
                       affine_map<(d0, d1) -> (d0, d1)>],
      iterator_types = ["parallel", "parallel"]
    } ins(%arg0 : tensor<1x8xf16>) outs(%init : tensor<1x8xf16>) {
    ^bb0(%a: f16, %out: f16):
      %neg = arith.negf %a : f16
      linalg.yield %neg : f16
    } -> tensor<1x8xf16>
    return %0 : tensor<1x8xf16>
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
        # rsqrt 在 index 2，应消费到 index 2（3 个 op）
        result = _try_match_rms_norm(features, 0)
        assert result == 3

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
