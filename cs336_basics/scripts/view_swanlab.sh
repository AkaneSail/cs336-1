#!/usr/bin/env bash
# 启动 SwanLab 本地看板，不需要账号和网络。
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"
cd "$REPO_ROOT"

SWANLAB_LOG_DIR="${SWANLAB_LOG_DIR:-${SWANLAB_LOGDIR:-$REPO_ROOT/data/swanlab}}"
SWANLAB_HOST="${SWANLAB_HOST:-127.0.0.1}"
SWANLAB_PORT="${SWANLAB_PORT:-5092}"

exec uv run swanlab watch "$SWANLAB_LOG_DIR" \
    --host "$SWANLAB_HOST" \
    --port "$SWANLAB_PORT"
