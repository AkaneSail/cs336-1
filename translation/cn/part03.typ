= 3 Transformer 语言模型架构

语言模型接收一个批处理的整数 token ID 序列作为输入（即形状为 `(batch_size, sequence_length)` 的 `torch.Tensor`），并返回一个（批处理的）词表上归一化的概率分布（即形状为 `(batch_size, sequence_length, vocab_size)` 的 PyTorch Tensor），其中预测的分布是每个输入 token 之后的下一个词的分布。训练语言模型时，我们使用这些下一词预测来计算实际下一词与预测下一词之间的交叉熵损失。在推理阶段从语言模型生成文本时，我们取最后一个时间步（即序列中的最后一项）预测出的下一词分布来生成序列中的下一个 token（例如，取概率最高的 token、从分布中采样等），将生成的 token 追加到输入序列，然后重复这一过程。

在本部分作业中，你将从头开始构建这个 Transformer 语言模型。我们会先对该模型做一个高层次的描述，然后逐步细化各个组件。

== 3.1 Transformer 语言模型

给定一个 token ID 序列，Transformer 语言模型使用输入嵌入将 token ID 转换为稠密向量，将嵌入后的 token 传入 `num_layers` 个 Transformer 块，然后应用一个可学习的线性投影（“输出嵌入”或“LM head”）来产生预测的下一 token logits。示意图见图 1。

// FIGURE_1_2

=== Token 嵌入

在第一步中，Transformer 将（批处理的）token ID 序列嵌入为一个向量序列，这些向量包含了 token 身份的信息（图 1 中的红色块）。

更具体地说，给定一个 token ID 序列，Transformer 语言模型使用一个 token 嵌入层来产生一个向量序列。每个嵌入层接收一个形状为 `(batch_size, sequence_length)` 的整数张量，并产生一个形状为 `(batch_size, sequence_length, d_model)` 的向量序列。

=== Pre-norm Transformer 块

嵌入之后，激活值会经过若干结构相同的神经网络层处理。标准的仅解码器（decoder-only）Transformer 语言模型由 `num_layers` 个相同的层（通常称为 Transformer“块”）组成。每个 Transformer 块接收形状为 `(batch_size, sequence_length, d_model)` 的输入，并返回形状为 `(batch_size, sequence_length, d_model)` 的输出。每个块在序列范围内汇聚信息（通过自注意力），并对其进行非线性变换（通过前馈层）。

经过 `num_layers` 个 Transformer 块之后，我们会取最终的激活值，并将其转换为词表上的分布。

我们将实现“pre-norm”Transformer 块（详见第 3.4 节），它还需要在最后一个 Transformer 块之后使用层归一化（详见下文），以确保其输出得到恰当的缩放。

完成该归一化后，我们将使用一个标准的可学习线性变换，把 Transformer 块的输出转换为预测的下一 token logits（例如参见 A. Radford et al. [7] 的式（2））。

== 3.2 说明：批处理、Einsum 与高效计算

在整个 Transformer 中，我们会把相同的计算应用到许多类似批次的输入上。下面举几个例子：

- *批中的元素：* 我们对每个批次元素应用相同的 Transformer 前向运算。
- *序列长度：* 像 RMSNorm 和前馈这样的“逐位置”（position-wise）运算，对序列的每个位置执行相同的操作。
- *注意力头：* 在“多头”注意力运算中，注意力运算会在各个注意力头上批处理。

有一种用起来顺手的方式来执行这类操作是很有用的，这种方式要能充分利用 GPU，并且易于阅读和理解。许多 PyTorch 运算可以额外接收位于张量开头的“类似批次”维度，并在这些维度上高效地重复/广播该运算。

例如，假设我们正在执行一个逐位置的批处理运算。我们有一个形状为 `(batch_size, sequence_length, d_model)` 的“数据张量” $D$，并希望让它与一个形状为 `(d_model, d_model)` 的矩阵 $A$ 做批处理的向量-矩阵乘法。在这种情况下，`D @ A` 会执行批处理矩阵乘法，这是 PyTorch 中的一个高效原语，其中 `(batch_size, sequence_length)` 这两个维度会被批处理。

因此，建议假设你的函数可能会收到额外的类似批次维度，并将这些维度保留在 PyTorch 形状的开头。为了整理张量使它们能以这种方式批处理，可能需要用许多步 `view`、`reshape` 和 `transpose` 来调整它们的形状。这可能有些麻烦，而且常常难以读懂代码在做什么、张量的形状是什么。

一个更顺手的选择是在 `torch.einsum` 中使用 einsum 记号，或者更确切地说，使用像 einops 或 einx 这样与框架无关的库。两个关键操作是 `einsum`，它能够对输入张量的任意维度做张量收缩，以及 `rearrange`，它能够重排、拼接和拆分任意维度。事实证明，机器学习中几乎所有运算都是某种维度摆弄与张量收缩的组合，偶尔再加上一个（通常是逐点的）非线性函数。这意味着，使用 einsum 记号时，你的许多代码可以更易读、更灵活。

我们*强烈建议*你为本课程学习并使用 einsum 记号。之前没有接触过 einsum 记号的同学应使用 einops（文档见#link("https://einops.rocks/1-einops-basics/")[此处]），已经熟练使用 einops 的同学则应学习更通用的 einx（#link("https://einx.readthedocs.io/en/stable/gettingstarted/basics.html")[此处]）。#footnote[值得注意的是，尽管 einops 得到了广泛支持，但 einx 还没有经过那么充分的实战检验。如果你发现 einx 存在任何限制或 bug，可以放心退回到搭配一些更朴素的 PyTorch 代码来使用 einops。] 这两个包都已经安装在所提供的环境中。

下面给出一些如何使用 einsum 记号的例子。它们是对 einops 文档的补充，你应该先阅读该文档。

#example("示例（einstein_example1）：用 einops.einsum 进行批处理矩阵乘法")[

```python
import torch
from einops import rearrange, einsum

## 基本实现
Y = D @ A.T
# 难以看出输入和输出张量的形状及其含义。
# D 和 A 可以具有哪些形状？这些形状中是否有任何会引发意料之外的行为？

## Einsum 自带文档且稳健
#                          D                A     ->          Y
Y = einsum(D, A, "batch sequence d_in, d_out d_in -> batch sequence d_out")

## 或者使用批处理版本，其中 D 可以有任意数量的前导维度，但 A 受到约束。
Y = einsum(D, A, "... d_in, d_out d_in -> ... d_out")
```

]

#example("示例（einstein_example2）：用 einops.rearrange 进行广播运算")[

我们有一批图像，对于每张图像，我们想根据某个缩放因子生成 10 个不同暗淡程度的版本：

```python
images = torch.randn(64, 128, 128, 3) # (批次, 高度, 宽度, 通道)
dim_by = torch.linspace(start=0.0, end=1.0, steps=10)

## 重塑并相乘
dim_value = rearrange(dim_by,    "dim_value              -> 1 dim_value 1 1 1")
images_rearr = rearrange(images, "b height width channel -> b 1 height width channel")
dimmed_images = images_rearr * dim_value

## 或者一步到位：
dimmed_images = einsum(
    images, dim_by,
    "batch height width channel, dim_value -> batch dim_value height width channel"
)
```

]

#example("示例（einstein_example3）：用 einops.rearrange 进行像素混合")[

假设我们有一批图像，表示为一个形状为 `(batch, height, width, channel)` 的张量，我们想对图像的所有像素执行一个线性变换，但该变换应当对每个通道独立进行。我们的线性变换由形状为 `(height * width, height * width)` 的矩阵 $B$ 表示。

```python
channels_last = torch.randn(64, 32, 32, 3)       # (批次, 高度, 宽度, 通道)
B = torch.randn(32*32, 32*32)

## 重排图像张量以便在所有像素间混合
channels_last_flat = channels_last.view(
    -1, channels_last.size(1) * channels_last.size(2), channels_last.size(3)
)
channels_first_flat = channels_last_flat.transpose(1, 2)
channels_first_flat_transformed = channels_first_flat @ B.T
channels_last_flat_transformed = channels_first_flat_transformed.transpose(1, 2)
channels_last_transformed = channels_last_flat_transformed.view(*channels_last.shape)
```

改为使用 einops：

```python
height = width = 32
## rearrange 取代了笨拙的 torch view + transpose
channels_first = rearrange(
    channels_last,
    "batch height width channel -> batch channel (height width)"
)
channels_first_transformed = einsum(
    channels_first, B,
    "batch channel pixel_in, pixel_out pixel_in -> batch channel pixel_out"
)
channels_last_transformed = rearrange(
    channels_first_transformed,
    "batch channel (height width) -> batch height width channel",
    height=height, width=width
)
```

或者，如果你想玩点疯狂的：使用 `einx.dot`（einops.einsum 在 einx 中的等价物）一步到位

```python
height = width = 32
channels_last_transformed = einx.dot(
    "batch row_in col_in channel, (row_out col_out) (row_in col_in)"
    "-> batch row_out col_out channel",
    channels_last, B,
    col_in=width, col_out=width
)
```

这里的第一个实现可以通过在前后添加注释来指明输入和输出的形状，从而有所改进，但这种方式很笨拙，而且容易出错。使用 einsum 记号时，文档*就是*实现！

]

Einsum 记号可以处理任意数量的输入批处理维度，但它还有一个关键优势：自带文档说明。在使用 einsum 记号的代码中，输入和输出张量的相关形状要清楚得多。对于其余的张量，你可以考虑使用 Tensor 类型提示，例如使用 #link("https://github.com/patrick-kidger/jaxtyping")[jaxtyping] 库（并非 JAX 专用）。

我们将在作业 2 中更详细地讨论使用 einsum 记号对性能的影响，不过现在你只需知道：它们几乎总是比替代方案更好！

=== 3.2.1 数学记号与内存顺序

许多机器学习论文在记号中使用行向量，这样得到的表示方式与 NumPy 和 PyTorch 默认采用的行主序（row-major）内存顺序十分契合。使用行向量时，线性变换的形式为

$ y = x W^top, $

其中 $W in RR^(d_"out" times d_"in")$ 为行主序矩阵，$x in RR^(1 times d_"in")$ 为行向量。注意，这样一来，我们可以通过增加 $x$ 的最外层维度来对输入进行批处理，也就是说，可以把向量输入 $x$ 替换为矩阵输入 $X in RR^("batch" times d_"in")$。

在线性代数中，更常见的做法是使用列向量，此时线性变换的形式为

$ y = W x, $

其中 $W in RR^(d_"out" times d_"in")$ 为行主序矩阵，$x in RR^(d_"in")$ 为列向量。在这种设定下要对输入进行批处理，给 $x$ 添加的批次维度就必须放在最后，因此 $x$ 需要被替换为一个矩阵 $tilde(X) in RR^(d_"in" times "batch")$。

*我们主要将在数学记号中使用列向量*，因为数学上通常遵循这种记号。你应该记住：如果你想使用普通的矩阵乘法记号，就必须像式（1）中的行向量约定那样，对矩阵应用转置，因为 PyTorch 使用的是行主序内存顺序。如果你用 einsum 进行线性代数运算，只要轴标注正确，这就不是问题。顺便说一句，值得注意的是，Matlab、Julia 和 Fortran 等其他语言/线性代数包都使用列主序（column-major）内存顺序，也就是说批次维度在最后，而 Python 及相关包采用了 C 标准的行主序。
