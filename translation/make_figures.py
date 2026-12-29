from pathlib import Path
import math

out = Path('figures')
out.mkdir(exist_ok=True)
FONT = "'Songti SC', 'Hiragino Sans GB', 'Arial Unicode MS', sans-serif"

def box(x, y, w, h, fill, label, fs=15, rx=6, stroke='#333333', sw=1.3, fill_opacity=None):
    op = f' fill-opacity="{fill_opacity}"' if fill_opacity is not None else ''
    lines = label.split('\n')
    lh = fs + 4
    first = y + h/2 - (len(lines)-1)*lh/2 + fs*0.35
    txt = ''.join(
        f'<text x="{x+w/2}" y="{first+i*lh}" text-anchor="middle" font-family="{FONT}" font-size="{fs}" fill="#111111">{line}</text>\n'
        for i, line in enumerate(lines)
    )
    return (f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" stroke="{stroke}" stroke-width="{sw}"{op} />\n' + txt)

def arrow(x1, y1, x2, y2, marker='arrow'):
    return f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="#333333" stroke-width="1.6" marker-end="url(#{marker})" />\n'

def line(x1,y1,x2,y2,stroke='#333333',sw=1.5,dash=None,marker=None):
    d = f' stroke-dasharray="{dash}"' if dash else ''
    m = f' marker-end="url(#{marker})"' if marker else ''
    return f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" stroke="{stroke}" stroke-width="{sw}"{d}{m} />\n'

def svg(w,h,body,defs=''):
    return f'''<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">
<defs>
  <marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
    <path d="M 0 0 L 10 5 L 0 10 z" fill="#333333" />
  </marker>
  {defs}
</defs>
<rect width="100%" height="100%" fill="#ffffff"/>
{body}</svg>'''

# Figure 1
b = []
b.append(box(68, 420, 224, 34, '#F2C4C4', 'Token 嵌入', 15))
b.append(arrow(180, 498, 180, 459))
b.append('<text x="180" y="515" text-anchor="middle" font-family="%s" font-size="15" fill="#111111">输入</text>\n' % FONT)
b.append(arrow(180, 420, 180, 400))
b.append(box(68, 362, 224, 34, '#E6E6E6', 'Transformer 块', 15))
b.append('<text x="180" y="356" text-anchor="middle" font-family="%s" font-size="22" fill="#333333">…</text>\n' % FONT)
b.append(box(68, 310, 224, 34, '#E6E6E6', 'Transformer 块', 15))
# brace on the right
b.append('<path d="M 302 310 L 310 310 L 315 315 L 315 335 Q 315 345 325 345 Q 315 345 315 355 L 315 382 L 310 387 L 302 387" fill="none" stroke="#333333" stroke-width="1.4"/>\n')
b.append('<text x="332" y="340" text-anchor="start" font-family="%s" font-size="13" fill="#111111">num_layers 个</text>\n' % FONT)
b.append('<text x="332" y="358" text-anchor="start" font-family="%s" font-size="13" fill="#111111">Transformer 块</text>\n' % FONT)
b.append(arrow(180, 310, 180, 292))
b.append(box(68, 256, 224, 34, '#FFF0B2', '归一化', 15))
b.append(arrow(180, 256, 180, 238))
b.append(box(68, 202, 224, 34, '#DCCAE9', '线性层（输出嵌入）', 14))
b.append(arrow(180, 202, 180, 184))
b.append(box(98, 148, 164, 34, '#C9E6C0', 'Softmax', 15))
b.append(arrow(180, 148, 180, 126))
b.append('<text x="180" y="90" text-anchor="middle" font-family="%s" font-size="15" fill="#111111">输出</text>\n' % FONT)
b.append('<text x="180" y="110" text-anchor="middle" font-family="%s" font-size="15" fill="#111111">概率分布</text>\n' % FONT)
(out/'fig1.svg').write_text(svg(430, 525, ''.join(b)))

# Figure 2
b = []
b.append('<rect x="70" y="38" width="330" height="424" rx="18" fill="#F1F1F1" stroke="#333333" stroke-width="1.5"/>\n')
# labels top/bottom
b.append('<text x="235" y="20" text-anchor="middle" font-family="%s" font-size="13" fill="#111111">输出张量，形状</text>\n' % FONT)
b.append('<text x="235" y="36" text-anchor="middle" font-family="%s" font-size="13" fill="#111111">(batch_size, seq_len, d_model)</text>\n' % FONT)
b.append('<text x="235" y="485" text-anchor="middle" font-family="%s" font-size="13" fill="#111111">输入张量，形状</text>\n' % FONT)
b.append('<text x="235" y="502" text-anchor="middle" font-family="%s" font-size="13" fill="#111111">(batch_size, seq_len, d_model)</text>\n' % FONT)
# main vertical boxes
b.append(box(155, 404, 160, 32, '#FFF0B2', 'RMSNorm', 14))
b.append(box(135, 314, 200, 58, '#F2D2B2', '因果多头自注意力\n（使用 RoPE）', 14))
b.append(box(200, 270, 60, 30, '#C9E6C0', '相加', 13))
b.append(box(155, 211, 160, 32, '#FFF0B2', 'RMSNorm', 14))
b.append(box(125, 118, 220, 58, '#C9DDF2', '逐位置前馈网络\n（SwiGLU）', 14))
b.append(box(200, 74, 60, 30, '#C9E6C0', '相加', 13))
# vertical arrows
b.append(arrow(235, 472, 235, 438))
b.append(arrow(235, 404, 235, 374))
b.append(arrow(235, 314, 235, 302))
b.append(arrow(235, 270, 235, 245))
b.append(arrow(235, 211, 235, 178))
b.append(arrow(235, 118, 235, 106))
b.append(arrow(235, 74, 235, 40))
# residual: input -> add1
b.append('<path d="M 235 450 L 110 450 L 110 285 L 198 285" fill="none" stroke="#333333" stroke-width="1.5" marker-end="url(#arrow)"/>\n')
# residual: after add1 -> add2
b.append('<path d="M 235 252 L 110 252 L 110 89 L 198 89" fill="none" stroke="#333333" stroke-width="1.5" marker-end="url(#arrow)"/>\n')
(out/'fig2.svg').write_text(svg(440, 520, ''.join(b)))

# Figure 3: activation functions
W,H=650,460
left,right,top,bottom=75,600,35,380
xmin,xmax,ymin,ymax=-5,5,-5,5
def X(x): return left+(x-xmin)/(xmax-xmin)*(right-left)
def Y(y): return bottom-(y-ymin)/(ymax-ymin)*(bottom-top)
b=[]
# grid and ticks
for t in [-4,-2,0,2,4]:
    b.append(f'<line x1="{X(t)}" y1="{top}" x2="{X(t)}" y2="{bottom}" stroke="#DDDDDD" stroke-width="1"/>\n')
    b.append(f'<line x1="{left}" y1="{Y(t)}" x2="{right}" y2="{Y(t)}" stroke="#DDDDDD" stroke-width="1"/>\n')
    b.append(f'<line x1="{X(t)}" y1="{bottom}" x2="{X(t)}" y2="{bottom+6}" stroke="#333333" stroke-width="1.2"/>\n')
    b.append(f'<line x1="{left-6}" y1="{Y(t)}" x2="{left}" y2="{Y(t)}" stroke="#333333" stroke-width="1.2"/>\n')
    b.append(f'<text x="{X(t)}" y="{bottom+25}" text-anchor="middle" font-family="{FONT}" font-size="14" fill="#111111">{t}</text>\n')
    b.append(f'<text x="{left-14}" y="{Y(t)+5}" text-anchor="end" font-family="{FONT}" font-size="14" fill="#111111">{t}</text>\n')
# axes
b.append(line(left,0,right,0,'#333333',1.4) if False else f'<line x1="{left}" y1="{Y(0)}" x2="{right}" y2="{Y(0)}" stroke="#333333" stroke-width="1.4"/>\n')
b.append(f'<line x1="{X(0)}" y1="{top}" x2="{X(0)}" y2="{bottom}" stroke="#333333" stroke-width="1.4"/>\n')
b.append(f'<text x="{(left+right)/2}" y="{bottom+55}" text-anchor="middle" font-family="{FONT}" font-size="16" fill="#111111">x</text>\n')
b.append(f'<text x="28" y="{(top+bottom)/2}" text-anchor="middle" transform="rotate(-90 28 {(top+bottom)/2})" font-family="{FONT}" font-size="16" fill="#111111">SiLU(x) 的取值</text>\n')
# curves
pts_silu=[]; pts_relu=[]; pts_id=[]
for i in range(401):
    x=xmin+(xmax-xmin)*i/400
    silu=x/(1+math.exp(-x)) if x>-50 else 0
    pts_silu.append((X(x),Y(silu)))
    pts_relu.append((X(x),Y(max(0,x))))
    pts_id.append((X(x),Y(x)))
def polyline(pts,color,dash=None,sw=2.2):
    d=f' stroke-dasharray="{dash}"' if dash else ''
    return f'<polyline points="{" ".join(f"{x:.2f},{y:.2f}" for x,y in pts)}" fill="none" stroke="{color}" stroke-width="{sw}"{d} stroke-linecap="round" stroke-linejoin="round"/>\n'
b.append(polyline(pts_id,'#C0392B','2 4'))
b.append(polyline(pts_relu,'#2E8B57','7 4'))
b.append(polyline(pts_silu,'#2F6DB3'))
# legend
b.append('<rect x="92" y="48" width="260" height="80" rx="3" fill="#ffffff" fill-opacity="0.94" stroke="#B0B0B0" stroke-width="1"/>\n')
b.append('<line x1="104" y1="66" x2="148" y2="66" stroke="#2F6DB3" stroke-width="2.4"/>\n')
b.append(f'<text x="158" y="70" font-family="{FONT}" font-size="13" fill="#111111">SiLU：f(x)=x·σ(x)</text>\n')
b.append('<line x1="104" y1="90" x2="148" y2="90" stroke="#C0392B" stroke-width="2.4" stroke-dasharray="2 4"/>\n')
b.append(f'<text x="158" y="94" font-family="{FONT}" font-size="13" fill="#111111">恒等：f(x)=x</text>\n')
b.append('<line x1="104" y1="114" x2="148" y2="114" stroke="#2E8B57" stroke-width="2.4" stroke-dasharray="7 4"/>\n')
b.append(f'<text x="158" y="118" font-family="{FONT}" font-size="13" fill="#111111">ReLU：f(x)=max(0,x)</text>\n')
(out/'fig3.svg').write_text(svg(W,H,''.join(b)))
print('written', *sorted(p.name for p in out.glob('*.svg')))
