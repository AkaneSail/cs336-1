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
