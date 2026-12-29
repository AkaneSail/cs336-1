// Shared layout and callout styles for the Chinese translation.
#set page(
  paper: "us-letter",
  margin: (x: 0.78in, top: 0.72in, bottom: 0.8in),
  numbering: "1",
  number-align: center,
)
#set text(
  font: ("New Computer Modern", "Songti SC"),
  size: 10pt,
  lang: "zh",
  region: "cn",
  hyphenate: false,
)
#set par(justify: true, leading: 1.02em, spacing: 1.08em)
#set list(indent: 0.4em, body-indent: 0.55em, spacing: 0.7em)
#set enum(indent: 0.4em, body-indent: 0.55em, spacing: 0.7em)
#set math.equation(numbering: "(1)")
#set math.equation(supplement: none)
#set raw(tab-size: 4)

#show heading.where(level: 1): it => {
  set text(size: 15.5pt, weight: "bold")
  [#v(15pt)#it#v(6pt)]
}
#show heading.where(level: 2): it => {
  set text(size: 12pt, weight: "bold")
  [#v(10pt)#it#v(4pt)]
}
#show heading.where(level: 3): it => {
  set text(size: 10.7pt, weight: "bold")
  [#v(8pt)#it#v(3pt)]
}

#show raw.where(block: false): set text(font: "DejaVu Sans Mono", size: 0.88em)
#show raw.where(block: true): it => block(
  width: 100%,
  fill: rgb("#F6F6F8"),
  inset: (x: 9pt, y: 8pt),
  radius: 2pt,
  above: 0.8em,
  below: 0.9em,
)[
  #set text(font: "DejaVu Sans Mono", size: 8.1pt, lang: "en")
  #set par(leading: 0.62em, justify: false, spacing: 0.6em)
  #it
]

#let problem(title, body) = block(
  width: 100%,
  breakable: true,
  stroke: 0.8pt + rgb("#D9822B"),
  inset: (left: 13pt, right: 13pt, top: 10pt, bottom: 11pt),
  above: 1.1em,
  below: 1.1em,
)[
  #set text(size: 9.3pt)
  #set par(leading: 0.95em, spacing: 0.72em, justify: false)
  #block(sticky: true, above: 0pt, below: 0pt)[
    #text(size: 9.9pt, weight: "bold")[#title]
    #v(0.2em)
    #line(length: 100%, stroke: 0.45pt + rgb("#D9822B"))
    #v(0.15em)
  ]
  #body
]

#let example(title, body) = block(
  width: 100%,
  breakable: true,
  fill: rgb("#F6F6F8"),
  stroke: (top: 0.6pt + rgb("#C7C7CF"), bottom: 0.6pt + rgb("#C7C7CF")),
  inset: (left: 12pt, right: 12pt, top: 9pt, bottom: 10pt),
  above: 1em,
  below: 1em,
)[
  #set text(size: 9.2pt)
  #set par(leading: 0.92em, spacing: 0.68em, justify: false)
  #block(sticky: true, above: 0pt, below: 0pt)[
    #text(size: 9.6pt, weight: "bold")[#title]
    #v(0.15em)
    #line(length: 100%, stroke: 0.45pt + rgb("#BDBDC5"))
    #v(0.15em)
  ]
  #body
]

#let tip(title, body) = block(
  width: 100%,
  breakable: true,
  fill: rgb("#EEF5FC"),
  stroke: (
    left: 2pt + rgb("#6C9BC7"),
    top: 0.4pt + rgb("#B7D0E8"),
    bottom: 0.4pt + rgb("#B7D0E8"),
    right: 0.4pt + rgb("#B7D0E8"),
  ),
  inset: (left: 13pt, right: 12pt, top: 9pt, bottom: 10pt),
  above: 1em,
  below: 1em,
)[
  #set text(size: 9.2pt)
  #set par(leading: 0.92em, spacing: 0.68em, justify: false)
  #block(sticky: true, above: 0pt, below: 0pt)[
    #text(size: 9.6pt, weight: "bold", fill: rgb("#245A8A"))[#title]
    #v(0.15em)
    #line(length: 100%, stroke: 0.45pt + rgb("#8FB4D4"))
    #v(0.15em)
  ]
  #body
]

#let aside(body) = block(
  width: 100%,
  breakable: true,
  fill: rgb("#F8F8F8"),
  stroke: (left: 1.6pt + rgb("#9A9A9A")),
  inset: (left: 11pt, right: 10pt, top: 8pt, bottom: 8pt),
  above: 0.9em,
  below: 0.9em,
)[
  #set text(size: 9.3pt)
  #set par(leading: 0.92em, justify: false)
  #body
]

#let fig(path, cap, width: 100%) = align(center)[
  #image(path, width: width)
  #v(3pt)
  #block(above: 0pt, below: 0pt)[
    #set text(size: 8.8pt)
    #cap
  ]
]

#set document(
  title: "CS336 作业 1（基础）：构建 Transformer 语言模型（中文译本）",
  author: "CS336 课程组；中文译本",
  keywords: ("CS336", "Transformer", "BPE", "中文译本"),
)

// Title and reader-facing notes.
#align(center)[
  #text(size: 18pt, weight: "bold")[CS336 作业 1（基础）：构建 Transformer 语言模型]
  #v(0.5em)
  #text(size: 9.5pt)[版本 26.0.3]
  #linebreak()
  #text(size: 9.5pt)[CS336 课程组]
  #linebreak()
  #text(size: 9.5pt)[2026 年春季学期]
]

#v(0.6em)
#block(
  width: 100%,
  fill: rgb("#F7F9FC"),
  stroke: (left: 1.6pt + rgb("#4E7FB0")),
  inset: (left: 11pt, right: 10pt, top: 7pt, bottom: 7pt),
)[
  #set text(size: 8.6pt)
  #set par(leading: 0.9em, justify: true)
  *中文译本说明：*本译本依据官方英文讲义 26.0.3 版翻译，保留原章节、题号、公式编号与代码结构；BPE、Transformer、RoPE、RMSNorm、AdamW 等技术术语沿用英文。作为英文语料使用的示例保留原文并附中文译文。若译本与英文原版有出入，请以原版为准。
  #linebreak()
  英文原版：#link("https://github.com/stanford-cs336/assignment1-basics")[github.com/stanford-cs336/assignment1-basics]
]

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

== 2.5 BPE 分词器训练实验

让我们在 TinyStories 数据集上训练一个字节级 BPE 分词器。查找/下载该数据集的说明见第 1 节。开始之前，我们建议先看一看 TinyStories 数据集，了解其中包含什么样的数据。

*并行化预分词*

你会发现，预分词步骤是一个主要瓶颈。你可以使用内置库 #box[`multiprocessing`] 并行化代码，从而加速预分词。具体而言，我们建议在并行实现预分词时，将语料分块，并确保每个分块的边界都位于某个特殊 token 的开头。你可以原样使用以下链接中的起始代码来获取分块边界，然后据此把工作分配到各个进程中：

#text(size: 0.82em)[#link("https://github.com/stanford-cs336/assignment1-basics/blob/main/cs336_basics/pretokenization_example.py")[#box[`https://github.com/stanford-cs336/assignment1-basics/blob/main/cs336_basics/pretokenization_example.py`]]]

这种分块方式始终是有效的，因为我们从不希望跨文档边界进行合并。就本作业而言，你总可以按这种方式切分。不必担心收到一个非常大、不包含 #box[`<|endoftext|>`] 的语料这种边缘情况。

*预分词前移除特殊 token*

在使用正则表达式模式（通过 #box[`re.finditer`]）运行预分词之前，你应当从语料（或者在使用并行实现时，从你的分块）中剥离所有特殊 token。请确保在特殊 token 处切分，这样就不会跨过这些 token 所界定的文本发生合并。例如，如果你的语料（或分块）形如 #box[`[Doc 1]<|endoftext|>[Doc 2]`]，就应当在特殊 token #box[`<|endoftext|>`] 处切分，并分别对 #box[`[Doc 1]`] 和 #box[`[Doc 2]`] 进行预分词，从而不会跨文档边界发生合并。换言之，特殊 token 在训练期间构成硬性分割边界，但它们本身不应计入合并统计。可以用 #box[`re.split`] 并以 #box[`"|".join(special_tokens)`] 作为分隔符来实现（需谨慎使用 #box[`re.escape`]，因为特殊 token 中可能含有 #box[`|`]）。测试 #box[`test_train_bpe_special_tokens`] 会检查这一点。

*优化合并步骤*

上面风格化示例中 BPE 训练的朴素实现很慢，因为每进行一次合并，它都要遍历所有字节对来找出最频繁的字节对。然而，每次合并之后，只有与所合并字节对重叠的那些字节对的计数会发生变化。因此，与其显式遍历每一对字节来统计字节对频率，不如为所有字节对的计数建立索引并增量更新这些计数，从而提高 BPE 训练速度。借助这种缓存过程，你可以获得显著的加速，不过我们注意到，BPE 训练中的合并部分在 Python 中#emph[无法]并行化。

#tip("低资源提示：性能分析")[
  你应当使用 #box[`cProfile`] 或 #box[`py-spy`] 等性能分析工具来找出实现中的瓶颈，并集中优化这些瓶颈。
]

#tip("低资源提示：“缩小规模”")[
  不要一上来就在完整的 TinyStories 数据集上训练分词器，我们建议先在数据的一个小规模子集上训练：即一个“调试数据集”。例如，你可以改为在 TinyStories 验证集上训练分词器，它有 22K 篇文档，而不是 2.12M 篇。这体现了在可能时尽量缩小规模以加快开发的一般策略：例如使用更小的数据集、更小的模型规模等。选择调试数据集的大小或超参数配置需要仔细斟酌：你希望调试集足够大，以便出现与完整配置相同的瓶颈（这样你做的优化才能推广到完整配置），但也不要大到需要运行很久。
]

#problem("问题（train_bpe）：BPE 分词器训练（15 分）")[
  *交付物：* 编写一个函数，给定输入文本文件的路径，训练一个（字节级）BPE 分词器。你的 BPE 训练函数应当（至少）处理以下输入参数：

  *输入*

  - #box[`input_path: str`]：BPE 分词器训练数据所在文本文件的路径。
  - #box[`vocab_size: int`]：一个正整数，定义最终词表大小的上限（包括初始字节词表、通过合并产生的词表项，以及任何特殊 token）。
  - #box[`special_tokens: list[str]`]：要加入词表的字符串列表。训练期间，将它们视为硬性边界，阻止跨越它们所占范围进行合并；但在计算合并统计时不要包含它们。

  你的 BPE 训练函数应返回得到的词表和合并：

  *输出*

  - #box[`vocab: dict[int, bytes]`]：分词器词表，是从 #box[`int`]（词表中的 token ID）到 #box[`bytes`]（token 字节）的映射。
  - #box[`merges: list[tuple[bytes, bytes]]`]：训练产生的 BPE 合并列表。每个列表项是一个字节元组 #box[`(<token1>, <token2>)`]，表示 #box[`<token1>`] 与 #box[`<token2>`] 进行了合并。合并应按创建顺序排列。

  要用我们提供的测试来检验你的 BPE 训练函数，首先需要实现 [#box[`adapters.run_train_bpe`]] 处的测试适配器。然后运行 #box[`uv run pytest tests/test_train_bpe.py`]。你的实现应当能够通过所有测试。可选地（这可能需要投入大量时间），你可以用某种系统级语言实现训练方法的关键部分，例如 C++（可考虑 #box[`cppyy`] 或 #box[`nanobind`]）或 Rust（使用 #box[`PyO3`]）。如果这样做，请注意区分哪些操作需要复制数据，哪些可以直接从 Python 内存读取，并确保留下构建说明，或者确保仅使用 #box[`pyproject.toml`] 就能完成构建。还要注意，GPT-2 正则表达式在大多数正则引擎中并未得到良好支持，而在支持它的多数引擎中又会过慢。我们已经验证 #box[`Oniguruma`] 速度尚可且支持负向前瞻，但 Python 中的 #box[`regex`] 包甚至可以说更快。
]

#problem("问题（train_bpe_tinystories）：在 TinyStories 上训练 BPE（2 分）")[
  *(a)* 在 TinyStories 数据集上训练一个字节级 BPE 分词器，最大词表大小为 10,000。请确保将 TinyStories 的 #box[`<|endoftext|>`] 特殊 token 加入词表。将得到的词表和合并序列化到磁盘，以便进一步检查。训练花费了多少时间和内存？词表中最长的 token 是什么？这合理吗？

  *资源需求：* ≤ 30 分钟（不使用 GPU），≤ 30 GB RAM

  *提示：* 如果在预分词阶段使用 #box[`multiprocessing`]，并利用下面两个事实，你的 BPE 训练应该能在 2 分钟以内完成：
  - (a) #box[`<|endoftext|>`] token 在数据文件中分隔文档。
  - (b) 在应用 BPE 合并之前，#box[`<|endoftext|>`] token 会作为特殊情况处理。

  *交付物：* 一到两句话的回答。

  *(b)* 对你的代码进行性能分析。分词器训练过程的哪个部分耗时最多？

  *交付物：* 一到两句话的回答。
]

接下来，我们将尝试在 OpenWebText 数据集上训练一个字节级 BPE 分词器。与之前一样，我们建议先看一看该数据集，以便更好地了解其内容。

#problem("问题（train_bpe_expts_owt）：在 OpenWebText 上训练 BPE（2 分）")[
  *(a)* 在 OpenWebText 数据集上训练一个字节级 BPE 分词器，最大词表大小为 32,000。将得到的词表和合并序列化到磁盘，以便进一步检查。词表中最长的 token 是什么？这合理吗？

  *资源需求：* ≤ 12 小时（不使用 GPU），≤ 100 GB RAM

  *交付物：* 一到两句话的回答。

  *(b)* 比较并对比你分别在 TinyStories 和 OpenWebText 上训练得到的分词器。

  *交付物：* 一到两句话的回答。
]

== 2.6 BPE 分词器：编码与解码

在作业的上一部分中，我们实现了一个函数，用于在输入文本上训练 BPE 分词器，从而得到分词器词表和 BPE 合并列表。现在，我们将实现一个 BPE 分词器，它加载给定的词表和合并列表，并利用它们将文本编码为 token ID 以及从 token ID 解码为文本。

=== 2.6.1 编码文本

用 BPE 编码文本的过程与训练 BPE 词表的方式类似。主要有以下几个步骤。

*第 1 步：预分词。* 我们首先对序列进行预分词，并将每个预 token 表示为 UTF-8 字节序列，就像在 BPE 训练中那样。我们会在每个预 token 内部将这些字节合并为词表元素，每个预 token 独立处理（不跨预 token 边界进行合并）。

*第 2 步：应用合并。* 然后，我们取出 BPE 训练期间创建的词表元素合并序列，并按照#emph[相同的创建顺序]将其应用到我们的预 token 上。

#example("示例（bpe_encoding）：BPE 编码示例")[
  例如，假设我们的输入字符串是 #box[`'the cat ate'`]，我们的词表是 {#box[`0: b' '`], #box[`1: b'a'`], #box[`2: b'c'`], #box[`3: b'e'`], #box[`4: b'h'`], #box[`5: b't'`], #box[`6: b'th'`], #box[`7: b' c'`], #box[`8: b' a'`], #box[`9: b'the'`], #box[`10: b' at'`]}，而我们学到的合并是 [#box[`(b't', b'h')`], #box[`(b' ', b'c')`], #box[`(b' ', b'a')`], #box[`(b'th', b'e')`], #box[`(b' a', b't')`]]。首先，预分词器会把该字符串切分为 #box[`['the', ' cat', ' ate']`]。然后，我们逐个查看每个预 token 并应用 BPE 合并。

  第一个预 token #box[`'the'`] 最初表示为 #box[`[b't', b'h', b'e']`]。查看合并列表，我们确定第一个适用的合并是 #box[`(b't', b'h')`]，并用它将这个预 token 变成 #box[`[b'th', b'e']`]。然后，我们回到合并列表，确定下一个适用的合并是 #box[`(b'th', b'e')`]，它将预 token 变成 #box[`[b'the']`]。最后，再次查看合并列表，我们发现没有更多适用于该字符串的合并了（因为整个预 token 已经被合并成单个 token），因此 BPE 合并的应用到此结束。对应的整数序列是 #box[`[9]`]。

  对其余预 token 重复这一过程，可以看到预 token #box[`' cat'`] 在应用 BPE 合并后表示为 #box[`[b' c', b'a', b't']`]，对应的整数序列是 #box[`[7, 1, 5]`]。最后一个预 token #box[`' ate'`] 在应用 BPE 合并后表示为 #box[`[b' at', b'e']`]，对应的整数序列是 #box[`[10, 3]`]。因此，编码输入字符串的最终结果是 #box[`[9, 7, 1, 5, 10, 3]`]。
]

*特殊 token*

你的分词器在对文本进行编码时，应当能够正确处理用户自定义的特殊 token（这些特殊 token 在构造分词器时提供）。

*内存注意事项*

假设我们想要对一个无法完整放入内存的大文本文件进行分词。为了高效地对这个大文件（或任何其他数据流）进行分词，我们需要将其切分为可管理的块，并依次处理每一块，从而使内存复杂度保持恒定，而不是随文本大小线性增长。在此过程中，我们需要确保 token 不跨越分块边界，否则我们得到的切分结果将不同于把整个序列读入内存进行分词的朴素方法。

=== 2.6.2 解码文本

要将整数 token ID 序列解码回原始文本，我们只需在词表中查找每个 ID 对应的条目（一个字节序列），将它们拼接在一起，然后将这些字节解码为 Unicode 字符串。请注意，输入的 ID 并不保证能映射到合法的 Unicode 字符串（因为用户可以输入任意的整数 ID 序列）。如果输入的 token ID 无法产生合法的 Unicode 字符串，你应当用官方的 Unicode 替换字符 U+FFFD 替换格式错误的字节。#footnote[关于 Unicode 替换字符的更多信息，请参见 #link("https://en.wikipedia.org/wiki/Specials_(Unicode_block)#Replacement_character")[#box[`en.wikipedia.org/wiki/Specials_(Unicode_block)#Replacement_character`]]。] #box[`bytes.decode`] 的 #box[`errors`] 参数控制如何处理 Unicode 解码错误；使用 #box[`errors='replace'`] 会自动用替换标记替换格式错误的数据。

#problem("问题（tokenizer）：实现分词器（15 分）")[
  *交付物：* 实现一个 #box[`Tokenizer`] 类，给定词表和合并列表后，能将文本编码为整数 ID，并将整数 ID 解码为文本。你的分词器还应当支持用户提供的特殊 token（如果这些 token 尚不在词表中，就将它们追加到词表中）。我们推荐以下接口：

  #box[`def __init__(self, vocab, merges, special_tokens=None)`] 从给定的词表、合并列表以及（可选的）特殊 token 列表构造一个分词器。该函数应接受以下参数：

  - #box[`vocab: dict[int, bytes]`]
  - #box[`merges: list[tuple[bytes, bytes]]`]
  - #box[`special_tokens: list[str] | None = None`]

  #box[`def from_files(cls, vocab_filepath, merges_filepath, special_tokens=None)`] 类方法，从序列化的词表和合并列表（格式与你的 BPE 训练代码输出相同）以及（可选的）特殊 token 列表构造并返回一个 #box[`Tokenizer`]。该方法应接受以下额外参数：

  - #box[`vocab_filepath: str`]
  - #box[`merges_filepath: str`]
  - #box[`special_tokens: list[str] | None = None`]

  #box[`def encode(self, text: str) -> list[int]`] 将输入文本编码为 token ID 序列。

  #box[`def encode_iterable(self, iterable: Iterable[str]) -> Iterator[int]`] 给定一个字符串可迭代对象（例如 Python 文件句柄），返回一个惰性产生 token ID 的生成器。对于无法直接加载到内存的大文件，这是实现内存高效分词所必需的。

  #box[`def decode(self, ids: list[int]) -> str`] 将 token ID 序列解码为文本。

  要用我们提供的测试来检验你的 #box[`Tokenizer`]，首先需要实现 [#box[`adapters.get_tokenizer`]] 处的测试适配器。然后运行 #box[`uv run pytest tests/test_tokenizer.py`]。你的实现应当能够通过所有测试。
]

== 2.7 实验

#problem("问题（tokenizer_experiments）：分词器实验（4 分）")[
  *(a)* 从 TinyStories 和 OpenWebText 中分别抽取 10 篇文档。使用你此前训练好的 TinyStories 和 OpenWebText 分词器（词表大小分别为 10K 和 32K），将这些抽样文档编码为整数 ID。每个分词器的压缩比（字节/token）是多少？

  *交付物：* 一到两句话的回答。

  *(b)* 如果你用 TinyStories 分词器对 OpenWebText 样本进行分词，会发生什么？请比较压缩比，和/或定性地描述会发生什么。

  *交付物：* 一到两句话的回答。

  *(c)* 估计你的分词器的吞吐量（例如以字节/秒为单位）。对 Pile 数据集（825GB 的文本）进行分词需要多长时间？

  *交付物：* 一到两句话的回答。

  *(d)* 使用你的 TinyStories 和 OpenWebText 分词器，分别将各自的训练集和开发集编码为整数 token ID 序列。我们稍后会用这些数据来训练语言模型。我们建议将 token ID 序列化为数据类型为 #box[`uint16`] 的 NumPy 数组。为什么 #box[`uint16`] 是合适的选择？

  *交付物：* 一到两句话的回答。
]

= 3 Transformer 语言模型架构

语言模型接收一个批处理的整数 token ID 序列作为输入（即形状为 `(batch_size, sequence_length)` 的 `torch.Tensor`），并返回一个（批处理的）词表上归一化的概率分布（即形状为 `(batch_size, sequence_length, vocab_size)` 的 PyTorch Tensor），其中预测的分布是每个输入 token 之后的下一个词的分布。训练语言模型时，我们使用这些下一词预测来计算实际下一词与预测下一词之间的交叉熵损失。在推理阶段从语言模型生成文本时，我们取最后一个时间步（即序列中的最后一项）预测出的下一词分布来生成序列中的下一个 token（例如，取概率最高的 token、从分布中采样等），将生成的 token 追加到输入序列，然后重复这一过程。

在本部分作业中，你将从头开始构建这个 Transformer 语言模型。我们会先对该模型做一个高层次的描述，然后逐步细化各个组件。

== 3.1 Transformer 语言模型

给定一个 token ID 序列，Transformer 语言模型使用输入嵌入将 token ID 转换为稠密向量，将嵌入后的 token 传入 `num_layers` 个 Transformer 块，然后应用一个可学习的线性投影（“输出嵌入”或“LM head”）来产生预测的下一 token logits。示意图见图 1。

#block(breakable: false, above: 9pt, below: 8pt)[
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 10pt,
    align: bottom,
    fig("figures/fig1.svg", [图 1：Transformer 语言模型概览。]),
    fig("figures/fig2.svg", [图 2：pre-norm Transformer 块。]),
  )
]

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

#v(4pt)
#fig("figures/fig3.svg", [图 3：比较 SiLU（又称 Swish）与 ReLU 激活函数。], width: 78%)
#v(4pt)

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
