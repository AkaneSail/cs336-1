import torch
import torch.nn as nn
from einops import rearrange, einsum

class Linear(nn.Module):
    def __init__(self, in_features, out_features, device = None, dtype = None):
        super().__init__()

        self.w = nn.Parameter(torch.empty(out_features, in_features, device = device, dtype = dtype))

        mean, std = 0, (2.0 / (in_features + out_features)) ** 0.5
        nn.init.trunc_normal_(self.w, mean = mean, std = std, a = -3*std, b = 3*std)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        '''
        y = x*W^T
        '''
        # 等价于 y = x @ w^T
        y = einsum(x, self.w, "... d_in, d_out d_in -> ... d_out")
        return y