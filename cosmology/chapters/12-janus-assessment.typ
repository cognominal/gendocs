#import "../lib.typ": *

= Janus: assessment

We can now return to the question that motivated this tutorial: does the Janus model make falsifiable hypotheses? And beyond that: is it a consistent theory, and how does it fare against the data? This chapter separates three kinds of evaluation, as chapter 1 recommended: internal consistency, empirical success, and testability.

== Internal consistency

A field theory must first be mathematically coherent. For a theory with two metrics, the standard checklist, recalled by Jean-Pierre Luminet in his 2026 review of twin-universe and bimetric ideas, contains the following.

=== An explicit action

A modern field theory is defined by its action. From it follow the field equations, the conservation laws (by Noether's theorem), the number of propagating degrees of freedom, and the energy. The 2024 Janus paper writes an action (@janusaction), but the interaction terms $hat(S)$ and $hat(overline(S))$ are not specified. The interaction tensors are then chosen to give the desired results in each situation. As a result, the action does not yet determine the theory: the equations are effectively postulated.

=== The Bianchi identities

As explained in chapter 10, each Einstein tensor is divergence-free with respect to its own metric. This forces the sources on each side to be conserved with respect to that metric, including the source contributed by the *other* population, which moves along the *other* metric's geodesics.

In 2019 Thibault Damour, of the Institut des Hautes Études Scientifiques, argued that for the Janus equations then in use, these conditions cannot be satisfied for generic configurations of matter, so the system is inconsistent except in very special cases. In response, Petit, d'Agostini and Debergh published a revised formulation the same year (_Progress in Physics_), and the 2024 paper shows that the conditions are satisfied in homogeneous cosmology and, approximately, for stationary weak fields.

Luminet's assessment is that the Bianchi identities have been checked only in particular sectors, through specific choices, and that there is no general proof that the coupled system is covariantly consistent. He also points out that the Newtonian limit relies on approximating the ratio of the metric determinants by 1, an assumption that is not checked even in the stationary case, where the determinants can depend on the radius.

#keyidea[The difficulty is structural, not a matter of detail. In any theory where two metrics share sources, the Bianchi identities turn into extra equations. Successful bimetric theories (Hassan–Rosen) get the necessary conservation from a single action invariant under diffeomorphisms of both metrics together, built from a specific interaction potential. Janus has not yet given such an action.]

=== Ghosts and stability

Generic bimetric theories contain a ghost (Boulware and Deser, 1972), and their perturbations around cosmological solutions can be unstable (for example, the Higuchi bound for massive spin-2 fields in de Sitter space). Janus makes no claim to have checked either. Moreover, a theory containing negative energies raises the question of vacuum stability: if positive- and negative-energy particles can be created together from nothing while conserving total energy, the vacuum may decay. In Janus the two sectors interact only gravitationally, which may slow such processes down, but this has to be demonstrated within a quantum treatment that does not yet exist.

=== The no-go theorem

Hohmann and Wohlfarth (2009) proved that, under a set of general assumptions, a bimetric theory cannot give positive and negative test masses exactly opposite Newtonian accelerations. Janus gets around it, according to its authors, through its specific choice of interaction tensors. Luminet asks that the model specify which of the theorem's assumptions it gives up and show how it avoids the corresponding problems.

== Empirical success

The Janus model has one quantitative success: the 2018 fit of 740 supernovae with $q_0 = -0.087$, as good as ΛCDM's, with one free parameter (chapter 11). That success has not been shown to survive newer data. The simple Pantheon+ fit of @app-snfit, with the full covariance matrix, prefers flat ΛCDM by $Delta chi^2 approx 48$, with the same number of free parameters. This is not a definitive test (the appendix lists what it leaves out), but it is the kind of result the Janus authors would need to answer. Its other empirical claims (large voids, early galaxies, flat rotation curves, the Dipole Repeller) are qualitative: they describe mechanisms that could produce the observations, without numbers to compare with the measurements.

ΛCDM, in contrast, fits quantitatively the CMB temperature and polarisation spectra, CMB lensing, light-element abundances, BAO at many redshifts, galaxy clustering, weak lensing, cluster counts and supernovae, with six parameters. Its tensions (chapter 8) are real but concern details at the level of a few per cent.

#caution[The supernova fit alone is weak evidence for Janus. Because any model with acceleration and one free parameter can fit supernova data with $z < 1$, the fit shows that Janus is *not ruled out* by that dataset; it does not show that Janus is preferred. Moreover, the consequences computed in chapter 11 (strong negative curvature, a 5–6% offset in the Alcock–Paczynski ratio, a 26% lower $H(z)$ at $z = 2.3$) suggest that the same solution may conflict with BAO data. This should be checked by a proper fit, which is a calculation the Janus authors could do.]

== Black holes and plugstars

Recent Janus papers (2025–2026, _Journal of Modern Physics_) argue that black holes are mathematically inconsistent and should be replaced by objects called _plugstars_, in which matter falling inward passes into the negative sector. Luminet makes three criticisms:

+ The claim rests partly on the assertion that Schwarzschild's original 1916 solution differs from the standard one derived later by Hilbert and excludes horizons. This assertion, made in 1999 in the foreword to an English translation of Schwarzschild's paper, was refuted in several papers that showed the two forms differ only by a change of coordinates.
+ The maximally extended Schwarzschild solution is an idealised eternal vacuum solution; one cannot infer from it what happens to real collapsing matter.
+ Real black holes rotate. Their geometry is the Kerr solution, which explains the images of M87\* and Sgr A\* from the Event Horizon Telescope, jets, and the ringdown of black hole mergers observed in gravitational waves by LIGO, Virgo and KAGRA. A proposal to replace black holes must reproduce this phenomenology, and the Janus papers have not done so.

== Is Janus falsifiable?

Karl Popper's criterion (chapter 1) asks whether a theory forbids some possible observations. The answer for Janus is: partly.

*Falsifiable parts.* Janus makes several statements that observations could contradict:

- The supernova Hubble diagram must follow the Mattig law with $q_0 approx -0.09$. In particular, supernovae at $z = 1.3$–$2$ should be 0.2–0.5 mag fainter than in ΛCDM (chapter 7).
- The geometry of the positive sector is strongly open ($Omega_k approx 1.17$), which affects BAO distances and their ratio.
- Sources behind large voids, and in particular behind the Dipole Repeller, should be dimmed by negative lensing, with a ring pattern.
- The negative sector must be essentially absent from the solar system, so that general relativity holds there.
- Antimatter in our sector has positive mass and falls normally. The ALPHA-g experiment at CERN confirmed this in 2023, but general relativity predicts the same, so this does not discriminate between the theories.

*Unfalsifiable or flexible parts.* Several features weaken falsifiability:

- The interaction tensors are chosen case by case, not derived. When a configuration's predictions are unwelcome, a different choice may be made.
- The early universe is handled by a separate regime of variable constants whose details are adjustable. The CMB and nucleosynthesis, the most constraining datasets, have not been computed, so they cannot yet refute the model.
- The negative sector is invisible, and its distribution is inferred from what it is supposed to explain.
- Several claimed confirmations (voids, early galaxies) are retrodictions or qualitative predictions without stated magnitudes.

#keyidea[*Verdict.* The Janus model makes some genuinely falsifiable claims: its supernova law at high redshift, its geometry, and above all its negative-lensing prediction for voids. It is therefore more than a narrative. But the falsifiable claims are few and mostly concern the late universe. The model's core, its coupled field equations, is not yet a fully specified and demonstrably consistent field theory, and its most constraining tests (CMB, nucleosynthesis, BAO, structure growth) have not been attempted. In Lakatos's terms (chapter 1), it is a research programme whose progress depends on turning qualitative claims into quantitative, risky predictions.]

== The sociology

The Janus model receives little attention from professional cosmologists. Partly this reflects the issues above, partly its publication history: most papers appeared in journals with limited readership in cosmology, and the model has been promoted mainly through videos and a popular following in France. Petit attributes the lack of engagement to institutional hostility; his critics attribute it to the content. The publication in _EPJ C_ (2024), a mainstream journal, and Luminet's detailed review (2026), whose author thanks Petit for criticism and discussion, are signs of more serious engagement on both sides.

#aside[A model's reception is not evidence for or against it. History has examples of neglected correct ideas (continental drift) and many more examples of neglected incorrect ones. The only way to change the community's assessment is the one described in this chapter: complete the theory, compute the standard observables and confront them with data.]

== A falsification checklist

#tbl(
  (auto, auto, auto),
  [*Test*], [*Janus predicts*], [*Status*],
  [Pantheon+ fit], [good fit], [disfavoured\*],
  [BAO ratio], [+5% vs ΛCDM], [not fitted],
  [Curvature], [$Omega_k approx 1.2$], [not tested],
  [Void lensing], [diverging], [not tested],
  [Repeller ring], [dimming], [amplitude needed],
  [CMB peaks], [?], [not computed],
  [Light elements], [?], [not computed],
  [Solar system], [GR], [consistent],
  [Antimatter fall], [down], [consistent],
)

\*Simplified analysis done for this tutorial (@app-snfit), $Delta chi^2 approx 48$ in favour of ΛCDM; not a published result.

The question marks are the most important entries in this table. Until they are filled, Janus cannot claim to compete with ΛCDM on the observations that established it.

#exercises[
+ Restate Popper's criterion in your own words and apply it to the statement "negative mass fills the voids". What would make it falsifiable?
+ Why does the existence of an explicit action matter for checking that a theory has no ghosts?
+ Explain why the ALPHA-g result does not discriminate between Janus and general relativity.
+ Choose one item marked "not tested" in the checklist and describe the data and calculation needed to test it.
+ Write a short paragraph, in the most neutral language you can, summarising the strengths and weaknesses of the Janus model.
]
