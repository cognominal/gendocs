// Shared helpers: callout boxes and figure shortcut.

#let box-base(title, color, body) = block(
  width: 100%,
  inset: (x: 10pt, y: 8pt),
  radius: 3pt,
  fill: color.lighten(90%),
  stroke: (left: 2.5pt + color),
  breakable: true,
)[
  #text(weight: "bold", fill: color, size: 9.5pt, upper(title))
  #v(-0.3em)
  #set text(size: 10pt)
  #body
]

/// A key idea worth remembering.
#let keyidea(body) = box-base("Key idea", rgb("#1f4e79"), body)
/// A side remark or aside.
#let aside(body) = box-base("Aside", rgb("#6b6b6b"), body)
/// A claim made by a model's proponents, not established by the wider community.
#let claim(body) = box-base("Proponents' claim", rgb("#b5452b"), body)
/// Something to watch out for, or a point where the text is uncertain.
#let caution(body) = box-base("Caution", rgb("#a07800"), body)
/// A worked example.
#let example(body) = box-base("Worked example", rgb("#3a8a4f"), body)

/// End-of-chapter exercises.
#let exercises(body) = {
  v(0.8em)
  block(
    width: 100%,
    inset: 10pt,
    stroke: 0.5pt + luma(160),
    radius: 3pt,
  )[
    #text(weight: "bold")[Exercises]
    #set enum(numbering: "1.")
    #body
  ]
}

/// A figure from figs/, with a caption.
#let fig(name, caption, width: 92%) = figure(
  image("figs/" + name + ".svg", width: width),
  caption: caption,
)

/// Compact table style.
#let tbl(columns, ..cells) = table(
  columns: columns,
  stroke: (x, y) => if y == 0 { (bottom: 0.7pt) } else { (bottom: 0.2pt + luma(200)) },
  inset: (x: 6pt, y: 5pt),
  align: left,
  ..cells,
)

/// A full-page part divider.
#let part(title) = page(header: none, numbering: none)[
  #v(7cm)
  #align(center, text(24pt, weight: "bold", fill: rgb("#b5452b"), title))
]
