#import "../lib.typ": *

= Geometric Unity: assessment

Geometric Unity is harder to assess than Janus, for a simple reason: there is much less of it on paper. Janus has a series of journal papers, explicit equations and one quantitative fit. GU has a lecture, a video, a draft that has not been submitted for review, and a single detailed outside critique. This chapter summarises that critique, discusses what GU would need in order to become testable, and comments on the unusual way the theory entered public discussion.

== The Nguyen–Polya critique

In February 2021 Timothy Nguyen, a mathematician who had worked on gauge theory, and a co-author writing under the pseudonym Theo Polya published "A Response to Geometric Unity". They reconstructed the theory's mathematical content from the 2020 presentation (chapter 14) and raised four groups of objections.

=== 1. The shiab operator needs complexification

To define the shiab operator, GU needs to identify the Lie algebra bundle $"ad" P$ with a bundle of differential forms on the 14-dimensional space. Nguyen and Polya show that this identification is only possible after *complexification*: both $"ad" P ⊗ CC$ and the complexified exterior algebra $Lambda^bullet T^* U ⊗ CC$ have dimension $2^(14)$, which is what makes the identification possible. But complexifying the gauge group changes the theory: a gauge theory with a complex (non-compact) gauge group either is not unitary (probabilities are not conserved in the quantum theory) or has an energy that is not bounded below. Either way it is not a viable physical theory, unless the complexification is undone at some later stage, which the presentation does not do.

=== 2. A gauge anomaly

The group $"U"(128)$ contains a central $"U"(1)$ factor (multiples of the identity). Chiral fermions coupled to it produce a _gauge anomaly_ in 14 dimensions (chapter 3): the quantum theory breaks the gauge symmetry, and is inconsistent. One way out is to use the smaller group $"Spin"(14)$, which is anomaly-free in this respect. But then the dimension count that made the shiab operator possible fails, and the operator cannot be defined. In the critics' words, GU can be anomaly-free or have its shiab operator, but apparently not both.

=== 3. Supersymmetry

Weinstein suggested that GU has a supersymmetric extension of its inhomogeneous gauge group. Nguyen and Polya recall that supersymmetric theories in 12 or more dimensions require fields of spin higher than 2, which in turn require infinite towers of higher-spin fields for consistency. Such towers cannot be accommodated by a $"U"(128)$ structure group.

=== 4. Omissions

The central claims (that GU's equations reduce to Einstein, Yang–Mills and Dirac equations in four dimensions; that certain forms are exact; that certain signs work out) are asserted rather than demonstrated. Weinstein himself listed open problems, including how to recover physics in four dimensions from a theory living on the 14-dimensional observerse. Nguyen and Polya conclude that, even if the technical issues could be resolved, the formulation is largely incomplete.

They also note a point that is easy to overlook: GU, as presented, is a *classical* field theory. It does not propose a quantisation, so it does not, as it stands, address the problem of quantum gravity that motivates much of the field.

#keyidea[The Nguyen–Polya objections are of the strongest kind in mathematical physics: they argue that specific required properties (unitarity, anomaly cancellation, a well-defined operator) are incompatible with each other in the theory as presented. Such objections can be answered only with explicit constructions. Their paper ends with Freeman Dyson's dictum that it is better to be wrong than to be vague, as an encouragement to publish a technical paper.]

== The 2021 draft

Two months after the critique, on 1 April 2021, Weinstein released "Geometric Unity: Author's Working Draft, v 1.0" through a website that requires an email address to download it. The draft describes itself as incomplete. It develops the observerse, the chimeric bundle and the inhomogeneous gauge group at greater length, but it does not give the derivation of the Standard Model particle content, does not compute particle masses or couplings, and does not propose a quantum theory. As far as this tutorial found, Weinstein has not published a point-by-point technical response to Nguyen and Polya. The draft has not been submitted to a journal.

== Is GU falsifiable?

Not yet. A theory is falsifiable when it forbids some observable outcome. GU currently makes no quantitative prediction. Its qualitative claims (two genuine generations plus an impostor, new particles at some unspecified energy, a possible geometric account of dark matter and dark energy) are not stated in a form that any experiment could contradict.

What would make it falsifiable? In decreasing order of difficulty:

- *The particle content.* An explicit derivation of the Standard Model gauge group $"SU"(3) times "SU"(2) times "U"(1)$ and its chiral fermion representations from symmetry breaking on the observerse, and a list of the additional particles, with their charges.
- *Masses and couplings.* Any number: the ratio of two fermion masses, the value of a mixing angle, the number of neutrino species, the strength of a new force.
- *Gravity.* A demonstration that the 4D theory contains Einstein's equations with the right number of degrees of freedom, and predictions for deviations (for example in gravitational waves or the cosmological constant).
- *Cosmology.* An expansion history, if GU claims to replace dark energy and dark matter.

#tbl(
  (auto, auto, auto),
  [*Requirement*], [*Janus*], [*GU*],
  [Explicit equations], [yes (partial)], [partial],
  [Peer-reviewed paper], [several], [none],
  [Consistency check], [disputed], [disputed],
  [Quantitative fit], [SNe (2014 data)], [none],
  [Risky prediction], [void lensing], [none yet],
  [Independent review], [Luminet], [Nguyen–Polya],
)

== Public science and the sociology of GU

GU is unusual in that it became widely known before it was written down, through Weinstein's media presence. Supporters have presented it as an example of an outsider idea ignored by a closed academic establishment, a theme Weinstein develops in his discussion of what he calls the "Distributed Idea Suppression Complex". Critics counter that the physics community cannot evaluate a theory that has not been presented in technical form, and that the burden of providing that form lies with the author.

#aside[Both sides of this debate make a fair point. The institutions of science are not perfect, and sometimes neglect good ideas from outside. But the standard by which science evaluates ideas is not institutional: it is the ability of anyone to check the mathematics and compare the predictions with data. The Nguyen–Polya paper shows that this checking is possible from outside the academy too: one of its authors worked at the time in industry, outside academic physics.]

The episode also shows how much physics depends on written detail. A lecture can convey a vision; only a paper can be checked line by line. The comparison with Garrett Lisi's E8 theory (chapter 13) is instructive. Lisi published a detailed paper on arXiv, which made it possible for others to show precisely why it could not work. Whatever one thinks of the result, that is how the process is meant to function.

#exercises[
+ Why does complexifying a gauge group threaten unitarity? (Hint: consider the kinetic term $"tr"(F and star F)$ when the Lie algebra contains elements with $"tr"(X^2) < 0$.)
+ What is a gauge anomaly, and why does it make a quantum theory inconsistent? Recall how the Standard Model's anomalies cancel (chapter 3).
+ The critique says that $"ad" P ⊗ CC$ and $Lambda^bullet T^* U ⊗ CC$ have the same dimension, $2^(14)$. Verify this for $P$ a $"U"(128)$ bundle and $U$ 14-dimensional.
+ Formulate one prediction that, if GU were completed, would allow it to be tested at the Large Hadron Collider or in cosmology.
+ Compare the state of evidence for Janus and for GU in a short paragraph. Which is closer to being testable, and why?
]
