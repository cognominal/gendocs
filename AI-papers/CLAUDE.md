# AI-papers

`AI-PAPER-src/` builds `AI-PAPER.pdf` (French) and `AI-PAPER.ru.pdf`. Run from this folder:
`python3 -I AI-PAPER-src/build.py`, and `LANG_DOC=ru python3 -I AI-PAPER-src/build.py`.

## Every reference is a link

Every reference in the PDF lands on what it names: a paper's summary, a dossier, a part, a section,
a figure, a glossary entry. `build.py` links the textual forms itself, so write references in them:

- `papier 18`, `fiches 25, 26 et 23` → the summaries (`link_papers`).
- In a dossier: `section 2.2`, `sections 4.2 et 4.3`, `§ 3`, `partie IV`, `figure 2` → that
  dossier's heading or figure (`link_refs`). A figure gets its anchor, and its line in the
  table of figures, from a caption starting `Figure N.` (`Рисунок N.` in Russian); its first
  sentence is the title the table shows.
- Anywhere: `dossier Transformer, section 7.2`, `section 4.1 du dossier tuios`,
  `dossier tuios` → the other dossier.
- A term with a glossary entry: link it by hand, `<a href="#g-ID">`, at its first mention in each
  summary or dossier.

A reference the build cannot resolve prints `warning: reference without a target`; a broken
`href` stops the build. Every build ends with neither. A reference to something outside the
document (a paper's own section, an external page) is a link to its URL, or names no number the
build would mistake for one of ours.

## Glossary

`AI-PAPER-src/glossary.json` keeps one entry per line; `ru/glossary.json` is indented. Add each
entry to both, with the same `id`.
