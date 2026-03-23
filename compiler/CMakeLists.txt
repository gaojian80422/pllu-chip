cmake_minimum_required(VERSION 3.20)
project(pllu-compiler LANGUAGES CXX C)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(MLIR REQUIRED CONFIG)
find_package(LLVM REQUIRED CONFIG)

message(STATUS "Found MLIR ${MLIR_VERSION}")
message(STATUS "Found LLVM ${LLVM_VERSION}")

list(APPEND CMAKE_MODULE_PATH "${MLIR_CMAKE_DIR}")
list(APPEND CMAKE_MODULE_PATH "${LLVM_CMAKE_DIR}")

include(TableGen)
include(AddLLVM)
include(AddMLIR)

include_directories(${LLVM_INCLUDE_DIRS})
include_directories(${MLIR_INCLUDE_DIRS})
include_directories(${PROJECT_SOURCE_DIR}/include)
include_directories(${PROJECT_BINARY_DIR}/include)

add_definitions(${LLVM_DEFINITIONS})

add_subdirectory(include/pllu/Dialect/PlluLow)
add_subdirectory(lib/Dialect/PlluLow)
# PlluHigh Dialect — 算子级 IR，位于 PlluLow 之上
add_subdirectory(include/pllu/Dialect/PlluHigh)
add_subdirectory(lib/Dialect/PlluHigh)
add_subdirectory(tools)
