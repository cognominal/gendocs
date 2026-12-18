// My workflow: Omarchy, tuios, worktrees, agents.
// Build with build.py; writes ../workflow.pdf.

#set document(title: "My workflow", author: "Written with Claude for cognominal")
#set page(
  paper: "a4",
  margin: (x: 2.2cm, top: 2.3cm, bottom: 2.3cm),
  numbering: "1",
)
#set text(font: "New Computer Modern", size: 10.5pt, lang: "en")
#set par(justify: true, leading: 0.6em, spacing: 0.95em)
#set heading(numbering: "1.1")
#show link: set text(fill: rgb("#1f4e79"))
#show raw: set text(font: "DejaVu Sans Mono", size: 8.6pt)
#show raw.where(block: true): it => block(
  fill: luma(246), inset: 7pt, radius: 3pt, width: 100%, it,
)
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  v(0.6cm)
  set text(17pt)
  it
  v(0.2cm)
}
#show heading.where(level: 2): set text(12.5pt)
#set table(stroke: 0.4pt + luma(170), inset: 5pt)
#show table.cell.where(y: 0): set text(weight: "bold")

#let kbd(k) = box(
  fill: luma(238), inset: (x: 3pt, y: 1.5pt), outset: (y: 1.5pt), radius: 2pt,
  text(font: "DejaVu Sans Mono", size: 8.3pt, k),
)
#let done = text(fill: rgb("#2e7d32"), weight: "bold")[done]
#let pending = text(fill: rgb("#b26a00"), weight: "bold")[needs your OK]
#let proposed = text(fill: rgb("#1f4e79"), weight: "bold")[proposed]
#let note(body) = block(
  stroke: (left: 2pt + rgb("#1f4e79")), inset: (left: 8pt, y: 3pt), body,
)

// ---------------------------------------------------------------- title
#align(center)[
  #v(3cm)
  #text(26pt, weight: "bold")[My workflow]
  #v(0.3cm)
  #text(13pt)[Omarchy, tuios, worktrees, LazyVim and agents,\ formalized, with what to improve]
  #v(0.8cm)
  #text(10pt, fill: luma(90))[cognominal · written with Claude · 18 December 2026]
  #v(0.4cm)
  #text(9pt, fill: luma(110))[Checked against Omarchy 4.6, tuios 0.13, LazyVim on nvim 0.13,\ lazygit 0.68, btop 1.4.8, htop 3.5.3, Claude Code (Opus 5.5), omp 19.]
]
#v(1.5cm)
#note[
  *How to read this.* Each chapter says what a tool is for, how I use it
  day to day, the keys and commands that matter, how it connects to the
  others, and what to improve. Improvements are marked #done, #pending or
  #proposed, and all are gathered in @improvements. The rules agents must
  follow live in `~/.claude/CLAUDE.md` and the skills, not here: this
  document explains them. The sources are in `~/gendocs/workflow/`.
]

#pagebreak()
#outline(depth: 2, indent: auto)

// ---------------------------------------------------------------- 1
= The stack and the daily loop

Five layers sit inside one another. A key goes to the outermost layer
first, and an inner layer only sees what the outer ones leave alone.

#table(
  columns: (auto, auto, 1fr),
  [Layer], [Tool], [Role],
  [Desktop], [Omarchy (Hyprland)], [windows, monitors, workspaces 1–10, launchers],
  [Terminal], [Ghostty], [the window tuios draws in],
  [Multiplexer], [tuios], [sessions, workspaces 1–9, panes; worktrees; agent states],
  [Programs], [harness, nvim, lazygit, zsh/irak], [the work itself],
  [Agents], [Claude Code, omp/pi (DeepSeek)], [run in panes, report state to tuios],
)

`~/gendocs/bindings.md` covers how keys travel through these layers and
where they collide. The chapters below show how to use the layers.

== The loop, from idea to merge

+ *Start.* In a pane inside the repo, or anywhere with #kbd("SUPER+N"),
  run `tuios-workspace-dev BRANCH` (@launcher). That gives a worktree in
  `~/wt/REPO/BRANCH`, a tuios session named `REPO-BRANCH`, and four
  workspaces: 1 the harness, 2 nvim, 3 lazygit, 4 zsh or irak.
+ *Work.* Talk to the agent on workspace 1 (#kbd("ALT+1")). Read and edit
  on 2. Stage, review and commit on 3. Try things on 4. Big builds run
  under `systemd-run --user --scope -p MemoryMax=6G -p MemorySwapMax=0`
  (an OOM once killed a whole tuios session).
+ *Propose upstream.* Anything meant for another repo becomes a draft in
  `~/pr-drafts` (patch, body, status), through the `pr-drafts` skill.
  Nothing is posted until I ask.
+ *Merge.* For my own repos, `/ship` or `/steward` in Claude Code, or
  lazygit by hand. In cognominal/rak, branches merge into `rak`, not `main`.
+ *Clean up.* Once merged, the worktree goes: `clean-tuios` (all merged
  sessions) or `tuios worktree rm SESSION`. The branch is kept.

== Where things live

#table(
  columns: (auto, 1fr),
  [Path], [What],
  [`~/git/OWNER---REPO`], [main clones only, made with `clone` (shallow)],
  [`~/wt/OWNER---REPO/BRANCH`], [every linked worktree; `~/wt` is `~/.local/share/tuios/worktrees`],
  [`~/bin`], [my scripts; a link into `~/.config/bin`, in the dotfiles repo],
  [`~/.config`], [git repo cognominal/omarchy-dot-files: hypr, tuios, btop, nvim, claude, bin, agents],
  [`~/.claude`], [Claude Code state; `CLAUDE.md`, settings, skills and hooks link into `~/.config/claude`],
  [`~/pr-drafts`], [`~/git/cognominal---pr-drafts`: upstream PRs and issues, with a status page],
  [`~/gendocs`], [notes and PDFs like this one],
)

// ---------------------------------------------------------------- 2
= Omarchy

Omarchy is the desktop: Hyprland with a shell (bar, dock, menus) and a set
of `omarchy-*` commands. I keep its defaults and override a few keys in
`~/.config/hypr/bindings.lua` (Lua since Omarchy 4).

== Keys I use

#table(
  columns: (auto, 1fr),
  [Key], [Action],
  [#kbd("SUPER+SPACE")], [Omarchy menu],
  [#kbd("SUPER+ALT+SPACE")], [apps],
  [#kbd("SUPER+K")], [show every key binding (searchable)],
  [#kbd("SUPER+RETURN")], [terminal (Ghostty)],
  [#kbd("SUPER+CTRL+RETURN")], [Ghostty running `tuios --standalone` (mine)],
  [#kbd("SUPER+N")], [*new worktree + tuios session* (`tuios-workspace-dev`, mine)],
  [#kbd("SUPER+CTRL+T")], [btop in foot (mine)],
  [#kbd("SUPER+1…0")], [workspace 1–10 of the focused monitor],
  [#kbd("SUPER+W")], [close window],
  [#kbd("SUPER+F")], [full screen],
  [#kbd("SUPER+M")] , [minimize to the dock; #kbd("SUPER+ALT+M") brings it back],
  [#kbd("SUPER+R")], [key visualizer (mine; useful when recording)],
  [#kbd("SUPER+ESCAPE")], [system menu (lock, suspend, restart)],
  [#kbd("ALT+TAB")], [in a tuios window: next tuios workspace; elsewhere: next window],
)

#kbd("ALT+SPACE") is unbound in Hyprland so tuios can use it as its leader.

== How it connects

- A script that needs no terminal (like `tuios-workspace-dev`, which
  prompts with `omarchy-menu-input`) can be bound to a key. Hyprland's
  `PATH` lacks `~/bin`, so name it by full path:
  `os.getenv("HOME") .. "/bin/NAME"`. A script run from a key has no
  visible stderr; `tuios-workspace-dev` reports errors with `notify-send`.
- The Omarchy skills (`omarchy`, `omarchy-computer`, ...) let agents change
  the desktop for me, and the `omarchy` skill is required before editing
  anything in `~/.config/hypr`.

== To improve

- #done #kbd("ALT+1…9") reach tuios in Ghostty: Ghostty does not take
  them, so they switch tuios workspaces directly.
- #done #kbd("SUPER+N") runs `tuios-workspace-dev`.

// ---------------------------------------------------------------- 3
= tuios

tuios is the terminal multiplexer. It does what tmux does and also knows
about git worktrees and coding agents. A daemon keeps sessions alive. A
client (in Ghostty) shows one session at a time.

== The model: no tabs, but workspaces

#table(
  columns: (auto, 1fr),
  [Level], [What it is],
  [session], [a set of workspaces, often one per worktree (`REPO-BRANCH`); switch with #kbd("ALT+A")],
  [workspace], [nine per session, numbered and nameable; #kbd("ALT+1…9")],
  [window/pane], [a terminal; tiled, split, zoomed, minimized; has a name and an agent state],
)

tuios has *no tabs*. A *named workspace per tool* does the same job, which
is what the launcher sets up. Splits within a workspace are for things
seen side by side, such as a test run next to the editor.

== Modes and keys

- *Terminal mode*: keys go to the program. #kbd("ALT+ESC") switches to window mode.
- *Window mode*: tuios takes keys (#kbd("n") new, #kbd("x") close, #kbd("z") zoom, #kbd("m")
  minimize, #kbd("r") rename, #kbd("h") / #kbd("l") snap left / right, #kbd("-") / #kbd("|") split, #kbd("t")
  tiling). #kbd("i") or #kbd("ENTER") goes back to terminal mode.
- *Prefix*: #kbd("ALT+SPACE"), then one key. It works in both modes:

#table(
  columns: (auto, 1fr, auto, 1fr),
  [After #kbd("ALT+SPACE")], [Action], [Key], [Action],
  [#kbd("c")], [new window], [#kbd("x")], [close window],
  [#kbd("n") / #kbd("p")], [next / previous window], [#kbd("z")], [zoom],
  [#kbd("d")], [detach], [#kbd("w") #kbd("N")], [workspace N],
  [#kbd("P")], [command palette], [#kbd("k")], [key bindings],
  [#kbd("f")], [file search], [#kbd("e")], [explore],
  [#kbd("o")], [next pane needing attention], [#kbd("O")], [next finished agent],
  [#kbd("i")], [inbox], [#kbd("v")], [review],
  [#kbd("L")], [layout], [#kbd(",")], [settings],
  [#kbd("?")], [help], [#kbd("X")], [close session],
)

#kbd("o") and #kbd("O") matter most with agents: they jump to the pane
that waits on me, or to the agent that just finished.

== Commands for scripts and agents

```sh
tuios ls                       # sessions;  tuios attach NAME
tuios worktree new BRANCH --repo DIR --detach --json
tuios worktree ls [--json]     # sessions with agent state, changes, merged
tuios worktree rm SESSION      # removes the worktree, keeps the branch
tuios new NAME --detach --cwd DIR
tuios new-window -s S NAME --workspace N --cwd DIR --no-focus -- CMD ARGS
tuios start-agent claude --name N --workspace 1 --cwd DIR -s S [--prompt P]
tuios set-workspace-name N NAME -s S;  tuios select-workspace N -s S
tuios set-window -w ID --name NAME | --minimize | --restore
tuios send-text -s S -w NAME 'text\n';  tuios capture-pane -s S -w NAME
tuios fan N 'prompt'           # N agents, one worktree each
tuios --skill                  # the full manual, as agents read it (ts / tsg)
```

Every Claude Code hook forwards to `tuios agent-hook claude-code`, so tuios
knows whether an agent is working, idle, done or waiting for permission.
`tuios integration install` wrote those hooks and the `tuios` skill.

== My helpers

`tuios-workspace-dev` (@launcher; `twd` in zsh), `clean-tuios [-n]` (fetch, then remove
merged worktree sessions; `-n` only shows them), `twin` (fzf-pick a pane and
focus it), `tog-h [PANE]` (minimize or restore a pane). In zsh: `t` (tuios),
`tw` (`tuios worktree`), `tsl` (`tuios ls`), `tsw` (list windows),
`tnw WS ...` (new window on workspace WS), `ts`/`tsg` (`tuios --skill`, raw
or through glow).

== To improve

- #pending *One tuios binary.* There are four: `/usr/bin/tuios` 0.13.3
  (pacman `tuios-bin`, the newest), `~/.local/bin/tuios` and
  `~/go/bin/tuios` 0.13.2, and a dirty October dev build in `~/bin` (plus
  `tuios-web`). The daemon runs the `~/.local/bin` one, and scripts get
  whichever comes first on `PATH`. Keep `/usr/bin`, delete the rest, drop
  the `tuios` alias, and restart the daemon at a quiet moment (restarting
  ends every session).
- #pending Remove the `.bak` copies in `~/.config/tuios` and the
  `*.tuios.bak` files in `~/.claude` and `~/.codex`.
- #proposed `tuios layout save` is unused. The launcher covers the case
  where a layout would help, so leave it unused.

// ---------------------------------------------------------------- 4
= Repositories and worktrees

== The rule

#note[
  Main clones live in `~/git/OWNER---REPO`. *Every* linked worktree lives
  in `~/wt/OWNER---REPO/BRANCH`, made by `tuios worktree new` (or the
  launcher), never by `git worktree add` into `~/git`. A `/` in a branch
  becomes `-` in the folder name. (`CLAUDE.md` states the same rule.)
]

Why: one worktree, one tuios session, one agent. The rail groups sessions
under their repo, `tuios worktree ls` shows each one's state, and nothing
in `~/git` claims to be a clone of something it isn't. Until today
`~/git/rakudo---rakudo` was really a worktree of *my* rak repo, and
`~/git/tokuhirom---mutsu` one of mrak. Both now live in `~/wt`, and the
names in `~/git` hold real upstream clones.

== The worktrees today

#table(
  columns: (auto, auto, 1fr),
  [Repo], [Worktree (in `~/wt/REPO/`)], [Purpose],
  [cognominal---rak], [`rak`], [the rak branch: Rak, a Raku dialect, and irak],
  [cognominal---rak], [`tentative-parse`], [rakudo PR draft (RakuAST tentative parse)],
  [cognominal---mrak], [`mrak`], [rak on mutsu: the mutsu counterpart of `rak`],
  [cognominal---mrak], [`fix-native-int-attr-rejects-str`], [mutsu PR draft (native attributes)],
  [atuinsh---atuin], [`rak`], [atuin history and search for irak],
  [can1357---oh-my-pi], [`feat-osc133`], [omp OSC 133 marks (PR draft)],
  [Gaurav-Gosain---tuios], [`help-mode`, `newhelp`, `omp-osc133`], [tuios hover help and more],
  [Gaurav-Gosain---tuios-docs], [`feat-help-mode`], [docs for the above],
)

*rak and mrak* are a pair. `rak` is Rak on rakudo/MoarVM, and `mrak` is
the same language on mutsu, a Raku implementation in Rust. Each is a
long-lived branch of my fork, and feature branches merge into it, not
into `main`.

*Upstream PR branches* live in worktrees of my fork (which has an
`upstream` remote). The draft, patch and status page live in
`~/pr-drafts`.

== Tools

#table(
  columns: (auto, 1fr),
  [Command], [What it does],
  [`clone URL|USER/REPO|USER`], [shallow clone into `~/git/OWNER---REPO`; a bare user picks with gum],
  [`charm-git-repos`], [TUI: browse a user's repos, clone, unshallow, pull],
  [`upgit`], [`git pull --ff-only` in every clone under `~/git`],
  [`fzg`], [fzf-pick a repo in `~/git`, open it in nvim],
  [`view-repo`], [open the repo's GitHub page],
  [`recent-commits`], [my latest commits across all repos (`gh search`)],
  [`tuios-workspace-dev`], [new worktree + session (@launcher)],
  [`clean-tuios`], [remove worktrees of merged branches],
  [lazygit (`lg`)], [stage hunks, commit, rebase, push, browse worktrees (#kbd("w"))],
)

== Lifecycle rules (from `CLAUDE.md`)

- Once a branch is merged (into `rak` in cognominal/rak, else the main
  branch), remove its worktree and keep the branch. Skip a worktree that
  has changes, or that a pane, agent or process still uses.
- A worktree with submodules needs `--force` to be removed, and cannot be
  moved with `git worktree move`. Use `mv`, then `git worktree repair`,
  then fix the submodules' `.git` files (which is what moving
  `tentative-parse` took). A moved rakudo build must be configured and
  built again, because its `--prefix` path is compiled into the binaries.

== To improve

- #done Moved the two worktrees hiding in `~/git` to `~/wt`, gave each a
  tuios session, cloned upstream rakudo and mutsu in their place, and
  updated pr-drafts.
- #pending Delete the leftovers `~/wt/scratch-repo` (empty) and `~/wt/test`.
- #proposed `git config --global init.defaultBranch main` (it is `master`).

// ---------------------------------------------------------------- 5
= The launcher: one key, one worktree session <launcher>

#note[
  *The question:* how do I start a tuios session in a worktree, with a
  harness, LazyVim, lazygit and zsh (or irak) in separate "tabs"?
  *The answer:* press #kbd("SUPER+N"), or run `tuios-workspace-dev` in a pane.
]

```sh
tuios-workspace-dev [--harness H] [--shell S] [--no-attach] [--new] [--yes] [BRANCH]
```

#table(
  columns: (auto, auto, 1fr),
  [Workspace], [Name], [Runs, in the worktree],
  [1], [`claude` (or H)], [`tuios start-agent H`: waits until the agent is at its prompt],
  [2], [`nvim`], [`nvim .` (LazyVim)],
  [3], [`lg`], [`lazygit`],
  [4], [`zsh` or `irak`], [the session's first shell; for irak, `./rak` is typed into it],
)

- *Repo:* the repo of the current directory, and its *main checkout* when
  run inside a linked worktree. From a key binding it is the only repo
  tuios knows, or one picked from a menu.
- *Branch:* the argument. Without one, run in a clone or a worktree, that
  checkout is (re)opened (below). Run elsewhere, as from SUPER+N, or with
  `--new`, a prompt asks for it. A new branch starts from the main
  checkout's current branch.
- *Harness:* Claude Code by default; `--harness omp` for omp (DeepSeek
  through OpenRouter), or `codex`, `pi`, or any program. `TWD_HARNESS`
  changes the default. A reopened session keeps the harness it had.
- *Shell:* `--shell auto` picks irak in `cognominal---rak` worktrees, zsh
  elsewhere. irak runs the worktree's own `./rak` if it is built, else the
  one in `~/wt/cognominal---rak/rak`. Leaving irak drops back to zsh.
- *Attach:* from a tuios pane, the current client switches to the new
  session. From another terminal, tuios attaches in that terminal. From the
  desktop (SUPER+N), an attached client switches, or Ghostty opens on it.
  `--no-attach` leaves it detached (useful for agents and tests).

== With #kbd("SUPER+N")

A key binding cannot pass an argument, so the launcher asks instead:

+ *Repo.* SUPER+N starts outside any repo, so the launcher uses the repos
  tuios knows (the folders of your panes, and the repos of your worktree
  sessions). With one, it uses it. With several, a "Choose a repo" menu
  opens. With none, it stops: open a pane in the repo first.
+ *Branch.* An input box, "Worktree name (REPO)", asks for it. Type the
  name and press #kbd("ENTER"). #kbd("ESC") cancels.
+ The session opens on its four workspaces.

To skip both questions, run it in a pane inside the repo and give the
branch: `tuios-workspace-dev BRANCH`.

== Reopening a session

Run with no branch in a clone or a worktree, or given a branch already
checked out, in a worktree or in the clone itself, the launcher reopens
that checkout instead of making a worktree.
After you confirm (or with `--yes`), it closes the sessions open there and
lays out a new one under the same name, with the same harness unless
`--harness` says otherwise. What ran in the old panes is lost. So `twd`, in a
pane, rebuilds the session you are in: useful when
panes were closed or moved, or to restart a stuck agent with its tools.

Examples:

```sh
tuios-workspace-dev fix-heredoc                  # Claude, irak if in rak
tuios-workspace-dev --harness omp docs-links     # omp (DeepSeek)
tuios-workspace-dev --shell zsh docs-typo
```

== Doing it by hand

What the script does, for when a step needs changing:

```sh
S=$(tuios worktree new fix-x --repo ~/git/cognominal---rak --detach --json)
s=$(jq -r .session <<<"$S"); d=$(jq -r .path <<<"$S"); w=$(jq -r .window_id <<<"$S")
tuios move-window 4 -s $s -w $w; tuios set-workspace-name 4 irak -s $s
tuios send-text -s $s -w $w "./rak"$'\n'
tuios start-agent omp --name omp --workspace 1 --cwd $d -s $s
tuios new-window -s $s nvim --workspace 2 --cwd $d --no-focus -- nvim .
tuios new-window -s $s lg   --workspace 3 --cwd $d --no-focus -- lazygit
tuios set-workspace-name 1 omp -s $s   # and 2 nvim, 3 lg
tuios switch-session $s
```

Moving between the "tabs": #kbd("ALT+TAB") / #kbd("ALT+SHIFT+TAB") cycle
workspaces (Hyprland forwards them to tuios), and #kbd("ALT+1…4") jump
straight to one. #kbd("ALT+SPACE") #kbd("w") #kbd("N") also works.

// ---------------------------------------------------------------- 6
= LazyVim

LazyVim is Neovim with a curated config (`~/.config/nvim`). The leader is
#kbd("SPACE"). Press it and wait: which-key lists everything under it.

#table(
  columns: (auto, 1fr),
  [Keys], [Action],
  [#kbd("SPACE SPACE")], [*find files* (in the project root)],
  [#kbd("SPACE s g")], [*search in files*: live grep (root); #kbd("SPACE s G") from the cwd],
  [#kbd("SPACE /")], [the same grep, shorter],
  [#kbd("SPACE s w")], [grep the word under the cursor],
  [#kbd("SPACE f r")], [recent files],
  [#kbd("SPACE ,")], [switch buffer; #kbd("SHIFT+H") / #kbd("SHIFT+L") previous / next buffer],
  [#kbd("SPACE e")], [file explorer],
  [#kbd("SPACE s s")], [symbols in the file; #kbd("SPACE s k") key maps],
  [#kbd("g d") / #kbd("g r") / #kbd("K")], [definition / references / hover docs],
  [#kbd("SPACE c a") / #kbd("SPACE c r")], [code action / rename],
  [#kbd("SPACE g g")], [lazygit inside nvim (workspace 3 already has it)],
  [#kbd("SPACE l")], [Lazy, the plugin manager],
)

In tuios, nvim only gets keys in terminal mode. #kbd("ALT+SPACE") is the
tuios prefix, so it never reaches nvim. That doesn't matter, because
LazyVim's leader is plain #kbd("SPACE").

// ---------------------------------------------------------------- 7
= Agents

== Two harnesses, one split

#table(
  columns: (auto, auto, 1fr),
  [Harness], [Model], [Use it for],
  [Claude Code (`cx`)], [Opus 5.5], [hard or long work: the rak/rakudo compiler, design, anything driven by skills and memory, `/ship`],
  [omp (oh-my-pi), pi], [DeepSeek V4 Flash via OpenRouter], [cheap, high-volume work: quick edits, exploring, many agents at once (`tuios fan`)],
  [codex (`cy`), opencode (`c`)], [their own], [second opinions; rarely],
)

The launcher defaults to Claude Code. For cheap work, start the session
with `--harness omp`, or run `omp` in the zsh workspace.

== One rules file for every agent

```text
~/.config/claude/CLAUDE.md          the file, versioned in the dotfiles repo
  ^- ~/.claude/CLAUDE.md            Claude Code
       ^- ~/.codex/AGENTS.md        Codex
       ^- ~/.gemini/GEMINI.md       Gemini
       ^- ~/.config/opencode/AGENTS.md
       ^- ~/.pi/agent/AGENTS.md     pi
     (omp reads ~/.claude/CLAUDE.md and ~/.codex/AGENTS.md by itself)
```

`^-` means "links to". Until today the live file was not versioned, and
`~/.config/claude/CLAUDE.md` was an older copy that had drifted from it.

The rules, and why they exist:

- *Copy reusable paths and URLs with `wl-copy`.* I paste them right away.
- *pr-drafts.* Upstream work must not get lost or posted by accident. Every
  PR and issue has a draft and a status line, and nothing is posted unless
  I ask.
- *Tables fit an 80-column `glow -p`.* I read Markdown in a terminal.
- *No `/tmp` or scratchpad paths in durable files.* They get wiped, and the
  link breaks.
- *Clones in `~/git`, worktrees in `~/wt`.* See the worktrees chapter.
- *Remove merged worktrees, keep the branch.* Worktrees pile up otherwise.
- *Claude Code only:* rename the tuios pane on `/rename`, so the pane and
  the session have the same name.

== Skills

`~/.claude/skills` links to `~/.config/claude/skills`, and most entries
there link into `~/.agents/skills`, which other harnesses share.

- *Mine:* `pr-drafts`.
- *Installed:* a large engineering set (`grilling`, `tdd`,
  `diagnosing-bugs`, `research`, `prototype`, `codebase-design`, `pr`,
  `wizard`, ...), the Omarchy skills (`omarchy`, `omarchy-computer`,
  `omarchy-make-*`, ...), `tuios` (points to `tuios --skill`) and
  `superwhisper`.
- *Plugins and commands:* `/ship`, `/steward`, `/code-review`, `/simplify`.

== Memory and sessions

Claude Code keeps per-project memory in
`~/.claude/projects/PROJECT/memory/`. The rak project's memory holds the CORE build
memory cap, the mrak port to mutsu, the pending TEM default and the
rak/mrak feature pair. The memory cap for MoarVM stress tests lives in
the moarvm project, and the worktree rule and harness split in the `~/wt`
one. `lss` lists named Claude
sessions across all projects. `omp-grep` searches omp transcripts.

== To improve

- #done `CLAUDE.md` is versioned in `~/.config/claude`, has the worktree
  rule, and ends with a Claude-only section.
- #proposed Write down the harness split as a rule only if I catch myself
  starting Claude for trivial work. For now it lives here.

// ---------------------------------------------------------------- 8
= btop or htop

*Keep htop as the default* for "what's eating the CPU, kill it". It's one
screen, F-keys, nothing to learn. *Use btop when history or I/O matters.*
htop shows *now*, and btop shows *the last minute*, along with disks,
network and GPU.

btop felt worse partly because my config showed only the memory box. It
now shows `cpu mem net proc` (keys #kbd("1")–#kbd("4") toggle them, and
#kbd("5") the GPU). Open it with #kbd("SUPER+CTRL+T").

== When to reach for btop

+ *A build is slow and I don't know why.* rakudo's `make`, `cargo build`
  in mrak (a 17 GB `target/`), `upgit` over 56 repos. The CPU graph shows
  whether all cores are busy or one is (the CORE setting compile is a
  single process). The disk I/O graphs (#kbd("d"), #kbd("i")) show whether
  it waits on the SSD.
- *Memory climbs.* A runaway moar process (the 45 GB `run 'yes'` incident),
  or an agent leaking. btop's memory graph shows the *slope* while there is
  still time to act. htop only shows the current value.
- *An agent is "working" but nothing happens.* Filter with #kbd("f")
  (`omp`, `claude`, `moar`) in tree view (#kbd("e")). See which child is
  busy, and #kbd("ENTER") for its details (command line, threads, I/O).
  Then signal it (#kbd("t") SIGTERM; with `vim_keys`, #kbd("K") for SIGKILL;
  #kbd("s") any signal).
- *Network.* `clone`, `upgit`, OpenRouter calls, `gh` searches: the net box
  shows whether a hang is the network.
- *GPU.* The Arc 140V's load and memory, when something renders or runs a
  local model.
- *Battery.* btop shows battery drain next to CPU load, to see what costs
  power.

== When htop is still better

Quick kill (#kbd("F9")), changing priority (#kbd("F7")/#kbd("F8")),
following one PID (#kbd("F")), strace (#kbd("s")) and lsof (#kbd("l"))
on the selected process, and sorting by any column with a click. Both
filter (htop #kbd("F4"), btop #kbd("f")) and show trees (htop #kbd("F5"),
btop #kbd("e")).

// ---------------------------------------------------------------- 9
= zsh and irak

`~/.zshrc` is a zsh port of Omarchy's bash setup, with starship, zoxide
(`cd` is `zd`), eza and fzf, plus tuios OSC 133 marks so tuios knows where
each command starts and ends.

#table(
  columns: (auto, 1fr, auto, 1fr),
  [Alias], [Runs], [Alias], [Runs],
  [`cx`], [Claude Code, auto mode], [`clc`], [`claude -c` (continue)],
  [`cy`], [codex], [`c`], [opencode],
  [`e`], [nvim], [`lg`], [lazygit],
  [`t`], [tuios], [`tw`], [`tuios worktree`],
  [`twd`], [`tuios-workspace-dev`], [`tsl`], [`tuios ls`],
  [`r`], [`rg --pretty`], [`g`], [grep (not git!)],
  [`a`], [`alias`], [`ai`], [Omarchy agent],
  [`ff`], [fastfetch (overrides the fzf `ff`)], [`tl`], [tldr],
)

== irak

irak is the rak REPL: `./rak` with no arguments, run in a built rak
worktree. It has a line editor with history, #kbd("CTRL+R") searches it
with atuin, and #kbd("ALT+X") opens its command palette. `IRAK_TEM=0`
turns off the inline TEM. Tutorials (en, fr, ru) are in
`rak-docs/irak-tutorial*.md`, and the cheat sheet is
`rak-docs/CHEATSHEET.md`. In the launcher, workspace 4 is irak in rak
worktrees.

== To improve

- #done Removed eight dead or shadowed aliases (`h`, `tdl` `ic` `ix`
  `icx`, and the first definitions of `a`, `r`, `t`, `g`). The old file is
  in `~/.zshrc.bak-2026-12-18`.
- #pending *`eff` is broken.* It runs `$EDITOR "$(ff)"`, and by then `ff` is
  fastfetch, not the fzf picker. Rename the fastfetch alias (`fft`?) so `ff`
  stays the picker, or point `eff` at fzf directly.
- #proposed Version `~/.zshrc` in `~/.config` with a link back, the way
  `CLAUDE.md` is now.
- #proposed Put irak on `PATH` (`~/bin/irak` running the rak worktree's
  `./rak`).

// ---------------------------------------------------------------- 10
= `~/bin`

Every script has `--help` and a tldr page (`tldr NAME`, installed by
`install-tldr-pages`). `~/.config/bin/README.md` has the details.

#table(
  columns: (auto, 1fr),
  [Script], [Purpose],
  [`tuios-workspace-dev`], [worktree + tuios session with harness, nvim, lg, zsh/irak],
  [`clean-tuios`], [remove worktree sessions whose branch is merged],
  [`twin`, `tog-h`], [pick and focus a tuios pane; minimize/restore one],
  [`clone`, `charm-git-repos`], [clone into `~/git/OWNER---REPO`; browse a user's repos],
  [`upgit`, `scan-for-git-repos`], [pull every clone; link stray repos into `~/git`],
  [`fzg`, `fzglow`], [pick a repo and open nvim; pick a Markdown file and glow it],
  [`view-repo`, `recent-commits`], [GitHub page; my latest commits everywhere],
  [`lss`], [named Claude Code sessions, newest first],
  [`omp-grep`], [search omp transcripts (with a preview)],
  [`jq-shell`], [interactive jq pipeline REPL],
  [`link-omarchy-plugins`], [link my Omarchy plugins into `~/git`],
  [`from-omarchy-shell`, `omarchy-shell-aur-deps`], [shell process ancestry; AUR deps of the shell],
  [`get-gh-api-token`, `test_anthropic`, `test_openai`], [token setup; API smoke tests],
  [`emoji-gif`], [animated emoji over an image],
)

== To improve

#pending Delete these dead files:

- `zlock` (zellij is not installed).
- `dangling` and `dangling.ts`, and `dot` (old helpers).
- `codex-session` (replaced by tuios worktrees).
- `clone-gh-user` (it clones to `~/git/USER/REPO`, which breaks the
  convention; `charm-git-repos` covers it).
- `tuios` and `tuios-web` (old builds), `sveltejs_repos.json`,
  `sveltejs_errors.log`, `old/`, `.crush/`.

#proposed The `~/.config` repo has about 190 uncommitted changes. Go through
them once and commit or discard them, so that the dotfiles repo shows the
real state again.

// ---------------------------------------------------------------- 11
= All improvements <improvements>

#table(
  columns: (auto, 1fr, auto),
  [\#], [Change], [State],
  [1], [Launcher: `--harness`, `--shell` (irak in rak), `--no-attach`; workspaces harness/nvim/lg/shell], [#done],
  [2], [#kbd("SUPER+N") runs the launcher], [#done],
  [3], [Worktrees from `~/git` moved to `~/wt`, with tuios sessions; pr-drafts updated], [#done],
  [4], [Upstream rakudo and mutsu cloned into the freed `~/git` names], [#done],
  [5], [`CLAUDE.md` versioned, worktree rule, Claude-only section], [#done],
  [6], [btop shows cpu, mem, net and proc], [#done],
  [7], [Dead and shadowed zsh aliases removed], [#done],
  [8], [One tuios binary (`/usr/bin`); daemon restart at a quiet moment], [#pending],
  [9], [Delete dead `~/bin` scripts and files], [#pending],
  [10], [Delete `~/wt/scratch-repo`, `~/wt/test`, the tuios/claude `.bak` files], [#pending],
  [11], [Fix `eff` vs `ff`], [#pending],
  [12], [#kbd("ALT+1…9") reach tuios in Ghostty (never blocked)], [#done],
  [13], [Version `~/.zshrc`; irak on `PATH`], [#proposed],
  [14], [Commit or discard the ~190 pending changes in `~/.config`], [#proposed],
  [15], [`init.defaultBranch = main`], [#proposed],
)

// ---------------------------------------------------------------- appendix
#set heading(numbering: none)
= Cheat sheet

#set text(size: 9.5pt)
#grid(
  columns: (1fr, 1fr), gutter: 14pt,
  [
    *Omarchy*
    #table(
      columns: (auto, 1fr),
      [#kbd("SUPER+N")], [new worktree session],
      [#kbd("SUPER+CTRL+RETURN")], [tuios],
      [#kbd("SUPER+RETURN")], [terminal],
      [#kbd("SUPER+SPACE")], [Omarchy menu],
      [#kbd("SUPER+K")], [all bindings],
      [#kbd("SUPER+CTRL+T")], [btop],
      [#kbd("SUPER+1…0")], [workspace],
      [#kbd("SUPER+W")], [close window],
      [#kbd("SUPER+M")], [minimize],
    )
    *tuios*
    #table(
      columns: (auto, 1fr),
      [#kbd("ALT+SPACE")], [prefix],
      [#kbd("ALT+A")], [session switcher],
      [#kbd("ALT+TAB")], [next workspace],
      [#kbd("ALT+ESC")], [window mode],
      [#kbd("i")], [terminal mode],
      [prefix #kbd("c") / #kbd("x")], [new / close window],
      [prefix #kbd("d")], [detach],
      [prefix #kbd("o") / #kbd("O")], [needs me / agent done],
      [prefix #kbd("P")], [command palette],
      [prefix #kbd("?")], [help],
    )
  ],
  [
    *LazyVim*
    #table(
      columns: (auto, 1fr),
      [#kbd("SPACE SPACE")], [find files],
      [#kbd("SPACE s g")], [search in files],
      [#kbd("SPACE s w")], [grep word],
      [#kbd("SPACE ,")], [buffers],
      [#kbd("SPACE e")], [explorer],
      [#kbd("g d") / #kbd("g r")], [definition / references],
      [#kbd("SPACE c a")], [code action],
      [#kbd("SPACE g g")], [lazygit],
    )
    *btop*
    #table(
      columns: (auto, 1fr),
      [#kbd("1")–#kbd("5")], [cpu mem net proc gpu],
      [#kbd("f")], [filter], [#kbd("e")], [tree],
      [#kbd("ENTER")], [details],
      [#kbd("t") / #kbd("K") / #kbd("s")], [term / kill / signal],
    )
    *Shell*
    ```sh
    twd BRANCH             # tuios-workspace-dev
    twd                    # in a checkout: (re)open its session
    tuios worktree ls      # state of all
    clean-tuios -n         # merged, dry run
    clone USER/REPO        # into ~/git
    cx  # Claude    omp  # DeepSeek
    ```
  ],
)
