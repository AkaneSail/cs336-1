= 4 训练 Transformer 语言模型

现在我们已经掌握了预处理数据（通过 tokenizer）和模型（Transformer）的步骤。剩下的是构建支持训练所需的全部代码：包括以下内容：

- *损失*：需要定义损失函数（交叉熵）。
- *优化器*：需要定义用于最小化该损失的优化器（AdamW）。
- *训练循环*：需要加载数据、保存检查点和管理训练的全部支撑基础设施。

== 4.1 交叉熵损失

回顾一下，Transformer 语言模型为每个长度为 $m + 1$ 的序列 $x$ 以及 $i = 1, dots, m$ 定义了分布 $p_theta (x_(i+1) | x_(1:i))$。给定由长度为 $m + 1$ 的序列组成的训练集 $D$，我们定义标准的交叉熵（负对数似然）损失函数：

$ ell (theta; D) = frac(1, |D| m) sum_(x in D) sum_(i=1)^m - log p_theta (x_(i+1) | x_(1:i)). $

（注意，Transformer 的一次前向传播即可得到所有 $i = 1, dots, m$ 的 $p_theta (x_(i+1) | x_(1:i))$。）具体而言，Transformer 为每个位置 $i$ 计算 logits $o_i in RR^("vocab_size")$，这给出：#footnote[注意，$o_i[k]$ 表示向量 $o_i$ 中索引 $k$ 处的值。]

$ p(x_(i+1) | x_(1:i)) = "softmax"(o_i)[x_(i+1)] = frac(exp(o_i[x_(i+1)]), sum_(a=1)^("vocab_size") exp(o_i[a])). $

交叉熵损失通常是针对 logits 向量 $o_i in RR^("vocab_size")$ 和目标 $x_(i+1)$ 定义的。#footnote[这对应于 $x_(i+1)$ 上的 Dirac delta 分布与预测的 $"softmax"(o_i)$ 分布之间的交叉熵。]

实现交叉熵损失时，需要像在 softmax 中那样小心处理数值问题。

#problem("问题（cross_entropy）：实现交叉熵（1 分）")[
  *交付物：* 编写一个函数来计算交叉熵损失；该函数接收预测的 logits（$o_i$）和目标（$x_(i+1)$），并计算交叉熵 $ell_i = - log "softmax"(o_i)[x_(i+1)]$。你的函数应处理以下情况：

  - 减去最大元素以保证数值稳定性。
  - 尽可能消去 log 和 exp。
  - 处理任意额外的批维度，并返回批次上的平均值。与第 3.2 节一样，我们假设类批维度总是排在最前面，位于词表大小维度之前。

  实现 `adapters.run_cross_entropy`，然后运行 `uv run pytest -k test_cross_entropy` 来测试你的实现。
]

*困惑度（Perplexity）*

交叉熵足以用于训练，但在评估模型时，我们还希望报告困惑度（perplexity）。对于长度为 $m$ 的序列，记其交叉熵损失为 $ell_1, dots, ell_m$：

$ "perplexity" = exp(frac(1, m) sum_(i=1)^m ell_i). $

== 4.2 SGD 优化器

既然已经有了损失函数，我们就开始探索优化器。最简单的基于梯度的优化器是随机梯度下降（Stochastic Gradient Descent，SGD）。我们从随机初始化的参数 $theta_0$ 开始。然后对每一步 $t = 0, dots, T - 1$，执行以下更新：

$ theta_(t+1) <- theta_t - alpha_t nabla L(theta_t; B_t), $

其中 $B_t$ 是从数据集 $D$ 中随机采样的一批数据；学习率 $alpha_t$ 和批大小 $|B_t|$ 是超参数。

=== 4.2.1 在 PyTorch 中实现 SGD

为了实现优化器，我们将继承 PyTorch 的 `torch.optim.Optimizer` 类。`Optimizer` 子类必须实现两个方法：

`def __init__(self, params, ...)` 应初始化你的优化器。这里，`params` 是将要优化的参数集合（或者参数组，以便用户对模型的不同部分使用不同的超参数，例如不同的学习率）。务必将 `params` 传给基类的 `__init__` 方法，基类会保存这些参数供 `step` 使用。你可以根据优化器的不同接收额外的参数（例如学习率就是常见的一个），并将它们以字典的形式传给基类构造函数，其中键是你为这些参数选择的名称（字符串）。

`def step(self)` 应执行一次参数更新。在训练循环中，它会在反向传播之后被调用，因此你可以获取最近一个批次的梯度。该方法应遍历每个参数张量 `p`，并原地修改它们，即设置 `p.data`（它保存着与该参数关联的张量），其更新依据是梯度 `p.grad`（如果存在），即表示损失关于该参数的梯度的张量。

PyTorch 优化器 API 有一些细微之处，因此用示例来解释会更容易。为了让示例更丰富，我们将实现 SGD 的一个小变体：学习率随训练衰减，从初始学习率 $alpha$ 开始，并随着时间推移采取越来越小的步长：

$ theta_(t+1) = theta_t - frac(alpha, sqrt(t + 1)) nabla L(theta_t; B_t) $

我们来看看如何将这个版本的 SGD 实现为 PyTorch 的 `Optimizer`：

```python
from collections.abc import Callable, Iterable
from typing import Optional
import torch
import math

class SGD(torch.optim.Optimizer):
    def __init__(self, params, lr=1e-3):
        if lr < 0:
            raise ValueError(f"Invalid learning rate: {lr}")
        defaults = {"lr": lr}
        super().__init__(params, defaults)

    def step(self, closure: Optional[Callable] = None):
        loss = None if closure is None else closure()
        for group in self.param_groups:
            lr = group["lr"] # 获取学习率。
            for p in group["params"]:
                if p.grad is None:
                    continue

                state = self.state[p] # 获取与 p 关联的状态。
                t = state.get("t", 0) # 从状态中获取迭代次数；若不存在则为 0。
                grad = p.grad.data # 获取损失关于 p 的梯度。
                p.data -= lr / math.sqrt(t + 1) * grad # 原地更新权重张量。
                state["t"] = t + 1 # 递增迭代次数。

        return loss
```

在 `__init__` 中，我们把参数以及默认超参数传给基类构造函数（参数可能以组的形式传入，每组使用不同的超参数）。如果参数只是一个由 `torch.nn.Parameter` 对象组成的集合，基类构造函数会创建一个组，并为它分配默认超参数。然后，在 `step` 中，我们依次遍历每个参数组、组中的每个参数，并应用式（20）。在这里，我们把迭代次数作为与每个参数关联的状态保存：先读取该值，在梯度更新中使用它，然后再更新它。该 API 规定，用户可能传入一个可调用的 closure，用于在优化器执行一步更新之前重新计算损失。我们将使用的优化器并不需要它，但我们还是加上它以符合 API。

为了看看它的实际效果，我们可以使用下面这个最小的训练循环示例：

```python
weights = torch.nn.Parameter(5 * torch.randn((10, 10)))
opt = SGD([weights], lr=1)

for t in range(100):
    opt.zero_grad() # 重置所有可学习参数的梯度。
    loss = (weights**2).mean() # 计算标量损失值。
    print(loss.cpu().item())
    loss.backward() # 运行反向传播，计算梯度。
    opt.step() # 运行一步优化器更新。
```

这是训练循环的典型结构：在每次迭代中，我们会计算损失并运行一步优化器。训练语言模型时，我们的可学习参数来自模型（在 PyTorch 中，`m.parameters()` 会给出这个集合）。损失会在采样的数据批次上计算，但训练循环的基本结构是相同的。

#problem("问题（learning_rate_tuning）：调节学习率（1 分）")[
  正如我们将看到的，对训练影响最大的超参数之一就是学习率。让我们在玩具示例中实际观察一下。用另外三个学习率值：`1e1`、`1e2` 和 `1e3`，仅运行 10 次训练迭代，来运行上面的 SGD 示例。这些学习率下损失分别会发生什么？它衰减得更快、更慢，还是发散（即在训练过程中增大）？

  *交付物：* 用一到两句话回答你观察到的行为。
]

== 4.3 AdamW

现代语言模型通常使用更复杂的优化器来训练，而不是 SGD。近期使用的大多数优化器都衍生自 Adam 优化器 [D. P. Kingma et al., 2015]。我们将使用 AdamW [I. Loshchilov et al., 2019]，它在近期工作中被广泛使用。AdamW 提出了对 Adam 的修改：通过添加权重衰减（weight decay，即在每次迭代中把参数拉向 0）来改进正则化，并且这种权重衰减与梯度更新解耦。我们将按照 I. Loshchilov 等人 [23] 中的算法 2 来实现 AdamW。

AdamW 是有状态的：对于每个参数，它维护该参数一阶矩和二阶矩的运行估计。因此，AdamW 会使用额外的内存，以换取更好的稳定性和收敛性。除了学习率 $alpha$ 之外，AdamW 还有一对控制矩估计更新的超参数 $(beta_1, beta_2)$，以及一个权重衰减率 $lambda$。典型应用会把 $(beta_1, beta_2)$ 设为 $(0.9, 0.999)$，但像 LLaMA [H. Touvron et al., 2023] 和 GPT-3 [T. B. Brown et al., 2020] 这样的大语言模型通常使用 $(0.9, 0.95)$ 来训练。该算法可以写成如下形式，其中 $epsilon$ 是一个很小的值（例如 $10^(-8)$），用于在 $v$ 中出现极小的值时提高数值稳定性：

#figure(
  block(
    width: 100%,
    stroke: (top: 1pt + black, bottom: 1pt + black),
  )[
    #set text(size: 9pt)
    #set par(justify: false, leading: 0.82em, spacing: 0.5em)
    #v(0.35em)
    #text(size: 9.8pt, weight: "bold")[算法 1：AdamW 优化器]
    #v(0.2em)
    #line(length: 100%, stroke: 0.5pt)
    #v(0.3em)
    #table(
      columns: (auto, auto, 1fr),
      column-gutter: 0.65em,
      row-gutter: 0.55em,
      stroke: none,
      inset: 0pt,
      align: (right, left, left),
      [1], [$"init"(theta)$], [#text(fill: rgb("#5A5A5A"))[▷ 初始化可学习参数]],
      [2], [$m <- 0$], [#text(fill: rgb("#5A5A5A"))[▷ 一阶矩向量的初始值；形状与 $theta$ 相同]],
      [3], [$v <- 0$], [#text(fill: rgb("#5A5A5A"))[▷ 二阶矩向量的初始值；形状与 $theta$ 相同]],
      [4], [$bold("for") thin t = 1, dots, T thin bold("do")$], [],
      [5], [#h(1em)采样一批数据 $B_t$], [],
      [6], [#h(1em)$g <- nabla_theta ell (theta; B_t)$], [#text(fill: rgb("#5A5A5A"))[▷ 计算损失的梯度]],
      [7], [#h(1em)$alpha_t <- alpha frac(sqrt(1 - beta_2^t), 1 - beta_1^t)$], [#text(fill: rgb("#5A5A5A"))[▷ 计算第 $t$ 次迭代调整后的 $alpha$]],
      [8], [#h(1em)$theta <- theta - alpha lambda theta$], [#text(fill: rgb("#5A5A5A"))[▷ 应用权重衰减]],
      [9], [#h(1em)$m <- beta_1 m + (1 - beta_1) g$], [#text(fill: rgb("#5A5A5A"))[▷ 更新一阶矩估计]],
      [10], [#h(1em)$v <- beta_2 v + (1 - beta_2) g^2$], [#text(fill: rgb("#5A5A5A"))[▷ 更新二阶矩估计]],
      [11], [#h(1em)$theta <- theta - alpha_t frac(m, sqrt(v + epsilon))$], [#text(fill: rgb("#5A5A5A"))[▷ 应用经矩调整的权重更新]],
      [12], [$bold("end for")$], [],
    )
    #v(0.3em)
  ],
  caption: [算法 1：AdamW 优化器伪代码。],
  numbering: none,
  gap: 0.45em,
)

注意，$t$ 从 1 开始。现在你将实现这个优化器。

#problem("问题（adamw）：实现 AdamW（2 分）")[
  *交付物：* 将 AdamW 优化器实现为 `torch.optim.Optimizer` 的子类。你的类应在 `__init__` 中接收学习率 $alpha$，以及 $beta$、$epsilon$ 和 $lambda$ 超参数。为了帮助你保存状态，基类 `Optimizer` 为你提供了一个字典 `self.state`，它把 `nn.Parameter` 对象映射到一个字典，后者存储该参数所需的任何信息（对于 AdamW，就是矩估计）。实现 `adapters.get_adamw_cls`，并确保它通过 `uv run pytest -k test_adamw`。
]

#problem("问题（adamw_accounting）：使用 AdamW 训练的资源核算（2 分）")[
  让我们计算运行 AdamW 需要多少内存和计算量。假设每个张量都使用 `float32`。

  *(a)* 运行 AdamW 需要多少峰值内存？请根据参数、激活、梯度和优化器状态的内存占用对你的答案进行分解。用 `batch_size` 和模型超参数（`vocab_size`、`context_length`、`num_layers`、`d_model`、`num_heads`）来表示你的答案。假设 $d_"ff" = 8/3 times d_"model"$。

  为简单起见，在计算激活的内存占用时，只考虑以下组件：

  - Transformer 块
    - RMSNorm
    - 多头自注意力子层：$Q K V$ 投影、$Q K^top$ 矩阵乘法、softmax、值的加权和、输出投影。
    - 逐位置前馈网络（SwiGLU）：$W_1$、$W_2$、门控分支上的 SiLU、逐元素乘积、$W_3$
  - 最终的 RMSNorm
  - 输出 embedding
  - 对 logits 计算交叉熵

  *交付物：* 分别给出参数、激活、梯度、优化器状态的代数表达式，以及总和。

  *(b)* 将你的答案实例化到一个 GPT-2 XL 形状的模型上，得到一个只依赖于 `batch_size` 的表达式。在仍然能放入 80GB 内存的前提下，你能使用的最大批大小是多少？

  *交付物：* 一个形如 $a dot "batch_size" + b$ 的表达式（其中 $a$、$b$ 为数值），以及一个表示最大批大小的数字。

  *(c)* 运行一步 AdamW 需要多少 FLOPs？

  *交付物：* 一个代数表达式，并附简要说明。

  *(d)* 模型 FLOPs 利用率（Model FLOPs utilization，MFU）定义为观测吞吐量（每秒 token 数）与硬件理论峰值 FLOP 吞吐量之比 [A. Chowdhery et al., 2022]。NVIDIA H100 GPU 在“float32”（实际上是 TensorFloat-32，而后者实际上是“bfloat19”）运算下的理论峰值为 495 teraFLOP/s。假设你能达到 50% 的 MFU，在单块 H100 上以 1024 的批大小训练 GPT-2 XL 400K 步需要多长时间？遵循 J. Kaplan 等人 [25] 和 J. Hoffmann 等人 [26] 的做法，假设反向传播的 FLOPs 是前向传播的两倍。

  *交付物：* 训练所需的时长（以小时计），并附简要说明。
]

== 4.4 学习率调度

能带来最快损失下降的学习率取值在训练过程中往往会变化。在训练 Transformer 时，通常会使用学习率调度（learning rate schedule）：开始时使用较大的学习率，在初期更快地更新，随着模型训练逐渐衰减到较小的值。#footnote[有时也常用一种让学习率重新上升（重启）的调度，以帮助越过局部极小值。] 在本作业中，我们将实现用于训练 LLaMA [H. Touvron et al., 2023] 的余弦退火调度。

调度器就是一个函数：它接收当前步 $t$ 以及其他相关参数（例如初始学习率和最终学习率），并返回第 $t$ 步梯度更新应使用的学习率。最简单的调度是常函数，对任意 $t$ 都返回相同的学习率。

余弦退火学习率调度接收以下参数：(i) 当前迭代 $t$；(ii) 最大学习率 $alpha_"max"$；(iii) 最小（最终）学习率 $alpha_"min"$；(iv) warm-up 迭代次数 $T_w$；(v) 余弦退火的最终迭代 $T_c$。第 $t$ 次迭代的学习率定义为：

（预热）若 $t < T_w$，则

#math.equation(block: true, numbering: none, $ alpha_t = frac(t, T_w) alpha_"max". $)

（余弦退火）若 $T_w <= t <= T_c$，则

#math.equation(block: true, numbering: none, $ alpha_t = alpha_"min" + frac(1, 2) (1 + cos(frac(t - T_w, T_c - T_w) pi))(alpha_"max" - alpha_"min"). $)

（退火后）若 $t > T_c$，则

#math.equation(block: true, numbering: none, $ alpha_t = alpha_"min". $)

#problem("问题（learning_rate_schedule）：实现带 warmup 的余弦学习率调度（1 分）")[
  编写一个函数，接收 $t$、$alpha_"max"$、$alpha_"min"$、$T_w$ 和 $T_c$，并按照上面定义的调度返回学习率 $alpha_t$。然后实现 `adapters.get_lr_cosine_schedule`，并确保它通过 `uv run pytest -k test_get_lr_cosine_schedule`。
]

== 4.5 梯度裁剪

在训练过程中，我们有时会遇到产生大梯度的训练样本，这可能会破坏训练的稳定性。为了缓解这一点，实践中常用的一种技术是梯度裁剪（gradient clipping）。其思想是在每次反向传播之后、执行优化器更新之前，对梯度的范数施加限制。给定（所有参数的）梯度 $g$，我们计算其 $ell_2$ 范数 $norm(g)_2$。如果该范数小于某个最大值 $M$，则保持 $g$ 不变；否则，将 $g$ 按 $M/(norm(g)_2 + epsilon)$ 的比例缩小（其中加入一个很小的 $epsilon$，例如 $10^(-6)$，以保证数值稳定性）。注意，结果的范数会略小于 $M$。

#problem("问题（gradient_clipping）：实现梯度裁剪（1 分）")[
  编写一个实现梯度裁剪的函数。你的函数应接收一个参数列表和一个最大 $ell_2$ 范数。它应原地修改每个参数的梯度。使用 $epsilon = 10^(-6)$（PyTorch 的默认值）。然后实现适配器 `adapters.run_gradient_clipping`，并确保它通过 `uv run pytest -k test_gradient_clipping`。
]

= 5 训练循环

现在，我们终于要把到目前为止构建的主要组件组合起来：分词后的数据、模型和优化器。

== 5.1 数据加载器

分词后的数据（例如你在 `tokenizer_experiments` 中准备的数据）是单个 token 序列 $x = (x_1, dots, x_n)$。尽管源数据可能由彼此独立的文档组成（例如不同的网页或源代码文件），但一种常见做法是将它们全部拼接成单个 token 序列，并在它们之间添加分隔符（例如 `<|endoftext|>` token）。

数据加载器将其转换为一个批次流，其中每个批次包含 $B$ 个长度为 $m$ 的序列，以及与之对应的下一 token 序列（长度同样为 $m$）。例如，当 $B = 1$、$m = 3$ 时，$([x_2, x_3, x_4], [x_3, x_4, x_5])$ 可以是一个候选批次。

以这种方式加载数据可以在以下几个方面简化训练。首先，任何满足 $1 <= i <= n - m$ 的 $i$ 都能给出一个有效的训练序列，因此采样训练序列非常简单。由于所有训练序列长度相同，无需对输入序列进行填充，这提高了硬件利用率（也可通过增大批大小 $B$ 来提高）。最后，采样训练数据时也不需要加载整个数据集，因此可以轻松处理原本可能无法放入内存的大型数据集。

#problem("问题（data_loading）：实现数据加载（2 分）")[
  *交付物：* 编写一个函数，接收一个 numpy 数组 $x$（包含 token ID 的整数数组）、`batch_size`、`context_length` 和一个 PyTorch 设备字符串（例如 `'cpu'` 或 `'cuda:0'`），并返回一对张量：采样的输入序列以及对应的下一 token 目标。两个张量的形状都应为 `(batch_size, context_length)`，包含 token ID，并且都应放置在所请求的设备上。为了用我们提供的测试来检验你的实现，你需要先实现位于 `adapters.run_get_batch` 的测试适配器。然后运行 `uv run pytest -k test_get_batch` 来测试你的实现。

  #tip("低资源提示：在 CPU 或 Apple Silicon 上加载数据")[
    如果你计划在 CPU 或 Apple Silicon 上训练 LM，你需要将数据迁移到正确的设备上（同样，之后也应将模型放在同一设备上）。

    如果你使用 CPU，可以使用 `'cpu'` 设备字符串；如果在 Apple Silicon（M\* 系列芯片）上，可以使用 `'mps'` 设备字符串。

    要了解有关 MPS 的更多信息，请查看以下资源：

    - #link("https://docs.pytorch.org/docs/stable/mps.html")[https://docs.pytorch.org/docs/stable/mps.html]
    - #link("https://docs.pytorch.org/docs/stable/notes/mps.html")[https://docs.pytorch.org/docs/stable/notes/mps.html]
    - #link("https://developer.apple.com/documentation/metalperformanceshaders")[https://developer.apple.com/documentation/metalperformanceshaders]
  ]
]

如果数据集太大而无法加载到内存中，该怎么办？我们可以使用名为 `mmap` 的 Unix 系统调用，它将磁盘上的文件映射到虚拟内存，并在访问该内存位置时才惰性加载文件内容。因此，你可以“假装”整个数据集都在内存中。Numpy 通过 `np.memmap` 实现这一点（或者，如果你最初使用 `np.save` 保存数组，则可以使用 `np.load` 的 `mmap_mode='r'` 标志），它会返回一个类 numpy 数组对象，在你访问条目时按需加载它们。*在训练期间从数据集（即 numpy 数组）中采样时，务必以内存映射模式加载数据集*（通过 `np.memmap`，或 `np.load` 的 `mmap_mode='r'` 标志，具体取决于你保存数组的方式）。还要确保指定与你正在加载的数组匹配的 dtype。显式验证内存映射数据看起来是否正确（例如，不包含超出预期词表大小的值）可能会有所帮助。
