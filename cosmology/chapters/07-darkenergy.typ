#import "../lib.typ": *

= Dark energy and the accelerating universe

In 1998 two teams measuring distant supernovae found that the expansion of the universe is speeding up. This was a surprise: gravity of ordinary and dark matter should slow it down. The simplest explanation, Einstein's cosmological constant $Lambda$, now makes up about 69% of the energy budget in ΛCDM. This chapter covers the evidence and the deep theoretical puzzle it raises. It matters for Janus in particular, because the Janus model began, as a quantitative cosmology, by offering a different explanation for the same supernova data.

== Type Ia supernovae as standard candles

A type Ia supernova is the thermonuclear explosion of a white dwarf, a dense stellar remnant, that has grown to near the Chandrasekhar mass (about 1.4 solar masses) by taking matter from a companion or by merging with another white dwarf. Because they explode near a common mass threshold, their peak luminosities are similar, though not identical: they vary by a factor of about two.

The key empirical discovery, by Mark Phillips in 1993, is that brighter supernovae fade more slowly. Correcting for the decline rate (the "stretch") and for colour (redder supernovae are dimmed by dust and intrinsically fainter) reduces the scatter in peak luminosity to about 10–15%, or 0.12–0.15 magnitudes. Supernovae then become _standardisable candles_.

In practice the distance modulus of each supernova is estimated as

$ mu = m_B - M_B + alpha x_1 - beta c , $ <salt>

where $m_B$ is the observed peak magnitude, $x_1$ the stretch, $c$ the colour, and $M_B$, $alpha$, $beta$ are _nuisance parameters_ fitted along with the cosmology. This detail matters in chapter 11: the nuisance parameters are not independent of the cosmological model assumed.

== The 1998 discovery

The Supernova Cosmology Project (led by Saul Perlmutter) and the High-z Supernova Search Team (Brian Schmidt, with Adam Riess as lead author of the 1998 paper) measured several dozen supernovae out to $z approx 0.8$. Both found that distant supernovae are fainter, by about 0.25 magnitudes, than expected in a decelerating universe with $Omega_m approx 0.3$ and no $Lambda$. They are farther away than such a universe allows, which means the expansion was slower in the past than today: it has accelerated.

The fit gave $Omega_Lambda approx 0.7$ and $q_0 approx -0.55$. Perlmutter, Schmidt and Riess shared the 2011 Nobel Prize in Physics.

Look again at the bottom panel of @fig-hubble in chapter 4. ΛCDM and the Janus curve both lie above the empty-universe line, but with different shapes: ΛCDM rises and then turns over (deceleration at early times, acceleration later), while the Janus curve keeps rising because its deceleration parameter is negative at all times. Once the absolute magnitude is fitted freely, the two curves differ by less than 0.1 magnitude for all $z < 1$: smaller than the scatter of a single standardised supernova (0.12–0.15 mag). Most supernovae in the JLA sample are at $z < 1$, which is why it fits both models about equally well. Beyond $z approx 1.2$ the curves part: the Janus law predicts supernovae fainter than ΛCDM by about 0.2 mag at $z = 1.3$, 0.3 mag at $z = 1.5$ and 0.5 mag at $z = 2$ (computed for this tutorial with $Omega_m = 0.3$). The few supernovae known at these redshifts, mostly found with the Hubble Space Telescope, and future samples from the Roman Space Telescope, are therefore a sharp test.

== Confirmations

The acceleration has since been confirmed by independent methods:

- *CMB plus flatness.* The CMB shows that space is flat ($Omega_"total" approx 1$), but matter supplies only $Omega_m approx 0.31$. Something else must make up the remaining 0.69, and it must not cluster, or it would show up in galaxy dynamics.
- *Baryon acoustic oscillations.* The BAO ruler (chapter 5), measured at many redshifts, maps $H(z)$ and distances. These agree with ΛCDM's expansion history, independently of supernovae.
- *Integrated Sachs–Wolfe effect.* When potential wells decay because of accelerated expansion, CMB photons crossing them gain a little energy. This has been detected, at modest significance, by cross-correlating the CMB with galaxy surveys.
- *Ages.* A flat universe containing only matter would be $2\/(3 H_0) approx 9.7$ Gyr old (with $H_0 = 67$), younger than the oldest stars (about 12–13 Gyr). With $Lambda$, the age is 13.8 Gyr.

#keyidea[Of these lines of evidence, the supernovae are the only one that Janus has fitted. CMB flatness, BAO and the integrated Sachs–Wolfe effect require a calculation of the full expansion history and of perturbations, which the Janus model has not yet provided.]

== What is dark energy?

The cosmological constant is the simplest candidate. In the Einstein equations @einstein it appears as a term $Lambda g_(mu nu)$, equivalent to a fluid with constant density $rho_Lambda = Lambda c^2 \/ (8 pi G)$ and pressure $p = -rho_Lambda c^2$, i.e. equation-of-state parameter $w = -1$. Negative pressure produces repulsive gravity: from @friedmann2, acceleration occurs when $rho c^2 + 3 p < 0$, i.e. $w < -1\/3$.

Physically, a constant energy density with $w = -1$ is exactly what the energy of empty space, the _vacuum_, would look like, since the vacuum must look the same to all observers.

=== The cosmological constant problem

Quantum field theory says the vacuum is not empty: every field has zero-point fluctuations, each mode contributing $1\/2 ħ omega$. Summing modes up to the Planck scale gives a vacuum energy density about $10^(120)$ times larger than the measured $rho_Lambda$. Cutting off at the electroweak scale still leaves a discrepancy of $10^(55)$. This is often called the worst prediction in physics. Nobody knows why the vacuum energy is so small but not zero.

Proposed responses include:

- an unknown symmetry or mechanism that cancels the vacuum energy, plus a small residual;
- the _anthropic_ argument (Steven Weinberg, 1987): in a multiverse where $Lambda$ varies, observers only arise where it is small enough for galaxies to form. Weinberg's estimate predicted a small positive value before it was measured;
- _quintessence_: a slowly rolling scalar field with $w$ close to, but not exactly, $-1$, possibly varying in time;
- modified gravity at cosmological distances.

=== Coincidence problem

Dark energy and matter densities are comparable today ($0.69$ vs $0.31$), although their ratio changes as $a^3$. Why do we happen to live at the epoch when they are similar? In ΛCDM this is unexplained; it may be a coincidence or an anthropic effect.

#claim[The Janus model claims to solve both problems by eliminating $Lambda$: acceleration arises because the total energy content, dominated by negative mass, is negative. There is no vacuum energy to tune. Whether this is a solution or a relocation of the problem depends on why the negative sector should dominate, which Janus attributes to an asymmetry between the two sectors in the early universe.]

== Is dark energy changing? DESI

Since 2024 the Dark Energy Spectroscopic Instrument (DESI) has published BAO measurements from millions of galaxies and quasars. Its second data release (DR2, March 2025), combined with the CMB and supernovae, prefers a dark energy whose equation of state evolves with time. In the common parametrisation

$ w(a) = w_0 + w_a (1 - a) , $ <cpl>

the data prefer $w_0 > -1$ and $w_a < 0$, at a significance of 2.8 to 4.2 standard deviations depending on which supernova sample is used, and about 3.1σ from BAO and CMB alone. Taken literally, dark energy was more negative than a cosmological constant in the past ($w < -1$, "phantom") and is weakening today.

#caution[This result is important but not settled. Analyses since its release (for example a 2025 review, arXiv:2512.10585) argue that much of the preference is driven by low-redshift supernovae and by calibration differences between samples. If it holds, it would rule out a pure cosmological constant, but it would not by itself favour any particular alternative model. Note also that DESI's analysis assumes a standard early universe and sound horizon; models such as Janus that change the early universe cannot simply borrow its conclusions.]

== The Janus reading of the supernova data

In chapter 4 we saw that a universe filled with dust of negative total energy, $Omega < 0$, has a negative deceleration parameter, today $q_0 = Omega\/2$, and a luminosity distance given by the Mattig formula. In 2018 Gilles d'Agostini and Jean-Pierre Petit fitted this one-parameter law to 740 supernovae from the JLA compilation (Betoule et al. 2014) and obtained $q_0 = -0.087 plus.minus 0.015$, with $chi^2 = 657$ for 738 degrees of freedom. A ΛCDM fit to the same data is about equally good. Chapter 11 discusses this fit and its caveats in detail.

The essential point here is that acceleration in Janus is not caused by a vacuum energy but by the *dominance of negative mass*. As a result, the predicted expansion history differs from ΛCDM's: the Janus solution has accelerated at all times since its minimum size ($q < 0$ throughout, and more strongly in the past), while ΛCDM decelerated until $z approx 0.6$ and then accelerated. Measurements of $H(z)$ at $z > 1$ from BAO, from "cosmic chronometers" (the ages of passively evolving galaxies) and from quasars can test this difference directly (exercise 4).

#exercises[
+ Show from @friedmann2 that a fluid with $w = -1$ produces acceleration, and find the critical value of $w$ below which a fluid accelerates the expansion.
+ Using @q0, compute $q_0$ for $Omega_m = 0.31$, $Omega_Lambda = 0.69$. At what redshift does the ΛCDM universe switch from deceleration to acceleration? (Solve $Omega_m (1+z)^3 = 2 Omega_Lambda$.)
+ Estimate the vacuum energy density by summing $1\/2 ħ omega$ up to a cutoff of 1 TeV. Compare with $rho_Lambda c^2 approx 6 times 10^(-10)$ J/m³.
+ For the Janus solution, the Friedmann equation reads $H^2 = H_0^2 [Omega (1+z)^3 + (1 - Omega)(1+z)^2]$ with $Omega = 2 q_0 = -0.174$. Compute $H(z = 2) \/ H_0$ and compare with ΛCDM's $E(2) = sqrt(0.31 times 27 + 0.69)$. Which observations could distinguish them?
+ Explain why fitting supernova nuisance parameters $M_B$, $alpha$, $beta$ with one cosmological model and then testing another model with the same values could bias the comparison.
]
