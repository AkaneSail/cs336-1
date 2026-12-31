#!/usr/bin/env bash
# 消融实验：移除 RMSNorm。
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"

export OUT_DIR="${OUT_DIR:-$REPO_ROOT/data/out/TinyStories_ablation_no_rms_norm}"

exec bash "$SCRIPT_DIR/main.sh" --no_rms_norm "$@"
