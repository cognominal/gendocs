#import "../lib.typ": *

= Gravity: from Newton to Einstein

Both cosmological models in this tutorial, ΛCDM and Janus, are built on general relativity. Janus modifies it by adding a second geometry, and Geometric Unity tries to derive it from something deeper. So we need a working understanding of how general relativity is put together, and in particular of one mathematical fact, the _Bianchi identity_, that sits at the centre of the main criticism of Janus.

== Newtonian gravity

Newton's law says that two masses $m_1$ and $m_2$ a distance $r$ apart attract each other with a force

$ F = G (m_1 m_2) / r^2 , $ <newton>

where $G = 6.674 times 10^(-11)$ N m#super[2] kg#super[−2]. A more useful form, for continuous matter, uses the _gravitational potential_ $Phi$. The acceleration of any body is $arrow(g) = - nabla Phi$, and the potential is determined by the mass density $rho$ through Poisson's equation

$ nabla^2 Phi = 4 pi G rho . $ <poisson>

Two features of Newtonian gravity matter for what follows.

*Mass plays three roles.* The word "mass" appears in three places: the _inertial_ mass $m_i$ in $F = m_i a$, the _passive gravitational_ mass that feels a gravitational field, and the _active gravitational_ mass that creates one. In Newton's theory all three are equal. Experiments confirm the equality of inertial and passive mass to better than one part in $10^(15)$ (the MICROSCOPE satellite, 2022). The equality of active and passive mass follows from Newton's third law: if body 1 pulls body 2 with some force, body 2 pulls body 1 with an equal and opposite force.

*All masses are positive.* Gravity is always attractive. This is why gravity, though by far the weakest force between two protons, dominates the universe on large scales: electric charges come in two signs and cancel out in bulk, but masses do not.

#aside[If negative masses existed in Newtonian gravity, with all three masses negative, something strange would happen. A negative mass would be _repelled_ by a positive mass's gravitational field (it has negative passive mass) but would _accelerate toward_ the force it feels in the opposite direction (it has negative inertial mass). The two signs cancel: a negative mass falls _toward_ a positive one, while the positive mass is pushed _away_ from the negative one. The pair chases itself forever, accelerating without limit. This "runaway motion" was analysed by Hermann Bondi in 1957 and is the main reason negative mass was long considered unphysical. Chapter 9 explains how Janus avoids it.]

== Special relativity and spacetime

In 1905 Einstein showed that space and time are not separate. Observers moving relative to each other disagree about lengths and durations, but they all agree on one quantity, the _spacetime interval_ between two events:

$ dif s^2 = -c^2 dif t^2 + dif x^2 + dif y^2 + dif z^2 . $ <minkowski>

We can write this compactly as $dif s^2 = eta_(mu nu) dif x^mu dif x^nu$, where $x^0 = c t$, $x^1 = x$, $x^2 = y$, $x^3 = z$, and $eta_(mu nu)$ is the diagonal matrix with entries $(-1, 1, 1, 1)$. A repeated index, one up and one down, is summed over from 0 to 3 (Einstein's summation convention; see appendix B). The object $eta_(mu nu)$ is the _metric_ of flat spacetime, called the Minkowski metric. The minus sign is what makes time different from space; a metric with one minus sign and three plus signs is called _Lorentzian_.

Two consequences matter here. First, nothing travels faster than light; light moves along paths with $dif s^2 = 0$, called _null_ paths. Second, energy and mass are equivalent, $E = m c^2$, so in relativity all forms of energy, including pressure and kinetic energy, carry weight.

== The equivalence principle

Einstein's next step was to notice that the equality of inertial and gravitational mass is not a coincidence. In a freely falling elevator, everything floats: gravity disappears locally. Conversely, in a rocket accelerating in empty space, everything behaves as if there were gravity. Einstein raised this to a principle: locally, gravity is indistinguishable from acceleration.

The consequence is profound. If every body falls the same way regardless of what it is made of, then falling is a property of spacetime, not of the body. Gravity is not a force at all. It is the curvature of spacetime, and freely falling bodies follow the straightest possible paths, called _geodesics_, through a curved spacetime.

== Curved spacetime

In general relativity the flat metric $eta_(mu nu)$ is replaced by a metric $g_(mu nu)(x)$ that varies from point to point:

$ dif s^2 = g_(mu nu)(x) dif x^mu dif x^nu . $ <metric>

The metric is a symmetric $4 times 4$ matrix at each point, so it has ten independent components. Everything about gravity is encoded in these ten functions.

=== Geodesics

A freely falling particle follows a path $x^mu (tau)$ satisfying the geodesic equation

$ (dif^2 x^mu) / (dif tau^2) + Gamma^mu_(alpha beta) (dif x^alpha) / (dif tau) (dif x^beta) / (dif tau) = 0 , $ <geodesic>

where $tau$ is the time measured by a clock carried with the particle, and the _Christoffel symbols_ are built from derivatives of the metric:

$ Gamma^mu_(alpha beta) = 1/2 g^(mu nu) (partial_alpha g_(nu beta) + partial_beta g_(nu alpha) - partial_nu g_(alpha beta)) . $ <christoffel>

Here $g^(mu nu)$ is the inverse matrix of $g_(mu nu)$ and $partial_alpha$ means $partial \/ partial x^alpha$. In flat spacetime with ordinary coordinates all the $Gamma$ vanish and the particle moves in a straight line at constant speed.

#keyidea[In a theory with *one* metric, every particle, whatever it is made of, follows the geodesics of that metric. In a *bimetric* theory such as Janus, there are two metrics and two families of geodesics. Positive-mass particles follow one, negative-mass particles the other. This is how Janus makes the two kinds of matter behave differently.]

=== Curvature

How do we know whether spacetime is curved, rather than just described in curved coordinates? The test is to carry a vector around a small closed loop, keeping it "as parallel as possible" at each step. In flat space it comes back unchanged. In curved space it comes back rotated, and the amount of rotation per unit area of the loop is measured by the _Riemann curvature tensor_ $R^rho_(sigma mu nu)$, which is built from the Christoffel symbols and their derivatives.

From the Riemann tensor we form two simpler objects by summing over indices:

- the _Ricci tensor_ $R_(mu nu) = R^rho_(mu rho nu)$, which measures how a small ball of freely falling particles changes its volume;
- the _Ricci scalar_ $R = g^(mu nu) R_(mu nu)$, a single number at each point.

== Einstein's field equations

Matter tells spacetime how to curve through Einstein's field equations (1915):

$ G_(mu nu) + Lambda g_(mu nu) = (8 pi G) / c^4 T_(mu nu) , quad "where" quad G_(mu nu) = R_(mu nu) - 1/2 R g_(mu nu) . $ <einstein>

On the left, $G_(mu nu)$ is the _Einstein tensor_, a combination of curvatures, and $Lambda$ is the _cosmological constant_. On the right, $T_(mu nu)$ is the _energy–momentum tensor_ (also called the stress–energy tensor) of matter, which contains its energy density, momentum and pressure. For a perfect fluid with density $rho$ and pressure $p$, at rest,

$ T_(mu nu) = "diag"(rho c^2, p, p, p) . $ <perfectfluid>

Because both sides are symmetric $4 times 4$ matrices, @einstein is ten equations for the ten components of the metric.

=== The Bianchi identity and conservation of energy

Here is the fact that matters most for Janus. The Einstein tensor satisfies, for _any_ metric whatsoever, the identity

$ nabla^mu G_(mu nu) = 0 . $ <bianchi>

This is the (contracted) _Bianchi identity_. The symbol $nabla^mu$ is the _covariant derivative_, the version of the derivative that works in curved spacetime. The identity holds automatically; it is a theorem of geometry, not a law of physics. The metric also satisfies $nabla^mu g_(mu nu) = 0$.

Now apply $nabla^mu$ to both sides of Einstein's equations @einstein. The left side gives zero by the Bianchi identity. So the right side must also give zero:

$ nabla^mu T_(mu nu) = 0 . $ <conservation>

This is the local conservation of energy and momentum. Einstein's equations would be _inconsistent_ if matter did not conserve energy and momentum, because the left side is always divergence-free and the right side would not be.

#keyidea[Field equations of the form "geometry = matter" come with a built-in consistency condition. Whatever the geometry side satisfies identically, the matter side must satisfy too. In general relativity this works out perfectly: the Bianchi identity on the left matches energy conservation on the right. In a theory with *two* metrics and cross terms between them, the matter side is more complicated, and checking that it satisfies the matching condition is a real test of the theory. This is the issue Thibault Damour raised against Janus in 2019 (chapter 12).]

There is a further point. In general relativity, $nabla^mu T_(mu nu) = 0$ also _implies_ the geodesic equation for small bodies: matter that conserves its energy–momentum in curved spacetime automatically falls along geodesics. The field equations and the motion of matter are not independent assumptions. They come together from a single _action principle_, which is the next topic.

=== The action principle

Modern physics prefers to derive field equations from an _action_, a single number $S$ computed from the fields, and to demand that the physical fields make $S$ stationary (unchanged to first order under small variations). For general relativity the action is the Einstein–Hilbert action plus the action of matter:

$ S = c^4 / (16 pi G) integral (R - 2 Lambda) sqrt(-g) dif^4 x + S_"matter" , $ <eh>

where $g$ is the determinant of the metric. Varying $S$ with respect to $g_(mu nu)$ gives exactly @einstein, with $T_(mu nu)$ defined as the variation of $S_"matter"$.

Why insist on an action? Three reasons, all relevant to the challengers:

+ *Consistency is automatic.* If the action does not depend on the choice of coordinates, the resulting equations satisfy identities like @bianchi automatically, and the matter equations are compatible with the field equations.
+ *Energy and conservation laws come for free* through Noether's theorem: every symmetry of the action gives a conserved quantity.
+ *Quantisation needs it.* The standard route from a classical field theory to a quantum one starts from an action. A theory written only as field equations, with no action, cannot be quantised by standard methods.

Janus was first written as field equations and later given an action (chapter 10); critics of Geometric Unity argue that it lacks a well-defined action or that the one proposed has problems (chapter 15).

== The Newtonian limit

For slowly moving bodies in weak gravity, write $g_(0 0) approx -(1 + 2 Phi \/ c^2)$. The geodesic equation then reduces to $dif^2 arrow(x) \/ dif t^2 = - nabla Phi$, and the $0 0$ component of Einstein's equations (with $Lambda = 0$) reduces to Poisson's equation @poisson. General relativity contains Newton's theory as a limit, as any successor must.

With $Lambda$ included, Poisson's equation picks up an extra term:

$ nabla^2 Phi = 4 pi G rho - Lambda c^2 . $ <poissonlambda>

A positive $Lambda$ acts like a uniform _negative_ mass density filling space: it produces a repulsion that grows with distance. This is one way to see why a cosmological constant can make the expansion of the universe accelerate. Janus replaces this smooth repulsion with real lumps of negative mass.

#aside[Pressure gravitates in general relativity. For a perfect fluid the effective source of gravity in the Newtonian-like limit is $rho + 3 p \/ c^2$, not $rho$ alone. A fluid with $p < - rho c^2 \/ 3$ has a negative effective gravitational source and causes repulsion. The cosmological constant behaves as a fluid with $p = - rho c^2$, which qualifies. So in ΛCDM, cosmic acceleration comes from negative _pressure_ with positive energy density. In Janus it comes from negative _energy density_.]

== Classic tests

General relativity has passed every test made of it so far:

#tbl(
  (auto, 1fr),
  [*Test*], [*Result*],
  [Mercury's perihelion], [extra 43″ per century, explained (1915)],
  [Light bending by the Sun], [1.75″, confirmed 1919, now to $10^(-4)$],
  [Gravitational redshift], [Pound–Rebka 1959; GPS clocks daily],
  [Shapiro time delay], [Cassini 2003, agreement to $2 times 10^(-5)$],
  [Binary pulsar orbital decay], [Hulse–Taylor 1974 onward, to 0.2%],
  [Gravitational waves], [LIGO 2015 onward, hundreds of events],
  [Black hole shadows], [Event Horizon Telescope, M87\* 2019, Sgr A\* 2022],
)

The 2017 detection of gravitational waves from a neutron-star merger (GW170817) together with its gamma-ray flash showed that gravitational waves travel at the speed of light to within one part in $10^(15)$. This single observation ruled out many modified-gravity theories at once. It is a good example of a sharp, falsifying test: any alternative that predicts a different speed for gravity is dead.

== Bimetric gravity

Since the 1970s, physicists have studied theories with _two_ metrics, motivated mostly by attempts to give the graviton a small mass. Early versions suffered from the _Boulware–Deser ghost_ (1972), an extra mode with negative energy that makes the theory unstable. In 2010–2012, Claudia de Rham, Gregory Gabadadze and Andrew Tolley, and then Fawad Hassan and Rachel Rosen, found special interaction terms between the two metrics that remove the ghost. The resulting _ghost-free bimetric gravity_ (Hassan–Rosen) is now a respectable research area, with its own cosmology.

Janus is a bimetric theory, but of a different kind from Hassan–Rosen. Its two metrics do not interact through a potential term; instead each metric is sourced by both kinds of matter with different signs. Comparing the two families is one of the ways critics have probed Janus's consistency (chapter 12).

== Energy conditions and negative mass in GR

General relativity does not, by itself, forbid negative mass. Its equations accept any $T_(mu nu)$. Physicists rule out exotic matter by imposing _energy conditions_, the most basic being the _weak energy condition_: every observer measures a non-negative energy density, $T_(mu nu) u^mu u^nu >= 0$ for every timelike $u^mu$. Ordinary matter satisfies it. A negative mass violates it.

The energy conditions are assumptions, not theorems. Quantum effects such as the Casimir effect violate some of them locally, by tiny amounts. But large-scale violations, enough to make galaxies, would allow wormholes, time machines and the runaway motions described above, and would generally make the vacuum unstable. This is why the mainstream view is that macroscopic negative mass does not exist. Janus disputes this, and its central argument is that the instabilities come from putting negative mass in the _same_ metric as positive mass, which Janus does not do.

#exercises[
+ Show that if $m_1 > 0$ and $m_2 < 0$ in Newtonian gravity, with all three kinds of mass equal for each body, the two bodies accelerate in the same direction. What happens to their total momentum and total kinetic energy?
+ Using @poissonlambda, find the distance from a mass $M$ at which the attraction of $M$ is exactly balanced by the repulsion from $Lambda$. Evaluate it for the Milky Way ($M approx 10^(12)$ solar masses) using $Lambda approx 1.1 times 10^(-52)$ m#super[−2].
+ The Minkowski metric has signature $(-,+,+,+)$. How many independent components does a symmetric $n times n$ matrix have? Check that $n = 4$ gives 10. (We will need $n = 4$ and the number 10 again for Geometric Unity.)
+ Explain in words why Einstein's equations would be inconsistent if the energy–momentum tensor of matter were not conserved.
+ GW170817 arrived 1.7 s before its gamma rays after travelling about 130 million light years. Estimate the bound this places on $|c_"grav" - c| \/ c$.
]
