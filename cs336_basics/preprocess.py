"""将原始文本语料编码为训练所需的 uint16 token 二进制文件。"""

from __future__ import annotations

import argparse
import json
import os
import time
from collections.abc import Iterator, Sequence
from pathlib import Path

import numpy as np

from cs336_basics.tokenizer import BPETokenizer
from cs336_basics.train_bpe import bytes_to_unicode


def load_tokenizer(
    vocab_path: Path,
    merges_path: Path,
    special_tokens: Sequence[str],
) -> BPETokenizer:
    """从 save_tokenizer_files 生成的 vocab.json / merges.txt 加载分词器。"""
    byte_decoder = {char: byte for byte, char in bytes_to_unicode().items()}

    with open(vocab_path, encoding="utf-8") as f:
        vocab_raw = json.load(f)

    vocab: dict[int, bytes] = {}
    for token_id, token in vocab_raw.items():
        try:
            vocab[int(token_id)] = bytes(byte_decoder[c] for c in token)
        except KeyError as exc:
            raise ValueError(f"词表中包含无法还原的字符 {exc.args[0]!r} (token {token_id})") from exc

    merges: list[tuple[bytes, bytes]] = []
    with open(merges_path, encoding="utf-8") as f:
        for line_no, line in enumerate(f, start=1):
            line = line.rstrip("\r\n")
            if not line or line.startswith("#"):
                continue
            parts = line.split(" ")
            if len(parts) != 2:
                raise ValueError(f"{merges_path}:{line_no} 不是合法的合并规则: {line!r}")
            try:
                left = bytes(byte_decoder[c] for c in parts[0])
                right = bytes(byte_decoder[c] for c in parts[1])
            except KeyError as exc:
                raise ValueError(f"{merges_path}:{line_no} 包含无法还原的字符 {exc.args[0]!r}") from exc
            merges.append((left, right))

    tokenizer = BPETokenizer(vocab, merges, list(special_tokens))

    missing = [
        token
        for token in special_tokens
        if token.encode("utf-8") not in tokenizer.byte_to_id
    ]
    if missing:
        raise ValueError(f"词表中缺少特殊 token: {missing}；请确认训练词表时已加入它们")

    if max(vocab) >= 2**16:
        raise ValueError(
            f"词表最大 ID 为 {max(vocab)}，超出 uint16 范围；train.py 需要 uint16 数据"
        )

    return tokenizer


def iter_encoded_ids(
    tokenizer: BPETokenizer,
    input_path: Path,
    chunk_chars: int,
) -> Iterator[int]:
    """
    流式编码语料。

    只在完整的特殊 token 处切分文本，因此块边界不会切断普通文本的 BPE
    合并，结果与对整篇文本调用 tokenizer.encode 一致。
    """
    if tokenizer.special_regex is None:
        # 没有特殊 token 时无法安全地流式切分，只能一次性编码整篇文本。
        with open(input_path, encoding="utf-8") as f:
            yield from tokenizer.encode(f.read())
        return

    # 块末尾最多保留 max_len - 1 个字符，避免把跨块的完整特殊 token 切开。
    tail_chars = max(len(token) for token in tokenizer.special_tokens) - 1
    carry = ""

    with open(input_path, encoding="utf-8") as f:
        while True:
            chunk = f.read(chunk_chars)
            if not chunk:
                break

            buffer = carry + chunk
            cutoff = len(buffer) - tail_chars
            last_end = 0

            for match in tokenizer.special_regex.finditer(buffer):
                if match.end() > cutoff:
                    break
                if match.start() > last_end:
                    yield from tokenizer.encode(buffer[last_end : match.start()])
                yield tokenizer.byte_to_id[match.group().encode("utf-8")]
                last_end = match.end()

            carry = buffer[last_end:]

    if carry:
        yield from tokenizer.encode(carry)


def write_token_bin(
    tokenizer: BPETokenizer,
    input_path: Path,
    output_path: Path,
    *,
    chunk_chars: int,
    write_batch_tokens: int,
    progress_tokens: int,
) -> int:
    """编码 input_path 并原子地写入 output_path，返回 token 总数。"""
    output_path.parent.mkdir(parents=True, exist_ok=True)
    tmp_path = output_path.with_name(f".{output_path.name}.tmp")
    if tmp_path.exists():
        tmp_path.unlink()

    total_tokens = 0
    next_progress = progress_tokens
    start_time = time.monotonic()
    buffer: list[int] = []

    try:
        with open(tmp_path, "wb") as f:
            for token_id in iter_encoded_ids(tokenizer, input_path, chunk_chars):
                buffer.append(token_id)
                if len(buffer) >= write_batch_tokens:
                    np.asarray(buffer, dtype=np.uint16).tofile(f)
                    total_tokens += len(buffer)
                    buffer.clear()

                    if total_tokens >= next_progress:
                        elapsed = time.monotonic() - start_time
                        print(
                            f"  已编码 {total_tokens:,} tokens "
                            f"({total_tokens / max(elapsed, 1e-9):,.0f} tokens/s)",
                            flush=True,
                        )
                        next_progress += progress_tokens

            if buffer:
                np.asarray(buffer, dtype=np.uint16).tofile(f)
                total_tokens += len(buffer)

        os.replace(tmp_path, output_path)
    except BaseException:
        tmp_path.unlink(missing_ok=True)
        raise

    elapsed = time.monotonic() - start_time
    print(
        f"完成: {output_path}，{total_tokens:,} tokens，"
        f"耗时 {elapsed:.1f}s ({total_tokens / max(elapsed, 1e-9):,.0f} tokens/s)",
        flush=True,
    )
    return total_tokens


def parse_args(argv: Sequence[str] | None = None) -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="用训练好的 BPE 分词器编码文本语料为 uint16 .bin")
    parser.add_argument("--input_path", type=Path, required=True, help="原始文本文件")
    parser.add_argument("--output_path", type=Path, required=True, help="输出的 .bin 文件")
    parser.add_argument("--vocab_path", type=Path, required=True, help="训练好的 vocab.json")
    parser.add_argument("--merges_path", type=Path, required=True, help="训练好的 merges.txt")
    parser.add_argument(
        "--special_tokens",
        nargs="+",
        default=["<|endoftext|>"],
        help="分隔文档的特殊 token，默认 <|endoftext|>",
    )
    parser.add_argument(
        "--expected_vocab_size",
        type=int,
        default=None,
        help="若指定，则要求词表大小与此值一致",
    )
    parser.add_argument("--chunk_size_mb", type=float, default=4.0, help="每次读取的文本大小")
    parser.add_argument(
        "--write_batch_tokens",
        type=int,
        default=1_000_000,
        help="攒够多少 token 后写盘一次",
    )
    parser.add_argument(
        "--progress_tokens",
        type=int,
        default=10_000_000,
        help="每处理多少 token 打印一次进度",
    )
    return parser.parse_args(argv)


def main(argv: Sequence[str] | None = None) -> None:
    args = parse_args(argv)

    for path, label in [
        (args.input_path, "输入文本"),
        (args.vocab_path, "词表"),
        (args.merges_path, "合并规则"),
    ]:
        if not path.is_file():
            raise FileNotFoundError(f"找不到{label}文件: {path}")

    if args.chunk_size_mb <= 0:
        raise ValueError("--chunk_size_mb 必须大于 0")
    if args.write_batch_tokens <= 0:
        raise ValueError("--write_batch_tokens 必须大于 0")
    if args.progress_tokens <= 0:
        raise ValueError("--progress_tokens 必须大于 0")

    tokenizer = load_tokenizer(args.vocab_path, args.merges_path, args.special_tokens)
    vocab_size = len(tokenizer.vocab)
    print(f"已加载分词器: 词表大小 {vocab_size}, 合并规则 {len(tokenizer.merges)} 条", flush=True)

    if args.expected_vocab_size is not None and vocab_size != args.expected_vocab_size:
        raise ValueError(
            f"词表大小是 {vocab_size}，但训练脚本需要 {args.expected_vocab_size}。"
            "请用 vocab_size="
            f"{args.expected_vocab_size} 重新训练 BPE 分词器。"
        )

    chunk_chars = int(args.chunk_size_mb * 1024 * 1024)
    print(f"开始编码: {args.input_path} -> {args.output_path}", flush=True)
    write_token_bin(
        tokenizer,
        args.input_path,
        args.output_path,
        chunk_chars=chunk_chars,
        write_batch_tokens=args.write_batch_tokens,
        progress_tokens=args.progress_tokens,
    )


if __name__ == "__main__":
    main()
