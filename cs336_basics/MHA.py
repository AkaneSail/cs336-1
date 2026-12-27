import math

import torch

from torch import nn
from cs336_basics.linear import Linear
from cs336_basics.rope import Rope
from einops import rearrange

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


class MultiHeadAttention(nn.Module):
    def __init__(self, d_model: int, num_heads: int, bias: bool = False,
                 context_length=None, theta=None,
                 device=None, dtype=None):
        super().__init__()

        self.d_model = d_model
        self.num_heads = num_heads
        self.d_k = d_model // num_heads

        # self.w_qkv = Linear(d_model, 3 * d_model) # 所有头的 qkv 矩阵合并成一个大矩阵: 输出维度 out_dim = num_heads * d_head * 3
        self.q_proj = Linear(d_model, d_model, device=device, dtype=dtype)
        self.k_proj = Linear(d_model, d_model, device=device, dtype=dtype)
        self.v_proj = Linear(d_model, d_model, device=device, dtype=dtype)


        self.w_output = Linear(d_model, d_model) # 输出投影矩阵

        if theta is not None and context_length is not None:
            self.rope = Rope(theta, self.d_k, context_length, device = device)
        else:
            self.rope = None

    def forward(self, x: torch.Tensor, token_positions: torch.Tensor) -> torch.Tensor:
        # qkv = self.w_qkv(x)  # (B, S, d_model) -> (B, S, 3*d_model)


        # 拆分多头：把 d_model 拆成 h d，d 放到 seq 前面，匹配 rope 的代码
        q = rearrange(self.q_proj(x), '... s (h d) -> ... h s d', h=self.num_heads)
        k = rearrange(self.k_proj(x), '... s (h d) -> ... h s d', h=self.num_heads)
        v = rearrange(self.v_proj(x), '... s (h d) -> ... h s d', h=self.num_heads)

        seq_len = x.shape[-2]

        if self.rope is not None:
            if token_positions is None:
                token_positions = torch.arange(seq_len, device=x.device)  # 未传入位置时默认连续位置 0,1,2...seq_len‑1
            q = self.rope(q, token_positions)
            k = self.rope(k, token_positions)

        # 使用 tril(lower triangle) 构造下三角矩阵，下三角位置为全 1，其他位置为全 0
        mask = torch.tril(torch.ones((seq_len, seq_len),
                                     device=q.device)).bool()  # 掩码矩阵 (seq_len, seq_len)：只允许看当前以及历史 token，不能看未来 token

        output_head = scaled_dot_product_attention(q, k, v,
                                                   mask)  # (B, n_head, S, d_head) -> (B, n_head, S, d_head)，B 和 n_head 均为批次维度，执行广播操作

        output_head = rearrange(output_head,
                                "... num_heads seq d_head -> ... seq (num_heads d_head)")  # 多头结果拼接: (B, n_heads, S, d_head) → (B, S, n_heads*d_head=d_model)

        output = self.w_output(output_head)  # 输出层投影: (B, S, d_model) -> (B, S, d_model)

        return output
