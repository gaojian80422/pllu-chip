# Python bindings for PLLU MLIR Dialects
# 依赖 pybind11（pip 安装）和 PlluLow/PlluHigh Dialect 库

find_package(pybind11 REQUIRED CONFIG
  HINTS /usr/local/lib/python3.10/site-packages/pybind11/share/cmake/pybind11
)
find_package(Python3 REQUIRED COMPONENTS Interpreter Development)

message(STATUS "pybind11 version: ${pybind11_VERSION}")
message(STATUS "Python3: ${Python3_EXECUTABLE}")

pybind11_add_module(pllu_mlir_ext PythonBindings.cpp)

target_include_directories(pllu_mlir_ext PRIVATE
  ${PROJECT_SOURCE_DIR}/include
  ${PROJECT_BINARY_DIR}/include
  ${MLIR_INCLUDE_DIRS}
  ${LLVM_INCLUDE_DIRS}
)

target_link_libraries(pllu_mlir_ext PRIVATE
  PlluLowDialect
  PlluHighDialect
  MLIRIR
  MLIRParser
  MLIRSupport
  MLIRFuncDialect
)
