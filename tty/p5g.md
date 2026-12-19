
# Part 20. Input syntax and highlight syntax

This part is a proposal, not rak's rule. It asks how one character,
the vertical bar, can mean two things in rak without the reader
having to know a rule to tell them apart. The answer it explores is to
separate two layers of syntax: the one that is typed and saved, and
the one that an editor or a terminal shows. It uses everything the
document has said about what a terminal can show (Parts 9 and 10),
and it applies to every front end of Part 19.

### 20.1 One bar, two meanings

In a shell, `|` is the pipe. In Raku, an infix `|` builds an `any`
junction: `$x == 1|2` is true when `$x` is 1 or 2. rak is both, and
ADR 0011 of rak settles the clash by giving the bar to the shell
[60]:

- an infix `|` is always the **pipe**, after any first stage, spaced
  or not, outside brackets, quotes and regexes;
- a junction is written `any(…)`, and `$x == 1|2` pipes `$x == 1`
  into `2`;
- a `|` that cannot be a pipe, as in `say(1 | 2)`, is a compile-time
  error that says so.

Many other bars keep their Raku meanings: the slip prefix (`f |@a`,
`(|@a, 3)`), `||`, `+|`, `~|`, `?|`, `(|)`, a signature's `|c` and a
regex's alternation. ADR 0011 rejected a new spelling for the
junction (`|||`, `∨`, a word such as `anyof`) because junctions are
rare in shell-like code. The price is that the junction infix is
gone.

### 20.2 Two layers

The proposal is to give the two meanings two spellings in the file,
and one look on the screen:

- **Input syntax** is how rak code is typed, saved, diffed and read
  by the parser. It must be unambiguous and plain ASCII, and readable
  with no help: by `cat`, in `git diff`, on GitHub, in irak's line
  mode. In it, `|` is the pipe and `\|` is the operator, the `any`
  junction infix.
- **Highlight syntax** is how an editor or a terminal presents the
  same text. Both bars are shown as `|`: the pipe in **bold**, the
  operator like every other operator, and the backslash hidden.

So the file holds

```
ls | grep rak | elems
$x == 1 \| 2
```

and LazyVim shows the first line with two bold bars and the second as
`$x == 1 | 2`, its bar in the operator's colour. The two spellings
keep the input readable when nothing highlights it; the highlight
keeps the screen free of a backslash that a reader does not need.

### 20.3 The model: Markdown in LazyVim

Markdown already lives on two layers, and LazyVim shows how an editor
can serve both:

- **The file holds the input syntax.** `**word**` is bold,
  `` `code` `` is code, `# Title` is a heading. Any reader can read
  it, and every tool can diff it.
- **The editor shows the highlight syntax.** render-markdown.nvim
  draws headings, bullets, code blocks and tables in the buffer, and
  hides the markers: the asterisks of `**word**` disappear and the
  word is bold. It renders in normal, command and terminal mode
  (`render_modes = { 'n', 'c', 't' }`); in insert mode the raw text
  comes back. Its `anti_conceal` setting also shows the raw text on
  the cursor line, so what is being edited is always what is saved.
- **The bar has a precedent.** In a GitHub Markdown table, `|`
  separates the columns and `\|` is a literal bar inside a cell.
  render-markdown.nvim draws the separators as box-drawing lines
  (`│`), and Neovim's Markdown highlighting hides the backslash of
  any escape:

  ```
  ; Conceal backslash in backslash escapes
  ((backslash_escape) @conceal
    (#offset! @conceal 0 0 0 -1)
    (#set! conceal ""))
  ```

The rule proposed for rak is the same as Markdown's table rule. The
bare bar is structure: it separates columns there, and joins stages
here. The escaped bar is content: a character in a cell there, an
operator inside an expression here.

### 20.4 Who decides which bar

A Markdown table can be found by a grammar of a few lines. A rak pipe
cannot. Whether a `|` is the pipe, the operator, a slip, half of `||`
or a regex's alternation depends on what precedes it, and ADR 0011's
own implementation scans the statement before parsing it to decide.
A highlighter that guesses with regular expressions will be wrong
exactly where the reader most needs it to be right.

So the highlight must come from the parser. In Neovim that gives two
ways:

- **LSP semantic tokens.** A language server built on the parser
  that runs the code (mutsu's, for mrak) tags each token with a type
  and modifiers. The pipe could be an `operator` with a `pipe`
  modifier, and Neovim maps it to a highlight group such as
  `@lsp.typemod.operator.pipe`, linked to a bold group. The parser
  that decides is the one that runs, so the two cannot disagree.
- **A Tree-sitter grammar for rak**, with a highlight query. It is
  faster and needs no server, but it repeats ADR 0011's rule in a
  second grammar, which will drift from the first.

Hiding the backslash is a separate job. LSP colours text but cannot
hide it. Hiding is Neovim's *conceal*, set by a Tree-sitter query as
above or by a plugin through extmarks, as render-markdown.nvim does.
`concealcursor` and anti-conceal decide where the raw `\|` comes
back: on the cursor line, and in insert mode. A yank copies the
buffer's text, that is the input syntax, with its backslash.

### 20.5 Bold on a terminal

In a terminal, bold is SGR 1 (9.4). It is a weak signal on its own:

- many terminals drew bold as a brighter colour, and some still do,
  or offer it as an option (10.1);
- some fonts have a bold that differs little from the regular weight
  at small sizes;
- bold says "important", not "pipe", until the reader learns it.

So the pipe should be bold *and* have a class of its own, with a
colour. irak already has the means. Its input field is coloured by
classes, each a list of SGR parameters, overridden by the
`[highlight]` table of `irak.toml` [60]:

```
keyword      = "1;3;95"
routine      = "34"
command      = "1;4;33"
naked-string = "32"
variable     = "3;96"
```

There is no class for operators, nor for the pipe. The proposal adds
two: `operator`, and `pipe`, by default `"1"` plus a colour. A
reader who wants bold alone, or no difference at all, changes one
line.

### 20.6 The same highlight everywhere

The classification is made once, by the parser, and each front end
presents it in its own way:

- **LazyVim:** semantic tokens and conceal (20.4).
- **irak, line mode:** Terminal::LineEditor's input field, with the
  `pipe` class.
- **irak, TEM:** the same field, and the stages line under each
  stage, so the bold bars mark the joints between the stages it
  labels.
- **A page (Part 19):** the submission record of 19.4 carries the
  token classes, and HTML draws the pipe with `<b>` or a CSS class.
  In xterm.js the same SGR 1 as in a terminal.
- **Everywhere else:** `cat`, `git diff`, GitHub, mutsu's REPL page.
  They show the input syntax, which was made to be read without
  help.

### 20.7 What it costs

- **It reopens ADR 0011.** `\|` is a fourth candidate its considered
  options do not list. For it: it is typed with two keys, it cannot
  be misread as `||`, and it has the Markdown precedent. Against it:
  a new spelling for a need the ADR judged rare. It needs an ADR of
  its own.
- **The backslash has meanings already.** In Raku, `\` before a term
  makes a capture, `\(1, 2)` or `\$x`; the parser must keep `\ |@a`
  (a capture of a slip) apart from `\|`. In a regex `\|` is a literal
  bar, and stays one: like the pipe, the operator does not exist
  inside a regex.
- **Two spellings to search.** `grep '|'` finds both, and a search
  for the operator alone must look for the backslash.
- **The highlight is not the language.** Without the parser behind
  it, an editor shows the input syntax as it is, and that must be
  enough. The bold pipe is a help, never a requirement.

What it buys is a pipe that the eye finds at once, the junction infix
back for those who want it, and the same distinction in the editor,
in irak and in the browser.
