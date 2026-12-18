
### 18.18 script and its timing files

`script` is the oldest recorder (17.6). The util-linux version writes
up to three files: the output, the timing, and with `--log-in` the
keys typed [43]. Two recordings make the samples of this section:

```sh
script -q -E never --log-timing=classic.tm --log-out=classic.log \
    -c 'printf "hello\n"; sleep 0.3; printf "\e[32mgreen\e[0m\n"'
script -q -E never -m advanced --log-timing=advanced.tm \
    --log-out=advanced.log --log-in=advanced.in \
    -c 'printf "caf\xc3\xa9\n"; sleep 0.5; printf "done\n"'
```

`-q` drops the messages on the terminal. It does not drop the lines
in the log, which still starts with `Script started on …` and ends
with `Script done on …`. `-E never` keeps `script` from echoing input
when its own input is not a terminal. The classic timing file has a
delay and a byte count on each line:

```
0.010952 7
0.294941 16
```

Seven bytes (`hello\r\n`: the pty turned `\n` into `\r\n`), then 0.29 s
later 16 more. The advanced file says what each line is:

```
H 0.000000 START_TIME 2026-12-02 19:30:02+01:00
H 0.000000 SHELL /usr/bin/zsh
H 0.000000 COMMAND printf "caf\xc3\xa9\n"; sleep 0.5; printf ...
O 0.010140 7
O 0.495078 6
H 0.000000 DURATION 0.515447
H 0.000000 EXIT_CODE 0
```

Recorded on a real terminal, the header also holds `TERM`, `TTY`,
`COLUMNS` and `LINES`. An `S` line records a signal, and a resize
shows up there as `SIGWINCH` with the new size†. `I` lines count bytes
of the input log the same way `O` lines count bytes of the output log.

`scriptreplay` plays the output back at its speed (`--divisor 2`
doubles it, `--maxdelay 1` cuts long pauses). `scriptlive` replays
the input instead: it runs a new shell and types the recorded keys
into it, so the commands run again.

`script` files are tied to the program that reads them: three files,
a timing that counts bytes, and a log that holds text that is not
output. asciicast keeps the same information in one file of JSON
lines. This program converts one to the other:

@@raku/script2cast.raku@@

```
$ raku script2cast.raku samples/classic.tm samples/classic.log
{"width":80,"height":24,"env":{"TERM":"xterm-256color"},"version":2}
[0.010952,"o","hello\r\n"]
[0.305893,"o","\u001b[32mgreen\u001b[0m\r\n"]
```

The work is in the bytes. The timing file counts bytes, not
characters, so the log is read with `slurp(:bin)` and cut with
`subbuf`. A chunk can end in the middle of a UTF-8 character: the
`é` of `café` could be split between two chunks. `utf8-c8` decodes
what is valid and keeps the other bytes as special graphemes, so
nothing is lost, but a split character comes out as two odd
graphemes instead of one `é`. The advanced sample does not split it:

```
[0.01014,"o","café\r\n"]
[0.505218,"o","done\r\n"]
```

A complete converter would carry the incomplete bytes to the next
chunk, as the streaming decoder does (18.17). The time in a v2 cast
is absolute, so the program adds up the delays, and rounds them
to microseconds to keep `0.30589300000000003` out of the file.

### 18.19 asciicast and asciinema

**asciinema** (Marcin Kulik, 2011) records a terminal into a JSON
format, **asciicast**, plays it in a terminal or a web page, and
uploads it to a server, asciinema.org or one of your own [42]. The
format has had three versions:

| Version | Since | Times |
|---------|-------|-------|
| v1 | 2012† | relative |
| v2 | 2018† | absolute |
| v3 | 2025† | relative |

- **v1** is one JSON object: the header fields and a `stdout` array of
  `[delay, data]` pairs. A recording must be complete to be read.
- **v2** is JSON lines: a header object on the first line, then one
  array per event, `[time, code, data]`. The time counts from the
  start. The codes are `o` (output), `i` (input, when recorded), `m`
  (a marker) and `r` (a resize, as `COLSxROWS`). A program can append
  to a file and a player can read it while it grows.
- **v3** keeps the lines and changes three things. Each time is the
  interval since the previous event, which makes cutting and joining
  easier. The size moves into a `term` object, with the terminal's
  type and, if known, its colours. A new `x` event gives the exit
  status. Lines that start with `#` are comments.

Here is the v3 sample:

```
{"version":3,"term":{"cols":80,"rows":24},"timestamp":1796236202,
 "command":"printf \"hi\\n\"; sleep 0.3; ...","env":{"SHELL":...}}
[0.006, "o", "hi\r\n"]
[0.303, "o", "\u001b[1mbold\u001b[0m\r\n"]
[0.000, "x", "0"]
```

(The header is one line in the file.) **asciinema 3** was rewritten in
Rust†. It writes v3 by default. Its commands:

- `rec` records. `--headless` records without a terminal,
  `--window-size 80x24` sets the size, `-I` adds input events,
  `-i 2` shortens pauses to 2 seconds.
- `play` plays, with `-s` for speed and `-i` for pauses; `.` steps
  frame by frame, `]` jumps to the next marker†.
- `cat` joins recordings, `convert` turns one version into another,
  or into `raw` (the bytes alone) or `txt` (the final text).
- `stream` shares a live terminal on a local web server or through an
  asciinema server; `session` records and streams at once.
- `upload` and `auth` talk to the server.

`convert` replaces several scripts of earlier tutorials:

```
$ asciinema convert -f txt samples/marked.cast -
$ echo one
one
$ printf "\e[33mtwo\e[0m\n"
two
$
```

`txt` runs the recording through asciinema's own terminal model (the
**avt** crate†) and prints the final screen. That is what `play.raku`
does with VTScreen.

The recorder of the tutorial is PtyRun (18.9) and a file:

@@raku/record.raku@@

The program does what `asciinema rec` does, in 39 lines. It shows the
output and writes it, sends keys to the pty, and on `SIGWINCH` resizes
the pty and writes an `r` event. A recording of a full-screen program
holds every byte of its output: escape sequences included. That is
why these files are small and why a player needs a terminal, or a
terminal model, to show them.

The player:

@@raku/play.raku@@

`read-cast` turns v2 and v3 into the same list of events with absolute
times. Note the `+` in `(+$clock, $type, $data)`. A Raku list holds
containers, and `$clock` is one variable. Without the `+`, every event
held the same variable, and every event's time became the last one.
The first version of `play.raku` had this bug, and the `--marks`
option, written later, found it: the marker's time came out as that
of the end. Three modes follow. Plain playback sleeps until each
event's time and prints it. `--marks` lists the markers. `--at=T`
feeds the events up to T to a VTScreen and prints its text: a
screenshot of the past, which is how a test can check a recording
without a terminal.

```
$ raku play.raku samples/marked.cast --marks
   0.824  second step
$ raku play.raku samples/marked.cast --at=0.7
$ echo one
one
$
```

`samples/marked.cast` was made by tuios (18.20). It had a marker added
while it ran.

### 18.20 Related tools

**ttyrec** (Satoru Takabayashi, 2000†) is the binary ancestor. Each
chunk of output follows a 12-byte header of three little-endian
32-bit numbers: seconds, microseconds, length [50]. `ttyplay` plays
it, and `ipbt` (Simon Tatham†) plays it with seeking and a search.
NetHack servers kept their games in it, and their players still
watch them with these tools. A ttyrec file converts to asciicast as
easily as a `script` one: the header gives the time and the byte
count of each event.

**VHS** (Charm, 2022†) works the other way round: it plays a script,
a **tape**, and records what the terminal shows [49]:

```
Output demo.gif
Output demo.txt
Set Shell bash
Set Width 640
Type "echo hello"
Enter
Sleep 500ms
```

VHS runs the shell in a headless browser terminal (ttyd and
xterm.js†), types the keys, and writes a GIF, MP4, WebM or PNG
frames. With a `.txt` or `.ascii` output it writes the text of the
screen after each command, separated by lines of `─`. A test can
compare that file with a "golden" copy. That makes VHS a tool for
two jobs: demos for a README, and tests of command-line programs.
A run of the tape above wrote both files in a few seconds, though
the `vhs` process itself did not exit until it was killed.

**agg** (asciinema, Rust†) turns an asciicast into a GIF [51], with a
choice of font and colour theme. **svg-term-cli** (Mario Nebl, 2017†)
and **termtosvg** (Nicolas Bedos, 2018†) make animated SVG instead:
text, not pixels, so it stays sharp and can be copied.

**tuios** has recorders of its own [46]:

- `record-pane start -w NAME -o FILE.cast` records a window to an
  asciicast v2 file, in the daemon, until `record-pane stop`, a
  `--for` duration, a `--max-size`, or the end of the window. The
  file starts with the screen as it was, history included, so a
  recording started halfway through still makes sense. Keys typed
  are not recorded. The file can only be read by its owner, because
  a terminal shows passwords and tokens.
- `record-pane mark -w NAME "LABEL"` adds an `m` event. An agent
  marks "tests start" and "tests done", and a person who watches the
  recording jumps to them.
- `screenshot -w NAME -f FORMAT -o FILE` writes the current screen as
  `png`, `svg`, `ansi`, `html` or `txt`.
- `tape exec FILE` plays a script of keys, like VHS. It needs a
  client attached to the session, and fails on a daemon that has
  none with "tape scripts need an attached client".

The tuios help names two viewers for its recordings: `reel`† and the
web inspector at inspector.getsteep.dev†. The second is useful in a
way the others are not: it shows each event's bytes, decoded, next to
the screen they make.

The sample was made with these commands, around two `send-text`:

```sh
tuios --server tutorial record-pane start -s demo -w rec \
    -o samples/marked.cast
tuios --server tutorial record-pane mark -s demo -w rec "second step"
tuios --server tutorial record-pane stop -s demo -w rec
```

| Tool | Records | Plays |
|------|---------|-------|
| script | 3 files | replay |
| ttyrec | binary | ttyplay |
| asciinema | asciicast | play |
| VHS | tape | GIF, text |
| tuios | asciicast | (others) |

### 18.21 The Linux console from Raku

The Linux console's screen is in the kernel (17.8), and `/dev/vcsaN`
shows it as a file. Reading it needs root, or a group that some
systems give the console's user†. This program prints it as text, or
in its colours with `--colour`:

@@raku/vcsa.raku@@

The four bytes of the header come first: rows, columns, then the
cursor's column and row, counted from 0. Each cell is then two bytes.
The attribute byte uses the order of VGA colours (blue = 1, red = 4),
where ANSI uses red = 1, blue = 4. `ANSI` maps one to the other.

To try it without a console, this program writes a file in the same
format:

@@raku/make-vcsa.raku@@

```
$ raku make-vcsa.raku && raku vcsa.raku fake.vcsa
console 10x3, cursor at column 3, row 2
hello
world
```

Writing works the same way: open `/dev/vcsaN` for writing, seek
past the header, and write pairs of bytes. The screen changes, but
the console does not know, so the next scroll or redraw puts its own
idea back. `/dev/vcsuN` gives four bytes per cell, the Unicode code
point, and nothing else: read it with `read-uint32` in the machine's
byte order.

### 18.22 Other Raku implementations: raku++ and mutsu

Rakudo, on the MoarVM virtual machine, is the reference
implementation of Raku. Two other
implementations appeared in 2026, and the programs of this tutorial
were run on both.

**raku++** (Andrew Shitov) is written from scratch in C++17, with no
third-party libraries [53]. It reads Raku with a hand-written parser
and runs the tree, and it can also compile a program to a native
binary or run it in a browser as WebAssembly. Its author introduced
it in August 2026. Its README reports that release 5.11.0 passes all
of **Roast**, the official Raku test suite†. The build here is
commit ac6d8da, which calls itself `Raku++ 5.11.0-gac6d8da`. It
installs modules from the zef ecosystem with `rakupp install`, which
built and tested JSON::Fast, MIME::Base64 and Term::termios, C helper
included.

**mutsu** (tokuhirom) is written in Rust [52]. It compiles Raku to
bytecode for a virtual machine of its own, and also runs in a browser.
Its first commit is dated February 2026, and its README says it is
not yet meant for production. The build
here is `mutsu 1.0.0`, from source. It comes with `mzef`, a zef that
runs under mutsu.

The tests were run from copies of `~/gendocs/tty/raku`:

| Program | raku++ | mutsu |
|---------|--------|-------|
| vtscreen.t | (fix) 12 | 12 |
| play | (fix) yes | yes |
| script2cast | yes | yes |
| vcsa | yes | no |
| test-vim | (fix) 6 | no module |
| record | yes | no module |
| tmux-drive | yes | yes |
| tuios-json | yes | almost |
| tuios-watch | yes | yes |
| tuios-mirror | (fix) yes | yes |

Notes on the table:

- **vtscreen.t has grown since.** It had 12 tests when the table was
  made. The 5 tests on scroll regions and the scrollback (18.5) came
  later and have run only under Rakudo.

- **raku++, one bug.** Each "(fix)" is the same bug. An array built
  by `xx` from a `my constant`, inside another array, cannot be
  assigned to:

  ```raku
  my constant K = 'x';
  my @t = [[K xx 3] xx 2];
  @t[0][1] = 'y';   # Cannot assign to a readonly variable or a value
  ```

  With a variable or a literal instead of the constant it works. So
  does `[BLANK xx $!cols].map(*.self).Array` in VTScreen's
  `blank-line`, the one line changed in the copy. With that line,
  everything ran.
- **mutsu, three gaps.** A slice of a `Buf` whose first index is a
  variable, `$b[$i, $i + 1]`, fails with "Type Buf does not support
  associative indexing"; `$b[0, $i + 1]` works. That stops `vcsa.raku`.
  A promise broken with a hash gives a `Str` as `$!.payload`, so the
  last line of `tuios-json.raku`, which reads the error's `code`,
  fails. And `mzef install Term::termios` stopped with "No such method
  'child' for invocant of type 'IO::Path'", so the programs that use
  TermBuf were not run. NativeCall itself works: a call to `getpid`
  did.
- The programs that need a terminal you sit at (`queries`, `clip`,
  `mux`, `ask`) were not tried. `record.raku` ran under `script`.
- On this machine `t/vtscreen.t` took 0.25 s on Rakudo, 0.02 s on
  raku++ and 0.03 s on mutsu, mostly start-up time.

That two young implementations run the tuios client, the stream
mirror and the screen model unchanged says more about them than the
bugs do. Each bug fits in three lines, and each is a report their
authors can act on.

### 18.23 A tty with no kernel: tuios and mutsu in WebAssembly

Everything so far leaned on a kernel. `posix_openpt` made the pty
(7.4), the line discipline echoed and edited the line (1.4), `fork`
and `exec` put a program on the slave side, and `TIOCSWINSZ` sent it
a `SIGWINCH` (4.5). A browser tab has none of that. WebAssembly
(wasm) runs compiled code in the tab, but it has no file
descriptors, no processes, and no way to block the one thread the
page draws with. A program that wants a terminal there has to fake
every layer of Part 1 itself, and tuios and mutsu fake different
ones.

There are three ways to put a terminal program in a browser:

- **Emulate a whole machine.** v86 emulates an x86 PC in wasm and
  boots a real Linux kernel, so the tty layer is the real one
  (6.3). It is faithful, but heavy.
- **Give the program a POSIX it can call.** Emscripten and WASI
  (the WebAssembly System Interface) give a C or Rust program
  `read`, `write` and `open`, and a JavaScript library answers them.
  **xterm-pty** (Yusuke Endoh) adds a line discipline written in
  JavaScript between xterm.js and an Emscripten program [58];
  `@bjorn3/browser_wasi_shim` gives a WASI program an in-memory
  filesystem [57].
- **Write the program for the browser.** The program knows there is
  no kernel and supplies its own shell, files and commands. This is
  what tuios does.

#### tuios: the real multiplexer over a fake pty

`cmd/tuios-wasm` builds tuios itself with `GOOS=js GOARCH=wasm`, and
is what runs the guided tour at tuios.dev/learn without a server
[55]. The windows, the layouts, the keys, the VT parser and the
renderer are the code every other build runs. Only the panes'
programs differ. In a native tuios each pane is a child process on a
real pty (18.14). In the browser build `ptyspawn.hostPty` refuses
("no guest pty in this build"), and every pane runs on a *guest pty*
from `internal/webshell`:

```go
// Pty is an in-memory pseudo-terminal. It satisfies xpty.Pty.
type Pty struct {
	in, out *pipe // in: window to guest, out: guest to window
	cols    atomic.Int32
	rows    atomic.Int32
	resized chan struct{}
	...
}

// Fd has no descriptor to return. term.IsTerminal says no to it.
func (p *Pty) Fd() uintptr { return ^uintptr(0) }

// Name is what a tty(1) would print.
func (p *Pty) Name() string { return "/dev/pts/web" }

// Resize changes the size and tells the guest, the way SIGWINCH would.
func (p *Pty) Resize(cols, rows int) error { ... }
```

A `pipe` is an unbounded byte queue: a write never blocks, and a read
waits on a `sync.Cond` until there is data. That a read *can* wait in
a browser comes from Go: its scheduler parks the goroutine and gives
the thread back to the browser's event loop. The goroutine wakes when
the page delivers a key through `tuios.input`.

Each layer of 1.3 maps to something in Go:

| Unix | tuios-wasm |
|------|------------|
| pty pair | two pipes |
| line discipline | the shell |
| fork and exec | `Start` |
| programs | Go functions |
| filesystem | a map |
| SIGWINCH | `Resized()` |
| SIGINT | byte 0x03 |

Notes on the table:

- **No line discipline.** Every byte reaches the guest as typed, as
  if the pty were always in raw mode (7.2). The fake shell echoes
  each key itself and edits the line: Ctrl-A, Ctrl-E, Ctrl-U,
  Ctrl-W, arrows, history and Tab completion. It also emits the
  OSC 133 marks (18.16) and OSC 7 for the directory, as a real
  shell set up for tuios would.
- **No exec.** `Pty.Start` takes the `exec.Cmd` the window built,
  keeps only its name, directory, arguments and environment, and
  runs a Go function instead. A name found among the programs
  (`htop`, `fastfetch`, a pager standing in for `vim`) runs that
  program, and any other name runs the shell. Its exit status
  becomes the error `Wait` returns, as a process's would.
- **Commands are a table.** `ls`, `cat`, `cd`, `echo` with `>` and
  `>>`, `touch`, `mkdir`, `history`, a fake `git` with branches and
  worktrees, agents that pretend to work, `tuios tape play`. Each
  takes the `TTY` (input chunks, `Print`, `Size`, `Resized`) and
  returns a status.
- **The filesystem is a map** from path to contents under
  `/home/guest`, shared by every pane, with a small Go project in a
  fake git repository. A write emits `files.changed`, and tuios
  then reads the folder of its file rail again.
- **Signals are bytes.** No signal can be sent: a program that wants
  Ctrl-C looks for 0x03 in its input, and the pager and the agents
  do.
- **Patched dependencies.** Two libraries do not build for js:
  Bubble Tea has TTY files only for Unix and Windows, and
  `creack/pty` calls ioctls. `cmd/tuios-wasm/prepare.sh` patches a
  copy of each, so every pty call reports `ErrUnsupported`; nothing
  makes one.

The page connects tuios to the screen through a small API:
`tuios.onOutput(fn)` receives the bytes to draw, `tuios.input(data)`
sends keys and mouse reports, `tuios.resize(cols, rows)` sends the
size, and `tuios.onEvent(fn)` receives what happened (a command run,
a lesson step done). The renderer is xterm.js, by way of sip. So
there are two emulators in the tab: tuios's own, which keeps each
pane's screen, and xterm.js, which draws what tuios composes.

`tuios-web` is a different program: a server that runs the native
tuios on real ptys and sends its output to a browser over a
WebSocket. Only `tuios-wasm` runs in the tab alone.

#### mutsu: a language with no terminal

mutsu builds for the browser with `wasm-bindgen`, in
`crates/mutsu-wasm` [56]. The crate exports two things.
`evaluate(code)` runs a program on a new interpreter. `Repl` keeps
one interpreter between calls, with `evalLine` and `evalBlock`. Both
return the program's output as a string once it has finished. The
pages of the mutsu site, the `<mutsu-code>` element and mrak's demo
site run each interpreter in a Web Worker, so that Stop can
terminate the worker and a run can never freeze the page.

So mutsu in a browser is a REPL, not a terminal: nothing streams,
nothing reads keys, and nothing knows the size of a screen. The
probe below asks a Raku program what it can reach:

@@wasm/mutsu-probe.mjs@@

Run on the build in mrak's demo site (mutsu of 30 November 2026), it
gives:

| Probe | Result |
|-------|--------|
| output | "ab", no stderr |
| write | not supported |
| read | not supported |
| dir | not supported |
| stdin | no line |
| prompt | Nil |
| run | empty output |
| shell | exit code -1 |
| sleep 3 | 1 ms |
| %*ENV | empty |
| $*OUT.t | False |

Notes on the table:

- **Output, all at once.** `print` and `say` are collected, and the
  host receives them when the run ends. What `note` writes is not in
  the result.
- **No filesystem.** The target is `wasm32-unknown-unknown`, where
  Rust's `std::fs` answers every call with "operation not supported
  on this platform".
- **No input.** `$*IN` is at its end before the program starts, and
  `prompt` prints its question and returns `Nil`.
- **No processes.** `run` and `shell` cannot start anything, and the
  host code that would (pty spawning, process limits, user
  information) is compiled out by the `native` feature.
- **A virtual clock.** A browser gives wasm one thread, and
  `std::thread::spawn` traps. Shared-memory wasm would need the
  COOP and COEP headers, which GitHub Pages cannot send. So
  `wasm_sched` turns each `start` block into a task on a run queue.
  Whatever would block (`await`, `$channel.receive`, `sleep`) runs
  queued tasks instead, and when none is ready it moves a virtual
  clock to the next timer. `sleep 3` takes no time at all, which is
  right for a computation and wrong for an animation.

#### What each one fakes

| Layer | tuios-wasm | mutsu-wasm |
|-------|------------|------------|
| screen | yes | no |
| echo, editing | its shell | the page |
| streaming | yes | no |
| stdin | chunks | none |
| window size | yes | no |
| files | a map | none |
| commands | Go table | none |
| threads | goroutines | run queue |

tuios fakes the operating system under its programs and writes the
programs itself. mutsu runs real programs, written in Raku, and fakes
nothing under them: each call to the system fails cleanly. The one
has a kernel's worth of plumbing and toy programs; the other has a
real language and no plumbing.

#### A plan for mrak

mrak is rak on mutsu: the rak language, which mixes Raku with shell
syntax, parsed by mutsu's Rust parser. Its demo site already runs
mutsu's wasm in a worker, with one export added, `forceRakMode()`,
which turns the interpreter into mrak. Its shell runtime (redirection,
pipelines, the formatter) is rak's own Raku code, run as source. That
runtime is what has nothing to stand on in a browser: it calls `run`,
`open` and `dir`, and the probe shows what they do there.

The plan is in three steps, each useful alone. The first uses only
what tuios and mutsu already have.

**A. mrak as a tuios-wasm command.** Add `mrak` to webshell's
command table. Like the event sink, it is a function variable that
`main_js.go` sets, so webshell stays pure Go and its native tests
keep running. The function hands a line to a JavaScript function,
which posts it to a worker running `Repl` after `forceRakMode()`,
and waits for the answer. A call from Go to JavaScript must not
wait inside a `js.FuncOf` callback, because that deadlocks Go's
event loop; the command waits on a channel in its own goroutine, and
the callback only sends the answer down it. `mrak -e CODE` runs a
program. `mrak` alone runs a session: webshell's line editor reads
the lines, `incomplete` from `evalLine` chooses the continuation
prompt, and the output arrives one line of input at a time. Ctrl-C
terminates the worker and starts a new one. The demo site's own
REPL view does this today without the panes, the file rail and
tuios's layouts.

**B. Standard streams and files.** Three changes to mutsu-wasm,
each behind its `wasm` feature:

- **Streaming output.** A callback for stdout and one for stderr in
  place of the string collected at the end. The worker posts each
  piece to tuios, so a long loop shows its lines as it prints them.
- **Files.** Each run carries the files of the directory it starts
  in, and returns the ones it wrote, which webshell applies and
  announces with `files.changed`. This is copy-in, copy-out, the way
  a batch job sees a disk. A file a program reaches by a computed
  path is missing; a live view would need a synchronous call from
  the worker into tuios, which is what the next point is about.
- **Input.** A program that reads `$*IN` while it runs needs a read
  that waits. A worker can wait with `Atomics.wait` on a
  `SharedArrayBuffer`, but that needs the COOP and COEP headers
  again. A service worker that adds them (`coi-serviceworker`) works
  on GitHub Pages, at the cost of a reload on the first visit. The
  other way is JSPI (JavaScript Promise Integration), standardised
  in 2025, which lets synchronous wasm suspend on a JavaScript
  promise [59]. Chrome has shipped it since version 137; Firefox
  turns it on by default from 153. Until both can be relied on,
  input that is known in advance is enough for pipelines:
  `ls | mrak -e '...'` gives mrak the output of `ls` as its whole
  stdin.

Another way to get these is to build mutsu for WASI
(`wasm32-wasip1`) and run it under `browser_wasi_shim` [57]. Rust's
`std::fs` and `std::io` then work unchanged, `fd_write` streams the
output, and the shim's in-memory directory is the copy that is
carried in and out. It is the less code of the two, but it leaves
`wasm-bindgen`, which mutsu's site and npm package depend on, and
nobody has yet built mutsu for that target.

**C. Processes.** In mrak a pipeline runs its commands with `run`
and `Proc`. In the browser, `run` would ask the host to run one of
webshell's commands, with a `TTY` that captures what it prints, and
return its output and status. When mrak's code waits for the
result, the call is synchronous again, so it needs the waiting of B.
Until then the direction can be turned round: webshell parses the
pipeline, runs its own commands, and gives mrak only its own stage,
with the input already known.

After A, mrak runs in a pane next to tuios's fake shell. After B it
reads and writes the same files as `ls` and `cat`. After C,
`ls | grep go` in rak syntax works in the tab, with the commands
coming from webshell and the language from mutsu.

### 18.24 Pitfalls

The traps met while writing this part, in one place:

- **Graphemes.** Raku joins `"\r\n"` into one grapheme, so
  `$s.contains("\n")` is false and `.chars` counts it once. Work
  on bytes (`Buf`) when counts matter, and on `.ords` when code
  points do.
- **Split UTF-8.** A read can end inside a character. Use a streaming
  decoder (18.17) or `utf8-c8` (18.18), never `.decode` on each chunk.
- **Raw mode must be undone.** Put the restore in `LEAVE` or use
  `with-raw` (18.3), so that an exception or `^C` does not leave the
  terminal raw. `stty sane` repairs it by hand.
- **Lists hold containers.** `(+$clock, …)` and not `($clock, …)`
  (18.19).
- **Unix sockets.** With Rakudo 2026.08, `IO::Socket::Async`'s
  `connect-path` crashed in long sessions; socat through `Proc::Async`
  did not (18.15).
- **Early data.** A `Supply` tapped after data arrived misses it. Use
  `Supplier::Preserving` (18.17).
- **tuios patterns** see lines without their trailing blanks, and `^`
  only matches at the start of the screen without `(?m)` (18.14).
- **tuios keeps sessions.** `kill-server` saves the open sessions;
  kill them first, or the next daemon brings them back.
- **`send-text` or `send-keys`.** The first types text as it is; the
  second reads key names, so `send-keys Enter` presses Enter and
  `send-text Enter` types five letters.
- **Which tuios.** Check `tuios --version` and `which -a tuios`. A
  development build in `PATH` may not have the verbs of a release.
  This part used 0.13.2.
- **No size.** A pty made by a program whose own input is not a
  terminal starts at 0×0. Set the size (18.9), or recordings say
  `"width":0`.
- **A browser is not a kernel.** In tuios-wasm a pane's guest sees
  raw bytes and must echo, edit and catch 0x03 itself. In mutsu-wasm
  files, stdin and processes fail and `sleep` takes no time (18.23).

### 18.25 Exercises

1. Make `script2cast.raku` carry incomplete UTF-8 to the next chunk,
   and test it on a timing file cut inside `é`.
2. Write `ttyrec2cast.raku`: read the 12-byte headers with
   `read-uint32(…, LittleEndian)`.
3. Add `i` events to `record.raku`, and a `--keys` option to
   `play.raku` that shows them.
4. Make `play.raku --at` take a marker's label instead of a time.
5. Extend `tuios-mirror.raku` to compare colours, with `ansi-line`
   against `capture-pane --ansi`, and run it on `htop`.
6. Write a "golden" test in the style of VHS: run a program in tuios,
   take `capture-pane` after each step, and compare with saved text.
7. Use `tuios-watch.raku` with `output` events to report a command that
   has printed nothing for ten seconds.
8. Make `vcsa.raku` read `/dev/vcsuN` next to `/dev/vcsaN`, to get both
   the characters and the colours.
9. Port one failing program to mutsu by working around its gap, and
   write the bug report the gap deserves.
10. Run `wasm/mutsu-probe.mjs` on a newer mutsu build, and say which
    rows of its table in 18.23 have changed.
11. Add a command to tuios-wasm's webshell that prints the pane's size
    each time it changes, using `TTY.Resized`, and quits on Ctrl-C.
