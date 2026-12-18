
# Part 19. mrak in a browser: what mutsu and tuios allow

The parts before this one are the context for this one. A terminal is
a kernel object (Parts 1–7), a stream of escape sequences (8–12), an
emulator and a multiplexer (14–15), and, in Part 18, buffers that a
program in user space can build. Section 18.23 took the kernel away:
tuios-wasm and mutsu-wasm, each faking a different part of it in a
browser tab. This part asks what can be built from them for **mrak**,
rak on mutsu, and what cannot. It is a plan, and it will grow; what is
measured says so, and the rest is design.

mrak is the rak language (Raku mixed with shell syntax) parsed by
mutsu's Rust parser. Its interactive front end in a terminal is
**irak**, rak's REPL; **imrak** is the same front end for mrak. The
question running through the part is how much of irak a page can
be, and so what imrak can be in a browser.

### 19.1 Two pages and a demo

Three pages are involved:

- **mutsu's REPL page**, `repl.html` on tokuhirom.github.io/mutsu
  [52]. A text `<input>` over a log of results, one mutsu `Repl` in
  a Web Worker, a history kept in `localStorage`, ↑/↓ and Ctrl-L
  handled by the page, and a row of "Try" buttons. A run's output
  comes back as one string when the line has finished (18.23).
- **The goal: `mrak.html`**, a page beside mutsu's, with the same
  `?lang=` choice: the REPL page again, with the interpreter in rak
  mode and as much of irak as a page can hold. It was first meant
  for cognominal.github.io/mutsu/mrak.html, but the fork of mutsu is
  now named `mrak`, so its GitHub Pages site would be under
  cognominal.github.io/mrak/; a `/mutsu/` path needs a repository of
  that name.
- **The Svelte demo**, `site-mrak` on the `mrak` branch of
  cognominal/mrak [60]. `deploy-pages.sh` publishes it at
  cognominal.github.io/mrak/; on 18 December 2026 it had not been
  run, and the repository had no `gh-pages` branch. Svelte
  5 and Vite around mutsu's wasm, with one export added for mrak,
  `forceRakMode()`. It has two views. The **Playground** runs a
  program twice, as rak and as plain Raku, in two workers, and the
  difference is the demonstration. The **irak session** keeps one
  interpreter, a line at a time. Both stay mounted, so a session
  survives a trip to the Playground. A worker boots when it is first
  needed, and is terminated after 20 seconds or a trap.

`mrak.html` and the irak view of `site-mrak` are the same idea in two
shapes, a plain page beside mutsu's and a view of an application.
What follows holds for both.

#### Web Workers

A **Web Worker** is a script that the browser runs on a thread of
its own, beside the page. A page has one main thread, which runs its
JavaScript and also lays out, paints and handles every click and
key. A long computation there freezes the page; in a worker it
freezes nothing. A worker has its own global scope, with no `window`
and no DOM, so it cannot touch the page. It talks to the page only
by messages: `postMessage` on one side, `onmessage` on the other,
with the data copied (or transferred) and never shared. The page can
kill it at any moment with `worker.terminate()`, even in the middle
of a loop.

This is the kind called a *dedicated* worker, owned by one page.
There are two others: a *shared* worker, which several pages of one
site can talk to, and a *service worker*, which sits between a site
and the network and answers its requests; `coi-serviceworker` (19.5)
is one of those, and runs no code of the page's.

mutsu's REPL page uses a worker this way [52]:

- `WorkerClient` (`site/assets/worker-client.js`) starts
  `wasm-worker.js` as a module worker. Each request is a message
  with an `id` and an `action`: `boot`, `reset`, or code to run with
  `mode` `line` or `block`.
- The worker answers `boot` by loading `mutsu.js` and its wasm and
  making one `Repl`. A line goes to `evalLine`, a block to
  `evalBlock`, and the result goes back as one message: output,
  value and whether the input is incomplete.
- If the code throws, the worker answers with the error and closes
  itself. If no answer comes in 30 seconds, the client terminates
  the worker ("Execution timed out"). Either way the next request
  boots a new worker, with a new interpreter: the session's
  variables are gone.

The worker is what makes the page safe. wasm cannot be interrupted
from outside: an endless loop in Raku is an endless loop in the wasm
code, and only terminating its thread stops it. Each worker also
owns its own wasm instance, with its own memory and Rust globals, so
a trapped or poisoned interpreter is thrown away whole. That is why
`site-mrak` runs mrak and plain Raku in two workers: `forceRakMode()`
sets a global flag, and only a separate instance keeps it from
the other.

What a worker does not give is a second thread to mutsu. Inside the
worker the wasm still has one thread, the worker's, and
`std::thread::spawn` traps (18.23). And since nothing is shared, a
worker cannot stop and wait for the page to answer. That needs
memory shared between them, `SharedArrayBuffer`, which needs the
headers of 19.5; it is why a program in a worker cannot read
`$*IN` while it runs (19.7).

### 19.2 irak without TEM

irak has two ways to talk to a terminal. **TEM**, terminal editor
mode, is the default where it can run: irak keeps a transcript of
submissions and redraws a *live region* under the last one, with a
stages line under each pipeline stage, an expr line about the token
under the cursor, a status line, long outputs folded, and a
transcript browser on the alternate screen. Without TEM
(`IRAK_TEM=0`, `tem = false` in the config, or a dumb terminal), irak
reads a line with Terminal::LineEditor and writes its output straight
to the terminal.

A page like `repl.html` has the shape of the second. It is not a
terminal: no cursor addressing, no screen size, no stream of keys
(18.23). One line goes in and its output comes back. The `<input>`
plays Terminal::LineEditor. So `mrak.html` can honestly be described
as irak with `IRAK_TEM=0`, the page acting as the line editor. Three
things keep it from being more than a description:

- **It is not irak's code.** irak is `REPL.rakumod` in rak, Raku
  code on rakudo. The page runs mutsu's own REPL core in rak mode,
  as `site-mrak`'s README says. It behaves like irak without TEM; it
  does not run irak with `IRAK_TEM=0`.
- **irak's line mode could not run there anyway.**
  Terminal::LineEditor reads raw keys from `$*IN`, and in mutsu-wasm
  `$*IN` is at its end before the program starts (18.23).
- **Some of line mode needs a terminal.** OSC 133 marks (18.16),
  highlighting while typing, Tab completion, atuin's history search
  and `RAK_PAGER` are terminal features. In a page each one is
  rebuilt in JavaScript or dropped.

### 19.3 History examples and Try buttons

Both REPLs teach by offering lines that are not yet run:

- **irak's history examples.** `%REPL-HISTORY-EXAMPLES` in
  `REPL-TEM.rakumod` holds about eleven lines, in English, French and
  Russian. The code is the same in every language; only the trailing
  `# ` comment, which says what the line shows, is translated. irak
  puts them on the ↑/↓ history on a first session, and again from
  its palette ("History: add examples"). They belong to the session
  and are never saved.
- **mutsu's Try buttons.** `repl.html` makes one button per line of
  `REPL_LINES` (in `site/content/examples.js`). A click puts the line
  in the input, focused, without running it. The lines build on each
  other (`my $fib = …`, then `$fib[^12]`), and carry no comment.

It is one idea in two places: the browser shows it as buttons, the
line editor hides it in the only place it has, the history. For
`mrak.html` this means:

- **One list.** The buttons come from irak's examples, extracted at
  build time or, better, kept in a data file that both
  `REPL-TEM.rakumod` and the page read, so that they cannot drift.
- **The comment is the label.** A button shows the code and the
  translated comment, in the language of `?lang=`. irak has en, fr
  and ru and mutsu's site en and ja, so a missing language falls
  back to English.
- **Both places.** The examples also go on the ↑/↓ history, and, as
  in irak, are not written to `localStorage`.
- **Some examples need files.** Two of them write and read
  `/tmp/team.json` (`>file.json`, `</tmp/team.json | …`). In
  mutsu-wasm they fail (18.23) until files exist (19.7). An example
  is marked with what it needs, and the page hides or greys out the
  ones it cannot run.

### 19.4 TEM's record without a terminal

TEM draws a **submission record**: the input, its stages, the types
the expr line names, the output, the status. The record is separate
from the drawing; rak's glossary says that TEM draws it and that "a
later notebook would show the same record". A page can draw that
record in HTML instead of faking a terminal:

- the stages line as a row of labels under each pipeline stage;
- the expr line as a tooltip on the token under the cursor;
- a long output folded, opened with a click;
- the transcript browser as the page itself, which scrolls.

This is the browser's answer to TEM, and it needs no streaming and
no terminal: mutsu's batch `Repl` is enough, if it returns the
record (stages and types) next to the output. It needs that one
change in mutsu-wasm, and nothing from tuios. It is a better fit for
a page than xterm.js, whose only advantage is that TEM's own code
would draw it, which mutsu cannot run (19.2).

### 19.5 A static folder or a server

Everything so far runs from a **static folder**: GitHub Pages serves
files and nothing else. A **server** can do two more things: set
headers, and run programs. The difference decides what each step
below can use.

| Need | Static | Server |
|------|--------|--------|
| wasm, workers | yes | yes |
| `.br` served | no | yes |
| COOP, COEP | no | yes |
| threads | no | yes |
| real ptys | no | yes |
| visitors | anyone | trusted |

Notes on the table:

- **What a static folder holds.** `site-mrak`'s `dist/` uses
  relative URLs, and `deploy-pages.sh` pushes it, with a
  `.nojekyll`, as the one commit of a `gh-pages` branch. tuios-wasm's
  `build.sh out/` writes the same kind of folder (18.23). Both work
  on GitHub Pages as they are.
- **Compression.** GitHub Pages cannot answer `tuios.wasm` with
  `Content-Encoding: br`, so tuios's page fetches `tuios.wasm.gz` and
  unpacks it with a `DecompressionStream` (18.23). mutsu's
  `mutsu_bg.wasm` is 44 MB raw and 13.6 MB gzipped (build of
  1 December 2026); a page that loads both programs must show
  progress, and load tuios only when it is asked for (19.6).
- **Headers.** `SharedArrayBuffer`, and so `Atomics.wait` and
  threads in wasm, need the COOP and COEP headers. A server sends
  them. A static folder can only fake them with a service worker
  (`coi-serviceworker`), at the cost of a reload on the first visit.
  This is the line between a page whose programs can wait for input
  and one whose programs cannot (19.7).
- **Real ptys.** With a server the whole of Part 18 is back.
  `tuios-web` runs the native tuios on real ptys and streams it to
  xterm.js [55]. In one of its panes runs the real irak, on rakudo,
  with TEM: the true terminal that no static page can be. Its price
  is in its own flags. It needs a machine that keeps it running, and
  beyond localhost TLS (`--auto-tls`, or `--cert` and `--key`) and a
  password (`--random-password`, `--password-file`); `--no-auth`
  says that "anyone who reaches the port gets a shell".
- **Visitors.** So the server is for you and people you trust, or
  for a demo locked in a container with `--read-only` or a
  restricted shell. A public demo of mrak is a static page: mutsu
  fails each call to the system cleanly (18.23), which is exactly
  the sandbox a stranger's code should run in.

So there are three ways to host mrak, from least to most:

1. **A static page with mutsu alone:** `mrak.html` and `site-mrak`
   today. Public, free, a REPL in line mode.
2. **A server that only sends headers:** the same files, plus
   threads and input that waits. Still no program of the host's
   runs; it could be any static host that lets one set headers.
3. **A server with ptys:** tuios-web and native rak. The real thing,
   but not for strangers.

The host is one choice and the front end another. Of the pages so
far, only tuios draws with **xterm.js**: tuios-wasm and tuios-web
both load sip's `webterm.js`, which is xterm.js with its WebGL addon
(18.23). mutsu's site and `site-mrak` load no terminal emulator at
all: an `<input>` and a log of text are all a finished output string
needs. A third front end, xterm.js alone with a line discipline in
JavaScript, is possible without tuios; 19.9 compares the three.

### 19.6 Step A: mrak in a tuios-wasm pane

The remaining sections are a plan in three steps, each useful alone.
This first one uses only what tuios and mutsu already have, and runs
from a static folder.

Add `mrak` to webshell's command table. Like the event sink, it is a
function variable that `main_js.go` sets, so webshell stays pure Go
and its native tests keep running. The function hands a line to a
JavaScript function, which posts it to a worker running `Repl` after
`forceRakMode()`, and waits for the answer. A call from Go to
JavaScript must not wait inside a `js.FuncOf` callback, because that
deadlocks Go's event loop; the command waits on a channel in its own
goroutine, and the callback only sends the answer down it.
`mrak -e CODE` runs a program. `mrak` alone runs a session: webshell's
line editor reads the lines, `incomplete` from `evalLine` chooses the
continuation prompt, and the output arrives one line of input at a
time. Ctrl-C terminates the worker and starts a new one. This is
19.2 again, irak without TEM, but in tuios's windows, next to
webshell's `ls` and `cat`, with its layouts and its file rail.

The work is split between the two projects:

- **In tuios:** the `mrak` command in `internal/webshell`, and in
  `cmd/tuios-wasm` the JavaScript function it calls, which the page
  provides.
- **In site-mrak:** a third view, **tuios**, that loads tuios-wasm
  from the files `build.sh` writes, and connects that function to
  the mrak worker the irak session already uses.

The view must load only when it is opened. The page then holds two
wasm programs: tuios's, over 25 MiB raw, and mutsu's, 44 MB raw. A
visitor who never opens the tuios view should not pay for tuios's.

### 19.7 Step B: standard streams and files

Three changes to mutsu-wasm, each behind its `wasm` feature:

- **Streaming output.** A callback for stdout and one for stderr in
  place of the string collected at the end. The worker posts each
  piece to the page or to tuios, so a long loop shows its lines as
  it prints them. Static folder: yes.
- **Files.** Each run carries the files of the directory it starts
  in, and returns the ones it wrote; webshell applies them and
  announces them with `files.changed`, and `mrak.html` keeps them in
  the page. This is copy-in, copy-out, the way a batch job sees a
  disk, and it is enough for the history examples of 19.3. A file a
  program reaches by a computed path is missing; a live view would
  need a synchronous call from the worker, which is the next point.
  Static folder: yes.
- **Input.** A program that reads `$*IN` while it runs needs a read
  that waits. A worker can wait with `Atomics.wait` on a
  `SharedArrayBuffer`, which needs the headers of 19.5: a server, or
  `coi-serviceworker` on a static folder. The other way is JSPI
  (JavaScript Promise Integration), standardised in 2025, which lets
  synchronous wasm suspend on a JavaScript promise and needs no
  header [59]. Chrome has shipped it since version 137; Firefox turns
  it on by default from 153. Until both can be relied on, input that
  is known in advance is enough for pipelines: `ls | mrak -e '...'`
  gives mrak the output of `ls` as its whole stdin.

Another way to get these is to build mutsu for WASI (`wasm32-wasip1`)
and run it under `browser_wasi_shim` [57]. Rust's `std::fs` and
`std::io` then work unchanged, `fd_write` streams the output, and the
shim's in-memory directory is the copy that is carried in and out.
It is the less code of the two, but it leaves `wasm-bindgen`, which
mutsu's site and npm package depend on, and nobody has yet built
mutsu for that target.

### 19.8 Step C: processes

In mrak a pipeline runs its commands with `run` and `Proc`. In the
browser, `run` would ask the host to run one of webshell's commands,
with a `TTY` that captures what it prints, and return its output and
status. When mrak's code waits for the result, the call is
synchronous again, so it needs the waiting of 19.7. Until then the
direction can be turned round: webshell parses the pipeline, runs its
own commands, and gives mrak only its own stage, with the input
already known. Outside tuios there are no commands to run: in
`mrak.html`, `run` keeps failing, and says so.

After A, mrak runs in a pane next to tuios's fake shell. After B it
reads and writes the same files as `ls` and `cat`. After C,
`ls | grep go` in rak syntax works in the tab, with the commands
coming from webshell and the language from mutsu.

### 19.9 What can and cannot be done

| Feature | Static now | Later | Server |
|---------|-----------|-------|--------|
| line mode | yes | yes | yes |
| examples | yes | yes | yes |
| record (19.4) | no | mutsu | yes |
| streaming | no | B | yes |
| files | no | B | yes |
| `$*IN` | no | B, JSPI | yes |
| tuios panes | no | A | yes |
| processes | no | C, toy | yes |
| TEM | no | no | yes |
| strangers | yes | yes | no |

Notes on the table:

- **Later** is a static folder after the step named: A, B and C are
  19.6 to 19.8, and "mutsu" is the record of 19.4.
- **TEM is never static.** It is a full-screen terminal program that
  redraws, streams and needs the screen size, and it is rak's Raku
  code, which mutsu does not run. In a static page the record of
  19.4 takes its place.
- **Processes stay toys.** After C, `run` reaches webshell's Go
  commands, not programs; a real `grep` needs a server, or a machine
  emulated in wasm (18.23).
- **Strangers** is the last row and the reason for the others: what
  a public page can do is what runs in the tab, and a server that
  runs real programs is not for the public.

#### Which front end, and xterm.js

imrak can reach the screen in four ways:

| Front end | xterm.js | Needs | Static |
|-----------|----------|-------|--------|
| input, log | no | nothing | yes |
| tuios-wasm | sip's | A | yes |
| xterm-pty | yes | B | yes |
| tuios-web | sip's | ptys | no |

Notes on the table:

- **An input and a log.** `repl.html` and `site-mrak` today. The
  page is the line editor (19.2) and the output is text in the page.
  No escape sequence means anything, and none is needed: mutsu-wasm
  returns a finished string (18.23). The record of 19.4 is drawn in
  HTML, which is where this front end goes furthest.
- **A tuios-wasm pane.** Step A (19.6). xterm.js comes with tuios,
  which keeps its own screen for each pane and lets xterm.js draw
  what it composes: two emulators in the tab. imrak gets windows,
  layouts and webshell's files, and is still in line mode.
- **xterm.js with xterm-pty.** No tuios: xterm.js draws one
  terminal, and xterm-pty (Yusuke Endoh) puts a pty between it and
  the program, with a line discipline written in JavaScript [58]. Its
  core is a JavaScript `openpty()`: the master side is xterm.js, the
  slave side has `write`, `read` and `onReadable`, as a program
  would see a tty. mutsu's worker would write its output to the
  slave and read its lines from it. This is the closest a static
  page comes to a true tty, and it pays off only after step B
  (19.7). Before it, xterm.js would show a finished string, which
  the log already does. Two limits: xterm-pty's ready-made
  integration is for Emscripten programs, and mutsu is built with
  `wasm-bindgen`, so the worker would call the generic API itself;
  and a program in a worker that waits for a key needs, in
  xterm-pty's own words, `SharedArrayBuffer` and "the cross-origin
  isolation headers", the headers of 19.5. JSPI is the way round
  them (19.7).
- **A tuios-web pane.** On a server, sip's xterm.js draws a native
  tuios, and the program in the pane is real irak on a real pty:
  TEM, its two screens and its status line, as on the desktop.

What xterm.js gives is a terminal: escape sequences, a cursor, the
two screens, a size, a stream of keys. What it cannot give is TEM.
TEM is rak's Raku code, which mutsu does not run (19.2). With
xterm-pty and step B, a TEM for imrak would be new code, in Rust in
mutsu or in JavaScript in the page, drawing the same record as
irak's TEM into xterm.js. That is the most a static page can do;
the record in HTML (19.4) is the least it should do.
