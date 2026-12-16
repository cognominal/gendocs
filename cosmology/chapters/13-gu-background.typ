#import "../lib.typ": *

= Geometric Unity: the problem it addresses

Geometric Unity (GU) is a proposal by Eric Weinstein for a unified theory of gravity and the forces and particles of the Standard Model. It is a very different kind of alternative from Janus. Janus is a cosmological model: it accepts the Standard Model of particle physics and modifies gravity at large scales to explain dark matter and dark energy. GU is a proposed *theory of everything*: it aims to derive the structure of the particle Standard Model, including its gauge group and the number of fermion generations, together with general relativity, from a single geometric construction. Its connection with cosmology is indirect: Weinstein has suggested that it could also replace dark matter and dark energy, but GU has produced no cosmological calculations.

This chapter explains the mathematical problem GU starts from. Chapter 14 describes its structure as far as the public sources allow, and chapter 15 its reception.

== Eric Weinstein

Eric Weinstein (born 1965) holds a PhD in mathematical physics from Harvard (1992), with a thesis on extending the self-dual Yang–Mills equations to higher dimensions. After postdoctoral positions he left academia and worked in finance, notably as managing director of Thiel Capital. He is known to a wide public as a podcaster (_The Portal_) and commentator.

Weinstein presented GU at the University of Oxford in May 2013, at the invitation of the mathematician Marcus du Sautoy, who also wrote about it in _The Guardian_. The presentation drew criticism from physicists because no paper was available for scrutiny. He presented it again in a video released as a special episode of _The Portal_ in April 2020, and a draft paper, "Geometric Unity: Author's Working Draft, v 1.0", was released on 1 April 2021. The draft has not been submitted to a peer-reviewed journal.

#caution[The primary sources for GU are lectures, podcast episodes and a self-published draft. The only detailed published critique is by Timothy Nguyen and "Theo Polya" (a pseudonym), "A Response to Geometric Unity" (February 2021), which predates the draft and is based on the 2020 video. This tutorial follows their reconstruction of the theory's ingredients, which is the most explicit available, and notes where the draft or the lectures claim more. Readers should be aware that some details may differ from what Weinstein intends.]

== The mismatch between gravity and the other forces

Chapter 2 described general relativity, chapter 3 the Standard Model. Both are geometric theories of fields, but their geometry is different.

The forces of the Standard Model are _gauge theories_ (chapter 3). Mathematically, a gauge field is a _connection_ on a _principal bundle_ over spacetime, and its field strength is the _curvature_ of that connection:

$ F = dif A + A and A . $ <curv>

The Yang–Mills action is quadratic in the curvature, $integral "tr"(F and star F)$. The symmetry group (U(1), SU(2), SU(3)) acts on an internal space at each point, the "fibre", and has nothing to do with spacetime directions.

Gravity is also about a connection, the Levi-Civita connection with Christoffel symbols $Gamma$, and its curvature, the Riemann tensor. But there are crucial differences:

#tbl(
  (auto, auto, auto),
  [*Feature*], [*Yang–Mills*], [*Gravity (GR)*],
  [Basic field], [connection $A$], [metric $g$],
  [Connection], [independent], [derived from $g$],
  [Symmetry], [internal group], [diffeomorphisms],
  [Action], [quadratic, $F^2$], [linear, $R$],
  [Needs a metric?], [yes, for $star$], [it _is_ the metric],
  [Quantum theory], [renormalisable], [not renormalisable],
)

- In general relativity the connection is not a free field: it is computed from the metric. In Yang–Mills the connection is the fundamental field.
- The Einstein–Hilbert action is *linear* in curvature ($R$, a contraction of the Riemann tensor), while the Yang–Mills action is *quadratic*. The Einstein equations equate a *contraction* of curvature (the Einstein tensor) to matter; the Yang–Mills equations set a *derivative* of curvature equal to a current.
- Writing the Yang–Mills action needs the Hodge star $star$, and so a metric. The gauge theories of the Standard Model depend on gravity's metric to even be written down.

These differences are among the reasons why unifying gravity with the other forces has proved so hard. Most approaches either make gravity look like a gauge theory (Einstein–Cartan, MacDowell–Mansouri, loop quantum gravity) or embed both into a larger framework (Kaluza–Klein, string theory).

#keyidea[GU starts from the observation that the two kinds of geometry do not fit, and that the asymmetry has a sharp form for *fermions*: spinors, the fields that describe electrons and quarks, need a metric to be defined.]

== Spinors need a metric

Chapter 3 introduced spinors: objects that change sign under a rotation by 360°. Mathematically, spinors are defined through the _spin group_ $"Spin"(n)$, a double cover of the rotation group $"SO"(n)$. But "rotation" refers to transformations that preserve lengths: to know which frames are rotated versions of each other, one needs a metric. On a curved manifold, one first chooses a metric, then builds orthonormal frames, then the spinor bundle.

In general relativity, the metric is a dynamical field. In a quantum theory of gravity, it would fluctuate and have no definite value. But if the metric has no definite value, it is not clear what space the electron's spinor field lives in. Weinstein stresses this point: the fermions of the Standard Model depend on the metric for their very definition, while in quantum gravity the metric is not given in advance.

GU's answer is to define spinors on a larger space on which a metric exists *naturally*, without having to choose one. That space is the _observerse_ of chapter 14.

== Fibre bundles in one page

Because the rest of Part IV uses fibre bundles, here is a minimal summary.

- A _fibre bundle_ $E -> X$ is a space $E$ that looks locally like a product $X times F$: over each point $x$ of the base $X$ sits a copy $E_x$ of the fibre $F$. The Möbius strip is a bundle over a circle with an interval as fibre, locally but not globally a product.
- A _section_ is a choice of one point in each fibre: a function $x mapsto s(x) in E_x$. A field on spacetime is a section of some bundle.
- A _vector bundle_ has vector spaces as fibres (for example the tangent bundle $T X$).
- A _principal $G$-bundle_ has a Lie group $G$ acting on the fibres. Gauge fields are connections on principal bundles; matter fields are sections of _associated_ vector bundles.
- A _connection_ tells how to compare fibres at nearby points: it defines parallel transport and a covariant derivative (chapter 3, @covderiv). Its curvature measures the failure of parallel transport around small loops.
- The _gauge group_ is the group of all automorphisms of the bundle, an infinite-dimensional group: one element of $G$ at each point.

A metric on a 4-manifold $X$ is itself a section: at each point $x$, a symmetric, non-degenerate $4 times 4$ matrix. The space of such matrices is the fibre of a bundle over $X$, which we write $"Met"(X)$. This is the key object of GU.

== Grand unification and chirality

GU also aims to explain the particle content of the Standard Model. A preview of the relevant facts (chapter 3):

- One generation of fermions has 15 Weyl spinors (16 with a right-handed neutrino). These fit exactly into one 16-dimensional spinor representation of $"Spin"(10)$, the basis of the $"SO"(10)$ grand unified theory (Georgi; Fritzsch and Minkowski, 1975).
- The Standard Model is *chiral*: left- and right-handed fermions carry different charges. It is notoriously hard to get a chiral theory in four dimensions from a non-chiral one in higher dimensions (a well-known difficulty for Kaluza–Klein theories).
- There are three generations, with identical charges but very different masses. Nothing in the Standard Model explains why there are three.
- A consistent gauge theory must be _anomaly-free_ (chapter 3): certain quantum effects must cancel among the fermions. The Standard Model's anomalies cancel within each generation.

Weinstein's lectures emphasise that a spinor in 14 dimensions has $2^7 = 128$ complex components, and that $14 = 4 + 10$, so that $"Spin"(14)$ contains $"Spin"(4) times "Spin"(10)$: spacetime spinors times one $"SO"(10)$ generation. This numerology is at the heart of GU's claims about the particle content.

#aside[GU is not the first attempt to derive the Standard Model from a single large geometric structure. Garrett Lisi's "An Exceptionally Simple Theory of Everything" (2007) tried to fit all fields into the exceptional Lie group $E_8$, attracting wide media attention. Jacques Distler and Skip Garibaldi showed in 2010 that it cannot produce three chiral generations. The episode is a useful comparison for GU, both in its ambitions and in the importance of precise mathematical statements.]

#exercises[
+ Count the independent components of a symmetric $4 times 4$ matrix. This is the dimension of the fibre of $"Met"(X)$ over a 4-manifold.
+ Show that the curvature of a U(1) connection, $F = dif A$, is gauge invariant, while that of a non-abelian connection, $F = dif A + A and A$, transforms as $F -> g^(-1) F g$.
+ Why does the Yang–Mills action need a metric? Write it in components for flat spacetime.
+ The number of components of a Dirac spinor in $n$ dimensions is $2^(floor(n\/2))$. Compute it for $n = 4, 10, 14$.
+ Check that $16 + 16 + 16 + 16 = 64$ and explain why the decomposition of a 64-component Weyl spinor of $"Spin"(14)$ into $"Spin"(4) times "Spin"(10)$ pieces gives copies of the 16 of $"Spin"(10)$.
]
