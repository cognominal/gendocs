#import "../lib.typ": *

= Janus: cosmology and predictions

With its field equations in hand (chapter 10), the Janus model makes a set of claims about the universe. This chapter states them, explains the reasoning, and identifies which are quantitative predictions and which are qualitative scenarios. For balance, it also computes, for this tutorial, some consequences that the Janus papers do not discuss but that follow from their published solution.

== The picture

According to the 2024 paper, the history of the universe runs roughly as follows.

+ *An early phase with variable constants.* Near the beginning, the physical constants $c$, $G$, $h$, the particle masses and the electric charge vary with the scale factor, in a way that keeps the form of physical laws unchanged (Petit, 1988 and 1995). In this phase, the speed of light is larger at early times, which removes the horizon problem without inflation. The two sectors may have different values of the constants.
+ *Decoupling and joint instability.* Once the constants stabilise, both sectors become gravitationally unstable. The negative sector, being denser in absolute value, has a shorter Jeans time $t_J = 1\/sqrt(4 pi G |overline(rho)|)$, so it clumps first.
+ *Negative conglomerates.* The negative mass forms a fairly regular array of enormous spheroidal clumps, which the authors liken to immense negative-mass protostars, made of negative-mass antihydrogen and antihelium. They heat up, radiate in the red and infrared (in negative-energy photons, invisible to us), and then stop evolving because their cooling time is longer than the age of the universe. There are no negative stars, galaxies, heavy elements or life.
+ *A lacunar universe.* Positive matter is pushed out of the regions occupied by the conglomerates and confined to the spaces between them, like the walls of joined soap bubbles. Compressed into thin sheets, it heats up and cools rapidly by radiation, forming stars and galaxies very early.
+ *Filaments and clusters.* Positive matter collects along the lines where three bubbles meet (filaments) and at the nodes (clusters), producing the observed cosmic web, with negative conglomerates sitting inside the large voids.
+ *Acceleration.* Because the negative population dominates the total energy, $E < 0$, and the positive sector's expansion accelerates (chapter 10).

#keyidea[In Janus the invisible sector *is* the voids. ΛCDM's voids are regions with a little less matter than average; Janus's voids are filled with negative mass. This is the most distinctive physical claim of the model and it leads to its sharpest test: what happens to light crossing a void.]

== Fitting the supernovae

The quantitative core of the Janus cosmology is the 2018 fit by d'Agostini and Petit. They used the exact dust solution of chapter 10, whose luminosity distance obeys the Mattig formula of chapter 4 with $q_0 < 0$:

$ d_L = c/(H_0 q_0^2) [z q_0 + (q_0 - 1)(sqrt(1 + 2 q_0 z) - 1)] . $

They fitted 740 type Ia supernovae from the JLA compilation (Betoule et al. 2014), covering $0.01 < z < 1.3$, and found

$ q_0 = -0.087 plus.minus 0.015 , quad chi^2 = 657 "for" 738 "degrees of freedom." $

The fit is good: $chi^2$ per degree of freedom below 1 means the scatter is consistent with the stated errors. The age of the universe in this solution is $t_0 = 1.07 \/ H_0$, about 15 Gyr for $H_0 = 70$, which is compatible with the oldest stars.

#caution[Three caveats apply to this fit.

1. *Nuisance parameters.* The supernova distances depend on parameters ($M_B$, $alpha$, $beta$ in @salt) that are normally fitted together with the cosmological model. The 2018 paper took their values from the published ΛCDM best fit of Betoule et al. and kept them fixed. A proper comparison refits them for each model. The bias may be small, but it has not been measured.
2. *Old data.* JLA has been superseded by Pantheon+ (1,550 supernovae, Brout et al. 2022), by the Dark Energy Survey five-year sample (2024) and by Union3. These reach higher redshift, which is exactly where the two models differ most (chapter 7). As far as this tutorial's search found, no published Janus fit to these newer samples exists. A simple fit of Pantheon+ done for this tutorial (@app-snfit) gives $q_0 approx -0.02$ instead of $-0.087$, and a $chi^2$ worse than flat ΛCDM's by about 48 for the same number of free parameters.
3. *Supernovae alone.* ΛCDM with free $Omega_m$ also fits JLA well. The supernovae establish acceleration but do not single out its cause. A model is tested by combining them with other data, which Janus has not yet done.]

== Consequences of the solution that have not been tested

The Janus dust solution has a fixed shape once $q_0$ is known. Several of its consequences can be compared with modern data even without knowing anything about the early universe. The following numbers were computed for this tutorial from the published solution with $q_0 = -0.087$.

=== Strong negative curvature

From @janusfried, the curvature and energy terms satisfy $Omega_E + Omega_k = 1$, with $Omega_E = 2 q_0 = -0.174$. So $Omega_k = 1.174$: the positive sector's space is strongly negatively curved, more so than an empty Milne universe. In ΛCDM, the CMB combined with BAO gives $|Omega_k| < 0.002$. That bound assumes standard early-universe physics, so Janus may dispute it; but it also has late-universe consequences, below.

=== The Alcock–Paczynski test

The BAO feature is a sphere in comoving space. Its extent along the line of sight measures $D_H = c\/H(z)$; its extent across the line of sight measures the transverse comoving distance $D_M (z)$. The ratio $D_M \/ D_H$ does not depend on the size of the ruler, and so it is independent of the sound horizon and of everything that happened before recombination. This is the _Alcock–Paczynski test_. DESI measures it at several redshifts with a precision of a few per cent and finds agreement with ΛCDM.

For the Janus solution, $D_M \/ D_H$ is larger than in ΛCDM by 4.6% at $z = 0.3$, 6.5% at $z = 0.7$, 5.7% at $z = 1.3$ and 3.6% at $z = 2.33$. A systematic offset of this size, at every redshift, is likely to be in significant tension with DESI. A proper test would fit $q_0$ and the BAO data together; it has not been published.

=== The expansion rate at high redshift

The Janus solution gives $H(z) = H_0 sqrt(Omega_E (1+z)^3 + Omega_k (1+z)^2)$. At $z = 1.5$ it is 9% lower than in ΛCDM, and at $z = 2.33$ it is 26% lower. Measurements of $H(z)$ by the BAO in the Lyman-$alpha$ forest of quasars ($z approx 2.3$) and by "cosmic chronometers" (the ages of passively evolving galaxies) at $z = 1.5$–$2$ can test this. The first require a value for the sound horizon; the second do not, but have errors of 10–20%.

#caution[The Janus authors could respond that the dust solution is only an approximation for the late universe and that other effects matter at high redshift. That is possible, but it would have to be shown, and the supernova fit itself relies on the same solution up to $z = 1.3$.]

== Galaxies and their rotation

In Janus, galaxies have no dark matter halo. They sit in the gaps between negative conglomerates, and the surrounding negative mass pushes inward on them. A 2001 paper by Petit, Midy and Landsheat presented 2D simulations in which this confinement produced flat rotation curves and spiral structure. These are illustrative simulations rather than fits to observed galaxies. For a modern test, Janus would need to reproduce the observed rotation curves of the SPARC sample (175 galaxies), the baryonic Tully–Fisher relation and the correlation between observed and baryonic accelerations, which MOND and ΛCDM simulations both try to account for.

== Early galaxies

Janus predicts that the first stars and galaxies formed within the first hundred million years, in compressed sheets of positive matter. The authors consider JWST's early galaxies as confirmation (chapter 8). The prediction would be sharper if expressed as a number density of galaxies per luminosity and redshift, to compare with JWST's luminosity functions, or as a redshift at which galaxy formation begins. The JWST data show galaxies at $z approx 14$ but a rapidly declining number toward higher redshift, which is compatible with ΛCDM plus efficient star formation.

== Gravitational lensing

The sign of lensing is where Janus departs most clearly from both ΛCDM and MOND. Positive mass bends light toward itself: it acts as a converging lens, magnifying and brightening background sources. In Janus, positive-energy photons crossing a region of negative mass follow the geodesics of $g$, which is curved by the negative mass with the opposite sign. Negative mass is therefore a *diverging* lens: it spreads light out and makes background sources appear dimmer and smaller (@fig-lens).

#figure(
  image("../figs/lensing_signs.svg", width: 92%),
  caption: [Light rays passing a smooth lens. Left: a positive mass converges rays (ordinary lensing). Right: a negative mass diverges them, as the Janus model proposes for its negative conglomerates. Illustrative ray tracing with a softened point-mass deflection law; not to scale.],
) <fig-lens>

The Janus authors draw two consequences.

#claim[
- *Dimming of distant galaxies.* Light from very distant sources crosses many negative conglomerates and is dimmed on average by negative lensing. This would make young galaxies appear fainter and smaller than they are (d'Agostini and Petit, 2018).
- *A ring behind the Dipole Repeller.* If the Dipole Repeller is a large negative conglomerate, sources behind it should be dimmed. The effect is largest for light grazing the edge of the conglomerate and vanishes for light passing through its centre, giving a ring-shaped pattern of dimming whose radius measures the size of the conglomerate (Petit, Margnat and Zejli, 2024). The authors describe this as a new, falsifiable prediction.
]

These claims are testable, and of great interest. To turn the ring into a decisive test, three things are needed:

+ *A predicted amplitude.* How many magnitudes of dimming, at what angular radius? This requires a mass and size for the conglomerate. The Dipole Repeller's velocity field (Hoffman et al. 2017) can provide an estimate of the mass deficit or excess; the Janus prediction can then be computed.
+ *A comparison with ΛCDM.* In ΛCDM, an empty void also slightly *demagnifies* the sources behind it, because there is less matter than average along the line of sight. This effect has been measured statistically for voids (void lensing). The Janus negative lens should give a different and probably much larger signal, but this must be quantified.
+ *Data.* Weak-lensing shape measurements and magnitudes of background galaxies in the direction of the Dipole Repeller exist or will exist in Euclid and the Rubin Observatory's LSST.

Weak lensing gives another general test. Around voids, ΛCDM predicts a specific tangential shear profile, which has been measured in DES and KiDS at the level of a few standard deviations. Negative-mass-filled voids would give a shear profile of opposite sign in their interior and different shape, which current data might already constrain.

== What is missing

The 2018 paper is explicit about the gaps. An alternative interpretation of the CMB fluctuations is needed, and was left for future work. Nucleosynthesis must be computed in the variable-constants early phase. Neither had been published as of the papers reviewed here. The list of required calculations, all standard for ΛCDM, is therefore:

#tbl(
  (auto, auto, auto),
  [*Observable*], [*ΛCDM*], [*Janus*],
  [SN Ia distances], [fitted], [fitted (JLA, 2018)],
  [CMB spectrum], [fitted], [not computed],
  [Light elements], [computed], [not computed],
  [BAO distances], [fitted], [not fitted],
  [Galaxy clustering], [fitted], [qualitative],
  [Weak lensing], [fitted], [not computed],
  [Clusters, Bullet], [explained], [not computed],
  [Rotation curves], [halos], [2D simulations],
  [Dipole Repeller], [void], [lensing predicted],
)

#exercises[
+ Using the Mattig formula with $q_0 = -0.087$ and $H_0 = 70$, compute $d_L$ at $z = 1$ and compare with ΛCDM ($Omega_m = 0.3$, $d_L approx 6.6$ Gpc).
+ Compute $Omega_k$ for the Janus solution and the corresponding curvature radius $R_c = c \/ (H_0 sqrt(Omega_k))$. Compare with the Hubble radius.
+ A void of radius 30 Mpc in ΛCDM is underdense by 80%. A Janus void of the same size is filled with negative mass of density $-0.5 rho_"crit"$. Which produces the larger lensing effect on background galaxies, and with what sign? (Use the fact that the lensing convergence is proportional to the projected density contrast.)
+ List the information you would need to predict the amplitude of the ring-shaped dimming behind the Dipole Repeller.
+ The age of the Janus solution is $1.07\/H_0$. Using the solution of chapter 10, verify this number from $H_0 t_0 = tanh u_0 (u_0 + sinh u_0 cosh u_0) \/ cosh^2 u_0$ with $sinh^2 u_0 = 1\/(2|q_0|)$.
]
