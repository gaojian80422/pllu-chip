"""linalg → PlluHigh 模式匹配单元测试。"""
import pytest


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
