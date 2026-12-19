# gendocs

A collection of technical notes: measured write-ups, source-verified
explanations, and reference tables. Most documents state the versions and
sources they were checked against; claims that are inferred rather than
observed are marked in the text.
I (cognominal) asked deepseek to write them for
my own instruction.

## Documents

| Document | Theme | Summary |
|---|---|---|
| [`bindings.md`](bindings.md) | Desktop | Compares window and workspace bindings in Omarchy 4.5, LazyVim, and tuios. Also explains the Omarchy → Ghostty → tuios → LazyVim key-routing stack, includes Ghostty's effective bindings, and calls out the collisions between layers. |
| [`workflow.pdf`](workflow.pdf) | Desktop | My daily workflow, formalized: Omarchy, tuios, worktrees in `~/wt`, the `tuios-workspace-dev` launcher (harness, LazyVim, lazygit, zsh or irak), agents and their shared rules file, when to use btop instead of htop, zsh, and `~/bin`. Each chapter ends with improvements, done or proposed, and a cheat sheet closes it. Typst sources in [`workflow/`](workflow/). |
| [`minimize.md`](minimize.md) | Desktop | How Omarchy 4.5 emulates window minimization: the window is parked on `special:minimized`, the dock restores it, and there is no stock restore key. Covers the local keyboard restore, scripting, and caveats. |
| [`bootloaders.md`](bootloaders.md) | Systems | A history of Linux bootloaders, x86-centric but covering non-x86 and embedded loaders: LILO, GRUB, SYSLINUX, EFI/UEFI, and where boot has ended up. Includes a timeline and boot-chain comparison. |
| [`term.md`](term.md) | Systems | A tutorial of about 20,000 lines on Unix terminals, PTYs and pipes: concepts (fds, pipes, the line discipline, job control, escape sequences), then C, Raku, Rust and Go chapters with ecosystem, build and run notes and tested programs (Charm's Bubble Tea and Wish for Go), projects (`script`, `expect`, a mini `tmux`), exercises with solutions, and appendices. |
| [`tty.pdf`](tty.pdf) | Systems | A 129-page definition and history of Unix terminals and ttys, from the telegraph to tuios, subtitled "How to emulate them on the web". It gives the context for irak and imrak (irak for mrak, rak on mutsu): the kernel interfaces, escape sequences and their standards, terminfo, emulators and multiplexers, then a Raku tutorial on terminal buffers (ptys, a screen model, tmux and tuios driven from Raku). Part 19 builds on all of it: what mrak (rak on mutsu) can be in a browser tab with mutsu and tuios-wasm, from a static GitHub Pages folder or from a server. Part 20 proposes separating rak's input syntax (`\|` for the junction) from its highlight syntax (a bold pipe in LazyVim, irak and the browser). A table of contents with page numbers follows the title page. Markdown text in [`tty.md`](tty.md), sources in [`tty/`](tty/). |
| [`curly-hash.md`](curly-hash.md) | Raku | Why `{ ... }` in Raku can be a block, a hash constructor, or a hash subscript. Explains the compile-time hash heuristic, when it does not run, and gives a verified decision table. |
| [`natives.md`](natives.md) | Raku | Native and C-like arrays in Raku: shaped native arrays, unboundedown arrays, indexing and slicing, out-of-bounds behavior, aliasing, and C interoperability. Ends with a gotcha checklist and cheat sheet. |
| [`scalar.md`](scalar.md) | Raku | Boxing and integer representation in Raku: when values become objects, what `Scalar` containers are, and why small integers from `-1..14` are interned. |
| [`zsh-prompt-and-completion.md`](zsh-prompt-and-completion.md) | Raku | How zsh prompts and completion actually work, then a design direction for Rak: typed prompt segments, async providers, parse-derived completion contexts, typed candidates, signature introspection, a Nushell/Reedline-style multiline editor with a Charmbracelet assessment, compatibility strategy, milestones, and tests. |
| [`jq-tut.md`](jq-tut.md) | Data | A jq tutorial in two parts: the filter model and core operations, then a Nushell-based running example that reshapes `tuios ls --json` and `tuios worktree ls --json`. Includes a cheat sheet and field map. |
| [`sparse-attention.md`](sparse-attention.md) | LLMs | A long-form guide to sparse attention for long-context transformers: prerequisite background, the cost model, pattern taxonomy, kernels, measurements, failure modes, and design choices. No original benchmarks were run. |
| [`tokenization.md`](tokenization.md) | LLMs | Measured notes on tokenization and Unicode: why non-Latin alphabetic scripts cost more tokens, which problems are cost versus correctness bugs, how to measure a tokenizer, and what can actually be fixed. |
| [`cosmology.pdf`](cosmology.pdf) | Physics | A 95-page tutorial on the standard models (ΛCDM and the Standard Model of particle physics) and two challengers: J.-P. Petit's Janus bimetric cosmology and Eric Weinstein's Geometric Unity. Covers the equations, the evidence, the critiques, and falsifiability, and includes a Pantheon+ supernova refit of Janus done for the tutorial. Typst sources, figure scripts and the fit script are in [`cosmology/`](cosmology/). |
| [`karpathy.md`](karpathy.md) | Archive | Karpathy's 100 most-liked original posts, ranked by likes, with counts pulled 2026-11-15 and full text for long-form posts. |

## How the PDFs are built

Four documents here are built from sources: `tty.pdf`, `cosmology.pdf`,
`workflow.pdf` and the two editions of `AI-papers/AI-PAPER`. The other PDFs in
`AI-papers/` are the papers themselves, downloaded.

### tty.pdf

Run `tty/build.sh`. It needs `python3` with `markdown-it-py`,
`chromium`, `pdfinfo`, `qpdf` and `curl`, and writes `tty.md` and `tty.pdf`
here. The steps:

1. `expand.py` turns `p5c.src.md`, `p5d.src.md` and `p5e.src.md` into
   `p5c.md`, `p5d.md` and `p5e.md`. Each line `@@path@@`, or
   `@@path:FROM-TO@@`, becomes that file of `tty/raku/` (or those lines
   of it) in a code block, so the listings are the code that was run.
2. The parts are joined into `body.md`.
3. `build_index.py` makes the index, Part 24, into `p7.md`. It finds
   the names listed in `terms.py` in each section, and links a name to
   Wikipedia only if `curl` gets a 200 for its article. It prints the
   articles that failed (`bad wiki:`) and the names found nowhere
   (`no hits:`).
4. `body.md` and `p7.md` become `tty.md`.
5. `topdf.py` renders `tty.md` to `tty/tty.html` with an A4 style.
   `links.py` turns section numbers, part numbers and `[n]` citations
   into links, and `toc.py` puts a table of contents, every part and
   section, before Part 1.
6. Headless `chromium` prints `tty.html` to `tty.pdf`, with a PDF
   outline. This runs twice: `toc.py` reads the page of each part and
   section from the first PDF with `qpdf` into `pages.json`, and the
   second pass prints the contents with those pages.

What is in `tty/`:

- **The text,** written by hand. Each file holds a range of parts:
  - `p1.md`: the title and Parts 1 to 3.
  - `p2.md`: Parts 4 to 7.
  - `p3.md`: Parts 8 and 9.
  - `p4.md`: Parts 10 to 12.
  - `p5.md`: Parts 13 to 16.
  - `p5b.md`: Part 17.
  - `p5c.src.md`, `p5d.src.md`, `p5e.src.md`: Part 18, the Raku
    tutorial (18.1 to 18.13, 18.14 to 18.17, 18.18 to 18.25).
  - `p6.md`: Parts 19 to 21, the timeline, sources and glossary.
- **The build scripts:** `build.sh`, `expand.py`, `build_index.py`,
  `terms.py` (the indexed names, with their regex and Wikipedia
  title), `topdf.py`, `links.py` and `toc.py`.
- **Generated, and ignored by git:** `body.md`, `p5c.md`, `p5d.md`,
  `p5e.md`, `p7.md`, `pages.json` and `tty.html`.
- **`raku/`, the tutorial's code.** Part 18 lists these files, and they
  were run as listed:
  - `lib/`: the modules: `PtyRun` (a program on a pty), `Render`,
    `TermBuf` (termios and window size through NativeCall), `Tuios`
    (a client of the tuios daemon) and `VTScreen` (a screen model).
  - `t/vtscreen.t`: VTScreen's tests. Run `raku t/vtscreen.t` from
    `tty/raku/`.
  - The programs, such as `mux.raku`, `scroll-region.raku`,
    `tmux-drive.raku` and `tuios-mirror.raku`, one per listing.
  - Files the programs wrote, quoted in the text: `pane.log` (by
    `tmux-drive.raku`), `pane.txt` (by `mux.raku`), `fake.vcsa` (by
    `make-vcsa.raku`).
  - `samples/`: recordings for 18.18 to 18.20: `script` timing and
    output logs (`classic.*`, `advanced.*`) and asciicast files
    (`*.cast`).
  - `demo.cast`: an asciicast that the text does not cite.
- **`wasm/mutsu-probe.mjs`:** the probe of 18.23, which asks
  mutsu's browser build what a program can reach (files, stdin,
  processes, the clock). Run it with node on a directory that holds
  `mutsu.js` and `mutsu_bg.wasm`.
- **Records of runs:** `rakupp-build.log` and `mutsu-build.log`, the
  builds of the two other Raku implementations that 18.22 tried the
  programs with.
- **`used`:** a list of section and part anchors (`s1.1`, `p7`). No
  script reads it; it is probably left over from checking the links.

### cosmology.pdf

Run `cosmology/build.py`; its docstring gives the `uv` command that
supplies `typst`, `matplotlib`, `numpy`, `scipy` and `camb`. It runs
`figures.py`, which computes every figure into `cosmology/figs/*.svg`,
then compiles `main.typ` with Typst. `main.typ` includes
`chapters/*.typ` and the macros of `lib.typ`. `--no-figs` skips the
figures. `snfit.py` is the Pantheon+ supernova fit that the text
reports. It is run by hand on the Pantheon+ data file, which is not
kept here.

### workflow.pdf

Run `workflow/build.py` with the command in its docstring
(`mise x uv -- uv run --no-project --with typst python -I build.py`). It
compiles `workflow/main.typ`, a single file, into `workflow.pdf`.

### AI-papers/AI-PAPER.pdf and AI-PAPER.ru.pdf

From `AI-papers/`, run `python3 -I AI-PAPER-src/build.py` for the
French edition, and `LANG_DOC=ru python3 -I AI-PAPER-src/build.py` for
the Russian one. The build renders HTML and prints it with `chromium`,
twice, so that the index of names can give PDF pages.
`AI-papers/CLAUDE.md` gives the rules for references and the glossary.

What is in `AI-papers/AI-PAPER-src/`:

- `manifest.json`: the papers, their order, metadata and grouping.
- `resumes/NN.html`: the summary of paper NN.
- `chapters/`: the dossiers, each one file or a folder of parts.
- `glossary.json`, `index.json` (the names of people and
  organisations), `chrono_extra.json` (works outside the collection,
  for the chronological contents).
- `ru/`: the Russian edition: `parts/*.json` laid over the manifest,
  and its own glossary, summaries and dossiers.
- `tools/`: one-off scripts that edited the manifest.
- `renames.json`: how the downloaded PDFs were renamed from arXiv
  numbers to titles. The build does not read it.
- `AI-PAPER.html`, `AI-PAPER.ru.html`: the generated HTML, ignored by
  git.
