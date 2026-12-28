import torch
from torch import nn
from .MHA import MultiHeadAttention
from .RMSNorm import RMSNorm
from .SwiGLU import SwiGLU
from .linear import Linear
class TransformBlock(nn.Module):
    def __init__(self, d_model: int, num_heads: int,
                 d_ff: int,
                 context_length: int,
                 theta: float,
                 device = None, dtype = None,
                 norm_mode: str = "pre",
                 ffn_mode: str = "swiglu"):
        super().__init__()
        self.norm_mode = norm_mode
        self.ffn_mode = ffn_mode

        # 初始化 mha
        self.mha = MultiHeadAttention(d_model, num_heads, False,context_length, theta, device, dtype)

        # 传入 RMSNorm
        self.ln1 = RMSNorm(d_model ,device = device, dtype = dtype)
        self.ln2 = RMSNorm(d_model, device = device, dtype = dtype)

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
            x = self.ln1(self.mha(self.ln1(x), token_positions))
            x = self.ln2(x + self.ffn(x))

        return x



