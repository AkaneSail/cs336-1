=== 3.4.3 相对位置嵌入

为了向模型注入位置信息，我们将实现旋转位置嵌入（Rotary Position Embeddings）[J. Su et al., 2021]，通常称为 RoPE。对于位置 $i$ 处的 query token $q^((i)) = W_q x^((i)) in RR^d$，我们将应用一个成对旋转矩阵 $R^i$，得到 $q'^((i)) = R^i q^((i)) = R^i W_q x^((i))$。这里，$R^i$ 会将成对的嵌入元素 $q_(2k-1:2k)^((i))$ 作为二维向量旋转角度 $theta_(i,k) = Theta^(frac(2k-2,d))$，其中 $k in {1, dots, d\/2}$，$Theta$ 为某个常数。因此，我们可以把 $R^i$ 看作一个 $d times d$ 的分块对角矩阵，其分块为 $R_k^i$（$k in {1, dots, d\/2}$），其中

$ R_k^i = mat(cos(theta_(i,k)), -sin(theta_(i,k)); sin(theta_(i,k)), cos(theta_(i,k))) $

因此，完整的旋转矩阵为

$ R^i = mat(R_1^i, 0, 0, dots.h, 0; 0, R_2^i, 0, dots.h, 0; 0, 0, R_3^i, dots.h, 0; dots.v, dots.v, dots.v, dots.down, dots.v; 0, 0, 0, dots.h, R_(d\/2)^i), $

其中每个 $0$ 表示一个 $2 times 2$ 的零矩阵。虽然可以构造完整的 $d times d$ 矩阵，但优秀的实现应当利用该矩阵的性质，以更高效地完成这一变换。由于我们只关心给定序列内 token 的相对旋转，我们可以跨层、跨不同批次复用我们计算出的 $cos(theta_(i,k))$ 和 $sin(theta_(i,k))$ 的值。如果你想进一步优化，可以让所有层引用同一个 RoPE 模块；该模块可以有一个在初始化时通过 `self.register_buffer(persistent=False)` 创建的、预先计算好的 sin 和 cos 值二维 buffer，而不是使用 `nn.Parameter`（因为我们不希望学习这些固定的余弦和正弦值）。然后，对 $k^((j))$ 执行与我们对 $q^((i))$ 所做的完全相同的旋转过程，即用对应的 $R^j$ 进行旋转。注意，该层没有可学习的参数。

#problem("问题（rope）：实现 RoPE（2 分）")[
  *交付物：* 实现一个 `RotaryPositionalEmbedding` 类，对输入张量应用 RoPE。

  推荐使用以下接口：

  ```python
  def __init__(self, theta: float, d_k: int, max_seq_len: int, device=None)
  def forward(self, x: torch.Tensor, token_positions: torch.Tensor) -> torch.Tensor
  ```

  - `__init__`：构造 RoPE 模块，并在需要时创建 buffer。
    - `theta: float`：RoPE 的 $Theta$ 值。
    - `d_k: int`：query 和 key 向量的维度。
    - `max_seq_len: int`：将要输入的最大序列长度。
    - `device: torch.device | None = None`：用于存放 buffer 的设备。
  - `forward`：处理形状为 `(..., seq_len, d_k)` 的输入张量，并返回形状相同的张量。注意，你应当容忍 `x` 具有任意数量的批维度。你应当假设 token 位置是一个形状为 `(..., seq_len)` 的张量，它指定了 `x` 沿序列维度的各个 token 位置。

  你应当使用 token 位置来沿序列维度对（可能已预计算的）cos 和 sin 张量进行切片。

  为了测试你的实现，请完成 `adapters.run_rope`，并确保它能通过 `uv run pytest -k test_rope`。
]

=== 3.4.4 缩放点积注意力

现在，我们将实现缩放点积注意力（scaled dot-product attention），其描述见 A. Vaswani 等人 [8]（第 3.2.1 节）。作为预备步骤，Attention 运算的定义将用到 softmax：该运算把由分数组成的未归一化向量转换为归一化分布：

$ "softmax"(v)_i = frac(exp(v_i), sum_(j=1)^n exp(v_j)). $

注意，当数值很大时，$exp(v_i)$ 可能变成 `inf`（此时 `inf/inf` 为 NaN）。我们可以通过注意到 softmax 运算对“给所有输入加上任意常数 $c$”这一操作具有不变性来避免这种情况。我们可以利用这一性质来提升数值稳定性——通常，我们会从 $v$ 的每个元素中减去 $v$ 的最大元素，使新的最大元素变为 $0$。现在，你将使用这一技巧来实现 softmax，以保证数值稳定性。

#problem("问题（softmax）：实现 softmax（1 分）")[
  *交付物：* 编写一个对张量应用 softmax 运算的函数。你的函数应接受两个参数：一个张量和一个维度 $i$，并对输入张量的第 $i$ 维应用 softmax。输出张量应与输入张量形状相同，但它的第 $i$ 维现在是一个归一化的概率分布。使用从第 $i$ 维的所有元素中减去该维最大值的技巧，以避免数值稳定性问题。

  为了测试你的实现，请完成 `adapters.run_softmax`，并确保它能通过 `uv run pytest -k test_softmax_matches_pytorch`。
]

现在，我们可以用数学方式定义 Attention 运算如下：

$ "Attention"(Q, K, V) = "softmax"((Q K^top) / sqrt(d_k)) V $

其中 $Q in RR^(n times d_k)$、$K in RR^(m times d_k)$、$V in RR^(m times d_v)$。这里，$Q$、$K$、$V$ 都是该运算的输入——注意它们不是可学习参数。

*掩码（Masking）：* 有时，掩蔽注意力运算的输出会很方便。掩码的形状应为 $M in {"True", "False"}^(n times m)$，该布尔矩阵的第 $i$ 行表示 query $i$ 应当关注哪些 key。按照惯例（虽然略有些令人困惑），位置 $(i, j)$ 处的值为 `True` 表示 query $i$ 确实关注 key $j$，值为 `False` 表示该 query 不关注该 key。换言之，在值为 `True` 的 $(i, j)$ 位置上，“信息会流动”。例如，考虑一个 $1 times 3$ 的掩码矩阵，其元素为 `[[True, True, False]]`。这个唯一的 query 向量只关注前两个 key。

在计算上，使用掩码比在子序列上计算注意力要高效得多；具体做法是取 softmax 之前的值 $(Q K^top) \/ sqrt(d_k)$，并向掩码矩阵中每个为 `False` 的条目加上 $-infinity$。

#problem("问题（scaled_dot_product_attention）：实现缩放点积注意力（5 分）")[
  *交付物：* 实现缩放点积注意力函数。你的实现应能处理形状为 `(batch_size, ..., seq_len, d_k)` 的 key 和 query，以及形状为 `(batch_size, ..., seq_len, d_v)` 的 value，其中 `...` 表示任意数量的其他类批维度（如果有的话）。该实现应返回形状为 `(batch_size, ..., seq_len, d_v)` 的输出。关于类批维度的讨论，参见第 3.2 节。

  你的实现还应支持用户可选提供的布尔掩码，其形状为 `(seq_len, seq_len)`。掩码值为 `True` 的位置，其注意力概率之和应为 1；掩码值为 `False` 的位置，其注意力概率应为 0。

  为了用我们提供的测试检验你的实现，你需要实现位于 `adapters.run_scaled_dot_product_attention` 的测试适配器。`uv run pytest -k test_scaled_dot_product_attention` 会在三阶输入张量上测试你的实现，而 `uv run pytest -k test_4d_scaled_dot_product_attention` 会在四阶输入张量上测试你的实现。
]

=== 3.4.5 因果多头自注意力

我们将实现多头自注意力，其描述见 A. Vaswani 等人 [8] 的第 3.2.2 节。回顾一下，从数学上讲，应用多头注意力的运算定义如下：

$ "MultiHead"(Q, K, V) = "Concat"("head"_1, dots.h, "head"_h) $

$ "for" quad "head"_i = "Attention"(Q_i, K_i, V_i) $

其中 $Q_i$、$K_i$、$V_i$ 分别是 $Q$、$K$、$V$ 的嵌入维度中大小为 $d_k$ 或 $d_v$ 的第 $i$ 个切片（$i in {1, dots, h}$）。其中 Attention 是第 3.4.4 节中定义的缩放点积注意力运算。据此，我们可以构造多头自注意力运算：

$ "MultiHeadSelfAttention"(x) = W_O "MultiHead"(W_Q x, W_K x, W_V x) $

这里，可学习参数为 $W_Q in RR^(h d_k times d_"model")$、$W_K in RR^(h d_k times d_"model")$、$W_V in RR^(h d_v times d_"model")$ 以及 $W_O in RR^(d_"model" times h d_v)$。由于 $Q$、$K$、$V$ 在多头注意力运算中会被切片，我们可以把 $W_Q$、$W_K$、$W_V$ 看作沿输出维度为每个头分开的矩阵。当你把这部分实现正确后，计算 key、value 和 query 的投影总共应只需三次矩阵乘法。#footnote[作为进阶目标，尝试将 key、query 和 value 的投影合并为单个权重矩阵，这样只需一次矩阵乘法。]

*因果掩码*

你的实现应当阻止模型关注序列中的未来 token。换言之，如果模型给定一个 token 序列 $t_1, dots, t_n$，而我们想要为前缀 $t_1, dots, t_i$（其中 $i < n$）计算下一个词的预测，那么模型不应能够访问（关注）位置 $t_(i+1), dots, t_n$ 处的 token 表示，因为在推理生成文本时它无法访问这些 token（而且这些未来 token 会泄露关于真实下一个词身份的信息，从而使语言建模预训练目标失去意义）。对于输入 token 序列 $t_1, dots, t_n$，我们可以通过运行多头自注意力 $n$ 次（针对序列中的 $n$ 个唯一前缀）来朴素地阻止对未来的访问。相反，我们将使用因果注意力掩码，它允许 token $i$ 关注序列中所有 $j <= i$ 的位置。你可以使用 `torch.triu` 或广播的索引比较来构造该掩码，并且应当利用这样一个事实：你在第 3.4.4 节中实现的缩放点积注意力已经支持注意力掩码。

*应用 RoPE*

RoPE 应应用于 query 和 key 向量，而不是 value 向量。此外，头维度应当作为批维度处理，因为在多头注意力中，每个头独立地进行注意力计算。这意味着，对每个头，query 和 key 向量应当施加完全相同的 RoPE 旋转。

#problem("问题（multihead_self_attention）：实现因果多头自注意力（5 分）")[
  *交付物：* 将因果多头自注意力实现为一个 `torch.nn.Module`。你的实现应至少接受以下参数：

  - `d_model: int`：Transformer 块输入的维度。
  - `num_heads: int`：多头自注意力中使用的头数。

  按照 A. Vaswani 等人 [8]，设置 $d_k = d_v = frac(d_"model", h)$。为了用我们提供的测试检验你的实现，请实现位于 `adapters.run_multihead_self_attention` 的测试适配器。然后，运行 `uv run pytest -k test_multihead_self_attention` 测试你的实现。
]

== 3.5 完整的 Transformer LM

让我们从组装 Transformer 块开始（回顾图 2 会很有帮助）。一个 Transformer 块包含两个“子层”：一个用于多头自注意力，另一个用于 SwiGLU 前馈网络。在每个子层中，我们先执行 RMSNorm，然后执行主运算（MHA/FF），最后加上残差连接。

具体来说，Transformer 块的前半部分（第一个“子层”）应当实现以下更新，以从输入 $x$ 产生输出 $y$：

$ y = x + "MultiHeadSelfAttention"("RMSNorm"(x)). $

#problem("问题（transformer_block）：实现 Transformer 块（3 分）")[
  实现第 3.4 节所述、图 2 所示的 pre-norm Transformer 块。你的 Transformer 块至少应接受以下参数。

  - `d_model: int`：Transformer 块输入的维度。
  - `num_heads: int`：多头自注意力中使用的头数。
  - `d_ff: int`：逐位置前馈网络内层的维度。

  为了测试你的实现，请实现位于 `adapters.run_transformer_block` 的适配器。然后运行 `uv run pytest -k test_transformer_block` 测试你的实现。

  *交付物：* 能通过所提供测试的 Transformer 块代码。
]

现在，我们按照图 1 中的高层示意图把这些块组合起来。按照我们在第 3.1 节中对嵌入的描述，将嵌入送入 `num_layers` 个 Transformer 块，然后再送入最终层归一化和 LM head，得到词表上的未归一化分布（即 logits）。

#problem("问题（transformer_lm）：实现 Transformer 语言模型（3 分）")[
  是时候把所有部分组合起来了！按照第 3.1 节所述、图 1 所示实现 Transformer 语言模型。你的实现至少应接受上述 Transformer 块的所有构造参数，以及以下额外参数：

  - `vocab_size: int`：词表大小，用于确定 token 嵌入矩阵的维度。
  - `context_length: int`：最大上下文长度，用于确定 RoPE sin 和 cos buffer 的维度。
  - `num_layers: int`：要使用的 Transformer 块数量。

  为了用我们提供的测试检验你的实现，你首先需要实现位于 `adapters.run_transformer_lm` 的测试适配器。然后，运行 `uv run pytest -k test_transformer_lm` 测试你的实现。

  *交付物：* 能通过上述测试的 Transformer LM 模块。
]

*资源核算*

理解 Transformer 各部分如何消耗计算和内存是很有用的。我们将逐步进行一些基本的“FLOPs 核算”。Transformer 中绝大多数 FLOPS 来自矩阵乘法，因此我们的核心方法很简单：

+ 写下 Transformer 前向传播中的所有矩阵乘法。
+ 将每个矩阵乘法转换为所需的 FLOPs。

对于第二步，以下事实会很有用：

#block(
  width: 100%,
  fill: rgb("#F2F2F4"),
  inset: (x: 10pt, y: 8pt),
  radius: 2pt,
  breakable: true,
)[
  *规则：* 给定 $A in RR^(m times n)$ 和 $B in RR^(n times p)$，矩阵-矩阵乘积 $A B$ 需要 $2 m n p$ 个 FLOPs。
]

要理解这一点，注意 $(A B)[i, j] = A[i, :] dot B[:, j]$，而这个点积需要 $n$ 次加法和 $n$ 次乘法（共 $2n$ 个 FLOPs）。然后，由于矩阵-矩阵乘积 $A B$ 有 $m times p$ 个元素，FLOPS 的总数为 $(2n)(m p) = 2 m n p$。

现在，在做下一题之前，不妨逐一梳理你的 Transformer 块和 Transformer LM 的各个组件，并列出所有矩阵乘法及其对应的 FLOPs 开销。

#problem("问题（transformer_accounting）：Transformer LM 资源核算（5 分）")[
  *(a)* 考虑一个采用我们作业架构的 GPT-2 XL 规模模型，其配置如下：

  - `vocab_size`：50,257
  - `context_length`：1,024
  - `num_layers`：48
  - `d_model`：1,600
  - `num_heads`：25
  - `d_ff`：4,288（最接近 $8/3 times 1,600$ 的 64 的倍数）

  假设我们使用这一配置构造了模型。该模型将有多少个可训练参数？假设每个参数用单精度浮点数表示，仅加载该模型需要多少内存？

  *交付物：* 一到两句话的回答。

  *(b)* 找出完成一次 GPT-2 XL 形状模型前向传播所需的矩阵乘法。这些矩阵乘法总共需要多少 FLOPs？假设我们的输入序列有 `context_length` 个 token。

  *交付物：* 一份矩阵乘法列表（附说明），以及所需的 FLOPs 总数。

  *(c)* 基于上述分析，模型的哪些部分需要的 FLOPs 最多？

  *交付物：* 一到两句话的回答。

  *(d)* 对 GPT-2 small（12 层、`d_model` 为 768、12 个头）、GPT-2 medium（24 层、`d_model` 为 1024、16 个头）和 GPT-2 large（36 层、`d_model` 为 1280、20 个头）重复你的分析。随着模型规模增大，Transformer LM 的哪些部分占总 FLOPs 的比例会增大或减小？

  *交付物：* 对于每个模型，给出模型各组件的分解及其对应的 FLOPs（占一次前向传播所需总 FLOPs 的比例）。此外，用一到两句话说明改变模型规模如何改变各组件的 FLOPs 占比。

  *(e)* 取 GPT-2 XL，将上下文长度增加到 16,384。一次前向传播的总 FLOPs 会如何变化？模型各组件对 FLOPs 的相对贡献会如何变化？

  *交付物：* 一到两句话的回答。
]
