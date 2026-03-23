# PlluHigh Dialect 的 TableGen 代码生成目标
# Op 声明和定义均从 PlluHighOps.td 生成（其中 include 了 PlluHighDialect.td）

set(LLVM_TARGET_DEFINITIONS PlluHighOps.td)

mlir_tablegen(PlluHighOps.h.inc      -gen-op-decls)
mlir_tablegen(PlluHighOps.cpp.inc    -gen-op-defs)

set(LLVM_TARGET_DEFINITIONS PlluHighDialect.td)
mlir_tablegen(PlluHighDialect.h.inc  -gen-dialect-decls)
mlir_tablegen(PlluHighDialect.cpp.inc -gen-dialect-defs)

add_public_tablegen_target(PlluHighOpsIncGen)
