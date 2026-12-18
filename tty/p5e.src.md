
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

### 18.23 Pitfalls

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

### 18.24 Exercises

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
