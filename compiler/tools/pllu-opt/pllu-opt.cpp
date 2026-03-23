#include "mlir/Dialect/Func/IR/FuncOps.h"
#include "mlir/IR/MLIRContext.h"
#include "mlir/InitAllDialects.h"
#include "mlir/Tools/mlir-opt/MlirOptMain.h"
// PLLU-T1 专有方言
#include "pllu/Dialect/PlluLow/PlluLowDialect.h"
#include "pllu/Dialect/PlluHigh/PlluHighDialect.h"

int main(int argc, char **argv) {
  mlir::DialectRegistry registry;
  // 注册所有 MLIR 内置方言（含 func/arith/memref 等）
  mlir::registerAllDialects(registry);
  // 注册 PLLU-T1 专有方言：PlluLow (ISA 级) + PlluHigh (算子级)
  registry.insert<pllu::pllu_low::PlluLowDialect>();
  registry.insert<pllu::pllu_high::PlluHighDialect>();
  return mlir::asMainReturnCode(
      mlir::MlirOptMain(argc, argv, "PLLU MLIR optimizer\n", registry));
}
