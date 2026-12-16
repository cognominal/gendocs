// The Standard Model and its Challengers — main document.
// Build with build.py; chapters live in chapters/*.typ.

#import "lib.typ": *

#set document(
  title: "The Standard Models and Their Challengers",
  author: "Written with Claude for cognominal",
)
#set page(
  paper: "a4",
  margin: (x: 2.4cm, top: 2.5cm, bottom: 2.5cm),
  numbering: "1",
  header: context {
    let p = here().page()
    let starts = query(heading.where(level: 1)).filter(h => h.location().page() == p)
    let hs = query(selector(heading.where(level: 1)).before(here()))
    if p > 2 and starts.len() == 0 and hs.len() > 0 {
      set text(8.5pt, fill: luma(110))
      emph(hs.last().body)
      h(1fr)
      [Standard models and challengers]
      v(-0.5em)
      line(length: 100%, stroke: 0.3pt + luma(170))
    }
  },
)
#set text(font: "New Computer Modern", size: 10.8pt, lang: "en")
#set par(justify: true, leading: 0.62em, spacing: 1.0em)
#set heading(numbering: "1.1", supplement: [Chapter])
#set math.equation(numbering: "(1)")
#show math.equation: set text(font: "New Computer Modern Math")
#show link: set text(fill: rgb("#1f4e79"))
#show raw: set text(font: "DejaVu Sans Mono", size: 9pt)

#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  v(2.2cm)
  if it.numbering != none {
    text(13pt, fill: rgb("#b5452b"), weight: "bold")[#it.supplement #counter(heading).display(it.numbering)]
    v(0.2em)
  }
  text(22pt, weight: "bold", it.body)
  v(1.2em)
}
#show heading.where(level: 2): it => {
  v(0.6em)
  text(13.5pt, weight: "bold", it)
  v(0.2em)
}
#show heading.where(level: 3): it => {
  v(0.3em)
  text(11.5pt, weight: "bold", style: "italic", it)
}
#show figure.caption: set text(9.2pt)
#show figure: set block(spacing: 1.4em)

// ------------------------------------------------------------- title page
#page(numbering: none, header: none)[
  #v(3.5cm)
  #align(center)[
    #text(28pt, weight: "bold")[The Standard Models\ and Their Challengers]
    #v(0.8cm)
    #text(14pt, style: "italic")[A tutorial on ΛCDM and the Standard Model of particle physics,\ the Janus cosmological model of Jean-Pierre Petit,\ and the Geometric Unity of Eric Weinstein]
    #v(2cm)
    #image("figs/cmb_tt.svg", width: 70%)
    #v(2cm)
    #text(11pt)[Written with Claude (Opus 5.5) for cognominal]\
    #text(11pt)[December 2026]
  ]
]

#include "chapters/00-preface.typ"

#show outline.entry.where(level: 1): it => { v(0.5em); strong(it) }
#outline(title: [Contents], depth: 2, indent: auto)

#part[Part I\ Foundations]
#include "chapters/01-orientation.typ"
#include "chapters/02-gravity.typ"
#include "chapters/03-particles.typ"
#part[Part II\ The standard cosmological model, ΛCDM]
#include "chapters/04-expansion.typ"
#include "chapters/05-thermal.typ"
#include "chapters/06-darkmatter.typ"
#include "chapters/07-darkenergy.typ"
#include "chapters/08-tensions.typ"
#part[Part III\ The Janus cosmological model]
#include "chapters/09-janus-origins.typ"
#include "chapters/10-janus-equations.typ"
#include "chapters/11-janus-cosmology.typ"
#include "chapters/12-janus-assessment.typ"
#part[Part IV\ Geometric Unity]
#include "chapters/13-gu-background.typ"
#include "chapters/14-gu-structure.typ"
#include "chapters/15-gu-assessment.typ"
#part[Part V\ Comparison]
#include "chapters/16-comparison.typ"
#part[Appendices]
#include "chapters/17-appendices.typ"
#include "chapters/18-bibliography.typ"
