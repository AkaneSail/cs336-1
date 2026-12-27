import math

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


def scaled_dot_product_attention(
        q: torch.Tensor,
        k: torch.Tensor,
        v: torch.Tensor,
        mask: torch.Tensor = None,
) -> torch.Tensor:
    d_k = q.size(-1)
    '''
    Q: [... n dk]
    k: [... m dk]
    v: [... m dv]
    '''
    # 计算 Q @ K^T， 结果为 Q 的行数 + K 的列数
    scores = torch.einsum('...n k, ...m k -> ...nm', q, k) / math.sqrt(d_k)

    if mask is not None:
        scores = scores.masked_fill(mask == 0, float('-inf'))

    scores = softmax(scores, dim=-1)

    attention = torch.einsum('...n m, ...m v -> ...n v', scores, v)

    return attention