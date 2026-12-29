== 5.2 检查点保存与恢复

除了加载数据之外，我们还需要在训练过程中保存模型。运行作业时，我们通常希望能够在训练运行中途停止后恢复它（例如，由于作业超时、机器故障等原因）。即使一切顺利，我们之后可能也希望访问中间模型（例如，事后研究训练动力学、从训练不同阶段的模型中进行采样等）。

检查点应包含恢复训练所需的全部状态。至少，我们当然希望能够恢复模型权重。如果使用有状态优化器（如 AdamW），还需要保存优化器的状态（例如，对于 AdamW，即动量的估计值）。最后，为了恢复学习率调度，我们需要知道停止时的迭代次数。PyTorch 让保存所有这些状态变得很轻松：每个 `nn.Module` 都有一个 `state_dict()` 方法，返回包含所有可学习权重的字典；之后我们可以用与之配套的 `load_state_dict()` 方法恢复这些权重。任何 `torch.optim.Optimizer` 也是如此。最后，`torch.save(obj, dest)` 可以把一个对象（例如，一个包含张量作为某些值、同时也包含整数等普通 Python 对象的字典）转储到文件（路径）或类文件对象中，之后可以用 `torch.load(src)` 将其加载回内存。

#problem("问题（checkpointing）：实现模型检查点（1 分）")[
  实现以下两个函数来加载和保存检查点：

  `def save_checkpoint(model, optimizer, iteration, out)` 应将 `model`、`optimizer` 和 `iteration` 的全部状态转储到类文件对象 `out` 中。你可以使用 `model` 和 `optimizer` 的 `state_dict` 方法获取相关状态，并使用 `torch.save(obj, out)` 将 `obj` 转储到 `out`（PyTorch 此处支持路径或类文件对象）。一种典型的选择是让 `obj` 为字典，但你可以使用任何格式，只要之后能够加载该检查点即可。

  该函数接收以下参数：

  - `model`: `torch.nn.Module`
  - `optimizer`: `torch.optim.Optimizer`
  - `iteration`: `int`
  - `out`: `str | os.PathLike | typing.BinaryIO | typing.IO[bytes]`

  `def load_checkpoint(src, model, optimizer)` 应从 `src`（路径或类文件对象）加载检查点，然后从该检查点恢复模型和优化器状态。你的函数应返回保存到检查点中的迭代次数。你可以使用 `torch.load(src)` 恢复在 `save_checkpoint` 实现中保存的内容，并使用 `model` 和 `optimizer` 两者的 `load_state_dict` 方法将它们恢复到先前的状态。

  该函数接收以下参数：

  - `src`: `str | os.PathLike | typing.BinaryIO | typing.IO[bytes]`
  - `model`: `torch.nn.Module`
  - `optimizer`: `torch.optim.Optimizer`

  实现 `[adapters.run_save_checkpoint]` 和 `[adapters.run_load_checkpoint]` 适配器，并确保它们通过 `uv run pytest -k test_checkpointing`。
]

== 5.3 训练循环

现在，终于到了把你实现的所有组件整合进主训练脚本的时候了。让不同超参数（例如，通过命令行参数传入）的训练运行易于启动将会很有帮助，因为之后你会多次这样做，以研究不同选择如何影响训练。

#problem("问题（training_together）：把所有部分整合起来（4 分）")[
  *交付物：* 编写一个脚本，运行训练循环以在用户提供的输入上训练你的模型。我们特别建议你的训练脚本（至少）支持以下内容：

  - 能够配置和控制各种模型和优化器超参数。
  - 使用 `np.memmap` 以内存高效的方式加载大型训练和验证数据集。
  - 将检查点序列化到用户提供的路径。
  - 定期记录训练和验证性能（例如，输出到控制台和/或 Weights and Biases 等外部服务）。#footnote[#link("https://wandb.ai")[wandb.ai]]
]

= 6 生成文本

现在我们能够训练模型了，最后还需要的一项能力是从我们的模型中生成文本。回想一下，语言模型接收一个（可能经过批处理的）长度为 `sequence_length` 的整数序列，并产生一个大小为 `(sequence_length, vocab_size)` 的矩阵，其中序列的每个元素都是一个概率分布，用于预测该位置之后的下一个 token。现在我们将编写一些函数，将其转化为针对新序列的采样方案。

=== Softmax

按照标准约定，语言模型的输出是最后一个线性层的输出（即“logits”），因此我们必须通过 softmax 操作将其转换为归一化概率，我们在式（10）中已经见过该操作。

=== 解码

为了从我们的模型生成文本（解码），我们会向模型提供一段前缀 token 序列（即“提示”），并要求它产生词表上的概率分布，用以预测序列中的下一个 token。然后，我们从这个覆盖词表中各元素的分布中进行采样，以确定下一个输出 token。

具体而言，解码过程的一步应接收序列 $x_(1...t)$ 并返回一个 token $x_(t+1)$，如下式所示：

$ P(x_(t+1) = i | x_(1...t)) = (exp(v_i)) / (sum_j exp(v_j)) $

$ v = "TransformerLM"(x_(1...t))_t in RR^"vocab_size" $

其中 `TransformerLM` 是我们的模型，它接收长度为 `sequence_length` 的序列作为输入，并产生大小为 `(sequence_length, vocab_size)` 的矩阵；我们取该矩阵的最后一个元素，因为我们要找的是第 $t$ 个位置处的下一个 token 预测。

通过反复从这些单步条件分布中采样（将之前生成的输出 token 追加到下一个解码时间步的输入中），直到生成序列结束 token `<|endoftext|>`（或达到用户指定的最大生成 token 数），我们就得到了一个基础解码器。

=== 解码器技巧

我们将使用小型模型进行实验，而小型模型有时会生成质量很低的文本。两个简单的解码器技巧可以帮助解决这些问题。首先，在温度缩放中，我们用一个温度参数 $tau$ 修改 softmax，新的 softmax 为

$ "softmax"(v, tau)_i = (exp(v_i / tau)) / (sum_(j=1)^"vocab_size" exp(v_j / tau)) . $

注意，令 $tau -> 0$ 时，$v$ 中最大的元素将占主导地位，softmax 的输出会变成集中在该最大元素上的 one-hot 向量。

其次，另一个技巧是核采样（nucleus sampling）或 top-$p$ 采样，我们通过截断低概率 token 来修改采样分布。设 $q$ 是从一个大小为 `vocab_size` 的（经温度缩放的）softmax 得到的概率分布。使用超参数 $p$ 的核采样按以下公式产生下一个 token：

$ P(x_(t+1) = i | q) = cases(
  (q_i) / (sum_(j in V(p)) q_j) & "if" i in V(p),
  0 & "otherwise"
) $

其中 $V(p)$ 是使 $sum_(j in V(p)) q_j >= p$ 成立的最小索引集合。你可以先按大小对概率分布 $q$ 排序，然后选择最大的词表元素，直到达到目标水平 $p$，从而轻松地计算出这个量。

#problem("问题（decoding）：解码（3 分）")[
  *交付物：* 实现一个从你的语言模型进行解码的函数。我们建议你支持以下功能：

  - 为用户提供的提示生成补全（即，接收某个 $x_(1...t)$ 并不断采样生成补全，直到遇到 `<|endoftext|>` token）。
  - 允许用户控制生成 token 的最大数量。
  - 给定所需的温度值，在采样前对预测的下一个 token 分布应用 softmax 温度缩放。
  - 给定用户指定的阈值，进行 Top-$p$ 采样（[A. Holtzman et al., 2020]，也称为核采样）。
]
