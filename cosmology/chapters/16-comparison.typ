#import "../lib.typ": *

= Comparing the models

We have studied four frameworks: the two standard models (ΛCDM for cosmology, the Standard Model for particles) and two challengers (Janus and Geometric Unity). This chapter puts them side by side. It is not a contest between equals: the standard models are mature theories tested by tens of thousands of measurements, while the challengers are research programmes at an early stage. The comparison is useful because it makes explicit what a challenger must do, and how far each one has come.

== What each model is for

The four frameworks answer different questions.

- *ΛCDM* describes the expansion history and the growth of structure from the first seconds to today. It is agnostic about what dark matter and dark energy are.
- *The Standard Model* describes all known particles and three of the four forces, below about a TeV. It is silent about gravity, dark matter and the origin of its 19 parameters.
- *Janus* replaces dark matter and dark energy with a negative-mass sector, by modifying gravity. It keeps the Standard Model, and adds a reason for the absence of primordial antimatter.
- *Geometric Unity* aims to derive the Standard Model and gravity from one geometric structure. It does not yet make cosmological statements.

So Janus competes with ΛCDM, and GU with the Standard Model (and with other unification programmes such as string theory and loop quantum gravity). Janus and GU do not compete with each other.

== The scorecard

The table summarises the status of each framework against the criteria of chapter 1. The cells are short; the notes below explain them.

#tbl(
  (auto, auto, auto, auto, auto),
  [*Criterion*], [*ΛCDM*], [*SM*], [*Janus*], [*GU*],
  [Equations], [complete], [complete], [partial], [partial],
  [Consistency], [yes], [yes], [disputed], [disputed],
  [Free parameters], [6], [19], [1 (late)], [unknown],
  [Fits data], [very wide], [very wide], [old SNe], [none],
  [Novel predictions], [many], [many], [few], [none],
  [Open problems], [several], [several], [many], [most],
  [Peer review], [extensive], [extensive], [some], [none],
)

*Equations.* ΛCDM is general relativity plus a specified matter content; the Standard Model has an explicit Lagrangian. Janus has field equations whose interaction tensors are chosen case by case; GU's equations are known in outline but their reduction to 4D is not given.

*Consistency.* Both standard models are mathematically consistent in their domains (general relativity is not renormalisable, but that concerns quantum gravity, not cosmology). Janus faces the Bianchi-identity problem; GU faces the shiab–anomaly–unitarity problem.

*Parameters.* The Janus supernova fit has one parameter, $q_0$, but the early-universe regime introduces more, not yet fixed. GU claims to have very few, but none has been derived.

*Novel predictions.* ΛCDM predicted the CMB acoustic peaks before they were measured (and their positions and relative heights), the BAO feature, the polarisation of the CMB and the CMB lensing signal. The Standard Model predicted the W, Z, top quark and Higgs boson. Janus makes some risky predictions (chapter 12); GU makes none yet.

#keyidea[The standard models' strongest feature is not their fit to any one dataset, but their *consilience*: the same few parameters fit many independent observations. ΛCDM's $Omega_b h^2$ from nucleosynthesis agrees with the CMB; its $Omega_m$ from clusters agrees with the CMB and with BAO. A challenger must reproduce this network, not just a single node in it.]

== What each challenger gets right

Fairness requires recognising what the challengers contribute.

*Janus* takes seriously three real problems: the unknown nature of dark matter and dark energy, the absence of primordial antimatter, and the tension between some observations and ΛCDM. It offers a single mechanism for all three, and a mechanism that is in principle testable through the sign of lensing by voids. It produced a good fit to the 2014 supernova data with one parameter, although a simple fit to current data (@app-snfit) does less well. Its authors have worked on it for decades, published in peer-reviewed journals, and responded to criticism by revising the equations.

*GU* takes seriously a real structural problem: that gravity and gauge theory are geometrically different, and that spinors need a metric. Its observerse and inhomogeneous gauge group are original mathematical ideas, and its attention to the numerology of spinors in 14 dimensions connects to genuine features of the Standard Model, such as the 16 of $"Spin"(10)$.

== What each challenger needs

A list, in order of priority, of what each would need to do to be taken as a serious competitor:

*Janus.*
+ An explicit action, with the interaction terms written as functions of both metrics, from which the field equations and the Bianchi identities follow in general.
+ A computation of the CMB power spectrum and the light-element abundances in its early-universe regime.
+ A joint fit of current supernova (Pantheon+, DES), BAO (DESI) and $H(z)$ data.
+ A quantitative prediction for lensing by voids and behind the Dipole Repeller, with an amplitude to compare with ΛCDM.
+ Quantitative models of rotation curves, the Bullet Cluster, and the growth of structure.

*GU.*
+ A complete, self-contained technical paper, submitted to a journal.
+ A resolution of the complexification and anomaly objections.
+ An explicit derivation of the Standard Model gauge group and fermion content from the observerse, including chirality and the number of generations.
+ At least one quantitative prediction: a mass ratio, a coupling, a new particle's properties.
+ A quantisation scheme, if the theory is to address quantum gravity.

== Lessons for the reader

What can the reader take from this comparison, beyond the specific verdicts?

- *Distinguish fits from predictions.* A model that fits a dataset after the fact has shown that it is not ruled out; a model that predicted the dataset has shown much more.
- *Look for the network.* Ask which datasets a model fits *together*, with the same parameters.
- *Check consistency before data.* A theory whose equations are inconsistent cannot be tested, because it predicts anything.
- *Separate the content from the context.* The reputation of an author, the venue of publication and the popularity of an idea are clues, not proofs. Read the equations.
- *Hold the standard model to the same standard.* ΛCDM has its own unexplained ingredients and tensions. Its advantage is quantitative, not philosophical, and could change if the data change.

#exercises[
+ Extend the scorecard with a column for MOND (chapter 6), using what you know or can find.
+ For each of the five Janus "needs" above, estimate how much work it would represent for a small research group (months, years, decades).
+ Explain the difference between consilience and a good $chi^2$. Give an example from chapter 5.
+ Suppose DESI's evidence for evolving dark energy reaches 5σ. How would that affect ΛCDM, Janus and GU respectively?
+ Write a one-page referee report, in neutral language, on either the Janus 2024 paper or the GU draft, based on what you have learned in this tutorial.
]
