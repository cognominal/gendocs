#import "../lib.typ": *

= Janus: the field equations

This chapter presents the mathematical core of the Janus model: two metrics, two families of geodesics, and a pair of coupled field equations. The equations changed several times between 2014 and 2024, partly in response to criticism, and the changes are part of the scientific story. We derive the Newtonian limit, which is where the interaction laws of chapter 9 come from, and the cosmological solution used to fit supernovae.

== Setup: one manifold, two metrics

Janus describes the universe as a single four-dimensional manifold $M$ carrying two metrics:

- $g_(mu nu)$, whose geodesics are followed by positive-mass particles and positive-energy photons (our matter, our light);
- $overline(g)_(mu nu)$, whose geodesics are followed by negative-mass particles and negative-energy photons.

Each metric has its own Christoffel symbols, Ricci tensor and Einstein tensor, written $G_(mu nu)$ and $overline(G)_(mu nu)$. Each population has its own energy–momentum tensor, $T_(mu nu)$ and $overline(T)_(mu nu)$. Since negative-energy photons follow $overline(g)$ and do not interact with our instruments, the negative sector is invisible: it is detectable only through its gravity.

#keyidea[In general relativity, matter tells spacetime how to curve, and spacetime tells matter how to move. In Janus there are two "spacetimes" on the same manifold. Each population moves along the geodesics of its own metric, but *each metric is curved by both populations*. That cross-coupling is what makes positive and negative masses push each other apart.]

== The 2014–2018 equations

In the form used in the 2018 supernova paper (d'Agostini and Petit, _Astrophysics and Space Science_ 363:139), the field equations read

$ R_(mu nu) - 1/2 R g_(mu nu) &= chi [T_(mu nu) + (overline(a)^3 / a^3) overline(T)_(mu nu)] , $ <janus2018a>
$ overline(R)_(mu nu) - 1/2 overline(R) overline(g)_(mu nu) &= -chi [overline(T)_(mu nu) + (a^3 / overline(a)^3) T_(mu nu)] , $ <janus2018b>

where $chi = 8 pi G \/ c^4$ is Einstein's constant and $a$, $overline(a)$ are the scale factors of the two sectors. The factors $(overline(a)\/a)^3$ are ratios of volume elements: they translate densities measured in one sector's units into the other's. Notice the overall minus sign in the second equation: it is the origin of the negative-negative attraction.

These equations are written for cosmology, where the scale factors are defined. They do not by themselves say what happens in a galaxy, where there is no scale factor. A general, covariant version needs the ratio of volume elements to be defined at every point: this is what the 2024 version does.

== The 2024 equations and their action

Petit, Margnat and Zejli (_EPJ C_ 84:1226, 2024) start from a "two-layer" action

$ A = integral (1/(2 chi) R + S + hat(S)) sqrt(|g|) dif^4 x + integral (kappa/(2 overline(chi)) overline(R) + overline(S) + hat(overline(S))) sqrt(|overline(g)|) dif^4 x , $ <janusaction>

where $R$, $overline(R)$ are the two Ricci scalars, $S$ and $overline(S)$ are the matter Lagrangians of the two populations, and $hat(S)$, $hat(overline(S))$ are _interaction terms_. Varying with respect to both metrics and choosing $kappa = -1$, which the authors state is needed to obtain the desired Newtonian interaction laws, gives

$ R_(mu nu) - 1/2 R g_(mu nu) &= chi (T_(mu nu) + sqrt(|overline(g)| / |g|) hat(T)_(mu nu)) , $ <janus2024a>
$ overline(R)_(mu nu) - 1/2 overline(R) overline(g)_(mu nu) &= -overline(chi) (overline(T)_(mu nu) + sqrt(|g| / |overline(g)|) hat(overline(T))_(mu nu)) . $ <janus2024b>

Here $hat(T)_(mu nu)$ is the _interaction tensor_: the way the negative population acts as a source for the positive metric. Similarly $hat(overline(T))_(mu nu)$ is how the positive population acts as a source for $overline(g)$. The ratio of determinants $sqrt(|overline(g)|\/|g|)$ is the general version of $(overline(a)\/a)^3$: for two FLRW metrics with a common time coordinate, $sqrt(|overline(g)|\/|g|) = (overline(a)\/a)^3$, and @janus2024a reduces to @janus2018a.

#caution[The interaction terms $hat(S)$ and $hat(overline(S))$ are not given as explicit functions of the two metrics and of the matter fields. The paper *defines* the interaction tensors as their variations with respect to the other metric, and then chooses the form of $hat(T)$ and $hat(overline(T))$ case by case (dust in cosmology, a perfect fluid near a negative-mass concentration) so as to obtain the intended behaviour. The authors write that they are under no obligation to give the general form of the interaction tensor, which they expect to be fixed by the Bianchi identities, and that someone may provide it one day. Without an explicit action, it is not possible to check the usual requirements of a field theory: the number of degrees of freedom, the absence of ghosts, the stability of perturbations. Chapter 12 returns to this point.]

== Newtonian limit

Take the 2024 equations for slowly moving dust in weak fields. For dust, only the time–time components matter. In the Newtonian approximation the authors set

$ T_(00) = rho c^2 > 0, quad hat(T)_(00) = overline(rho) overline(c)^2 < 0, quad overline(T)_(00) = overline(rho) overline(c)^2 < 0, quad hat(overline(T))_(00) = rho c^2 > 0 , $ <janusdust>

with $overline(rho) < 0$ the (negative) density of the negative population. In other words, each population acts on the other metric with the same density it has in its own sector. They also take $sqrt(|overline(g)|\/|g|) approx 1$ and set $overline(c) = c$ for the present epoch.

#example[*Deriving the Janus interaction laws.* Write each metric in the weak-field form of chapter 2, $g_(00) approx 1 + 2 Phi \/ c^2$ and $overline(g)_(00) approx 1 + 2 overline(Phi) \/ c^2$. Just as in general relativity, the time–time component of each field equation becomes a Poisson equation:

$ nabla^2 Phi = 4 pi G (rho + overline(rho)) , quad quad nabla^2 overline(Phi) = -4 pi G (overline(rho) + rho) = 4 pi G (|overline(rho)| - rho) . $

Positive test masses follow geodesics of $g$, so $dot.double(bold(x)) = -nabla Phi$. Negative test masses follow geodesics of $overline(g)$, so $dot.double(bold(x)) = -nabla overline(Phi)$. Neither equation contains the test mass itself: it is the choice of metric that differs. Reading off the sources:

- For a positive test mass, positive $rho$ is an attractive source of $Phi$; negative $overline(rho)$ contributes with opposite sign and repels.
- For a negative test mass, $|overline(rho)|$ is an attractive source of $overline(Phi)$; positive $rho$ repels.

So like masses attract and unlike masses repel, the pattern of @fig-forces. Since $overline(Phi) = -Phi$, the force on a negative mass from a positive one is exactly opposite to the force on the positive mass from the negative one: action equals reaction, and Bondi's runaway is gone.]

This derivation shows the logic of the construction: the signs in the field equations were *chosen* to produce the desired forces. The deeper question is whether such a choice can be made consistently beyond the Newtonian limit.

#keyidea[In regions where one population is absent, the corresponding equation becomes Einstein's equation. Since, according to Janus, positive and negative masses repel and so separate, the negative density near the Sun should be negligible, and the solar-system tests of general relativity (chapter 2) are satisfied automatically. This is an attractive feature of the model, provided the separation is complete enough.]

== The Bianchi identities

Each Einstein tensor satisfies the Bianchi identity (chapter 2), with the covariant derivative of its own metric:

$ nabla_mu G^(mu nu) = 0 , quad quad overline(nabla)_mu overline(G)^(mu nu) = 0 . $

Applied to @janus2024a this requires

$ nabla_mu (T^(mu nu) + sqrt(|overline(g)|\/|g|) hat(T)^(mu nu)) = 0 . $ <janusbianchi>

Positive matter moves along the geodesics of $g$, which, as in general relativity, means $nabla_mu T^(mu nu) = 0$ on its own. So @janusbianchi requires, separately,

$ nabla_mu (sqrt(|overline(g)|\/|g|) hat(T)^(mu nu)) = 0 : $ <janusconstraint>

the negative population, *as seen through the positive metric's derivative*, must also be conserved. But the negative population moves along the geodesics of $overline(g)$, not $g$, and there is no reason in general for its source term to be conserved with respect to $g$. The second field equation gives a mirror condition. These conditions are additional equations that the two metrics and the matter must satisfy, beyond the field equations themselves. In a generic situation they may have no solution, or only very restricted ones.

This is the heart of the criticism made by Thibault Damour in 2019, of an earlier version of the equations, and of the more recent remarks by Luminet (chapter 12). The Janus authors' response has been to show that the conditions *can* be satisfied in particular cases:

- *Homogeneous cosmology.* For two FLRW metrics filled with dust, @janusconstraint becomes a single condition (see below), which is satisfied.
- *Stationary, spherically symmetric, weak fields.* The authors show that the conditions are satisfied approximately, in the limit where fields are weak and velocities small.

Whether they hold in general, for example for an evolving inhomogeneous distribution, for gravitational waves, or for strong fields, has not been demonstrated.

== The cosmological solution

Take both metrics to be of FLRW form with a common time coordinate and both populations to be pressureless dust. The Bianchi conditions then reduce to a single conservation law:

$ rho c^2 a^3 + overline(rho) overline(c)^2 overline(a)^3 = E = "const" . $ <janusenergy>

$E$ is the total energy of the two populations within a comoving volume, positive contributions from ordinary matter and negative ones from negative matter. The first Friedmann equation for $g$ then sees an effective density $E \/ (c^2 a^3)$:

$ dot(a)^2 = (8 pi G)/(3 c^2) E/a - k c^2 , $ <janusfried>

and the acceleration equation becomes

$ a^2 dot.double(a) = -(4 pi G)/(3 c^2) E . $ <janusacc>

If $E < 0$, meaning the negative population dominates, then $dot.double(a) > 0$: *the positive sector accelerates*. Simultaneously the negative sector decelerates. This is the Janus explanation of cosmic acceleration, with no cosmological constant. With $E < 0$, @janusfried has solutions only if $k = -1$: the spatial sections of the positive sector are open (negatively curved).

#example[*The exact solution.* Set $alpha^2 = -(8 pi G)\/(3 c^4) E > 0$ (a length). With $k = -1$, @janusfried becomes $dot(a)^2 = c^2 (1 - alpha^2 \/ a)$. Substitute $a = alpha^2 cosh^2 u$:

$ dot(a) = 2 alpha^2 cosh u sinh u thin dot(u) = c tanh u quad => quad dif t = (2 alpha^2)/c cosh^2 u dif u , $

which integrates to

$ a(u) = alpha^2 cosh^2 u, quad quad t(u) = alpha^2 / c (1 + 1/2 sinh 2 u + u) - alpha^2 / c , $

the solution used by d'Agostini and Petit (2018), up to the choice of time origin. The scale factor has a minimum $a = alpha^2$ at $u = 0$, as found in chapter 4. Its deceleration parameter is $q = -1 \/ (2 sinh^2 u)$, negative at all times, and tends to zero as $u -> infinity$.]

#exercises[
+ Show that for two flat FLRW metrics $g = "diag"(1, -a^2, -a^2, -a^2)$ and $overline(g) = "diag"(1, -overline(a)^2, -overline(a)^2, -overline(a)^2)$ with a common time coordinate, $sqrt(|overline(g)| \/ |g|) = (overline(a)\/a)^3$.
+ From the weak-field Poisson equations of this chapter, find the acceleration of a positive test mass at distance $r$ from a point of negative mass $-M$. Then find the acceleration of a negative test mass at distance $r$ from a positive mass $M$.
+ Verify @janusacc from @janusfried by differentiating with respect to time.
+ Show that with $a = alpha^2 cosh^2 u$, $q = -a dot.double(a) \/ dot(a)^2 = -1\/(2 sinh^2 u)$. What is $u$ today if $q_0 = -0.087$? Deduce the redshift of the minimum, $1 + z = cosh^2 u_0$.
+ Explain in your own words why the Bianchi identity for $g$ forces a condition on the negative-mass sector.
]
