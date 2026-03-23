#include "pllu/Dialect/PlluLow/PlluLowDialect.h"
#include "pllu/Dialect/PlluLow/PlluLowOps.h"

using namespace mlir;
using namespace pllu::pllu_low;

// 由 mlir-tblgen 生成: Dialect 注册代码
#include "pllu/Dialect/PlluLow/PlluLowDialect.cpp.inc"

void PlluLowDialect::initialize() {
  // 注册所有 42 个 PlluLow op
  addOperations<
#define GET_OP_LIST
#include "pllu/Dialect/PlluLow/PlluLowOps.cpp.inc"
  >();
}
