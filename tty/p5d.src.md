
### 18.14 tuios: a multiplexer with an API

**tuios** (Gaurav Gosain, first commit September 2025) is a terminal
multiplexer written in Go [46]. Its screen looks like a desktop:
windows that float or tile, workspaces, a mouse. For this tutorial its
other half matters more. Every window runs a pty under a daemon, like
tmux's server, and the daemon has a documented protocol. Each verb of
the protocol is also a command of the `tuios` program. tuios was built
for programs that drive terminals, and AI coding agents in particular,
so it can wait for output, report when a command ends, and stream a
pane's bytes.

The words are those of a desktop:

- the **daemon** holds the sessions, and keeps them when every client
  has gone, like `tmux` without a client;
- a **session** is a desktop with nine **workspaces**†;
- a **window** is one pty and its screen model: what tmux calls a pane.
  Its name is unique in its session, so `-w build` always means the
  same window. Two windows of the same name are an error;
- a **client** is the `tuios` program that shows a session on a real
  terminal (`tuios attach`), or a program on the socket;
- `--server NAME` starts or reaches a separate daemon, with its own
  socket and its own saved sessions. The tutorial uses `--server
  tutorial`.

The commands that matter here:

| Command | tmux |
|---------|------|
| `new --detach` | `new -d` |
| `new-window` | `new-window` |
| `send-text` | `send-keys -l` |
| `send-keys` | `send-keys` |
| `capture-pane` | `capture-pane` |
| `wait-for` | (polling) |
| `run` | (none) |
| `subscribe` | `-C` mode |
| `record-pane` | `pipe-pane` |
| `screenshot` | (none) |

Some notes on the table:

- `send-text` types its argument as it is, newlines included.
  `send-keys` takes key names, like tmux's `send-keys`.
- `wait-for window-output --pattern RX` returns when the screen matches
  a regular expression (Go syntax). Other conditions wait for a window
  to be idle, to exit, or for a command to finish.
- `run` types a command, waits for it to end, and returns its exit code
  and output. It needs a shell that sends **OSC 133** marks (Part 10):
  the prompt, command start and command end sequences that FinalTerm
  introduced and that the zsh, fish and bash integrations of most
  terminals now send. A plain `bash --norc` does not send them, and
  `run` then refuses with a clear message.
- `capture-pane` takes `--ansi` for SGR, `--scrollback` with
  `--lines N` (0 for all of it), `--trim`, and `--unwrap`, which joins
  lines that the pane wrapped.

Here is the tmux driver (18.13) again, with tuios:

@@raku/tuios-drive.raku@@

```
== with colours ==
"\x[1B][31mred\x[1B][m          ...         "
== whole history, first lines ==
(bash-5.3$ seq 1 30; printf '\e[31mred\e[0m\n' 1 2)
```

The program has no polling loop: `wait-for` returns when the pattern
appears. Three traps showed up while writing it:

- The pattern is matched against the screen's lines with their
  trailing blanks removed. `'\$ $'` never matches a prompt `$ `.
- `^` matches at the start of the screen only, unless the pattern
  starts with `(?m)`, as in Go and in Perl.
- `kill-server` saves the sessions that are still open, and the next
  daemon of the same name brings them back. Kill the session first.

### 18.15 Talking the tuios protocol

The `tuios` commands print text for people. A program can speak to the
daemon directly instead [46]. The daemon listens on a Unix socket:
`$XDG_RUNTIME_DIR/tuios/tuios.sock`, or
`$XDG_RUNTIME_DIR/tuios/servers/NAME/tuios.sock` for a named server.
The protocol is one JSON object per line each way. A request has an
id, a verb and parameters, and its reply carries the same id:

```json
{"id":3,"verb":"capture-pane","params":{"session":"demo","window":"sh"}}
{"id":3,"result":{"type":"capture","content":"bash-5.3$ ..."}}
{"id":4,"error":{"code":"window_not_found","message":"...","hint":"..."}}
```

A line without an id is an event (18.16). The first request is
`hello`, which gives the daemon the client's name and protocol version
and returns the daemon's. `tuios list-verbs` lists the verbs and
`tuios list-verbs VERB` their parameters. The module **Tuios** wraps
one connection:

@@raku/lib/Tuios.rakumod@@

`request` sends a line and returns a `Promise`. A tap on the
connection's bytes splits them into lines, finds the promise of each
reply by its id, and keeps or breaks it. So several requests can be
in flight on one connection, and `call` is just `await request`. The
promise is broken with the error object, so an error is data: its
`code` is stable, and a program can test it. The reader runs on
another thread than the callers, so the two hashes of waiting requests
are behind a `Lock`.

The connection goes through **socat**, run by `Proc::Async`, rather
than through Raku's own `IO::Socket::Async.connect-path`. The latter
is the natural choice, and it worked for short sessions. But with the
Rakudo of this tutorial (2026.08), longer ones ended with
`free(): invalid size` or a segmentation fault, inside libuv's
`uv__pipe_close`, while the program still ran. The same program
through socat never failed. When a runtime crashes below your code,
moving the I/O to another process is a quick way to check, and
sometimes the fix.

The program that uses it:

@@raku/tuios-json.raku@@

```
window 2542434b-666c-4534-8574-34f566f072f2
exit 2, 13 ms: "/nonexistent": No such file or directory (os error 2)
exit 0, 4 ms: green and a very long line that the pane must wrap ...
rows on screen: 9, lines unwrapped: 6
styled: "\x[1B][32;1mgreen\x[1B][m and a very lo
error code: window_not_found
```

The window runs the reader's own shell (here zsh, which sends OSC 133
marks), so `run` works and returns exit codes: 2 for the failed `ls`.
The window is 78 columns wide, so the long line takes several rows:
`unwrap` gives it back as one line, which is what a test usually
wants to match. With `styled`, tuios writes SGR from its own model, so
`ESC[1;32m` comes back as `ESC[32;1m`. Capture shows what is on the
screen. It does not show which bytes put it there.

### 18.16 Watching what happens: events

`subscribe` turns a connection into a stream of events. The daemon
then sends a line for each thing that happens in the session: a window
opened, closed or retitled, a program that switched to the alternate
screen, and, from the OSC 133 marks, each command that starts and
finishes, with its exit code and duration:

@@raku/tuios-watch.raku@@

The `react` block waits for two things: the events, and a timer that
ends the program after `--for` seconds. While it ran, another terminal
ran a failing command, `less`, and a `printf` that set the window's
title with OSC 2:

```
19:20:25 f7eff771 $ sleep 0.3; cat /nonexistent
19:20:25 f7eff771   exit 1 in 307 ms
19:20:25 f7eff771 $ less /etc/hostname
19:20:26 f7eff771   alt-screen on
19:20:26 f7eff771   alt-screen off
19:20:26 f7eff771   window-retitled
19:20:26 f7eff771   exit 0 in 721 ms
19:20:27 f7eff771 $ printf "\e]2;new title\a"
19:20:27 f7eff771   window-retitled
19:20:27 f7eff771   exit 0 in 4 ms
```

This is a flight recorder for a terminal, built from information that
programs already send: the shell's marks and the programs' mode
changes. tmux gives the same through control mode, but as output to
parse, not as events. Adding `output` to the `types` makes the daemon
send an event for each burst of output, which is how an agent waits for
a long build without asking every second.

### 18.17 Mirroring a pane: stream-pane

`capture-pane` returns tuios's idea of the screen. `stream-pane`
returns the bytes themselves, so that a client can run its own
emulator. This is how tuios's own `pane-view` works, and how a client such as a
phone app shows a pane [46]. After the JSON reply, the connection
switches to binary frames: one type byte, a 4-byte big-endian length, the payload:

| Frame | Payload |
|-------|---------|
| `S` | seq, cols, rows, bytes |
| `O` | seq, bytes |
| `R` | seq, cols, rows |
| `E` | JSON error |
| `X` | why it ended |
| `I` | keys (sent) |
| `L` | cols, rows (sent) |

The `S` snapshot comes first. It holds bytes that paint the current
screen, up to 500 rows of history included, on a fresh emulator. `O`
frames continue from there. `seq` counts the bytes of the stream: a
client that loses its connection reconnects with `from_seq` and gets
only what it missed. The client sends `I` frames to type, and `L`
frames to hold the pane at a size. A client must skip frame types it
does not know, because later daemons may add some.

With that, VTScreen can be tested against tuios: feed it the stream,
type into the pane, and compare our screen with tuios's capture. Two
emulators that read the same bytes must show the same text. Where they
do not, one of them has a bug. This is **differential testing**, and
it finds bugs that tests written by hand do not:

@@raku/tuios-mirror.raku@@

```
stream from seq 190, 78x22, mode snapshot
ours after seq 242:
  │red café ──
  │bash-5.3$ echo mirrored
  │mirrored
  │bash-5.3$
identical: 21 rows
```

Two details of the code:

- **A streaming decoder.** An `O` frame can end in the middle of a
  UTF-8 character. `Encoding::Registry.find('utf-8').decoder` returns a
  decoder that keeps the incomplete bytes for the next `add-bytes`.
  (18.9 explains why PtyRun does not use it.)
- **A preserving supplier.** The `S` frame arrives in the same read as
  the reply, before `react` has tapped `.frames`. With a plain
  `Supplier` it was lost, and the first `O` frame then reached a screen
  that did not exist yet. Tuios.rakumod uses `Supplier::Preserving`
  for frames, as PtyRun does for output.

On this pane the two screens agree. The test is only as strong as the
bytes that go through it: a shell prompt and an `echo` use a small
part of VTScreen. To make it stronger, run a program that draws a lot,
such as `htop` or `vim` with a colour scheme, and compare the styled
capture with `ansi-line`. Each difference is either a bug in VTScreen,
which then gets a test in `t/vtscreen.t`, or a feature that VTScreen
leaves out on purpose.
