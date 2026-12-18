
# Part 18. Terminal buffers from user space: a Raku tutorial

Part 17 stopped at the kernel. Most of the buffers that matter today
are in user space instead: the screen of a terminal emulator, the
scrollback of a multiplexer, a recording on disk. This part is a
tutorial that writes programs against all of them, in **Raku**. It
starts with escape sequences sent to the terminal you sit at. It then
builds a small terminal emulator (a screen model), runs programs on a
pty under it, and tests a full-screen program with it. It goes on to
read the buffers of tmux and of tuios, a multiplexer that has an API.
It ends with recordings: `script`, asciicast and the tools around
them.

Every listing is a complete file from `~/gendocs/tty/raku`. They were
run on Linux with Rakudo Star 2026.08, tmux 3.8, tuios 0.13.2,
util-linux 2.42 and asciinema 3.2. Two other Raku implementations
ran them too (18.22).

### 18.1 Setup and conventions

Raku (called Perl 6 until 2019) suits this work for four reasons. Its
strings are Unicode graphemes and its `Buf` and `Blob` types are bytes,
so the code says which one it means. `NativeCall` calls C functions
such as `ioctl` and `read` without writing C. `Proc::Async`, `Supply`
and `react` handle several byte streams at once. And its regexes match
escape sequences cleanly.

The programs need **Rakudo** [47] and three modules from the zef
ecosystem:

```sh
zef install Term::termios JSON::Fast MIME::Base64
```

Rakudo Star ships with zef and with JSON::Fast. Programs load the
modules of the tutorial from `lib` next to them, with
`use lib $*PROGRAM.parent.add('lib')`. Run them from any directory.

Four habits run through all of the code:

- Bytes stay bytes until they are known to be complete UTF-8. A read
  can stop in the middle of a character (18.9).
- Raw mode is always undone, even when the program dies. A `LEAVE`
  phaser does that (18.3).
- A program never waits a fixed time for a terminal. It waits for a
  pattern, with a timeout.
- Programs that start a tmux or tuios server start a private one
  (`tmux -L tutorial`, `tuios --server tutorial`) and remove it. They
  never touch the reader's own sessions.

### 18.2 Writing escape sequences

The module **TermBuf** holds what every other program needs. Its first
part builds sequences. `csi('H', 5, 10)` is `ESC [ 5 ; 10 H`, which
moves the cursor to row 5, column 10. `out` prints and flushes at once,
because a sequence that waits in Raku's output buffer has not reached
the terminal yet.

@@raku/lib/TermBuf.rakumod:1-15@@

`sgr` takes the parameters of SGR (Part 9): `sgr(1, 31)` is bold red,
`sgr(0)` is the default. Everything Parts 9 and 10 describe can be sent
this way. For example, `out OSC, '8;;https://raku.org', ST, 'Raku',
OSC, '8;;', ST` prints a hyperlink.

### 18.3 Raw mode and reading with a timeout

A program that reads keys one by one, or reads a terminal's answers,
must switch off canonical mode and echo (Part 7). `Term::termios`
wraps `tcgetattr` and `tcsetattr`. `makeraw` does what `cfmakeraw`
does. TermBuf then sets `VMIN=0` and `VTIME=1`. A `read()` then returns
whatever has arrived, or nothing after a tenth of a second: a read with
a timeout, without `select`.

@@raku/lib/TermBuf.rakumod:16-50@@

`with-raw` restores the saved modes in a `LEAVE` phaser, which runs
however the block is left, even by an exception. It restores with
`:DRAIN` (`TCSADRAIN`), so that output still in the queue is sent with
the old modes. It enters raw mode with `:FLUSH`, which drops keys typed
before (17.2).

`read-some` calls the C library's `read` through NativeCall rather than
Raku's `$*IN.read`. Raku's handle reads ahead into a buffer of its own:
after a timeout it would read again, and the program would hang. The
last part of TermBuf asks the kernel for the window size with
`TIOCGWINSZ`, through a `CStruct` that has the layout of
`struct winsize`:

@@raku/lib/TermBuf.rakumod:51-70@@

The numbers `0x5413` and `0x5414` are Linux values. On the BSDs and
macOS they are different, and a portable program would get them from
a C header.

### 18.4 Asking the terminal

A terminal answers some sequences by typing the answer into the
program's input (Part 10). `query` sends the question and reads until
the answer matches a regex or the time runs out:

@@raku/queries.raku@@

Run in a tuios pane (18.14), which is a terminal emulator too, it
prints this (`\x[1B]` is how Raku's `.raku` shows ESC):

```
size: 78x22 cells, 780x440 pixels
cursor:    "\x[1B][3;1R"
DA1:       "\x[1B][?62;22c"
XTVERSION: "\x[1B]P>|tuios 0.13.2\x[1B]\\"
```

DA1 `62` means "a VT220-class terminal", and `22` means ANSI colour.
Terminals still answer as DEC terminals of the 1980s (Part 8), because
programs still test for those numbers.

`ask.raku` asks eight questions in a loop: the size in cells and in
pixels (`CSI 18 t`, `CSI 14 t`), the background colour (`OSC 11 ; ?`),
and whether synchronized output is supported (`DECRQM` for mode 2026).
A terminal that does not know a question says nothing, so each one has
a short timeout:

@@raku/ask.raku@@

Raku destructures each pair in the loop's signature:
`(:$key, :value(($q, $rx)))` takes the key, and splits the value into
the query and its regex. In the same tuios pane:

```
background (OSC 11)       ^[]11;rgb:0000/0000/0000^[\
cursor position (CSI 6n)  ^[[7;1R
device attributes (DA1)   ^[[?62;22c
mode 2026 (DECRQM)        ^[[?2026;2$y
secondary DA (DA2)        ^[[>1;10;0c
text area in cells        ^[[8;22;78t
text area in pixels       ^[[4;440;780t
version (XTVERSION)       ^[P>|tuios 0.13.2^[\
```

The `2` in the DECRQM answer means "known and reset": tuios supports
synchronized output, and no program has turned it on. A `0` would mean
"not known".

### 18.5 The alternate screen and scroll regions

Full-screen programs switch to the alternate screen (`CSI ? 1049 h`) so
that the shell's screen comes back when they exit (14.3). Inside it, a
scroll region (`DECSTBM`, `CSI top ; bottom r`) lets a program keep a
header and a footer still while the lines between them scroll. This is
how vim scrolls a window between its status lines, and how irssi keeps
its input line (both through terminfo's `csr`). `less` does not use
one: it scrolls the whole screen and writes its prompt line again. This
program keeps a header and a footer:

@@raku/scroll-region.raku@@

A linefeed on the last row of the region scrolls only the region.
`IL` (`CSI n L`) inserts lines at the cursor and pushes the rest of the
region down.

Whether a line that leaves the region reaches the scrollback depends
on where the region starts:

- **At the top row** (`CSI 1 ; b r`), on the main screen and across the
  full width: the line goes to the scrollback, as if the region were
  the whole screen. This holds for a linefeed and for `SU`
  (`CSI n S`). xterm (`xtermScroll` in `util.c`, version 414), kitty,
  Ghostty and Alacritty do it in their sources, and tuios 0.13.2 did it
  when tested. So a program can keep a status line on the bottom row
  without losing the history above it.
- **Lower down,** under a header: the line is dropped, in the same
  terminals; tuios dropped it when tested. tmux keeps it in its history
  anyway (`grid_scroll_history_region`).
- **On the alternate screen:** there is no scrollback, so nothing is
  kept.

`DL` (`CSI n M`) never feeds xterm's scrollback.

### 18.6 Rectangles and other rare operations

The VT400 series added operations on rectangles of the screen:
`DECCRA` copies one, `DECFRA` fills one with a character, `DECERA`
erases one, and `DECCARA` changes the attributes of one [37]. xterm,
mlterm and a few others implement them†. Most terminals do not, and
nothing tells a program in advance. One way to find out is to fill a
rectangle and then read the cursor position or `DECRQCRA` (a checksum
of a rectangle) back. Few programs use them, and this tutorial does
not either. A program that needs to move a block of the screen moves
the lines with scroll regions, or redraws it.

The terminal's screen cannot be read back in general. xterm can send
the window title (`CSI 21 t`) and a checksum of a rectangle, but not
the characters. To know what is on the screen, a program keeps its own
copy (18.8).

### 18.7 The clipboard: OSC 52

`OSC 52` puts text into the clipboard of the terminal itself, so it
works over `ssh` and inside tmux, where the program cannot see the
user's desktop. The text is base64. Reading the clipboard back
(`OSC 52 ; c ; ?`) is a security risk, since any program that can
print could read the user's passwords, so most terminals refuse it or
ask first:

@@raku/clip.raku@@

Two `multi MAIN`s make two command lines: `clip.raku TEXT` and
`clip.raku --read`. Inside tmux, `set -g set-clipboard on` makes tmux
pass OSC 52 to the outer terminal.

### 18.8 A screen model

A terminal emulator is a parser that turns a byte stream into a grid
of cells. **VTScreen** is a small one, about 330 lines. It does enough
of what xterm does to run a shell, `less` and `vim`. Its parser is a
simplified version of Paul Williams's DEC parser [9]: a state machine
that reads one character at a time. It starts with the pen (the
current colours and attributes) and the cell:

@@raku/lib/VTScreen.rakumod:1-60@@

`Pen.apply` reads SGR parameters, including the extended colours
`38;5;N` and `38;2;R;G;B` (Part 10). A pen never changes: `apply` makes
a new one. So the cells of the grid can share pens without copying
them. The screen keeps the grid, the scrollback, the cursor, and the
"pending wrap" flag. That flag is set when a character is written in
the last column. The cursor then stays in that column, and the next
character goes to the next line. A plain `col + 1` would wrap one
character too early:

@@raku/lib/VTScreen.rakumod:61-129@@

The comment on `feed` points at a Raku trap. `.comb` splits a string
into graphemes, and in Unicode `"\r\n"` is one grapheme. A parser that
sees it as one character never sees CR, so `.ords` is used to visit
code points instead. The controls, the `ESC` sequences, printing and
scrolling come next:

@@raku/lib/VTScreen.rakumod:130-184@@

The CSI dispatcher splits the parameters and acts on the final byte. A
missing parameter is 0, and for counts 0 means 1. A query (`CSI 6 n`,
`CSI c`) is answered through `&.reply`, a callback that the owner of
the screen points at the program's input:

@@raku/lib/VTScreen.rakumod:185-262@@

Last come erasing, and the methods that read the buffer back:
`text` like `tmux capture-pane -p`, `history` with the scrollback like
`-S -`, and `ansi-line` with SGR sequences like `-e`. `resize` cuts
or pads the lines and does not rewrap them, as xterm does. kitty, foot
and tmux rewrap lines that the program let wrap (soft wraps): that
needs one more flag per line.

@@raku/lib/VTScreen.rakumod:263-333@@

It is tested like any other library, without a terminal. These tests
run in a fraction of a second:

@@raku/t/vtscreen.t@@

### 18.9 Running a program on a pty

To feed the screen model, a program must run on a pty whose master we
hold. **PtyRun** opens one with `posix_openpt`, `grantpt` and
`unlockpt` (Part 7), sets its size with `TIOCSWINSZ`, and starts the
command on the slave through `setsid -c`. That makes the slave the
controlling terminal of a new session, which Raku's `Proc::Async` cannot
do by itself:

@@raku/lib/PtyRun.rakumod@@

Three details matter:

- **Close the parent's copy of the slave.** The reader thread learns
  that the program exited when `read()` on the master fails with `EIO`.
  That happens only when no process holds the slave open, the parent
  included.
- **Cut at UTF-8 boundaries.** A 4096-byte read can end in the middle
  of a character. `utf8-boundary` keeps the tail for the next read.
  Raku has a streaming decoder (18.17 uses it), but it holds back the
  last complete character too, in case a combining mark follows. For
  an interactive program that delays the echo of the last key.
- **utf8-c8.** Programs print bytes that are not UTF-8 (`cat` of a
  binary file). `decode('utf8-c8')` keeps them as special graphemes
  instead of dying.

`Supplier::Preserving` keeps the output that the program prints before
the caller has tapped `.output`. A plain `Supplier` drops it, and the
first prompt is lost.

### 18.10 Drawing only what changed

To show the screen model on the real terminal, the simplest way is to
clear and print every cell on every change. That works, but it sends
the whole screen each time, and the terminal flickers. curses keeps two
copies, the screen it wants ("stdscr") and the screen it believes is
shown ("curscr"), and sends the difference (Part 12). **Render** does
the same per cell:

@@raku/lib/Render.rakumod@@

It moves the cursor only when the next cell to draw is not where the
cursor already is, and sends SGR only when the pen changes. A key typed
at a shell prompt changes one or two cells, so the frame is a cursor
move and a character or two, where a full redraw is several kilobytes.
`$.sent` counts the bytes so that the saving can be checked.

### 18.11 A one-pane multiplexer

The pieces make a small tmux: a program on a pty, a screen model fed
by its output, a renderer that draws the model in a frame, and keys
from the user passed to the program:

@@raku/mux.raku@@

The `react` block waits on four sources at once: the program's
output, a 30 Hz timer that redraws when the model changed, `SIGWINCH`,
and the keys. A thread reads the keyboard, because `read-some` blocks
for up to 0.1 s. Some points to note:

- **Resizing.** On `SIGWINCH` the multiplexer resizes its model and the
  pty. The kernel then sends `SIGWINCH` to the program in the pane,
  which redraws (Part 4). This chain is the same in tmux.
- **Scrollback.** `Ctrl-] c` saves `$screen.history`: what scrolled off
  the top of the pane, which the real terminal never saw because the
  pane is smaller than the screen. This is the buffer that `tmux
  capture-pane -S -` reads.
- **One write per read.** Keys from one `read` go to the pty in one
  `write`. Written one byte at a time, a multi-byte character can reach
  the line editor of the shell in two pieces, and some line editors
  then show garbage.
- **Replies.** `$screen.reply` sends the answer to `CSI 6 n` to the
  program. Without it, programs that ask for the cursor position (the
  zsh prompt with some themes, fish) wait for an answer that never
  comes.

### 18.12 Testing full-screen programs

A screen model also tests programs. Run the program on a pty, type
into it, and check what the screen shows. `expect` (Don Libes, NIST, 1990†)
does this on the byte stream. Test tools for full-screen programs do
it on a screen model, because only the screen shows what the user sees
after redraws and cursor moves. Here `vim` is tested:

@@raku/test-vim.raku@@

```
ok 1 - vim draws its empty-line tildes
ok 2 - and uses the alternate screen
ok 3 - typed text appears
ok 4 - on the first line
ok 5 - back on the main screen after :wq
ok 6 - the file was written
1..6
```

`screen-shows` waits for a pattern with a timeout, never for a fixed
time: on a loaded machine vim takes longer to start, and on a fast
one a fixed sleep wastes time.

### 18.13 Reading tmux's buffers

tmux keeps a screen model of every pane, like VTScreen, and lets other
programs read it [48]. `capture-pane -p` prints the screen, `-e` keeps
the SGR sequences, and `-S -N` starts N lines up in the history.
`send-keys` writes to the pane's pty master. `pipe-pane` copies
everything the pane prints from then on to a command, like `script`:

@@raku/tmux-drive.raku@@

```
== with colours ==
"\x[1B][31mred\x[1B][39m"
== with 20 lines of history ==
(1 2 3)
== pane.log ==
"echo logged\n\x[1B][?2004l\rlogged\n\x[1B][?2004hbash-5.3\$ "
```

The captured colours are tmux's own rendering of its model: the
program printed `ESC[0m`, and tmux writes `ESC[39m` (default
foreground), the smallest change from red. `pipe-pane`, on the other
hand, copies the raw bytes. They show bash turning bracketed paste mode
off (`?2004l`) before it runs a command and on again before the prompt.

Two weak points show here. `wait-for` must poll `capture-pane`, about
ten times a second, because tmux does not tell a client that a pane
printed something. And `send-keys` takes key names: `send-keys 'a b'`
types `a b`, but `send-keys a b` types `ab`, and `Enter` is a key
name, not text. Some programs avoid both problems by using tmux's
control mode (`tmux -C`), which sends each pane's output as
`%output` lines. The next sections use tuios, which was built with an
API from the start.
