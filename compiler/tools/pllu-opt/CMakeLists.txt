get_property(dialect_libs GLOBAL PROPERTY MLIR_DIALECT_LIBS)

add_llvm_executable(pllu-opt pllu-opt.cpp)
target_link_libraries(pllu-opt PRIVATE
  ${dialect_libs}
  PlluLowDialect
  MLIROptLib
  MLIRIR
  MLIRParser
  MLIRPass
  MLIRSupport
  MLIRFuncDialect
  # MLIRAllDialects 是 header-only inline，不单独提供静态库
  # ${dialect_libs} 已覆盖所有方言链接需求
)
