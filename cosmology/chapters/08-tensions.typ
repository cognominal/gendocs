#import "../lib.typ": *

= Cracks in the standard model?

A model fitted to thousands of measurements with six parameters will, sooner or later, meet data it does not fit. The question is whether a discrepancy is a statistical fluctuation, an unrecognised systematic error, a small extension of the model, or the first sign of something deeper. This chapter surveys the main tensions in ΛCDM as of late 2026. Alternative models, Janus included, often cite them as motivation, so it is worth seeing how strong each one is.

#keyidea[A useful scale: in a model with many independent tests, a few "2σ" discrepancies are expected by chance. A 3σ result occurs by chance about once in 370 trials; 5σ, once in 1.7 million. Particle physicists require 5σ to claim a discovery. Systematic errors, which do not shrink with more data, are the usual reason apparent tensions disappear.]

== The Hubble tension

The most significant tension concerns the present expansion rate $H_0$. Two families of methods disagree (@fig-h0).

#figure(
  image("../figs/h0_tension.svg", width: 90%),
  caption: [Selected measurements of the Hubble constant with one-standard-deviation error bars. Early-universe inferences (CMB, assuming ΛCDM) cluster near 67–68; the Cepheid distance ladder and lensing time delays give 73. The tip-of-the-red-giant-branch calibration lies in between. Values: Planck 2018; ACT DR4; Freedman et al. 2021 (TRGB); H0LiCOW 2020; SH0ES (Riess et al. 2022).],
) <fig-h0>

=== The early-universe route

The CMB fixes the sound horizon at recombination (about 147 Mpc) through well-understood plasma physics, and measures the angle it subtends on the sky with extraordinary precision. The angle gives the distance to the CMB; within ΛCDM, the distance together with the matter density fixes $H_0$. Planck finds $H_0 = 67.4 plus.minus 0.5$ km/s/Mpc. Other CMB experiments (ACT, SPT), and BAO combined with nucleosynthesis without any CMB data, agree.

This is not a direct measurement of today's expansion: it is a prediction of ΛCDM, extrapolated across 13.8 billion years.

=== The distance-ladder route

The _distance ladder_ measures $H_0$ directly in the nearby universe, in three rungs:

+ *Geometry.* Parallaxes of Milky Way Cepheid stars (from Gaia), the distance to the Large Magellanic Cloud from eclipsing binaries, and the geometric distance to the galaxy NGC 4258 from water masers orbiting its black hole.
+ *Cepheids.* Cepheid variable stars pulsate with a period tightly linked to their luminosity (the Leavitt law, discovered by Henrietta Leavitt in 1912). Calibrated in step 1, they give distances to about 40 nearby galaxies that have also hosted type Ia supernovae.
+ *Supernovae.* These calibrate supernova luminosities, which then reach galaxies in the smooth Hubble flow at $z = 0.02$–$0.15$.

The SH0ES team (Adam Riess and colleagues) obtains $H_0 = 73.04 plus.minus 1.04$, a $5 sigma$ disagreement with Planck. Strong-lensing time delays (H0LiCOW, TDCOSMO), which are independent of the ladder, also lean high, though with larger uncertainties that depend on assumptions about the lensing galaxies' mass profiles.

=== Is it real?

Wendy Freedman's CCHP team replaced Cepheids with other stellar distance indicators: the _tip of the red giant branch_ (TRGB) and carbon stars. They found values close to 70, intermediate between the two camps and consistent with both. JWST observations since 2023 have tested whether crowding by nearby stars biased the Cepheid brightness measurements made with Hubble. The SH0ES team reports that JWST confirms their Cepheid photometry; the CCHP team, analysing JWST data with their own methods, continues to find values near 70. As of late 2026 the dispute concerns how the different calibrations should be combined and which supernova samples to use, and is not resolved.

#caution[If the Hubble tension is physical, it means the standard model is wrong either in the early universe (changing the sound horizon, for example with "early dark energy" or extra radiation) or in the late universe. Late-universe changes are tightly constrained by BAO and supernovae, so most proposed fixes act before recombination. No proposal has gained broad acceptance; most fix $H_0$ at the cost of worsening other fits. Notice also that the tension is between a measurement and a ΛCDM *prediction*. A rival model must make its own prediction from the CMB before it can claim to resolve the tension.]

== The $S_8$ tension

The parameter $S_8 = sigma_8 sqrt(Omega_m \/ 0.3)$ measures how clumpy matter is today on scales of $8 h^(-1)$ Mpc. Planck predicts $S_8 approx 0.83$. Several weak-lensing surveys (KiDS, DES, HSC) measured values around 0.76–0.79, a 2–3σ discrepancy. However, the final KiDS-Legacy analysis (2025) found a value consistent with Planck after improved calibration of galaxy redshifts. The $S_8$ tension now looks weaker than it did in 2020–2023, though not entirely gone. If real, it would suggest that structure grows a little more slowly than ΛCDM predicts.

== JWST and the early universe

The James Webb Space Telescope (launched December 2021) can see galaxies at redshifts above 10, less than 500 million years after the Big Bang. Early results in 2022–2023 reported candidate galaxies so massive, so early, that some commentators described them as impossible in ΛCDM.

The situation has become more nuanced:

- Several of the most extreme candidates turned out, with spectroscopy, to be at lower redshift than estimated from colours alone, or to have their light boosted by an active black hole, which made stellar masses seem larger.
- The "little red dots", compact red objects at $z = 4$–$8$, are now widely interpreted as dust-reddened or gas-enshrouded accreting black holes rather than massive galaxies, though their nature is still debated.
- What remains is a genuine excess of *ultraviolet-bright* galaxies at $z > 10$ compared to most pre-JWST models. This can be accommodated by more efficient star formation, bursty star formation, or a top-heavy stellar initial mass function, without changing cosmology. The most distant spectroscopically confirmed galaxies are at $z approx 14$ (about 290 million years after the Big Bang).

#claim[Petit and coworkers state that early formation of stars and galaxies, within the first hundred million years, was a prediction of the Janus model, made in simulations from the 1990s, and that JWST data have largely confirmed it. In their scenario, negative-mass conglomerates compress positive matter into thin sheets that cool and fragment quickly.]

To assess the claim: the JWST results show that galaxies formed *somewhat earlier and more efficiently* than expected, but not that they are inconsistent with ΛCDM's structure formation once astrophysics is included. A quantitative comparison would need a Janus prediction of the number density of galaxies of each luminosity at each redshift, which could then be compared with the JWST luminosity functions. Such a prediction has not been published.

== Other anomalies

- *Lithium-7* (chapter 5): predicted three times higher than observed in old stars. Probably stellar physics.
- *CMB large-angle anomalies*: a low quadrupole, an alignment of the lowest multipoles (the "axis of evil"), a hemispherical power asymmetry and the Cold Spot. Each is at 2–3σ and they are hard to evaluate because they were noticed after the fact.
- *Large structures*: some reported structures, such as the "Giant Arc" (about 1 Gpc long), seem large for a universe that is homogeneous above about 300 Mpc. Their statistical significance is debated.
- *The cosmic dipole*: the distribution of distant quasars and radio galaxies seems to show a dipole roughly twice as large as expected from our motion as measured by the CMB. If confirmed, this would challenge the cosmological principle.
- *Large voids and bulk flows.* Our local region appears underdense on scales of a few hundred Mpc (the KBC void), and galaxies have large-scale peculiar motions.

== The Dipole Repeller

One observation deserves a section of its own because the Janus model makes a specific claim about it.

The Milky Way moves at about 630 km/s relative to the CMB. Most of this motion is attributed to the pull of overdense regions such as the Shapley Supercluster. In 2017 Yehuda Hoffman, Daniel Pomarède, R. Brent Tully and Hélène Courtois, analysing a catalogue of galaxy peculiar velocities (Cosmicflows-2), found that the flow is also partly a *push*: galaxies stream away from a large underdense region in the opposite direction, which they named the _Dipole Repeller_ (Nature Astronomy, 2017).

In ΛCDM this is not mysterious. An underdense region has less gravitational pull than its surroundings, so matter around it moves outward relative to the mean: a void acts _as if_ it repelled, although there is no repulsive force. Hoffman and colleagues presented it in exactly these terms: the repulsion is an effective one, due to a deficit of attraction.

#claim[The Janus model interprets the Dipole Repeller as a real concentration of negative mass, which repels positive matter. Its 2024 paper predicts that light from galaxies behind the Dipole Repeller should be *dimmed* by negative gravitational lensing, with a ring-shaped pattern of attenuation whose radius would reveal the size of the negative-mass conglomerate. The authors present this as a falsifiable prediction.]

This is the most concrete testable prediction in the Janus literature, and chapter 11 examines it. Note the difference in the two explanations: in ΛCDM, a void has *no* lensing of its own beyond a slight demagnification (less matter than average along the line of sight); in Janus, a negative-mass lens actively diverges light, an effect that should be considerably stronger. The prediction becomes decisive only once its expected size is computed and compared with the weak demagnification ΛCDM expects for a void.

#exercises[
+ The Planck and SH0ES values are $67.4 plus.minus 0.5$ and $73.04 plus.minus 1.04$. Compute the difference in units of the combined standard deviation $sqrt(sigma_1^2 + sigma_2^2)$.
+ Why is the CMB value of $H_0$ described as model-dependent while the distance-ladder value is described as direct? In what sense is the distance ladder also model-dependent?
+ A galaxy at $z = 10$: using the ΛCDM age formula (or the rule that $t approx 2 \/ (3 H_0 sqrt(Omega_m)) (1+z)^(-3\/2)$ in the matter era), estimate the age of the universe at that time.
+ Explain in your own words why an underdense region appears to repel nearby galaxies even though gravity is always attractive in ΛCDM.
+ List three tensions in this chapter that a successful alternative cosmology should address, and for each say what kind of calculation it would need to provide.
]
