= 1 作业概述

在本作业中，你将从头构建训练一个标准 Transformer 语言模型（LM）所需的全部组件，并训练一些模型。

*你将实现什么*

+ 字节对编码（BPE）分词器（第 2 节）
+ Transformer 语言模型（LM）（第 3 节）
+ 交叉熵损失函数与 AdamW 优化器（第 4 节）
+ 训练循环，并支持序列化和加载模型与优化器状态（第 5 节）

*你将运行什么*

+ 在 TinyStories 数据集上训练 BPE 分词器。
+ 用训练好的分词器对数据集进行编码，将其转换为整数 ID 序列。
+ 在 TinyStories 数据集上训练 Transformer LM。
+ 使用训练好的 Transformer LM 进行样本生成，并评估困惑度。
+ 在 OpenWebText 上训练模型，并将你得到的困惑度提交到排行榜。

*你可以使用什么*

我们期望你从头构建每个组件。特别地，除了以下内容之外，你不得使用 `torch.nn`、`torch.nn.functional` 或 `torch.optim` 中的任何定义：

- `torch.nn.Parameter`
- `torch.nn` 中的容器类（例如 `Module`、`ModuleList`、`Sequential` 等）。#footnote[完整列表见 #link("https://pytorch.org/docs/stable/nn.html#containers")[pytorch.org/docs/stable/nn.html\#containers]。]
- `torch.optim.Optimizer` 基类

你可以使用任何其他 PyTorch 定义。如果你想使用某个函数或类，但不确定它是否被允许，欢迎在 Slack 上提问。拿不准时，请思考使用它是否会损害本作业的“从头实现”理念。

*关于 AI 工具的声明*

AI 可以完全自主地解决作业的许多部分。这使得深入参与课程材料并从中学习变得更加困难。

允许使用 AI 工具回答高层次的概念性问题，或提供函数签名、库 API 等低层次的编程文档。但是，不得使用 AI 工具实现任何作业的任何部分。这包括编码智能体（例如 Cursor Agents、Codex、Claude Code）和 AI 自动补全（例如 Cursor Tab、GitHub Copilot）。使用 AI 智能体时，请确保它使用所提供的 `AGENTS.md` 文件。使用聊天机器人时，也应附上作业题目。

我们强烈建议你在完成作业时关闭 IDE 中的 AI 自动补全（例如 Cursor Tab、GitHub Copilot）（不过非 AI 的自动补全，例如函数名自动补全，完全没有问题）。以前的学生指出，关闭 AI 自动补全能让人更容易深入理解课程材料。

完整的 AI 政策请参阅#link("https://docs.google.com/document/d/1SZAlExB1qAc9izHt54gwunNpjKE6wXb8Y7yA_e-baK8/edit?tab=t.0")[此文档]。

*代码是什么样子*

作业代码以及本讲义均可在 GitHub 上获取：

#align(center)[#link("https://github.com/stanford-cs336/assignment1-basics")[github.com/stanford-cs336/assignment1-basics]]

请 `git clone` 该仓库。如果有任何更新，我们会通知你，以便你 `git pull` 获取最新版本。

+ `cs336_basics/*`：这是你编写代码的地方。注意这里没有任何代码——你可以完全按照自己的想法从头实现！
+ `adapters.py`：这里有一组你的代码必须具备的功能。对于每项功能（例如缩放点积注意力），只需调用你的代码来填写其实现（例如 `run_scaled_dot_product_attention`）。注意：你对 `adapters.py` 的修改不应包含任何实质性逻辑；这只是胶水代码。
+ `test_*.py`：这里包含你必须通过的所有测试（例如 `test_scaled_dot_product_attention`），这些测试会调用 `adapters.py` 中定义的钩子。不要编辑测试文件。

*如何提交*

提交时，请运行 `make_submission.sh` 构建提交用的 zip 文件。如果你有不想包含在提交 zip 中的大型数据文件或检查点，请务必将它们添加到脚本的排除列表中。

你需要向 Gradescope 提交以下文件：

- `writeup.pdf`：回答所有书面问题。请将回答排版好。
- `code.zip`：包含你编写的所有代码。

若要提交到排行榜，请向以下地址提交 PR：

#align(center)[#link("https://github.com/stanford-cs336/assignment1-basics-leaderboard")[github.com/stanford-cs336/assignment1-basics-leaderboard]]

详细的提交说明请参阅排行榜仓库中的 `README.md`。

*从哪里获取数据集*

本作业将使用两个预处理好的数据集：TinyStories [R. Eldan et al., 2023] 和 OpenWebText [A. Gokaslan et al., 2019]。这两个数据集都是单个大型纯文本文件。

如果你随课程一起完成作业，可以在计算指南中找到下载数据集的说明。

如果你是自行在家里跟进，可以使用 `README.md` 中的命令下载这些文件。

#tip("低资源提示：开篇")[
  在本课程的各份作业讲义中，我们会就如何在 GPU 资源较少或没有 GPU 的情况下完成作业的某些部分提供建议。例如，我们有时会建议*缩小*数据集或模型规模，或说明如何在 Mac 集成 GPU 或 CPU 上运行训练代码。你会在蓝色框中看到这些“低资源提示”（就像这个框一样）。即使你是已注册的斯坦福学生并能使用课程机器，这些提示也可能帮助你更快地迭代并节省时间，因此我们建议你阅读它们！
]

#tip("低资源提示：在 Apple Silicon 或 CPU 上完成作业 1")[
  借助课程组的参考答案代码，我们可以在配备 36 GB RAM 的 Apple M4 Max 芯片上训练一个 LM，使其生成相当流畅的文本：在 Metal GPU（MPS）上用时不到 5 分钟，在 CPU 上约需 30 分钟。如果这些术语对你来说意义不大，不用担心！只需知道，如果你有一台较新的笔记本电脑，并且你的实现正确且高效，你就能训练出一个小型 LM，生成相当流畅的简单儿童故事。

  在作业的后续部分，我们会说明如果你使用 CPU 或 MPS，需要做出哪些修改。
]

= 2 字节对编码（BPE）分词器

在作业的第一部分，我们将训练并实现一个字节级字节对编码（BPE）分词器 [R. Sennrich et al., 2016; C. Wang et al., 2019]。具体来说，我们会将任意（Unicode）字符串表示为一个字节序列，并在这个字节序列上训练 BPE 分词器。随后，我们将使用该分词器把文本（字符串）编码为 token（整数序列），用于语言建模。

== 2.1 Unicode 标准

Unicode 是一种文本编码标准，它将字符映射到整数码点。截至 Unicode 17.0（2025 年 9 月发布），该标准定义了涵盖 172 种文字的 159,801 个字符。例如，字符“s”的码点是 115（通常记作 `U+0073`，其中 `U+` 是约定俗成的前缀，`0073` 是 115 的十六进制表示），字符“牛”的码点是 29275。在 Python 中，你可以使用 `ord()` 函数将单个 Unicode 字符转换为其整数表示。`chr()` 函数则将一个整数 Unicode 码点转换为包含相应字符的字符串。

```python
>>> ord('牛')
29275
>>> chr(29275)
'牛'
```

#problem("问题（unicode1）：理解 Unicode（1 分）")[
  *(a)* `chr(0)` 返回什么 Unicode 字符？\
  #h(1.2em) *交付物：* 一句话回答。

  *(b)* 该字符的字符串表示（`__repr__()`）与它的打印表示有何不同？\
  #h(1.2em) *交付物：* 一句话回答。

  *(c)* 当这个字符出现在文本中时会发生什么？在 Python 解释器中尝试以下操作，看看结果是否符合你的预期，这可能会有所帮助：

```python
>>> chr(0)
>>> print(chr(0))
>>> "this is a test" + chr(0) + "string"
>>> print("this is a test" + chr(0) + "string")
```

  #h(1.2em) *交付物：* 一句话回答。
]

== 2.2 Unicode 编码

尽管 Unicode 标准定义了从字符到码点（整数）的映射，但直接在 Unicode 码点上训练分词器并不现实，因为词表会大到难以承受（约 15 万项）且稀疏（许多字符非常罕见）。因此，我们将使用 Unicode 编码，它将 Unicode 字符转换为字节序列。Unicode 标准本身定义了三种编码：UTF-8、UTF-16 和 UTF-32，其中 UTF-8 是互联网上的主导编码（超过 98% 的网页）。

要将 Unicode 字符串编码为 UTF-8，可以使用 Python 中的 `encode()` 函数。要访问 Python `bytes` 对象的底层字节值，可以遍历它（例如调用 `list()`）。最后，可以使用 `decode()` 函数将 UTF-8 字节串解码为 Unicode 字符串。

```python
>>> test_string = "hello! こんにちは!"
>>> utf8_encoded = test_string.encode("utf-8")
>>> print(utf8_encoded)
b'hello! \xe3\x81\x93\xe3\x82\x93\xe3\x81\xab\xe3\x81\xa1\xe3\x81\xaf!'
>>> print(type(utf8_encoded))
<class 'bytes'>
>>> # 获取编码后字符串的字节值（0 到 255 的整数）。
>>> list(utf8_encoded)
[104, 101, 108, 108, 111, 33, 32, 227, 129, 147, 227, 130, 147, 227, 129, 171, 227, 129,
161, 227, 129, 175, 33]
>>> # 一个字节不一定对应一个 Unicode 字符！
>>> print(len(test_string))
13
>>> print(len(utf8_encoded))
23
>>> print(utf8_encoded.decode("utf-8"))
hello! こんにちは!
```

通过将 Unicode 码点转换为字节序列（例如通过 UTF-8 编码），我们实际上是把一个码点序列（具有 159,801 个有效值的 21 位整数）转换为一个字节值序列（取值范围为 0 到 255 的整数）。长度为 256 的字节词表要容易处理得多。使用字节级分词时，我们不必担心词表外 token，因为任何输入文本都可以表示为 0 到 255 的整数序列。

#problem("问题（unicode2）：Unicode 编码（3 分）")[
  *(a)* 为什么我们更倾向于在 UTF-8 编码的字节上训练分词器，而不是 UTF-16 或 UTF-32？比较这些编码在不同输入字符串上的输出可能会有所帮助。\
  #h(1.2em) *交付物：* 用一两句话回答。

  *(b)* 考虑以下（错误的）函数，它旨在将一个 UTF-8 字节串解码为 Unicode 字符串。为什么这个函数是错误的？请给出一个会产生错误结果的输入字节串示例。

```python
def decode_utf8_bytes_to_str_wrong(bytestring: bytes):
    return "".join([bytes([b]).decode("utf-8") for b in bytestring])
>>> decode_utf8_bytes_to_str_wrong("hello".encode("utf-8"))
'hello'
```

  #h(1.2em) *交付物：* 给出一个会使 `decode_utf8_bytes_to_str_wrong` 产生错误输出的输入字节串示例，并用一句话解释该函数为什么错误。

  *(c)* 给出一个无法解码为任何 Unicode 字符的双字节序列。\
  #h(1.2em) *交付物：* 给出一个示例，并用一句话解释。
]

== 2.3 子词分词

虽然字节级分词可以缓解词级分词器面临的词表外问题，但将文本分词为字节会导致输入序列非常长。这会拖慢模型训练，因为一个包含 10 个词的句子在词级语言模型中可能只有 10 个 token，而在字符级模型中可能有 50 个甚至更多 token（取决于词的长度）。处理这些更长的序列需要在模型的每一步进行更多计算。此外，在字节序列上进行语言建模也很困难，因为更长的输入序列会在数据中产生长期依赖。

子词分词介于词级分词器和字节级分词器之间。请注意，字节级分词器的词表有 256 个条目（字节值为 0 到 255）。子词分词器以更大的词表规模换取对输入字节序列更好的压缩。例如，如果字节序列 `b'the'` 经常出现在我们的原始文本训练数据中，为它分配一个词表条目就能将这个 3-token 序列缩减为单个 token。

我们如何选择要加入词表的这些子词单元？R. Sennrich et al. [3] 提出使用字节对编码（BPE；P. Gage [5]），这是一种压缩算法，它迭代地将出现最频繁的字节对替换（“合并”）为一个新的、未使用的索引。请注意，该算法通过向词表添加子词 token 来最大化输入序列的压缩——如果一个词在输入文本中出现足够多次，它就会被表示为一个子词单元。

通过 BPE 构建词表的子词分词器通常称为 BPE 分词器。在本作业中，我们将实现一个字节级 BPE 分词器，其词表项是字节或合并后的字节序列，这在处理词表外 token 和保持可接受的输入序列长度两方面兼得两者之长。构建 BPE 分词器词表的过程称为对 BPE 分词器进行“训练”。

== 2.4 BPE 分词器训练

BPE 分词器的训练过程包含三个主要步骤。

*词表初始化*

分词器词表是从字节串 token 到整数 ID 的一一映射。由于我们训练的是字节级 BPE 分词器，初始词表就是所有字节的集合。由于字节值有 256 种可能，初始词表的大小为 256。

*预分词*

有了词表之后，原则上你可以统计文本中字节彼此相邻出现的频率，并从出现最频繁的字节对开始合并。然而，这在计算上非常昂贵，因为每次合并都必须完整遍历一遍语料。此外，直接在整份语料上合并字节可能会产生仅在标点上有差异的 token（例如 `dog!` 与 `dog.`）。这些 token 会被分配完全不同的 token ID，尽管它们很可能在语义上高度相似（因为它们只在标点上不同）。

为了避免这种情况，我们对语料进行预分词。你可以把它看作对语料的一种粗粒度分词，帮助我们统计字符对出现的频率。例如，单词 `text` 可能是一个出现 10 次的预 token。在这种情况下，当我们统计字符 ‘t’ 和 ‘e’ 相邻出现的频率时，会看到单词 `text` 中 ‘t’ 和 ‘e’ 相邻，于是可以直接把它们的计数增加 10，而不必遍历语料。由于我们训练的是字节级 BPE 模型，每个预 token 都表示为一个 UTF-8 字节序列。

R. Sennrich et al. [3] 的原始 BPE 实现仅通过按空白字符切分（即 `s.split(" ")`）来进行预分词。这种方法在基于 SentencePiece 的分词器中仍然存在（例如 Llama 1 和 Llama 2 的分词器）。

大多数现代分词器使用基于正则表达式的预分词器，这一做法来自 GPT-2；A. Radford et al. [6]。我们将使用原始正则表达式的一种稍加美化形式，它取自 #link("https://github.com/openai/tiktoken/pull/234/files")[github.com/openai/tiktoken/pull/234/files]：

```python
>>> PAT = r"""'(?:[sdmt]|ll|ve|re)| ?\p{L}+| ?\p{N}+| ?[^\s\p{L}\p{N}]+|\s+(?!\S)|\s+"""
```

用这个预分词器交互式地切分一些文本，可能有助于更好地理解它的行为：

```python
>>> # 需要 `regex` 包
>>> import regex as re
>>> re.findall(PAT, "some text that i'll pre-tokenize")
['some', ' text', ' that', ' i', "'ll", ' pre', '-', 'tokenize']
```

不过，在你的代码中使用它时，应该使用 `re.finditer`，以免在构建预 token 到计数的映射时把预分词得到的词存储起来。

*计算 BPE 合并*

现在，我们已经将输入文本转换为预 token，并将每个预 token 表示为一个 UTF-8 字节序列，接下来就可以计算 BPE 合并（即训练 BPE 分词器）。从高层来看，BPE 算法会迭代地统计每一个字节对，并找出频率最高的字节对（“A”、“B”）。随后，这个最频繁字节对（“A”、“B”）的每一次出现都会被合并，即替换为一个新的 token “AB”。这个新的合并 token 会被加入词表；因此，BPE 训练后的最终词表大小等于初始词表大小（在本作业中为 256）加上训练期间执行的 BPE 合并操作次数。为了提高 BPE 训练的效率，我们不考虑跨越预 token 边界的字节对。#footnote[注意，原始的 BPE 表述 R. Sennrich et al. [3] 规定要包含一个词尾 token。我们在训练字节级 BPE 模型时不添加词尾 token，因为所有字节（包括空白字符和标点）都包含在模型的词表中。由于我们显式地表示空格和标点，学习到的 BPE 合并会自然地反映这些词边界。] 在计算合并时，如果字节对频率出现并列，则确定性地选择字典序更大的字节对。例如，如果字节对（“A”、“B”）、（“A”、“C”）、（“B”、“ZZ”）和（“BA”、“A”）都具有最高频率，我们将合并（“BA”、“A”）：

```python
>>> max([("A", "B"), ("A", "C"), ("B", "ZZ"), ("BA", "A")])
('BA', 'A')
```

*特殊 token*

通常，一些字符串（例如 `<|endoftext|>`）被用来编码元数据（例如文档之间的边界）。在编码文本时，通常希望将某些字符串视为“特殊 token”，它们绝不应被拆分为多个 token（即始终保留为单个 token）。例如，序列结束字符串 `<|endoftext|>` 应始终保留为单个 token（即单个整数 ID），以便我们知道何时停止从语言模型生成。这些特殊 token 必须加入词表，因此它们有对应的固定 token ID。

R. Sennrich et al. [3] 的算法 1 给出了一种效率较低的 BPE 分词器训练实现（基本上遵循我们上面概述的步骤）。作为第一个练习，实现并测试这个函数可能有助于检验你的理解。

#example("示例（bpe_example）：BPE 训练示例")[
  下面是来自 R. Sennrich et al. [3] 的一个风格化示例。考虑由以下文本组成的语料：

```text
low low low low low
lower lower widest widest widest
newest newest newest newest newest newest
```

  并且词表中有一个特殊 token `<|endoftext|>`。

  *词表*

  我们用特殊 token `<|endoftext|>` 和 256 个字节值初始化词表。

  *预分词*

  为了简单起见并聚焦于合并过程，在本例中我们假设预分词仅按空白字符切分。当我们进行预分词并计数后，得到如下频率表。

  `{low: 5, lower: 2, widest: 3, newest: 6}`

  将其表示为 `dict[tuple[bytes, ...], int]` 会很方便，例如 `{(l,o,w): 5, …}`。请注意，即使单个字节在 Python 中也是一个 `bytes` 对象。Python 中没有用于表示单个字节的 `byte` 类型，就像 Python 中没有用于表示单个字符的 `char` 类型一样。

  *合并*

  我们首先查看每一对相邻字节，并累加它们所在单词的频率，得到 `{lo: 7, ow: 7, we: 8, er: 2, wi: 3, id: 3, de: 3, es: 9, st: 9, ne: 6, ew: 6}`。字节对 `('e', 's')` 和 `('s', 't')` 频率并列，因此我们选择字典序更大的字节对 `('s', 't')`。然后我们合并预 token，得到 `{(l,o,w): 5, (l,o,w,e,r): 2, (w,i,d,e,st): 3, (n,e,w,e,st): 6}`。

  在第二轮中，我们看到 `(e, st)` 是最常见的字节对（计数为 9），合并后得到 `{(l,o,w): 5, (l,o,w,e,r): 2, (w,i,d,est): 3, (n,e,w,est): 6}`。继续这样合并，最终得到的合并序列为 `['s t', 'e st', 'o w', 'l ow', 'w est', 'n e', 'ne west', 'w i', 'wi d', 'wid est', 'low e', 'lowe r']`。

  如果取前 6 次合并，我们得到 `['s t', 'e st', 'o w', 'l ow', 'w est', 'n e']`，词表元素将是 `[<|endoftext|>, [...256 BYTE CHARS], st, est, ow, low, west, ne]`。

  有了这个词表和这组合并规则，单词 `newest` 将被分词为 `[ne, west]`。
]
