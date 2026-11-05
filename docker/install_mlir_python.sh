#!/bin/bash
# 安装 MLIR Python bindings 到指定 venv。
#
# 为什么不用 pip 装 mlir-python-bindings:
#   - PyPI 上的 `mlir-python-bindings` 是 0.0.1 占位包 (llvm/eudsl 保留名)
#   - 真正可用的 wheel 在 mlir-wheels GitHub release, 国内下载很慢 (约 300 KB/s)
#   - conda-forge 的 mlir-python-bindings 内容一致, USTC 镜像约 2 MB/s
#
# 版本必须是 22.x:
#   项目代码 (compiler/python/pllu_compiler/passes/subroutine_extraction.py:63 等)
#   假设 `for attr in op.attributes` 迭代出属性名字符串。
#   MLIR 22 在 mlir/_mlir_libs/__init__.py 里做了 Mapping.register(ir.OpAttributeMap),
#   迭代产出 str; MLIR 17~21 产出 NamedAttribute 对象 -> AttributeError。
#   历史环境用的就是 22.0 (devlog/findings/mlir-compiler-findings.md:60)。
#
# 用法: install_mlir_python.sh <venv_dir>
set -euo pipefail

VENV_DIR="${1:?usage: install_mlir_python.sh <venv_dir>}"
MLIR_PY_VERSION="22.1.8"

CONDA_CHANNEL="${CONDA_CHANNEL:-https://mirrors.ustc.edu.cn/anaconda/cloud/conda-forge/linux-64}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

fetch() {  # fetch <url> <outfile>
    echo "  下载 $(basename "$2")"
    curl -fsSL --retry 3 --max-time 600 -o "$2" "$1"
}

extract() {  # extract <conda-file> <destdir>   (.conda = zip + zstd tar)
    local pkg="$1" dest="$2"
    mkdir -p "$dest"
    ( cd "$dest"
      unzip -o "$pkg" >/dev/null
      zstd -d pkg-*.tar.zst -o pkg.tar >/dev/null
      tar xf pkg.tar )
}

echo "[mlir] 从 conda-forge 安装 MLIR Python bindings ${MLIR_PY_VERSION} (channel: ${CONDA_CHANNEL})"

# bindings (含 mlir Python 包) + C++ 运行时库 + 依赖
fetch "${CONDA_CHANNEL}/mlir-python-bindings-${MLIR_PY_VERSION}-py312hbdeb43e_0.conda" "$WORK/mlirpb.conda"
extract "$WORK/mlirpb.conda" "$WORK/mlirpb"

fetch "${CONDA_CHANNEL}/libmlir22-${MLIR_PY_VERSION}-h7148c6a_1.conda" "$WORK/libmlir.conda"
extract "$WORK/libmlir.conda" "$WORK/libmlir"

fetch "${CONDA_CHANNEL}/libllvm22-${MLIR_PY_VERSION}-h474f4eb_3.conda" "$WORK/libllvm.conda"
extract "$WORK/libllvm.conda" "$WORK/libllvm"

# libLLVM 22 依赖 conda 版 libxml2 (soname 16) / libiconv / icu 78
fetch "${CONDA_CHANNEL}/libxml2-16-2.15.4-hf3af7cc_1.conda" "$WORK/libxml2.conda"
extract "$WORK/libxml2.conda" "$WORK/libxml2"

fetch "${CONDA_CHANNEL}/libiconv-1.18-h3b78370_2.conda" "$WORK/libiconv.conda"
extract "$WORK/libiconv.conda" "$WORK/libiconv"

fetch "${CONDA_CHANNEL}/icu-78.3-py312h14c7f5c_2.conda" "$WORK/icu.conda"
extract "$WORK/icu.conda" "$WORK/icu"

SITE="$(echo "${VENV_DIR}" | sed 's#/$##')/lib/python3.12/site-packages"
LIBDIR="$(echo "${VENV_DIR}" | sed 's#/$##')/lib"

echo "[mlir] 安装到 ${SITE}"
rm -rf "${SITE}/mlir"
cp -a "$WORK/mlirpb/lib/python3.12/site-packages/mlir" "${SITE}/"
cp -a "$WORK/libmlir/lib/"*.so*  "$LIBDIR/"
cp -a "$WORK/libllvm/lib/"*.so*  "$LIBDIR/"
cp -a "$WORK/libxml2/lib/"*.so* "$LIBDIR/"
cp -a "$WORK/libiconv/lib/"*.so* "$LIBDIR/"
cp -a "$WORK/icu/lib/"*.so*     "$LIBDIR/"

# bindings 的 RPATH 是 $ORIGIN/../../../.., 即 venv/lib, 所以 .so 必须放在 venv/lib
echo "[mlir] 验证 import"
"${VENV_DIR}/bin/python" - <<'PY'
from collections.abc import Mapping
from mlir.ir import Context, Module, OpAttributeMap

assert issubclass(OpAttributeMap, Mapping), "MLIR bindings 版本过低 (op.attributes 迭代语义不匹配)"

ctx = Context()
ctx.allow_unregistered_dialects = True
m = Module.parse('module { "x.y"() {a = 1} : () -> () }', ctx)
op = list(m.body.operations)[0]
assert list(op.attributes) == ["a"], list(op.attributes)
print("MLIR Python bindings OK, op.attributes ->", list(op.attributes))
PY

echo "[mlir] 完成"
