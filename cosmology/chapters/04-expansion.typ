#import "../lib.typ": *

= The expanding universe

This chapter builds the mathematical skeleton shared by ΛCDM and by Janus: a homogeneous universe whose size grows according to the Friedmann equations. By the end we will be able to compute the distance to a supernova in any such model, which is exactly the calculation behind the Janus model's main observational claim.

== The cosmological principle

On scales larger than about 100 Mpc the universe looks the same everywhere (_homogeneous_) and in every direction (_isotropic_). This is the _cosmological principle_. It is supported by the near-perfect uniformity of the cosmic microwave background (uniform to one part in 100,000) and by galaxy surveys that show the clumpiness of galaxies averaging out on large scales.

Homogeneity and isotropy are powerful constraints. They mean the geometry of space at a given cosmic time can only be one of three kinds: flat, positively curved like a sphere, or negatively curved like a saddle; and the only thing that can change with time is the overall _scale_.

== The FLRW metric

The most general metric with these symmetries is the Friedmann–Lemaître–Robertson–Walker (FLRW) metric:

$ dif s^2 = -c^2 dif t^2 + a(t)^2 [ (dif r^2) / (1 - k r^2) + r^2 (dif theta^2 + sin^2 theta dif phi^2) ] . $ <flrw>

Here $t$ is _cosmic time_, the time measured by observers at rest relative to the average matter; $r, theta, phi$ are _comoving_ coordinates, which stay fixed for a galaxy carried along by the expansion; $k = 0, +1, -1$ for flat, spherical and hyperbolic space; and $a(t)$ is the _scale factor_. By convention $a = 1$ today.

The physical distance between two galaxies at fixed comoving separation $chi$ is $d = a(t) chi$. As $a$ grows, every distance grows in proportion. There is no centre: every observer sees every other galaxy receding.

== Redshift

Light travelling through an expanding universe is stretched with it. A wave emitted with wavelength $lambda_"em"$ when the scale factor was $a_"em"$ arrives today with wavelength $lambda_"obs" = lambda_"em" \/ a_"em"$. Astronomers measure this as the _redshift_ $z$:

$ 1 + z = lambda_"obs" / lambda_"em" = 1 / a_"em" . $ <redshift>

Redshift is the direct observable. A galaxy at $z = 1$ emitted its light when the universe was half its present size. The CMB was released at $z approx 1090$.

== Hubble's law

Differentiating $d = a chi$ with respect to time gives the recession velocity $v = dot(a) chi = (dot(a)\/a) d$. Define the _Hubble parameter_

$ H(t) = dot(a) / a . $ <hubble>

Then $v = H d$: recession speed is proportional to distance. Today's value $H_0$ is the _Hubble constant_. Georges Lemaître derived this relation from general relativity in 1927 and estimated $H_0$ from published data; Edwin Hubble established it observationally in 1929. Today $H_0$ is measured at around 67–73 km/s/Mpc, and the disagreement between methods is the "Hubble tension" of chapter 8.

The _Hubble time_ $1\/H_0$ sets the basic time scale. For $H_0 = 67.4$ km/s/Mpc, $1\/H_0 approx 14.5$ billion years.

== The Friedmann equations

How does $a(t)$ evolve? Inserting the FLRW metric @flrw and a perfect fluid of density $rho$ and pressure $p$ into Einstein's equations @einstein gives two equations, found by Alexander Friedmann in 1922:

$ H^2 = ((dot(a)) / a)^2 = (8 pi G) / 3 rho - (k c^2) / a^2 + (Lambda c^2) / 3 , $ <friedmann1>

$ (dot.double(a)) / a = - (4 pi G) / 3 (rho + (3 p) / c^2) + (Lambda c^2) / 3 . $ <friedmann2>

Combining them gives the _fluid equation_, which is just energy conservation, $nabla^mu T_(mu nu) = 0$, for the expanding fluid:

$ dot(rho) + 3 H (rho + p / c^2) = 0 . $ <fluid>

#example[*A Newtonian derivation of the first Friedmann equation.* Consider a ball of radius $R = a chi$ inside a uniform medium of density $rho$. A particle on its surface has kinetic energy $1/2 m dot(R)^2$ and potential energy $- G M m \/ R$ with $M = 4/3 pi R^3 rho$. Energy conservation gives
$ 1/2 dot(R)^2 - (4 pi G) / 3 rho R^2 = "const" . $
Divide by $R^2 \/ 2$ and write $R = a chi$:
$ ((dot(a)) / a)^2 = (8 pi G) / 3 rho + (2 "const") / (chi^2 a^2) . $
This is @friedmann1 with $Lambda = 0$, the constant playing the role of $-k c^2$. A positive "energy" (unbound universe) corresponds to negative curvature. The Newtonian argument gets the right answer for pressureless matter, but misses the gravitational effect of pressure, which only general relativity provides.]

=== Equations of state

To solve the equations we need to know how pressure depends on density. For the fluids of cosmology, $p = w rho c^2$ with a constant $w$:

#tbl(
  (auto, auto, auto, auto),
  [*Component*], [*$w$*], [*$rho$ scales as*], [*$a(t)$ when it dominates*],
  [matter (dust)], [$0$], [$a^(-3)$], [$t^(2\/3)$],
  [radiation], [$1\/3$], [$a^(-4)$], [$t^(1\/2)$],
  [cosmological constant], [$-1$], [constant], [$e^(H t)$],
  [curvature (effective)], [$-1\/3$], [$a^(-2)$], [$t$],
)

The scalings follow from @fluid: inserting $p = w rho c^2$ gives $rho prop a^(-3(1+w))$. Matter dilutes as volume grows. Radiation dilutes faster because each photon is also redshifted. A cosmological constant does not dilute at all: it is a property of space itself, and more space means more of it.

The consequence is a fixed sequence of eras. Early on, radiation dominates. Then matter takes over, at the _matter–radiation equality_ around $z approx 3400$. Finally the cosmological constant takes over, which happened at $z approx 0.3$, about 3.5 billion years ago. @fig-densities shows this sequence.

#figure(
  image("../figs/densities.svg", width: 88%),
  caption: [Fractions of the total density in radiation, matter and Λ as functions of the scale factor, for Planck 2018 parameters. Computed from the scalings in the table above.],
) <fig-densities>

== Density parameters

It is convenient to measure every density relative to the _critical density_, the density that makes space flat ($k = 0$) when $Lambda = 0$:

$ rho_"crit" = (3 H^2) / (8 pi G) approx 8.5 times 10^(-27) " kg/m"^3 quad "(today)". $ <rhocrit>

Define $Omega_m = rho_m \/ rho_"crit"$ for matter, $Omega_r$ for radiation, $Omega_Lambda = Lambda c^2 \/ (3 H_0^2)$ and $Omega_k = -k c^2 \/ (a_0 H_0)^2$. Then the first Friedmann equation, evaluated today, becomes the simple sum rule

$ Omega_m + Omega_r + Omega_Lambda + Omega_k = 1 . $ <sumrule>

And at any redshift,

$ H(z)^2 = H_0^2 [ Omega_r (1+z)^4 + Omega_m (1+z)^3 + Omega_k (1+z)^2 + Omega_Lambda ] equiv H_0^2 E(z)^2 . $ <Ez>

This function $E(z)$ contains everything about the expansion history. Planck 2018 gives $Omega_m approx 0.315$, $Omega_Lambda approx 0.685$, $Omega_r approx 9 times 10^(-5)$, $|Omega_k| < 0.002$.

== The deceleration parameter

Expand $a(t)$ around today:

$ a(t) approx 1 + H_0 (t - t_0) - 1/2 q_0 H_0^2 (t - t_0)^2 + dots.h $

The coefficient $q_0 = - dot.double(a) a \/ dot(a)^2$ evaluated today is the _deceleration parameter_. The sign convention dates from the 1960s, when everyone expected gravity to slow the expansion; a positive $q_0$ means deceleration. From @friedmann2,

$ q_0 = Omega_m / 2 + Omega_r - Omega_Lambda . $ <q0>

For ΛCDM, $q_0 approx 0.158 - 0.685 approx -0.53$: the expansion is accelerating.

#keyidea[In ΛCDM the acceleration comes from $Omega_Lambda > 0$, a positive energy density with negative pressure. In Janus there is no $Lambda$; instead the matter that drives the expansion of our sector has *negative* effective density. A pressureless universe with total density parameter $Omega < 0$ has $q_0 = Omega \/ 2 < 0$, and so accelerates. That is the core of the Janus explanation of cosmic acceleration.]

== Solving for $a(t)$

@fig-scale shows $a(t)$ for several models, obtained by integrating @friedmann1 numerically. Each curve passes through $a = 1$ today with the same slope $H_0$; they differ in their curvature.

#figure(
  image("../figs/scale_factor.svg", width: 90%),
  caption: [The scale factor against time for ΛCDM, a matter-only flat universe (Einstein–de Sitter), an empty universe (Milne), and a pressureless open universe with negative total density $Omega = -0.174$, the value that corresponds to the Janus fit $q_0 = -0.087$. All curves share the same $H_0$ today. The first three were integrated numerically from the Friedmann equation; the last uses the exact solution derived in the worked example below, which has a minimum size instead of a Big Bang.],
) <fig-scale>

=== The age of the universe

The age follows from integrating $dif t = dif a \/ dot(a)$:

$ t_0 = integral_0^1 (dif a) / (a H(a)) = 1/H_0 integral_0^infinity (dif z) / ((1+z) E(z)) . $ <age>

For an Einstein–de Sitter universe, $t_0 = 2\/(3 H_0)$, which is about 9.7 billion years for $H_0 = 67.4$ km/s/Mpc. This is _younger than the oldest stars_ (about 12–13 billion years), which was a serious problem for matter-only models in the 1990s. For ΛCDM the integral gives $t_0 approx 0.95\/H_0 approx 13.8$ billion years, comfortably older than the stars. An empty universe gives exactly $1\/H_0$. The age problem was one of the clues, before 1998, that something like Λ was needed.

#example[*A universe of negative-mass dust.* Take a pressureless universe with total density parameter $Omega < 0$ and no Λ. The sum rule @sumrule forces $Omega_k = 1 - Omega > 1$, so space is negatively curved. The first Friedmann equation, with $a_0 = 1$, reads
$ dot(a)^2 = H_0^2 ( (1 - Omega) + Omega / a ) . $
The right-hand side vanishes when $a = a_"min" = -Omega \/ (1 - Omega)$: going back in time, the expansion slows to a stop at a finite, non-zero size. There is no Big Bang singularity in this model. One can check by substitution that the exact solution is
$ a = a_"min" cosh^2 u , quad t = a_"min" / (H_0 sqrt(1 - Omega)) (u + 1/2 sinh 2 u) , $
up to a constant shift of $t$. Written in Petit and d'Agostini's notation, $a = alpha^2 cosh^2 u$, this is the form that appears in the Janus papers.

For $Omega = -0.174$ (the Janus supernova fit), $a_"min" = 0.148$, reached at redshift $z = 1\/(2 |q_0|) approx 5.7$ about $1.07\/H_0 approx 15.5$ billion years ago. This is the same redshift at which the Mattig formula below stops working. So the simple model used to fit supernovae *cannot describe the early universe*: the cosmic microwave background at $z approx 1090$ and nucleosynthesis lie far beyond its range. Janus needs a different physical regime at early times, and its authors propose one (chapter 11). Any test of Janus against early-universe data is therefore a test of that extra regime, not of the supernova fit.]

== Distances

In an expanding universe "distance" can mean several things, because the universe changes while light travels. Three definitions matter.

*Comoving distance.* Light travels along $dif s = 0$, so in flat space $c dif t = a dif chi$. The comoving distance to an object at redshift $z$ is

$ chi(z) = c / H_0 integral_0^z (dif z') / (E(z')) . $ <comoving>

*Luminosity distance.* An object of known luminosity $L$ (a "standard candle") is observed with flux $F$. Define $d_L$ by $F = L \/ (4 pi d_L^2)$. In flat space,

$ d_L = (1 + z) chi(z) . $ <dl>

The factor $(1+z)$ appears because photons arrive redshifted (each carries less energy) and more slowly (time is stretched). In curved space $chi$ is replaced by $sinh$ or $sin$ of it, depending on the sign of curvature.

*Angular-diameter distance.* An object of known size $D$ (a "standard ruler") subtends an angle $theta$. Define $d_A = D \/ theta$. Then $d_A = chi \/ (1+z)$ in flat space, and in general $d_L = (1+z)^2 d_A$. This relation holds in _any_ metric theory in which photons travel on null geodesics and their number is conserved; testing it is a way to probe new physics.

Astronomers express luminosity distance through the _distance modulus_, a logarithmic measure:

$ mu = m - M = 5 log_(10) (d_L / "Mpc") + 25 , $ <distmod>

where $m$ is the apparent magnitude and $M$ the absolute magnitude.

== The Mattig formula

For a universe containing only pressureless matter (no Λ, no radiation), with total density parameter $Omega = 2 q_0$, the luminosity distance integral can be done exactly. The result, found by W. Mattig in 1958, is

$ d_L = c / (H_0 q_0^2) [ q_0 z + (q_0 - 1)(sqrt(1 + 2 q_0 z) - 1) ] . $ <mattig>

An algebraically equivalent form, which behaves better numerically as $q_0 -> 0$, is

$ (H_0 d_L) / c = z + (z^2 (1 - q_0)) / (1 + q_0 z + sqrt(1 + 2 q_0 z)) . $ <mattig2>

For small $z$ both reduce to $H_0 d_L \/ c approx z + 1/2 (1 - q_0) z^2$, which shows how supernovae measure $q_0$: at a given redshift, a more negative $q_0$ (more acceleration) puts the source farther away and makes it fainter.

#keyidea[The Mattig formula is usually applied with $q_0 > 0$ (positive matter density). Nothing in its derivation requires that. With $q_0 < 0$ it describes a pressureless universe dominated by *negative* mass, and this is exactly the formula the Janus model uses to fit type Ia supernovae (chapter 11). The square root remains real for $z < 1\/(2|q_0|)$, which for $q_0 = -0.087$ means $z < 5.7$, beyond all supernova data.]

@fig-hubble compares the predicted distance moduli of the models.

#figure(
  image("../figs/hubble_diagram.svg", width: 90%),
  caption: [Top: distance modulus against redshift for ΛCDM, the Janus fit (Mattig formula with $q_0 = -0.087$), Einstein–de Sitter and the empty Milne universe. Bottom: the same curves relative to the empty universe. These are model curves computed from @Ez and @mattig2, not data. The Janus and ΛCDM curves are close out to $z approx 1$, which is why supernovae alone struggle to separate them; they diverge at higher redshift.],
) <fig-hubble>

#exercises[
+ Derive $rho prop a^(-3(1+w))$ from the fluid equation @fluid with $p = w rho c^2$.
+ Solve the first Friedmann equation for a flat universe containing only matter, and show that $a prop t^(2\/3)$ and $t_0 = 2\/(3 H_0)$.
+ Show that the first terms of the Mattig formula @mattig2 for small $z$ are $z + 1/2(1-q_0) z^2$.
+ Compute $q_0$ for $Omega_m = 0.3$, $Omega_Lambda = 0.7$, and for $Omega_m = 1$, $Omega_Lambda = 0$.
+ (Python) Integrate @age numerically for Planck 2018 parameters and find the age in billions of years.
+ At what redshift does the Janus fit's Mattig formula break down (square root of a negative number)? What does that mean physically?
]
