#import "../lib.typ": *

= Janus: origins and motivations

The Janus Cosmological Model (JCM) is a cosmology with two kinds of matter: ordinary matter with positive mass, and a hidden population with negative mass. The two interact only through gravity, in such a way that like masses attract and unlike masses repel. Its central claim is that the negative population accounts for everything that ΛCDM attributes to dark matter and dark energy. The model is named after Janus, the two-faced Roman god who looks both forward and backward, a reference to the two "sides" of the universe with opposite arrows of time.

The model has been developed since the 1970s mainly by the French physicist Jean-Pierre Petit, with Gilles d'Agostini, Nathalie Debergh, Florent Margnat, Hicham Zejli and others. This chapter traces the ideas it draws on. Chapter 10 gives its equations, chapter 11 its cosmology and predictions, and chapter 12 the criticism.

== Jean-Pierre Petit

Jean-Pierre Petit (born 1937) is a French engineer and physicist. He spent his career at the CNRS, mainly at the Marseille Observatory, where he worked first on magnetohydrodynamics (MHD), the physics of electrically conducting fluids, before turning to cosmology. He is also widely known in France for his popular-science comic books, the _Adventures of Archibald Higgins_ (_Les Aventures d'Anselme Lanturlu_), which explain relativity, topology and cosmology.

Petit has also published on subjects outside mainstream science, notably on unidentified flying objects. His Janus work is often discussed with this in the background, and he has described his relationship with the French scientific establishment as adversarial. In this tutorial the Janus model is assessed on its equations and data alone: a theory stands or falls on its content, not on its author's other interests.

#aside[Much of the Janus material is published in a small number of journals (_Astrophysics and Space Science_, _Progress in Physics_, _Journal of Modern Physics_ and, in 2024, the _European Physical Journal C_), on Petit's website and in a long series of French-language videos. The peer-reviewed papers are the basis for this tutorial. Where the model has changed between versions, the latest published version (Petit, Margnat and Zejli, _EPJ C_ 2024) is taken as the reference.]

== The missing antimatter

The first motivation for Janus is a real open problem (chapter 3). The laws of physics treat matter and antimatter almost symmetrically, so the hot early universe should have made equal amounts of both. Yet the observable universe contains essentially no primordial antimatter: no antimatter galaxies, no gamma-ray glow from matter–antimatter boundaries.

In 1967 Andrei Sakharov, the Soviet physicist later famous as a dissident and Nobel Peace laureate, gave the three conditions (baryon number violation, C and CP violation, departure from thermal equilibrium) under which the early universe could produce a small excess of matter over antimatter, about one extra baryon per billion pairs, which survived after the rest annihilated. This is the standard approach to _baryogenesis_. It is incomplete: the CP violation in the Standard Model is too small, so new physics is needed.

In the same paper, and in later work (1980, 1982), Sakharov considered a cosmology in which the universe has a "twin" on the other side of the Big Bang, in which time runs the other way and the excess is of antimatter. The combined system is CPT-symmetric.

#caution[Petit takes Sakharov's twin universe as his starting point, but Sakharov's twin was *not* made of negative mass, and was *not* described by a second metric. In Sakharov's picture the two sheets are the $t > 0$ and $t < 0$ halves of a single spacetime, with ordinary positive energy in both. Jean-Pierre Luminet's 2026 review stresses this distinction: Sakharov's ideas, bimetric gravity and negative mass are three separate strands, and none implies the others.]

== Souriau: time reversal flips energy

The second source is mathematical. In the 1960s and 1970s the French mathematician Jean-Marie Souriau developed _symplectic mechanics_, a geometric formulation of classical and relativistic mechanics. One of its results concerns symmetries.

The symmetries of special relativity form the _Poincaré group_: translations, rotations and boosts. Its full version also contains two discrete operations: parity P (reflecting space) and time reversal T. Souriau studied how the group acts on the _momentum_ of a particle, the quantity conserved by Noether's theorem for each symmetry. He showed (_Structure des systèmes dynamiques_, 1970) that in this classical framework, time reversal acts on the conserved energy by changing its sign: a particle whose motion is time-reversed by an element of the group is a particle of negative energy, and so of negative mass.

In quantum mechanics this is avoided by making T _anti-unitary_ (it also complex-conjugates the wave function), so that energies stay positive. Physicists then interpret negative-energy solutions as antiparticles. Souriau's classical result is the second pillar of Janus: Petit takes it to mean that a T-reversed copy of our matter would have negative mass.

#keyidea[Janus combines Sakharov (a twin universe with reversed time) with Souriau (reversed time means reversed energy) to conclude that the twin contains *negative-mass* matter. Combined with CPT symmetry, the hidden sector would be "negative-mass antimatter": copies of our antimatter with negative mass, which the authors take to be the missing primordial antimatter.]

== Negative mass in Newton and Einstein

What would negative mass do? Newtonian physics has three masses (chapter 2):

- inertial mass $m_i$, in $F = m_i a$;
- passive gravitational mass $m_p$, which feels a gravitational field;
- active gravitational mass $m_a$, which creates one.

The equivalence principle sets $m_i = m_p$; Newton's third law needs $m_p = m_a$. If all three are negative together, the force between two masses is $F = -G m_1 m_2 \/ r^2$ (attractive when $m_1 m_2 > 0$), and accelerations follow from $a = F\/m_i$:

- two positive masses attract each other;
- two negative masses _repel_ each other (the force is attractive, but negative inertia turns it into a push);
- for a positive and a negative mass, the positive one is pushed away and the negative one is pulled toward it. Both accelerate in the same direction: the negative one chases the positive one.

The last case is the _runaway_ discovered by Hermann Bondi in 1957 within general relativity (@fig-bondi, left). The pair accelerates indefinitely without violating conservation of momentum or energy, because the negative mass carries negative momentum and energy. Most physicists consider this unphysical, and it is a main reason negative mass has been regarded as impossible in general relativity.

#figure(
  image("../figs/janus_bondi.svg", width: 92%),
  caption: [Left: in general relativity with a single metric, a positive and a negative mass accelerate in the same direction (Bondi's runaway). Right: the interaction law postulated in the Janus model, where they push each other apart, symmetrically.],
) <fig-bondi>

The Janus model is built to replace this behaviour with a different set of laws (@fig-forces):

#figure(
  image("../figs/janus_forces.svg", width: 85%),
  caption: [The Janus interaction laws. Like masses attract; unlike masses repel. Compare with Newtonian negative mass, where negative masses repel each other and mixed pairs run away.],
) <fig-forces>

- positive attracts positive (ordinary gravity);
- negative attracts negative;
- positive and negative repel each other, with equal and opposite forces (action equals reaction).

These laws cannot come from a single metric. In general relativity everything falls along the same geodesics regardless of mass, so a negative and a positive test mass at the same place would fall the same way. To make them fall differently, Janus gives each population *its own metric*, and so its own geodesics. This is the step that turns Janus into a _bimetric_ theory.

== Bimetric gravity

Theories with two metrics are an established area of research (chapter 2). The modern framework is Hassan–Rosen bimetric gravity (2012), built on the de Rham–Gabadadze–Tolley theory of massive gravity, in which a carefully chosen interaction potential avoids the _Boulware–Deser ghost_, an extra degree of freedom with negative kinetic energy that ruins most bimetric theories. Sabine Hossenfelder in 2008 constructed a bimetric theory with an exchange symmetry between two sectors, containing negative-mass-like behaviour, from an explicit action. In 2009 Manuel Hohmann and Mattias Wohlfarth proved a no-go theorem: under general assumptions, a bimetric theory cannot give exactly the Janus-like pattern of equal and opposite Newtonian forces between positive and negative test masses. (Hossenfelder argued that her construction escapes it by relaxing one of the assumptions.)

The Janus equations are not of the Hassan–Rosen type. They couple the two metrics only through their matter sources, with no potential term built from both metrics. Chapter 10 shows them; chapter 12 discusses whether they are consistent.

== Milestones of the Janus model

- *1977.* Petit publishes short notes in the _Comptes Rendus_ of the French Academy of Sciences on twin universes with negative-mass interactions.
- *1988.* A paper in _Modern Physics Letters A_ proposes a cosmology with a variable speed of light in the early universe.
- *1994–1995.* Papers in _Il Nuovo Cimento_ and _Astrophysics and Space Science_ ("Twin universes cosmology") present the two-sheet picture, 2D simulations of mixed positive and negative masses, and a topological model: the universe as a two-fold cover of a projective space.
- *2014–2015.* With d'Agostini, Petit publishes a bimetric system of field equations and an exact cosmological solution (_Astrophysics and Space Science_).
- *2018.* d'Agostini and Petit fit 740 type Ia supernovae with the Janus expansion law (chapter 11).
- *2019.* Thibault Damour (IHES) argues that the field equations are mathematically inconsistent. Petit, d'Agostini and Debergh publish a revised version in _Progress in Physics_.
- *2024.* Petit, Margnat and Zejli publish a full account in the _European Physical Journal C_, with an action principle, the Souriau group theory, and a prediction for the Dipole Repeller.
- *2025–2026.* Papers in the _Journal of Modern Physics_ propose that black holes be replaced by "plugstars". Luminet publishes a critical review of twin-universe and bimetric ideas, including Janus.

#exercises[
+ Using $F = -G m_1 m_2 \/ r^2$ (with the sign convention that negative $F$ means attraction) and $a = F\/m$, work out the accelerations of a pair $(+m, -m)$ separated by distance $r$. Show that the separation stays constant while both accelerate.
+ Check that momentum $m_1 v_1 + m_2 v_2$ and kinetic energy $1\/2 m_1 v_1^2 + 1\/2 m_2 v_2^2$ are both conserved in the runaway, at zero.
+ What happens to a pair $(-m, -m)$ in Newtonian physics with negative mass? Compare with the Janus law.
+ Why can a single-metric theory not give different accelerations to positive and negative test masses at the same point? (Hint: the geodesic equation does not contain the mass.)
+ Explain the difference between Sakharov's twin universe and the Janus negative-mass sector, in two or three sentences.
]
