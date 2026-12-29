= 7 实验

现在，是时候把所有部分整合起来，在预训练数据集上训练（小型）语言模型了。

== 7.1 如何开展实验与交付物

要理解 Transformer 架构各组件背后的设计理由，最好的办法就是亲自修改它并运行它。动手实践是无可替代的。

为此，能够快速、一致地做实验，并记录下你做过的所有事情，十分重要。为了快速实验，我们将在一个小规模模型（总参数量约 17M）和简单数据集（TinyStories）上运行许多实验。为了保持一致，你会以系统化的方式消融组件并改变超参数；为了保存记录，我们会要求你提交实验日志以及与每个实验对应的学习曲线。

为了能够提交损失曲线，请务必定期评估验证损失，并同时记录步数和实际运行时间（wall-clock time）。你可能会发现 Weights and Biases 之类的日志记录基础设施很有帮助。

#problem("问题（experiment_log）：实验日志（3 分）")[
  为你的训练和评估代码建立实验追踪基础设施，使你能够针对梯度步数和实际运行时间追踪你的实验和损失曲线。

  *交付物：* 实验日志基础设施代码，以及本节下列作业问题的一份实验日志（一份记录你尝试过的所有事项的文档）。
]

== 7.2 TinyStories

我们将从一个非常简单的数据集（TinyStories；R. Eldan et al. [1]）开始。在这个数据集上模型训练得很快，我们也能观察到一些有趣的行为。获取该数据集的说明见第 1 节。下面是该数据集的一个示例。

#example("示例（tinystories_example）：TinyStories 中的一个样例")[
  Once upon a time there was a little boy named Ben. Ben loved to explore the world around him. He saw many amazing things, like beautiful vases that were on display in a store. One day, Ben was walking through the store when he came across a very special vase. When Ben saw it he was amazed! He said, “Wow, that is a really amazing vase! Can I buy it?” The shopkeeper smiled and said, “Of course you can. You can take it home and show all your friends how amazing it is!” So Ben took the vase home and he was so proud of it! He called his friends over and showed them the amazing vase. All his friends thought the vase was beautiful and couldn’t believe how lucky Ben was. And that’s how Ben found an amazing vase in the store!

  #text(size: 0.92em)[*中文译文：* 从前，有一个叫 Ben 的小男孩。Ben 喜欢探索周围的世界。他见过许多奇妙的东西，比如商店里陈列的漂亮花瓶。有一天，Ben 在商店里闲逛时，遇到了一个非常特别的花瓶。Ben 看到它时惊叹不已！他说：“哇，这个花瓶真是太棒了！我能买下它吗？”店主微笑着说：“当然可以。你可以把它带回家，让你的朋友们都看看它有多漂亮！”于是 Ben 把花瓶带回了家，他为这个花瓶感到非常自豪！他把朋友们叫来，给他们看这个奇妙的花瓶。他的朋友们都觉得这个花瓶很美，简直不敢相信 Ben 有多幸运。就这样，Ben 在商店里发现了一个奇妙的花瓶！]
]

=== 7.2.1 超参数调整

我们将先告诉你一些非常基础的超参数作为起点，并请你为其他超参数找到效果良好的设置。

*词表大小* 10000。典型的词表大小在数万到数十万之间。你应该改变这一取值，看看词表和模型行为会如何变化。

*上下文长度* 256。像 TinyStories 这样的简单数据集可能不需要很长的序列长度，但对于后面的 OpenWebText 数据，你可能需要改变该值。试着改变它，观察它对每次迭代的运行时间和最终困惑度的影响。

*`d_model`* 512。这比许多小型 Transformer 论文中使用的 768 维略小，但能让训练更快。

*`d_ff`* 1344。这大约是 $8/3 d_"model"$，同时是 64 的倍数，有利于 GPU 性能。

*RoPE theta 参数* $Theta$ 10000。

*层数和头数* 4 层、16 个头。两者合起来会给出约 17M 个非 embedding 参数，这是一个相当小的 Transformer。

*处理的 token 总数* 327,680,000（你的 batch size × 总步数 × 上下文长度应大致等于这个值）。

你需要通过一些试错，为以下其他超参数找到良好的默认值：学习率、学习率预热、AdamW 的其他超参数（$beta_1$、$beta_2$、$epsilon$）以及权重衰减。你可以在 D. P. Kingma et al. [22] 中找到这类超参数的一些典型取值。

=== 7.2.2 把各部分整合起来

现在，你可以把所有部分整合起来：取得一个训练好的 BPE tokenizer，对训练数据集进行分词，并在你编写的训练循环中运行它。*重要提示：*如果你的实现正确且高效，上述超参数在 1 块 B200 GPU 上的运行时间应约为 20–30 分钟。如果你的运行时间远长于此，请检查并确保你的数据加载、checkpoint 保存或验证损失计算代码没有成为运行时间的瓶颈，并确认你的实现已正确地完成批处理。

=== 7.2.3 调试模型架构的技巧与建议

我们强烈建议你熟练掌握 IDE 内置的调试器（例如 VSCode/Zed）；与用 print 语句调试相比，这会为你节省时间。如果你使用文本编辑器，可以使用 `ipdb` 之类的工具。调试模型架构时，还有一些其他良好实践：

- 开发任何神经网络架构时，一个常见的第一步是让模型过拟合单个 minibatch。如果你的实现正确，你应该能够很快将训练损失降到接近零。
- 在模型的各个组件中设置调试断点，检查中间张量的形状，确保它们符合你的预期。
- 监控激活值、模型权重和梯度的范数，确保它们没有爆炸或消失。

#problem("问题（learning_rate）：调整学习率（2 B200 小时）（3 分）")[
  学习率是最需要调整的超参数之一。以你训练好的基础模型为起点，回答以下问题：

  *(a)* 对学习率进行超参数扫描，并报告最终损失（如果优化器发散，请注明发散）。

  *交付物：* 与多个学习率对应的学习曲线。解释你的超参数搜索策略。

  *交付物：* 一个在 TinyStories 上验证损失（每 token）至多为 1.45 的模型。

  #tip("低资源提示：在 CPU 或 Apple Silicon 上训练若干步")[
    如果你在 cpu 或 mps 上运行，则应改为将处理的 token 总数减少到 40,000,000；这足以生成相当流畅的文本。你也可以将目标验证损失从 1.45 上调到 2.00。

    在我们的 M4 Max 芯片和 36 GB 内存上，用调好的学习率运行参考实现时，取 batch size × 总步数 × 上下文长度 = 32 × 5000 × 256 = 40,960,000 个 token，在 cpu 上耗时 1 小时 22 分钟，在 mps 上耗时 36 分钟。在第 5000 步时，我们达到 1.80 的验证损失。

    一些额外提示：

    - 当使用 $N$ 个训练步时，我们建议调整余弦学习率衰减调度，使其恰好在第 $N$ 步结束衰减（即达到最小学习率）。
    - 使用 mps 时，不要使用 TF32 内核，即不要像在 cuda 设备上那样设置：

      ```python
      torch.set_float32_matmul_precision('high')
      ```

      我们尝试在 mps 上启用 TF32 内核（torch 2.9.0 版本），发现后端有时会使用静默出错的内核，导致训练不稳定。

    - 你可以通过使用 `torch.compile` 对模型进行 JIT 编译来加速训练。具体而言：

      - 在 cpu 上，用以下方式编译模型：

        ```python
        model = torch.compile(model)
        ```

      - 在 mps 上，你可以用以下方式在一定程度上优化反向传播：

        ```python
        model = torch.compile(model, backend="aot_eager")
        ```

      截至 torch 2.9.0 版本，mps 尚不支持使用 Inductor 进行编译。
  ]

  *(b)* 业内经验认为，最佳学习率位于“稳定性的边缘”。请研究学习率开始发散的点与你的最佳学习率之间的关系。

  *交付物：* 随着学习率增大而得到的学习曲线，其中至少包含一次发散的训练，并分析这与收敛速率的关系。
]

现在让我们改变批大小，看看训练会发生什么变化。批大小很重要——它让我们可以通过更大的矩阵乘法从 GPU 获得更高的效率，但我们真的总是希望批大小很大吗？让我们做些实验来找出答案。

#problem("问题（batch_size_experiment）：批大小变化（1 B200 小时）（1 分）")[
  将批大小从 1 一直变化到 GPU 显存上限。中间至少尝试几个批大小，包括 64 和 128 这类典型大小。

  *交付物：* 不同批大小训练对应的学习曲线。如有必要，应重新优化学习率。

  *交付物：* 用几句话讨论你对批大小及其训练影响的发现。
]

现在有了你的 decoder，我们就可以生成文本了！我们将从模型中生成文本，看看效果如何。作为参考，你得到的输出至少应与下面的示例一样好。

#example("示例（ts_generate_example）：TinyStories 语言模型的输出样例")[
  Once upon a time, there was a pretty girl named Lily. She loved to eat gum, especially the big black one. One day, Lily’s mom asked her to help cook dinner. Lily was so excited! She loved to help her mom. Lily’s mom made a big pot of soup for dinner. Lily was so happy and said, “Thank you, Mommy! I love you.” She helped her mom pour the soup into a big bowl. After dinner, Lily’s mom made some yummy soup. Lily loved it! She said, “Thank you, Mommy! This soup is so yummy!” Her mom smiled and said, “I’m glad you like it, Lily.” They finished cooking and continued to cook together. The end.

  #text(size: 0.92em)[*中文译文：* 从前，有一个叫 Lily 的漂亮女孩。她喜欢吃口香糖，尤其是那种黑色的大块口香糖。有一天，Lily 的妈妈让她帮忙做晚饭。Lily 非常兴奋！她喜欢帮妈妈的忙。Lily 的妈妈为晚饭做了一大锅汤。Lily 非常高兴，说：“谢谢你，妈妈！我爱你。”她帮妈妈把汤倒进一个大碗里。晚饭后，Lily 的妈妈又做了一些美味的汤。Lily 很喜欢！她说：“谢谢你，妈妈！这汤真好喝！”她妈妈微笑着说：“我很高兴你喜欢，Lily。”她们做完了饭，又继续一起做饭。故事结束。]
]

#tip("低资源提示：在 CPU 或 Apple Silicon 上生成文本")[
  如果你改用处理 40M 个 token 的低资源配置，你应该会看到仍然像英语、但不如上面流畅的生成结果。例如，下面是我们用 40M 个 token 训练的 TinyStories 语言模型得到的输出样例：

  Once upon a time, there was a little girl named Sue. Sue had a tooth that she loved very much. It was his best head. One day, Sue went for a walk and met a ladybug! They became good friends and played on the path together.

  “Hey, Polly! Let’s go out!” said Tim. Sue looked at the sky and saw that it was difficult to find a way to dance shining. She smiled and agreed to help the talking!“

  As Sue watched the sky moved, what it was. She

  #text(size: 0.92em)[*中文译文：* 从前，有一个叫 Sue 的小女孩。Sue 有一颗她非常喜欢的牙齿。那是他最好的头。有一天，Sue 去散步，遇到了一只瓢虫！它们成了好朋友，一起在小路上玩耍。

  “嘿，Polly！我们出去吧！”Tim 说。Sue 看了看天空，发现很难找到一种闪耀着跳舞的方式。她微笑着，同意帮忙说话！“

  Sue 看着天空移动，那是什么。她]
]

以下是准确的题目表述以及我们的要求：

#problem("问题（generate）：生成文本（1 分）")[
  使用你的 decoder 和训练好的 checkpoint，报告你的模型生成的文本。你可能需要调整 decoder 参数（temperature、top-p 等）以获得流畅的输出。

  *交付物：* 至少 256 个 token 的文本转储（或直到第一个 `<|endoftext|>` token），并简要评论此输出的流畅性，以及至少两个影响此输出好坏的因素。
]

== 7.3 消融实验与架构修改

理解 Transformer 的最好方法就是真正修改它，看看它的行为如何变化。现在我们将做几个简单的消融和修改。

=== 消融 1：层归一化

人们常说，层归一化对于 Transformer 训练的稳定性很重要。但也许我们想冒点险。让我们从每个 Transformer 块中移除 RMSNorm，看看会发生什么。

#problem("问题（layer_norm_ablation）：移除 RMSNorm 并训练（0.5 B200 小时）（1 分）")[
  移除 Transformer 中所有的 RMSNorm 并训练。在之前的最优学习率下会发生什么？你能通过使用更低的学习率获得稳定性吗？

  *交付物：* 移除 RMSNorm 并训练时的学习曲线，以及最佳学习率下的学习曲线。

  *交付物：* 用几句话评论 RMSNorm 的影响。
]

现在让我们研究另一个乍看之下似乎很随意的层归一化选择。Pre-norm Transformer 块定义为

$ z = x + "MultiHeadSelfAttention"("RMSNorm"(x)) $

$ y = z + "FFN"("RMSNorm"(z)). $

这是对原始 Transformer 架构少数几项“共识”修改之一；原始架构采用的是 post-norm 方法，定义为

$ z = "RMSNorm"(x + "MultiHeadSelfAttention"(x)) $

$ y = "RMSNorm"(z + "FFN"(z)). $

让我们改回 post-norm 方法，看看会发生什么。

#problem("问题（pre_norm_ablation）：实现 post-norm 并训练（0.5 B200 小时）（1 分）")[
  把你的 pre-norm Transformer 实现改成 post-norm 版本。用 post-norm 模型训练，看看会发生什么。

  *交付物：* post-norm Transformer 的学习曲线，并与 pre-norm 版本进行比较。
]

我们看到，层归一化对 Transformer 的行为有重大影响，甚至层归一化的位置也很重要。

=== 消融 2：位置嵌入

接下来我们将研究位置嵌入对模型性能的影响。具体来说，我们会将我们的基础模型（使用 RoPE）与完全不使用位置嵌入（NoPE）的模型进行比较。事实证明，仅解码器（decoder-only）Transformer，即我们实现的带有因果掩码的模型，理论上可以在没有显式提供位置嵌入的情况下推断相对或绝对位置信息 [Y.-H. H. Tsai et al., 2019; A. Kazemnejad et al., 2023]。现在我们将通过实验测试 NoPE 相比 RoPE 的表现。

#problem("问题（no_pos_emb）：实现 NoPE（0.5 B200 小时）（1 分）")[
  修改你使用 RoPE 的 Transformer 实现，彻底移除位置嵌入信息，看看会发生什么。

  *交付物：* 比较 RoPE 与 NoPE 性能的学习曲线。
]

=== 消融 3：SwiGLU vs. SiLU

接下来，我们将遵循 N. Shazeer [20] 的思路，测试前馈网络（feed-forward network）中门控的重要性：比较 SwiGLU 前馈网络与使用 SiLU 激活但没有门控线性单元（GLU）的前馈网络的性能：

$ "FFN"_"SiLU"(x) = W_2 "SiLU"(W_1 x). $

回想一下，在我们的 SwiGLU 实现中，我们将前馈网络内部层的维度设置为大约 $d_"ff" = 8/3 d_"model"$（同时确保 $d_"ff" mod 64 = 0$，以便利用 GPU tensor core）。在这个消融基线中，你的 $"FFN"_"SiLU"$ 实现应改为设置 $d_"ff" = 4 times d_"model"$，以大致匹配默认 SwiGLU 前馈网络的参数量（后者有三个而不是两个权重矩阵）。

#problem("问题（swiglu_ablation）：SwiGLU 与 SiLU（0.5 B200 小时）（1 分）")[
  *交付物：* 一条比较 SwiGLU 与 SiLU 前馈网络性能的学习曲线，两者的参数量应大致匹配。

  *交付物：* 用几句话讨论你的发现。
]

#tip("低资源提示：GPU 资源有限的在线学生应在 TinyStories 上测试修改")[
  在本作业的其余部分，我们将转向更大规模、噪声更多的网页数据集（OpenWebText），尝试架构修改，并（可选地）向课程排行榜提交结果。

  在 OpenWebText 上把语言模型训练到流畅需要很长时间，因此我们建议 GPU 资源有限的在线学生继续在 TinyStories 上测试修改（使用验证损失作为评估性能的指标）。
]

== 7.4 在 OpenWebText 上运行

现在我们将转向一个更标准的、由网页抓取构建的预训练数据集。OpenWebText [A. Gokaslan et al., 2019] 的一个小样本也以单个文本文件的形式提供：访问该文件的方法见第 1 节。

下面是一个来自 OpenWebText 的示例。注意这里的文本更加真实、复杂和多样。你可能想浏览一下训练数据集，以了解网页抓取语料的训练数据是什么样子。

#example("示例（owt_example）：OWT 中的一个样例")[
  Baseball Prospectus director of technology Harry Pavlidis took a risk when he hired Jonathan Judge.

  Pavlidis knew that, as Alan Schwarz wrote in The Numbers Game, “no corner of American culture is more precisely counted, more passionately quantified, than performances of baseball players.” With a few clicks here and there, you can find out that Noah Syndergaard’s fastball revolves more than 2,100 times per minute on its way to the plate, that Nelson Cruz had the game’s highest average exit velocity among qualified hitters in 2016 and myriad other tidbits that seem ripped from a video game or science fiction novel. The rising ocean of data has empowered an increasingly important actor in baseball’s culture: the analytical hobbyist.

  That empowerment comes with added scrutiny – on the measurements, but also on the people and publications behind them. With Baseball Prospectus, Pavlidis knew all about the backlash that accompanies quantitative imperfection. He also knew the site’s catching metrics needed to be reworked, and that it would take a learned mind – someone who could tackle complex statistical modeling problems – to complete the job.

  “He freaks us out.” Harry Pavlidis

  Pavlidis had a hunch that Judge “got it” based on the latter’s writing and their interaction at a site-sponsored ballpark event. […]

  #text(size: 0.92em)[*中文译文：* Baseball Prospectus 的技术总监 Harry Pavlidis 在聘用 Jonathan Judge 时冒了一次险。

  Pavlidis 知道，正如 Alan Schwarz 在《The Numbers Game》中所写：“美国文化中，没有什么比棒球运动员的表现被统计得更精确、被更热情地量化了。”只需随手点几下，你就能查到：Noah Syndergaard 的快速球在飞向本垒板的途中每分钟旋转超过 2,100 次；Nelson Cruz 在 2016 年合格击球手中拥有全场最高的平均击球初速；还有无数其他仿佛从电子游戏或科幻小说里摘出来的趣闻。不断上涨的数据海洋，赋予了棒球文化中一个日益重要的角色以力量：分析型爱好者。

  这种赋能也带来了更多审视——不仅针对测量数据，也针对数据背后的人和出版物。在 Baseball Prospectus，Pavlidis 对伴随量化不完美而来的反弹了如指掌。他也知道，该网站的接球指标需要重新设计，而这需要一个有学问的人——一个能够解决复杂统计建模问题的人——才能完成这项工作。

  “他让我们抓狂。”Harry Pavlidis

  Pavlidis 有一种直觉，认为 Judge“懂了”：依据是后者的文章以及他们在网站赞助的一场球场活动上的互动。[…]]
]

*注意：* 你可能需要为这个实验重新调整学习率或批大小等超参数。

#problem("问题（main_experiment）：在 OWT 上做实验（2 B200 小时）（2 分）")[
  在 OpenWebText 上训练你的语言模型，使用与 TinyStories 相同的模型架构和总训练迭代次数。这个模型表现如何？

  *交付物：* 你的语言模型在 OpenWebText 上的学习曲线。描述与 TinyStories 相比损失的差异——我们应该如何解读这些损失？

  *交付物：* OpenWebText 语言模型生成的文本，格式与 TinyStories 的输出相同。这段文本的流畅性如何？为什么在模型和计算预算都与 TinyStories 相同的情况下，输出质量却更差？
]

== 7.5 你自己的修改 + 排行榜

恭喜你走到这一步。你快要完成了！现在你将尝试改进 Transformer 架构，并看看你的超参数和架构与班上其他同学相比处于什么水平。

=== 排行榜规则

除了以下限制外，没有其他限制：

*运行时间：* 你的提交在 B200 上最多可以运行 45 分钟。如果你使用 SLURM 或 Modal，可能需要在提交脚本中强制执行这一限制。

*数据：* 你只能使用我们提供的 OpenWebText 训练数据集。

除此之外，你可以随心所欲。

如果你在寻找可以实现的改进思路，可以参考以下一些资源：

- 最先进的开源 LLM 系列，例如 Llama 3 [A. Grattafiori et al., 2024] 或 Qwen 2.5 [A. Yang et al., 2024]。
- NanoGPT speedrun 仓库（`github.com/KellerJordan/modded-nanogpt`），社区成员在其中发布了许多用于“速通”小规模语言模型预训练的有趣修改。例如，一项可追溯到原始 Transformer 论文的常见修改是将输入 embedding 与输出 embedding 的权重绑定在一起（见 A. Vaswani et al. [8]（第 3.4 节）和 A. Chowdhery et al. [16]（第 2 节））。如果你确实尝试权重绑定，可能需要减小 embedding/LM head 初始化的标准差。

在尝试完整的 45 分钟运行之前，你会希望先在 OpenWebText 的一个小子集或 TinyStories 上测试这些想法。

需要提醒的是，你可能会发现某些在这个排行榜上效果良好的修改并不能推广到更大规模的预训练。我们将在课程的 scaling laws 单元中进一步探讨这一想法。

#problem("问题（leaderboard）：排行榜（10 B200 小时）（6 分）")[
  你将在上述排行榜规则下训练一个模型，目标是在 0.75 B200 小时内最小化你的语言模型的验证损失。

  *交付物：* 最终记录的验证损失、一条明确显示横轴为实际运行时间（wall-clock time）且小于 45 分钟的相关学习曲线，以及对你所做工作的描述。我们期望排行榜提交至少能超过 5.0 损失这一朴素基线。在此提交到排行榜：`github.com/stanford-cs336/assignment1-basics-leaderboard`。
]

= 参考文献

#[
  #set par(
    hanging-indent: 1.9em,
    justify: false,
    leading: 0.95em,
    spacing: 0.72em,
  )
  #set text(size: 9.3pt)

  [1] R. Eldan and Y. Li, “TinyStories: How Small Can Language Models Be and Still Speak Coherent English?.” 2023.

  [2] A. Gokaslan, V. Cohen, E. Pavlick, and S. Tellex, “OpenWebText corpus.” 2019.

  [3] R. Sennrich, B. Haddow, and A. Birch, “Neural Machine Translation of Rare Words with Subword Units,” in Proc. of ACL, 2016.

  [4] C. Wang, K. Cho, and J. Gu, “Neural Machine Translation with Byte-Level Subwords.” 2019.

  [5] P. Gage, “A new algorithm for data compression,” C Users Journal, vol. 12, no. 2, pp. 23–38, Feb. 1994.

  [6] A. Radford, J. Wu, R. Child, D. Luan, D. Amodei, and I. Sutskever, “Language Models are Unsupervised Multitask Learners.” 2019.

  [7] A. Radford, K. Narasimhan, T. Salimans, and I. Sutskever, “Improving Language Understanding by Generative Pre-Training.” 2018.

  [8] A. Vaswani et al., “Attention is All you Need,” in Proc. of NeurIPS, 2017.

  [9] T. Q. Nguyen and J. Salazar, “Transformers without Tears: Improving the Normalization of Self-Attention,” in Proc. of IWSWLT, 2019.

  [10] R. Xiong et al., “On Layer Normalization in the Transformer Architecture,” in Proc. of ICML, 2020.

  [11] J. L. Ba, J. R. Kiros, and G. E. Hinton, “Layer Normalization.” 2016.

  [12] H. Touvron et al., “LLaMA: Open and Efficient Foundation Language Models.” 2023.

  [13] B. Zhang and R. Sennrich, “Root Mean Square Layer Normalization,” in Proc. of NeurIPS, 2019.

  [14] A. Grattafiori et al., “The Llama 3 Herd of Models.” [Online]. Available: https://arxiv.org/abs/2407.21783

  [15] A. Yang et al., “Qwen2.5 Technical Report,” arXiv preprint arXiv:2412.15115, 2024.

  [16] A. Chowdhery et al., “PaLM: Scaling Language Modeling with Pathways.” 2022.

  [17] D. Hendrycks and K. Gimpel, “Bridging Nonlinearities and Stochastic Regularizers with Gaussian Error Linear Units.” 2016.

  [18] S. Elfwing, E. Uchibe, and K. Doya, “Sigmoid-Weighted Linear Units for Neural Network Function Approximation in Reinforcement Learning.” [Online]. Available: https://arxiv.org/abs/1702.03118

  [19] Y. N. Dauphin, A. Fan, M. Auli, and D. Grangier, “Language Modeling with Gated Convolutional Networks.” [Online]. Available: https://arxiv.org/abs/1612.08083

  [20] N. Shazeer, “GLU Variants Improve Transformer.” 2020.

  [21] J. Su, Y. Lu, S. Pan, B. Wen, and Y. Liu, “RoFormer: Enhanced Transformer with Rotary Position Embedding.” 2021.

  [22] D. P. Kingma and J. Ba, “Adam: A Method for Stochastic Optimization,” in Proc. of ICLR, 2015.

  [23] I. Loshchilov and F. Hutter, “Decoupled Weight Decay Regularization,” in Proc. of ICLR, 2019.

  [24] T. B. Brown et al., “Language Models are Few-Shot Learners,” in Proc. of NeurIPS, 2020.

  [25] J. Kaplan et al., “Scaling Laws for Neural Language Models.” 2020.

  [26] J. Hoffmann et al., “Training Compute-Optimal Large Language Models.” 2022.

  [27] A. Holtzman, J. Buys, L. Du, M. Forbes, and Y. Choi, “The Curious Case of Neural Text Degeneration,” in Proc. of ICLR, 2020.

  [28] Y.-H. H. Tsai, S. Bai, M. Yamada, L.-P. Morency, and R. Salakhutdinov, “Transformer Dissection: An Unified Understanding for Transformer’s Attention via the Lens of Kernel,” in Proceedings of the 2019 Conference on Empirical Methods in Natural Language Processing and the 9th International Joint Conference on Natural Language Processing (EMNLP-IJCNLP), K. Inui, J. Jiang, V. Ng, and X. Wan, Eds., Hong Kong, China: Association for Computational Linguistics, Nov. 2019, pp. 4344–4353. doi: 10.18653/v1/D19-1443.

  [29] A. Kazemnejad, I. Padhi, K. Natesan, P. Das, and S. Reddy, “The Impact of Positional Encoding on Length Generalization in Transformers,” in Thirty-seventh Conference on Neural Information Processing Systems, 2023. [Online]. Available: https://openreview.net/forum?id=Drrl2gcjzl
]
