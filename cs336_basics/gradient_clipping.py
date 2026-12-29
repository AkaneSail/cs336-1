import torch
from collections.abc import Iterable
def gradient_clipping(parameters: Iterable[torch.nn.Parameter], max_norm: float):
    """
    实现梯度裁剪（Global Norm Clipping）。

    参数:
        parameters: 可迭代的参数列表（通常是 model.parameters()）
        max_norm: 允许的最大梯度的 L2 范数 (M)
    """
    # 过滤没有梯度的参数
    params_with_grad = [p for p in parameters if p.grad is not None]
    if not params_with_grad:
        return

    # 计算全局 L2 范数
    # 把所有参数梯度的平方和加起来，最后开根号
    total_norm = 0.0
    for p in params_with_grad:
        # 使用 .detach() 确保计算范数的操作不计入计算图
        param_norm = torch.norm(p.grad.detach(), p=2)  # 算出当前这一层梯度的长度 L_i
        total_norm += param_norm.item() ** 2  # 把 L_i 的平方累加到总和中
    total_norm = total_norm ** 0.5

    # 检查是否超过阈值
    eps = 1e-6
    if total_norm > max_norm:
        # 计算缩放因子
        clip_coef = max_norm / (total_norm + eps)

        # 修改每个参数的梯度
        for p in params_with_grad:
            p.grad.detach().mul_(clip_coef)