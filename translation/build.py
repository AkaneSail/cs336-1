from pathlib import Path

base = Path(__file__).resolve().parent
cn = base / 'cn'

FIG12 = r'''
#block(breakable: false, above: 9pt, below: 8pt)[
  #grid(
    columns: (1fr, 1fr),
    column-gutter: 10pt,
    align: bottom,
    fig("figures/fig1.svg", [图 1：Transformer 语言模型概览。]),
    fig("figures/fig2.svg", [图 2：pre-norm Transformer 块。]),
  )
]
'''.strip()

FIG3 = r'''
#v(4pt)
#fig("figures/fig3.svg", [图 3：比较 SiLU（又称 Swish）与 ReLU 激活函数。], width: 78%)
#v(4pt)
'''.strip()

parts = []
for i in range(1, 9):
    p = cn / f'part{i:02d}.typ'
    if not p.exists():
        raise SystemExit(f'missing {p}')
    text = p.read_text()
    text = text.replace('// FIGURE_1_2', FIG12)
    text = text.replace('// FIGURE_3', FIG3)
    parts.append(text.strip())

final = '\n\n'.join([
    (cn / '00_styles.typ').read_text().strip(),
    (cn / 'front.typ').read_text().strip(),
    *parts,
]) + '\n'
(base / 'zh.typ').write_text(final)
print(f'wrote {base / "zh.typ"} ({len(final):,} chars)')
