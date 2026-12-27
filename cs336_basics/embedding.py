import torch
from torch import nn


class Embedding(nn.Module):
    def __init__(self, num_embeddings, embedding_dim: int, device=None, dtype=None):
        super().__init__()
        self.w = nn.Parameter(torch.randn(num_embeddings, embedding_dim, device=device, dtype=dtype))

        nn.init.trunc_normal_(self.w, mean = 0,std=1, a = -3, b = 3)

    def forward(self, token_id: torch.Tensor) -> torch.Tensor:
        # 根据 token_id 获取向量
        return self.w[token_id]