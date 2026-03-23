#include "pllu/Dialect/PlluHigh/PlluHighOps.h"

// mlir-tblgen 生成的 .cpp.inc 使用 mlir::Builder / mlir::OpBuilder，需显式引入
#include "mlir/IR/Builders.h"
#include "mlir/IR/OpImplementation.h"

// 由 mlir-tblgen 生成: PlluHigh Op 类实现
#define GET_OP_CLASSES
#include "pllu/Dialect/PlluHigh/PlluHighOps.cpp.inc"
