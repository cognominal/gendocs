#import "../lib.typ": *

= What a "standard model" is, and how to judge a rival

== Two standard models

Physics has two theories that carry the name "standard model", and they answer different questions.

The *Standard Model of particle physics* answers: _what is matter made of, and how do its pieces interact?_ Its answer is a list of seventeen kinds of fundamental particle (six quarks, six leptons, four force carriers and the Higgs boson) and a precise mathematical rule, a _Lagrangian_, for how they interact through three forces: electromagnetism, the weak force and the strong force. It was assembled between about 1961 and 1975, and every particle it predicted has since been found, the last being the Higgs boson in 2012.

The *standard model of cosmology*, ΛCDM, answers: _what is the universe like on the largest scales, and how did it get that way?_ Its answer is that the universe began hot and dense about 13.8 billion years ago and has been expanding and cooling ever since; that its energy today is roughly 5% ordinary matter, 27% _cold dark matter_ (CDM) and 68% _dark energy_ in the form of a cosmological constant Λ; and that galaxies grew by gravity from tiny initial ripples. It took its present shape in the late 1990s, when the expansion of the universe was found to be speeding up.

The two models are connected. ΛCDM uses the particle-physics Standard Model to compute how the first light elements formed and how light and matter interacted in the young universe. But they are also in tension with each other in one important way: the particle-physics Standard Model contains _no particle_ that could be the cold dark matter, and it offers _no natural explanation_ for the size of Λ. These two gaps are exactly where the challengers in this tutorial aim.

#keyidea[Neither standard model includes the other's missing pieces. ΛCDM needs dark matter and dark energy that particle physics does not supply, and particle physics leaves gravity out entirely. Both are, by their own practitioners' admission, incomplete.]

== Theories, models and parameters

Physicists use "theory" and "model" loosely, but a useful distinction is this. A _theory_ is a general framework of laws, such as general relativity or quantum field theory. A _model_ is a particular use of a theory to describe a particular system, with some numbers left free to be measured. ΛCDM is a model built on general relativity plus the particle-physics Standard Model. The particle-physics Standard Model is a specific quantum field theory whose free numbers are the particle masses, the force strengths and a few mixing angles.

The free numbers are called _parameters_. The particle-physics Standard Model has about 19 of them (more if neutrino masses are included). The simplest version of ΛCDM has six:

#tbl(
  (auto, 1fr, auto),
  [*Symbol*], [*Meaning*], [*Planck 2018 value*],
  [$Omega_b h^2$], [density of ordinary (baryonic) matter], [$0.0224$],
  [$Omega_c h^2$], [density of cold dark matter], [$0.120$],
  [$100 theta_*$], [angular size of the sound horizon on the CMB], [$1.0411$],
  [$tau$], [optical depth to reionisation], [$0.054$],
  [$A_s$], [amplitude of the initial ripples], [$2.1 times 10^(-9)$],
  [$n_s$], [how the ripples' strength depends on scale], [$0.965$],
)

Here $h$ is the expansion rate today in units of 100 km/s/Mpc, so $h approx 0.674$. Everything else, including the age of the universe and the fraction of dark energy, follows from these six numbers once the model's equations are solved.

A good model explains many observations with few parameters. ΛCDM's six numbers, fitted mainly to the cosmic microwave background, then _predict_ the distribution of galaxies, the abundances of light elements, the way gravitational lensing distorts distant galaxies and more. Those predictions could have failed, and mostly they did not.

== Falsifiability

The question that prompted this tutorial was whether the Janus model "makes falsifiable hypotheses". The idea comes from the philosopher Karl Popper, who in _Logik der Forschung_ (1934; English 1959) argued that what distinguishes a scientific theory is not that it can be confirmed, since almost anything can be made to agree with some evidence, but that it _forbids_ certain observations. A theory is falsifiable if there is some conceivable observation that would contradict it.

Popper's favourite example was general relativity. In 1919 it predicted that starlight grazing the Sun would bend by 1.75 arcseconds, twice the value from a naive Newtonian argument. Had Eddington's eclipse expedition measured zero, or 0.87 arcseconds, the theory would have been in serious trouble. It took a real risk.

Falsifiability comes in degrees. Some useful distinctions:

- *Falsifiable in principle* versus *falsifiable in practice*. A theory that predicts something only at energies $10^(15)$ times beyond any accelerator is falsifiable in principle but not in practice.
- *Sharp* versus *flexible* predictions. "The first acoustic peak of the CMB is at multipole 220 ± 1" is sharp. "There is some invisible matter somewhere that explains this" is flexible.
- *Novel* versus *accommodated* predictions. A prediction made before the data were taken counts for more than a fit made afterwards.

=== Lakatos: research programmes

Popper's picture is too simple for real science, as his student Imre Lakatos pointed out. Every theory faces some contrary evidence at any time, and scientists rarely abandon a theory at the first failure. Instead they modify auxiliary assumptions. Lakatos described science as a competition between _research programmes_, each with a "hard core" that is never given up and a "protective belt" of auxiliary hypotheses that is adjusted to fit the facts.

A programme is *progressive* if its adjustments lead to new predictions that are then confirmed. It is *degenerating* if its adjustments only patch over failures without predicting anything new.

This is a useful lens for all four theories in this tutorial. Adding dark matter to Newtonian gravity was, at first, an adjustment to save a theory from the rotation curves of galaxies. It became progressive when it predicted, correctly, the pattern of peaks in the cosmic microwave background, the gravitational lensing of the Bullet Cluster, and the growth of galaxy clusters. Whether Janus or Geometric Unity are progressive is a question we will return to.

#keyidea[The question to ask of any theory is not only "can it be falsified?" but "does it stick its neck out, and has it survived?" A theory that keeps adjusting itself to every new result without making new risky predictions is in trouble even if it can never be strictly refuted.]

== Precision and the burden on challengers

The two standard models are not merely qualitatively right. They are quantitatively right to remarkable precision:

- The particle-physics Standard Model, combined with quantum electrodynamics, predicts the magnetic moment of the electron to about one part in a trillion, and agrees with the measurement.
- ΛCDM predicts the full shape of the CMB temperature spectrum (figure in chapter 5), several thousand independent numbers, with six parameters.

This sets a high bar for challengers. A rival theory must do three things:

+ Reproduce the successes of the theory it replaces, at the same precision.
+ Explain something the old theory does not, or explain it more simply.
+ Make at least one prediction that differs from the old theory and can be tested.

Most proposed alternatives fail at step 1. They explain one anomaly well, but have not been worked out far enough to compute everything the standard model computes. As we will see, this is the central problem for both Janus and Geometric Unity.

== Who gets to decide?

A recurring theme in debates about alternative theories is the role of the scientific community. Proponents of fringe ideas sometimes argue that the establishment ignores them unfairly; critics reply that the ideas have not met basic standards.

There are real sociological forces in science, including fashion, funding and the difficulty of getting attention for unusual ideas. But the main filters are not social. They are technical:

- Is the theory written down precisely enough that someone else can compute its predictions?
- Is it internally consistent (no mathematical contradictions)?
- Do its predictions agree with existing data?
- Has anyone outside the author's group checked the work?

These questions can be answered without trusting any authority, and this tutorial tries to answer them for each theory.

== Orders of magnitude

Cosmology deals in numbers that are hard to picture. Some anchors:

#tbl(
  (auto, 1fr),
  [*Quantity*], [*Value*],
  [1 parsec (pc)], [3.26 light years, $3.09 times 10^(16)$ m],
  [Milky Way disk diameter], [about 30 kpc],
  [distance to Andromeda], [0.77 Mpc],
  [size of large voids], [30–100 Mpc],
  [distance to the CMB "surface"], [about 14,000 Mpc today],
  [age of the universe], [13.8 billion years],
  [temperature of the CMB today], [2.7255 K],
  [critical density today], [about 5 protons per cubic metre],
)

The last line is worth pausing on. The whole universe, averaged out, is emptier than the best laboratory vacuum. Gravity nevertheless dominates on large scales because it only adds up: there is no negative gravitational charge in standard physics. That last statement is exactly what the Janus model denies.

#exercises[
+ The particle-physics Standard Model and ΛCDM are both "standard models". Name one question each answers that the other does not.
+ A theory predicts that a new particle has a mass "somewhere between 1 GeV and $10^(19)$ GeV". Is this falsifiable? Is it useful?
+ Give an example, from any field, of an auxiliary hypothesis added to save a theory that later led to a confirmed new prediction. (Hint: the discovery of Neptune.)
+ Using the table of orders of magnitude, how long does light take to cross the Milky Way's disk?
+ Look up the electron's magnetic moment (its "$g$-factor"). To how many digits do theory and experiment agree?
]
