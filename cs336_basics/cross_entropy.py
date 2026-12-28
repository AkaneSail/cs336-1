import torch


def cross_entropy(logits: torch.Tensor, targets: torch.Tensor) -> torch.Tensor:
    """
    计算交叉熵损失。

    参数:
        logits: 预测的分数，形状为 (..., vocab_size)
        targets: 目标 ID，形状为 (...)

    返回:
        平均损失标量。
    """

    # 取出最后一个维度的最大值，方便后面稳定数值
    m = torch.max(logits, dim=-1, keepdim=True).values

    # 提取目标位置的 Logits (o_y)
    # 使用 gather 函数从 logits 中根据 targets 提取对应的分值
    # logits: (Batch, Seq, Vocab) -> targets: (Batch, Seq)
    # 我们需要将 targets 升维成 (Batch, Seq, 1) 才能用 gather
    target_logits = torch.gather(logits, dim=-1, index=targets.unsqueeze(-1)).squeeze(-1)

    # 计算 Log-Sum-Exp 项
    # 这里应用了公式: M + log(sum(exp(o - M)))
    # 注意：为了防止 sum 结果为 0 导致 log(-inf)，这里的减法已经保证了 exp 的最大值是 e^0 = 1
    # shifted_logits: (Batch, Seq, Vocab)
    shifted_logits = logits - m
    # log_sum_exp:(Batch, Seq)
    log_sum_exp = m.squeeze(-1) + torch.log(torch.sum(torch.exp(shifted_logits), dim=-1))

    # 计算单个 Token 的损失: log_sum_exp - o_y
    loss = log_sum_exp - target_logits

    return torch.mean(loss)