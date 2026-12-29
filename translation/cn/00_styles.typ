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
