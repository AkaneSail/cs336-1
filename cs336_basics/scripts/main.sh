#!/usr/bin/env bash
# 启动 TinyStories 基线预训练。
# 用法：bash cs336_basics/scripts/main.sh [train.py 的额外参数，会覆盖下面的默认值]
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"
cd "$REPO_ROOT"

# 可通过环境变量覆盖的路径与运行配置。
TRAIN_DATA_PATH="${TRAIN_DATA_PATH:-$REPO_ROOT/data/TinyStoriesV2-GPT4-train.bin}"
VALID_DATA_PATH="${VALID_DATA_PATH:-$REPO_ROOT/data/TinyStoriesV2-GPT4-valid.bin}"
OUT_DIR="${OUT_DIR:-$REPO_ROOT/data/out/TinyStories_baseline}"
# 留空时由 train.py 按数据集/batch/学习率/消融/seed 自动生成 Run 名称。
RUN_NAME="${RUN_NAME:-}"
SWANLAB_PROJECT_NAME="${SWANLAB_PROJECT_NAME:-cs336-pretraining-TinyStories-Ablations}"
# 默认在线记录，API Key 从项目根目录的 .env 读取；也可改为 local/offline/disabled。
SWANLAB_MODE="${SWANLAB_MODE:-online}"
SWANLAB_LOG_DIR="${SWANLAB_LOG_DIR:-${SWANLAB_LOGDIR:-$REPO_ROOT/data/swanlab}}"
# auto 时由 train.py 自动选择 cuda/mps/cpu；也可以显式指定 cpu/mps/cuda。
DEVICE="${DEVICE:-auto}"

# train.py 读取的是 uint16 的 token 二进制文件，不是原始 .txt。
for data_path in "$TRAIN_DATA_PATH" "$VALID_DATA_PATH"; do
    if [[ ! -f "$data_path" ]]; then
        echo "错误：找不到分词后的数据文件：$data_path" >&2
        echo "训练数据必须是 uint16 格式的 token 二进制文件。" >&2
        echo "请先完成分词，或用 TRAIN_DATA_PATH / VALID_DATA_PATH 指定已有文件。" >&2
        exit 1
    fi
done

export SWANLAB_MODE
export SWANLAB_PROJECT_NAME
export SWANLAB_LOG_DIR
export SWANLAB_LOGDIR="$SWANLAB_LOG_DIR"

args=(
    --train_data_path "$TRAIN_DATA_PATH"
    --valid_data_path "$VALID_DATA_PATH"
    --out_dir "$OUT_DIR"
    --swanlab_project "$SWANLAB_PROJECT_NAME"
    --swanlab_mode "$SWANLAB_MODE"
    --swanlab_log_dir "$SWANLAB_LOG_DIR"
    --vocab_size 10000
    --context_length 256
    --d_model 512
    --num_layers 4
    --num_heads 16
    --d_ff 1344
    --batch_size 64
    --lr 6e-4
    --min_lr 6e-5
    --warmup_iters 700
    --max_iters 5000
    --max_norm 1.0
)

if [[ "$DEVICE" != "auto" ]]; then
    args+=(--device "$DEVICE")
fi

if [[ -n "$RUN_NAME" ]]; then
    args+=(--run_name "$RUN_NAME")
fi

exec uv run python -m cs336_basics.train "${args[@]}" "$@"
