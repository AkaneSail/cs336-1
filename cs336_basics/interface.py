import torch
import argparse
import os
import json
import sys
from pathlib import Path
from cs336_basics.tokenizer import BPETokenizer
from cs336_basics.transformer import TransformerLM
from cs336_basics.train_bpe import bytes_to_unicode


PROJECT_ROOT = Path(__file__).resolve().parents[1]


def load_trained_tokenizer(vocab_path, merges_path, special_tokens=None):
    """
    加载训练好的 BPE 分词器
    """
    if special_tokens is None:
        special_tokens = ["<|endoftext|>"]

    if not os.path.exists(vocab_path) or not os.path.exists(merges_path):
        print(f"错误: 找不到分词器文件。\nVocab: {vocab_path}\nMerges: {merges_path}")
        sys.exit(1)
    
    
    byte_encoder = bytes_to_unicode()
    byte_decoder = {v: k for k, v in byte_encoder.items()}

    with open(vocab_path, encoding="utf-8") as f:
        vocab_raw = json.load(f)
        # 将可见字符串还原为原始 bytes
        vocab = {
            int(k): bytes([byte_decoder[c] for c in v]) 
            for k, v in vocab_raw.items()
        }
    
    merges = []
    with open(merges_path, encoding="utf-8") as f:
        for line_no, line in enumerate(f, start=1):
            line = line.rstrip("\r\n")
            if not line:
                continue
            parts = line.split(" ")
            if len(parts) != 2:
                raise ValueError(f"{merges_path}:{line_no} 不是合法的合并规则: {line!r}")
            # 还原 p1, p2 为 bytes
            p1 = bytes([byte_decoder[c] for c in parts[0]])
            p2 = bytes([byte_decoder[c] for c in parts[1]])
            merges.append((p1, p2))

    tokenizer = BPETokenizer(vocab, merges, special_tokens)
    missing = [
        token for token in special_tokens
        if token.encode("utf-8") not in tokenizer.byte_to_id
    ]
    if missing:
        raise ValueError(f"词表中缺少特殊 token: {missing}")
    return tokenizer



def main():
    parser = argparse.ArgumentParser(description="CS336 Transformer Inference Script")
    # --- 模型参数  ---
    parser.add_argument("--vocab_size", type=int, default=10000)
    parser.add_argument("--context_length", type=int, default=256)
    parser.add_argument("--d_model", type=int, default=512)
    parser.add_argument("--num_layers", type=int, default=4)
    parser.add_argument("--num_heads", type=int, default=16)
    parser.add_argument("--d_ff", type=int, default=1344) # 注意：SwiGLU 的维度通常是特殊的
    parser.add_argument("--rope_theta", type=float, default=10000.0)
    parser.add_argument("--no_rms_norm", action="store_true", help="训练时是否关闭了 RMSNorm")
    parser.add_argument("--norm_mode", type=str, default="pre", choices=["pre", "post"])
    parser.add_argument("--no_rope", action="store_true", help="训练时是否关闭了 RoPE")
    parser.add_argument("--ffn_mode", type=str, default="swiglu", choices=["swiglu", "silu"])
    
    # --- 生成参数 ---
    parser.add_argument("--checkpoint_path", type=str, required=True, help="ckpt.pt 的路径")
    parser.add_argument(
        "--tokenizer_dir",
        type=str,
        default=str(PROJECT_ROOT / "data" / "TinyStoriesV2-GPT4-train"),
    )
    parser.add_argument("--temperature", type=float, default=0.8, help="温度：越低越保守，越高越随机")
    parser.add_argument("--top_p", type=float, default=0.9, help="Nucleus Sampling 阈值")
    parser.add_argument("--max_new_tokens", type=int, default=100, help="生成的最大长度")
    default_device = (
        "cuda"
        if torch.cuda.is_available()
        else "mps"
        if torch.backends.mps.is_available()
        else "cpu"
    )
    parser.add_argument("--device", type=str, default=default_device)
    
    args = parser.parse_args()
    if args.temperature < 0:
        parser.error("--temperature 不能为负数")
    if not 0 < args.top_p <= 1:
        parser.error("--top_p 必须在 (0, 1] 范围内")
    if args.max_new_tokens < 0:
        parser.error("--max_new_tokens 不能为负数")

    # 加载 Tokenizer
    vocab_path = os.path.join(args.tokenizer_dir, "vocab.json")
    merges_path = os.path.join(args.tokenizer_dir, "merges.txt")
    tokenizer = load_trained_tokenizer(vocab_path, merges_path)
    if len(tokenizer.vocab) != args.vocab_size:
        print(
            f"错误: 分词器词表大小是 {len(tokenizer.vocab)}，"
            f"但模型配置 --vocab_size={args.vocab_size}，两者必须一致。"
        )
        sys.exit(1)
    
    # 获取 EOS Token ID 用于提前停止
    eos_token_id = tokenizer.byte_to_id.get(b"<|endoftext|>", None)

    # 初始化模型架构
    print(f"正在初始化模型 (d_model={args.d_model}, layers={args.num_layers})...")
    actual_rope_theta = None if args.no_rope else args.rope_theta
    use_rms_norm = not args.no_rms_norm
    model = TransformerLM(
        vocab_size=args.vocab_size,
        context_length=args.context_length,
        d_model=args.d_model,
        num_layers=args.num_layers,
        num_heads=args.num_heads,
        d_ff=args.d_ff,
        rope_theta=actual_rope_theta,
        device=args.device,
        use_rms_norm=use_rms_norm,
        norm_mode=args.norm_mode,
        ffn_mode=args.ffn_mode,
    )
    print(
        f"Model Config: Norm={args.norm_mode}, UseNorm={use_rms_norm}, "
        f"FFN={args.ffn_mode}, RoPE={not args.no_rope}"
    )

    # 加载权重
    print(f"正在加载权重: {args.checkpoint_path}")
    if not os.path.exists(args.checkpoint_path):
        print("错误: 找不到 Checkpoint 文件")
        sys.exit(1)

    # 注意：save_checkpoint 保存的是一个 dict，我们需要提取 model_state_dict
    checkpoint = torch.load(args.checkpoint_path, map_location=args.device)
    if "model_state_dict" in checkpoint:
        state_dict = checkpoint["model_state_dict"]
    else:
        state_dict = checkpoint # 兼容直接保存 state_dict 的情况
        
    try:
        model.load_state_dict(state_dict)
    except RuntimeError as e:
        print(f"权重加载失败！请检查模型参数是否与训练时一致。\n详细错误: {e}")
        sys.exit(1)

    model.to(args.device)
    model.eval() # 切换到评估模式
    print("模型加载完成！")

    # 交互式生成循环
    print("\n" + "="*30)
    print("开始对话 (输入 'q' 或 'exit' 退出)")
    print("="*30 + "\n")

    while True:
        try:
            user_input = input("Prompt > ")
            if user_input.lower() in ["q", "exit", "quit"]:
                break
            
            if not user_input.strip():
                continue

            # 编码输入
            input_ids = tokenizer.encode(user_input)
            if not input_ids:
                continue
            input_tensor = torch.tensor([input_ids], dtype=torch.long, device=args.device)

            # 生成
            with torch.no_grad():
                output_ids = model.generate(
                    input_tensor,
                    max_new_tokens=args.max_new_tokens,
                    eos_token_id=eos_token_id,
                    temperature=args.temperature,
                    top_p=args.top_p
                )

            # 只解码新生成的 tokens，并去掉 EOS 之后的内容
            new_ids = output_ids[0, input_tensor.shape[1]:].tolist()
            if eos_token_id is not None and eos_token_id in new_ids:
                new_ids = new_ids[: new_ids.index(eos_token_id)]
            generated_text = tokenizer.decode(new_ids)
            
            print(f"\nResponse:\n{generated_text}\n")
            print("-" * 30)

        except (KeyboardInterrupt, EOFError):
            print("\n退出...")
            break

if __name__ == "__main__":
    main()
