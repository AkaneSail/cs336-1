#!/usr/bin/env bash
# 学习率实验：max_lr=3e-4, min_lr=3e-5（基线的 0.5 倍）。
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

export OUT_DIR="${OUT_DIR:-$REPO_ROOT/data/out/TinyStories_lr_3e-4}"

exec bash "$SCRIPT_DIR/main.sh" --lr 3e-4 --min_lr 3e-5 "$@"
