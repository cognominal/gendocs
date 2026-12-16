#import "../lib.typ": *

= The hot early universe

Run the expansion backwards and the universe gets smaller, denser and hotter. This chapter follows the thermal history from the first seconds to the release of the cosmic microwave background (CMB) 380,000 years later. The two great early-universe tests, the light-element abundances and the CMB spectrum, are where ΛCDM is strongest and where challengers, Janus included, have done least work.

== Temperature and the scale factor

Radiation in thermal equilibrium has a blackbody spectrum characterised by a temperature $T$. As the universe expands, every photon's wavelength stretches by the same factor, and a stretched blackbody is still a blackbody, with temperature

$ T prop 1 / a = T_0 (1 + z) . $ <temp>

Today $T_0 = 2.7255$ K. At $z = 1090$ the temperature was about 3000 K; at $z = 10^9$ it was $3 times 10^9$ K, hot enough for nuclear reactions. In the radiation era $a prop t^(1\/2)$, which gives a handy rule:

$ T approx 10^(10) " K" times (t / (1 " s"))^(-1\/2) . $ <tt>

One second after the beginning the universe was at ten billion kelvin, an energy of about 1 MeV per particle.

#figure(
  image("../figs/timeline.svg", width: 100%),
  caption: [Key events in the thermal history of the universe, on a logarithmic time axis. Inflation is a hypothesis; the rest follow from known physics plus the ΛCDM expansion history.],
) <fig-timeline>

== Big Bang nucleosynthesis

Between about one second and twenty minutes the universe was a nuclear reactor. Its products are still around, and their abundances are a sharp test of the expansion rate and matter content at that time.

=== The neutron-to-proton ratio

Above about 1 MeV, weak interactions convert neutrons and protons into each other rapidly, keeping their ratio at the equilibrium value $n\/p = exp(-Delta m c^2 \/ k T)$, where $Delta m c^2 = 1.293$ MeV is the neutron–proton mass difference. Around $k T approx 0.8$ MeV these reactions become slower than the expansion and "freeze out", leaving $n\/p approx 1\/6$. Free neutrons then decay (half-life about 10 minutes), so by the time nuclei can form, at about three minutes, $n\/p approx 1\/7$.

=== Helium

Almost all surviving neutrons end up in helium-4, which has two neutrons and two protons. If $n\/p = 1\/7$, then out of 16 nucleons, 2 are neutrons, which go into one helium nucleus of mass 4. The helium mass fraction is

$ Y_p = (2 (n\/p)) / (1 + n\/p) = (2 \/ 7) / (8 \/ 7) = 0.25 . $ <helium>

The observed primordial helium fraction, measured in pristine gas in small galaxies, is $Y_p approx 0.245$. This is a striking success: a simple calculation using the measured neutron lifetime and the expansion rate from the Friedmann equation predicts that a quarter of all ordinary matter is helium, and so it is.

#keyidea[The freeze-out happens when the weak reaction rate falls below the expansion rate $H$. So the helium abundance depends on $H$ at $t approx 1$ s, which depends on the total energy density then: photons, neutrinos and anything else. If there were an extra kind of radiation, or a different gravitational constant, or a different speed of light, $Y_p$ would change. Nucleosynthesis is therefore a powerful constraint on any alternative cosmology that alters the early expansion, as Janus does with its variable constants.]

=== Deuterium and the baryon density

Deuterium (one proton plus one neutron) is a fragile intermediate step. How much survives depends sensitively on the density of baryons: the more baryons, the more efficiently deuterium is burnt to helium. Measured in the absorption spectra of distant quasars, the primordial ratio is $"D/H" approx 2.5 times 10^(-5)$, which implies $Omega_b h^2 approx 0.022$. That value agrees with the completely independent determination from the CMB acoustic peaks (described below), $Omega_b h^2 = 0.0224$. Two physical processes, separated by 380,000 years and involving different physics, give the same answer.

This also proves that most matter is not baryonic: $Omega_b approx 0.05$, while gravity requires $Omega_m approx 0.31$.

=== The lithium problem

The one blemish is lithium-7. Nucleosynthesis predicts about three times more than is seen in old stars of the Milky Way's halo. Whether this is a problem of cosmology or of stellar physics (lithium can be destroyed inside stars) is still debated; most astronomers suspect the stars.

== Recombination and the CMB

After nucleosynthesis the universe was a hot plasma of nuclei, electrons and photons. Photons scattered constantly off free electrons, so the plasma was opaque, like the inside of the Sun. At around $T approx 3000$ K ($z approx 1090$, 380,000 years) electrons combined with nuclei into neutral atoms. This is called _recombination_, though it was the first time. Photons then travelled freely. We see them today, redshifted by a factor of 1090, as the cosmic microwave background.

The CMB was predicted by Ralph Alpher and Robert Herman in 1948 and discovered accidentally by Arno Penzias and Robert Wilson in 1965. In 1990 the COBE satellite showed that its spectrum is the most perfect blackbody ever measured in nature, with deviations less than 50 parts per million. This rules out any origin other than a hot, dense, opaque early phase. In 1992 COBE also detected tiny temperature variations, about 1 part in $10^5$, across the sky. Two further satellites, WMAP (2001–2010) and Planck (2009–2013), mapped them in detail.

#caution[Any cosmological model must explain the CMB's perfect blackbody spectrum *and* the pattern of its tiny fluctuations. The first is fairly easy for any hot-early-universe model. The second is extremely demanding. It is the single most constraining dataset in cosmology.]

== Acoustic oscillations

The pattern of fluctuations in the CMB is the fossil record of sound waves in the early plasma.

Before recombination, the plasma of photons and baryons behaved as a single fluid. Gravity pulled it into regions of slightly higher density; the pressure of the photons pushed back. The result was oscillation: sound waves. Dark matter, which feels gravity but not pressure, did not oscillate; it simply kept falling into its potential wells, deepening them.

At recombination the oscillations froze. Regions caught at maximum compression appear slightly hotter in the CMB, regions caught at maximum rarefaction slightly cooler. Because all the waves started at the same moment (set by the initial ripples) and stopped at the same moment, waves of particular wavelengths were caught at extremes, while others were caught in between. This selects a harmonic series of preferred angular scales.

The statistical description is the _angular power spectrum_: break the sky map into spherical harmonics $Y_(ell m)$ and measure the variance of the coefficients at each multipole $ell$. Large $ell$ means small angular scales, roughly $180° \/ ell$. @fig-cmb shows the ΛCDM prediction.

#figure(
  image("../figs/cmb_tt.svg", width: 92%),
  caption: [The CMB temperature power spectrum predicted by ΛCDM for Planck 2018 parameters, computed with the CAMB Boltzmann code. Planck's measurements agree with this curve over the whole range shown.],
) <fig-cmb>

Each feature of the curve measures something:

- *The position of the first peak* ($ell approx 220$, about 1°) is set by the size of the _sound horizon_ (the distance sound could travel before recombination, about 145 Mpc in comoving units) divided by the distance to the CMB. It measures the geometry of space and shows that space is flat to better than 1%.
- *The ratio of odd to even peaks* measures the baryon density. Baryons add inertia to the fluid, making compressions deeper than rarefactions, so odd peaks are enhanced.
- *The height of the third peak relative to the first two* measures the dark matter density. Dark matter's potential wells drive the oscillations and do not decay as the plasma oscillates; without dark matter the higher peaks would be much lower.
- *The damping tail* at high $ell$ reflects photons diffusing out of small-scale fluctuations, and constrains the number of neutrino species.
- *The low-$ell$ plateau* reflects the initial ripples on scales larger than the sound horizon, untouched by oscillation.

=== Why the CMB demands dark matter

@fig-cmb-var shows what happens to the predicted spectrum if dark matter is removed, keeping the baryons as measured by nucleosynthesis, and if baryons are increased by half.

#figure(
  image("../figs/cmb_variants.svg", width: 92%),
  caption: [How the CMB spectrum responds to the matter content. Solid: ΛCDM. Dashed: the same model with the cold dark matter removed. Dotted: baryon density increased by 50%. All computed with CAMB. The measured spectrum matches the solid curve; the dashed curve is ruled out by many standard deviations.],
) <fig-cmb-var>

Without dark matter the third peak almost disappears and the relative heights of the peaks change completely. The measured peak heights cannot be reproduced by baryons alone in general relativity. This is why the CMB is regarded as the strongest evidence for non-baryonic dark matter, and why any alternative theory that removes dark matter must produce its own CMB calculation.

#keyidea[In 2018 d'Agostini and Petit wrote, of the Janus model, that if it is to challenge ΛCDM it must provide an alternative interpretation of the CMB fluctuations, and that this was beyond the scope of their paper and left for future work. As of the papers reviewed for this tutorial (up to 2026), no Janus calculation of the CMB power spectrum comparable to @fig-cmb has been published.]

=== Polarisation and lensing of the CMB

The CMB is also slightly polarised, because Thomson scattering at recombination polarises light. The polarisation spectrum has its own peaks, shifted relative to the temperature peaks exactly as predicted. Moreover, the CMB is gravitationally lensed by all the matter between us and the last-scattering surface. Planck, ACT and SPT have measured this lensing, which directly maps the total matter distribution, dark matter included.

== Baryon acoustic oscillations

The sound waves left an imprint not only in the CMB but in matter. Each initial overdensity sent out a spherical sound wave that stalled at recombination at a radius of about 147 Mpc. Galaxies later formed preferentially at the centres and on the shells, so there is a slight excess of galaxy pairs separated by 147 Mpc. This _baryon acoustic oscillation_ (BAO) scale was first detected in 2005 (SDSS and 2dFGRS) and is now measured to better than 1% by the DESI survey at many redshifts. It acts as a standard ruler for measuring $H(z)$ and the angular-diameter distance (chapter 7).

== Inflation

Two puzzles about the initial conditions led to the idea of _inflation_ (Alan Guth 1981, Andrei Linde, Andreas Albrecht and Paul Steinhardt 1982):

- *The horizon problem.* Regions of the CMB more than about 2° apart were never in causal contact before recombination, in a standard expanding universe. Yet they have the same temperature to 1 part in $10^5$. How did they agree?
- *The flatness problem.* Curvature grows relative to matter as the universe expands. For space to be flat to 1% today, it must have been flat to 1 part in $10^(60)$ at early times. Why so finely tuned?

Inflation proposes a very brief phase of exponential expansion, driven by a scalar field, before the hot Big Bang. It stretches a tiny causally connected patch into the whole observable universe, solving the horizon problem, and flattens space, solving the flatness problem. Its quantum fluctuations become the initial ripples, predicting a nearly scale-invariant spectrum with $n_s$ slightly less than 1. The measured $n_s = 0.965$ fits this well. Inflation also predicts a background of gravitational waves, not yet detected.

Inflation is part of the standard picture but not part of the six-parameter ΛCDM fit itself, and it is less securely established than the rest. Alternatives exist, among them bouncing cosmologies and _varying-speed-of-light_ (VSL) models, which solve the horizon problem by letting light travel faster in the early universe. VSL ideas were put forward by Jean-Pierre Petit in 1988 and, independently and more widely known, by John Moffat in 1992 and by Andreas Albrecht and João Magueijo in 1999. The Janus model uses Petit's version: its early universe has a "variable constants" regime in place of inflation (chapter 11).

#exercises[
+ Using @tt, estimate the temperature at $t = 180$ s, when deuterium stops being destroyed by photons. Convert to MeV using $k_B = 8.6 times 10^(-11)$ MeV/K.
+ Derive @helium. What would $Y_p$ be if freeze-out left $n\/p = 1\/5$?
+ Compute the angle subtended today by the sound horizon (145 Mpc comoving) at the comoving distance of the CMB (about 14,000 Mpc). Compare with the first peak at $ell approx 220$.
+ Why does dark matter enhance the third peak relative to a universe of baryons only? Give a physical explanation in a few sentences.
+ (Python) Install `camb` and reproduce @fig-cmb-var. Then change $H_0$ while keeping $Omega_b h^2$ and $Omega_c h^2$ fixed. How do the peaks move?
]
