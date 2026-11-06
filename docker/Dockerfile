# PLLU-T1 开发环境镜像
#
# 版本来源: docker/versions.toml (唯一真源, 改版本请同时改那里)
#
# 构建:
#   docker build -f docker/Dockerfile -t pllu-chip:env-20261105 .
#   (国内拉基础镜像慢时: docker pull docker.m.daocloud.io/library/debian:13-slim \
#                          && docker tag docker.m.daocloud.io/library/debian:13-slim debian:13-slim)
#
# 运行 (按项目约定: 只挂载工程目录, venv 就在工程目录内):
#   docker run -it --rm --network=host \
#     -v /root/gaojian/pllu-chip:/workspace/pllu-chip \
#     -w /workspace/pllu-chip \
#     pllu-chip:env-20261106 bash -c '/usr/sbin/sshd && exec bash'
#
# SSH: 端口 2222, root / 123
#   ssh -p 2222 root@<host>
#
# 进去之后:
#   unset PYTHONPATH
#   source compiler/.venv312/bin/activate
#   python -m pytest sim/test/ -q
#   python -m pytest compiler/tests/pytest/ -q -m "not e2e"
#   cd test/cocotb_tests && make TOPLEVEL=Sequencer MODULE=test_sequencer SIM=verilator

# 基础镜像: 默认官方 debian:13-slim;
# 国内拉 Docker Hub 慢时可覆盖:
#   docker pull docker.m.daocloud.io/library/debian:13-slim
#   docker tag docker.m.daocloud.io/library/debian:13-slim debian:13-slim
ARG BASE_IMAGE=debian:13-slim
FROM ${BASE_IMAGE}

# ---------------- 版本参数 (与 docker/versions.toml 保持一致) ----------------
ARG PYTHON_VERSION=3.12.11
ARG PYTHON_PREFIX=/opt/python3.12
ARG MLIR_PY_VERSION=22.1.8
ARG CONDA_CHANNEL=https://mirrors.ustc.edu.cn/anaconda/cloud/conda-forge/linux-64
ARG PIP_INDEX_URL=https://repo.huaweicloud.com/repository/pypi/simple
ARG TORCH_CPU_WHEEL_URL=https://mirrors.aliyun.com/pytorch-wheels/cpu/torch-2.12.1%2Bcpu-cp312-cp312-manylinux_2_28_x86_64.whl
ARG TORCH_MLIR_VERSION=20261101
ARG TRANSFORMERS_VERSION=5.7.0
ARG COCOTB_VERSION=1.9.2

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_INDEX_URL=${PIP_INDEX_URL}

WORKDIR /workspace/pllu-chip

# ---------------- 1. 国内 APT 源 + 系统依赖 ----------------
COPY docker/apt-sources.list /etc/apt/sources.list
RUN rm -f /etc/apt/sources.list.d/debian.sources /etc/apt/sources.list.d/*.list \
    && apt-get update && apt-get install -y --no-install-recommends \
        build-essential pkg-config cmake ninja-build git curl wget ca-certificates \
        zlib1g-dev libssl-dev libbz2-dev libreadline-dev libsqlite3-dev libffi-dev \
        liblzma-dev uuid-dev libgdbm-dev \
        python3 python3-venv python3-dev \
        llvm-19 llvm-19-dev clang-19 lld-19 libmlir-19-dev mlir-19-tools pybind11-dev \
        verilator iverilog yosys gcc-riscv64-unknown-elf \
        openssh-server \
        zstd unzip \
    && rm -rf /var/lib/apt/lists/*

# ---------------- 1b. SSH 服务 (端口 2222, 允许 root 密码登录) ----------------
# 内网开发容器专用: root 密码固定 123, sshd 监听 2222 (避开宿主机 22)
# 运行期用 `--network=host`, 或 -p 2222:2222
ARG SSH_PORT=2222
ARG ROOT_PASSWORD=123
RUN set -eux; \
    printf 'Port %s\nPermitRootLogin yes\nPasswordAuthentication yes\n' "${SSH_PORT}" \
        > /etc/ssh/sshd_config.d/10-pllu.conf; \
    sed -i -E "s/^[#[:space:]]*Port[[:space:]]+.*/Port ${SSH_PORT}/; \
               s/^[#[:space:]]*PermitRootLogin[[:space:]]+.*/PermitRootLogin yes/; \
               s/^[#[:space:]]*PasswordAuthentication[[:space:]]+.*/PasswordAuthentication yes/" \
        /etc/ssh/sshd_config; \
    echo "root:${ROOT_PASSWORD}" | chpasswd; \
    ssh-keygen -A; \
    mkdir -p /var/run/sshd; \
    sshd -t

# ---------------- 2. Python 3.12.11 (源码编译, shared) ----------------
RUN set -eux; \
    cd /tmp; \
    curl -fsSL --retry 3 -o py.tgz "https://repo.huaweicloud.com/python/${PYTHON_VERSION}/Python-${PYTHON_VERSION}.tgz"; \
    tar xf py.tgz; cd "Python-${PYTHON_VERSION}"; \
    ./configure --prefix="${PYTHON_PREFIX}" --with-ensurepip=install --enable-shared \
                LDFLAGS="-Wl,-rpath,${PYTHON_PREFIX}/lib"; \
    make -j"$(nproc)"; make install; \
    cd /tmp; rm -rf "Python-${PYTHON_VERSION}" py.tgz; \
    "${PYTHON_PREFIX}/bin/python3.12" --version

# ---------------- 3. 辅助脚本 (MLIR bindings 安装 + torch-mlir 兼容补丁) ----------------
COPY docker/install_mlir_python.sh /usr/local/bin/install_mlir_python.sh
COPY docker/patch_torch_mlir_nonpersistent_buffers.py /usr/local/bin/patch_torch_mlir_nonpersistent_buffers.py
RUN chmod +x /usr/local/bin/install_mlir_python.sh /usr/local/bin/patch_torch_mlir_nonpersistent_buffers.py

# ---------------- 4. venv + 依赖 (先于源码, 便于改代码时命中缓存) ----------------
# venv 落在工程目录内: /workspace/pllu-chip/compiler/.venv312
# (与宿主机挂载路径一致, 挂载工程目录后 venv 路径不变)
RUN set -eux; \
    mkdir -p /workspace/pllu-chip/compiler; \
    "${PYTHON_PREFIX}/bin/python3.12" -m venv /workspace/pllu-chip/compiler/.venv312; \
    . /workspace/pllu-chip/compiler/.venv312/bin/activate; \
    pip install -U pip setuptools wheel; \
    pip install numpy==2.5.4 scipy==1.18.1 pytest==9.2.0 pytest-cov==7.1.0 \
                   onnx==1.23.2 cocotb=="${COCOTB_VERSION}" pybind11==3.1.0; \
    pip install "${TORCH_CPU_WHEEL_URL}"; \
    pip install "torch-mlir==${TORCH_MLIR_VERSION}" "transformers==${TRANSFORMERS_VERSION}"; \
    bash /usr/local/bin/install_mlir_python.sh /workspace/pllu-chip/compiler/.venv312; \
    python /usr/local/bin/patch_torch_mlir_nonpersistent_buffers.py

# ---------------- 5. 工程源码 + editable 安装 ----------------
COPY . /workspace/pllu-chip
RUN set -eux; \
    . /workspace/pllu-chip/compiler/.venv312/bin/activate; \
    cd /workspace/pllu-chip; \
    pip install -e . -e ./compiler --no-deps

# ---------------- 6. 模型权重目录 (放在工程目录内, 随挂载进容器) ----------------
# HF_HOME 指向 <repo>/models -> HF 缓存落在 models/hub/models--<org>--<name>/
# 测试/脚本继续用 hub id (如 "Qwen/Qwen2.5-0.5B"), 无需改任何代码
# (放在最后设置, 避免改动它导致前面重装依赖的层失效)
ENV HF_HOME=/workspace/pllu-chip/models

# 兜底: ssh 登录 shell 不继承镜像 ENV (sshd/PAM 会重置环境变量),
# 用软链让默认缓存路径 (~/.cache/huggingface) 也指向 <repo>/models,
# 再用 profile.d 保证 login shell 拿到 HF_HOME
RUN set -eux; \
    rm -rf /root/.cache/huggingface; \
    ln -s /workspace/pllu-chip/models /root/.cache/huggingface; \
    printf 'export HF_HOME=/workspace/pllu-chip/models\n' > /etc/profile.d/pllu-env.sh

# ---------------- 7. 冒烟验证 ----------------
RUN set -eux; \
    . /workspace/pllu-chip/compiler/.venv312/bin/activate; \
    cd /workspace/pllu-chip; \
    unset PYTHONPATH; \
    python -m pytest sim/test/ -q -p no:cacheprovider; \
    python -m pytest compiler/tests/pytest/ -q -p no:cacheprovider -m "not e2e"

WORKDIR /workspace/pllu-chip
CMD ["/bin/bash"]
