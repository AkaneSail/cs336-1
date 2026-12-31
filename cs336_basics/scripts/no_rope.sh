#!/usr/bin/env bash
# 消融实验：移除 RoPE（NoPE）。
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

export OUT_DIR="${OUT_DIR:-$REPO_ROOT/data/out/TinyStories_ablation_no_rope}"

exec bash "$SCRIPT_DIR/main.sh" --no_rope "$@"
