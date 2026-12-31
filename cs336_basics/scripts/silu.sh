#!/usr/bin/env bash
# 消融实验：FFN 使用 SiLU 替代 SwiGLU。
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

export OUT_DIR="${OUT_DIR:-$REPO_ROOT/data/out/TinyStories_ablation_silu}"

exec bash "$SCRIPT_DIR/main.sh" --ffn_mode silu "$@"
