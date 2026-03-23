add_mlir_dialect_library(PlluHighDialect
  PlluHighDialect.cpp
  PlluHighOps.cpp

  DEPENDS
  PlluHighOpsIncGen
)
