import torch
from torch import nn
from .MHA import MultiHeadAttention
from .RMSNorm import RMSNorm
from .SwiGLU import SwiGLU
from .linear import Linear
from .embedding import Embedding
class TransformBlock(nn.Module):
    def __init__(self, d_model: int, num_heads: int,
                 d_ff: int,
                 context_length: int,
                 theta: float,
                 device = None, dtype = None,
                 use_rms_norm: bool = True,
                 norm_mode: str = "pre",
                 ffn_mode: str = "swiglu"):
        super().__init__()
        self.norm_mode = norm_mode
        self.ffn_mode = ffn_mode

        # 初始化 mha
        self.mha = MultiHeadAttention(d_model, num_heads, False,context_length, theta, device, dtype)

        # 传入 RMSNorm
        if use_rms_norm:
            self.ln1 = RMSNorm(d_model ,device = device, dtype = dtype)
            self.ln2 = RMSNorm(d_model, device = device, dtype = dtype)
        else:
            self.ln1 = nn.Identity()
            self.ln2 = nn.Identity()

        # 初始化 ffn
        if ffn_mode == "swiglu":
            self.ffn = SwiGLU(d_model, d_ff, device, dtype)
        elif ffn_mode == "silu":
            d_ff = 4 * d_model
            self.ffn = nn.Sequential(
                Linear(d_model, d_ff, device, dtype),
                nn.SiLU(),
                Linear(d_ff, d_model, device, dtype),
            )
        else:
            raise ValueError("ffn_mode must be either swiglu or silu")

    def forward(self, x: torch.Tensor, token_positions: torch.Tensor = None) -> torch.Tensor:
        # 𝑦 = 𝑥 + MultiHeadSelfAttention(RMSNorm(𝑥)).
        if self.norm_mode == "pre":
            x = x + self.mha(self.ln1(x), token_positions)
            x = x + self.ffn(self.ln2(x))
        # 原版 transformer
        elif self.norm_mode == "post":
            x = self.ln1(x + self.mha(x, token_positions))
            x = self.ln2(x + self.ffn(x))

        return x


class TransformerLM(nn.Module):
    def __init__(self, vocab_size: int,
                 context_length: int,
                 d_model: int,
                 num_layers: int,
                 num_heads: int,
                 d_ff: int,
                 rope_theta: float,
                 device = None,
                 dtype = None,
                 use_rms_norm: bool = True, 
                 norm_mode: str = "pre",
                 ffn_mode: str = "swiglu"):
        super().__init__()

        self.context_length = context_length
        self.d_model = d_model
        self.num_layers = num_layers
        self.num_heads = num_heads

        self.embedding = Embedding(vocab_size, d_model, device, dtype)

        # 构建多层 transformer
        self.layers = nn.ModuleList([
            TransformBlock(d_model,
                           num_heads,
                           d_ff,
                           context_length,
                           rope_theta,
                           device = device,
                           dtype = dtype,
                           use_rms_norm = use_rms_norm,
                           norm_mode = norm_mode,
                           ffn_mode = ffn_mode)
            for _ in range(num_layers)
        ])

        if use_rms_norm:
            self.ln_final = RMSNorm(d_model, device = device, dtype = dtype)
        else:
            self.ln_final = nn.Identity()
        # 最后一层线性变化输出词表
        self.final = Linear(d_model, vocab_size, device = device, dtype = dtype)

    def forward(self, token_ids: torch.Tensor) -> torch.Tensor:

        batch_size = token_ids.shape[0]
        seq_len = token_ids.shape[1]

        token_positions = torch.arange(seq_len, device=token_ids.device).unsqueeze(0).expand(batch_size, seq_len)

        x = self.embedding(token_ids)

        for layer in self.layers:
            x = layer(x, token_positions = token_positions)

        x = self.ln_final(x)
        return self.final(x)


