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
