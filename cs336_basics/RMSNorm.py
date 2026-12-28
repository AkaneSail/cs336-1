import torch
from torch import nn


class RMSNorm(nn.Module):
    def __init__(self, d_model: int, eps: float = 1e-5, device=None, dtype=None):
        super().__init__()
        # 该层初始行为就是纯粹的 RMS 归一化（恒等缩放），训练起点稳定、梯度通畅
        self.d_model = d_model
        self.w = nn.Parameter(torch.ones(d_model, device = device, dtype = dtype))
        self.eps = eps

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        # 为提高 GPU 利用率，模型权重通常采用更低精度的float16/bfloat16 存储；计算时转 float32 防止低精度下出现计算溢出、精度损失等问题
        in_dtype = x.dtype
        x = x.to(torch.float32)

        # 计算均方根
        rms = (x.square().sum(dim=-1, keepdim=True) / self.d_model + self.eps) ** 0.5 # (..., 1)
        result = x / rms * self.w # (..., d_model) / (..., 1) * (d_model) -> (..., d_model)

        return result.to(in_dtype)
