#ifndef PLLU_DIALECT_PLLUHIGHOPS_H
#define PLLU_DIALECT_PLLUHIGHOPS_H

#include "mlir/IR/BuiltinOps.h"
#include "mlir/IR/BuiltinTypes.h"
#include "mlir/IR/OpDefinition.h"
#include "mlir/Interfaces/SideEffectInterfaces.h"
// PlluHigh Dialect 头文件（包含 Dialect 类声明）
#include "pllu/Dialect/PlluHigh/PlluHighDialect.h"

// 由 mlir-tblgen 生成: PlluHigh Op 类声明
#define GET_OP_CLASSES
#include "pllu/Dialect/PlluHigh/PlluHighOps.h.inc"

#endif // PLLU_DIALECT_PLLUHIGHOPS_H
