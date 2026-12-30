#!/usr/bin/env bash
# 用训练好的 BPE 分词器把 TinyStories 原始文本编码为 train.py 需要的 .bin。
#
# 可通过环境变量覆盖：
#   TOKENIZER_DIR   存放 vocab.json 与 merges.txt（或 merge.txt）的目录
#   VOCAB_SIZE      需要匹配的词表大小，默认 10000
#   CHUNK_SIZE_MB   每次读取的文本大小，默认 4
#
# 其余参数会透传给 preprocess.py。
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd -- "$SCRIPT_DIR/../.." && pwd)"
cd "$REPO_ROOT"

if [[ -z "${TOKENIZER_DIR:-}" ]]; then
    TOKENIZER_DIR="$REPO_ROOT/data/TinyStoriesV2-GPT4-train"
fi

VOCAB_SIZE="${VOCAB_SIZE:-10000}"
CHUNK_SIZE_MB="${CHUNK_SIZE_MB:-4}"
TRAIN_INPUT_PATH="${TRAIN_INPUT_PATH:-$REPO_ROOT/data/TinyStoriesV2-GPT4-train.txt}"
VALID_INPUT_PATH="${VALID_INPUT_PATH:-$REPO_ROOT/data/TinyStoriesV2-GPT4-valid.txt}"
TRAIN_OUTPUT_PATH="${TRAIN_OUTPUT_PATH:-$REPO_ROOT/data/TinyStoriesV2-GPT4-train.bin}"
VALID_OUTPUT_PATH="${VALID_OUTPUT_PATH:-$REPO_ROOT/data/TinyStoriesV2-GPT4-valid.bin}"
SPECIAL_TOKEN="${SPECIAL_TOKEN:-<|endoftext|>}"

VOCAB_PATH="$TOKENIZER_DIR/vocab.json"
if [[ ! -f "$VOCAB_PATH" ]]; then
    echo "错误：找不到词表 $VOCAB_PATH" >&2
    echo "请先用 train_bpe.py 训练包含特殊 token 的 BPE 分词器，" >&2
    echo "或用 TOKENIZER_DIR 指向存放 vocab.json / merges.txt 的目录。" >&2
    exit 1
fi

MERGES_PATH=""
for candidate in "$TOKENIZER_DIR/merges.txt" "$TOKENIZER_DIR/merge.txt"; do
    if [[ -f "$candidate" ]]; then
        MERGES_PATH="$candidate"
        break
    fi
done
if [[ -z "$MERGES_PATH" ]]; then
    echo "错误：$TOKENIZER_DIR 下找不到 merges.txt 或 merge.txt" >&2
    exit 1
fi

run_one() {
    local input_path="$1"
    local output_path="$2"
    shift 2
    if [[ ! -f "$input_path" ]]; then
        echo "错误：找不到输入文本 $input_path" >&2
        exit 1
    fi
    uv run python -m cs336_basics.preprocess \
        --input_path "$input_path" \
        --output_path "$output_path" \
        --vocab_path "$VOCAB_PATH" \
        --merges_path "$MERGES_PATH" \
        --special_tokens "$SPECIAL_TOKEN" \
        --expected_vocab_size "$VOCAB_SIZE" \
        --chunk_size_mb "$CHUNK_SIZE_MB" \
        "$@"
}

echo "分词器目录: $TOKENIZER_DIR"
run_one "$TRAIN_INPUT_PATH" "$TRAIN_OUTPUT_PATH" "$@"
run_one "$VALID_INPUT_PATH" "$VALID_OUTPUT_PATH" "$@"
