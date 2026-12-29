# 中文译本排版源文件

- 最终成品：上级目录的 `cs336_assignment1_basics_zh-CN.pdf`
- 对应英文原版：CS336 Assignment 1 (basics), Version 26.0.3
- 排版引擎：Typst 0.14.2

本目录保留了分段译文、统一样式、标题页与三张重新绘制的中文图。

重新生成：

```bash
python3 build.py
typst compile zh.typ cs336_assignment1_basics_zh-CN.pdf
```

图表源文件在 `figures/`，由 `make_figures.py` 生成。
