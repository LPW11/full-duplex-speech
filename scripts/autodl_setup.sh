#!/usr/bin/env bash
# AutoDL Linux GPU 实例一键初始化脚本
# 用法: bash scripts/autodl_setup.sh [conda_env_name]

set -euo pipefail

ENV_NAME="${1:-fd-m1}"
DATA_DISK="/root/autodl-tmp"
CACHE_ROOT="${DATA_DISK}/cache"

echo "=== [1/4] 检查数据盘并创建缓存目录 ==="
if [ ! -d "${DATA_DISK}" ]; then
  echo "[WARN] 未检测到 ${DATA_DISK}，回退使用 \$HOME/autodl-tmp"
  DATA_DISK="${HOME}/autodl-tmp"
  CACHE_ROOT="${DATA_DISK}/cache"
fi

mkdir -p "${CACHE_ROOT}/huggingface" \
         "${CACHE_ROOT}/torch" \
         "${CACHE_ROOT}/modelscope" \
         "${CACHE_ROOT}/pip" \
         "${DATA_DISK}/datasets" \
         "${DATA_DISK}/weights"

echo "=== [2/4] 将模型与包缓存持久化写入 ~/.bashrc（防止系统盘爆满） ==="
MARKER="# >>> full-duplex-speech autodl cache >>>"
if ! grep -q "${MARKER}" "${HOME}/.bashrc" 2>/dev/null; then
  cat >> "${HOME}/.bashrc" <<EOF

${MARKER}
export HF_HOME="${CACHE_ROOT}/huggingface"
export TORCH_HOME="${CACHE_ROOT}/torch"
export MODELSCOPE_CACHE="${CACHE_ROOT}/modelscope"
export PIP_CACHE_DIR="${CACHE_ROOT}/pip"
export HF_ENDPOINT="https://hf-mirror.com"
alias turbo='source /etc/network_turbo'
# <<< full-duplex-speech autodl cache <<<
EOF
  echo "已写入 ~/.bashrc，请稍后执行: source ~/.bashrc"
else
  echo "~/.bashrc 中已存在缓存配置，跳过写入。"
fi

export HF_HOME="${CACHE_ROOT}/huggingface"
export TORCH_HOME="${CACHE_ROOT}/torch"
export MODELSCOPE_CACHE="${CACHE_ROOT}/modelscope"
export PIP_CACHE_DIR="${CACHE_ROOT}/pip"
export HF_ENDPOINT="https://hf-mirror.com"

echo "=== [3/4] 配置当前仓库 Git 身份 ==="
git config user.name "LPW11" || true
git config user.email "LWY1459911363@gmail.com" || true

echo "=== [4/4] 检查 Conda 环境 (${ENV_NAME}) 与基础工具 ==="
if command -v conda >/dev/null 2>&1; then
  if ! conda env list | awk '{print $1}' | grep -qx "${ENV_NAME}"; then
    echo "正在创建 Conda 环境: ${ENV_NAME} (python=3.10)..."
    conda create -y -n "${ENV_NAME}" python=3.10
  else
    echo "Conda 环境 ${ENV_NAME} 已存在。"
  fi
  echo "提示：激活环境后按需安装对应周次依赖："
  echo "  conda activate ${ENV_NAME}"
  echo "  pip install torch torchaudio matplotlib pandas jupyter soundfile"
else
  echo "[INFO] 未检测到 conda，可直接使用系统 Python 或 python -m venv ${DATA_DISK}/venvs/${ENV_NAME}"
fi

echo ""
echo "=== 初始化完成 ==="
echo "GPU 状态检查："
nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv || true
echo "下次如需拉取 GitHub / HuggingFace，可运行: source /etc/network_turbo"
