import torch
from torch import nn
from cs336_basics.linear import Linear

class SwiGLU(nn.Module):
    def __init__(self, d_model: int, d_ff: int, device=None, dtype=None):
        super().__init__()
        '''
        W1: [... d_ff d_model]
        W3: [... d_ff d_model]
        W2: [... d_model d_ff]
        '''
        self.d_model = d_model
        self.d_ff = d_ff

        # W1 负责门控，W3 提供被调节的信息，最后再使用 W2 降维。
        # W1, W3 将输入的 d_model 升维到 d_ff
        self.w1 = Linear(d_model, d_ff, device, dtype)
        self.w3 = Linear(d_model, d_ff, device, dtype)

        # W2 d_ff -> d_model
        self.w2 = Linear(d_ff, d_model, device, dtype)

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        # SiLU(x)
        temp = self.w1(x)
        gate = temp * torch.sigmoid(temp)

        signal = self.w3(x)

        return self.w2(gate * signal)

