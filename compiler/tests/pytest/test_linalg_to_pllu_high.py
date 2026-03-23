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
