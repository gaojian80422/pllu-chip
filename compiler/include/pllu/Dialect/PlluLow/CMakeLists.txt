set(LLVM_TARGET_DEFINITIONS PlluLowOps.td)

mlir_tablegen(PlluLowOps.h.inc -gen-op-decls)
mlir_tablegen(PlluLowOps.cpp.inc -gen-op-defs)

set(LLVM_TARGET_DEFINITIONS PlluLowDialect.td)
mlir_tablegen(PlluLowDialect.h.inc -gen-dialect-decls)
mlir_tablegen(PlluLowDialect.cpp.inc -gen-dialect-defs)

add_public_tablegen_target(PlluLowOpsIncGen)
