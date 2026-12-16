#import "../lib.typ": *

#set heading(numbering: "A.1", supplement: [Appendix])
#counter(heading).update(0)

= Notation, constants and units

== Conventions

- Metric signature $(+, -, -, -)$, as in chapter 2. Greek indices $mu, nu$ run over 0–3, Latin indices $i, j$ over 1–3. Repeated indices are summed.
- $G_(mu nu) = R_(mu nu) - 1/2 R g_(mu nu)$ is the Einstein tensor; $chi = 8 pi G \/ c^4$ Einstein's constant.
- Overbars ($overline(g)$, $overline(rho)$) denote quantities of the negative sector in the Janus model.
- $a(t)$ is the scale factor, normalised to $a_0 = 1$ today; $z$ the redshift; $H = dot(a)\/a$ the Hubble parameter; $h = H_0 \/ (100 "km/s/Mpc")$.
- Density parameters $Omega_i = rho_i \/ rho_"crit"$ are evaluated today unless stated otherwise.

== Constants

#tbl(
  (auto, auto, auto),
  [*Quantity*], [*Symbol*], [*Value*],
  [Speed of light], [$c$], [$2.998 times 10^8$ m/s],
  [Gravitational constant], [$G$], [$6.674 times 10^(-11)$ m³/(kg s²)],
  [Reduced Planck constant], [$ħ$], [$1.055 times 10^(-34)$ J s],
  [Boltzmann constant], [$k_B$], [$1.381 times 10^(-23)$ J/K],
  [Solar mass], [$M_⊙$], [$1.989 times 10^(30)$ kg],
  [Parsec], [pc], [$3.086 times 10^(16)$ m],
  [CMB temperature], [$T_0$], [2.7255 K],
  [Hubble time ($h = 0.674$)], [$1\/H_0$], [14.5 Gyr],
  [Hubble radius ($h = 0.674$)], [$c\/H_0$], [4450 Mpc],
  [Critical density], [$rho_"crit"$], [$1.88 times 10^(-26) h^2$ kg/m³],
)

== ΛCDM parameters (Planck 2018)

$Omega_b h^2 = 0.0224$, $Omega_c h^2 = 0.120$, $H_0 = 67.4$ km/s/Mpc, $n_s = 0.965$, $ln(10^(10) A_s) = 3.044$, $tau = 0.054$. Derived: $Omega_m = 0.315$, $Omega_Lambda = 0.685$, age 13.8 Gyr, $sigma_8 = 0.811$.

= Mathematical toolbox

== Tensors and index gymnastics

A vector has components $V^mu$, a covector $omega_mu$. The metric lowers and raises indices: $V_mu = g_(mu nu) V^nu$, $V^mu = g^(mu nu) V_nu$, with $g^(mu lambda) g_(lambda nu) = delta^mu_nu$. Contraction of an upper and a lower index gives a scalar: $omega_mu V^mu$. The covariant derivative of a vector is

$ nabla_mu V^nu = partial_mu V^nu + Gamma^nu_(mu lambda) V^lambda , $

with Christoffel symbols $Gamma^nu_(mu lambda) = 1/2 g^(nu sigma)(partial_mu g_(sigma lambda) + partial_lambda g_(sigma mu) - partial_sigma g_(mu lambda))$.

== Differential forms

A $k$-form is a totally antisymmetric covariant tensor of rank $k$. Forms can be multiplied with the wedge product $and$ (an $(i+j)$-form from an $i$- and a $j$-form) and differentiated with the exterior derivative $dif$, which raises the degree by one and satisfies $dif^2 = 0$. On an $n$-dimensional manifold with a metric, the Hodge star $star$ maps $k$-forms to $(n - k)$-forms. Maxwell's equations become $dif F = 0$ and $dif star F = star J$. The space of all forms at a point, $Lambda^bullet$, has dimension $2^n$.

== Lie groups and algebras

A Lie group is a group that is also a smooth manifold, like $"U"(1)$ (the circle), $"SU"(2)$ (the 3-sphere) or $"SO"(n)$. Its Lie algebra is the tangent space at the identity, with the commutator bracket. Dimensions: $"U"(n)$: $n^2$; $"SU"(n)$: $n^2 - 1$; $"SO"(n)$ and $"Spin"(n)$: $n(n-1)\/2$. The _adjoint representation_ is the action of the group on its own Lie algebra by conjugation, $X -> g X g^(-1)$; gauge fields take values in it.

== Spinors

$"Spin"(n)$ is the double cover of $"SO"(n)$. Its Dirac spinor representation has complex dimension $2^(floor(n\/2))$. In even dimensions it splits into two Weyl (chiral) halves of dimension $2^(n\/2 - 1)$. Examples: $n = 4$: 4 = 2 + 2; $n = 10$: 32 = 16 + 16; $n = 14$: 128 = 64 + 64.

== The Mattig formula

For a universe containing only pressureless matter, with deceleration parameter $q_0$ today and no cosmological constant, the luminosity distance is

$ d_L = c / (H_0 q_0^2) [z q_0 + (q_0 - 1)(sqrt(1 + 2 q_0 z) - 1)] , $

valid for any sign of $q_0$ as long as $1 + 2 q_0 z > 0$. For $q_0 -> 0$ it tends to the empty-universe (Milne) result $d_L = (c\/H_0) z (1 + z\/2)$.

= Glossary

#[
#set text(size: 9.5pt)
/ Acoustic peaks: Maxima in the CMB power spectrum produced by sound waves in the photon–baryon plasma before recombination.
/ Anomaly: The breakdown, by quantum effects, of a symmetry of the classical theory. Gauge anomalies make a theory inconsistent.
/ BAO: Baryon acoustic oscillations, a preferred separation of about 147 Mpc between galaxies, used as a standard ruler.
/ Bianchi identity: The identity $nabla_mu G^(mu nu) = 0$, which forces the source of Einstein's equations to be conserved.
/ Bimetric theory: A theory of gravity with two metric tensors.
/ Boulware–Deser ghost: An unphysical degree of freedom with negative kinetic energy, generic in massive and bimetric gravity.
/ Chimeric bundle: In GU, the bundle $T^v U ⊕ pi^* (T^* X)$ over the observerse, which carries a natural metric.
/ Chirality: The handedness of a fermion; left- and right-handed fermions carry different charges in the Standard Model.
/ Connection: A rule for parallel transport in a bundle; a gauge field.
/ Critical density: The density for which space is flat, $rho_"crit" = 3 H^2 \/ (8 pi G)$.
/ Dipole Repeller: An underdense region, identified in 2017, away from which the Local Group's motion is partly directed.
/ Distance modulus: $mu = 5 log_10 (d_L \/ 10 "pc")$, the difference between apparent and absolute magnitude.
/ Falsifiable: Having consequences that some possible observation could contradict (Popper).
/ FLRW metric: The metric of a homogeneous and isotropic expanding universe.
/ Gauge theory: A field theory whose symmetry acts independently at each point of spacetime.
/ Inhomogeneous gauge group: In GU, the semidirect product of gauge transformations with translations of the connection.
/ Janus model: The bimetric cosmology of J.-P. Petit and collaborators, with a negative-mass sector.
/ Mattig formula: The luminosity distance in a dust-only FLRW universe as a function of $q_0$.
/ Negative lensing: Divergence of light rays by negative mass, making background sources dimmer.
/ Observerse: In GU, the 14-dimensional space of all metrics over the points of a 4-manifold.
/ Recombination: The formation of neutral atoms at $z approx 1090$, when the universe became transparent.
/ Runaway: The joint acceleration of a positive and a negative mass in GR (Bondi 1957).
/ Shiab operator: In GU, an algebraic operator used to form an Einstein-like contraction of gauge curvature.
/ Sound horizon: The distance sound could travel in the early plasma before recombination.
/ Spinor: A field that changes sign under a rotation by 360°; describes fermions.
/ Standard candle: An object of known luminosity, used to measure distances.
/ Weak lensing: Small, coherent distortions of background galaxy shapes by intervening mass.
]

= Answers to selected exercises

*Chapter 5.* (1) $T approx 7.5 times 10^8$ K, $k T approx 0.064$ MeV. (2) $Y_p = 1\/3$. (3) $theta approx 145\/14000 approx 0.0104$ rad $approx 0.6°$, giving the acoustic scale $ell_A = pi \/ theta approx 300$. The first peak lies at $ell_1 approx 0.73 ell_A approx 220$: the shift comes from the driving of the oscillations by the decaying potentials and from projection effects, which a full Boltzmann calculation includes.

*Chapter 6.* (1) $M = v^2 r \/ G approx 2 times 10^(41)$ kg $approx 10^(11) M_⊙$. (3) $M approx 4.6 times 10^(45)$ kg $approx 2 times 10^(15) M_⊙$.

*Chapter 7.* (1) Acceleration requires $w < -1\/3$. (2) $q_0 = 0.155 - 0.69 = -0.535$; transition at $z approx 0.65$. (3) With $rho = ħ c k_"max"^4 \/ (16 pi^2)$ and $k_"max" = 1 "TeV" \/ (ħ c) approx 5 times 10^(18)$ m⁻¹, $rho approx 10^(47)$ J/m³, about $10^(56)$ times $rho_Lambda c^2$. (4) Janus: $H(2)\/H_0 = sqrt(-0.174 times 27 + 1.174 times 9) approx 2.42$; ΛCDM: $approx 3.01$, 20% higher. Cosmic chronometers and Lyman-$alpha$ BAO measure $H(z)$ at these redshifts.

*Chapter 8.* (1) $5.64 \/ 1.15 approx 4.9 sigma$. (3) About 0.5 Gyr.

*Chapter 9.* (1) The positive mass is pushed away, the negative mass pulled after it with the same acceleration $G m \/ r^2$. The separation stays constant.

*Chapter 10.* (2) In both cases the test mass is repelled with acceleration $G M \/ r^2$. (4) $sinh^2 u_0 = 1\/(2 |q_0|) = 5.75$, $u_0 approx 1.60$, and $1 + z_"min" = cosh^2 u_0 approx 6.75$, so $z_"min" approx 5.75$.

*Chapter 11.* (1) Janus: $d_L approx 1.60 c\/H_0 approx 6.84$ Gpc, about 4% more than ΛCDM. (2) $Omega_k = 1.174$, $R_c approx 0.92 c\/H_0 approx 3.95$ Gpc for $H_0 = 70$: slightly smaller than the Hubble radius. (3) Both give negative convergence (demagnification). In ΛCDM the density contrast is $-0.8 times 0.3 rho_"crit" = -0.24 rho_"crit"$. In Janus the negative mass alone gives $-0.5 rho_"crit"$, and more if the void is also emptied of positive matter: at least twice the ΛCDM effect. The sign does not discriminate; the amplitude does. (5) $sinh u_0 = 2.397$, $cosh u_0 = 2.597$, $u_0 = 1.608$, $tanh u_0 = 0.923$: $H_0 t_0 = 0.923 times (1.608 + 6.226) \/ 6.747 approx 1.07$.

*Chapter 13.* (1) 10. (4) 4, 32, 128.

*Chapter 14.* (1) $"GL"(4)$ has dimension 16, $"O"(4)$ dimension 6: $16 - 6 = 10$. (5) The $(2, 16)$ part has 32 complex components: one generation of left-handed Weyl fermions. The $(2', overline(16))$ part is right-handed in the conjugate representation, which is equivalent by charge conjugation to another left-handed 16. How many generations this represents depends on a reality condition. If the two pieces are independent, the 64 contains two generations. If a Majorana-type condition relates them (possible in signature $(7, 7)$), the second piece is just the antiparticles of the first and the 64 contains one generation. Which applies is one of the details the GU draft does not settle explicitly.

*Chapter 15.* (3) $dim "U"(128) = 128^2 = 16384 = 2^(14) = dim Lambda^bullet (RR^(14))$.

= Fitting supernovae yourself <app-snfit>

The supernova fit is the only quantitative test of the Janus model so far (chapters 11 and 12), and it used the JLA sample of 2014. This appendix repeats it with the Pantheon+ sample (Brout et al. 2022), which is public, and shows how to do it in a few dozen lines of Python. The analysis is deliberately simple, so that the reader can check and extend every step.

== Data

The Pantheon+ data release is on GitHub, in the repository `PantheonPlusSH0ES/DataRelease`. The folder `Pantheon+_Data/4_DISTANCES_AND_COVAR/` contains two files:

- `Pantheon+SH0ES.dat`: one line per light curve (1,701 lines), with the redshift `zHD` (corrected to the CMB frame and for peculiar velocities), the standardised apparent magnitude `m_b_corr`, its diagonal error, and a flag `IS_CALIBRATOR` marking the supernovae in galaxies with Cepheid distances.
- `Pantheon+SH0ES_STAT+SYS.cov`: the full $1701 times 1701$ covariance matrix, statistical and systematic.

We keep the 1,580 light curves with $z > 0.01$ that are not calibrators. Below $z = 0.01$, peculiar velocities dominate the redshift.

== Method

For each model, the predicted distance modulus is $mu = 5 log_10 (d_L \/ (c\/H_0)) + "const"$, where the constant combines $H_0$ and the absolute magnitude $M$. Because neither is known independently from supernovae alone, the constant is fitted together with the model parameter. Minimising $chi^2 = r^T C^(-1) r$ over a constant offset of the residuals $r$ can be done exactly, which leaves one free parameter per model:

- flat ΛCDM, with $d_L$ from @dl and $E(z) = sqrt(Omega_m (1+z)^3 + 1 - Omega_m)$, parameter $Omega_m$;
- Janus, with $d_L$ from the Mattig formula (@mattig), parameter $q_0$. The formula requires $1 + 2 q_0 z > 0$ for every supernova, which here means $q_0 > -0.221$.

== The program

The program is `snfit.py` in the source folder:

#text(size: 8pt, raw(read("../snfit.py"), lang: "python", block: true))

== Results

#tbl(
  (auto, auto, auto, auto),
  [*Errors*], [*Model*], [*Best fit*], [$chi^2$],
  [diagonal], [ΛCDM], [$Omega_m = 0.349$], [694.1],
  [diagonal], [Janus], [$q_0 = -0.034$], [726.6],
  [full cov.], [ΛCDM], [$Omega_m = 0.332$], [1387.1],
  [full cov.], [Janus], [$q_0 = -0.021$], [1434.7],
)

There are 1,578 degrees of freedom in each case. The ΛCDM result agrees with the published Pantheon+ value, $Omega_m = 0.334 plus.minus 0.018$, which checks the program. With the full covariance matrix, Janus fits worse by $Delta chi^2 approx 48$ with the same number of parameters. For nested models this would correspond to a preference of about 7σ; for non-nested models the number has no exact probabilistic meaning, but differences of this size are conventionally regarded as decisive. The best-fit $q_0$ has moved from $-0.087$ (JLA) to about $-0.02$: the solution is pushed toward a coasting universe, with very little acceleration.

The diagonal $chi^2$ values are much smaller than the number of degrees of freedom because the diagonal errors include contributions that are correlated between supernovae. Only the full-covariance values should be compared with the number of degrees of freedom.

== What this analysis leaves out

- *Standardisation.* The magnitudes `m_b_corr` were standardised by the Pantheon+ team. Their bias corrections are computed with simulations that assume a fiducial cosmology close to ΛCDM, and the nuisance parameters $alpha$ and $beta$ were not refitted for Janus. This is the same objection that chapter 11 raised against the 2018 Janus fit, now in the other direction. Its size is probably smaller than $Delta chi^2 approx 48$, but this has not been checked here.
- *Duplicates.* Some supernovae were observed by several surveys and appear more than once; the covariance matrix accounts for this, the diagonal fit does not.
- *Other data.* Supernovae measure only the shape of $d_L(z)$. BAO and the CMB, which test the same solution at other redshifts (chapter 11), are not used.

The fair conclusion is that the 2018 Janus fit does not obviously carry over to current supernova data, and that a careful analysis, with nuisance parameters refitted for each model, would be a useful contribution, whoever carries it out.

#exercises[
+ Download the two files and run the program, first without and then with the covariance file. Check that you obtain the values in the table.
+ Restrict the sample to $z < 1$. Does Janus still fit worse? What does this say about which supernovae carry the information?
+ Add a third model, the empty (Milne) universe $d_L = z(1 + z\/2)$, which has no free parameter. How does its $chi^2$ compare?
+ Fit the Janus model with $q_0$ fixed at $-0.087$. How much worse is it than with $q_0$ free?
]

= Reproducing this tutorial

All figures were computed for this tutorial; none contains observational data points. The source files are in the `cosmology/` folder next to this PDF:

- `main.typ`, `lib.typ` and `chapters/*.typ`: the text, in the Typst typesetting language.
- `figures.py`: generates every figure in `figs/` with matplotlib, numpy and scipy. The CMB spectra are computed with the CAMB Boltzmann code (Lewis, Challinor and Lasenby 2000) for the Planck 2018 parameters.
- `build.py`: regenerates the figures and compiles the PDF.
- `snfit.py`: the supernova fit of @app-snfit. It needs the Pantheon+ files, which are not included.

To rebuild, with the `uv` package manager:

```
cd cosmology
uv run --no-project --with typst --with matplotlib \
  --with numpy --with scipy --with camb python -I build.py
```

Add `--no-figs` to skip regenerating the figures. The Janus curves use the exact dust solution of chapter 10 with $q_0 = -0.087$; the numbers quoted in chapters 7 and 11 (magnitude differences, the Alcock–Paczynski ratio, $H(z)$) follow from the same solution with flat ΛCDM at $Omega_m = 0.3$–$0.31$ for comparison.
