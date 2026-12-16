#import "../lib.typ": *

= Geometric Unity: the construction

This chapter describes the main ingredients of Geometric Unity: the observerse, the chimeric bundle, the 128-component spinors, the inhomogeneous gauge group, the "shiab" operator and the proposed field equations. It follows the reconstruction by Nguyen and Polya (2021), which works in a Euclidean (Riemannian) setting for simplicity, supplemented by the claims Weinstein made in his lectures. The goal is to understand the ideas well enough to follow the criticism in chapter 15, not to present a finished theory, which does not exist in published form.

== The observerse

Start with a smooth 4-manifold $X$ with no metric. Weinstein's first move is to refuse to choose a metric on $X$. Instead, consider *all* possible metrics at once. At each point $x in X$, the set of possible metrics is the set of symmetric, non-degenerate $4 times 4$ matrices, a 10-dimensional space. Collecting these spaces over all points of $X$ gives a 14-dimensional manifold

$ U = "Met"(X), quad pi: U -> X , $ <observerse>

a bundle over $X$ whose fibre over $x$ is the space of metrics at $x$. Weinstein calls this the _observerse_. (Nguyen and Polya write $U$; Weinstein's later draft writes $Y$; @fig-obs uses $Y^14$.)

#figure(
  image("../figs/observerse.svg", width: 88%),
  caption: [The observerse. Over each point of the 4-dimensional manifold $X$ sits a 10-dimensional fibre of all possible metrics at that point. A metric on $X$ is a section: one choice of fibre point over each point of $X$. Schematic only.],
) <fig-obs>

A metric on $X$ is exactly a section of $pi$: a choice of one point in each fibre. Weinstein describes this as the act of observation: physics on $X$ as we see it is what we get by pulling back fields from $U$ along a section, a metric. Before observation, the fields live on the 14-dimensional observerse.

#keyidea[In GU, the 4-dimensional spacetime metric is not a fundamental field. It is a way of embedding $X$ into the larger space $U$, which carries the fundamental fields. The extra 10 dimensions are not small curled-up dimensions as in Kaluza–Klein theory or string theory: they are the directions in which the metric could vary.]

== The chimeric bundle and natural metrics

To define spinors on $U$ one needs a metric on $U$'s tangent spaces. The tangent space of $U$ at a point $u$ has two kinds of directions:

- *Vertical* directions, along the fibre: changes of the metric at a fixed point $x$. Call this 10-dimensional space $T^v_u U$. Since a point of the fibre is a metric, there is a natural way to measure the size of a change of metric, by contracting it with the metric itself (a metric of the "DeWitt" type).
- *Horizontal* directions, moving along $X$. These are not canonically defined: separating them from the vertical ones requires a connection on $U -> X$.

Weinstein's trick is to replace the tangent bundle with the _chimeric bundle_

$ C = T^v U ⊕ pi^* (T^* X) , $ <chimeric>

where $pi^* (T^* X)$ is the cotangent space of $X$ at $pi(u)$, carried up to $U$. Both pieces have *natural* metrics: the vertical part as above, and the horizontal part because the point $u$ *is* a metric on $T_x X$. So $C$ is a 14-dimensional bundle over $U$ with a canonical metric, chosen by no one, and spinors can be defined on it. Nguyen and Polya note that $C$ is isomorphic to $T U$ once a connection is chosen; conversely, a connection on $U -> X$ produces a metric on $U$ (their Lemma 2.1).

#caution[Nguyen and Polya point out that, in the construction they could reconstruct from the 2020 presentation, the spinors used in the rest of the theory are defined on $U$ using a metric that still depends on a choice of connection, so the claim that spinors are obtained without any choice is not, in their reading, fully realised.]

== Spinors and the gauge group

In 14 dimensions, a Dirac spinor has $2^7 = 128$ complex components. The spinor bundle is a 128-dimensional complex vector bundle over $U$, with structure group $"Spin"(14)$. Since $"Spin"(14)$ acts on spinors by unitary transformations, it sits inside the unitary group $"U"(128)$. GU takes $"U"(128)$ as its gauge structure group: the theory contains a connection on a principal $"U"(128)$ bundle $P$ over $U$, and the group of gauge transformations, $cal(H)$, of all $"U"(128)$-valued functions on $U$.

The decomposition of spinors under $"Spin"(4) times "Spin"(10) subset "Spin"(14)$ is the source of GU's particle content. One chirality (64 components) splits as

$ 64 = (2, 16) ⊕ (2', overline(16)) , $ <spin14>

where $2$ and $2'$ are the left- and right-handed Weyl spinors of 4D spacetime and $16$, $overline(16)$ are the two spinors of $"Spin"(10)$. A $16$ of $"Spin"(10)$ is exactly one generation of Standard Model fermions (chapter 3). The full 128-component spinor gives two such structures.

#claim[In his 2013 lecture Weinstein suggested that the Standard Model's three generations arise as two genuine generations plus a third that only mimics a generation at low energies and differs at higher energies; he called it an impostor generation. He also suggested that GU predicts new particles beyond the Standard Model. These claims are stated qualitatively: no published calculation shows how the representations decompose after symmetry breaking, how chirality in four dimensions arises, or what masses the particles have.]

== The inhomogeneous gauge group

The most original element of GU is its symmetry group. Recall that the space $cal(A)$ of connections on $P$ is an _affine space_: the difference of two connections is a 1-form with values in the Lie algebra bundle $"ad" P$. Gauge transformations act on connections by

$ A -> h^(-1) A h + h^(-1) dif h . $

Weinstein enlarges the gauge group $cal(H)$ to include *translations* of connections by Lie-algebra-valued 1-forms. The resulting group is a semidirect product

$ cal(G) = cal(H) ⋊ Omega^1 ("ad" P) , $ <inhomogeneous>

called the _inhomogeneous gauge group_, by analogy with the Poincaré group, which is the "inhomogeneous" version of the Lorentz group (Lorentz transformations plus translations). An element is a pair $(h, pi)$ of a gauge transformation and a 1-form.

Fixing a reference connection $A_0$, there is a _tilted_ embedding of $cal(H)$ into $cal(G)$:

$ tau(h) = (h, h^(-1) dif_(A_0) h) . $

Using the inhomogeneous group, GU defines an _augmented torsion_, $T(h, pi) = pi - h^(-1) dif_(A_0) h$, a 1-form that transforms covariantly under gauge transformations. The name suggests the torsion of a connection in differential geometry, which measures the failure of a connection to be symmetric.

== The shiab operator

The Einstein equations contract the Riemann curvature to form the Einstein tensor. Yang–Mills theory has no such contraction: its curvature is a Lie-algebra-valued 2-form, and its equations involve a derivative. To write an "Einstein-like" equation for a gauge field, GU introduces a family of algebraic operators that Weinstein calls _shiab_ operators ("ship in a bottle"). Given a fixed form $Phi$ with values in $"ad" P$, the shiab operator maps Lie-algebra-valued $k$-forms to $(k + i)$-forms by wedging with $Phi$ and taking a commutator:

$ ⊙ : Omega^k ("ad" P) -> Omega^(k+i) ("ad" P) , quad eta mapsto [Phi and eta] , $

where, in the full construction, $Phi$ is first conjugated by the gauge part of the group element, so that the operator is gauge-equivariant.

In 14 dimensions, using an 11-form $Phi$ maps the 2-form curvature to a 13-form, the same degree as the Yang–Mills current.

== The field equations

With these ingredients, the equations of motion of GU as reconstructed by Nguyen and Polya read

$ ⊙ F_pi + [⊙ T, T] + star T = 0 , $ <guequations>

where $F_pi$ is the curvature of the connection $A_0 + pi$, $T$ is the augmented torsion and $star$ is the Hodge star on $U$. The left-hand side is a $(d - 1)$-form, gauge-equivariant under $cal(G)$.

Weinstein's claim is that, when pulled back to $X$ along a metric and decomposed:

- the shiab term produces an analogue of the Einstein tensor, giving gravity;
- the torsion terms produce the Yang–Mills equations for the internal gauge fields;
- the spinor sector produces Dirac equations for the fermions.

#keyidea[The aim of GU is ambitious and elegant: a single gauge-theoretic equation on a 14-dimensional space whose different components, seen from 4 dimensions, are Einstein's equations, the Yang–Mills equations and the Dirac equation. The question is whether the construction works. Chapter 15 summarises the objections.]

== What GU says about cosmology

Weinstein has suggested in interviews that GU could account for dark matter and dark energy, for example through the extra fields of the observerse or through a reinterpretation of the cosmological constant. No calculation of an expansion history, a CMB spectrum or a rotation curve has been published. In this respect GU is not yet comparable with ΛCDM or even with Janus, which at least fits the supernova data.

#exercises[
+ The fibre of $"Met"(X)$ for Riemannian metrics is the space of positive-definite symmetric $4 times 4$ matrices. Show that it is an open subset of $RR^(10)$, and that it is a homogeneous space $"GL"(4, RR) \/ "O"(4)$. Check the dimensions.
+ Show that the difference of two connections transforms as a tensor (a Lie-algebra-valued 1-form) under gauge transformations.
+ The Poincaré group is the semidirect product of the Lorentz group with translations. Write the composition law $(Lambda_1, a_1)(Lambda_2, a_2)$ and compare it with the structure of @inhomogeneous.
+ Check the degree count: a 2-form wedged with an 11-form in 14 dimensions is a 13-form. Why is a 13-form the right degree for an equation analogous to $dif_A star F = star J$?
+ Using @spin14, count the number of independent complex components in a 64-component Weyl spinor of $"Spin"(14)$ that would be left-handed in 4D. How many $"Spin"(10)$ generations does that represent?
]
