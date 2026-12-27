import torch

def softmax(x: torch.Tensor, dim: int = -1) -> torch.Tensor:
    # 1. 为了数值稳定性，减去指定维度上的最大值
    # dim=-1 通常是 Transformer 中的隐藏层或词表维度
    x_max = torch.max(x, dim=dim, keepdim=True).values
    x_stable = x - x_max

    # 2. 计算指数
    exp_x = torch.exp(x_stable)

    # 3. 计算分母的各指数之和
    sum_exp = torch.sum(exp_x, dim=dim, keepdim=True)

    # 4. 计算最终结果
    return exp_x / sum_exp