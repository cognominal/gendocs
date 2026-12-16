#import "../lib.typ": *
#set heading(numbering: none, outlined: false)

#heading(numbering: none, outlined: false)[Preface]

This tutorial explains two of the most successful theories ever built, and two attempts to replace parts of them.

The two successful theories are both called "the Standard Model". The first is the *Standard Model of particle physics*, which describes every known particle and every known force except gravity. The second is the *standard model of cosmology*, usually written *ΛCDM* (read "Lambda-CDM"), which describes how the universe as a whole has expanded and evolved for 13.8 billion years. In a PDF the Greek capital Λ often turns into a plain "A" when text is copied, which is why ΛCDM sometimes appears as "ACDM".

The two challengers are very different from each other:

- The *Janus Cosmological Model* (JCM) of the French physicist Jean-Pierre Petit replaces dark matter and dark energy with *negative masses* that live in a second, twin geometry of spacetime. It is a challenger to ΛCDM.
- *Geometric Unity* (GU) of the American mathematician and commentator Eric Weinstein is an attempt to derive gravity, the forces of particle physics and the particles themselves from the geometry of a 14-dimensional space. It is a challenger to the particle-physics Standard Model plus general relativity, and it has some things to say about cosmology too.

== How to use this tutorial

The text is in five parts.

+ *Part I, Foundations* (chapters 1–3) covers what we need from philosophy of science, general relativity and particle physics. Chapter 2 introduces the Bianchi identity, which matters later for Janus. Chapter 3 introduces gauge theory and anomalies, which matter later for Geometric Unity.
+ *Part II, ΛCDM* (chapters 4–8) builds the standard cosmological model from the expansion of space to the cosmic microwave background, then lists its open problems honestly.
+ *Part III, Janus* (chapters 9–12) explains where the idea came from, what its equations say, what it claims to explain, and how it has been criticised.
+ *Part IV, Geometric Unity* (chapters 13–15) does the same for Weinstein's programme.
+ *Part V* (chapter 16) compares all of them side by side, with a scorecard on falsifiability.

The appendices hold notation, a short mathematical toolbox, a glossary and hints for the exercises. Each chapter ends with exercises; most can be done with pencil and paper, a few with a short Python script.

The mathematics is introduced as it is needed. Readers comfortable with calculus and vectors can follow nearly everything; the tensor and gauge-theory sections are written so that the words carry the argument even if the equations are skimmed.

== How claims are marked

The two challengers are contested, and this tutorial tries to be fair to them without pretending they stand on equal footing with the standard models. Four kinds of box are used.

#claim[A statement made by a model's authors that the wider physics community has not accepted or has not checked. It is reported, not endorsed.]

#caution[A point where the evidence is mixed, where the author of this tutorial could only rely on secondary sources, or where a common misunderstanding lurks.]

#keyidea[A central concept worth remembering.]

#example[A calculation worked through step by step.]

== Sources and limits

The bibliography at the end gives links to the primary papers. Where this text describes a paper it was not able to read directly (for example Thibault Damour's 2019 note on Janus, or the original critique of Geometric Unity), it says so and relies on how that paper is described by others. Numerical values for ΛCDM are those of the Planck 2018 analysis unless stated otherwise. The figures were all computed for this tutorial from the formulas in the text; the cosmic microwave background spectra were computed with the public code CAMB. No figure shows real observational data points, and each caption says what it shows.

Science moves. The status described here is that of December 2026. In particular, the evidence about whether dark energy changes over time (chapter 7) was moving quickly at the time of writing.
