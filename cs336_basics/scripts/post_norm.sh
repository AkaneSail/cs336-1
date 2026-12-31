#!/usr/bin/env bash
# 消融实验：使用 post-norm 替代 pre-norm。
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

export OUT_DIR="${OUT_DIR:-$REPO_ROOT/data/out/TinyStories_ablation_post_norm}"

exec bash "$SCRIPT_DIR/main.sh" --norm_mode post "$@"
