#import "../lib.typ": *

= Dark matter

About 85% of the matter in ΛCDM is _cold dark matter_: matter that has mass, clumps under gravity, and does not emit, absorb or scatter light. Nobody has detected a dark matter particle directly. Its existence is inferred entirely from gravity, but from many independent kinds of gravitational evidence, at scales from galaxies to the whole observable universe. This chapter reviews that evidence, because every alternative model must account for the same observations in some other way. Janus attributes them to negative mass.

== A short history

In 1933 Fritz Zwicky measured the speeds of galaxies in the Coma cluster. Applying the virial theorem (for a bound system, kinetic energy is about half the magnitude of the potential energy), he found that the cluster needed several hundred times more mass than its visible stars provided, with the mass-to-light ratios of his day. He called the missing component _dunkle Materie_. Modern values are smaller, but the discrepancy remains a factor of five to ten.

The idea lay mostly dormant until the 1970s, when Vera Rubin and Kent Ford, using optical spectra, and radio astronomers using the 21 cm line of hydrogen, measured how fast stars and gas orbit in spiral galaxies at different distances from the centre.

== Rotation curves

For a star in a circular orbit of radius $r$ around a mass $M(r)$ enclosed within that radius, Newton's law gives

$ v^2 / r = (G M(r)) / r^2 quad => quad v(r) = sqrt((G M(r)) / r) . $ <vcirc>

Most of a spiral galaxy's starlight comes from within a few disk scale lengths. Beyond that, $M(r)$ should stop growing and $v$ should fall as $r^(-1\/2)$, like the planets of the solar system. Instead, rotation curves stay roughly flat out to the largest radii where gas can be seen (@fig-rot). A flat curve requires $M(r) prop r$: the enclosed mass keeps growing linearly well beyond the visible galaxy.

#figure(
  image("../figs/rotation_curve.svg", width: 88%),
  caption: [Schematic rotation curve of a spiral galaxy. The visible disk alone predicts a falling curve; the observed curve is flat. The difference is attributed in ΛCDM to a dark matter halo. The curves are computed from simple model profiles, not fitted to a specific galaxy.],
) <fig-rot>

The ΛCDM explanation is that each galaxy sits in a roughly spherical _halo_ of dark matter, about ten times more massive than the visible galaxy and much more extended. Simulations of cold dark matter produce halos with a characteristic density profile, the Navarro–Frenk–White (NFW) profile, $rho prop 1 \/ (r (1 + r\/r_s)^2)$.

#aside[An alternative reading of rotation curves is MOND (Modified Newtonian Dynamics), proposed by Mordehai Milgrom in 1983. MOND changes Newton's law at very low accelerations, below $a_0 approx 1.2 times 10^(-10)$ m/s². It fits individual galaxy rotation curves remarkably well, often better than dark matter halos, and explains the tight _baryonic Tully–Fisher relation_ ($M_"baryons" prop v^4$). It does much less well on galaxy clusters and in cosmology (CMB, large-scale structure), where it still seems to need some form of unseen matter. MOND is not covered further here, but it is a reminder that "missing mass" and "modified gravity" are two readings of the same data. Janus offers a third: _repulsion by surrounding negative mass_.]

== Galaxy clusters

Clusters of galaxies are the largest bound objects, with masses around $10^(14)$–$10^(15)$ solar masses. Their mass can be measured in three independent ways:

- *Galaxy velocities*, via the virial theorem, as Zwicky did.
- *Hot gas.* Most of the cluster's ordinary matter is not in galaxies but in gas at $10^7$–$10^8$ K, which shines in X-rays. Assuming the gas is in hydrostatic equilibrium, its temperature profile measures the gravitational potential.
- *Gravitational lensing.* The cluster's mass bends light from background galaxies, producing arcs (strong lensing) and a coherent stretching of many faint galaxies (weak lensing). Lensing measures the total mass directly, whatever its nature, without assumptions about equilibrium.

All three methods agree: clusters contain five to six times more mass than their stars and gas combined. The ratio of gas to total mass in clusters, about 0.12–0.15, is close to the cosmic ratio $Omega_b \/ Omega_m approx 0.16$, which is itself a consistency check between clusters and the CMB.

== The Bullet Cluster

The system 1E 0657-56, nicknamed the Bullet Cluster, is two clusters that passed through each other about 150 million years ago. In 2006 Douglas Clowe and colleagues compared two maps:

- The X-ray map (Chandra) of the hot gas, which contains most of the ordinary matter. The gas clouds collided and were slowed, so they lag behind, between the two groups of galaxies.
- The weak-lensing map of the total mass. The mass peaks coincide with the galaxies, which passed through each other almost without collisions, not with the gas.

So most of the mass is not where most of the ordinary matter is. Something collisionless, which passed through like the galaxies did, carries most of the mass. This is hard to explain by modifying gravity alone, because a modified law of gravity would still centre the lensing on the dominant ordinary mass, the gas. It is the most direct visual case for dark matter. Several similar systems have since been found.

#caution[The Bullet Cluster is a challenge for any model, including Janus. In the Janus picture, galaxies sit in cavities in a surrounding negative-mass distribution, and positive-mass lensing should follow the positive mass. The lensing peak offset from the gas, toward the galaxies, has to be produced somehow by the configuration of negative mass around the colliding clusters. No quantitative Janus model of the Bullet Cluster has been published, as far as this tutorial's survey found.]

== Lensing and large-scale structure

Weak gravitational lensing by all the matter along the line of sight, called _cosmic shear_, has been measured by large surveys (KiDS, DES, HSC). It maps the statistics of the total matter distribution and is consistent with dark matter amounting to about 85% of the matter, though with a small tension in the amplitude of clustering, discussed in chapter 8.

Dark matter is also essential for forming structure in the time available. In ΛCDM, ordinary matter cannot start collapsing until it decouples from the photons at recombination. Dark matter, which does not feel radiation pressure, begins collapsing earlier, so that by recombination it has already built potential wells that baryons fall into. Without dark matter, the tiny CMB fluctuations ($10^(-5)$) would not have grown into galaxies by today. This argument is independent of the rotation curves.

#keyidea[The evidence for dark matter is a network: rotation curves, cluster dynamics, X-ray gas, lensing, the Bullet Cluster, the CMB peak heights (@fig-cmb-var), the growth of structure, and the gap between $Omega_b approx 0.05$ from nucleosynthesis and $Omega_m approx 0.31$ from gravity. A challenger can reinterpret each item, but the strength of the standard explanation is that a single ingredient with one parameter, $Omega_c h^2$, accounts for all of them at once.]

== What could it be?

Dark matter must be non-baryonic (nucleosynthesis and the CMB fix the baryon budget), stable over the age of the universe, electrically neutral, and _cold_ (moving slowly when structures formed, otherwise small structures would be erased). No particle of the Standard Model fits: neutrinos are too light and too fast ("hot dark matter").

Leading candidates:

- *WIMPs* (weakly interacting massive particles) of mass 10–1000 GeV. The "WIMP miracle" is that a particle with weak-scale interactions, produced thermally, would naturally freeze out with about the right abundance. Underground detectors (LUX-ZEPLIN, XENONnT, PandaX) have pushed limits down by orders of magnitude without a detection, and the LHC has found no new particles. WIMPs are not excluded but are increasingly constrained.
- *Axions*, very light particles originally proposed to solve the strong CP problem of QCD (chapter 3). Searches such as ADMX are probing the plausible mass range.
- *Sterile neutrinos*, *primordial black holes*, *fuzzy dark matter* (ultralight scalar fields) and many others.

#caution[The absence of direct detection after forty years is a genuine weakness of the dark matter hypothesis, and alternative models rightly point to it. But note what it does and does not show: it rules out specific particle models with specific interaction strengths. It does not affect the gravitational evidence, which is the basis of $Omega_c$.]

== Small-scale problems

Simulations of cold dark matter work superbly on large scales. On the scales of galaxies and below, several discrepancies have been discussed:

- *Cusp–core.* Simulated halos have steep central density cusps ($rho prop r^(-1)$); many dwarf galaxies appear to have flat cores.
- *Missing satellites.* Simulations predicted many more small satellite galaxies around the Milky Way than were known. Faint satellites discovered since 2005 have narrowed this gap considerably.
- *Too big to fail.* The most massive simulated sub-halos are too dense to host the observed brightest satellites.
- *Planes of satellites.* The satellites of the Milky Way and Andromeda lie in thin planes more often than simulations suggest.

Most researchers now think these are mainly due to the effects of ordinary matter, which earlier simulations neglected: supernova explosions blowing gas out of galaxy centres can flatten cusps into cores. The debate is not settled.

== How Janus reinterprets the evidence

The Janus model replaces dark matter (and dark energy) with a population of negative mass interacting with ours by mutual repulsion (chapters 9–11). Its proponents argue as follows.

#claim[
- *Galaxy confinement.* Each galaxy sits in a cavity in the surrounding negative mass, whose pressure confines it. The extra inward force at large radii flattens the rotation curve without any matter inside the galaxy. Petit and coworkers presented simulations of this effect in 2001.
- *Lensing.* Light from distant sources passing near a galaxy is bent both by the galaxy and by the surrounding negative mass, which acts as a _diverging_ lens on light that passes through it. Proponents state that the strong lensing attributed to dark matter halos is actually produced by this environment.
- *Large-scale structure.* Negative mass, with its shorter Jeans time, clumps first into large spheroidal conglomerates, confining positive matter to the gaps between them like soap bubbles, giving the cosmic web of voids and filaments.
]

These are qualitative mechanisms. Their scientific value depends on whether they can match the measurements quantitatively: the exact shapes of rotation curves and the baryonic Tully–Fisher relation, cluster lensing masses, the Bullet Cluster offsets, cosmic shear statistics, and the CMB peaks. These remain to be done in published form. Chapter 12 returns to this.

#exercises[
+ The Sun orbits the Milky Way's centre at 230 km/s at $r = 8.2$ kpc. Estimate the mass enclosed within the solar orbit. ($1 "kpc" = 3.09 times 10^(19)$ m, $M_⊙ = 2 times 10^(30)$ kg.)
+ Show that a flat rotation curve $v = "const"$ implies $M(r) prop r$ and a density $rho prop r^(-2)$ (the "isothermal sphere").
+ A cluster has velocity dispersion $sigma = 1000$ km/s and radius 2 Mpc. Use $M approx 5 sigma^2 R \/ G$ to estimate its mass in solar masses.
+ Explain in a few sentences why the Bullet Cluster is harder to explain with MOND than an isolated galaxy's rotation curve is.
+ Why can neutrinos not be the main dark matter? Think about what fast-moving particles do to small density fluctuations.
]
