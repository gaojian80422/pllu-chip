#ifndef PLLU_DIALECT_PLLULOWOPS_H
#define PLLU_DIALECT_PLLULOWOPS_H

#include "mlir/IR/BuiltinOps.h"
#include "mlir/IR/BuiltinTypes.h"
#include "mlir/IR/OpDefinition.h"
#include "mlir/Interfaces/SideEffectInterfaces.h"
#include "pllu/Dialect/PlluLow/PlluLowDialect.h"

// 由 mlir-tblgen 生成: PlluLowOps.h.inc
#define GET_OP_CLASSES
#include "pllu/Dialect/PlluLow/PlluLowOps.h.inc"

#endif // PLLU_DIALECT_PLLULOWOPS_H
