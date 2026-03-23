add_mlir_dialect_library(PlluLowDialect
  PlluLowDialect.cpp
  PlluLowOps.cpp

  DEPENDS
  PlluLowOpsIncGen
)
