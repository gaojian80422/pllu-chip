#include "pllu/Dialect/PlluHigh/PlluHighDialect.h"
#include "pllu/Dialect/PlluHigh/PlluHighOps.h"

using namespace mlir;
using namespace pllu::pllu_high;

// 由 mlir-tblgen 生成: Dialect 注册代码
#include "pllu/Dialect/PlluHigh/PlluHighDialect.cpp.inc"

void PlluHighDialect::initialize() {
  // 注册全部 20 个 PlluHigh op（算子级 IR）
  addOperations<
#define GET_OP_LIST
#include "pllu/Dialect/PlluHigh/PlluHighOps.cpp.inc"
  >();
}
