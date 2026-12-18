
# Part 17. Terminal buffers in the kernel

Earlier parts describe the tty as a chain: a driver, a line discipline
and a process (Part 1, Part 7). Each link in that chain holds bytes for
a while. This part lists those buffers. It then covers the calls that
measure them, empty them, stop them, or push bytes into them. Last, it
covers the tools that read them from outside: recorders, snoopers,
`reptyr`, and the Linux console's `/dev/vcs` devices. Part 18 then does
the same for the buffers that live in user space, inside emulators and
multiplexers.

### 17.1 Where the bytes wait

A byte typed on a terminal passes three places before `read()` returns
it. In Linux they are:

- **The flip buffer.** The driver puts each received byte in a
  `tty_buffer`: a chain of chunks owned by the tty's port. A work item
  then hands the chunks to the line discipline. The name comes from the
  older design, which flipped between two fixed halves (one filled by
  the interrupt while the other was read)†.
- **The line discipline's read buffer.** N_TTY keeps a ring of 4096
  bytes (`N_TTY_BUF_SIZE`)†. In canonical mode a line ends at 4095
  characters, so there is room for the newline. When the ring is full
  N_TTY stops reading the flip buffer. With `IXOFF` set it also sends
  STOP to the other end, and with `IMAXBEL` it rings the bell when more
  arrives†.
- **The echo buffer.** Echoes are queued apart from output, so that a
  program's output and the echo of typing do not interleave inside an
  escape sequence†.

Output goes the other way. `write()` hands bytes to the line discipline,
which applies `OPOST` (Part 7) and passes them to the driver. A serial
driver keeps a transmit ring (`xmit_buf`, one page)†. A pty has no
transmit ring of its own: a write on one side lands in the flip buffer
of the other. So a pty's "output queue" is the input queue of its peer,
and a program that writes to a pty whose master is not read blocks when
that queue is full. This is the classic hang of a program run by a
supervisor that stopped reading its output.

The BSD kernels have the same structure under other names: `clist`
queues in the old kernels (raw, canonical and output queues: `t_rawq`,
`t_canq`, `t_outq`)†, and ring buffers in FreeBSD's tty layer since
FreeBSD 8 (2009†).

### 17.2 Measuring: FIONREAD and TIOCOUTQ

Two ioctls ask how full the queues are [45]:

```c
int n;
ioctl(fd, FIONREAD, &n);   /* bytes waiting to be read; also TIOCINQ */
ioctl(fd, TIOCOUTQ, &n);   /* bytes written but not yet sent        */
```

In canonical mode `FIONREAD` counts only complete lines on some systems
and every byte on others†, so portable code uses it as a hint. A
program that wants "everything typed so far" (a paste, or the rest of
an escape sequence) more often sets `VMIN=0` and a short `VTIME`, and
reads until `read()` returns 0. The Raku tutorial does this (18.3).

`tcdrain(fd)` waits until the output queue is empty. `tcsetattr` with
`TCSADRAIN` does the same before it changes the modes, and
`TCSAFLUSH` also throws away unread input. That is why a program that
enters raw mode with `TCSAFLUSH` loses keys typed just before.

### 17.3 Emptying: tcflush, VDISCARD and the flush characters

`tcflush(fd, TCIFLUSH)` drops received input that was not read,
`TCOFLUSH` drops output not yet sent, and `TCIOFLUSH` does both [21].
Shells and editors flush input after an error, so that keys typed ahead
are not run as commands. The kernel flushes too: the `INTR`, `QUIT` and
`SUSP` characters flush both queues unless `NOFLSH` is set (Part 7).

**VDISCARD** (usually Ctrl-O) is the user's flush. On the BSDs it
toggles the `FLUSHO` flag, which throws away output until it is typed
again or the program reads input. It came from TOPS-10 and TENEX, where
^O stopped a long listing†. Linux defines the character but does not
act on it: `termios(3)` says it is "not supported under Linux" [54].

**Packet mode** tells the master side what happened to the queues. A
program that sets `TIOCPKT` on a pty master reads a status byte before
each chunk. The status bits include `TIOCPKT_FLUSHREAD`,
`TIOCPKT_FLUSHWRITE`, `TIOCPKT_STOP` and `TIOCPKT_START`. `rlogind`
used them to tell the client to discard what it had buffered when the
user pressed the interrupt key, so the screen stopped at once†.

### 17.4 Stopping: tcflow and flow control

`tcflow(fd, TCOOFF)` suspends output and `TCOON` resumes it: the same
as the user typing STOP and START (Ctrl-S, Ctrl-Q) with `IXON` set.
`TCIOFF` and `TCION` send the STOP and START characters to the other
end, asking it to pause. With a pty the "other end" is the program on
the master, which receives the characters as data. Terminal emulators
leave `IXON` on by default, which is why Ctrl-S still freezes a shell
in 2026 and why many shells' setup files run `stty -ixon`.

### 17.5 Injecting: TIOCSTI

`TIOCSTI` ("simulate terminal input") pushes one byte into the input
queue, as if it had been typed [45]:

```c
char c = 'x';
ioctl(fd, TIOCSTI, &c);
```

It came with 4.2BSD†. `csh` used it for filename completion and
`mail` for editing the message being written: they pushed the text
back so the user could edit it in the kernel's line editor. On Linux
the caller needs the tty to be its controlling terminal, or
`CAP_SYS_ADMIN`.

The trouble is that any process that can open the terminal can type
into it. A program run with `su` or `sudo` keeps the terminal of the
shell that started it. If it pushes `rm -rf ~\n` into the queue and
exits, the parent shell reads and runs the command with its own
rights. The same bug has turned up in sandboxes and container runtimes
that let the sandboxed program share the user's terminal. CVE-2017-5226
in bubblewrap is one example†.

The fixes were to remove the call or to fence it:

- **OpenBSD** removed `TIOCSTI` in June 2017, after Theo de Raadt fixed
  the last users in its base system (`csh` and `mail`) [40].
- **Linux 6.2** (released 19 February 2023) added the build option
  `CONFIG_LEGACY_TIOCSTI` and the sysctl `dev.tty.legacy_tiocsti`, both
  by Kees Cook. When they are off, `TIOCSTI` fails with `EIO` unless
  the caller has `CAP_SYS_ADMIN`. Several distributions now ship with
  them off [39].

The safe way to type into a terminal is from its master side: write to
the pty master. Multiplexers do this. `tmux send-keys` and tuios's
`send-text` (18.14) are the user-level form of `TIOCSTI`, limited to
panes the multiplexer owns.

### 17.6 Watching: script, snoopers and BPF

A tty's bytes can be copied without touching its buffers, by putting a
pty in the middle. **script** (3.0BSD, 1979†) starts a shell on a new
pty and copies everything that passes into a file called
`typescript`. The util-linux version, which Linux systems ship, also
writes a **timing file** that `scriptreplay` uses to replay at the
original speed [43]. The timing file has two formats:

- **classic**: one line per chunk of output: the delay since the last
  chunk in seconds, then the chunk's size in bytes;
- **advanced** (`-m advanced`, util-linux 2.35, 2020†): each line starts
  with a type: `O` output, `I` input, `S` signal, `H` header. Header
  lines record the terminal type, size, shell, command and exit code.

`scriptlive` (util-linux 2.35†) re-runs the recorded input in a new
shell, at the recorded speed: a replay of the typing, not of the
screen. The tutorial converts both timing formats to asciicast
(18.18).

**ttyrec** (Satoru Takabayashi, 2000†) records the same way into a
format of its own: a 12-byte header (seconds, microseconds, length)
before each chunk. It became the format of public NetHack game
servers, whose games are replayed with `ttyplay` and `ipbt`†.
**asciinema** (Marcin Kulik, 2011) replaced it for most uses with a
JSON format (18.19) [42].

Other tools watch a terminal that is already running:

- `strace -e trace=read,write -p PID` and `peekfd` (from psmisc) attach
  with `ptrace` and print the bytes a process reads and writes.
- **ttysnoop**, first a pty proxy of the 1990s†, now names a BPF tool
  in bcc by Brendan Gregg (2016†). It hooks the kernel's `tty_write`
  and copies every write to one tty, with no proxy and no ptrace.
- **conspy** (†) shows and types into a Linux virtual console, using
  `/dev/vcsa` (17.8) and `TIOCSTI`.

All of them need root or the same user as the target. A terminal's
buffers are as private as its owner's files.

### 17.7 Moving: reptyr

**reptyr** (Nelson Elhage, January 2011) moves a running program to
another terminal [41]. It attaches to the process with `ptrace` and
makes it run system calls it chooses. The process opens the new
terminal, `dup2`s it over its file descriptors 0, 1 and 2, and with
`setsid` and `TIOCSCTTY` makes it its controlling terminal. This is
how a long job started over `ssh` without `tmux` moves into a `tmux`
pane. Version 0.4 (2014†) added `-T`, which instead takes the master
side of the old pty from the process that owns it: it moves the whole
session, children included. Many distributions forbid ptrace of
processes that are not children (Yama's `ptrace_scope`), so reptyr
often needs `sudo` or a sysctl change.

### 17.8 The Linux console's buffers: /dev/vcs*

The Linux virtual console (Part 6) is a terminal emulator inside the
kernel, so its screen is a kernel buffer, and the kernel lets programs
read and write it [44]:

- **/dev/vcsN** holds the text of console N, without newlines: rows
  times columns bytes. `/dev/vcs` (minor 0) is the console in front.
- **/dev/vcsaN** starts with four bytes: rows, columns, cursor column
  and cursor row. Then come two bytes per cell: the glyph and the VGA
  attribute byte (foreground in the low nibble, background in the
  high).
- **/dev/vcsuN** (Nicolas Pitre, 2018, Linux 4.19†) gives one 32-bit
  Unicode code point per cell, in the machine's byte order. It exists
  because the glyph in `vcsa` is a font position, not a character: on
  a console whose font is not Latin-1 the bytes mean nothing to a
  reader. Its minor numbers are those of `vcs` plus 64. It fails with
  `ENODATA` when the console is not in UTF-8 mode. Pitre wrote it for
  **BRLTTY**, the screen reader that shows the console on a Braille
  display.

Writing to `/dev/vcsaN` changes the screen in place, so these devices
are also how `setterm -dump` and screen readers work. The tutorial
reads a `vcsa` dump from Raku (18.21).

**TIOCLINUX** carries the console's other buffer commands. Its first
byte is a subcode: 2 sets the **selection** (the text marked with the
mouse by `gpm`), 3 pastes it into the input queue of the console, 12
reports which console is in front. Since Linux 6.7 (2024†) the
selection subcodes need `CAP_SYS_ADMIN`, for the same reason as
`TIOCSTI`.

### 17.9 Summary

| Buffer | Owner | Read by |
|--------|-------|---------|
| flip | driver | ldisc |
| read ring | N_TTY | `read()` |
| output | driver | device |
| peer queue | pty | master |
| screen | emulator | Part 18 |
| vcs | console | `/dev/vcs*` |

- **Measure** a queue with `FIONREAD` (input) and `TIOCOUTQ` (output).
- **Empty** it with `tcflush`, or wait for it with `tcdrain`.
- **Stop** it with `tcflow`.
- **Inject** into it with `TIOCSTI`, now restricted on Linux and
  removed on OpenBSD, or better, by writing the master side.
- **Copy** what passes with `script`, `ttyrec`, `asciinema`, strace or
  BPF; **move** its program with `reptyr`.
- **Read** the console's screen with `/dev/vcs`, `/dev/vcsa` and
  `/dev/vcsu`.
