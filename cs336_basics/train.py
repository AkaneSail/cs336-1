import argparse
import os
from pathlib import Path
import torch
import numpy as np
import swanlab
from .transformer import TransformerLM
from .Optimizer import AdamW
from .gradient_clipping import gradient_clipping
from .LRScheduling import get_lr_cosine_schedule
from .data_loader import get_batch
from .checkpoint import save_checkpoint, load_checkpoint
from .cross_entropy import cross_entropy


PROJECT_ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser()
    # --- 模型基础超参数 ---
    parser.add_argument("--batch_size", type=int, default=32)
    parser.add_argument("--context_length", type=int, default=256)
    parser.add_argument("--d_model", type=int, default=512)
    parser.add_argument("--num_layers", type=int, default=4)
    parser.add_argument("--num_heads", type=int, default=8)
    parser.add_argument("--d_ff", type=int, default=2048)
    parser.add_argument("--vocab_size", type=int, default=10000)

    # --- 实验/消融 (Ablation) 开关 ---
    # Ablation 1: 移除 RMSNorm
    parser.add_argument("--no_rms_norm", action="store_true", help="Disable RMSNorm completely")
    # Ablation 2: Pre-norm vs Post-norm
    parser.add_argument("--norm_mode", type=str, default="pre", choices=["pre", "post"], help="Normalization placement")
    # Ablation 3: 移除 RoPE (NoPE)
    parser.add_argument("--no_rope", action="store_true", help="Disable Rotary Positional Embeddings")
    # Ablation 4: SwiGLU vs SiLU
    parser.add_argument("--ffn_mode", type=str, default="swiglu", choices=["swiglu", "silu"], help="Type of Feed-Forward Network")

    

    # --- 优化器超参数 ---
    parser.add_argument("--lr", type=float, default=6e-4)
    parser.add_argument("--max_iters", type=int, default=10000)
    parser.add_argument("--warmup_iters", type=int, default=1000)
    parser.add_argument("--min_lr", type=float, default=6e-5)
    parser.add_argument("--max_norm", type=float, default=1.0)
    
    # --- 路径与系统 ---
    parser.add_argument("--train_data_path", type=str, required=True)
    parser.add_argument("--valid_data_path", type=str, required=True)
    parser.add_argument("--out_dir", type=str, default=str(PROJECT_ROOT / "data" / "out"))
    default_device = (
        "cuda"
        if torch.cuda.is_available()
        else "mps"
        if torch.backends.mps.is_available()
        else "cpu"
    )
    parser.add_argument("--device", type=str, default=default_device)
    parser.add_argument("--compile", action="store_true",
                        help="使用 torch.compile 加速模型前向/反向（首次运行会多花几秒编译）")

    # --- SwanLab 设置 ---
    parser.add_argument("--swanlab_project", type=str, default="cs336-pretraining")
    parser.add_argument("--run_name", type=str, default=None, help="SwanLab 实验名称")
    parser.add_argument(
        "--swanlab_mode",
        type=str,
        default="online",
        choices=["local", "online", "offline", "disabled"],
        help="SwanLab 运行模式；online 使用 .env 中的 SWANLAB_API_KEY",
    )
    parser.add_argument(
        "--swanlab_log_dir",
        type=str,
        default=str(PROJECT_ROOT / "data" / "swanlab"),
        help="SwanLab 本地日志目录",
    )
    
    args = parser.parse_args()

    os.makedirs(args.out_dir, exist_ok=True)

    # 1. 加载数据 (使用 memmap)
    # 假设数据是以 uint16 存储的二进制文件
    if not os.path.exists(args.train_data_path):
        raise FileNotFoundError(f"Training data not found at {args.train_data_path}")
    if not os.path.exists(args.valid_data_path):
        raise FileNotFoundError(f"Validation data not found at {args.valid_data_path}")

    # np.memmap 延迟加载数据到内存，非常适合大数据集，并且将二进制文件转为 dtype （uint16） 数组
    train_data = np.memmap(args.train_data_path, dtype=np.uint16, mode='r')
    val_data = np.memmap(args.valid_data_path, dtype=np.uint16, mode='r')

    print(f"训练集大小: {len(train_data)} tokens")
    print(f"验证集大小: {len(val_data)} tokens")

    # 处理消融实验逻辑
    # 如果 no_rope 为 True，则 theta 设为 None，TransformerBlock 内部就不会初始化 RoPE
    actual_rope_theta = None if args.no_rope else 10000.0
    # use_rms_norm 逻辑取反
    use_rms_norm = not args.no_rms_norm

    # 3. 初始化模型
    model = TransformerLM(
        vocab_size=args.vocab_size, 
        context_length=args.context_length,
        d_model=args.d_model, 
        num_layers=args.num_layers,
        num_heads=args.num_heads, 
        d_ff=args.d_ff,
        rope_theta=actual_rope_theta,
        device=args.device,
        # 传入实验参数
        use_rms_norm=use_rms_norm,
        norm_mode=args.norm_mode,
        ffn_mode=args.ffn_mode
    ).to(args.device)

    print(f"Model Config: Norm={args.norm_mode}, UseNorm={use_rms_norm}, FFN={args.ffn_mode}, RoPE={not args.no_rope}")

    # 4. 初始化优化器
    optimizer = AdamW(model.parameters(), lr=args.lr, weight_decay=0.1)

    # 5. 检查点恢复逻辑
    start_iter = 0
    ckpt_path = os.path.join(args.out_dir, "ckpt.pt")
    if os.path.exists(ckpt_path):
        start_iter = load_checkpoint(ckpt_path, model, optimizer)
        print(f"Resuming from iteration {start_iter}")

    # 单独保留未包装的 model，这样保存的 state_dict 不会带 _orig_mod 前缀，
    # 评估和推理脚本可以直接加载。优化器仍然更新同一组参数。
    forward_model = torch.compile(model) if args.compile else model

    # 6. 初始化 SwanLab 监控
    swanlab.init(
        project=args.swanlab_project,
        name=args.run_name,
        mode=args.swanlab_mode,
        log_dir=args.swanlab_log_dir,
        config=vars(args),
    )

    # 7. 主训练循环
    for it in range(start_iter, args.max_iters):
        # A. 更新学习率
        lr = get_lr_cosine_schedule(it, args.lr, args.min_lr, args.warmup_iters, args.max_iters)
        for param_group in optimizer.param_groups:
            param_group['lr'] = lr

        # B. 训练步
        model.train()
        # 在 forward 之前清空梯度，避免上一步的梯度在本次 forward 期间仍占用内存。
        optimizer.zero_grad(set_to_none=True)
        x, y = get_batch(train_data, args.batch_size, args.context_length, args.device)
        
        logits = forward_model(x)
        loss = cross_entropy(logits, y)
        
        loss.backward()
        # logits 持有大块词表维度张量；backward 后立刻释放，降低下一步 forward 的峰值内存。
        del logits
        
        # 梯度裁剪
        gradient_clipping(model.parameters(), args.max_norm)
        
        optimizer.step()

        # C. 验证与日志记录
        if it % 100 == 0 or it == args.max_iters - 1:
            model.eval()
            with torch.no_grad():
                vx, vy = get_batch(val_data, args.batch_size, args.context_length, args.device)
                v_logits = forward_model(vx)
                v_loss = cross_entropy(v_logits, vy)
                train_loss = loss.item()
                val_loss = v_loss.item()
                print(f"Iter {it}: train_loss {train_loss:.4f}, val_loss {val_loss:.4f}, lr {lr:.2e}")
                swanlab.log({
                    "train/loss": train_loss, 
                    "val/loss": val_loss, 
                    "lr": lr,
                }, step=it + 1)

        # D. 保存检查点 (每 1000 步保存一次)
        if it % 1000 == 0 and it > 0:
            save_checkpoint(model, optimizer, it, ckpt_path)

    # 训练结束保存最终模型
    save_checkpoint(model, optimizer, args.max_iters, os.path.join(args.out_dir, "ckpt_final.pt"))
    swanlab.finish()

if __name__ == "__main__":
    main()
