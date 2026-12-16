#import "../lib.typ": *

= The Standard Model of particle physics

Geometric Unity is, above all, an attempt to explain why the particle-physics Standard Model has the structure it has: why these forces, why these particles, why three copies of the matter particles. To judge that attempt we need to know what the structure is. This chapter also introduces antimatter, which plays a role in Janus.

== Fields, not particles

The modern picture of matter is _quantum field theory_. Space is filled with fields, one for each kind of particle: an electron field, a photon field, an up-quark field and so on. A particle is a small, localised ripple in its field, a quantum of excitation. Every electron in the universe is identical because every electron is a ripple in the same field.

Fields are described by their behaviour under rotations, measured by _spin_:

- *Spin 0* fields (scalars) have one component at each point. The Higgs field is the only fundamental example known.
- *Spin ½* fields (spinors) describe matter: quarks and leptons. They obey Pauli's exclusion principle; two identical ones cannot share a state, which is why atoms have shell structure and matter takes up space. Particles of half-integer spin are called _fermions_.
- *Spin 1* fields (vectors) describe the carriers of forces: the photon, the W and Z bosons and the gluons. Particles of integer spin are called _bosons_.
- *Spin 2* would describe the graviton, the hypothetical quantum of gravity, which is not part of the Standard Model.

=== Spinors

Spinors deserve a closer look, because Geometric Unity is largely about them. A spinor is a quantity that changes sign when rotated by a full turn, 360°, and returns to itself only after two full turns. This sounds paradoxical but is a real property of electrons, confirmed by neutron interferometry in 1975.

Mathematically, the rotations of 3-dimensional space form a group called $"SO"(3)$. Spinors are not representations of $"SO"(3)$ itself, but of its "double cover" $"Spin"(3)$, a group in which each rotation appears twice. The same holds in spacetime: the Lorentz group $"SO"(1,3)$ has a double cover $"Spin"(1,3)$, and the fields of electrons and quarks transform under it.

Two facts about spinors matter for Geometric Unity:

+ *Spinors need a metric.* To define spinors on a curved space you need a way to measure lengths and angles, that is, a metric. Without a metric, there are no spinors. This is the starting point of Weinstein's construction (chapter 14).
+ *Spinor dimension grows exponentially.* In $n$ dimensions a spinor has $2^(floor(n\/2))$ complex components. In 4 dimensions that is 4 (a Dirac spinor), in 10 dimensions 32, in 14 dimensions 128.

== Gauge symmetry

The deepest idea in the Standard Model is _gauge symmetry_. It explains why forces exist at all.

=== Electromagnetism from a phase

The electron field $psi(x)$ is a complex number at each point (strictly, a spinor of complex numbers). Quantum mechanics says that multiplying $psi$ by a phase, $psi -> e^(i alpha) psi$, changes nothing measurable, because only $|psi|^2$ is observed. If we do this with the same $alpha$ everywhere, the physics is unchanged. That is a _global_ symmetry.

Now demand more: that the physics be unchanged even if $alpha$ varies from point to point, $alpha = alpha(x)$. The equations for a free electron contain derivatives $partial_mu psi$, and a point-dependent phase spoils them, because $partial_mu (e^(i alpha) psi) = e^(i alpha)(partial_mu psi + i (partial_mu alpha) psi)$. The extra term can be cancelled only by introducing a new field $A_mu$ that shifts as $A_mu -> A_mu - (1\/e) partial_mu alpha$ and replacing every derivative by the _covariant derivative_

$ D_mu psi = (partial_mu + i e A_mu) psi . $ <covderiv>

The new field $A_mu$ is the electromagnetic potential; its quanta are photons. The requirement of _local_ phase symmetry has _forced_ the existence of electromagnetism. The constant $e$ measures the strength of the interaction. The phase transformations form the group $"U"(1)$, the group of complex numbers of modulus one.

#keyidea[A gauge field is a "connection": a rule for comparing the phase of a field at one point with its phase at a neighbouring point. This is the same mathematical idea as the Christoffel symbols in general relativity, which compare vectors at neighbouring points. Gauge theory and general relativity are both theories of connections and their curvatures. This analogy is the seed of every attempt to unify gravity with the other forces, including Geometric Unity.]

The _field strength_, the curvature of the connection, is $F_(mu nu) = partial_mu A_nu - partial_nu A_mu$. Its components are the electric and magnetic fields. The action for electromagnetism is built from $F_(mu nu) F^(mu nu)$, the gauge-theory analogue of the curvature $R$ in the Einstein–Hilbert action.

=== Yang–Mills theory

In 1954 Chen Ning Yang and Robert Mills generalised the idea to fields with several components that can be rotated into each other by a matrix group $G$, such as $"SU"(2)$ (2×2 unitary matrices of determinant 1) or $"SU"(3)$. The gauge field is then a matrix $A_mu$, one component for each generator of the group, and the field strength picks up an extra term:

$ F_(mu nu) = partial_mu A_nu - partial_nu A_mu + [A_mu, A_nu] . $ <yangmills>

The commutator term means that gauge fields of a non-commutative group interact with each other. Gluons, for example, carry the very "colour" charge they transmit, unlike photons, which are electrically neutral.

== The three forces

The Standard Model is a Yang–Mills theory with gauge group

$ G_"SM" = "SU"(3)_C times "SU"(2)_L times "U"(1)_Y . $ <smgroup>

#tbl(
  (auto, auto, auto, 1fr),
  [*Factor*], [*Force*], [*Carriers*], [*Notes*],
  [$"SU"(3)_C$], [strong], [8 gluons], [acts on quarks' "colour"; confines quarks],
  [$"SU"(2)_L$], [weak], [$W^+, W^-, Z$], [acts only on left-handed particles],
  [$"U"(1)_Y$], [hypercharge], [(mixes with $Z$)], [photon is a mixture of this and $"SU"(2)$],
)

The strong force binds quarks into protons and neutrons, and its strength grows with distance so that quarks are never seen alone (_confinement_). The weak force causes radioactive beta decay and lets the Sun burn hydrogen. The electromagnetic force is not one of the three factors directly: it emerges as a particular combination of $"SU"(2)_L$ and $"U"(1)_Y$ after the Higgs mechanism.

== Matter: three generations

The matter particles are spin-½ fermions, in two families: _quarks_, which feel the strong force, and _leptons_, which do not. They come in three _generations_, identical except for mass:

#tbl(
  (auto, auto, auto, auto, auto),
  [*Type*], [*Charge*], [*Gen. 1*], [*Gen. 2*], [*Gen. 3*],
  [up-type quarks], [$+2\/3$], [up (2.2 MeV)], [charm (1.27 GeV)], [top (173 GeV)],
  [down-type quarks], [$-1\/3$], [down (4.7 MeV)], [strange (93 MeV)], [bottom (4.18 GeV)],
  [charged leptons], [$-1$], [electron (0.511 MeV)], [muon (106 MeV)], [tau (1.78 GeV)],
  [neutrinos], [$0$], [$nu_e$], [$nu_mu$], [$nu_tau$],
)

Masses are given in units of energy ($m c^2$); the proton weighs 938 MeV. Ordinary matter is made only of the first generation. The second and third generations are heavier copies that decay quickly and were found in cosmic rays and accelerators. Why nature repeats itself three times is not explained by the Standard Model. Experiments at the LEP collider in 1989 showed, by measuring the decay width of the $Z$ boson, that there are exactly three light neutrinos, and so (assuming the pattern holds) exactly three generations.

#keyidea[The "family problem", why there are three generations, is one of the main questions Geometric Unity claims to answer. Weinstein's proposal is that there are really two true generations plus a third that only looks like one at low energy (an "imposter generation"). See chapter 14.]

=== Chirality

A key and surprising feature is _chirality_. Spin-½ particles come in left-handed and right-handed versions (roughly, spinning anticlockwise or clockwise around their direction of motion). The weak force acts only on the left-handed ones. Nature is not mirror-symmetric; this was discovered by Chien-Shiung Wu in 1957.

In the language of group theory, each generation is a collection of _representations_ of $G_"SM"$. Each left-handed quark doublet, for example, is a triplet under $"SU"(3)$, a doublet under $"SU"(2)$, and has hypercharge $1\/6$. One generation consists of 15 such left-handed or right-handed components (16 if a right-handed neutrino is included). The number 16 is suggestive: it is the size of a spinor of $"SO"(10)$, which is why $"SO"(10)$ grand unified theories are popular, and why spinors in higher dimensions appeal to unifiers like Weinstein.

== The Higgs mechanism

Gauge symmetry forbids mass terms for the gauge bosons and, because of chirality, for the fermions too. Yet the $W$ and $Z$ are heavy (80 and 91 GeV) and electrons have mass. The solution is the Higgs field, a doublet of complex scalar fields whose potential energy is lowest not at zero but on a circle of non-zero values. The field settles there, filling the universe with a constant value $v approx 246$ GeV. This "spontaneously breaks" $"SU"(2)_L times "U"(1)_Y$ down to the $"U"(1)$ of electromagnetism.

Particles that interact with this background acquire mass: the $W$ and $Z$ through their gauge interactions, and fermions through _Yukawa couplings_, one number for each fermion type, whose values are not explained by the theory. Most of the Standard Model's 19 free parameters are these Yukawa couplings and the mixing angles between generations. The ripple of the Higgs field itself is the Higgs boson, discovered at CERN in 2012 with a mass of 125 GeV.

== Anomalies

A subtle consistency requirement of gauge theories with chiral fermions will be important for Geometric Unity.

Some symmetries of a classical theory are broken by quantum effects. This is called an _anomaly_. An anomaly in a _global_ symmetry is harmless and can even be useful: one explains the decay of the neutral pion into two photons. But an anomaly in a _gauge_ symmetry is fatal. The gauge symmetry is what removes unphysical states from the theory; without it, probabilities no longer add up to one and the theory makes no sense.

In the Standard Model, each generation's contributions to the gauge anomalies cancel exactly, but only because of the particular charges of the quarks and leptons. For example, the condition that the sum of the electric charges cubed (weighted appropriately) vanishes requires that quarks come in three colours with charges $+2\/3$ and $-1\/3$. This cancellation is one of the most striking hints that the Standard Model's particle content is not arbitrary.

#keyidea[Any proposed unified theory with chiral fermions must be checked for gauge anomalies. One of the criticisms of Geometric Unity is that its proposed 14-dimensional gauge theory, as originally formulated, has an anomaly (chapter 15).]

== Antimatter and the CPT theorem

Every particle has an _antiparticle_ with the same mass and opposite charges: the positron for the electron, the antiproton for the proton. Paul Dirac predicted the positron in 1928 from the structure of his equation for the electron, and Carl Anderson found it in cosmic rays in 1932. When a particle meets its antiparticle they can annihilate into energy.

Three discrete operations play a role:

- *C*, charge conjugation, swaps particles and antiparticles;
- *P*, parity, reflects space like a mirror;
- *T*, time reversal, runs the film backwards.

The weak force violates C and P separately, and (more weakly) the combination CP. But every relativistic quantum field theory respects the combination *CPT*: this is the CPT theorem (Lüders, Pauli, around 1954). A consequence is that particles and antiparticles have exactly equal masses and lifetimes.

#aside[In standard physics antimatter has *positive* mass and falls downward like matter. The ALPHA-g experiment at CERN confirmed this directly for antihydrogen in 2023, measuring a downward acceleration consistent with $g$. Janus also predicts that laboratory antimatter falls down, so this test does not distinguish Janus from the standard picture. In Janus the negative masses are associated with a different, "PT-symmetric" version of matter, not with ordinary laboratory antimatter (chapter 9).]

=== Where did the antimatter go?

The universe contains matter and almost no antimatter. For every billion antiquarks in the early universe there were a billion and one quarks; the billion pairs annihilated, leaving the matter we see and about a billion photons per baryon in the CMB. The Standard Model contains CP violation, but not enough to explain this asymmetry. This _baryogenesis_ problem is unsolved. Andrei Sakharov listed the conditions any solution must meet in 1967, in the same period as the twin-universe papers that inspired Janus.

== Successes and open problems

The Standard Model is the most precisely tested theory in science. Its successes include the prediction of the $W$, $Z$, gluon, top quark and Higgs boson before discovery; the electron's magnetic moment to parts per trillion; and the running of force strengths with energy, measured over many orders of magnitude.

Its open problems are well known and widely acknowledged:

#tbl(
  (auto, 1fr),
  [*Problem*], [*What is missing*],
  [gravity], [no quantum theory of gravity is included],
  [dark matter], [no Standard Model particle has the right properties],
  [dark energy], [the predicted vacuum energy is wrong by up to $10^(120)$],
  [neutrino masses], [neutrinos oscillate, so have mass; not in the minimal model],
  [baryogenesis], [not enough CP violation to explain the matter excess],
  [generations], [no explanation of why there are three],
  [hierarchy], [why the Higgs is so much lighter than the Planck mass],
  [strong CP], [why the strong force does not violate CP],
  [free parameters], [about 19 numbers fitted, not derived],
)

Proposed extensions include supersymmetry (no evidence so far at the LHC), grand unified theories (which predict proton decay, not yet seen; the lifetime is longer than $10^(34)$ years), string theory (no testable prediction yet at accessible energies) and many others. Geometric Unity belongs to this family of proposals that aim to explain the structure rather than just describe it.

#exercises[
+ Verify that the covariant derivative @covderiv transforms nicely, i.e. that $D_mu psi -> e^(i alpha(x)) D_mu psi$ when $psi -> e^(i alpha(x)) psi$ and $A_mu -> A_mu - (1\/e) partial_mu alpha$.
+ How many gauge bosons does a gauge theory with group $"SU"(N)$ have? Check $N = 2$ and $N = 3$ against the table of forces.
+ Using the formula $2^(floor(n\/2))$, how many components do spinors have in 4, 10, 11, 14 and 26 dimensions?
+ In one generation, count the left-handed and right-handed fermion components (remember quarks have 3 colours). Show that the total is 15 without a right-handed neutrino.
+ The proton has a mass of 938 MeV, but its quarks have masses of only a few MeV. Where does the rest come from?
]
