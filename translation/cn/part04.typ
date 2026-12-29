== 3.3 基本构建模块：Linear 与 Embedding 模块

=== 3.3.1 参数初始化

有效地训练神经网络通常需要谨慎地初始化模型参数——糟糕的初始化会导致梯度消失或梯度爆炸等不良行为。Pre-norm Transformer 对初始化异常稳健，但初始化仍可能对训练速度和收敛产生显著影响。由于本作业篇幅已经很长，我们将把细节留到作业 3，这里先给出一些在大多数情况下都应表现良好的近似初始化。目前请使用：

- Linear 权重：$cal(N)(mu = 0, sigma^2 = 2/(d_"in" + d_"out"))$，在 $[-3sigma, 3sigma]$ 处截断。
- Embedding：$cal(N)(mu = 0, sigma^2 = 1)$，在 $[-3, 3]$ 处截断。
- RMSNorm：$bb(1)$。

你应使用 `torch.nn.init.trunc_normal_` 来初始化截断正态权重。

=== 3.3.2 Linear 模块

线性层是 Transformer 以及一般神经网络的基本构建模块。首先，你将实现自己的 `Linear` 类，它继承自 `torch.nn.Module` 并执行线性变换：

$ y = W x. $

请注意，与大多数现代 LLM 一样，我们不包含偏置项。

#problem("问题（linear）：实现线性模块（1 分）")[
  *交付物：* 实现一个继承自 `torch.nn.Module` 的 `Linear` 类，并执行线性变换。你的实现应遵循 PyTorch 内置 `nn.Linear` 模块的接口，只是不包含 `bias` 参数或偏置项。我们推荐如下接口：

  `def __init__(self, in_features, out_features, device=None, dtype=None)` 构造线性变换模块。此函数应接受以下参数：

  - `in_features: int`：输入的最后维度
  - `out_features: int`：输出的最后维度
  - `device: torch.device | None = None`：用于存放参数的设备
  - `dtype: torch.dtype | None = None`：参数的数据类型

  `def forward(self, x: torch.Tensor) -> torch.Tensor` 对输入应用线性变换。

  请确保：

  - 继承 `nn.Module`
  - 调用父类构造函数
  - 将参数构造并存储为 $W$（而非 $W^top$），并把它放入 `nn.Parameter`
  - 当然，不要使用 `nn.Linear` 或 `nn.functional.linear`

  关于初始化，请使用上述设置并配合 `torch.nn.init.trunc_normal_` 来初始化权重。

  要测试你的 `Linear` 模块，请在 `[adapters.run_linear]` 处实现测试适配器。该适配器应把给定的权重加载进你的 `Linear` 模块；你可以为此使用 `Module.load_state_dict`。然后运行 `uv run pytest -k test_linear`。
]

=== 3.3.3 Embedding 模块

如上所述，Transformer 的第一层是一个嵌入层，它将整数 token ID 映射到维度为 `d_model` 的向量空间。我们将实现一个继承自 `torch.nn.Module` 的自定义 `Embedding` 类（因此你不应使用 `nn.Embedding`）。`forward` 方法应使用一个形状为 `(batch_size, sequence_length)` 的 `torch.LongTensor` 类型的 token ID，通过索引一个形状为 `(vocab_size, d_model)` 的嵌入矩阵，来选出每个 token ID 对应的嵌入向量。

#problem("问题（embedding）：实现嵌入模块（1 分）")[
  *交付物：* 实现继承自 `torch.nn.Module` 的 `Embedding` 类，并执行嵌入查找。你的实现应遵循 PyTorch 内置 `nn.Embedding` 模块的接口。我们推荐如下接口：

  `def __init__(self, num_embeddings, embedding_dim, device=None, dtype=None)` 构造嵌入模块。此函数应接受以下参数：

  - `num_embeddings: int`：词表大小
  - `embedding_dim: int`：嵌入向量的维度，即 $d_"model"$
  - `device: torch.device | None = None`：用于存放参数的设备
  - `dtype: torch.dtype | None = None`：参数的数据类型

  `def forward(self, token_ids: torch.Tensor) -> torch.Tensor` 查找给定 token ID 对应的嵌入向量。

  请确保：

  - 继承 `nn.Module`
  - 调用父类构造函数
  - 将你的嵌入矩阵初始化为一个 `nn.Parameter`
  - 存储嵌入矩阵时，使 `d_model` 为最后一个维度
  - 当然，不要使用 `nn.Embedding` 或 `nn.functional.embedding`

  同样，初始化请使用上述设置，并使用 `torch.nn.init.trunc_normal_` 初始化权重。

  要测试你的实现，请在 `[adapters.run_embedding]` 处实现测试适配器。然后运行 `uv run pytest -k test_embedding`。
]

== 3.4 Pre-Norm Transformer 块

每个 Transformer 块都有两个子层：多头自注意力机制和一个逐位置前馈网络（[A. Vaswani et al., 2017]，第 3.1 节）。

在原始 Transformer 论文中，模型在两个子层各自周围使用残差连接，随后进行层归一化。由于层归一化作用于子层的输出，这种架构通常被称为“post-norm”Transformer。然而，许多工作发现，将层归一化从每个子层的输出移到每个子层的输入（并在最后一个 Transformer 块之后额外进行一次层归一化）可以改善 Transformer 的训练稳定性 [T. Q. Nguyen et al., 2019; R. Xiong et al., 2020]——这种“pre-norm”Transformer 块的直观表示见图 2。随后，每个 Transformer 块子层的输出通过残差连接加到该子层的输入上（A. Vaswani 等人 [8]，第 5.4 节）。对 pre-norm 的一种直觉是：从输入嵌入到 Transformer 的最终输出之间存在一条干净的“残差流”（residual stream），其中没有任何归一化，据称这可以改善梯度流。这种 pre-norm Transformer 如今已成为现代语言模型（例如 GPT-3、LLaMA、PaLM 等）采用的标准，因此我们将实现这一变体。我们将逐一介绍 pre-norm Transformer 块的各个组件，并按顺序实现它们。

=== 3.4.1 均方根层归一化

A. Vaswani 等人 [8] 的原始 Transformer 实现使用层归一化 [J. L. Ba et al., 2016] 对激活值进行归一化。遵循 H. Touvron 等人 [12] 的做法，我们将使用均方根层归一化（RMSNorm；B. Zhang 等人 [13]，式（4））来进行层归一化。给定一个由激活值组成的向量 $a in RR^(d_"model")$，RMSNorm 将按如下方式重新缩放每个激活 $a_i$：

$ "RMSNorm"(a_i) = a_i / "RMS"(a) g_i, $

其中 $"RMS"(a) = sqrt(1/d_"model" sum_(i=1)^(d_"model") a_i^2 + epsilon)$。这里，$g_i$ 是一个可学习的“增益”参数（总共有 `d_model` 个这样的参数），$epsilon$ 是通常固定为 `1e-5` 的超参数。

你应该将输入上转型为 `torch.float32`，以防止对其平方时溢出。总体而言，你的 `forward` 方法应如下所示：

```python
in_dtype = x.dtype
x = x.to(torch.float32)

# 在此处编写执行 RMSNorm 的代码
...
result = ...

# 以原始 dtype 返回结果
return result.to(in_dtype)
```

#problem("问题（rmsnorm）：均方根层归一化（1 分）")[
  *交付物：* 将 RMSNorm 实现为一个 `torch.nn.Module`。我们推荐如下接口：

  `def __init__(self, d_model: int, eps: float = 1e-5, device=None, dtype=None)` 构造 RMSNorm 模块。此函数应接受以下参数：

  - `d_model: int`：模型的隐藏维度
  - `eps: float = 1e-5`：用于数值稳定性的 epsilon 值
  - `device: torch.device | None = None`：用于存放参数的设备
  - `dtype: torch.dtype | None = None`：参数的数据类型

  `def forward(self, x: torch.Tensor) -> torch.Tensor` 处理形状为 `(batch_size, sequence_length, d_model)` 的输入张量，并返回形状相同的张量。

  *注意：* 如上述，在执行归一化之前，请记得将输入上转型为 `torch.float32`（之后再向下转型回原始 dtype）。

  要测试你的实现，请在 `[adapters.run_rmsnorm]` 处实现测试适配器。然后运行 `uv run pytest -k test_rmsnorm`。
]

=== 3.4.2 逐位置前馈网络

// FIGURE_3

在原始 Transformer 论文（A. Vaswani 等人 [8] 第 3.3 节）中，Transformer 前馈网络由两个线性变换组成，两者之间使用 ReLU 激活函数（$"ReLU"(x) = max(0, x)$）。在该原始架构中，内部前馈层的维度通常是输入维度的 4 倍。

然而，与这种原始设计相比，现代语言模型往往会做出两项主要改动：使用另一种激活函数，并采用门控机制。具体来说，我们将实现被 Llama 3 [A. Grattafiori et al., 2024] 和 Qwen 2.5 [A. Yang et al., 2024] 等 LLM 采用的“SwiGLU”激活函数，它将 SiLU（通常称为 Swish）激活与一种称为门控线性单元（Gated Linear Unit，GLU）的门控机制结合起来。遵循自 PaLM [A. Chowdhery et al., 2022] 和 LLaMA [H. Touvron et al., 2023] 以来大多数现代 LLM 的做法，我们还将省略线性层中有时会使用的偏置项。

SiLU 或 Swish 激活函数 [D. Hendrycks et al., 2016; S. Elfwing et al., 2017] 定义如下：

$ "SiLU"(x) = x dot sigma(x) = x / (1 + e^(-x)) $

如图 3 所示，SiLU 激活函数与 ReLU 激活函数相似，但在零点处是光滑的。

门控线性单元（GLU）最初由 Y. N. Dauphin 等人 [19] 定义为：一个线性变换经过 sigmoid 函数后的结果与另一个线性变换的逐元素乘积：

$ "GLU"(x, W_1, W_2) = sigma(W_1 x) dot.o W_2 x, $

其中 $dot.o$ 表示逐元素乘法。门控线性单元被认为能够“通过为梯度提供一条线性路径，同时保留非线性能力，从而缓解深层架构中的梯度消失问题”。

将 SiLU/Swish 与 GLU 结合起来，就得到我们将用于前馈网络的 SwiGLU：

$ "FFN"(x) = "SwiGLU"(x, W_1, W_2, W_3) = W_2 ("SiLU"(W_1 x) dot.o W_3 x), $

其中 $x in RR^(d_"model")$，$W_1, W_3 in RR^(d_"ff" times d_"model")$，$W_2 in RR^(d_"model" times d_"ff")$，并且按惯例，$d_"ff" = 8/3 d_"model"$。在具体实现中，为了硬件效率，将其取整到附近的 64 的倍数是可以的。

N. Shazeer [20] 最早提出将 SiLU/Swish 激活与 GLU 结合，并通过实验表明 SwiGLU 在语言建模任务上优于 ReLU 和不带门控的 SiLU 等基线。在作业的后续部分，你将比较 SwiGLU 与 SiLU。尽管我们已经提到了这些组件的一些启发式论据（论文也提供了更多支持性证据），但保持经验主义的视角仍是好的：Shazeer 论文中如今著名的一段引语是：

#aside[
  “我们不对这些架构为何似乎有效给出任何解释；我们把它们的成功，如同其他一切事物一样，归功于神的仁慈。”
]

#problem("问题（positionwise_feedforward）：实现逐位置前馈网络（2 分）")[
  *交付物：* 实现由 SiLU 激活函数和 GLU 组成的 SwiGLU 前馈网络。

  *注意：* 在这种特定情况下，为数值稳定性起见，你可以放心在实现中使用 `torch.sigmoid`。

  在你的实现中，应将 $d_"ff"$ 设为约 $8/3 times d_"model"$，同时确保内部前馈层的维度是 64 的倍数，以充分利用硬件。要针对我们提供的测试检验你的实现，你需要在 `[adapters.run_swiglu]` 处实现测试适配器。然后运行 `uv run pytest -k test_swiglu` 来测试你的实现。
]
