# Terminals and ttys in Unix

*A definition and history of the devices, the kernel interfaces, the
escape-sequence systems, the terminal databases and the fonts. When, where
and who.*

December 2026.

## How to read this document

The text has 23 numbered parts. Parts 1–7 are about the tty as a kernel
object: where the idea came from and how the programming interface grew.
Parts 8–12 are about what travels on the wire: the terminals themselves,
the escape sequences, and the software that hides their differences.
Parts 13–16 are about fonts, terminal emulators, multiplexers and remote
login. Parts 17 and 18 are about the buffers that hold a terminal's
bytes: in the kernel (17), and in user space, as a tutorial in Raku
(18). Part 19 uses all of it to ask what mrak, rak on mutsu, can be
in a browser tab, from a static folder or a server. The rest is a
timeline (20), the list of sources (21), a glossary (22) and an
index (23).

**About the sources.** Facts that were checked against a source carry a
reference number in square brackets, such as [12]. The numbers point to
the list in part 21. Many of those sources are primary: Bell Labs manuals,
standards documents, Usenet and TUHS posts by the people involved, and
vendor announcements. Some are good secondary sources, such as vt100.net,
Thomas Dickey's FAQs and Wikipedia. A fact marked † was *not* checked
against a source while this was written. It is the usually quoted figure
and should be verified before it is relied on. When sources disagree, the
text says so instead of picking one silently.

**About the examples.** Escape sequences are written with `ESC` for byte
0x1B, `CSI` for `ESC [`, `OSC` for `ESC ]`, `DCS` for `ESC P`, `ST` for
`ESC \` and `BEL` for byte 0x07. `^X` means Control-X, the byte you get by
clearing bits 5 and 6 of the letter (`^C` is 0x03).

# Part 1. Definitions and the shape of the system

### 1.1 What a terminal is

A **terminal** is the device at the human end of a computer. It has an
input side (a keyboard, later also a mouse) and an output side (paper,
later a screen). The terminal is *not* the computer: between the two runs
a communication line, at first a pair of wires carrying a serial signal.
The word comes from telegraphy and telephony, where a terminal is the
equipment at the end of a line.

Three generations of hardware fill the history:

1. **Teleprinters** (hard-copy terminals). The best known in the computer
   world are the Teletype Model 33 and Model 37. Output is printed on paper
   as it arrives. What has been printed cannot be changed.
2. **Video display terminals**, also called *glass ttys* or CRT terminals.
   They range from the Datapoint 3300 (1969) and DEC's VT05 (1970) to the
   VT100 (1978) and its descendants up to the VT520 (1994). The screen can
   be redrawn, so the computer can move a cursor and rewrite parts of it.
   That is why control sequences were needed.
3. **Terminal emulators**: programs that draw a character grid in a window
   and behave like a video terminal: xterm (1984), and later every terminal
   window on Linux, macOS and Windows. No serial line is involved. The
   emulator talks to the programs through a *pseudo-terminal*.

A fourth kind sits beside these: the **system console**. It is the
terminal wired to the machine itself and used for boot messages and
emergencies. On a PDP-11 it was a teletype on the console serial port. On a
PC running Linux it is the kernel's own built-in terminal emulator, drawing
on VGA text mode or a framebuffer.

### 1.2 What a tty is

In Unix, **tty** means a character device that has the terminal
semantics: line editing, echo, signal characters and modes that can be
changed. The abbreviation is from *teletypewriter* (TTY was a common
abbreviation in telegraph practice and for the Teletype trade mark). The
Unix First Edition manual of 3 November 1971 already has a `tty` page
describing "the console typewriter" and how input is processed [1].

The name is everywhere in Unix and its descendants:

- device names: `/dev/tty` (the calling process's controlling terminal),
  `/dev/tty1` (Linux virtual console 1), `/dev/ttyS0` (first PC serial
  port), `/dev/ttyUSB0`, `/dev/ttyp0` (old BSD pty slave), `/dev/pts/3`
  (Unix98 pty slave);
- commands: `tty(1)` prints the name of the terminal on standard input;
  `stty(1)` sets terminal modes; `getty(8)` opens a line and asks for a
  login;
- library calls: `isatty(3)`, `ttyname(3)`;
- kernel structures: in Linux, `struct tty_struct`, `struct tty_driver`,
  `struct tty_ldisc`, `struct tty_port`, `struct tty_buffer`.

A tty is therefore an *interface* more than a device. A serial port, a
virtual console, a USB modem, or the slave side of a pty all look the same
to a program, because they share the tty layer.

### 1.3 The three layers

From hardware up to the program, every tty has the same three layers.

1. **Driver.** It knows the hardware: a UART register, the VGA text
   buffer, the other end of a pty. It moves bytes in and out.
2. **Line discipline.** It sits in the middle and holds most of what makes
   a tty a tty: the input buffer, line editing, echo, CR/NL translation,
   turning `^C` into `SIGINT`, flow control with `^S`/`^Q`. The default
   discipline on Linux is `N_TTY`. Other disciplines turn the same serial
   line into something else entirely: `N_SLIP` and `N_PPP` make it a
   network interface, `N_GSM` speaks the GSM 07.10 multiplexing protocol to
   a modem, `N_HCI` drives Bluetooth controllers.
3. **tty core.** It is the generic layer that the system calls reach
   (`read`, `write`, `ioctl`, `poll`). It also handles the
   job-control rules that depend on sessions and process groups.

The term *line discipline* comes from the early Unix kernels. Seventh
Edition had a table of them (`linesw`). Berkeley added a "new" discipline
next to the old one for job control (see 4.3). STREAMS in System V
replaced the table with a stack of modules (see 5.2).

### 1.4 Canonical and non-canonical input

The line discipline has two main input modes.

- **Canonical mode** (`ICANON` set, called *cooked* in older texts). The
  discipline collects a whole line. The user can edit it with the erase
  character (`VERASE`, usually `^?` or `^H`), the word-erase character
  (`VWERASE`, `^W`), and the kill character (`VKILL`, `^U`), which erases
  the whole line. A `read()` returns only when a line is finished by NL,
  EOL, EOL2 or EOF (`^D`). This is how `cat` and the shell's simplest
  prompts receive input.
- **Non-canonical mode** (`ICANON` clear, near what older texts call
  *raw* or *cbreak*). Every byte is available at once. Two parameters,
  `VMIN` and `VTIME`, say when `read()` returns: after at least `VMIN`
  bytes, or after `VTIME` tenths of a second, or a mix of the two. Full-
  screen programs (editors, pagers, shells with line editing such as bash's
  readline or zsh's ZLE) use this mode and do their own editing.

The old Unix terms map onto termios flags like this:

- *cooked*: `ICANON | ISIG | IEXTEN | ECHO` and output processing on;
- *cbreak* (from Berkeley): non-canonical, but signals and output
  processing stay on;
- *raw*: everything off. `cfmakeraw(3)` gives this setting.

### 1.5 Pseudo-terminals

A **pseudo-terminal** (pty) is a pair of character devices. The **slave**
side (since 2020 often called the *subsidiary* or *pty* side) behaves
exactly like a terminal. A shell or an editor runs on it. The **master**
side (also called *manager* or *ptmx* side) is held by another program, the
one that plays the human's part. What the master writes appears as typed
input on the slave. What programs write to the slave can be read from the
master.

Programs that hold masters include terminal emulators (xterm, kitty), remote
login servers (`telnetd`, `rlogind`, `sshd`), recorders (`script`),
automation tools (`expect`), multiplexers (`screen`, `tmux`, tuios), and
editors that host shells (Emacs `M-x shell`, Neovim `:terminal`).

### 1.6 Sessions, process groups and the controlling terminal

Job control needs the kernel to know which processes "own" the keyboard.
The model, from BSD and standardised by POSIX, is:

- A **session** is a set of process groups, usually all the jobs started
  from one login. `setsid()` makes a new session. The calling process
  becomes its *session leader*.
- A **process group** is a set of processes treated as one job, such as
  every stage of a pipeline. `setpgid()` puts a process in a group.
- A session may have one **controlling terminal**. The first tty that a
  session leader opens (without `O_NOCTTY`) becomes it. Linux also has
  `ioctl(TIOCSCTTY)`. `/dev/tty` is an alias for it.
- One process group in the session is the **foreground process group**
  (`tcsetpgrp()`). Signal characters typed on the terminal (`^C`, `^\`,
  `^Z`) send `SIGINT`, `SIGQUIT` or `SIGTSTP` to that whole group.
- A background process that reads from its controlling terminal gets
  `SIGTTIN`. If `TOSTOP` is set, one that writes gets `SIGTTOU`. By default
  either signal stops the process. The shell then reports it as stopped.
- When the terminal hangs up (modem carrier lost, last master closed),
  the session leader gets `SIGHUP`. That is why `nohup` exists.
- When the window size changes, the foreground group gets `SIGWINCH`.

### 1.7 Escape sequences and terminal databases

The data stream from the computer to the terminal mixes printable text and
**control functions**. A single control character is a byte below 0x20
(the C0 set), such as CR, LF, BS, HT, BEL. Longer commands begin with ESC
and are therefore called **escape sequences**. Their syntax was
standardised in ECMA-48 / ANSI X3.64 / ISO 6429 (part 9). Before that
standard, and for years after it, every maker of terminals invented its own
codes.

A **terminal database** records which codes a given model uses. Programs
look up the model named in the environment variable `TERM` and get the
string for "clear the screen" or "move to row r, column c". The two
databases are **termcap** (Berkeley, 1978–79) and **terminfo** (AT&T,
1982–84) [7][19]. Part 11 covers them.

### 1.8 The journey of one keystroke

To make the layers concrete, follow the letter `a` and then `^C` through a
modern stack: a GPU terminal emulator, running tmux, running bash, running
`sleep 100`.

1. The keyboard sends a scancode. The Linux input layer turns it into a
   key event, and the Wayland compositor passes the event to the focused
   window, the terminal emulator.
2. The emulator converts the event into bytes, using its keyboard
   encoding. `a` becomes 0x61. `Ctrl+C` becomes 0x03 in the legacy
   encoding, or a `CSI 99;5u` sequence if the application turned on the
   kitty keyboard protocol (10.8).
3. The emulator writes the bytes to its **pty master**.
4. In the kernel, the pty driver hands them to the slave side's **line
   discipline**. The slave belongs to the tmux client.
5. The tmux client has set its tty raw, so `N_TTY` passes 0x03 through as
   data without generating a signal. tmux reads it and decides which pane
   it is for. Each tmux pane is in turn a pty that the tmux *server* holds
   the master of. tmux writes 0x03 to that pane's master.
6. On the pane's slave, bash is not reading: `sleep` is in the foreground,
   and the slave is in cooked mode with `ISIG` set. The line discipline
   sees 0x03 equal to `VINTR`, flushes its input queue, and sends
   `SIGINT` to the foreground process group. `sleep` dies. If `ECHOCTL`
   is set, the discipline also echoes `^C` back through the master.
7. bash, waiting in `waitpid()`, wakes up, puts its own process group back
   in the foreground with `tcsetpgrp()`, switches the tty to raw mode for
   readline, and prints a new prompt.
8. The prompt bytes go back through the slave, the master, tmux's screen
   model and redraw, tmux's own pty, the emulator's parser, and finally the
   glyph renderer.

Every arrow in that list is something this document covers: the input
model (1.4), signals (1.6), ptys (4.4, 5.4, 6.4), the escape-sequence
parser (9.7), and glyph rendering (13).

# Part 2. Before Unix: telegraph, teleprinter, time-sharing

### 2.1 The five-unit codes: Baudot and Murray

The tty begins in the telegraph office. In the 1870s **Émile Baudot**, an
engineer of the French telegraph service, built a multiplex printing
telegraph that used a **five-unit code**: each character was five on/off
signals of equal length. Operators keyed the five units with five fingers
on a small keyboard. The unit of signalling speed, the **baud**, is named
after him†.

Around 1901 **Donald Murray**, a New Zealander working in Britain and the
United States, changed the code so that it suited a typewriter keyboard
and paper tape. Frequent letters got the patterns that wore the machinery
least. He also introduced *format effectors*: separate codes for **carriage
return** and **line feed**†. The two-code end of line used by ASCII,
CP/M, DOS and Windows, and the `ONLCR` flag of a Unix tty, go back to
these mechanical needs.

Murray's code, with Western Union's changes, was standardised by the CCITT
as **International Telegraph Alphabet No. 2 (ITA2)** in the 1920s–1930s†.
Five bits give only 32 codes, so ITA2 uses two shift codes, LTRS and FIGS,
to switch between letters and figures. The idea of a code that changes the
meaning of what follows returns later as ESC and the ISO 2022 shifts.

### 2.2 Teletype Corporation

The word "teletype" is a trade name. The company began as the **Morkrum
Company**, formed in Chicago in 1906 by **Joy Morton** (of Morton Salt),
who financed it, and the engineer **Charles Krum**. The name joins their
surnames [15]. Charles's son **Howard Krum** worked on the synchronisation
of start-stop printing telegraphs. In 1925 Morkrum merged with
**Edward Kleinschmidt**'s company to form Morkrum-Kleinschmidt. In 1928 the
company renamed itself after its product, the **Teletype Corporation**. In
1930 **AT&T** bought it for about 30 million dollars (Time magazine
reported $31.5 million), and it became part of **Western Electric**, AT&T's
manufacturing arm [15]. Sources disagree about the earlier dates (some say
1902).

Teletype machines carried the US telex network (TWX) and wire services, and
served as military teleprinters. The **Model 15** (1930) was a five-unit
Baudot page printer. Around 200,000 were built and it was a workhorse of
World War II [15]. The firm survived as AT&T Teletype until 1990 [15].

### 2.3 The serial line: start-stop, current loop and RS-232

Teletypes sent each character **asynchronously**. A *start bit* told the
receiver to begin timing. The data bits followed at a known rate, then one
or two *stop bits* gave the mechanism time to reset. This framing is still
how every UART works. The Model 33 used 1 start bit, 7 data bits, 1 even
parity bit and 2 stop bits at **110 baud**: 11 bits per character, so
exactly 10 characters per second [14].

The electrical signal of a teletype was a **20 mA current loop**, not a
voltage. In 1960 the Electronic Industries Association published
**RS-232**, the voltage-based interface between data terminal equipment
(DTE: the terminal or computer) and data circuit-terminating equipment
(DCE: the modem)†. Its control signals reach the Unix tty layer:

- **DTR** (data terminal ready) and **DCD** (carrier detect): carrier loss
  causes a *hangup*, which sends `SIGHUP`. The termios flags `HUPCL` and
  `CLOCAL` control this.
- **RTS** and **CTS** (request and clear to send): hardware flow control,
  `CRTSCTS` in Linux termios.

Unix tty speeds are still named as RS-232 baud rates: `B50`, `B75`, `B110`,
`B134` (for the IBM 2741's 134.5 baud), `B150`, `B300`, `B9600` and up to
`B4000000` on Linux. `B0` means "hang up".

### 2.4 ASCII and the control characters

The American Standards Association approved the first **ASCII** on
**17 June 1963**, as ASA X3.4-1963 [16]. It was a 7-bit code with no lower
case. Lower-case letters came in the **1967** revision. They were placed in
columns 6 and 7 so that each differs from its capital by one bit [16].

**Bob Bemer** of IBM had proposed an *escape* character in 1960, in a paper
titled "ESCape – A Proposal for Character Code Compatibility" [16]. It
became **ESC** (0x1B): a character that changes the meaning of the
characters after it. Bemer is often called "the father of ASCII". He also
proposed the backslash [16]. ESC is the root of every escape sequence in
this document.

The 32 control characters of ASCII (0x00–0x1F) and DEL (0x7F) show their
teleprinter origins:

| Byte | Name | Origin |
|------|------|--------|
| 0x00 | NUL | tape leader |
| 0x04 | EOT | end of message |
| 0x05 | ENQ | "who are you" |
| 0x07 | BEL | ring the bell |
| 0x08 | BS | back one column |
| 0x09 | HT | tab stop |
| 0x0A | LF | advance paper |
| 0x0D | CR | return carriage |
| 0x11 | DC1 | tape reader on |
| 0x13 | DC3 | tape reader off |
| 0x1B | ESC | code extension |
| 0x7F | DEL | punch all holes |

Notes on the table:

- **NUL** is no holes punched, which is what blank tape looks like. Unix
  ttys could pad output with NULs to give slow terminals time (the
  delay flags in 3.3).
- **ENQ** asked a teletype's *answer-back* drum to send its identity. VT
  terminals kept an answer-back message, and xterm has an `answerbackString`
  resource.
- **DC1 and DC3** started and stopped the paper-tape reader of a Model 33
  ASR. They became the software flow control characters **XON** and
  **XOFF**, typed as `^Q` and `^S`. Pressing `^S` still freezes most
  terminals (when `IXON` is set), which still surprises people.
- **DEL** is 0x7F, seven bits all set. On paper tape you could not remove a
  hole, but you could punch all seven over a wrong character, and readers
  ignored the result. That is why DEL is the last code, and why the
  "backspace" key sends `^?` on many terminals: the "Delete" key and the
  erase function merged. The rival choice, `^H` (BS), is the cause of the
  long `stty erase` confusion.
- **CR and LF** are separate because the carriage and the platen were
  separate mechanisms. Moving the carriage took longer than one character
  time. A Unix system stores only LF (`\n`) and the tty driver adds the CR
  on output when `ONLCR` is set.

### 2.5 The Teletype Models 33, 35 and 37

The **Model 33** was Teletype's cheap, light-duty ASCII machine,
introduced in 1963†. It came as the RO (receive only), KSR (keyboard
send-receive) and ASR (automatic send-receive, with paper-tape reader and
punch). It printed only upper case and lacked several characters, among
them `` ` ``, `{`, `|`, `}` and `~` [14]. At 10 characters per second it
was slow, but it cost under a thousand dollars, and it became the standard
console of minicomputers. Many sources note that its slowness shaped the
terse user interfaces of minicomputer systems, Unix included [14]. The
**Model 35** was the heavy-duty version of the same family.

The **Model 37** (1968) printed **15 characters per second** and had
**lower case**, extra symbols and a two-colour ribbon [14]. Its half-line
motions (forward and reverse) were used by `nroff` for super- and
subscripts. The First Edition Unix manual was typed on a Model 37 [1]. The
system expected a TTY 37 on the console [1], and the 1972 `stty` page has a
`tty37` setting with tab delays "tuned to the Teletype model 37" [2]. A
2025 TUHS discussion notes that early `troff`/`nroff` escape sequences
assumed a Model 37 [14].

Lower case matters for Unix. Because the developers had a lower-case
terminal, commands, file names and the C language are in lower case. For
upper-case-only terminals the Unix tty kept a mapping mode (`stty lcase`,
`XCASE`/`IUCLC`/`OLCUC` in termios). In that mode a login name typed all in
capitals made the system switch to upper case and to `\A` style escapes
for real capitals. Linux still has `IUCLC` and `OLCUC`, though POSIX
dropped them.

### 2.6 Time-sharing: CTSS and Multics

Before time-sharing, people submitted batch jobs on punched cards and did
not need terminals. Time-sharing made the terminal the normal way to use a
computer.

- **CTSS** (Compatible Time-Sharing System) at **MIT**, led by **Fernando
  Corbató**, was first shown in 1961 and was in service from 1963†. Users
  sat at IBM 1050 and 2741 typewriter terminals and Model 35 teletypes†.
- **Multics** (1965 onwards†), a joint project of MIT's Project MAC,
  **General Electric** and **Bell Labs**, generalised this. Its terminal
  handling already had erase and kill characters (Multics used `#` and
  `@`†) and a device-independent I/O system. Bell Labs left Multics in 1969.
  Its programmers, **Ken Thompson** and **Dennis Ritchie** among them,
  wanted a comfortable time-sharing system again, and wrote Unix.

The `#` and `@` defaults lived on in Unix for two decades (3.2).

### 2.7 DEC, Harvard and the first pseudo-teletypes

The idea of a fake terminal that a program drives is older than Unix.
**RFC 89** (19 January 1971), about the early ARPANET, mentions a
"DEC-style pseudo-teletype (PTY)" used at **Harvard** [5]. DEC's
PDP-10 operating systems (TOPS-10, and BBN's TENEX) had PTYs so that a job
could control another job as if typing at it. In a 2025 TUHS discussion,
Clem Cole traces the Unix pty to these Harvard and MIT DEC systems, not to
Multics [5].

# Part 3. Research Unix at Bell Labs (1969–1985)

### 3.1 From the PDP-7 to the PDP-11

Unix was written in 1969 on a little-used **DEC PDP-7** at **Bell
Telephone Laboratories, Murray Hill, New Jersey**, by Ken Thompson, with
Dennis Ritchie soon joining. In 1970–71 it moved to a **PDP-11/20**. The
group justified the machine by promising a text-processing system for the
patent department. That is one reason why `roff`, `nroff` and the
terminals that could print them mattered so much.

The console, and the first user terminals, were Teletypes. The PDP-11 had
the **DL11** asynchronous line interface (one line), and later the
**DH11** multiplexer (16 lines)†. Every user was on a serial line, so the
tty driver was one of the most used parts of the kernel.

### 3.2 The First Edition (November 1971)

The *UNIX Programmer's Manual*, First Edition, is dated **3 November
1971** [1]. Its section IV `tty` page describes the console: the system
expects a TTY 37, does erase and kill processing on input, and lets you
type a literal `@` or `#` by putting `\` before it [1]. The defaults were
**`#` to erase a character** and **`@` to kill the line**. A hard-copy
terminal cannot unprint, so erase just printed `#` and kill printed `@`
and the user carried on. The V6 `stty` page states the defaults openly:
"(Defaults are # and @.)" [2].

The First Edition already has the system calls **`stty`** and **`gtty`**
to set and get a terminal's mode. The 1971 page notes that they do not
apply to the console [1].

### 3.3 Modes, delays and the stty command (V2–V6, 1972–1975)

Through the early editions the mode word grew. The V6 manual (1975) [2]
describes a three-word structure: input speed and output speed in one
word, erase and kill characters in the next, and a flags word with:

- `EVENP`, `ODDP`: which parity to accept;
- `RAW`: no processing at all;
- `CRMOD`: map CR to LF on input and output LF as CR LF;
- `ECHO`: echo typed characters;
- `LCASE`: map upper case to lower case on input, for upper-case-only
  terminals;
- `XTABS`: expand tabs to spaces on output;
- **delay** bits: `NLDELAY`, `TBDELAY`, `CRDELAY`, `VTDELAY`.

The delays deserve a word. A teletype's carriage takes time to return, so
after a CR the driver must wait, or the next character prints while the
carriage is moving, as a smudge across the line. The driver either sent
padding (NULs) or simply paused. The 1972 `stty` page says the Model 37 tab
delay depends "on the amount of movement" [2]. These flags still exist in
POSIX termios as `NLDLY`, `CRDLY`, `TABDLY`, `BSDLY`, `VTDLY` and `FFDLY`.
Nobody has needed them since the 1980s.

The `stty(1)` command took symbolic names: `stty -echo`, `stty raw`,
`stty tty37`, `stty 300`. That interface has changed little in fifty years.

### 3.4 Seventh Edition: ioctl and sgtty (1979)

The **Seventh Edition** (January 1979) replaced `stty` and `gtty` with the
general **`ioctl(fd, request, arg)`** system call, keeping the old calls as
library wrappers. Its `tty(4)` page [3] defines the classic interface:

- `struct sgttyb` with `sg_ispeed`, `sg_ospeed`, `sg_erase`, `sg_kill`,
  `sg_flags`, read and written with **`TIOCGETP`** and **`TIOCSETP`**;
- `struct tchars` with the interrupt, quit, start, stop, EOF and break
  characters, through **`TIOCGETC`** and **`TIOCSETC`**;
- the **`CBREAK`** mode, half-way between cooked and raw;
- **`TIOCEXCL`** for exclusive use, **`TIOCHPCL`** to hang up on last
  close, **`TIOCFLUSH`** to flush queues.

Programs written for V7 and early BSD include `<sgtty.h>`. This interface
is now called **sgtty**. FreeBSD, NetBSD and Linux kept compatibility
versions for a long time.

V7 defaulted to `#` and `@` still, but on video terminals users set
`stty erase ^H kill ^U` in their `.profile`. The interrupt character was
DEL (0x7F) on Research Unix. The `^C` default came from DEC operating
systems through Berkeley, and is the POSIX default today.

### 3.5 Later Research editions: STREAMS, layers and the Blit

After V7, Research Unix moved to the VAX. **Dennis Ritchie**'s
**STREAMS** (in the Eighth Edition, 1985†) was a new design for character
I/O. A stream is a full-duplex pipeline of *modules* between a driver and
the process, each with a read queue and a write queue. The tty line
discipline became a module that could be pushed onto any stream, including
a network connection. That made remote login and ptys natural. AT&T
brought a version of it into System V Release 3 (1986) (5.2).

Bell Labs also built the **Blit** (1982, by **Rob Pike** and **Bart
Locanthi**), a bitmapped graphics terminal with overlapping windows driven
over a serial line. With the AT&T 5620 (DMD) that followed it, it ran
**layers**, which multiplexed several virtual terminals over one line. To
support this, AT&T added a window-size ioctl, **`JWINSIZE`**, about 1984
[6]. The windowing experiments led to Plan 9's `8½` and `rio`
(15.6).


# Part 4. Berkeley Unix (1977–1994)

### 4.1 Berkeley, ex and vi

The **Computer Systems Research Group** and the computer science
department of the **University of California, Berkeley** got Unix V6 in
1974. A graduate student, **Bill Joy**, together with **Chuck Haley**,
started extending the line editor `ed` into `em` and then **`ex`**. The
first **Berkeley Software Distribution (1BSD)** of March 1978 shipped `ex`
1.1 [19]. In it is a file called **`ttycap`**, the first form of the
terminal database idea [19].

Joy wrote the visual mode of `ex`, **`vi`**, on a **Lear Siegler ADM-3A**
terminal (8.3). The ADM-3A had no separate arrow keys. Its `H`, `J`, `K`
and `L` keys carried arrows, and the `~` key said HOME. That is the origin
of vi's movement keys and of `~` for the home directory [17].

To run vi on every terminal in the department, Joy separated the
terminal-specific codes from the program. The **2BSD** release (May 1979)
had the **`termcap`** database and the **`termlib`** library with
`tgetent`, `tgetstr`, `tgoto` and `tputs` [19]. Its manual page calls
termcap "a data base describing terminals, used, e.g., by vi(UCB) and
ex(UCB)" [19]. Wikipedia gives 1978 for termcap. The ncurses history
quoted on TUHS says ttycap came first and termcap/termlib in 2BSD in 1979
[19]. Part 11 describes the format.

### 4.2 Job control

The idea of stopping a job, putting it in the background and bringing it
back is credited to **Jim Kulp** at the **International Institute for
Applied Systems Analysis (IIASA)** in **Laxenburg, Austria**, in the late
1970s [4]. According to Chet Ramey on the TUHS list, Kulp wrote the kernel
signal work and the C-shell changes on 3BSD, perhaps with a student, Eric
Cooper, doing `fg` and `bg`, and sent them to Berkeley. Bill Joy
integrated them into **4.1BSD** (1981) [4]. Chris Torek remembers Kulp's
name and IIASA in several source files [4]. Sources differ on how much was
Joy's own design and on the exact dates.

Job control needed:

- the signals **`SIGTSTP`** (stop from the keyboard, `^Z`), **`SIGSTOP`**
  (stop that cannot be caught), **`SIGCONT`**, **`SIGTTIN`**, **`SIGTTOU`**
  and **`SIGCHLD`**;
- **process groups** and a per-terminal *foreground process group*, with
  ioctls `TIOCSPGRP` and `TIOCGPGRP`;
- shell support: `jobs`, `fg`, `bg`, `%1`, `kill %2`. The first shell with
  it was **Bill Joy's C shell (csh)**. The Korn shell, bash and every
  later shell copied the design.

POSIX.1 (1988) adopted job control, adding **sessions** and `setsid()`
(5.3). System V had no job control until SVR4. Before that AT&T offered
**`shl`** (shell layers), which multiplexed several shells on one terminal
through a special "layers" pseudo-device†.

### 4.3 The "new" tty line discipline

Berkeley kept the V7 driver as the "old" discipline (`OTTYDISC`) and
added a **new line discipline** (`NTTYDISC`), chosen with
`ioctl(TIOCSETD)`. The C shell turned it on. It added:

- **`struct ltchars`** (local special characters): `^Z` suspend, `^Y`
  delayed suspend, `^R` reprint the line, `^O` flush output, `^W` word
  erase, `^V` literal next. These come from DEC's TOPS-20 and TENEX†;
- **`TIOCLGET`/`TIOCLSET`**, a word of *local mode* flags such as
  `LCRTBS` (erase by backspace-space-backspace on a CRT), `LCRTERA`,
  `LCRTKIL`, `LPRTERA` (print erased text between `\` and `/` on hard copy),
  `LCTLECH` (echo control characters as `^X`), `LTOSTOP`, `LPENDIN`;
- echo of erased characters suited to video screens.

Most of these flags survive in termios under new names: `ECHOE`, `ECHOK`,
`ECHOPRT`, `ECHOCTL`, `ECHOKE`, `TOSTOP`, `PENDIN`. Linux and the BSDs
keep `^R`, `^W`, `^V` and `^O` as `VREPRINT`, `VWERASE`, `VLNEXT` and
`VDISCARD`.

### 4.4 Pseudo-terminals in 4.2BSD

Berkeley's networking work for DARPA brought TCP/IP, sockets and the remote
login programs `rlogin`, `rsh` and `telnet`. A remote login server needs to
give the remote user's shell a terminal, so **4.2BSD** (August 1983) has
**pseudo-terminals** [5]. Tom Lyon has suggested that 4.1cBSD must already
have had them for `rlogin` and `telnet` [5].

The BSD ptys were **static pairs** of device nodes created ahead of time
with `MAKEDEV` [5]:

- masters `/dev/ptyp0` … `/dev/ptypf`, `/dev/ptyq0` …;
- slaves `/dev/ttyp0` … `/dev/ttypf`, `/dev/ttyq0` ….

A program looked for a free master by trying to open each in turn. Then it
had to change the slave's owner and mode, which needed root, and anyone
who had the slave open already could spy. These are the flaws that the
SVR4 / Unix98 design removed (5.4). BSD's later library helpers
**`openpty()`**, **`forkpty()`** and **`login_tty()`** hide the search.
Linux has them in `libutil`, now merged into glibc.

The pty master has a *packet mode* (`TIOCPKT`): each read starts with a
status byte that says whether the slave flushed its queues or turned flow
control on or off. `rlogind` used it to forward `^S`/`^Q` and flushes to
the client. There is also a *remote mode* (`TIOCREMOTE`) that bypasses
input editing.

### 4.5 Window size and SIGWINCH

When terminals became windows, their size could change.

- **Sun Microsystems** came first: SunOS before 3.2 had **`TIOCGSIZE`**
  and `TIOCSSIZE` with `struct ttysize`, "a Sun invention which antedated
  4.3BSD", according to Guy Harris [6].
- Berkeley "did their usual reengineering act on it", in Doug Gwyn's words
  [6], producing **`TIOCGWINSZ`**, **`TIOCSWINSZ`** and **`struct
  winsize`** (`ws_row`, `ws_col`, `ws_xpixel`, `ws_ypixel`), plus the signal
  **`SIGWINCH`**. A 1985 Usenet post describes them in 4.3BSD [6]. Gwyn
  writes that the name first appeared in an intermediate 4.2BSD release
  [6]. **4.3BSD** shipped in June 1986†.
- AT&T's `JWINSIZE` for layers (about 1984) could not originally be set
  from user mode [6].

The kernel only *stores* the size. Something must set it: the terminal
emulator calls `TIOCSWINSZ` on the pty master when its window is resized.
The kernel then sends `SIGWINCH` to the foreground process group, and the
program calls `TIOCGWINSZ` and redraws. Over a serial line nothing tells
the kernel the size, so `resize(1)` (from xterm) asks the terminal with
escape sequences and then sets it. `ssh` forwards window changes as a
"window-change" channel request.

POSIX did not standardise the window size for 36 years. It finally did in
**POSIX.1-2024 (Issue 8)**, with **`tcgetwinsize()`** and
**`tcsetwinsize()`** [21]. NetBSD added them in version 8.0, and FreeBSD
and glibc followed [21].

### 4.6 4.4BSD and termios

**4.3BSD-Reno** (1990) and **4.4BSD** (1993) replaced the sgtty driver
with a POSIX **termios** driver, keeping the old ioctls as a compatibility
layer. In 4.4BSD-Lite, termios is the native interface. FreeBSD, NetBSD,
OpenBSD, DragonFly BSD and macOS (through Darwin's XNU kernel) all descend
from it. macOS's pty implementation and its `/dev/ttys000` names come from
this branch. FreeBSD rewrote its tty layer in 2008 (**MPSAFE TTY**, by Ed
Schouten)† and added Unix98-style `/dev/pts/N` names.

# Part 5. System III, System V and POSIX (1981–2024)

### 5.1 termio (System III, 1981)

AT&T's commercial line went its own way. **UNIX System III** (1981)†
introduced **`struct termio`** and the ioctls **`TCGETA`**, **`TCSETA`**,
**`TCSETAW`** (wait for output to drain) and **`TCSETAF`** (wait and flush
input) [31]. The structure split the flags into four words that termios
still uses:

- **`c_iflag`**, input: `BRKINT`, `IGNPAR`, `ISTRIP`, `INLCR`, `IGNCR`,
  `ICRNL`, `IUCLC`, `IXON`, `IXANY`, `IXOFF`;
- **`c_oflag`**, output: `OPOST`, `OLCUC`, `ONLCR`, `OCRNL`, `ONOCR`,
  `ONLRET`, `OFILL`, the delay masks;
- **`c_cflag`**, control, that is the hardware: speed (`CBAUD`), `CSIZE`,
  `CSTOPB`, `CREAD`, `PARENB`, `PARODD`, `HUPCL`, `CLOCAL`;
- **`c_lflag`**, local, that is the line discipline: `ISIG`, `ICANON`,
  `XCASE`, `ECHO`, `ECHOE`, `ECHOK`, `ECHONL`, `NOFLSH`;

and a small array `c_cc[]` of control characters with **`VMIN`** and
**`VTIME`** sharing slots with `VEOF` and `VEOL`. Linux's `termio(7)` page
calls termio "the old System V terminal driver interface" [31].

### 5.2 STREAMS ttys in System V

AT&T brought Ritchie's streams (3.5) into **System V Release 3** (1986)
as **STREAMS**, and in **System V Release 4** (SVR4, 1988–89†) built the
terminal subsystem from STREAMS modules:

- **`ldterm`**: the line discipline (canonical processing, echo);
- **`ttcompat`**: emulation of the V7 and BSD ioctls;
- **`ptem`**: pseudo-terminal emulation, keeping a pty's `termios` and
  window size;
- **`pckt`**: packet mode for the master.

Solaris and illumos still work this way. A program that opens a slave pty
on Solaris must `ioctl(fd, I_PUSH, "ptem")` and then `"ldterm"`, unless the
system's `autopush` does it.

### 5.3 POSIX termios (1988)

The IEEE **POSIX.1** standard (IEEE Std 1003.1-1988, which became ISO/IEC
9945-1:1990) had to choose between sgtty and termio. It chose the System V
layout with changes, and renamed it **termios** [31]. The Linux man page
explains the reason for the new functions: `ioctl` was not standardised,
and its variable argument cannot be type-checked [31]. So POSIX defined
functions:

- **`tcgetattr(fd, &t)`** and **`tcsetattr(fd, when, &t)`**, where `when`
  is `TCSANOW`, `TCSADRAIN` or `TCSAFLUSH`;
- **`cfgetispeed`**, **`cfsetispeed`**, **`cfgetospeed`**,
  **`cfsetospeed`**: speeds as opaque values, not bit fields;
- **`tcdrain`** (wait until output is sent), **`tcflush`** (discard
  queues), **`tcflow`** (suspend or restart), **`tcsendbreak`**;
- **`tcgetpgrp`** and **`tcsetpgrp`** for job control, and
  **`tcgetsid`** (added later);
- `isatty`, `ttyname`, `ctermid`.

POSIX also added **`IEXTEN`** to switch the non-POSIX extras (`^V`, `^W`,
`^R`, `^O`) on and off. It kept the delay masks and dropped the case
mapping. Most of the rest of this document's API discussion uses the POSIX
names.

### 5.4 Unix98 pseudo-terminals

SVR4 replaced the search for a free static pty with a **clone device**,
**`/dev/ptmx`**. Each `open("/dev/ptmx")` creates a fresh master and a
matching slave. Then:

- **`grantpt(fd)`** sets the slave's owner and permissions (originally by
  running a set-uid helper, `pt_chown`);
- **`unlockpt(fd)`** allows the slave to be opened;
- **`ptsname(fd)`** returns its name, such as `/dev/pts/7`.

The **Single UNIX Specification version 2** (1997, called "Unix98")
standardised these, and later **`posix_openpt()`**. That is why Linux
calls them "Unix98 ptys".

### 5.5 What POSIX never covered

For decades POSIX left out the window size (finally added in 2024, 4.5),
the pty open helpers `openpty` and `forkpty`, any notion of *terminal
types* and escape sequences, and line disciplines other than the default.
The X/Open Curses standard covers the screen library (12.4). Everything
about escape sequences lives in ECMA-48, DEC manuals and xterm's
documentation (part 9).

# Part 6. Linux (1991 to now)

### 6.1 Linux began as a terminal emulator

In 1991 **Linus Torvalds**, a student at the **University of Helsinki**,
had a new 386 PC and used it to dial into the university's computers. In
his own account in *Just for Fun* (2001), he needed a terminal emulator
and decided to write one that ran on the bare machine, to learn the 386
[27]. His first experiment was two tasks switching between each other,
one printing `AAAA` and the other `BBBB`; he called it "a completely
useless exercise from any practical standpoint" [27]. The two tasks became
a keyboard reader and a modem writer: a terminal emulator. He then added
a disk driver and a file system so that he could download files, and the
terminal emulator grew into a kernel. He announced it on **comp.os.minix**
in **August 1991** [27].

### 6.2 The Linux virtual console

Linux's console is a terminal emulator inside the kernel
(`drivers/tty/vt/`). It provides **virtual consoles** `/dev/tty1` to
`/dev/tty63`, switched with Alt+F1…F12 or `chvt`. `/dev/tty0` means the
current one and `/dev/console` is where kernel messages go.

Its escape sequences are documented in **`console_codes(4)`** [38]. It
claims to be a **VT102** with ECMA-48 colour, plus Linux private sequences
such as `CSI [ 1 ; n ]` (set underline colour), `ESC ] P nrrggbb` (set
palette entry n) and `ESC ] R` (reset palette). Its `TERM` value is
`linux`.

Its fonts come from the VGA hardware or, with a framebuffer, from a
software font in **PSF** format (13.5). The keyboard is mapped by a kernel
keymap that `loadkeys` loads. It handles UTF-8 but only with a font of 256
or 512 glyphs at a time.

In the 2020s the kernel console's role has shrunk. **`CONFIG_VT`** can be
turned off. Some distributions replace it with user-space consoles such
as **kmscon**†, and Linux 6.x added a DRM panic screen. But on many
machines it is still where you end up when the graphical session fails.

### 6.3 The tty layer inside the kernel

The Linux tty layer lives in `drivers/tty/`. Its main objects are:

- **`tty_driver`**: one per kind of device (serial 8250, USB serial, pty,
  vt). It declares a name like `ttyS` and a range of minor numbers.
- **`tty_struct`**: one per open terminal. It holds the termios, the
  window size, the session and foreground process group, and pointers to
  the driver and the discipline.
- **`tty_port`**: state that lives as long as the hardware, not just an
  open file: carrier, the open count, the flip buffer.
- **`tty_buffer`** and the **flip buffer**: the driver, often in an
  interrupt, writes received bytes here. A work item then "flips" them to
  the line discipline (`flush_to_ldisc`). The name goes back to the
  classic two-buffer design: the driver fills one buffer while the
  discipline reads the other, then they swap.
- **`tty_ldisc_ops`**: the line discipline's operations. `n_tty.c` is
  the default.

**`n_tty`** keeps a 4096-byte circular **read buffer**. In canonical mode
a line can therefore be at most 4095 bytes plus the newline. Paste a longer
line into `cat` and the rest is dropped or beeps. This is a frequent
surprise.

Notable later changes: the **big kernel lock** came out of the tty layer in
2010–2011†; the `N_TTY` read path was made lockless in 2013 (Peter
Hurley)†; `TIOCSTI`, which lets a process push characters into a
terminal's input queue, was a long-standing security hole (a program run
inside a shell could type commands into it) and can be disabled since Linux
6.2 (2023) with `CONFIG_LEGACY_TIOCSTI=n`†.

### 6.4 devpts

Linux started with BSD-style static ptys (`/dev/ptyp0` and `/dev/ttyp0`).
In early 1998 **C. Scott Ananian** posted a patch that added a Unix98
`/dev/ptmx` to the 2.1.78–2.1.80 kernels [32]. **Linux 2.1.87** (February
1998) brought `/dev/ptmx` [32]. **Linux 2.1.93** (April 1998) added
**devpts**, a virtual file system, normally mounted on **`/dev/pts`**,
where each slave appears as `/dev/pts/N` with the right owner [32]. Device
5,2 was allocated to `/dev/ptmx` [32]. The `pty(7)` page states that since
Linux 2.6.4 the BSD-style ptys are deprecated [32]. Since Linux 2.6.29
devpts can be mounted several times with separate instances (`newinstance`)
for containers†.

The modern ways to get a pty on Linux are `posix_openpt` (or opening
`/dev/ptmx`) followed by `grantpt`, `unlockpt` and `ptsname`, or
`openpty`/`forkpty`. Since Linux 4.13 there is also `ioctl(TIOCGPTPEER)`,
which opens the slave from the master's file descriptor without going
through a path name†. That closes a race in which a container could swap
the path.

### 6.5 Serial lines and getty

Real serial ports are still ttys: `/dev/ttyS*` for 8250/16550 UARTs,
`/dev/ttyUSB*` for USB adapters, `/dev/ttyACM*` for USB modems and
microcontroller boards, `/dev/ttyAMA*` on the Raspberry Pi. On servers,
embedded boards and virtual machines (`console=ttyS0,115200`) the serial
console is how people get in when nothing else works.

A **getty** program opens a line, sets its speed and modes, prints a login
prompt, reads a user name and runs `login`. The name is "get tty"†. The
Linux versions are `agetty` (util-linux), `mingetty` (virtual consoles
only) and `mgetty` (for modems, with fax support). systemd starts one per
virtual console on demand (`getty@tty2.service`) and one per serial
console (`serial-getty@ttyS0.service`).

# Part 7. Programming the tty

This part shows the interface as a programmer uses it today. The examples
are C and POSIX unless stated.

### 7.1 Is this a terminal?

```c
#include <unistd.h>
if (isatty(STDOUT_FILENO))
    use_colour = 1;
```

Programs behave differently on a terminal: `ls` prints columns, `grep`
colours matches, stdio line-buffers instead of block-buffering. The check
is `isatty()`, which on Linux tries `ioctl(TCGETS)`.

### 7.2 Raw mode

Editors and shells turn off canonical mode and echo, then restore the
settings on exit. This is the core of every "enter raw mode" function:

```c
#include <termios.h>
#include <unistd.h>

static struct termios saved;

void raw_on(int fd) {
    struct termios t;
    tcgetattr(fd, &saved);
    t = saved;
    t.c_iflag &= ~(IGNBRK | BRKINT | PARMRK | ISTRIP
                   | INLCR | IGNCR | ICRNL | IXON);
    t.c_oflag &= ~OPOST;
    t.c_lflag &= ~(ECHO | ECHONL | ICANON | ISIG | IEXTEN);
    t.c_cflag &= ~(CSIZE | PARENB);
    t.c_cflag |= CS8;
    t.c_cc[VMIN]  = 1;   /* return after one byte */
    t.c_cc[VTIME] = 0;   /* no timeout            */
    tcsetattr(fd, TCSAFLUSH, &t);
}

void raw_off(int fd) {
    tcsetattr(fd, TCSAFLUSH, &saved);
}
```

This is exactly what `cfmakeraw()` does. Many programs keep `ISIG` on so
that `^C` still works, and keep `OPOST` on so that `\n` still becomes
CR LF. If a program crashes in raw mode, the terminal is left without echo:
type `reset` or `stty sane` blind, then Enter (which is `^J` if `ICRNL` is
off).

### 7.3 Reading keys and the ESC problem

In raw mode, an arrow key arrives as several bytes: Up is `ESC [ A` (or
`ESC O A` in *application cursor* mode). A plain Escape key press is the
single byte ESC. A program that reads ESC cannot know at once whether more
is coming. It waits a little. That wait is vim's `ttimeoutlen`, Emacs's
and tmux's `escape-time` (500 ms by default in tmux, which annoys vim
users). Over a slow network the bytes of one sequence can arrive apart
and be misread. The kitty keyboard protocol (10.8) solves this by encoding
Escape itself unambiguously.

Alt (Meta) has the same problem. Most terminals send Alt-x as `ESC x`,
which looks exactly like Escape followed quickly by x. Old xterm could
instead set the eighth bit (`metaSendsEscape` false, `eightBitInput`
true). That breaks UTF-8, so it is no longer used.

### 7.4 Opening a pseudo-terminal

```c
#define _XOPEN_SOURCE 600
#include <fcntl.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/ioctl.h>

int spawn_in_pty(char *const argv[], int rows, int cols) {
    int m = posix_openpt(O_RDWR | O_NOCTTY);
    grantpt(m);
    unlockpt(m);
    struct winsize ws = { .ws_row = rows, .ws_col = cols };
    ioctl(m, TIOCSWINSZ, &ws);
    if (fork() == 0) {
        setsid();                         /* new session        */
        int s = open(ptsname(m), O_RDWR); /* becomes ctty       */
        dup2(s, 0); dup2(s, 1); dup2(s, 2);
        close(m); if (s > 2) close(s);
        execvp(argv[0], argv);
        _exit(127);
    }
    return m;   /* read output from m, write input to m */
}
```

The child calls `setsid()` so that it leads a new session with no
controlling terminal. The first tty it then opens becomes its controlling
terminal. With BSD's `forkpty()` all of this is one call.

### 7.5 Window size and resizing

```c
#include <signal.h>
#include <sys/ioctl.h>

static volatile sig_atomic_t resized;
static void on_winch(int sig) { (void)sig; resized = 1; }

/* at start-up */
signal(SIGWINCH, on_winch);

/* in the main loop */
if (resized) {
    struct winsize ws;
    ioctl(STDOUT_FILENO, TIOCGWINSZ, &ws);   /* or tcgetwinsize() */
    resized = 0;
    redraw(ws.ws_row, ws.ws_col);
}
```

Shell scripts get the same numbers from `stty size`, `tput lines` and
`tput cols`, or from bash's `LINES` and `COLUMNS` when `checkwinsize` is
set.

### 7.6 The main termios flags

The flags below are the ones worth knowing. The complete list is in
`termios(3)`.

| Flag | Field | Effect |
|------|-------|--------|
| ICRNL | iflag | CR in, NL out |
| IXON | iflag | ^S/^Q stop |
| IUTF8 | iflag | UTF-8 erase |
| OPOST | oflag | output rules |
| ONLCR | oflag | NL to CR NL |
| CS8 | cflag | 8 data bits |
| CLOCAL | cflag | no modem |
| HUPCL | cflag | hang up |
| ICANON | lflag | line editing |
| ECHO | lflag | echo input |
| ISIG | lflag | ^C, ^\, ^Z |
| IEXTEN | lflag | ^V, ^W, ^O |
| TOSTOP | lflag | SIGTTOU |

Notes:

- **`IUTF8`** (Linux 2.6.4 and later†) makes the erase character delete a
  whole UTF-8 character instead of one byte.
- **`CLOCAL`** tells the driver to ignore modem status lines, so `open()`
  does not wait for carrier.
- **`HUPCL`** drops DTR, hanging up the modem, on last close.

The control characters (`c_cc[]`) and their usual values are `VINTR`
`^C`, `VQUIT` `^\`, `VERASE` `^?`, `VKILL` `^U`, `VEOF` `^D`, `VSTART`
`^Q`, `VSTOP` `^S`, `VSUSP` `^Z`, `VWERASE` `^W`, `VLNEXT` `^V`,
`VREPRINT` `^R`, `VDISCARD` `^O`. The BSDs and macOS also have `VSTATUS`
`^T`, which prints the load average and the state of the foreground
process (from TENEX†). Linux does not.

### 7.7 Speeds above the old limits

The old `CBAUD` bit field allowed only fixed speeds. Linux added
**`BOTHER`** and the `termios2` structure with the `TCGETS2` and `TCSETS2`
ioctls to set any number as the speed†. glibc 2.42 (2025) finally exposed
arbitrary speeds through `cfsetspeed`†. macOS uses `IOSSIOSPEED`. On a pty
the speed means nothing, but programs such as old `vi` read it and draw
less on "slow" lines, so emulators report 38400.


# Part 8. Video terminals (1967–1995)

### 8.1 The first glass teletypes

A video terminal replaced paper with a cathode-ray tube. The first ones
just copied the teleprinter: text came in at the bottom, scrolled up, and
could not be changed. They were called **glass teletypes** or *glass
ttys*.

The **Datapoint 3300** of **Computer Terminal Corporation** (San Antonio,
Texas; later renamed **Datapoint**) was announced in 1967 and shipped in
1969 [18]. It was designed as a drop-in replacement for the Teletype and
advertised as "completely interchangeable" with it [18]. It was also sold
as the **DEC VT06** and the **HP 2600A** [18]. Its successor project, the
Datapoint 2200, led to the Intel 8008 and so, indirectly, to the x86†.

### 8.2 DEC's VT05, VT50 and VT52

**Digital Equipment Corporation** (Maynard, Massachusetts) made the
minicomputers Unix ran on, and its terminals became the model for all
later ones.

- **VT05** (1970) [10]: DEC's first video terminal: 20 lines of 72
  upper-case characters. Its cursor control used single control
  characters, with direct addressing by a code followed by row and column
  bytes†.
- **VT50** (July 1974) [10]: 12 lines of 80 columns.
- **VT52** (1975) [10]: 24 lines of 80 columns, upper and lower case. Its
  sequences are short, private escapes: `ESC A` up, `ESC B` down, `ESC C`
  right, `ESC D` left, `ESC H` home, `ESC J` erase to end of screen, `ESC K`
  erase to end of line, `ESC Y r c` direct cursor address (row and column
  as bytes plus 32), `ESC Z` identify, `ESC F` and `ESC G` graphics on and
  off. The VT100 kept a VT52 mode (`ESC [ ? 2 l` enters it, `ESC <` leaves
  it), and xterm still emulates it.

### 8.3 Dumb terminals: ADM-3A and friends

The late 1970s brought cheap terminals from many makers. They had cursor
addressing but few other features, and were called **dumb terminals**, a
name that, according to Wikipedia, came from Lear Siegler's own trade
advertisements [17].

- **Lear Siegler ADM-3A** (1976), Anaheim, California: about **$995**
  assembled (sources give $955 to $1,045), and sold also as a kit [17].
  24 × 80, upper and lower case. Cursor addressing was `ESC = r c`, row
  and column plus 32 [19], and `^H ^J ^K ^L` moved the cursor left, down,
  up and right. Hence vi's keys (4.1). The ADM-3A's termcap entry is the
  example of cursor addressing in the 2BSD termcap manual (`cm=\E=%+
  %+ `) [19].
- **Hazeltine 1500** (1977†): its lead-in was `~` instead of ESC, so a
  tilde could not be printed. termcap has a capability for this, `hz`.
- **Televideo 912/920/950** (1979–80†), **Soroc IQ 120**, **Beehive**,
  **ADDS Regent and Viewpoint**, **Heathkit H19** (which used VT52
  sequences), **Zenith Z-19**.
- **Wyse 50** (1983†) and **Wyse 60** were the best sellers of the 1980s
  in the commercial (non-DEC) market, with their own sequences and later
  with emulation of the others.

Each one had different codes. That mess made termcap necessary (11.1).

### 8.4 Smart and block-mode terminals

Mainframes went another way. The **IBM 3270** family (1971†) is a
**block-mode** terminal. The host sends a whole screen as a form with
protected and unprotected fields. The user fills in fields locally, then
presses Enter or a PF key, and only then is anything sent. The
communication is in EBCDIC over coax and SNA, not ASCII on a serial line.
IBM's midrange systems used the similar **5250**. These terminals did not
use the Unix tty model. Unix reaches them through emulators such as
`x3270` and `tn5250`. HP terminals (**HP 2640**, 1974†; **HP 2621**) had
both character and block modes, with their own `ESC &` sequences.

### 8.5 The VT100 (1978)

DEC introduced the **VT100** in **August 1978** [11]. It was DEC's first
terminal to follow **ANSI X3.64** (part 9) and the first DEC terminal
built around a microprocessor, an **Intel 8080** [11] (one Columbia source
says 8085 [11]). It sold in the millions†, was copied by every other maker,
and its control sequences are the lingua franca of terminals today.
Features it brought or made common:

- **ANSI cursor control**: `CSI n A/B/C/D`, `CSI r ; c H`;
- **scrolling regions** (`DECSTBM`, `CSI t ; b r`) and smooth scrolling;
- **80 or 132 columns** (`DECCOLM`, `CSI ? 3 h`);
- **double-width and double-height lines** (`ESC # 3`, `ESC # 4`,
  `ESC # 6`);
- **character attributes** through SGR: bold, underline, blink, reverse;
- **DEC Special Graphics**, a line-drawing set chosen with `ESC ( 0` and
  left with `ESC ( B` (13.2);
- **application keypad** and **application cursor keys** modes
  (`DECKPAM`, `DECCKM`), so keys send different codes to full-screen
  programs;
- **device attributes** (`CSI c`), which answers with what the terminal
  is. Programs still send this query, and modern emulators still answer
  like a VT100 descendant;
- **set-up mode**, stored in non-volatile memory;
- **the Advanced Video Option** for 132 columns with attributes;
- a 7-bit and an 8-bit mode.

The **VT102** (1981†) put the advanced video option and a printer port in
the base model and added insert and delete character. It is what the Linux
console and many emulators claim to be.

The **VT125** (July 1981) added **ReGIS** vector graphics [30]. The
**VK100 "GIGI"** combined the VT125's graphics with a BASIC interpreter and
composite video output [30].

### 8.6 The VT200, VT300, VT400 and VT500 series

- **VT200 series** (1983) [10]: the **VT220** and the graphics models
  **VT240** and **VT241**. The VT220 brought **8-bit controls** (C1 bytes
  such as 0x9B for CSI), the **DEC Multinational Character Set** (the
  ancestor of ISO 8859-1), **downloadable soft fonts** (DRCS, 13.3),
  **user-defined keys** (`DECUDK`), and the LK201 keyboard with the
  `F6`–`F20`, `Find`, `Insert Here`, `Remove`, `Select`, `Prev Screen` and
  `Next Screen` keys. That keyboard is where the sequences `CSI 2 ~`
  (Insert) and `CSI 5 ~` (Page Up) come from. The VT240 displayed ReGIS
  and **Sixel** images and Tektronix vector graphics [10][30].
- **VT300 series** (VT320, VT330, VT340; 1987†): the **VT340** had
  colour Sixel and ReGIS [30]. Its programmer reference manual chapter on
  sixel graphics is still the main reference for the format [30].
  Hackerb9's `vt340test` project studies the real hardware to fix
  emulators.
- **VT400 series** (VT420, 1990†): rectangular area operations (copy,
  fill, erase a rectangle), multiple sessions on one terminal, and left
  and right margins (`DECSLRM`).
- **VT500 series**: the **VT510** (September 1993) and the **VT520 and
  VT525** (August 1994) [10]. They were DEC's last terminals. In 1995†
  DEC sold its terminal business to **Boundless Technologies**, which kept
  making VT-compatible terminals for some years.

### 8.7 Tektronix storage tubes

The **Tektronix 4010** (1972†) and the **4014** used a *storage tube*: a
line drawn on it stayed visible without refresh, until the whole screen was
erased with a flash. They were the standard graphics terminals of the
1970s. Their protocol switches between text and vector modes with
`GS` (0x1D) and draws lines with packed coordinate bytes. **xterm**
includes a complete Tektronix 4014 emulator in a separate window
(`xterm -t`). It was there from the first X versions (14.1).

### 8.8 The end of the hardware terminal

In the 1980s personal computers and workstations took over. A PC with a
modem and a terminal program (Kermit, Procomm, Telix, HyperTerminal) cost
little more than a terminal and did much more. Bitmapped workstations from
**Sun**, **Apollo**, **DEC** and others ran windows, and the terminal
became a program inside a window. By the mid-1990s hardware terminals
remained mainly in shops, warehouses, banks and airline counters. Their
protocols, especially DEC's, survived in the emulators.

# Part 9. Escape sequences: the standards

### 9.1 Code extension: ECMA-35 and ISO 2022

The first standard about escape sequences was about character sets, not
cursors. **ECMA-35** (first edition 1971†), published by the **European
Computer Manufacturers Association** in Geneva and adopted as **ISO
2022**, says how a 7-bit or 8-bit code can be extended [12]:

- It divides the code table into the **C0** controls (0x00–0x1F), the
  **G0** graphic set, the **C1** controls (0x80–0x9F in 8-bit codes, or
  `ESC` followed by 0x40–0x5F in 7-bit codes), and the G1–G3 sets.
- It defines escape sequences that *designate* a set into G0–G3. For
  example `ESC ( B` is ASCII into G0, `ESC ( 0` is DEC Special Graphics
  into G0, and `ESC - A` is the upper half of Latin-1 into G1.
- It defines *shifts*: SO (`^N`) and SI (`^O`) switch between G1 and G0,
  and the single shifts SS2 and SS3 take one character from G2 or G3.

ISO 2022 is why a binary file printed with `cat` sometimes turns the
terminal into line-drawing gibberish: a stray SO byte switched it to G1.
`reset` or `echo -e '\017'` (SI) undoes it. Japanese email uses
**ISO-2022-JP**, which switches between ASCII and JIS X 0208 with
`ESC $ B` and `ESC ( B`. UTF-8 terminals have mostly dropped the rest of
ISO 2022.

### 9.2 ECMA-48, ANSI X3.64 and ISO 6429

The standard for *control functions*, the cursor and screen commands, is
**ECMA-48**, "Control Functions for Coded Character Sets" [12]:

| Ed. | Year | Note |
|-----|------|------|
| 1st | 1976 | first |
| 2nd | 1979 | = ISO 6429 draft |
| 3rd | 1984 | |
| 4th | 1986 | = ISO 6429:1988 |
| 5th | 1991 | = ISO/IEC 6429:1992 |

Notes on the table:

- The ECMA archive gives March 1976 for the first edition; the second
  edition's text says September 1976 [12].
- The 2nd edition was accepted on 21 June 1979 and was "technically
  identical" with the ISO 6429 draft [12].
- The 4th edition was adopted through ISO's fast-track procedure as the
  second edition of ISO 6429 [12].
- The 5th edition (June 1991) became the third edition, **ISO/IEC
  6429:1992** [12]. It is the current text and is free to download from
  Ecma.

In the United States the same content was published as **ANSI X3.64-1979**,
"Additional Controls for Use with the American National Standard Code for
Information Interchange", approved on **18 July 1979** [12]. That is why
these sequences are still called **"ANSI escape codes"**. The US
government adopted it as **FIPS PUB 86** (1981†) [13]. ANSI withdrew X3.64
in 1994 in favour of ISO 6429 [12].

### 9.3 The grammar of a control sequence

ECMA-48 defines a strict syntax that a parser can follow without knowing
what each sequence means:

```
CSI  P...P  I...I  F
```

- **CSI** is `ESC [` (7-bit) or byte 0x9B (8-bit C1).
- **Parameter bytes** P, 0x30–0x3F: digits, `;` to separate parameters,
  `:` to separate sub-parameters, and `<`, `=`, `>`, `?`, which the
  standard reserves for *private* use. DEC used `?` for its modes.
- **Intermediate bytes** I, 0x20–0x2F: space, `!`, `"`, `$`, and so on.
- **Final byte** F, 0x40–0x7E. 0x70–0x7E (`p` to `~`) are for private
  use.

So `ESC [ 1 ; 31 m` is CSI, parameters "1;31", no intermediates, final
`m` (SGR). And `ESC [ ? 1049 h` is a private mode set because of the `?`.
`ESC [ 2 SP q` has an intermediate space: it is DECSCUSR, set cursor shape.

Other ECMA-48 introducers:

- **OSC** (Operating System Command): `ESC ]` or 0x9D, then a string,
  ended by **ST** (`ESC \` or 0x9C). xterm also accepts BEL as an ending,
  and most programs send BEL.
- **DCS** (Device Control String): `ESC P`, used for Sixel images, DEC
  soft fonts, `DECRQSS` (request setting) and tmux pass-through.
- **APC** (`ESC _`), **PM** (`ESC ^`) and **SOS** (`ESC X`): strings for
  application program, privacy messages, and start of string. The kitty
  graphics protocol uses APC (10.6).
- **Independent functions**: `ESC` followed by one byte 0x60–0x7E, such
  as `ESC c` (RIS, reset to initial state).
- **Other C1 controls in 7-bit form**: `ESC D` (IND, index), `ESC E`
  (NEL, next line), `ESC H` (HTS, set tab stop), `ESC M` (RI, reverse
  index).

8-bit C1 bytes clash with UTF-8, where 0x80–0x9F occur inside multi-byte
characters. That is why modern terminals parse only the 7-bit forms
in UTF-8 mode.

### 9.4 The common sequences

The sequences below are the ones that nearly every program uses. Names in
capitals are the ECMA-48 or DEC mnemonics.

**Cursor movement**

- `CSI n A`, `B`, `C`, `D`: **CUU**, **CUD**, **CUF**, **CUB** (up,
  down, forward, back n cells).
- `CSI r ; c H`: **CUP**, absolute position, counted from 1.
- `CSI n G`: **CHA**, column. `CSI n d`: **VPA**, row.
- `CSI n E`, `CSI n F`: next and previous line.
- `ESC 7` and `ESC 8`: **DECSC** and **DECRC**, save and restore cursor.
  `CSI s` and `CSI u` do the same in SCO and xterm.
- `CSI 6 n`: **DSR** (device status report), the terminal answers
  `CSI r ; c R`, the cursor position.

**Erasing and editing**

- `CSI n J`: **ED**, erase in display (0 to end, 1 to start, 2 all, 3
  scrollback in xterm).
- `CSI n K`: **EL**, erase in line.
- `CSI n @`, `CSI n P`: **ICH**, **DCH**, insert and delete characters.
- `CSI n L`, `CSI n M`: **IL**, **DL**, insert and delete lines.
- `CSI n X`: **ECH**, erase characters.
- `CSI n S`, `CSI n T`: **SU**, **SD**, scroll up and down.
- `CSI t ; b r`: **DECSTBM**, set top and bottom scrolling margins.

**Graphic rendition (SGR, `CSI … m`)**

- 0 reset, 1 bold, 2 faint, 3 italic, 4 underline, 5 blink, 7 reverse,
  8 hidden, 9 crossed-out;
- 22–29 turn those off;
- 30–37 foreground and 40–47 background in the 8 standard colours: black,
  red, green, yellow, blue, magenta, cyan, white;
- 39 and 49 default colours;
- 90–97 and 100–107 bright colours (from IBM AIX's aixterm, not ECMA-48†);
- 38 and 48 extended colours (10.1);
- 53 overline, 58 underline colour (from ITU T.416 and kitty, 10.9).

**Modes**

- `CSI n h`/`l` set and reset ECMA-48 modes, such as `4` (IRM, insert
  mode) and `20` (LNM, new-line mode).
- `CSI ? n h`/`l` set and reset DEC private modes: `?1` application
  cursor keys, `?3` 132 columns, `?5` reverse video, `?6` origin mode,
  `?7` auto-wrap, `?12` blinking cursor, `?25` show cursor, `?47`,
  `?1047` and `?1049` alternate screen (14.3), and the mouse modes
  (10.2).

**Queries and reports**

- `CSI c`: primary device attributes (DA1). A VT100 answers
  `CSI ? 1 ; 2 c`. xterm answers `CSI ? 64 ; …` for a VT420 level with
  feature codes.
- `CSI > c`: secondary DA, the terminal's firmware version. Emulators put
  their name and version here.
- `CSI > q`: **XTVERSION**, the emulator's name and version (xterm,
  2020†).
- `CSI ? n $ p`: **DECRQM**, is mode n supported and set? (used to
  detect synchronised output, 10.7).

### 9.5 Why the standards stopped helping

ECMA-48 was last revised in 1991. Since then every new feature (256
colours, mouse, bracketed paste, hyperlinks, images, keyboard
disambiguation) has been invented by a terminal emulator and copied by
others. There is no standards body. The closest things are:

- **Thomas Dickey's "XTerm Control Sequences"** (`ctlseqs`), which
  documents everything xterm supports and is the reference other
  emulators measure themselves against [37];
- **vt100.net** (Paul Flo Williams), the archive of DEC manuals [10];
- the **freedesktop.org terminal-wg** specifications repository (2018
  onwards†), where emulator authors proposed and argued about extensions;
- feature-tracking pages kept by individual projects, such as the OSC 8
  adoption list [22] and Contour's VT extensions [23].

### 9.6 Parsing: the DEC-compatible state machine

**Paul Flo Williams** published "A parser for DEC's ANSI-compatible video
terminals" on vt100.net†. It gives the state machine a VT500-series
terminal implicitly follows: states such as *ground*, *escape*,
*csi_entry*, *csi_param*, *csi_intermediate*, *csi_ignore*, *dcs_\**,
*osc_string*, and the actions *print*, *execute*, *collect*, *param*,
*esc_dispatch*, *csi_dispatch*, *hook*, *put* and *unhook*. The key
rules are that C0 controls are executed even in the middle of a sequence,
`CAN` and `SUB` abort a sequence, and malformed sequences are swallowed
safely. Many modern emulators base their parser on it: Alacritty's `vte`
crate, Windows Terminal's, Ghostty's, libvterm and others†.

### 9.7 Security of escape sequences

A terminal that obeys bytes from any source can be attacked by printing
text. Over the years:

- **Answerback and report injection**: sequences that make the terminal
  *reply* (window title report `CSI 21 t`, `DECRQSS`) could place
  attacker-chosen text in the terminal's input, where a shell would
  execute it. xterm disabled the title report by default (the
  `allowWindowOps` resource), and others followed†.
- **Font and colour queries** became harmless, but **OSC 52** clipboard
  *reading* is disabled in most emulators by default (10.4).
- **`TIOCSTI`** let a process inject input (6.3).
- **Log files and `cat`**: a log containing escapes can hide lines or
  rewrite what an administrator sees. `less -R` versus `less -r`, and
  `cat -v`, exist for this reason.


# Part 10. Extensions invented by terminal emulators

### 10.1 Colour: 8, 16, 88, 256 and 24-bit

**8 and 16 colours.** ECMA-48 gives eight colours (SGR 30–37, 40–47).
Many terminals drew "bold" in a brighter colour, which gave a de facto
16. IBM's **aixterm** added explicit bright colours with SGR 90–97 and
100–107†.

**256 colours.** In **1999** **Todd Larason** patched xterm to support
256 colours [33]. His palette is still the standard one:

- 0–15: the 16 system colours;
- 16–231: a 6 × 6 × 6 RGB cube;
- 232–255: 24 shades of grey.

The sequence is `CSI 38 ; 5 ; n m` for foreground and `48;5;n` for
background. An 88-colour variant (4 × 4 × 4 cube) existed for xterm built
with smaller tables, and rxvt-unicode used it by default. Larason's patch
used semicolons to separate the "5" and the index. ITU T.416 says colons
should be used, so the same parameters can be read as several separate
SGR attributes. Chad Austin's 2024 post calls this "a chain reaction of
ambiguity we're still dealing with today" [33]. Konsole was a late adopter:
a 2005 bug asked for 256 colours. In 2006 a Konsole maintainer, **Lars
Doelle**, answered that "256 colours are in xterm since 1999, so konsole
can almost certainly wait one week more", and Konsole's palette was only
made equal to xterm's in 2009 [33].

**24-bit "true colour".** The syntax `38:2:<colourspace>:r:g:b` comes
from **ITU-T Recommendation T.416** (also ISO/IEC 8613-6, the Open
Document Architecture, 1993). Terminals adopted it, mostly in the
semicolon form `CSI 38 ; 2 ; r ; g ; b m`. Konsole and xterm supported it
by the early 2010s. A 2014 GNOME bug says only those two did at the time
[33]. VTE (GNOME Terminal) added it about 2014†, and by the late 2010s it
was universal. xterm matches 24-bit requests to the nearest of its
palette colours unless built with direct colour. The environment variable
**`COLORTERM=truecolor`** (or `24bit`) became the informal way to say "I
support it", because terminfo had no standard capability. ncurses later
added `RGB` and the `-direct` terminal descriptions.

**Palette queries.** `OSC 4 ; n ; ? ST` asks for palette entry n;
`OSC 10 ; ? ST` and `OSC 11 ; ? ST` ask for the default foreground and
background. Programs use the answer to choose a light or dark theme.

### 10.2 The mouse

xterm introduced mouse reporting, and later variants added to it†:

- `?9` **X10 compatibility**: report button presses only.
- `?1000` **normal tracking**: presses and releases, as `CSI M Cb Cx Cy`,
  where each value is a byte plus 32. Coordinates therefore stop at 223.
- `?1001` highlight tracking (rarely implemented).
- `?1002` **button-event tracking**: also report motion while a button is
  held.
- `?1003` **any-event tracking**: report all motion.
- `?1004` **focus events**: `CSI I` and `CSI O` when the window gains or
  loses focus.
- `?1005` UTF-8 coordinates, a first attempt to pass 223. It was
  ambiguous and is avoided.
- `?1015` urxvt decimal encoding.
- `?1006` **SGR encoding**: `CSI < b ; x ; y M` (press) or `m`
  (release), in decimal, with no limit. **Hayaki Saito** posted an SGR
  1006 patch for GNU screen in **July 2012**, and VTE and Konsole added it
  the same year [29]. It is the encoding everyone uses now.
- `?1016` **SGR-pixels**: the same but in pixels (xterm 2021†).

While the mouse is reported, the terminal cannot select text itself.
Holding Shift usually bypasses the application and selects anyway.

### 10.3 Bracketed paste

Pasting text into a terminal is indistinguishable from typing it, so a
pasted line ending in a newline runs at once, and an editor's
auto-indentation mangles pasted code. **Bracketed paste mode** (`?2004`)
makes the terminal wrap pasted text in `CSI 200 ~` and `CSI 201 ~`. It was
added to xterm in **patch #167 (August 2002)** as a contribution aimed at
Emacs, and documented in **patch #203 (2005)** [29]. It became widely
used around 2013–2015, when shells and editors turned it on (bash 4.4 and
readline 7 in 2016†, zsh 5.1 in 2015†, vim 8.0†). It also protects
against "paste-jacking", where a web page hides commands in what looks
like innocent text.

### 10.4 Window titles, the clipboard and notifications

- `OSC 0 ; text ST` sets the window title and icon name, `OSC 2` only the
  title, `OSC 1` only the icon name. These come from early xterm.
- `CSI 22 ; 0 t` and `CSI 23 ; 0 t` push and pop the title on a stack.
- **`OSC 52 ; c ; base64 ST`** sets the clipboard (`c`) or primary
  selection (`p`). It works across ssh and inside tmux, which makes it the
  standard way for remote vim to copy to the local clipboard. Reading the
  clipboard with `?` is usually disabled, for security.
- `OSC 7 ; file://host/path ST` tells the terminal the current directory,
  so a new tab can open there (from Apple Terminal†).
- `OSC 9 ; text ST` (iTerm2) and `OSC 777 ; notify ; title ; body ST`
  (urxvt, then VTE) raise a desktop notification. kitty has `OSC 99`.
- `OSC 133 ; A/B/C/D ST`, from **FinalTerm** (2013†) and adopted by iTerm2,
  WezTerm, kitty, Ghostty and Windows Terminal, marks the prompt, the
  command and its output. With it a terminal can jump between prompts,
  select one command's output, or show its exit status.
- `CSI n SP q` (**DECSCUSR**) sets the cursor shape: block, underline or
  bar, blinking or steady. vim and zsh use it to show insert mode.

### 10.5 Hyperlinks (OSC 8)

**Egmont Koblinger**, a GNOME VTE developer, wrote the specification for
**hyperlinks in terminal emulators** as a public gist [22]. A link opens
with `OSC 8 ; params ; URI ST`, then comes the visible text, then
`OSC 8 ; ; ST` closes it [22]. Koblinger's commit to VTE is dated **25
April 2017** [22], and the KDE request he filed the same month says VTE and
iTerm2 had just shipped it [22]. Many emulators, tools (ls, gcc, systemd,
`groff` since 2021) and libraries now use it [22]. **Alhadis's
OSC8-Adoption** repository tracks support [22]. There were security
objections (the visible text can lie about the target), which the spec
answers by comparison with HTML links [22]. PuTTY declines to implement
it [22].

### 10.6 Images in the terminal

- **Sixel** (DEC, 1980s): a bitmap format in which each character encodes
  a column six pixels high, so 64 patterns map to the characters `?` to
  `~` [30]. It was a printer format first (DEC's LA-series printers) and
  then the VT240 and VT340 displayed it [30]. xterm supports it when built
  with sixel support (`-ti vt340`). **libsixel** (Hayaki Saito, 2014†)
  revived it, and mlterm, mintty, WezTerm, foot, Windows Terminal (2024†)
  and others adopted it.
- **ReGIS** (DEC, July 1981 on the VT125) [30]: vector graphics commands
  such as `P[100,100] V[200,200]`. Rare today, but xterm has partial
  support.
- **iTerm2 inline images**: `OSC 1337 ; File = … : base64 BEL` [34],
  with the `imgcat` script. WezTerm, mintty and others accept it.
- **kitty graphics protocol** (Kovid Goyal†, 2017†): APC sequences
  `ESC _ G keys ; payload ESC \` [34]. Images can be sent in pieces,
  through shared memory or as file paths, placed in cells, layered under
  or over text, and deleted by id [34]. Neovim plugins, `ranger` and
  others use it [34]. Ghostty, WezTerm and Konsole implement it in part or
  whole†.
- **Unicode placeholders**: a later kitty addition lets an image follow
  special characters in the grid, so it works through tmux†.

### 10.7 Synchronized output (mode 2026)

When a program redraws a big screen, the terminal may display a half-drawn
frame, which shows as tearing or flicker. **Christian Parpart**, the
author of the **Contour** terminal, wrote the specification for
**synchronized output** [23]. The program sends `CSI ? 2026 h` before the
update and `CSI ? 2026 l` after it. Meanwhile the terminal keeps the last
complete frame on screen [23]. Programs detect support with **DECRQM**
(`CSI ? 2026 $ p`) [23]. The spec lists other names for the same idea,
such as "batched rendering" and "synchronized updates" [23]. An older,
competing proposal used DCS sequences (`DCS = 1 s ST`), from iTerm2†.

### 10.8 The keyboard

The legacy encoding cannot tell Tab from `^I`, Enter from `^M`, Escape
from the start of a sequence, or `^I` from `Ctrl+Shift+I`. It never sends
key-release events.

- **xterm's modifyOtherKeys** (2006†) sends `CSI 27 ; mod ; code ~` for
  keys with modifiers.
- **"fixterms"**, a 2009† proposal by **Paul "LeoNerd" Evans** (author of
  libvterm and libtermkey), defined the `CSI code ; mod u` encoding,
  known as **CSI u** [26].
- The **kitty keyboard protocol** (Kovid Goyal) builds on fixterms and
  "corrects various issues in that proposal" [26]. It is **progressive**:
  a program asks for the level it wants with `CSI > flags u` and restores
  the previous state with `CSI < u` [26]. The flags cover disambiguating
  escape codes, reporting event types (press, repeat, release), alternate
  keys, all keys as escape codes, and associated text [26]. A 2026 blog
  post dates it to 2021, but no official date was found [26]. It is
  implemented in kitty, foot, WezTerm, Ghostty, Alacritty and others, and
  used by Neovim, Helix, fish and others [26].

### 10.9 Other modern extensions

- **Styled and coloured underlines**: `CSI 4 : 3 m` for curly underline
  (from kitty and VTE†), `CSI 58 ; 2 ; r ; g ; b m` for underline colour.
  Editors use them for spelling and diagnostic marks.
- **Text sizing protocol** (kitty, 2025†): text in several sizes in one
  grid.
- **Grapheme clustering mode** (`?2027`, from Contour†): the program and
  terminal agree to treat a grapheme cluster, not a code point, as the
  unit of width (13.8).
- **Shell integration** for current directory, prompt marks (10.4), and
  command exit status.
- **Desktop notifications** and **progress bars** (`OSC 9 ; 4`, from
  ConEmu and Windows Terminal†).

# Part 11. Terminal databases: termcap and terminfo

### 11.1 termcap (Berkeley, 1978–79)

**termcap** is a single text file, `/etc/termcap`, written by **Bill Joy**
at **UC Berkeley** for `ex` and `vi` (4.1) [19]. Each entry begins with
the terminal's names separated by `|`, followed by **capabilities**
separated by `:`. Capability names are two letters. There are three
kinds:

- **boolean**, present or absent: `am` (automatic margins), `bs` (can
  backspace), `xn` (newline glitch);
- **numeric**, with `#`: `co#80` (columns), `li#24` (lines);
- **string**, with `=`: `cl=^Z` (clear screen), `cm=\E=%+ %+ ` (cursor
  motion), `up=^K`, `so=\E[7m` (standout on).

A simplified ADM-3A entry, after the 2BSD manual [19]:

```
la|adm3a|3a|lsi adm3a:\
    :am:bs:cl=^Z:cm=\E=%+ %+ :co#80:li#24:\
    :ho=^^:nd=^L:up=^K:
```

`cm` uses a small `%` language: `%+ ` adds a space (32) to the value and
sends it as a byte; `%d` sends a decimal number; `%i` adds one to both
row and column; `%r` swaps their order. The library function `tgoto(cm,
col, row)` expands it. `tputs()` sends a string and adds **padding**
(`cl=50\E[H\E[J`: wait 50 ms) for slow terminals, using the line speed to
work out how many NULs to send. The environment variable `TERMCAP` could
hold an entry directly, which saved reading a large file on a slow
machine. `tset` (Eric Allman†) set it at login.

Problems that drove the change to terminfo:

- a linear text file is slow to search, and grew to hundreds of kilobytes;
- two-letter names ran out;
- the `%` language could not express some terminals' parameters.

### 11.2 terminfo (Mark Horton, 1981–84)

**Mark Horton**, also from Berkeley (and known for Usenet and the `vi`
maintenance after Joy), designed **terminfo** as a replacement, together
with a new curses [7]. He presented "The New Curses and Terminfo Package"
at the **USENIX** conference in Boston in summer **1982** [7]. Horton wrote
the version of curses and terminfo in **System V Release 2**, which was
frozen in April 1983 [7] and released in 1984. Terminfo became the norm in
System V, while BSD kept termcap [7]. SVR3 added `infocmp` and `captoinfo`,
and SVR3.1 a rewrite of the curses internals by **K. Phong Vo** [7].

Differences from termcap:

- **Compiled**: the source (`terminfo.src`) is compiled by **`tic`**
  into one small binary file per terminal, stored under its first letter:
  `/usr/share/terminfo/x/xterm-256color` (Debian also uses
  `/lib/terminfo` and `/etc/terminfo`; macOS uses
  `/usr/share/terminfo/78/` with hex directory names).
- **Longer names**: `cup` (cursor position), `clear`, `smso`/`rmso`
  (standout), `setaf` (set ANSI foreground), `kcuu1` (the key-up code).
- **A stack-based parameter language**: `%p1` pushes the first
  parameter, `%d` prints it, `%i` increments, `%?…%t…%e…%;` is if-then-
  else. For example, xterm's `cup` is `\E[%i%p1%d;%p2%dH`.
- **Tools**: `tic` (compile), **`infocmp`** (decompile and compare),
  **`tput`** (use a capability from a shell script, as in
  `tput setaf 1`), **`toe`** (list entries), `captoinfo`.

### 11.3 TERM and how it goes wrong

Each tty session has an environment variable **`TERM`** with the name of a
terminal entry. `getty` sets it for consoles and serial lines; terminal
emulators set it for their child; `ssh` passes it on. Values seen today
include `linux`, `vt100`, `vt220`, `xterm`, `xterm-256color`,
`screen-256color`, `tmux-256color`, `xterm-kitty`, `alacritty`, `foot`,
`xterm-ghostty`, `wezterm`.

Common problems:

- **The remote host has no entry.** An emulator with its own `TERM`
  (`xterm-kitty`, `xterm-ghostty`) logs into a server that lacks it, and
  curses programs fail with "unknown terminal type". The fix is to copy
  the entry (`infocmp -x | ssh host tic -x -`) or to fall back to
  `xterm-256color`. Many emulators therefore claim to be `xterm-256color`
  even when they are not exactly.
- **Lies about capabilities.** If the entry says something the terminal
  does not do (or the reverse), screens are drawn wrong. Because xterm's
  is the best known, nearly every emulator pretends to be xterm, which
  freezes xterm's choices into everyone's behaviour.
- **Features that terminfo cannot express.** 24-bit colour, the kitty
  keyboard protocol, images and hyperlinks have no standard capability.
  Programs either use ncurses' extended names (`RGB`, `Tc`, `Smulx`,
  `Sync`, `XM`), or ignore terminfo and query the terminal at run time.

### 11.4 Thomas Dickey's terminfo.src

The terminal database that almost every system ships is the
**`terminfo.src`** file maintained with ncurses by **Thomas E. Dickey**.
It has entries for some 1,500+ terminal types†, with comments that record
the history and bugs of each one. Its sections on emulators record which
xterm features each implements. Many of the facts in this document can be
traced in its comments.

# Part 12. Screen libraries and terminal user interfaces

### 12.1 curses and rogue

**curses** (the name is a pun on "cursor optimisation") was written at
**UC Berkeley** by **Ken Arnold** around 1980 [20]. It sits on top of
termcap. A program draws into an in-memory window. `refresh()` then
computes the cheapest way to change the screen into the new one, using
whatever the terminal offers: inserting lines, moving the cursor relatively,
or overwriting.

Its most famous early user was **Rogue**, a dungeon game written around
1980 by **Michael Toy** and **Glenn Wichman**, students at **UC Santa
Cruz** [20]. Toy saw curses' potential and proposed a screen-based
adventure game [20]. Development later moved to Berkeley, where Ken Arnold
joined in about the winter of 1981 [20]. Rogue spread with BSD
distributions and gave its name to the "roguelike" genre [20]. Rogue drew
its dungeon with ordinary characters: `@` for the player, `#` for
corridors, letters for monsters.

### 12.2 System V curses

Mark Horton's new curses for terminfo (11.2) added **colour**, **multiple
windows**, **pads** (windows larger than the screen), **soft labels** for
function keys, and the function `keypad()`, which turns key sequences
into codes like `KEY_UP`. SVR3.1's version by Phong Vo is the base of the
later standard [7].

### 12.3 ncurses

**ncurses** ("new curses") began as **pcurses**, a free re-implementation
of System V curses started about 1982 by **Pavel Curtis** (later of Xerox
PARC, best known for **LambdaMOO**) [8]. Various people kept it alive
through 1986. **Zeyd Ben-Halim** took it up in 1991 or 1992 [8], and with
**Eric S. Raymond** released **ncurses 1.8.1** in **November 1993** [8].
After version **1.9.9e** (1996), **Thomas E. Dickey** took over [8]. He has
maintained it, and xterm, ever since. A 2024 TUHS discussion questions the
usual story and calls pcurses an adaptation of BSD curses with terminfo
added [8].

ncurses is the curses of Linux, the BSDs and macOS. It also ships:

- `tic`, `infocmp`, `tput`, `toe`, `tset`/`reset`, `clear`, `tabs`;
- the **panel**, **menu** and **form** libraries;
- wide-character support (`ncursesw`), for UTF-8;
- extended capabilities (`tic -x`) beyond the X/Open set.

### 12.4 X/Open Curses

**X/Open Curses** (Issue 4, 1996†, now part of the Single UNIX
Specification) is the formal standard. It is based on SVR4 curses and
defines wide-character functions such as `add_wch` and `wget_wch`.
NetBSD has its own curses implementation conforming to it†. PDCurses
implements it for DOS, Windows and SDL.

### 12.5 Other libraries

- **S-Lang** (John E. Davis, 1990s†): a screen library and scripting
  language, used by `slrn`, `mutt` (optionally) and Midnight Commander.
- **termbox** (2010†): a minimal API of a grid of cells with
  attributes, copied in many languages.
- **libtermkey** and **libvterm** (Paul Evans): keyboard input parsing and
  a terminal emulator *library*, used by Neovim's `:terminal`.
- **notcurses** (Nick Black, 2019†): a library for modern terminals with
  images, true colour and multithreaded rendering.
- **Frameworks**: Python's `curses`, **urwid**, **Textual** (2021†); Rust's
  **crossterm**, **termion** and **ratatui** (2023 fork of tui-rs†); Go's
  **tcell**, **tview** and Charm's **Bubble Tea** (2020†); JavaScript's
  **blessed** and **Ink** (React for the terminal†). Many no longer read
  terminfo for most things. They assume an xterm-like terminal and probe
  for the rest.

### 12.6 Line editors

Even programs that only read lines want editing and history beyond what
the tty's canonical mode offers. They switch the tty to raw mode and do it
themselves:

- **GNU Readline** (Brian Fox, 1988†, maintained by Chet Ramey), used by
  bash, gdb and Python's REPL. Its vi and Emacs key bindings came from the
  Korn shell and from the Emacs editor;
- **editline/libedit** (NetBSD, 1992†), the BSD-licensed alternative;
- **linenoise** (Salvatore Sanfilippo, 2010†), a minimal one used by
  Redis;
- **zsh's ZLE**, **fish**'s own editor, and **Nushell**'s reedline.


# Part 13. Fonts and character sets

### 13.1 Type slugs and character generators

On a teletype the font was metal. The Model 33 printed from a cylindrical
**type box** (a drum), the Model 37 from a type box with more characters,
and the IBM 2741 from a Selectric **golf ball** that the user could
change. To "change the font" was to change the ball.

Video terminals drew characters with a **character generator ROM**: for
each character code and each scan line, the ROM gave the row of dots to
light. Early terminals used **5 × 7** dot matrices. The VT100 drew its
characters in a cell of 10 scan lines (12 in some modes), with a 7 × 9
dot matrix and descenders below†, and it doubled dots horizontally for
a smoother look. Double-width and double-height lines were made by
scanning the same ROM rows twice. Hardware fonts could not be changed:
what the ROM held was all the terminal could show.

### 13.2 Alternate character sets and line drawing

Because a ROM could hold more than 96 glyphs, terminals added second
sets, chosen by ISO 2022 sequences (9.1). The best known is **DEC Special
Graphics**, chosen with `ESC ( 0`. In it the lower-case letters `j` to `x`
become line-drawing pieces: `q` is a horizontal line, `x` a vertical line,
`l`, `k`, `m`, `j` are the corners, `n` is a cross. Also `a` is a
checkerboard, `` ` `` a diamond and `~` a centred dot.

terminfo records the mapping in the `acsc` capability, and curses
exposes it as `ACS_HLINE`, `ACS_ULCORNER` and so on. In a UTF-8 world
ncurses can use the Unicode **box-drawing** characters (U+2500–257F)
instead, and the Linux console and many programs do so. The environment
variable `NCURSES_NO_UTF8_ACS` exists for terminals that get this wrong.

### 13.3 Soft fonts (DRCS)

The **VT220** (1983) let the host download up to 96 glyphs of its own, a
**dynamically redefinable character set (DRCS)**, with the **DECDLD**
device control string. Each glyph is sent as sixel-like data. Once
loaded, the set is chosen like any other with an ISO 2022 designation.
The VT320 and VT420 extended the cell sizes. Few emulators support DRCS:
xterm, mlterm, RLogin and, since the 2020s, Windows Terminal†. Programs
that used it drew custom symbols and logos on text terminals.

### 13.4 The IBM PC: code page 437 and VGA

The **IBM PC** (August 1981) had a character ROM with **256** glyphs.
The upper 128 were not the ISO 8859 Latin letters (which did not exist
yet) but IBM's own choice: accented letters, Greek letters for maths,
**box drawing** in single and double lines, **block elements** (shades and
half blocks) and, in the 32 control positions, smileys, card suits and
arrows. This set is now called **code page 437** (CP437). The MDA card
drew it in a 9 × 14 cell, the CGA in 8 × 8, the EGA in 8 × 14 and the
**VGA** (1987) in a **9 × 16** cell from an 8 × 16 font (the ninth column
repeats the eighth for the line-drawing characters)†.

The VGA text mode is 80 × 25 with 16 foreground colours and 8 background
colours (the "blink" bit). It shaped two things in the Unix world:

- the Linux console's default look, which still uses an 8 × 16 font
  derived from the VGA one;
- **ANSI art** and BBS culture, which used CP437 blocks with ANSI.SYS
  colour sequences. It is still why "ANSI" means colour escapes to many
  people.

### 13.5 Linux console fonts: PSF

The Linux console loads fonts in **PSF** (PC Screen Font) format with
`setfont` from the **kbd** package (by Andries Brouwer). **H. Peter
Anvin** designed PSF around **1989** for his DOS font editor,
`FONTEDIT.EXE` [35]. **PSF 1** holds 256 or 512 glyphs of width 8 and
optionally a Unicode mapping table. **PSF 2** (September 1999) was made
"to handle Tibetan" and allows any number and size of glyphs [35].
Earlier `.cp` code-page files, dated from June 1992, were supported from
kbd 0.84 [35].

Popular console fonts include `default8x16`, `lat2-16`, the **Terminus**
fonts (by **Dimitar Zhekov**†) in sizes up to 16 × 32, and `ter-v32n`
for high-density screens. The Debian **console-setup** package builds
fonts from common sources.

### 13.6 X11 bitmap fonts and the "fixed" family

The **X Window System** (MIT Project Athena, 1984; X11 in September 1987)
used **bitmap** fonts in BDF and later PCF format, named by a long
**XLFD** string: `-misc-fixed-medium-r-normal--13-120-75-75-c-70-iso8859-1`.
The classic xterm fonts were `fixed` (`6x13`), `9x15`, `10x20`, and the
`5x7` and `6x10` small sizes. In the late 1990s **Markus Kuhn** (Cambridge)
extended the misc-fixed fonts to a large part of Unicode
(`-misc-fixed-…-iso10646-1`), which made UTF-8 xterm usable [28]†. Other
bitmap families include **Lucida Typewriter** (in X11 from Bigelow &
Holmes), **Schumacher Clean**, **Proggy** (Tristan Grimmer), **ProFont**,
**Dina**, **Tamsyn**, **Cozette** and **Spleen**.

Scalable fonts came with **FreeType** (David Turner, Robert Wilhelm and
Werner Lemberg, 1996†) and **Xft** (Keith Packard, about 2000†).
**fontconfig** (Packard, 2000†) chooses fonts by pattern. With these,
xterm (`-fa`), rxvt-unicode and the GNOME and KDE terminals could use
TrueType and OpenType fonts with antialiasing.

### 13.7 Unicode and UTF-8

**Unicode** 1.0 appeared in **1991**. Its first encoding, UCS-2 (two
bytes per character), did not fit the Unix byte stream: it contains
zero bytes and `/` bytes in the middle of characters.

**UTF-8** solved this. **Ken Thompson** designed it in the presence of
**Rob Pike** on the evening of **2 September 1992**, on a placemat in a
**New Jersey diner** [28]. In his 2003 account, Pike says the claim that
"IBM designed UTF-8 and Plan 9 implemented it" is wrong, and that he
clearly remembers Thompson writing on the placemat [28]. They implemented
it the next days and converted **Plan 9** to use it throughout [28]. The
encoding keeps ASCII as is, never uses bytes below 0x80 inside a
multi-byte character, and lets a reader find character boundaries from
anywhere.

For terminals UTF-8 brought:

- the need for the line discipline to know about multi-byte characters
  when erasing (`IUTF8` in Linux, 7.6);
- the end of 8-bit C1 controls (9.3);
- the `LANG`/`LC_CTYPE` locale variables as the signal, for programs, of
  what the terminal can show.

**Markus Kuhn**'s "UTF-8 and Unicode FAQ for Unix/Linux" (1999 onwards†)
and his work on xterm and fonts were the main guide for the change.

### 13.8 How wide is a character?

A terminal is a grid. Every character must take 1 or 2 cells (or 0 for
combining marks), and the program and the terminal must agree, or the
cursor ends up in the wrong place.

- **East Asian Width** (Unicode Annex #11) says which characters are
  *wide* (Chinese, Japanese and Korean ideographs, fullwidth forms) and
  which are *ambiguous* (Greek, Cyrillic and box drawing, wide in some
  East Asian fonts).
- Markus Kuhn's **`wcwidth()`** implementation (2000s†), copied into
  many libraries, gave the rules most programs follow. POSIX has
  `wcwidth()` and `wcswidth()` in the C library.
- **Emoji** (in Unicode since 2010) made it harder: many emoji changed
  from narrow to wide in Unicode 9 (2016), and sequences joined with
  zero-width joiners, skin-tone modifiers or variation selectors form one
  picture from several code points. Programs and terminals built with
  different Unicode versions disagree.
- Modern proposals let the program and the terminal agree on grapheme
  clusters (mode 2027, 10.9), and some terminals (foot, Ghostty, WezTerm,
  kitty) can do this†.

### 13.9 Monospaced type for screens

Terminal fonts must be **monospaced**: every glyph has the same advance
width. The tradition comes from typewriters.

- **Courier**, designed by **Howard "Bud" Kettler** at IBM in **1955**†,
  is the typewriter face that became a computer font.
- **Monaco** (Susan Kare and Kris Holmes, Apple, 1984†) was the Macintosh
  monospace.
- **Lucida Console** and **Lucida Typewriter** (Bigelow & Holmes, 1990s†).
- **Bitstream Vera Sans Mono** (2003†), and from it **DejaVu Sans Mono**
  (2004†), the default on many Linux systems. **Menlo** (Apple, 2009†) is
  also derived from Vera.
- **Consolas** (Lucas de Groot, Microsoft, 2004–2006†), designed for
  ClearType.
- **Inconsolata** (Raph Levien, 2006†).
- **Source Code Pro** (Paul D. Hunt, Adobe, 2012†).
- **Fira Mono** (Mozilla, 2013†), **Hack** (2015†), **IBM Plex Mono**
  (2017†), **JetBrains Mono** (2020†), **Iosevka** (Belleve Invis, 2015
  onwards†), **Cascadia Code** (Microsoft, 2019†), **Berkeley Mono**
  (2022†), **Monaspace** (GitHub, 2023†), **Commit Mono** and **Maple
  Mono**.

A screen font is judged on things a text face does not care about: a
zero distinct from capital O, `1`/`l`/`I` distinct, `{}` and `[]` clear,
good hinting at small pixel sizes, box-drawing glyphs that join exactly,
and a full set of the symbols that programs print.

### 13.10 Powerline, Nerd Fonts and ligatures

- **Powerline** (**Kim Silkebækken**, 2012†) was a status line for vim
  that drew arrow-shaped segments with glyphs placed in Unicode's
  **Private Use Area** (U+E0A0–E0D4). It needed patched fonts.
- **Nerd Fonts** (**Ryan L. McIntyre**, 2014†) patch thousands of icons
  (Font Awesome, Devicons, Octicons, Material Design, Powerline) into
  popular monospace fonts. Shell prompts (Starship, Powerlevel10k), file
  managers and editors use them for icons.
- **Programming ligatures**: **Fira Code** (**Nikita Prokopov**, 2014†)
  uses OpenType contextual alternates to draw `->`, `!=` or `>=` as single
  symbols, still taking two or three cells. Terminal support came later
  and is disputed. Some (kitty, WezTerm, Ghostty, iTerm2) do it, others
  (Alacritty, xterm) refuse on principle†.
- **Built-in glyphs**: kitty, foot, WezTerm and Ghostty draw box-drawing,
  block, braille and Powerline glyphs themselves so that they fill the
  cell exactly with no gaps, whatever the font says†. Windows Terminal
  does too.

### 13.11 Rendering: from hardware to GPU

- **Hardware terminals**: the character generator draws in real time from
  the screen memory; there is no "rendering" step.
- **X11 core fonts**: the X server draws bitmap glyphs (`XDrawString`).
  Fast on old hardware, but no antialiasing.
- **Xft and Cairo/Pango**: the client rasterises with FreeType and sends
  images to the server through XRender. GNOME's VTE and KDE's Konsole work
  this way, with full font shaping.
- **GPU rendering** (2017 onwards): the emulator keeps a **glyph atlas**
  (a texture of rasterised glyphs) on the GPU and draws the whole grid as
  textured quads with OpenGL, Metal or Vulkan. Alacritty, kitty, WezTerm,
  Ghostty and Windows Terminal (Direct3D) work this way.
- **Shaping**: to draw ligatures, Arabic or Indic scripts, or emoji
  sequences, the emulator must run a shaping engine such as **HarfBuzz**
  (Behdad Esfahbod) or Core Text on runs of text, which conflicts with the
  one-cell-per-character model.

# Part 14. Terminal emulators

### 14.1 xterm (1984)

**xterm** was written by **Mark Vandevoorde** as a stand-alone terminal
emulator for the **VS100** (DEC's VAXstation 100 display, introduced in
1984), during the summer X began [9]. He was a co-op student working for
**Jim Gettys**, who had him move it onto X when the team saw that X was
more useful [9]. Several files of the early version carry 1984 copyright
dates [9]. It became part of X10 and then **X11** (1987).

xterm emulates a DEC **VT102**, and with later work VT220, VT320, VT420
and VT520 levels, plus the **Tektronix 4014** (8.7). Around **1996** the
main line of development moved to **XFree86**, and **Thomas E. Dickey**
has maintained it ever since [9]. His "patch" numbers count releases:
patch #167 in 2002, patch #203 in 2005 [29], and past #400 in the 2020s†.
His **ctlseqs** document [37] and his FAQ [9] are standard references.

### 14.2 Other X11 emulators

- **rxvt** (**Rob Nation**, early 1990s†, also the author of the fvwm
  window manager): a slimmer xterm without Tektronix emulation and with
  less memory use.
- **rxvt-unicode** (urxvt, **Marc Lehmann**, 2003†): Unicode, Xft fonts,
  Perl extensions and a daemon mode.
- **Eterm** (Enlightenment), **aterm**, **mrxvt**, **wterm**.
- **mlterm** (Araki Ken, 2001†): multilingual, with bidi and Indic
  shaping, and early Sixel support.
- **st** ("simple terminal", **suckless.org**, 2008†): a few thousand
  lines of C, configured by editing `config.h`.
- **Konsole** (KDE): written by **Lars Doelle** in 1998† [33].
- **GNOME Terminal** on the **VTE** widget library (from 1999–2002†,
  by Nalin Dahyabhai and others; later Christian Persch and Egmont
  Koblinger). VTE is shared by many others: Xfce Terminal, Terminator,
  Tilix, Guake, Sakura, LXTerminal.
- **Terminator**, **Tilix**: VTE-based emulators with split panes.
- **Yakuake**, **Guake**, **Tilda**: drop-down "quake-style" terminals.

### 14.3 The alternate screen

Full-screen programs used to leave their last screen behind in the
terminal when they exited. xterm added an **alternate screen buffer**: a
second, scrollback-free screen that programs switch to on start and away
from on exit, so the shell output reappears. The modes are `?47` (switch),
`?1047` (switch and clear), `?1048` (save cursor), and `?1049` (all
three, the usual one). terminfo's `smcup` and `rmcup` hold them. This is
why `less` or `vim` disappear on exit and leave your previous commands
visible.

### 14.4 macOS

- **Terminal.app** comes from **NeXTSTEP**'s Terminal (1989†). Apple
  shipped it with Mac OS X 10.0 (2001).
- **iTerm** (2002†) and **iTerm2** (**George Nachman**, 2010†) added split
  panes, tmux control mode integration (`tmux -CC`), inline images
  (10.6), shell integration and triggers.
- Many cross-platform emulators run on macOS too: kitty, Alacritty,
  WezTerm, Ghostty.

### 14.5 Windows

Windows took another route for decades. Its console (**conhost.exe**)
kept a grid of cells that programs changed through the **Win32 Console
API** (`WriteConsoleOutput`, `SetConsoleCursorPosition`), not through
escape sequences. MS-DOS had **ANSI.SYS** for escape sequences, but Windows
NT consoles did not use it.

- In **Windows 10** (2016†) conhost gained a mode,
  `ENABLE_VIRTUAL_TERMINAL_PROCESSING`, to interpret VT sequences.
- On **2 August 2018** Microsoft announced **ConPTY**, the Windows
  **pseudo console**, which gives Windows a mechanism "similar to the
  POSIX PTY model" [24]. Third-party terminals and Windows' own could at
  last host console programs as Unix emulators host shells.
- **Windows Terminal** was announced at Microsoft Build in May 2019† and
  became the default terminal of Windows 11 in 2022†. It is open source,
  renders with Direct3D, and supports Sixel since 2024†.
- Earlier third-party options: **PuTTY** (**Simon Tatham**, 1999†) for SSH
  and serial; **ConEmu** and **Cmder**; **mintty** (Andy Koppe, for Cygwin
  and MSYS2, 2008†); and Cygwin's own pty layer.
- **WSL** (2016) gives Linux processes real Linux ptys inside Windows.

### 14.6 The GPU generation

From 2017 a new generation of emulators rendered with the GPU and
competed on speed and features:

- **Alacritty**: announced by **Joe Wilm** on his blog on **6 January
  2017** "out of frustration with existing terminal emulators" [36].
  Written in Rust, minimal by design (no tabs, no splits). Scrollback
  came in 0.2.0 (September 2018), Windows support in 0.3.0 (April 2019)
  [36].
- **kitty**: **Kovid Goyal** (also the author of Calibre), 2017†, in C
  and Python. It originated the kitty graphics (10.6) and keyboard (10.8)
  protocols and has "kittens" (extension programs).
- **WezTerm**: **Wez Furlong**, 2018†, in Rust. Built-in multiplexer,
  Lua configuration, SSH client, and many protocols.
- **foot**: **Daniel Eklöf**, 2019†, Wayland-only and very fast at
  CPU rendering. It has a server mode.
- **Contour**: **Christian Parpart**, 2019†. A test bed for new VT
  extensions (10.7, 10.9).
- **Ghostty**: **Mitchell Hashimoto** (a founder of HashiCorp), in Zig.
  It was in private beta from 2023 and its 1.0 release was on 26 December
  2024†. It aims at "native" UI on each platform. Its core is a library,
  **libghostty**, which other programs can embed.
- **Rio**, **Warp** (2022†, with AI and block-based output), **Wave**,
  **Tabby**, **Hyper** (Electron, 2016†).

### 14.7 Terminals in the browser and in editors

- **hterm** (Google, for Chrome OS's Secure Shell, 2012†).
- **xterm.js** (originally **term.js** by Christopher Jeffrey, 2012†),
  used by **Visual Studio Code**'s integrated terminal, JupyterLab, Theia,
  and many web consoles.
- **Emacs** has several: `term` and `ansi-term`, `eat`, and `vterm`
  (libvterm).
- **Neovim**'s `:terminal` uses libvterm. Vim 8.1 (2018†) added
  `:terminal` too.
- **tuios** also runs in the browser tab alone, compiled to
  WebAssembly over a pty that exists only in memory (see 18.23).

# Part 15. Multiplexers and terminal window managers

### 15.1 Why multiplex

A multiplexer is a program that holds many ptys and shows them through one
terminal. It does three jobs: **windows** and **panes** (many shells
in one terminal), **detach and reattach** (sessions survive a lost
connection or a closed window), and **sharing** (two people see the same
session).

To do this the multiplexer must be a complete terminal emulator for each
pane (it parses the pane's output into a screen model) and a full-screen
program for the outer terminal (it redraws that model with escape
sequences). Every feature therefore has to pass through it twice. This is
why new protocols (images, hyperlinks, the kitty keyboard) often break
inside multiplexers until they add support.

### 15.2 GNU screen (1987)

**screen** was written by **Oliver Laumann** (with **Carsten Bormann**
credited as co-designer by Wikipedia) at **Technische Universität Berlin**
and posted to the Usenet group **net.sources** on **20 March 1987** [25].
In **1990** Laumann handed maintenance to **Jürgen Weigert** and **Michael
Schroeder** at the **University of Erlangen-Nuremberg**, who moved it into
the GNU Project [25]. It emulates a VT100 with ISO 6429 additions, uses
`TERM=screen`, has the `^A` prefix key, and supports detaching (`screen
-r`), logging, copy mode, multi-user sessions and serial lines (`screen
/dev/ttyUSB0 115200`). GNU screen 5.0 came out in 2024†.

### 15.3 tmux (2007)

**tmux** was written by **Nicholas Marriott** and first released on **20
November 2007** [25]. It became part of **OpenBSD** [25]. Its design
separates a **server**, which owns all ptys and sessions, from **clients**
that attach to it through a Unix socket. It has panes, a scriptable
command language (`tmux split-window -h`), a `^B` prefix, and **control
mode** (`-CC`), which lets an emulator such as iTerm2 show tmux windows as
native windows. It uses `TERM=tmux-256color` or `screen-256color` inside.
Passthrough of unknown sequences needs `allow-passthrough` and wrapping
in `DCS tmux; … ST`.

### 15.4 Others

- **dtach** (Ned T. Crigler, 2004†) and **abduco** (Marc André Tanner,
  2013†) only detach, without panes.
- **dvtm** (Marc André Tanner, 2007†): tiling panes, in the style of dwm.
- **Byobu** (Dustin Kirkland, 2008†): a configuration layer over screen or
  tmux.
- **Zellij** (2021†): written in Rust, with layouts, floating panes and
  WebAssembly plugins.
- **tuios**: a terminal window manager that runs panes as windows inside
  one terminal and lets agents and humans share them.
- **WezTerm**'s built-in multiplexer and **kitty**'s windows and tabs do
  part of the same job inside the emulator.

### 15.5 Mosh and terminal state synchronisation

**Mosh**, the *mobile shell* (**Keith Winstein** and **Hari Balakrishnan**,
MIT, 2012†), takes the multiplexer idea across the network. The server
runs a terminal emulator, and instead of sending the byte stream it sends
the *state* of the screen with its own UDP protocol (SSP). It survives
changes of IP address and sleep, and echoes typing locally with
prediction. It supports a subset of xterm and so lags behind new
extensions.

### 15.6 Plan 9's different answer

At Bell Labs, **Plan 9** (1990s) went the other way. Rob Pike's window
systems **8½** (1991†) and **rio** (2000†) gave each window a simple text
file interface. The text in a window can be edited with the mouse like a
document, and programs write plain text. There are no escape sequences
and no cursor addressing at all in its terminal windows (`9term`
on Unix, `win` in Acme). A program that wants a screen layout uses the
graphics device directly. Plan 9's view was that cursor-addressed full-
screen programs were a leftover of glass terminals. Unix kept them, and
Acme and Sam users kept the alternative alive.

# Part 16. Remote terminals

### 16.1 telnet

**Telnet** (RFC 97 in 1971, RFC 854 in 1983†) carries a terminal session
over TCP. It defines a **Network Virtual Terminal** (a minimal, line-
oriented, ASCII teletype) and **options** negotiated with `IAC DO`, `WILL`,
`DONT`, `WONT`. Options include echo (RFC 857), suppress go-ahead, terminal
type (RFC 1091, which carries `TERM`), window size (NAWS, RFC 1073) and
line mode (RFC 1184). On the server, `telnetd` holds a pty master (4.4).

### 16.2 rlogin and rsh

**rlogin** (4.2BSD, 1983) was Berkeley's simpler alternative. It sends the
terminal type and speed at connection time, and window changes with an
in-band escape. Its trust model (`.rhosts`) was insecure, and with telnet
it was replaced by SSH.

### 16.3 SSH

**SSH** was written by **Tatu Ylönen** at the **Helsinki University of
Technology** in **1995** after a password-sniffing attack†. SSH-2 was
standardised in RFC 4250–4254 (2006†). **OpenSSH** (OpenBSD, 1999†) is the
common implementation. For terminals, SSH has:

- a **"pty-req"** channel request that sends `TERM`, the window size in
  characters and pixels, and an encoded list of termios modes (RFC 4254,
  section 6.2†);
- a **"window-change"** request on resize, which makes the server call
  `TIOCSWINSZ` and so raise `SIGWINCH` (4.5);
- escape sequences of its own, typed after a newline: `~.` to disconnect,
  `~^Z` to suspend, `~?` for help.

### 16.4 Serial consoles today

Serial lines are still how many devices are reached: network switches,
embedded boards, BMCs and virtual machines. The tools are `screen`,
`minicom` (1991†), `picocom`, `tio`, `cu` (from UUCP), and `kermit`. The
**Kermit** protocol and software (**Frank da Cruz** and **Bill Catchings**,
**Columbia University**, 1981†) also did file transfer and terminal
emulation on almost every computer of the 1980s.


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

```raku
unit module TermBuf;
use NativeCall;
use Term::termios;

# --- writing --------------------------------------------------------------
constant ESC is export = "\e";
constant CSI is export = "\e[";
constant OSC is export = "\e]";
constant ST  is export = "\e\\";

sub out(*@s) is export { $*OUT.print: @s.join; $*OUT.flush }
sub csi(Str $final, *@p) is export { CSI ~ @p.join(';') ~ $final }

sub goto(Int $row, Int $col) is export { csi 'H', $row, $col }  # 1-based
sub sgr(*@p)                 is export { csi 'm', |@p }
```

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

```raku

# --- raw mode -------------------------------------------------------------
# Run &code with the terminal in raw mode; always restore it afterwards.
sub with-raw(&code, Int :$fd = 0) is export {
    my $saved = Term::termios.new(:$fd).getattr;
    my $raw   = Term::termios.new(:$fd).getattr;
    $raw.makeraw;
    $raw.cc_VMIN  = 0;      # read() may return nothing...
    $raw.cc_VTIME = 1;      # ...after 0.1 s without input
    $raw.setattr(:FLUSH);
    LEAVE $saved.setattr(:DRAIN);
    code();
}

# --- reading bytes with a timeout -------------------------------------------
sub read(int32, Buf, size_t --> ssize_t) is native {*}

# One read(2) on fd 0. Returns an empty Buf when VTIME expires.
sub read-some(Int $max = 256 --> Buf) is export {
    my $buf = Buf.allocate($max);
    my $n = read(0, $buf, $max);
    $n > 0 ?? $buf.subbuf(0, $n) !! Buf.new;
}

# Send a query and collect the reply until it matches $done
# (a regex) or $timeout seconds pass. Must be called in raw mode.
sub query(Str $q, Regex $done, Real :$timeout = 1 --> Str) is export {
    out $q;
    my $reply = '';
    my $end = now + $timeout;
    while now < $end {
        $reply ~= read-some().decode('latin-1');
        return $reply if $reply ~~ $done;
    }
    $reply;            # incomplete or no answer: the caller decides
```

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

```raku
}

# --- window size ----------------------------------------------------------
class winsize is repr('CStruct') {
    has uint16 $.rows; has uint16 $.cols;
    has uint16 $.xpixel; has uint16 $.ypixel;
}
sub ioctl(int32, ulong, winsize --> int32) is native {*}
constant TIOCGWINSZ = 0x5413;      # Linux value
constant TIOCSWINSZ = 0x5414;

sub term-size(Int $fd = 1) is export {
    my $ws = winsize.new;
    ioctl($fd, TIOCGWINSZ, $ws) == 0 or die "TIOCGWINSZ failed";
    $ws;
}
sub set-term-size(Int $fd, Int $rows, Int $cols) is export {
    ioctl($fd, TIOCSWINSZ, winsize.new(:$rows, :$cols)) == 0
        or die "TIOCSWINSZ failed";
}
```

The numbers `0x5413` and `0x5414` are Linux values. On the BSDs and
macOS they are different, and a portable program would get them from
a C header.

### 18.4 Asking the terminal

A terminal answers some sequences by typing the answer into the
program's input (Part 10). `query` sends the question and reads until
the answer matches a regex or the time runs out:

```raku
#!/usr/bin/env raku
# Ask the terminal questions and read its answers in raw mode:
# the cursor position (DSR 6), what it is (DA1), its name (XTVERSION).
use lib $*PROGRAM.parent.add('lib');
use TermBuf;

my $ws = term-size(0);
say "size: {$ws.cols}x{$ws.rows} cells, {$ws.xpixel}x{$ws.ypixel} pixels";
with-raw {
    my $pos = query csi('n', 6),   /\e '[' \d+ ';' \d+ 'R'/;
    my $da  = query csi('c'),      /\e '[?' <[\d;]>* 'c'/;
    # XTVERSION: not every terminal answers, so wait at most 0.5 s
    my $v   = query csi('q', '>'), /\e 'P>|' .*? \e '\\'/, :timeout(0.5);
    out "\r\ncursor:    {$pos.raku}\r\nDA1:       {$da.raku}",
        "\r\nXTVERSION: {$v.raku}\r\n";
}
```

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

```raku
#!/usr/bin/env raku
# Ask the terminal about itself. Each answer arrives on our input.
use lib $*PROGRAM.parent.add('lib');
use TermBuf;

my %questions =
    'cursor position (CSI 6n)' => (csi('n', 6), / '[' \d+ ';' \d+ 'R' /),
    'device attributes (DA1)'  => (csi('c'), / '[?' <[\d;]>* 'c' /),
    'secondary DA (DA2)'       => (csi('c', '>'), / '[>' <[\d;]>* 'c' /),
    'version (XTVERSION)'      => (csi('q', '>'), / 'P>|' .*? "\e\\" /),
    'text area in cells'       => (csi('t', 18), / '[8;' \d+ ';' \d+ 't' /),
    'text area in pixels'      => (csi('t', 14), / '[4;' \d+ ';' \d+ 't' /),
    'mode 2026 (DECRQM)'       => (csi('$p', '?2026'), / '[?2026;' \d '$y' /),
    'background (OSC 11)'      => (OSC ~ '11;?' ~ ST,
                                   / ']11;' .*? ["\e\\" | "\a"] /);

my %answers;
with-raw {
    for %questions.sort -> (:$key, :value(($q, $rx))) {
        %answers{$key} = query($q, $rx, :timeout(0.3));
    }
}
for %answers.sort {
    say .key.fmt('%-26s'),
        .value ?? .value.subst("\e", '^[', :g) !! '(no answer)';
}
```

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

```raku
#!/usr/bin/env raku
# A fixed header and footer, and a log that scrolls between them.
use lib $*PROGRAM.parent.add('lib');
use TermBuf;

my $ws = term-size(1);
my ($rows, $cols) = $ws.rows, $ws.cols;

out "\e[?1049h\e[H\e[2J";                       # alternate screen, cleared
out goto(1, 1), sgr(7), ' scroll-region demo '.fmt("%-{$cols}s"), sgr(0);
out goto($rows, 1), sgr(7), ' footer stays put '.fmt("%-{$cols}s"), sgr(0);
out csi('r', 2, $rows - 1);                     # DECSTBM: rows 2 .. rows-1
out goto($rows - 1, 1);                         # bottom of the region

for 1..($rows * 2) -> $i {
    out "\nline $i: ", '*' x ($i % 40);         # LF at the bottom scrolls
    sleep 0.02;                                 # only the region
}
out goto(2, 1), csi('L', 2), sgr(1), '>> two lines inserted (IL) <<', sgr(0);
sleep 2;
out csi('r'), "\e[?1049l";                      # reset region, main screen
```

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

```raku
#!/usr/bin/env raku
# Copy text to the clipboard of the terminal, wherever it runs (even
# over ssh), with OSC 52. With --read, ask for it back, if allowed.
use lib $*PROGRAM.parent.add('lib');
use TermBuf;
use MIME::Base64;

multi MAIN(Str $text) {
    out OSC, '52;c;', MIME::Base64.encode-str($text, :oneline), ST;
}
multi MAIN(Bool :$read!) {
    my $answer = with-raw {
        query OSC ~ '52;c;?' ~ ST, / ']52;' .*? ["\e\\" | "\a"] /;
    }
    if $answer ~~ / ']52;' \w* ';' $<data>=(<[A..Za..z0..9+/=]>*) / {
        say MIME::Base64.decode-str(~$<data>);
    }
    else { note 'the terminal did not answer (reading is often disabled)' }
}
```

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

```raku
unit module VTScreen;

# A pen is the set of attributes that SGR changes. Cells keep the pen
# that was current when they were written. Pens are shared, not copied.
class Pen is export {
    has Str  $.fg = '';      # '' = default, else '31', '38;5;208', ...
    has Str  $.bg = '';
    has Bool $.bold = False;
    has Bool $.italic = False;
    has Bool $.underline = False;
    has Bool $.inverse = False;

    method sgr(--> Str) {       # the SGR parameters that draw this pen
        my @p = 0;
        @p.push: 1 if $!bold;      @p.push: 3 if $!italic;
        @p.push: 4 if $!underline; @p.push: 7 if $!inverse;
        @p.push: $!fg if $!fg;     @p.push: $!bg if $!bg;
        @p.join(';');
    }

    # Apply the parameters of one "CSI ... m" and return the new pen.
    method apply(@p is copy --> Pen) {
        @p = 0 unless @p;
        my %a = :$!fg, :$!bg, :$!bold, :$!italic, :$!underline, :$!inverse;
        while @p {
            given @p.shift {
                when 0  { %a = fg => '', bg => '' }
                when 1  { %a<bold> = True }
                when 3  { %a<italic> = True }
                when 4  { %a<underline> = True }
                when 7  { %a<inverse> = True }
                when 22 { %a<bold> = False }
                when 23 { %a<italic> = False }
                when 24 { %a<underline> = False }
                when 27 { %a<inverse> = False }
                when (30..37) | (90..97) { %a<fg> = ~$_ }
                when (40..47) | (100..107) { %a<bg> = ~$_ }
                when 39 { %a<fg> = '' }
                when 49 { %a<bg> = '' }
                when 38 | 48 {            # 38;5;n or 38;2;r;g;b
                    my $k = $_ == 38 ?? 'fg' !! 'bg';
                    my $mode = @p.shift // 0;
                    my @rest = $mode == 5 ?? @p.splice(0, 1)
                            !! $mode == 2 ?? @p.splice(0, 3) !! ();
                    %a{$k} = ($_, $mode, |@rest).join(';');
                }
            }
        }
        Pen.new(|%a);
    }
}

my constant DEFAULT = Pen.new;

class Cell is export {
    has Str $.ch  = ' ';
    has Pen $.pen = DEFAULT;
}
my constant BLANK = Cell.new;

```

`Pen.apply` reads SGR parameters, including the extended colours
`38;5;N` and `38;2;R;G;B` (Part 10). A pen never changes: `apply` makes
a new one. So the cells of the grid can share pens without copying
them. The screen keeps the grid, the scrollback, the cursor, and the
"pending wrap" flag. That flag is set when a character is written in
the last column. The cursor then stays in that column, and the next
character goes to the next line. A plain `col + 1` would wrap one
character too early:

```raku
class Screen is export {
    has Int $.rows;
    has Int $.cols;
    has @.grid;              # rows of Cells: the visible screen
    has @.scrollback;        # lines that scrolled off the top
    has Int $.max-scrollback = 1000;
    has Int $.row = 0;       # cursor, 0-based
    has Int $.col = 0;
    has Bool $!wrap-next = False;   # the "pending wrap" state (13.8)
    has Pen $!pen = DEFAULT;
    has Int $!top = 0;              # scrolling region
    has Int $!bottom;
    has @!saved;                    # DECSC: row, col, pen
    has @!main;                     # main grid while the alternate is shown
    has Bool $.alt = False;
    has Bool $.cursor-visible = True;
    has Str $.title = '';
    has &.reply is rw = -> $ { };   # where answers to queries go

    # parser state
    has Str $!state = 'ground';
    has Str $!buf = '';

    submethod TWEAK { $!bottom = $!rows - 1; @!grid = self!blank-grid }

    method !blank-line { [BLANK xx $!cols] }
    method !blank-grid { [self!blank-line xx $!rows] }

    # ---- the parser: one character at a time ------------------------------
    # .ords, not .comb: "\r\n" is a single grapheme in Raku.
    method feed(Str $s) { self!char(.chr) for $s.ords; self }

    method !char(Str $c) {
        given $!state {
            when 'ground' {
                if $c eq "\e"   { $!state = 'escape'; $!buf = '' }
                elsif $c.ord < 0x20 || $c.ord == 0x7f { self!control($c) }
                else            { self!print($c) }
            }
            when 'escape' {
                if    $c eq '[' { $!state = 'csi' }
                elsif $c eq ']' { $!state = 'osc' }
                elsif $c eq 'P' | '_' | '^' { $!state = 'string' }
                elsif $c eq '(' | ')' | '#' | ' ' { $!state = 'esc-int' }
                else            { $!state = 'ground'; self!esc($c) }
            }
            when 'esc-int' { $!state = 'ground' }   # charset etc.: ignored
            when 'csi' {
                if $c.ord ~~ 0x40..0x7e {
                    $!state = 'ground'; self!csi($!buf, $c);
                }
                elsif $c eq "\e" { $!state = 'escape'; $!buf = '' }
                else { $!buf ~= $c }
            }
            when 'osc' | 'string' {
                if $c eq "\a" {
                    self!osc($!buf) if $!state eq 'osc';
                    $!state = 'ground';
                }
                elsif $c eq "\e" { $!state = $!state ~ '-esc' }
                else { $!buf ~= $c }
            }
            when 'osc-esc' | 'string-esc' {      # ESC \ ends the string
                self!osc($!buf) if $!state eq 'osc-esc';
                $!state = 'ground';
            }
        }
    }

```

The comment on `feed` points at a Raku trap. `.comb` splits a string
into graphemes, and in Unicode `"\r\n"` is one grapheme. A parser that
sees it as one character never sees CR, so `.ords` is used to visit
code points instead. The controls, the `ESC` sequences, printing and
scrolling come next:

```raku
    method !control($c) {
        given $c.ord {
            when 0x08 { $!col-- if $!col > 0; $!wrap-next = False }
            when 0x09 { $!col = min($!cols - 1, ($!col div 8 + 1) * 8) }
            when 0x0a | 0x0b | 0x0c { self!linefeed }
            when 0x0d { $!col = 0; $!wrap-next = False }
            default   { }                    # BEL and the rest: ignored
        }
    }

    method !esc($c) {
        given $c {
            when '7' { @!saved = $!row, $!col, $!pen }
            when '8' { ($!row, $!col, $!pen) = @!saved if @!saved }
            when 'D' { self!linefeed }
            when 'E' { $!col = 0; self!linefeed }
            when 'M' { self!reverse-index }
            when 'c' { self.reset }
        }
    }

    method !print($c) {
        if $!wrap-next { $!col = 0; self!linefeed; $!wrap-next = False }
        @!grid[$!row][$!col] = Cell.new(ch => $c, pen => $!pen);
        if $!col == $!cols - 1 { $!wrap-next = True } else { $!col++ }
    }

    method !linefeed {
        $!wrap-next = False;
        if $!row == $!bottom { self.scroll-up(1) }
        elsif $!row < $!rows - 1 { $!row++ }
    }
    method !reverse-index {
        if $!row == $!top { self.scroll-down(1) } elsif $!row > 0 { $!row-- }
    }

    # Scroll the region up: lines leave at the top. On the main screen,
    # a region that starts at the top row feeds the scrollback, as in xterm.
    method scroll-up(Int $n) {
        for ^$n {
            my $gone = @!grid.splice($!top, 1)[0];
            @!grid.splice($!bottom, 0, (self!blank-line,));
            if $!top == 0 && !$!alt {
                @!scrollback.push: $gone;
                @!scrollback.shift if @!scrollback > $!max-scrollback;
            }
        }
    }
    method scroll-down(Int $n) {
        for ^$n {
            @!grid.splice($!bottom, 1);
            @!grid.splice($!top, 0, (self!blank-line,));
        }
    }

```

The CSI dispatcher splits the parameters and acts on the final byte. A
missing parameter is 0, and for counts 0 means 1. A query (`CSI 6 n`,
`CSI c`) is answered through `&.reply`, a callback that the owner of
the screen points at the program's input:

```raku
    method !csi(Str $body, Str $final) {
        my $private = $body.starts-with('?') || $body.starts-with('>');
        my $lead = $private ?? $body.substr(0, 1) !! '';
        my @p = $body.substr($lead.chars).split(';')
                     .map({ $_ eq '' ?? 0 !! +$_ });
        my $n = max(1, @p[0] // 1);        # the usual "count" parameter
        $!wrap-next = False unless $final eq 'm';
        given $final {
            when 'A' { $!row = max($!top, $!row - $n) }
            when 'B' { $!row = min($!bottom, $!row + $n) }
            when 'C' { $!col = min($!cols - 1, $!col + $n) }
            when 'D' { $!col = max(0, $!col - $n) }
            when 'E' { $!row = min($!bottom, $!row + $n); $!col = 0 }
            when 'F' { $!row = max($!top, $!row - $n); $!col = 0 }
            when 'G' { $!col = ($n - 1) min ($!cols - 1) }
            when 'd' { $!row = ($n - 1) min ($!rows - 1) }
            when 'H' | 'f' {
                $!row = (max(1, @p[0] // 1) - 1) min ($!rows - 1);
                $!col = (max(1, @p[1] // 1) - 1) min ($!cols - 1);
            }
            when 'J' { self.erase-display(@p[0] // 0) }
            when 'K' { self.erase-line(@p[0] // 0) }
            when 'X' { self!fill($!row, $!col, $!col + $n - 1) }
            when '@' { my @l := @!grid[$!row];
                       @l.splice($!col, 0, BLANK xx $n); @l.splice($!cols) }
            when 'P' { my @l := @!grid[$!row];
                       @l.splice($!col, $n); @l.append(BLANK xx $n) }
            when 'L' | 'M' {
                if $!top <= $!row <= $!bottom {
                    my $t = $!top; $!top = $!row;
                    $final eq 'L' ?? self.scroll-down($n)
                                  !! self!scroll-region-up($n);
                    $!top = $t; $!col = 0;
                }
            }
            when 'S' { self.scroll-up($n) }
            when 'T' { self.scroll-down($n) }
            when 'm' { $!pen = $!pen.apply(@p) unless $private }
            when 'r' {
                $!top    = (max(1, @p[0] // 1) - 1);
                $!bottom = ((@p[1] || $!rows) - 1) min ($!rows - 1);
                ($!row, $!col) = 0, 0;
            }
            when 'h' | 'l' { self!mode($lead, @p, $final eq 'h') }
            when 'n' {
                &!reply("\e[{$!row + 1};{$!col + 1}R") if @p[0] == 6;
            }
            when 'c' { &!reply("\e[?1;2c") unless $private }
        }
    }

    # Scrolling caused by DL never feeds the scrollback.
    method !scroll-region-up($n) {
        for ^$n {
            @!grid.splice($!top, 1);
            @!grid.splice($!bottom, 0, (self!blank-line,));
        }
    }

    method !mode($lead, @p, Bool $on) {
        return unless $lead eq '?';
        for @p {
            when 25   { $!cursor-visible = $on }
            when 1049 { $on ?? self.enter-alt !! self.leave-alt }
        }
    }

    method enter-alt {
        return if $!alt;
        @!saved = $!row, $!col, $!pen;
        @!main = @!grid; @!grid = self!blank-grid; $!alt = True;
    }
    method leave-alt {
        return unless $!alt;
        @!grid = @!main; $!alt = False;
        ($!row, $!col, $!pen) = @!saved;
    }

```

Last come erasing, and the methods that read the buffer back:
`text` like `tmux capture-pane -p`, `history` with the scrollback like
`-S -`, and `ansi-line` with SGR sequences like `-e`. `resize` cuts
or pads the lines and does not rewrap them, as xterm does. kitty, foot
and tmux rewrap lines that the program let wrap (soft wraps): that
needs one more flag per line.

```raku
    method !osc(Str $s) {
        my ($code, $text) = $s.split(';', 2);
        $!title = $text // '' if $code eq '0' | '2';
    }

    method !fill($r, $from, $to) {
        @!grid[$r][$_] = Cell.new(pen => Pen.new(bg => $!pen.bg))
            for max(0, $from) .. min($!cols - 1, $to);
    }
    method erase-line($mode) {
        given $mode {
            when 0 { self!fill($!row, $!col, $!cols - 1) }
            when 1 { self!fill($!row, 0, $!col) }
            when 2 { self!fill($!row, 0, $!cols - 1) }
        }
    }
    method erase-display($mode) {
        given $mode {
            when 0 { self.erase-line(0);
                     self!fill($_, 0, $!cols) for $!row ^.. $!rows - 1 }
            when 1 { self.erase-line(1); self!fill($_, 0, $!cols) for ^$!row }
            when 2 { self!fill($_, 0, $!cols) for ^$!rows }
            when 3 { @!scrollback = () }
        }
    }

    method reset {
        @!grid = self!blank-grid; ($!row, $!col) = 0, 0; $!pen = DEFAULT;
        $!top = 0; $!bottom = $!rows - 1; $!alt = False;
    }

    # ---- reading the buffer back -------------------------------------
    # Plain text of one grid line, without trailing blanks.
    sub text-of(@line) { @line.map(*.ch).join.trim-trailing }

    method text(--> Str)  { @!grid.map(&text-of).join("\n") }
    method line(Int $r)   { text-of(@!grid[$r]) }
    method history(--> Str) {
        (|@!scrollback, |@!grid).map(&text-of).join("\n");
    }

    # The same with escape sequences, like "tmux capture-pane -e".
    method ansi-line(Int $r --> Str) {
        my $out = ''; my $sgr = '0';
        for @!grid[$r].list -> $cell {
            if $cell.pen.sgr ne $sgr {
                $sgr = $cell.pen.sgr; $out ~= "\e[{$sgr}m";
            }
            $out ~= $cell.ch;
        }
        $sgr eq '0' ?? $out.trim-trailing !! $out ~ "\e[0m";
    }

    # ---- resizing: keep the text, cut or pad the lines ---------------
    method resize(Int $rows, Int $cols) {
        for @!grid, @!scrollback -> @lines {
            for @lines -> @l {
                @l.splice($cols) if @l > $cols;
                @l.append(BLANK xx ($cols - @l)) if @l < $cols;
            }
        }
        while @!grid > $rows {         # shrink: push lines into history
            if $!row > 0 { @!scrollback.push: @!grid.shift; $!row-- }
            else { @!grid.pop }
        }
        @!grid.push([BLANK xx $cols]) while @!grid < $rows;
        ($!rows, $!cols) = $rows, $cols;
        ($!top, $!bottom) = 0, $rows - 1;
        $!row min= $rows - 1; $!col min= $cols - 1;
    }
}
```

It is tested like any other library, without a terminal. These tests
run in a fraction of a second:

```raku
# Unit tests of the screen model: run with "prove6 t" or "raku t/vtscreen.t"
use lib $*PROGRAM.parent.parent.add('lib');
use Test;
use VTScreen;

my $s = Screen.new(rows => 5, cols => 20);
$s.feed: "hello\r\nworld\e[31m red\e[0m\r\n";
is $s.line(0), 'hello', 'text lands where it is printed';
is $s.ansi-line(1), "world\e[0;31m red\e[0m", 'colours are kept';

$s.feed: "\e[1;10HX";
is $s.line(0), 'hello    X', 'CUP moves the cursor (1-based)';

$s.feed: "\e[3;1H\e[2Kline3\r\nline4\r\nline5\r\nline6";
is $s.line(4), 'line6', 'a linefeed on the last row scrolls';
is $s.history, "hello    X\n" ~ $s.text, 'the top line went to history';

$s.feed: "\e[?1049h\e[Halt screen";
ok $s.alt, 'DECSET 1049 shows the alternate screen';
is $s.line(0), 'alt screen', 'which starts blank';
$s.feed: "\e[?1049l";
is $s.line(4), 'line6', 'and the main screen comes back';

$s.feed: "\e]0;my title\a";
is $s.title, 'my title', 'OSC 0 sets the title';

my @replies;
my $q = Screen.new(:rows(3), :cols(10), reply => { @replies.push: $_ });
$q.feed: "ab\e[6n";
is-deeply @replies, ["\e[1;3R"], 'DSR 6 is answered with the cursor';

my $r = Screen.new(rows => 5, cols => 10);
$r.feed: "top\e[5;1Hbottom\e[2;4r\e[4;1H" ~ "x\n" x 3;
is $r.line(0), 'top',    'rows above the scroll region stay';
is $r.line(4), 'bottom', 'rows below it stay too';
is $r.history, $r.text, 'a region under a header feeds no history';

my $b = Screen.new(rows => 4, cols => 10);
$b.feed: "\e[4;1Hstatus\e[1;3r\e[1;1H" ~ <a b c d e>.join("\r\n");
is $b.line(3), 'status', 'a status line under the region stays';
is $b.history.lines.head(2).join(','), 'a,b',
    'a region from the top row feeds the history';
$b.feed: "\e[2S";
is $b.history.lines.head(4).join(','), 'a,b,c,d', 'and so does CSI S';

$b.feed: "\e[?1049h\e[1;3r\e[1;1H" ~ "x\r\n" x 4 ~ "\e[?1049l";
is $b.history.lines.head(5).join(','), 'a,b,c,d,e',
    'the alternate screen feeds none';
done-testing;
```

### 18.9 Running a program on a pty

To feed the screen model, a program must run on a pty whose master we
hold. **PtyRun** opens one with `posix_openpt`, `grantpt` and
`unlockpt` (Part 7), sets its size with `TIOCSWINSZ`, and starts the
command on the slave through `setsid -c`. That makes the slave the
controlling terminal of a new session, which Raku's `Proc::Async` cannot
do by itself:

```raku
unit module PtyRun;
use NativeCall;
use TermBuf;

sub posix_openpt(int32 --> int32) is native {*}
sub grantpt(int32 --> int32)      is native {*}
sub unlockpt(int32 --> int32)     is native {*}
sub ptsname(int32 --> Str)        is native {*}
sub read(int32, Buf, size_t --> ssize_t)  is native {*}
sub write(int32, Blob, size_t --> ssize_t) is native {*}
sub close(int32 --> int32)        is native {*}

constant O_RDWR   = 2;
constant O_NOCTTY = 0o400;

# Where the last complete UTF-8 character ends. Raku's streaming
# decoder would hold back the last character (a combining mark could
# follow it), which would delay the echo of the last key typed.
sub utf8-boundary(Blob $b --> Int) {
    my $i = $b.elems;
    for 1..min(3, $b.elems) -> $k {          # look back at most 3 bytes
        my $byte = $b[$b.elems - $k];
        next if $byte +& 0xC0 == 0x80;        # continuation byte
        my $len = $byte >= 0xF0 ?? 4 !! $byte >= 0xE0 ?? 3
               !! $byte >= 0xC0 ?? 2 !! 1;
        return $len > $k ?? $b.elems - $k !! $b.elems;
    }
    $i;
}

class Pty is export {
    has Int $.master;
    has Str $.slave-name;
    has Proc::Async $.proc;
    # A preserving supplier keeps what is emitted until someone taps it.
    has Supplier $!out = Supplier::Preserving.new;

    # Open a pty pair, size it, and start @cmd on the slave side.
    method spawn(*@cmd, Int :$rows = 24, Int :$cols = 80,
                 Str :$term = 'xterm-256color') {
        my $m = posix_openpt(O_RDWR +| O_NOCTTY);
        $m >= 0 && grantpt($m) == 0 && unlockpt($m) == 0
            or die "cannot create a pty";
        my $name = ptsname($m);
        set-term-size($m, $rows, $cols);    # the size lives in the kernel

        # setsid(1) -c: new session, and make fd 0 (our slave) its
        # controlling terminal. The child sees a real tty on 0, 1 and 2.
        my $slave = open $name, :rw;
        my $proc = Proc::Async.new('setsid', '-c', |@cmd);
        $proc.bind-stdin($slave);
        $proc.bind-stdout($slave);
        $proc.bind-stderr($slave);
        my %env = %*ENV; %env<TERM> = $term;
        my $promise = $proc.start(ENV => %env);
        $slave.close;        # only the child keeps the slave open now
        my $pty = self.bless(master => $m, slave-name => $name, :$proc);
        $pty!reader($promise);
    }

    # A thread that reads the master and emits strings. read() returns
    # an error (EIO) once every slave descriptor is closed.
    method !reader($promise) {
        my $m = $!master; my $out = $!out;
        start {
            my $buf = Buf.allocate(4096);
            my $pending = Buf.new;          # an incomplete UTF-8 sequence
            loop {
                my $n = read($m, $buf, 4096);
                last if $n <= 0;
                my $bytes = $pending ~ $buf.subbuf(0, $n);
                my $cut = utf8-boundary($bytes);
                $pending = $bytes.subbuf($cut);
                $out.emit: $bytes.subbuf(0, $cut).decode('utf8-c8');
            }
            await $promise;
            $out.done;
        }
        self;
    }

    method output(--> Supply) { $!out.Supply }
    method send($s) {                    # a Str, or raw bytes as a Blob
        my $b = $s ~~ Blob ?? $s !! $s.encode;
        write($!master, $b, $b.bytes);
    }
    method resize(Int $rows, Int $cols) {
        set-term-size($!master, $rows, $cols);
    }
    method close { close($!master) }
}
```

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

```raku
unit module Render;
use VTScreen;

# What is on the real terminal, cell by cell, so that each frame
# sends only the cells that changed: what curses calls "curscr".
class Renderer is export {
    has Int $.top  = 0;       # where the pane starts on the real screen
    has Int $.left = 0;
    has @!front;              # [row][col] = "sgr|char" last drawn
    has Int $.sent is rw = 0; # bytes written, to watch the savings

    method invalidate { @!front = () }

    method frame(Screen $s --> Str) {
        my $out = '';
        my $pen = '';
        for ^$s.rows -> $r {
            my @line := $s.grid[$r];
            my $cursor-ok = False;     # is the real cursor where we write?
            for ^$s.cols -> $c {
                my $cell = @line[$c];
                my $key = $cell.pen.sgr ~ '|' ~ $cell.ch;
                if (@!front[$r][$c] // '') eq $key {
                    $cursor-ok = False; next;
                }
                @!front[$r][$c] = $key;
                $out ~= "\e[{$!top + $r + 1};{$!left + $c + 1}H"
                    unless $cursor-ok;
                if $cell.pen.sgr ne $pen {
                    $pen = $cell.pen.sgr; $out ~= "\e[{$pen}m";
                }
                $out ~= $cell.ch;
                $cursor-ok = True;
            }
        }
        $out ~= "\e[0m" if $pen && $pen ne '0';
        # finally put the cursor where the program left it
        $out ~= "\e[{$!top + $s.row + 1};{$!left + $s.col + 1}H";
        $out ~= $s.cursor-visible ?? "\e[?25h" !! "\e[?25l";
        $!sent += $out.encode.bytes;
        $out;
    }
}
```

It moves the cursor only when the next cell to draw is not where the
cursor already is, and sends SGR only when the pen changes. A key typed
at a shell prompt changes one or two cells, so the frame is a cursor
move and a character or two, where a full redraw is several kilobytes.
`$.sent` counts the bytes so that the saving can be checked.

### 18.11 A one-pane multiplexer

The pieces make a small tmux: a program on a pty, a screen model fed
by its output, a renderer that draws the model in a frame, and keys
from the user passed to the program:

```raku
#!/usr/bin/env raku
# mux.raku: run a command in a framed pane, like a one-pane tmux.
#   Ctrl-] c   save the pane's text to pane.txt (our "capture-pane")
#   Ctrl-] q   quit
use lib $*PROGRAM.parent.add('lib');
use TermBuf; use VTScreen; use PtyRun; use Render;

sub MAIN(*@cmd) {
    @cmd ||= %*ENV<SHELL> // 'sh';
    my $size = term-size(1);
    my ($rows, $cols) = $size.rows - 3, $size.cols - 2;  # frame + status

    my $screen = Screen.new(:$rows, :$cols);
    my $pty    = PtyRun::Pty.spawn(|@cmd, :$rows, :$cols);
    my $render = Renderer.new(top => 1, left => 1);
    $screen.reply = { $pty.send($_) };          # answer CSI 6n etc.

    sub frame-and-status($msg = '') {
        my $h = '─' x $cols;
        out "\e[H\e[2J", "┌$h┐";
        out goto($_ + 2, 1), '│', goto($_ + 2, $cols + 2), '│' for ^$rows;
        out goto($rows + 2, 1), "└$h┘";
        out goto($rows + 3, 1), "\e[7m mux: {@cmd} {$msg} \e[0m\e[K";
        $render.invalidate;
    }

    out "\e[?1049h";                            # our own alternate screen
    with-raw {
        frame-and-status;
        my $dirty = True;
        my $prefix = False;
        my $keys = Supplier.new;                 # a thread reads the keyboard
        start { loop { my $b = read-some(); $keys.emit($b) if $b } }
        react {
            whenever $pty.output -> $s { $screen.feed($s); $dirty = True }
            whenever $pty.output.Promise { done }          # child exited
            whenever Supply.interval(1/30) {               # at most 30 fps
                if $dirty {
                    out $render.frame($screen);
                    $dirty = False;
                }
            }
            whenever signal(SIGWINCH) {
                my $sz = term-size(1);
                ($rows, $cols) = $sz.rows - 3, $sz.cols - 2;
                $screen.resize($rows, $cols);
                $pty.resize($rows, $cols);     # the child gets SIGWINCH
                frame-and-status; $dirty = True;
            }
            whenever $keys.Supply -> $bytes {
                my $pass = Buf.new;      # for the child, in one write
                for $bytes.list -> $b {
                    if $prefix {
                        $prefix = False;
                        given $b.chr {
                            when 'q' { done }
                            when 'c' {
                                spurt 'pane.txt', $screen.history ~ "\n";
                                frame-and-status('(saved pane.txt)');
                                $dirty = True;
                            }
                        }
                    }
                    elsif $b == 0x1d { $prefix = True }   # Ctrl-]
                    else { $pass.push: $b }
                }
                # one write: a UTF-8 character split over two writes
                # can confuse the line editor on the other side
                $pty.send($pass) if $pass;
            }
        }
    }
    out "\e[?1049l";
    note "sent {$render.sent} bytes to the terminal";
    exit;
}
```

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

```raku
#!/usr/bin/env raku
# Test a full-screen program by reading our own copy of its screen:
# the way expect, pexpect and TUI test frameworks work.
use lib $*PROGRAM.parent.add('lib');
use PtyRun; use VTScreen; use Test;

my $file = $*TMPDIR.add('demo.txt'); $file.unlink;
my $screen = Screen.new(rows => 10, cols => 40);
my $pty = PtyRun::Pty.spawn('vim', '-u', 'NONE', '-N', ~$file,
                            :rows(10), :cols(40));
$screen.reply = { $pty.send($_) };
my $done = Promise.new;
$pty.output.tap: { $screen.feed($_) }, done => { $done.keep };

# Wait until the screen matches, or give up.
sub screen-shows(Regex $rx, Real :$timeout = 5) {
    my $end = now + $timeout;
    until $screen.text ~~ $rx { return False if now > $end; sleep 0.05 }
    True;
}

ok screen-shows(/ '~' /), 'vim draws its empty-line tildes';
ok $screen.alt, 'and uses the alternate screen';
$pty.send("ihello from a pty\e");
ok screen-shows(/ 'hello from a pty' /), 'typed text appears';
is $screen.line(0), 'hello from a pty', 'on the first line';
$pty.send(":wq\r");
await Promise.anyof($done, Promise.in(5));
ok !$screen.alt, 'back on the main screen after :wq';
is $file.slurp, "hello from a pty\n", 'the file was written';
done-testing;
```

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

```raku
#!/usr/bin/env raku
# Drive a program inside tmux from outside: start it, type into it,
# wait for text to appear, and read the pane's buffer.
my @tmux = 'tmux', '-L', 'tutorial';            # a private tmux server
'pane.log'.IO.unlink;                           # from an earlier run

sub tmux(*@args) { run(|@tmux, |@args, :out).out.slurp(:close) }

sub capture(Str $pane, Bool :$ansi, Int :$history = 0 --> Str) {
    tmux 'capture-pane', '-p', '-t', $pane,
         |('-e' if $ansi),                       # keep colours as SGR
         |('-S', -$history if $history);         # include scrollback
}

sub wait-for(Str $pane, Regex $rx, Real :$timeout = 5 --> Bool) {
    my $end = now + $timeout;
    while now < $end {
        return True if capture($pane) ~~ $rx;
        sleep 0.1;
    }
    False;
}

tmux 'new-session', '-d', '-s', 'demo', '-x', '60', '-y', '12', 'bash --norc';
wait-for 'demo', / '$' /;
tmux 'send-keys', '-t', 'demo',
     'seq 1 30; printf "\e[31mred\e[0m\n"', 'Enter';
wait-for 'demo', / red /;

say "== visible screen ==";        print capture('demo');
say "== with colours ==";
say capture('demo', :ansi).lines.grep(/red/).head.raku;
say "== with 20 lines of history ==";
say capture('demo', :history(20)).lines.head(3);

# pipe-pane: everything the pane prints from now on also goes to a file
tmux 'pipe-pane', '-t', 'demo', 'cat >> pane.log';
tmux 'send-keys', '-t', 'demo', 'echo logged', 'Enter';
wait-for 'demo', / ^^ logged /;
tmux 'kill-server';
say "== pane.log ==";              say 'pane.log'.IO.slurp.raku;
```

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

```raku
#!/usr/bin/env raku
# The tmux driver again, with tuios. Differences: windows are named,
# the daemon waits for us (no polling), and text goes in verbatim.
# Written for tuios 0.13.2: set TUIOS to the binary to use another.
my @tuios = %*ENV<TUIOS> // 'tuios', '--server', 'tutorial';
my $s = 'demo';

sub tuios(*@args) {
    my $p = run |@tuios, |@args, :out, :err;
    $p.out.slurp(:close);
}
sub capture(*@flags) { tuios 'capture-pane', '-s', $s, '-w', 'sh', |@flags }

tuios 'new', $s, '--detach';
tuios 'new-window', '-s', $s, 'sh', '--no-focus', '--', 'bash', '--norc';
tuios 'wait-for', 'window-output', '-s', $s, '-w', 'sh',
      '--pattern', '\$', '--timeout', '5000';
tuios 'send-text', '-s', $s, '-w', 'sh',
      "seq 1 30; printf '\\e[31mred\\e[0m\\n'\n";
tuios 'wait-for', 'window-output', '-s', $s, '-w', 'sh',
      '--pattern', '(?m)^red', '--timeout', '5000';

say "== visible screen ==";
print capture '--trim';
say "== with colours ==";
say capture('--ansi').lines.grep(/red/).head.raku;
say "== whole history, first lines ==";
say capture('--scrollback', '--lines', '0').lines.head(3);
tuios 'kill-session', $s;          # else the daemon saves it
tuios 'kill-server';
```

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

```raku
unit module Tuios;
use JSON::Fast;

# The socket of a tuios daemon: the default one, or a named one
# started with "tuios --server NAME".
sub socket-path(Str $server? --> IO::Path) is export {
    my $run = (%*ENV<XDG_RUNTIME_DIR> // "/run/user/{+$*USER}").IO;
    $server ?? $run.add("tuios/servers/$server/tuios.sock")
            !! $run.add('tuios/tuios.sock');
}

# One connection to the daemon. The protocol is one JSON object per
# line each way; replies carry the id of their request, so several
# requests can be in flight on one connection.
class Connection is export {
    has Proc::Async $.sock;           # socat, holding the socket for us
    has Int $!next-id = 0;
    has %!waiting;                    # id => Vow of the reply's Promise
    has %!verb;                       # id => verb, to spot stream-pane
    # The reader runs on another thread than the callers. A Raku hash
    # must not be changed by two threads at once, so both take this lock.
    has Lock $!lock = Lock.new;
    has Supplier $!events = Supplier.new;
    # Frames arrive right behind the stream-pane reply, often before
    # the caller has tapped .frames: a preserving Supplier keeps them.
    has Supplier $!frames = Supplier::Preserving.new;
    has Buf $!buf = Buf.new;
    has Bool $!binary = False;        # after stream-pane: binary frames

    method connect(Str :$server --> Connection) {
        my $sock = Proc::Async.new(:w, 'socat', '-',
                                   'UNIX-CONNECT:' ~ socket-path($server));
        my $c = self.bless(:$sock);
        $c!read;
        $sock.start;
        $c.call('hello', client => 'raku-tutorial', protocol => 1);
        $c;
    }

    # Bytes arrive in pieces of any size: keep what is not yet a full
    # line (or frame) in $!buf for the next piece.
    method !read {
        $!sock.stdout(:bin).tap: -> $bytes {
            $!buf.append: $bytes;
            loop {
                if $!binary {
                    last if $!buf.elems < 5;
                    my $len = $!buf.read-uint32(1, BigEndian);
                    last if $!buf.elems < 5 + $len;
                    $!frames.emit: (chr($!buf[0]), $!buf.subbuf(5, $len));
                    $!buf = $!buf.subbuf(5 + $len);
                }
                else {
                    my $nl = (^$!buf.elems).first({ $!buf[$_] == 10 });
                    last without $nl;
                    my $line = $!buf.subbuf(0, $nl).decode;
                    $!buf = $!buf.subbuf($nl + 1);
                    self!message(from-json $line);
                }
            }
        }, done => { $!events.done; $!frames.done };
    }

    method !message(%m) {
        my ($vow, $verb) = $!lock.protect: {
            %m<id>.defined
                ?? (%!waiting{%m<id>}:delete, %!verb{%m<id>}:delete)
                !! (Nil, Nil)
        };
        if $vow {
            # the reply to stream-pane is the last line: frames follow
            $!binary = True if $verb eq 'stream-pane' and not %m<error>;
            %m<error> ?? $vow.break(%m<error>) !! $vow.keep(%m<result>);
        }
        else { $!events.emit(%m) }    # a line with no request: an event
    }

    # Send a request; the Promise is kept with the result, or broken
    # with the error object ({code, message, hint}).
    method request(Str $verb, *%params --> Promise) {
        my $id = $!lock.protect: { ++$!next-id };
        my $p = Promise.new;
        $!lock.protect: { %!waiting{$id} = $p.vow; %!verb{$id} = $verb };
        $!sock.print: to-json({ :$id, :$verb, :%params }, :!pretty) ~ "\n";
        $p;
    }
    method call(Str $verb, *%params) { await self.request($verb, |%params) }

    method events(--> Supply) { $!events.Supply }
    method frames(--> Supply) { $!frames.Supply }

    # Send a frame on a stream-pane connection: I (input) or L (lease).
    method send-frame(Str $type, Blob $payload) {
        my $head = Buf.new($type.ord);
        $head.write-uint32(1, $payload.elems, BigEndian);
        $!sock.write: $head ~ $payload;
    }
    method close { $!sock.close-stdin }
}
```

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

```raku
#!/usr/bin/env raku
# Drive tuios through its own protocol instead of its command line:
# every answer is structured data, and errors carry a stable code.
use lib $*PROGRAM.parent.add('lib');
use Tuios;

sub MAIN(Str :$server = 'tutorial') {
    my $t = Connection.connect(:$server);
    try $t.call('kill-session', session => 'demo');   # a leftover
    $t.call('new-session', name => 'demo');
    my $w = $t.call('new-window', session => 'demo', name => 'sh',
                    :!focus, cwd => ~$*CWD);
    say "window {$w<window_id> // $w<id> // $w.raku}";

    # run: type a command at the prompt and wait for the shell's
    # OSC 133 mark that says it finished. We get its exit code.
    $t.call('wait-for', condition => 'window-output', session => 'demo',
            window => 'sh', pattern => '❯|\$', timeout => 5000);
    for 'ls /nonexistent', 'printf "\e[1;32mgreen\e[0m and a very long '
        ~ 'line that the pane must wrap because it is wider than eighty '
        ~ 'columns\n"' -> $cmd {
        my $r = $t.call('run', session => 'demo', window => 'sh',
                        command => $cmd, timeout => 5000);
        say "exit {$r<exit_code>}, {$r<duration_ms>} ms: ",
            $r<output>.lines.head;
    }

    # capture-pane, with and without unwrapping and styles
    my %where = session => 'demo', window => 'sh', :trim;
    my $plain = $t.call('capture-pane', |%where)<content>;
    my $joined = $t.call('capture-pane', |%where, :unwrap)<content>;
    my $styled = $t.call('capture-pane', |%where, :styled)<content>;
    say "rows on screen: {$plain.lines.elems}, ",
        "lines unwrapped: {$joined.lines.elems}";
    my $green = $styled.lines.first(/ ^ \e '[' <[\d;]>+ 'mgreen' /);
    say 'styled: ', $green.raku.substr(0, 40);

    # errors are data too
    try { $t.call('capture-pane', session => 'demo', window => 'nope') }
    say "error code: {$!.payload<code>}" if $!;

    $t.call('kill-session', session => 'demo');
    $t.close;
}
```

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

```raku
#!/usr/bin/env raku
# Print what happens in a tuios session as it happens: commands that
# start and finish (from the shells' OSC 133 marks), full-screen
# programs that switch to the alternate screen, windows that open.
use lib $*PROGRAM.parent.add('lib');
use Tuios;

sub MAIN(Str :$server = 'tutorial', Str :$session = 'demo', Real :$for) {
    my $t = Connection.connect(:$server);
    $t.call('subscribe', :$session, types => <
        window-created window-closed window-exit window-retitled
        command-started command-finished mode-changed >);
    my %name;                                 # window id => short name
    react {
        whenever $t.events -> %e {
            my $id = %e<window> // '?';
            my $w  = %name{$id} //= $id.substr(0, 8);
            my $when = DateTime.new(%e<time> / 1e9).local.hh-mm-ss;
            given %e<type> {
                when 'command-started'  { say "$when $w \$ %e<cmdline>" }
                when 'command-finished' {
                    say "$when $w   exit %e<exit_code> in %e<duration_ms> ms";
                }
                when 'mode-changed' {
                    say "$when $w   %e<mode> {%e<enabled> ?? 'on' !! 'off'}";
                }
                default { say "$when $w   $_" }
            }
        }
        whenever Promise.in($for || Inf) { done }    # --for=SECONDS
    }
}
```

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

```raku
#!/usr/bin/env raku
# Mirror one tuios pane into our own emulator (VTScreen) from its raw
# byte stream, type into it, then compare our screen with what tuios
# says the pane shows. Any difference is a bug in one of the two.
use lib $*PROGRAM.parent.add('lib');
use Tuios;
use VTScreen;

sub MAIN(Str :$server = 'tutorial', Str :$session = 'demo',
         Str :$window = 'sh', Str :$type = "echo mirrored\r") {
    my $t = Connection.connect(:$server);          # for stream-pane
    my $r = $t.call('stream-pane', :$session, :$window);
    note "stream from seq $r<seq>, $r<cols>x$r<rows>, mode $r<mode>";

    my Screen $s;
    # Output frames cut the byte stream anywhere, even inside a UTF-8
    # character: a streaming decoder keeps the unfinished bytes.
    my $utf8 = Encoding::Registry.find('utf-8').decoder;
    sub write(Blob $b) {
        $utf8.add-bytes($b);
        $s.feed($utf8.consume-available-chars);
    }
    my $seq;
    react {
        whenever $t.frames -> ($type, $p) {
            given $type {
                when 'S' {                          # reset and repaint
                    $seq = $p.read-uint64(0, BigEndian);
                    $s = Screen.new(cols => $p.read-uint16(8, BigEndian),
                                    rows => $p.read-uint16(10, BigEndian));
                    write $p.subbuf(12);
                }
                when 'O' { $seq = $p.read-uint64(0, BigEndian);
                           write $p.subbuf(8) }
                when 'R' { $s.resize($p.read-uint16(10, BigEndian),
                                     $p.read-uint16(8, BigEndian)) }
                when 'E' { note "refused: ", $p.decode }
                when 'X' { note "ended: ", $p.decode; done }
                default  { }                        # a newer frame type
            }
        }
        whenever Promise.in(0.5) {                  # after the snapshot
            $t.send-frame('I', $type.encode);       # type, as keys
        }
        whenever Promise.in(2) { done }
    }
    $t.close;

    # What does tuios itself say is on the screen?
    my $c = Connection.connect(:$server);
    my @theirs = $c.call('capture-pane', :$session, :$window)<content>
                   .lines;
    $c.close;
    my @ours = $s.text.lines;
    say "ours after seq $seq:";
    say "  │$_" for @ours.grep(*.chars).tail(4);
    my @diff = (^max(@ours, @theirs)).grep: {
        (@ours[$_] // '').trim-trailing ne (@theirs[$_] // '').trim-trailing
    };
    say @diff ?? "{+@diff} lines differ, first at row {@diff[0]}:\n"
                   ~ "  ours:   {@ours[@diff[0]].raku}\n"
                   ~ "  theirs: {@theirs[@diff[0]].raku}"
              !! "identical: {+@theirs} rows";
}
```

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

```raku
#!/usr/bin/env raku
# Convert a util-linux "script" recording (its output log plus its
# timing file) into an asciicast v2 that asciinema can play.
#   script -q -m advanced --log-timing=t.tm --log-out=t.log -c CMD
#   raku script2cast.raku t.tm t.log > t.cast
# The timing file is "classic" (DELAY BYTES on each line) or
# "advanced" (TYPE DELAY ...): O output, I input, S signal, H header.
use JSON::Fast;

sub MAIN(Str $timing, Str $log) {
    my $out = $log.IO.slurp(:bin);
    # The log opens with a "Script started on ..." line that the
    # timing file does not count: start after its newline.
    my $pos = 0;
    if $out.subbuf(0, 15).decode('latin-1') eq 'Script started ' {
        $pos++ until $out[$pos] == 10;
        $pos++;
    }
    my ($cols, $rows) = 80, 24;
    my %env = TERM => 'xterm-256color';
    my @ev;
    my $clock = 0;
    sub at { $clock.round(0.000001) }
    for $timing.IO.lines -> $line {
        my @f = $line.words;
        @f.unshift('O') unless @f[0] ~~ /^ <[OISH]> $/;   # classic
        my ($type, $delay, $arg, *@rest) = @f;
        $clock += $delay;
        given $type {
            when 'O' {
                my $bytes = $out.subbuf($pos, +$arg);
                $pos += $arg;
                # utf8-c8 keeps bytes that are not valid UTF-8
                @ev.push: [at, 'o', $bytes.decode('utf8-c8')];
            }
            when 'H' {
                given $arg {
                    when 'COLUMNS'       { $cols = +@rest[0] }
                    when 'LINES'         { $rows = +@rest[0] }
                    when 'TERM' | 'SHELL' { %env{$arg} = @rest[0] }
                }
            }
            when 'S' {                    # S DELAY SIGWINCH ROWS=r COLS=c
                if $arg eq 'SIGWINCH' and "@rest[]" ~~
                        / 'ROWS=' (\d+) .* 'COLS=' (\d+) / {
                    @ev.push: [at, 'r', "$1x$0"];
                }
            }
            # 'I' bytes are in the input log; a cast keeps output only
        }
    }
    say to-json({ version => 2, width => $cols, height => $rows, :%env },
                :!pretty);
    say to-json($_, :!pretty) for @ev;
}
```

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

```raku
#!/usr/bin/env raku
# Record a session as an asciicast v2 file, while showing it live.
#   raku record.raku out.cast [command...]
use lib $*PROGRAM.parent.add('lib');
use TermBuf; use PtyRun; use JSON::Fast;

sub MAIN(Str $cast, *@cmd) {
    @cmd ||= %*ENV<SHELL> // 'sh';
    my $ws  = term-size(1);
    my $pty = PtyRun::Pty.spawn(|@cmd, rows => $ws.rows, cols => $ws.cols);
    my $fh  = open $cast, :w;
    my $t0  = now;
    sub event($type, $data) {               # one line: [time, type, data]
        $fh.say: to-json([(now - $t0).round(0.000001), $type, $data],
                         :!pretty);
    }
    # line 1: a header; then one JSON array per event
    $fh.say: to-json({ version => 2, width => $ws.cols,
                       height => $ws.rows, timestamp => time,
                       env => { TERM => 'xterm-256color' } }, :!pretty);
    my $keys = Supplier.new;
    with-raw {
        start { loop { my $b = read-some(); $keys.emit($b) if $b } }
        react {
            whenever $pty.output -> $s {
                out $s;                                     # show it live
                event 'o', $s;
            }
            whenever $keys.Supply -> $b { $pty.send($b) }
            whenever signal(SIGWINCH) {
                my $w = term-size(1);
                $pty.resize($w.rows, $w.cols);
                event 'r', "{$w.cols}x{$w.rows}";
            }
        }
    }
    $fh.close;
    exit;
}
```

The program does what `asciinema rec` does, in 39 lines. It shows the
output and writes it, sends keys to the pty, and on `SIGWINCH` resizes
the pty and writes an `r` event. A recording of a full-screen program
holds every byte of its output: escape sequences included. That is
why these files are small and why a player needs a terminal, or a
terminal model, to show them.

The player:

```raku
#!/usr/bin/env raku
# Replay an asciicast (v2 or v3), print its markers, or with
# --at=SECONDS print the screen as it was at that moment, computed by
# our screen model instead of a terminal.
use lib $*PROGRAM.parent.add('lib');
use VTScreen; use JSON::Fast;
my %*SUB-MAIN-OPTS = :named-anywhere;     # allow options after the file

# Read a cast into a header (cols, rows) and events with absolute
# times. v2 stores the time since the start; v3 the time since the
# event before, and puts the size under "term".
sub read-cast(IO() $f) {
    my ($head, @lines) = $f.lines;
    my %h = from-json $head;
    my $v3 = %h<version> == 3;
    my ($cols, $rows) = $v3 ?? %h<term><cols rows> !! %h<width height>;
    my $clock = 0;
    my @ev = @lines.grep(/^ '['/).map: {     # v3 allows "#" comments
        my ($t, $type, $data) = from-json($_).list;
        $clock = $v3 ?? $clock + $t !! $t;
        (+$clock, $type, $data);   # +: the value, not the variable
    };
    %( :$cols, :$rows, :@ev );
}

sub MAIN(Str $cast, Real :$at, Real :$speed = 1, Bool :$marks) {
    my %c = read-cast($cast);
    if $marks {                               # "m" events: markers
        printf "%8.3f  %s\n", .[0], .[2] for %c<ev>.grep(*[1] eq 'm');
        return;
    }
    if $at.defined {
        my $s = Screen.new(rows => %c<rows>, cols => %c<cols>);
        for %c<ev>.list -> ($t, $type, $data) {
            last if $t > $at;
            if $type eq 'o' { $s.feed($data) }
            elsif $type eq 'r' {
                my ($c, $r) = $data.split('x');
                $s.resize(+$r, +$c);
            }
        }
        say $s.text;
        return;
    }
    my $start = now;
    for %c<ev>.list -> ($t, $type, $data) {
        if $type eq 'x' { note "\n[exit status $data]"; last }
        next unless $type eq 'o';
        my $wait = $t / $speed - (now - $start);
        sleep $wait if $wait > 0;
        print $data; $*OUT.flush;
    }
}
```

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

```raku
#!/usr/bin/env raku
# Read the screen of a Linux virtual console from /dev/vcsaN.
# Needs read access to the device (root, or the tty group on some
# systems). Format: rows, cols, cursor x, cursor y, then one
# (glyph, attribute) byte pair per cell.
my %*SUB-MAIN-OPTS = :named-anywhere;
sub MAIN(Str $dev = '/dev/vcsa1', Bool :$colour) {
    my $b = $dev.IO.slurp(:bin);
    my ($rows, $cols, $x, $y) = $b[^4];
    say "console {$cols}x{$rows}, cursor at column {$x + 1}, row {$y + 1}";
    my constant ANSI = <0 4 2 6 1 5 3 7>;   # VGA colour order to ANSI
    for ^$rows -> $r {
        my $line = '';
        for ^$cols -> $c {
            my $i = 4 + 2 * ($r * $cols + $c);
            my ($glyph, $attr) = $b[$i, $i + 1];
            # The glyph is a font position, not a character. With the
            # usual fonts the ASCII range is the same; /dev/vcsuN gives
            # Unicode code points instead (but no attributes).
            my $ch = $glyph >= 0x20 && $glyph < 0x7f ?? $glyph.chr !! ' ';
            $line ~= $colour
                ?? "\e[3{ANSI[$attr +& 7]};4{ANSI[($attr +> 4) +& 7]}m$ch"
                !! $ch;
        }
        say $colour ?? $line ~ "\e[0m" !! $line.trim-trailing;
    }
}
```

The four bytes of the header come first: rows, columns, then the
cursor's column and row, counted from 0. Each cell is then two bytes.
The attribute byte uses the order of VGA colours (blue = 1, red = 4),
where ANSI uses red = 1, blue = 4. `ANSI` maps one to the other.

To try it without a console, this program writes a file in the same
format:

```raku
#!/usr/bin/env raku
# Write a small /dev/vcsa-style file, to try vcsa.raku without root:
# 3 rows of 10 columns, cursor at column 3 of row 2, grey on blue.
my @rows = 'hello', 'world', '';
my $b = Buf.new(3, 10, 2, 1);           # rows, cols, cursor x, cursor y
for @rows -> $text {
    $b.push: |(.ord, 0x17) for $text.fmt('%-10s').comb;
}
spurt 'fake.vcsa', $b;
```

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
tuios on real ptys and sends its output to a browser, over
WebTransport or a WebSocket, to xterm.js. Its panes run real
programs, but it needs a machine that keeps it running. Exposed
beyond localhost it also needs TLS (`--auto-tls`, or `--cert` and
`--key`) and a password (`--random-password`, `--password-file` or
`TUIOS_WEB_PASSWORD`): on a LAN address it refuses to start without
both unless told `--insecure` and `--no-auth`. A static host such as
GitHub Pages cannot run it.

Only `tuios-wasm` runs in the tab alone, and a static host is all it
needs. `cmd/tuios-wasm/build.sh out/` writes plain files into `out/`:

- `tuios.wasm.br` and `tuios.wasm.gz`, the program compressed (raw,
  it is over 25 MiB, Cloudflare's limit for one file);
- `wasm_exec.js`, Go's loader;
- `webterm.js` and its CSS, sip's bundle of xterm.js;
- the fonts, JetBrains Mono cut down to the glyphs tuios draws;
- `lessons.json`, `manifest.json` and `index.html`.

A server that sets `Content-Encoding` answers a request for
`tuios.wasm` with one of the compressed files. GitHub Pages cannot,
so the page finds no `tuios.wasm`, fetches `tuios.wasm.gz` and
unpacks it itself with a `DecompressionStream`. That is how
GitHub Pages can serve tuios-wasm the way it serves mrak's demo site
(below).

The price is the panes. They run no real program, only webshell's
toy shell and its table of Go commands (`ls`, `cd`, `help` and the
rest). Part 19 adds to that table one command that is a real
language.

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

```
// Ask mutsu's browser build what a Raku program can reach without a
// kernel: files, standard input, processes, the clock, the environment.
//   node mutsu-probe.mjs DIR    (DIR holds mutsu.js and mutsu_bg.wasm,
//                                as wasm-pack writes them)
import fs from 'node:fs';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const dir = path.resolve(process.argv[2] ?? '.');
const m = await import(pathToFileURL(path.join(dir, 'mutsu.js')));
await m.default({ module_or_path: fs.readFileSync(path.join(dir, 'mutsu_bg.wasm')) });

const probes = {
  output: 'print "a"; note "to stderr"; say "b"',
  write: 'spurt "/tmp/x.txt", "hi"',
  read: 'say "/etc/hostname".IO.slurp',
  dir: 'say dir(".")',
  stdin: 'say $*IN.get // "no line"',
  prompt: 'say prompt("name? ")',
  run: 'say run("ls", :out).out.slurp.chars',
  shell: 'shell "ls"',
  sleep: 'sleep 3; say "slept"',
  env: 'say %*ENV<HOME> // "no HOME"',
  tty: 'say $*OUT.t',
  cwd: 'say $*CWD',
};
for (const [name, code] of Object.entries(probes)) {
  const t = Date.now();
  let out;
  try { out = m.evaluate(code); } catch (e) { out = 'trap: ' + e; }
  console.log(`${name.padEnd(7)} ${String(Date.now() - t).padStart(5)} ms  ${JSON.stringify(out)}`);
}
```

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

Part 19 asks what can be built from the two: mrak, rak on mutsu, in
a browser tab, served from a static folder or from a server.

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
**irak**, rak's REPL. The question running through the part is how
much of irak a page can be.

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

# Part 20. Timeline

Dates marked † were not checked against a source (see the introduction).

| Year | Event |
|------|-------|
| 1870s | Baudot code |
| 1906 | Morkrum Co. |
| 1928 | Teletype name |
| 1930 | AT&T buys it |
| 1960 | Bemer: ESC |
| 1960 | RS-232 † |
| 1963 | ASCII |
| 1963 | Model 33 † |
| 1967 | ASCII lower case |
| 1968 | Model 37 |
| 1969 | Unix, PDP-7 |
| 1969 | Datapoint 3300 |
| 1970 | VT05 |
| 1971 | Unix 1st Ed. |
| 1971 | ECMA-35 † |
| 1975 | VT52 |
| 1976 | ECMA-48 |
| 1976 | ADM-3A |
| 1978 | 1BSD, ttycap |
| 1978 | VT100 |
| 1979 | V7 ioctl |
| 1979 | termcap (2BSD) |
| 1979 | ANSI X3.64 |
| 1980 | curses, Rogue |
| 1981 | 4.1BSD jobs |
| 1981 | termio † |
| 1981 | VT125 ReGIS |
| 1981 | IBM PC |
| 1982 | terminfo paper |
| 1983 | 4.2BSD ptys |
| 1983 | VT220 |
| 1984 | SVR2 terminfo |
| 1984 | xterm |
| 1986 | 4.3BSD WINSZ |
| 1986 | SVR3 STREAMS |
| 1987 | screen |
| 1987 | X11 |
| 1988 | POSIX termios |
| 1989 | SVR4 ptmx † |
| 1991 | Linux |
| 1991 | ECMA-48 ed. 5 |
| 1992 | UTF-8 |
| 1993 | ncurses 1.8.1 |
| 1994 | VT520 |
| 1995 | SSH † |
| 1996 | Dickey: xterm |
| 1997 | Unix98 ptys |
| 1998 | Linux devpts |
| 1999 | 256 colours |
| 2000 | ttyrec † |
| 2002 | bracketed paste |
| 2007 | tmux |
| 2011 | reptyr |
| 2011 | asciinema |
| 2012 | SGR mouse |
| 2014 | Nerd Fonts † |
| 2017 | OSC 8 links |
| 2017 | Alacritty |
| 2017 | OpenBSD: no TIOCSTI |
| 2018 | ConPTY |
| 2018 | /dev/vcsu † |
| 2019 | Win. Terminal † |
| 2020 | script -m advanced † |
| 2021 | kitty keys |
| 2022 | VHS † |
| 2023 | Linux 6.2 TIOCSTI |
| 2024 | tcgetwinsize |
| 2024 | Ghostty 1.0 † |
| 2025 | asciicast v3 † |
| 2025 | tuios |
| 2026 | raku++, mutsu |

# Part 21. Sources

The numbers are those used in square brackets in the text. Usenet and
TUHS mailing-list posts are first-hand recollections by people who were
there, which is valuable but not infallible. Wikipedia is cited where it
summarised a fact consistently with other sources.

1. Dennis Ritchie's archive, *UNIX Programmer's Manual, First Edition*,
   3 November 1971.
   <https://www.nokia.com/bell-labs/about/dennis-m-ritchie/1stEdman.html>
2. *UNIX Programmer's Manual, Sixth Edition*, `stty(I)` and `stty(II)`;
   1972 `stty` page.
   <https://typewritten.org/Manual/Bell/UNIX/V6/manI/stty.html>
3. *UNIX Programmer's Manual, Seventh Edition*, `tty(4)`.
   <https://typewritten.org/Manual/Bell/UNIX/V7/man4/tty.html>
4. TUHS mailing list, September 2017, thread "Sockets and the true UNIX"
   (Chet Ramey, Chris Torek, Clem Cole and others on job control).
   <https://www.tuhs.org/pipermail/tuhs/2017-September/012523.html> ;
   Wikipedia, "Job control (Unix)".
5. TUHS mailing list, August 2025, "pseudo tty history" (Warner Losh,
   Tom Lyon, Clem Cole; RFC 89).
   <https://www.tuhs.org/pipermail/tuhs/2025-August/032395.html>
6. Usenet comp.unix.wizards, December 1988 (Guy Harris), and
   comp.unix.questions, October 1990 (Doug Gwyn), on TIOCGWINSZ.
   <https://www.tuhs.org/Usenet/comp.unix.wizards/1988-December/030626.html>
   <https://www.tuhs.org/Usenet/comp.unix.questions/1990-October/007193.html>
7. Mark Horton, "The New Curses and Terminfo Package", USENIX Summer
   1982 Conference, Boston; Horton on Usenet, comp.unix.wizards,
   September 1988; Wikipedia, "Terminfo".
   <https://www.tuhs.org/Usenet/comp.unix.wizards/1988-September/025487.html>
8. Thomas E. Dickey, *NCURSES — Frequently Asked Questions*, and the
   ncurses `NEWS` file; Linux Journal, "ncurses: Portable Screen-Handling
   for Linux"; TUHS, May 2024.
   <https://invisible-island.net/ncurses/ncurses.faq.html>
9. Thomas E. Dickey, *XTerm — Frequently Asked Questions*.
   <https://invisible-island.net/xterm/xterm.faq.html>
10. vt100.net, "Meet the Family" (history of DEC video terminals).
    <https://vt100.net/dec/vt_history>
11. Wikipedia, "VT100"; Columbia University Computing History, "VT100".
    <https://en.wikipedia.org/wiki/VT100>
12. Ecma International, *Standard ECMA-48, Control Functions for Coded
    Character Sets*, 5th edition, June 1991, and the ECMA-48 archive page;
    Wikipedia, "ANSI escape code".
    <https://ecma-international.org/publications-and-standards/standards/ecma-48/>
13. NIST, *FIPS PUB 86, Additional Controls for Use with ASCII*.
    <https://nvlpubs.nist.gov/nistpubs/Legacy/FIPS/fipspub86.pdf>
14. Wikipedia, "Teletype Model 33" and "Teletype Model 37"; Columbia
    University Computing History, "Teletype"; TUHS, July 2025,
    "Teletypes used for early Unix".
    <https://en.wikipedia.org/wiki/Teletype_Model_33>
15. Wikipedia, "Teletype Corporation"; Time magazine, 1930.
    <https://en.wikipedia.org/wiki/Teletype_Corporation>
16. Encyclopaedia Britannica, "ASCII"; IEEE Computer Society, "Robert W.
    Bemer"; Yannis Haralambous, *Fonts & Encodings* (O'Reilly), 1.2.
    <https://history.computer.org/pioneers/bemer.html>
17. Wikipedia, "ADM-3A".
    <https://en.wikipedia.org/wiki/ADM-3A>
18. Computer History Museum, Datapoint 3300 brochure (1969) and catalogue
    entry; Wikipedia, "Datapoint 3300".
    <https://www.computerhistory.org/collections/catalog/102646159>
19. 2BSD `termcap(5)` and 1BSD `ttycap` manual pages; TUHS, May 2026,
    "the history of termcap"; Wikipedia, "Vi (text editor)" and "Termcap".
    <https://typewritten.org/Manual/UCB/UNIX/2BSD/manucb/termcap.html>
    <https://tuhs.org/pipermail/tuhs/2026-May/033778.html>
20. Wikipedia, "Rogue (video game)" and "Ken Arnold"; Glenn Wichman,
    net.games.rogue, 1984.
    <https://en.wikipedia.org/wiki/Rogue_(video_game)>
21. The Open Group Base Specifications Issue 8 (IEEE Std 1003.1-2024),
    `tcgetwinsize()`; NetBSD `tcgetwinsize(3)`.
    <https://pubs.opengroup.org/onlinepubs/9799919799/functions/tcgetwinsize.html>
22. Egmont Koblinger, "Hyperlinks (a.k.a. HTML-like anchors) in terminal
    emulators"; VTE commit of 25 April 2017; KDE bug 379294; Alhadis,
    OSC8-Adoption.
    <https://gist.github.com/egmontkob/eb114294efbcd5adb1944c9f3cb5feda>
23. Christian Parpart, "Synchronized Output", contour-terminal
    vt-extensions.
    <https://github.com/contour-terminal/vt-extensions/blob/master/synchronized-output.md>
24. Microsoft Command Line blog, "Windows Command-Line: Introducing the
    Windows Pseudo Console (ConPTY)", 2 August 2018.
    <https://devblogs.microsoft.com/commandline/windows-command-line-introducing-the-windows-pseudo-console-conpty/>
25. Wikipedia, "GNU Screen" and "Tmux".
    <https://en.wikipedia.org/wiki/GNU_Screen>
    <https://en.wikipedia.org/wiki/Tmux>
26. Kovid Goyal, "Comprehensive keyboard handling in terminals" (kitty
    keyboard protocol); fsck.com blog, February 2026.
    <https://sw.kovidgoyal.net/kitty/keyboard-protocol/>
27. Linus Torvalds and David Diamond, *Just for Fun* (2001); Computer
    History Wiki, "Linux 0.00"; Torvalds's comp.os.minix announcement,
    August 1991.
    <https://gunkies.org/wiki/Linux_0.00>
28. Rob Pike, "UTF-8 history" (2003), in Markus Kuhn's collection;
    Markus Kuhn on ietf-charsets, 2003.
    <https://www.cl.cam.ac.uk/~mgk25/ucs/utf-8-history.txt>
29. Hayaki Saito, SGR 1006 patch, screen-devel, July 2012; Thomas E.
    Dickey, "xterm — bracketed paste" (patch history).
    <https://lists.gnu.org/archive/html/screen-devel/2012-07/msg00004.html>
    <https://invisible-island.net/xterm/xterm-paste64.html>
30. Wikipedia, "ReGIS" and "Sixel"; DEC, *VT330/VT340 Programmer
    Reference Manual*, chapter 14.
    <https://vt100.net/docs/vt3xx-gp/chapter14.html>
31. Linux man-pages, `termio(7)`.
    <https://man7.org/linux/man-pages/man7/termio.7.html>
32. Wikipedia, "Devpts"; linux-kernel mailing list, January and August
    1998; Linux man-pages, `pty(7)`.
    <https://en.wikipedia.org/wiki/Devpts>
33. Chad Austin, "Truecolor terminal Emacs" (2024); KDE bugs 107487 and
    169013; konsole-devel, June 2006; GNOME bug 704449.
    <https://chadaustin.me/2024/01/truecolor-terminal-emacs/>
    <https://bugs.kde.org/show_bug.cgi?id=107487>
34. Kovid Goyal, "Terminal graphics protocol"; iTerm2, "Inline Images
    Protocol".
    <https://sw.kovidgoyal.net/kitty/graphics-protocol/>
    <https://iterm2.com/documentation-images.html>
35. Andries Brouwer, "Font formats" (kbd documentation); Wikipedia, "PC
    Screen Font".
    <https://www.win.tue.nl/~aeb/linux/kbd/font-formats-1.html>
36. Wikipedia, "Alacritty", and Alacritty's changelog.
    <https://en.wikipedia.org/wiki/Alacritty>
37. Thomas E. Dickey, *XTerm Control Sequences*.
    <https://invisible-island.net/xterm/ctlseqs/ctlseqs.html>
38. Linux man-pages, `console_codes(4)`.
    <https://man7.org/linux/man-pages/man4/console_codes.4.html>
39. Kernel Newbies, "Linux 6.2" (TIOCSTI changes).
    <https://kernelnewbies.org/Linux_6.2>
40. OpenBSD manual, `tty(4)`, and the OpenBSD 6.2 changes (June 2017).
    <https://man.openbsd.org/tty.4>
41. Nelson Elhage, reptyr, and "reptyr: Changing a process's
    controlling terminal" (2011).
    <https://github.com/nelhage/reptyr>
    <https://blog.nelhage.com/2011/02/changing-ctty/>
42. asciinema documentation: the asciicast v2 and v3 formats.
    <https://docs.asciinema.org/manual/asciicast/v2/>
    <https://docs.asciinema.org/manual/asciicast/v3/>
43. Linux man-pages (util-linux): `script(1)`, `scriptreplay(1)`,
    `scriptlive(1)`.
    <https://man7.org/linux/man-pages/man1/script.1.html>
44. Linux man-pages, `vcs(4)`.
    <https://man7.org/linux/man-pages/man4/vcs.4.html>
45. Linux man-pages, `tty_ioctl(4)` and `TIOCSTI(2const)`.
    <https://man7.org/linux/man-pages/man4/tty_ioctl.4.html>
46. Gaurav Gosain, tuios, and its `docs/protocol.md` (version 0.13.2).
    <https://github.com/Gaurav-Gosain/tuios>
47. Raku documentation; Rakudo; the Term::termios module.
    <https://docs.raku.org/> <https://rakudo.org/>
    <https://github.com/krunen/term-termios>
48. tmux manual, `tmux(1)`.
    <https://man.openbsd.org/tmux.1>
49. Charm, VHS.
    <https://github.com/charmbracelet/vhs>
50. Satoru Takabayashi, ttyrec.
    <http://0xcc.net/ttyrec/>
51. asciinema, agg.
    <https://github.com/asciinema/agg>
52. tokuhirom, mutsu.
    <https://github.com/tokuhirom/mutsu>
53. Andrew Shitov, raku++; "What is Raku++" (12 August 2026); Course of
    Raku, "The Raku++ compiler".
    <https://github.com/ash/rakupp>
    <https://andrewshitov.com/2026/08/12/what-is-raku/>
    <https://course.raku.org/essentials/the-rakupp-compiler>
54. Linux man-pages, `termios(3)`.
    <https://man7.org/linux/man-pages/man3/termios.3.html>
55. Gaurav Gosain, tuios: `cmd/tuios-wasm/README.md`,
    `internal/webshell` and `docs/agents/browser-build.md` (commit
    aec7ae38e, 18 December 2026).
    <https://github.com/Gaurav-Gosain/tuios/tree/main/cmd/tuios-wasm>
56. tokuhirom, mutsu: `docs/browser-embedding.md`, `crates/mutsu-wasm`
    and `wasm_sched.rs` (commit 590812110f, 19 December 2026).
    <https://github.com/tokuhirom/mutsu/blob/main/docs/browser-embedding.md>
57. bjorn3, browser_wasi_shim, a WASI implementation in JavaScript.
    <https://github.com/bjorn3/browser_wasi_shim>
58. Yusuke Endoh, xterm-pty, a pty layer for xterm.js.
    <https://github.com/mame/xterm-pty>
59. V8, "Introducing the WebAssembly JavaScript Promise Integration
    API".
    <https://v8.dev/blog/jspi>
60. Stéphane Payrard, mrak: `site-mrak/README.md` and
    `site-mrak/scripts/deploy-pages.sh`, on the `mrak` branch (commit
    3361f7a90d, 2 December 2026); irak's TEM and history examples
    from rak's `GLOSSARY.md` and `src/core.c/REPL-TEM.rakumod`.
    <https://github.com/cognominal/mrak/tree/mrak/site-mrak>

### Further reading

- Linus Åkesson, "The TTY demystified" (2008), the best short explanation
  of the Linux tty layer and job control.
  <https://www.linusakesson.net/programming/tty/>
- Dennis M. Ritchie, "The Evolution of the Unix Time-sharing System"
  (1979).
- Paul Flo Williams, "A parser for DEC's ANSI-compatible video
  terminals", vt100.net. <https://vt100.net/emu/dec_ansi_parser>
- W. Richard Stevens and Stephen A. Rago, *Advanced Programming in the
  UNIX Environment*, chapters 18 (terminal I/O) and 19 (pseudo terminals).
- Michael Kerrisk, *The Linux Programming Interface* (2010), chapters 34
  (process groups, sessions, job control), 62 (terminals) and 64
  (pseudoterminals).
- Markus Kuhn, "UTF-8 and Unicode FAQ for Unix/Linux".
  <https://www.cl.cam.ac.uk/~mgk25/unicode.html>
- The Unix Heritage Society (TUHS) archives. <https://www.tuhs.org/>

# Part 22. Glossary

**Alternate screen.** A second screen buffer without scrollback that
full-screen programs switch to (`?1049`), so the shell's screen comes back
when they exit. See 14.3.

**Answerback.** A short identification message a terminal sends when it
receives ENQ. Teletypes had a mechanical drum for it. See 2.4.

**ANSI escape sequence.** The everyday name for ECMA-48 control
sequences, after ANSI X3.64. See 9.2.

**APC.** Application Program Command, `ESC _ … ST`. Used by the kitty
graphics protocol. See 9.3.

**Application cursor keys / application keypad.** Modes (`DECCKM`,
`DECKPAM`) in which the arrow and keypad keys send `ESC O x` instead of
`CSI x` or digits. terminfo's `smkx` turns them on.

**asciicast.** asciinema's recording format: since v2, a JSON header line
then one JSON array per event (output, input, marker, resize, and in v3
exit). See 18.19.

**Baud.** Symbols per second on a line. On a simple serial line it equals
bits per second. Named after Émile Baudot. See 2.1.

**Block mode.** A terminal that sends a whole screen of fields at once,
like the IBM 3270. See 8.4.

**Bracketed paste.** Mode `?2004`, in which the terminal wraps pasted
text in markers so that programs can tell pasting from typing. See 10.3.

**Break.** A line condition (the line held at 0 for longer than a
character). With `BRKINT` it sends `SIGINT`. `tcsendbreak()` sends one.
Used to get the attention of serial consoles (Sun's `STOP-A`, Linux's
magic SysRq over serial).

**C0, C1.** The two sets of control characters: C0 is 0x00–0x1F, C1 is
0x80–0x9F or `ESC` plus 0x40–0x5F. See 9.1.

**Canonical mode (cooked mode).** The line-discipline mode in which input
is collected into lines and can be edited before the program reads it.
See 1.4.

**Carrier detect (DCD).** The modem signal that a connection exists.
Losing it causes a hangup unless `CLOCAL` is set. See 2.3.

**cbreak.** Berkeley's name for a mode with no line editing but with
signals and output processing. See 1.4.

**Character cell.** One position in the terminal grid. A wide character
takes two cells.

**Character generator.** The ROM in a hardware terminal that turns codes
into dot patterns. See 13.1.

**Clone device.** A device such as `/dev/ptmx` whose every open creates a
new instance. See 5.4.

**Control character.** A code that controls the device instead of
printing, such as CR, LF, BEL. See 2.4.

**Control sequence (CSI sequence).** `CSI`, parameters, intermediates and
a final byte. See 9.3.

**Controlling terminal.** The terminal associated with a session. Its
signal characters go to that session's foreground job. `/dev/tty` refers
to it. See 1.6.

**CSI.** Control Sequence Introducer, `ESC [` or 0x9B.

**DCS.** Device Control String, `ESC P … ST`. Carries Sixel, soft fonts,
tmux pass-through. See 9.3.

**DEC private mode.** A mode set with `CSI ? n h` and reset with
`CSI ? n l`. See 9.4.

**DEC Special Graphics.** DEC's line-drawing character set, `ESC ( 0`.
See 13.2.

**Device attributes (DA).** A query (`CSI c`) whose answer says what kind
of terminal is attached. See 9.4.

**devpts.** The Linux virtual file system under `/dev/pts` that holds the
slave side of Unix98 ptys. See 6.4.

**Differential testing.** Feeding the same input to two
implementations and comparing their results; here, two terminal
emulators reading one pane's bytes. See 18.17.

**DRCS.** Dynamically Redefinable Character Set: a soft font loaded into a
terminal. See 13.3.

**DTE / DCE.** Data terminal equipment (terminal or computer) and data
circuit-terminating equipment (modem), the two sides of RS-232. See 2.3.

**Dumb terminal.** A cheap terminal with few functions beyond cursor
addressing. Also the `TERM=dumb` entry, which promises nothing. See 8.3.

**Echo.** The line discipline sending typed characters back to the
terminal so that the user sees them. Off when typing passwords.

**ECMA-48.** The standard for control functions, equal to ISO/IEC 6429
and formerly ANSI X3.64. See 9.2.

**Emulator (terminal emulator).** A program that behaves like a terminal,
drawing in a window and holding a pty master. See part 14.

**Erase, kill, word erase.** The line-editing characters of canonical
mode: delete one character (`VERASE`), the whole line (`VKILL`), the last
word (`VWERASE`). See 1.4.

**Escape sequence.** A sequence starting with ESC that the terminal
interprets as a command. See 1.7.

**Flip buffer.** In the Linux tty layer, the buffer into which a driver
puts received characters before they are passed ("flipped") to the line
discipline. See 6.3, 17.1.

**Flow control.** Stopping the sender when the receiver cannot keep up:
in software with XON/XOFF (`^Q`/`^S`, `IXON`, `IXOFF`), in hardware with
RTS/CTS (`CRTSCTS`). See 2.3, 2.4.

**Foreground process group.** The job that currently owns the terminal:
it may read, and it receives the signal characters. See 1.6.

**G0–G3.** The four slots for graphic character sets in ISO 2022. See
9.1.

**Getty.** The program that opens a terminal line, shows a login prompt
and starts `login`. See 6.5.

**Glass tty.** A video terminal that behaves like a teletype, without
cursor addressing. See 8.1.

**Glyph atlas.** A GPU texture holding pre-rendered glyphs, used by
GPU-based emulators. See 13.11.

**Guest pty.** In tuios's browser build, the in-memory pair of pipes a
pane's program runs on in place of a kernel pty. See 18.23.

**Hangup.** Loss of the connection behind a terminal: carrier lost on a
modem, or the pty master closed. The session leader gets `SIGHUP`.

**Hard-copy terminal.** A terminal that prints on paper, such as a
teletype.

**ICANON, ISIG, ECHO, IEXTEN.** The main local-mode flags. See 7.6.

**Input queue / read buffer.** The line discipline's buffer of received
characters not yet read. On Linux `n_tty` keeps 4096 bytes, so a
canonical line is limited to 4095 characters. See 6.3.

**ioctl.** The system call (from V7) for device-specific operations, such
as `TIOCGWINSZ`. See 3.4.

**ISO 2022.** The code-extension standard (= ECMA-35) that defines how to
switch character sets. See 9.1.

**Job control.** Stopping, resuming, and moving jobs between foreground
and background. See 4.2.

**Line discipline.** The kernel layer between the tty driver and the
process that provides editing, echo and signals, or turns the line into
something else such as a network interface. See 1.3.

**Local echo.** Echo done by the terminal itself instead of by the remote
host (half duplex). Mosh predicts echo locally. See 15.5.

**Login shell.** The shell started by `login` or `sshd` for a session.
It is the session leader of its terminal.

**Master / slave (manager / subsidiary).** The two sides of a pty. See
1.5.

**Modem control lines.** DTR, DSR, RTS, CTS, DCD, RI. Readable with
`TIOCMGET`. See 2.3.

**Multiplexer.** A program that runs many ptys inside one terminal, such
as screen and tmux. See part 15.

**`N_TTY`.** The default line discipline on Linux. See 1.3.

**Non-canonical mode (raw mode).** Input passed to the program byte by
byte, controlled by `VMIN` and `VTIME`. See 1.4.

**OSC.** Operating System Command, `ESC ] … ST`. Used for titles,
colours, clipboard, hyperlinks. See 9.3, 10.4.

**OSC 133.** Shell-integration marks, from FinalTerm: the shell
sends them around the prompt, the command and its end, with the exit
status, so a terminal or multiplexer knows where each command is.
See 10.4, 18.14.

**Output processing (`OPOST`).** Output changes made by the line
discipline, mainly `\n` to CR LF. See 7.6.

**Packet mode.** A pty master mode in which reads carry a status byte
about flushes and flow control. See 4.4, 17.3.

**Padding.** Null characters or delays sent after slow operations so the
terminal can finish them. See 3.3, 11.1.

**Process group.** A set of processes forming one job. See 1.6.

**Pseudo-terminal (pty).** A master/slave pair of devices that gives a
program a terminal without hardware. See 1.5.

**PSF.** PC Screen Font, the Linux console font format. See 13.5.

**`/dev/ptmx`.** The clone device that creates a new pty pair. See 5.4.

**Reverse index (RI).** `ESC M`: move up one line, scrolling down at the
top margin.

**Screen model.** A program's copy of what a terminal shows: a grid
of cells, a cursor and modes, updated by parsing the output. Every
emulator and multiplexer has one. See 18.8.

**SGR.** Select Graphic Rendition, `CSI … m`: colours and attributes. See
9.4, 10.1.

**Scrollback.** Lines that scrolled off the top, kept by the emulator for
the user to scroll back to. Not part of the protocol, except for
`CSI 3 J`.

**Scrolling region.** The rows between the top and bottom margins
(`DECSTBM`) within which scrolling happens. See 8.5.

**Session.** A set of process groups, usually one login, with at most one
controlling terminal. See 1.6.

**Session leader.** The process that created a session with `setsid()`.
It gets `SIGHUP` on hangup.

**sgtty.** The V7 and BSD terminal interface (`struct sgttyb`). See 3.4.

**`SIGHUP`, `SIGINT`, `SIGQUIT`, `SIGTSTP`, `SIGTTIN`, `SIGTTOU`,
`SIGWINCH`.** The signals that terminals generate. See 1.6, 4.5.

**Sixel.** DEC's bitmap image format, six pixels per character. See 10.6.

**Soft font.** See DRCS.

**ST.** String Terminator, `ESC \` or 0x9C.

**stream-pane.** The tuios verb that sends a pane's output bytes, a
snapshot first, as binary frames, so that a client can run its own
emulator. See 18.17.

**STREAMS.** System V's modular I/O framework, in which the tty line
discipline is a module (`ldterm`). See 5.2.

**stty.** The command and the original system call that set terminal
modes. See 3.3.

**Synchronized output.** Mode 2026, which asks the terminal to show a
redraw only when it is complete. See 10.7.

**`TERM`.** The environment variable that names the terminal type. See
11.3.

**termcap.** Berkeley's text terminal database. See 11.1.

**terminfo.** AT&T's compiled terminal database. See 11.2.

**termio.** System V's terminal interface (`struct termio`). See 5.1.

**termios.** The POSIX terminal interface. See 5.3.

**Teletype, teleprinter, TTY.** The electromechanical terminal that
gave ttys their name. See 2.2, 2.5.

**Timing file.** The file in which `script` records when each chunk
of output (and, in the advanced format, input) arrived, for
`scriptreplay`. See 17.6, 18.18.

**`TIOCSTI`.** An ioctl that inserts characters into a terminal's input
queue, a source of security bugs. Restricted on Linux since 6.2 and
removed from OpenBSD in 2017. See 6.3, 17.5.

**tty.** Any terminal device in Unix. See 1.2.

**tty buffer.** On Linux, `struct tty_buffer`: the chunks in which the
tty layer stores received characters between the driver and the line
discipline. More generally, the input and output queues of a tty. See
6.3, 17.1.

**tty driver.** The lowest layer, which knows the hardware. See 1.3.

**Typescript.** The file `script` writes, named `typescript` by
default: everything that was printed on the terminal. See 17.6, 18.18.

**UART.** Universal Asynchronous Receiver-Transmitter, the chip that
sends and receives start-stop serial characters, such as the 8250 and
16550 in PCs. See 2.3.

**Unix98 ptys.** ptys created through `/dev/ptmx` with names
`/dev/pts/N`. See 5.4, 6.4.

**`/dev/vcs`, `/dev/vcsa`, `/dev/vcsu`.** Files that hold the screen
of a Linux virtual console: the text, the text with attributes, and
Unicode code points. See 17.8, 18.21.

**`VDISCARD`.** The flush-output character, usually `^O`: on the
BSDs it discards output until typed again; Linux ignores it. See 17.3.

**`VMIN`, `VTIME`.** The non-canonical read parameters. See 1.4.

**TEM.** Terminal editor mode: irak drawing its transcript inline on
the normal screen, redrawing a live region under the last submission.
Off with `IRAK_TEM=0`, and impossible in a static page. See 19.2.

**Virtual console (VT).** One of several full-screen text terminals that
the Linux kernel multiplexes on one display. See 6.2.

**WebAssembly (wasm).** A portable binary format that browsers run in a
tab, with no file descriptors, processes or second thread unless the
page provides them. WASI is its system interface outside the browser.
See 18.23 and Part 19.

**Web Worker.** A script a browser runs on a thread of its own beside
the page, with no DOM, talking to the page by messages only, and
killed by the page with `terminate()`. mutsu's pages run each
interpreter in one. See 19.1.

**Wide character.** A character that takes two cells, such as a CJK
ideograph or many emoji. See 13.8.

**Window size.** Rows and columns (and pixels) stored in the kernel for
each tty, read with `TIOCGWINSZ` or `tcgetwinsize()`. See 4.5.

**XON/XOFF.** Software flow control with DC1 (`^Q`) and DC3 (`^S`). See
2.4.

# Part 23. Index

Numbers are sections (4.5) or, for text that comes before a part's first
section, parts (4). 20 is the timeline. A name in a link opens its
Wikipedia article; names without a link have no article, or none that
was found.

## Persons

- Ananian, C. Scott: 6.4
- [Anvin, H. Peter](https://en.wikipedia.org/wiki/H._Peter_Anvin): 13.5
- [Arnold, Ken](https://en.wikipedia.org/wiki/Ken_Arnold): 12.1
- [Balakrishnan, Hari](https://en.wikipedia.org/wiki/Hari_Balakrishnan): 15.5
- [Baudot, Émile](https://en.wikipedia.org/wiki/%C3%89mile_Baudot): 2.1, 2.2, 20
- [Bemer, Bob](https://en.wikipedia.org/wiki/Bob_Bemer): 2.4, 20
- Ben-Halim, Zeyd: 12.3
- Bormann, Carsten: 15.2
- [Brouwer, Andries](https://en.wikipedia.org/wiki/Andries_Brouwer): 13.5
- Catchings, Bill: 16.4
- Cole, Clem: 2.7
- Cook, Kees: 17.5
- [Curtis, Pavel](https://en.wikipedia.org/wiki/Pavel_Curtis): 12.3
- da Cruz, Frank: 16.4
- [de Raadt, Theo](https://en.wikipedia.org/wiki/Theo_de_Raadt): 17.5
- Dickey, Thomas E.: 9.5, 11.4, 12.3, 14.1, 20
- Doelle, Lars: 10.1, 14.2
- Eklöf, Daniel: 14.6
- Elhage, Nelson: 17.7
- [Esfahbod, Behdad](https://en.wikipedia.org/wiki/Behdad_Esfahbod): 13.11
- Evans, Paul "LeoNerd": 10.8
- Furlong, Wez: 14.6
- [Gettys, Jim](https://en.wikipedia.org/wiki/Jim_Gettys): 14.1
- Gosain, Gaurav: 18.14
- Goyal, Kovid: 10.6, 10.8, 14.6
- [Gregg, Brendan](https://en.wikipedia.org/wiki/Brendan_Gregg): 17.6
- Gwyn, Doug: 4.5
- Haley, Chuck: 4.1
- Harris, Guy: 4.5
- Hashimoto, Mitchell: 14.6
- [Horton, Mark](https://en.wikipedia.org/wiki/Mark_Horton): 11.2, 12.2
- Jeffrey, Christopher: 14.7
- [Joy, Bill](https://en.wikipedia.org/wiki/Bill_Joy): 2.2, 4.1, 4.2, 11.1, 11.2
- [Kare, Susan](https://en.wikipedia.org/wiki/Susan_Kare): 13.9
- Kettler, Howard: 13.9
- [Kleinschmidt, Edward](https://en.wikipedia.org/wiki/Edward_Kleinschmidt): 2.2
- Koblinger, Egmont: 10.5, 14.2
- Krum, Charles and Howard: 2.2
- [Kuhn, Markus](https://en.wikipedia.org/wiki/Markus_Kuhn_(computer_scientist)): 13.6, 13.7, 13.8
- Kulik, Marcin: 17.6, 18.19
- Kulp, Jim: 4.2
- Larason, Todd: 10.1
- Laumann, Oliver: 15.2
- Lehmann, Marc: 14.2
- [Levien, Raph](https://en.wikipedia.org/wiki/Raph_Levien): 13.9
- Marriott, Nicholas: 15.3
- [Murray, Donald](https://en.wikipedia.org/wiki/Donald_Murray_(inventor)): 2.1
- Nachman, George: 14.4
- Nation, Rob: 14.2
- [Packard, Keith](https://en.wikipedia.org/wiki/Keith_Packard): 13.6
- Parpart, Christian: 10.7, 14.6
- [Pike, Rob](https://en.wikipedia.org/wiki/Rob_Pike): 3.5, 13.7, 15.6
- Pitre, Nicolas: 17.8
- Prokopov, Nikita: 13.10
- [Raymond, Eric S.](https://en.wikipedia.org/wiki/Eric_S._Raymond): 12.3
- [Ritchie, Dennis](https://en.wikipedia.org/wiki/Dennis_Ritchie): 2.6, 3.1, 3.5, 5.2
- Saito, Hayaki: 10.2, 10.6
- Schroeder, Michael: 15.2
- Shitov, Andrew: 18.22
- Silkebækken, Kim: 13.10
- Takabayashi, Satoru: 17.6, 18.20
- [Tatham, Simon](https://en.wikipedia.org/wiki/Simon_Tatham): 14.5, 18.20
- [Tatham, Simon](https://en.wikipedia.org/wiki/Simon_Tatham): 14.5, 18.20
- [Thompson, Ken](https://en.wikipedia.org/wiki/Ken_Thompson): 2.6, 3.1, 13.7
- tokuhirom: 18.22, 19.1
- Torek, Chris: 4.2
- [Torvalds, Linus](https://en.wikipedia.org/wiki/Linus_Torvalds): 6.1
- [Toy, Michael](https://en.wikipedia.org/wiki/Michael_Toy): 12.1
- Vandevoorde, Mark: 14.1
- Vo, K. Phong: 11.2, 12.2
- Weigert, Jürgen: 15.2
- [Wichman, Glenn](https://en.wikipedia.org/wiki/Glenn_Wichman): 12.1
- Williams, Paul Flo: 9.5, 9.6, 18.8
- Wilm, Joe: 14.6
- [Winstein, Keith](https://en.wikipedia.org/wiki/Keith_Winstein): 15.5
- [Ylönen, Tatu](https://en.wikipedia.org/wiki/Tatu_Yl%C3%B6nen): 16.3
- Zhekov, Dimitar: 13.5

## Places

- [Berkeley](https://en.wikipedia.org/wiki/Berkeley,_California): 1.3, 1.4, 1.7, 3.4, 4.1, 4.2, 4.3, 4.4, 4.5, 11.1, 11.2, 12.1, 13.9, 16.2
- [Berlin](https://en.wikipedia.org/wiki/Berlin): 15.2
- [Boston](https://en.wikipedia.org/wiki/Boston): 11.2
- [Chicago](https://en.wikipedia.org/wiki/Chicago): 2.2
- [Erlangen](https://en.wikipedia.org/wiki/Erlangen): 15.2
- [Geneva](https://en.wikipedia.org/wiki/Geneva): 9.1
- [Helsinki](https://en.wikipedia.org/wiki/Helsinki): 6.1, 16.3
- [Laxenburg (IIASA)](https://en.wikipedia.org/wiki/Laxenburg): 4.2
- [Maynard, Massachusetts](https://en.wikipedia.org/wiki/Maynard,_Massachusetts): 8.2
- [Murray Hill](https://en.wikipedia.org/wiki/Murray_Hill,_New_Jersey): 3.1
- [New Jersey](https://en.wikipedia.org/wiki/New_Jersey): 3.1, 13.7
- [San Antonio](https://en.wikipedia.org/wiki/San_Antonio): 8.1
- [Santa Cruz](https://en.wikipedia.org/wiki/Santa_Cruz,_California): 12.1

## Institutions and companies

- [ANSI](https://en.wikipedia.org/wiki/American_National_Standards_Institute): 1.7, 8.5, 9.2, 9.6, 11.2, 13.4, 14.5, 18.4, 18.21, 20
- [Apple](https://en.wikipedia.org/wiki/Apple_Inc.): 10.4, 13.9, 14.4
- [AT&T](https://en.wikipedia.org/wiki/AT%26T): 1.7, 2.2, 3.5, 4.2, 4.5, 5.1, 5.2, 20
- [Bell Labs](https://en.wikipedia.org/wiki/Bell_Labs): 2.6, 3.5, 15.6
- Charm: 12.5, 18.20
- [Columbia University](https://en.wikipedia.org/wiki/Columbia_University): 8.5, 16.4
- [Computer Systems Research Group](https://en.wikipedia.org/wiki/Computer_Systems_Research_Group): 4.1
- [Datapoint (Computer Terminal Corp.)](https://en.wikipedia.org/wiki/Datapoint): 1.1, 8.1, 20
- [DEC (Digital Equipment Corp.)](https://en.wikipedia.org/wiki/Digital_Equipment_Corporation): 1.1, 2.7, 3.1, 3.4, 4.3, 5.5, 8.1, 8.2, 8.3, 8.5, 8.6, 8.8, 9.1, 9.3, 9.4, 9.5, 9.6, 10.6, 13.2, 14.1, 18.4, 18.8
- [Ecma International](https://en.wikipedia.org/wiki/Ecma_International): 9.2
- [General Electric](https://en.wikipedia.org/wiki/General_Electric): 2.6
- [GNU Project](https://en.wikipedia.org/wiki/GNU_Project): 10.2, 12.6, 15.2
- [Harvard University](https://en.wikipedia.org/wiki/Harvard_University): 2.7
- [Hazeltine](https://en.wikipedia.org/wiki/Hazeltine_Corporation): 8.3
- [Helsinki University of Technology](https://en.wikipedia.org/wiki/Helsinki_University_of_Technology): 16.3
- [Hewlett-Packard](https://en.wikipedia.org/wiki/Hewlett-Packard): 8.1, 8.4
- [IBM](https://en.wikipedia.org/wiki/IBM): 2.3, 2.4, 2.6, 8.4, 9.4, 10.1, 13.1, 13.4, 13.7, 13.9, 20
- [IEEE](https://en.wikipedia.org/wiki/Institute_of_Electrical_and_Electronics_Engineers): 5.3
- [IIASA](https://en.wikipedia.org/wiki/International_Institute_for_Applied_Systems_Analysis): 4.2
- [ISO](https://en.wikipedia.org/wiki/International_Organization_for_Standardization): 1.7, 2.1, 5.3, 8.6, 9.1, 9.2, 10.1, 13.2, 13.3, 13.4, 15.2
- [ITU](https://en.wikipedia.org/wiki/International_Telecommunication_Union): 2.1, 9.4, 10.1
- [Lear Siegler](https://en.wikipedia.org/wiki/Lear_Siegler): 4.1, 8.3
- [Microsoft](https://en.wikipedia.org/wiki/Microsoft): 13.9, 14.5
- [MIT](https://en.wikipedia.org/wiki/Massachusetts_Institute_of_Technology): 2.6, 2.7, 13.6, 15.5
- [NIST / NBS](https://en.wikipedia.org/wiki/National_Institute_of_Standards_and_Technology): 18.12
- [OpenBSD project](https://en.wikipedia.org/wiki/OpenBSD): 4.6, 15.3, 16.3, 17.5, 17.9, 20
- [suckless.org](https://en.wikipedia.org/wiki/Suckless.org): 14.2
- [Sun Microsystems](https://en.wikipedia.org/wiki/Sun_Microsystems): 4.5, 8.8
- [Tektronix](https://en.wikipedia.org/wiki/Tektronix): 8.6, 8.7, 14.1, 14.2
- [Teletype Corporation](https://en.wikipedia.org/wiki/Teletype_Corporation): 2.2, 20
- [Televideo](https://en.wikipedia.org/wiki/TeleVideo): 8.3
- [The Open Group](https://en.wikipedia.org/wiki/The_Open_Group): 5.5, 12.3, 12.4
- [TU Berlin](https://en.wikipedia.org/wiki/Technische_Universit%C3%A4t_Berlin): 15.2
- [TUHS](https://en.wikipedia.org/wiki/The_Unix_Heritage_Society): 2.5, 2.7, 4.1, 4.2, 12.3
- [UC Berkeley](https://en.wikipedia.org/wiki/University_of_California,_Berkeley): 4.1, 11.1, 12.1
- [UC Santa Cruz](https://en.wikipedia.org/wiki/University_of_California,_Santa_Cruz): 12.1
- [University of Cambridge](https://en.wikipedia.org/wiki/University_of_Cambridge): 13.6
- [University of Erlangen-Nuremberg](https://en.wikipedia.org/wiki/University_of_Erlangen%E2%80%93Nuremberg): 15.2
- [University of Helsinki](https://en.wikipedia.org/wiki/University_of_Helsinki): 6.1
- [USENIX](https://en.wikipedia.org/wiki/USENIX): 11.2
- [Western Electric](https://en.wikipedia.org/wiki/Western_Electric): 2.2
- [Wyse](https://en.wikipedia.org/wiki/Wyse): 8.3

## Software

- agg: 18.20
- [Alacritty](https://en.wikipedia.org/wiki/Alacritty): 9.6, 10.8, 13.10, 13.11, 14.4, 14.6, 18.5, 20
- [asciinema](https://en.wikipedia.org/wiki/Asciinema): 17.6, 17.9, 18.18, 18.19, 18.20, 20
- [bash](https://en.wikipedia.org/wiki/Bash_(Unix_shell)): 1.4, 1.8, 4.2, 7.5, 10.3, 12.6, 18.13, 18.14, 18.15, 18.17, 18.20
- BRLTTY: 17.8
- browser_wasi_shim: 18.23, 19.7
- [BSD (Berkeley Software Distribution)](https://en.wikipedia.org/wiki/Berkeley_Software_Distribution): 1.2, 1.6, 3.4, 4.1, 4.2, 4.4, 4.5, 4.6, 5.2, 6.4, 7.4, 8.3, 11.1, 11.2, 12.1, 12.3, 12.6, 16.2, 17.1, 17.5, 20
- bubblewrap: 17.5
- [C shell (csh)](https://en.wikipedia.org/wiki/C_shell): 4.2, 4.3, 17.5
- [conhost / Windows Console](https://en.wikipedia.org/wiki/Windows_Console): 14.5
- ConPTY: 14.5, 20
- Contour: 9.5, 10.7, 10.9, 14.6
- [CTSS](https://en.wikipedia.org/wiki/Compatible_Time-Sharing_System): 2.6
- [curses](https://en.wikipedia.org/wiki/Curses_(programming_library)): 11.2, 11.3, 12.1, 12.2, 12.3, 12.4, 12.5, 13.2, 18.10, 20
- [devpts](https://en.wikipedia.org/wiki/Devpts): 6.4, 20
- [Emacs](https://en.wikipedia.org/wiki/Emacs): 1.5, 7.3, 10.3, 12.6, 14.7
- [Emscripten](https://en.wikipedia.org/wiki/Emscripten): 18.23
- [fish](https://en.wikipedia.org/wiki/Fish_(Unix_shell)): 10.8, 12.6, 18.11, 18.14
- [fontconfig](https://en.wikipedia.org/wiki/Fontconfig): 13.6
- foot: 10.6, 10.8, 11.3, 13.8, 13.10, 14.6, 18.8
- [FreeBSD](https://en.wikipedia.org/wiki/FreeBSD): 3.4, 4.5, 4.6, 17.1
- [FreeType](https://en.wikipedia.org/wiki/FreeType): 13.6, 13.11
- [getty](https://en.wikipedia.org/wiki/Getty_(Unix)): 1.2, 6.5, 11.3
- Ghostty: 9.6, 10.4, 10.6, 10.8, 13.8, 13.10, 13.11, 14.4, 14.6, 18.5, 20
- [GNOME Terminal](https://en.wikipedia.org/wiki/GNOME_Terminal): 10.1, 14.2
- [GNU Readline](https://en.wikipedia.org/wiki/GNU_Readline): 12.6
- [GNU screen](https://en.wikipedia.org/wiki/GNU_Screen): 1.5, 10.2, 11.3, 15.2, 15.3, 16.4, 18.12, 18.14, 18.20
- [HarfBuzz](https://en.wikipedia.org/wiki/HarfBuzz): 13.11
- ipbt: 17.6, 18.20
- irak: 19.1, 19.2, 19.3, 19.5, 19.6
- [iTerm2](https://en.wikipedia.org/wiki/ITerm2): 10.4, 10.5, 10.6, 10.7, 13.10, 14.4, 15.3
- kbd: 13.5
- [Kermit](https://en.wikipedia.org/wiki/Kermit_(protocol)): 8.8, 16.4
- [kitty](https://en.wikipedia.org/wiki/Kitty_(terminal_emulator)): 1.5, 1.8, 7.3, 9.3, 9.4, 10.4, 10.6, 10.8, 10.9, 11.3, 13.8, 13.10, 13.11, 14.4, 14.6, 15.1, 15.4, 18.5, 18.8, 20
- [Konsole](https://en.wikipedia.org/wiki/Konsole): 10.1, 10.2, 10.6, 13.11, 14.2
- [less](https://en.wikipedia.org/wiki/Less_(Unix)): 14.3, 18.5, 18.8, 18.16
- libvterm: 9.6, 10.8, 12.5, 14.7
- [Linux](https://en.wikipedia.org/wiki/Linux): 1.1, 1.2, 1.3, 1.6, 1.8, 2.3, 2.5, 3.4, 4.3, 4.4, 5.1, 5.3, 5.4, 6.1, 6.2, 6.3, 6.4, 6.5, 7.1, 7.6, 7.7, 8.5, 12.3, 13.2, 13.4, 13.5, 13.7, 13.9, 14.5, 17.1, 17.3, 17.5, 17.6, 17.8, 17.9, 18.3, 18.21, 18.23, 20
- [mintty](https://en.wikipedia.org/wiki/Mintty): 10.6, 14.5
- mlterm: 10.6, 13.3, 14.2, 18.6
- [MoarVM](https://en.wikipedia.org/wiki/MoarVM): 18.22
- [Mosh](https://en.wikipedia.org/wiki/Mosh_(software)): 15.5
- mrak: 18.23, 19.1, 19.2, 19.3, 19.5, 19.6, 19.7, 19.8
- [Multics](https://en.wikipedia.org/wiki/Multics): 2.6, 2.7
- mutsu: 18.22, 18.23, 18.24, 18.25, 19.1, 19.2, 19.3, 19.4, 19.5, 19.6, 19.7, 19.8, 19.9, 20
- [ncurses](https://en.wikipedia.org/wiki/Ncurses): 4.1, 10.1, 11.3, 11.4, 12.3, 13.2, 20
- [Neovim](https://en.wikipedia.org/wiki/Neovim): 1.5, 10.6, 10.8, 12.5, 14.7
- [NetBSD](https://en.wikipedia.org/wiki/NetBSD): 3.4, 4.5, 4.6, 12.4, 12.6
- [NetHack](https://en.wikipedia.org/wiki/NetHack): 17.6, 18.20
- [OpenSSH](https://en.wikipedia.org/wiki/OpenSSH): 16.3
- [Plan 9](https://en.wikipedia.org/wiki/Plan_9_from_Bell_Labs): 3.5, 13.7, 15.6
- [PuTTY](https://en.wikipedia.org/wiki/PuTTY): 10.5, 14.5
- [Raku](https://en.wikipedia.org/wiki/Raku_(programming_language)): 17.2, 17.8, 18.1, 18.2, 18.3, 18.4, 18.8, 18.9, 18.15, 18.19, 18.21, 18.22, 18.23, 18.24, 19.1, 19.2, 19.9
- raku++: 18.22, 20
- [Rakudo](https://en.wikipedia.org/wiki/Rakudo): 18.1, 18.15, 18.22, 18.24
- reptyr: 17.7, 17.9, 20
- [Rogue](https://en.wikipedia.org/wiki/Rogue_(video_game)): 12.1, 20
- [rxvt / rxvt-unicode](https://en.wikipedia.org/wiki/Rxvt): 10.1, 10.2, 10.4, 13.6, 14.2
- [S-Lang](https://en.wikipedia.org/wiki/S-Lang): 12.5
- [script](https://en.wikipedia.org/wiki/Script_(Unix)): 1.5, 17.6, 17.9, 18.13, 18.18, 18.20, 18.22
- socat: 18.15, 18.24
- [SSH](https://en.wikipedia.org/wiki/Secure_Shell): 4.5, 10.4, 11.3, 14.5, 14.6, 16.2, 16.3, 17.7, 18.7, 20
- st: 14.2
- [strace](https://en.wikipedia.org/wiki/Strace): 17.6, 17.9
- [STREAMS](https://en.wikipedia.org/wiki/STREAMS): 1.3, 3.5, 5.2, 20
- [Svelte](https://en.wikipedia.org/wiki/Svelte): 19.1
- svg-term-cli: 18.20
- [System III](https://en.wikipedia.org/wiki/UNIX_System_III): 5.1
- [System V](https://en.wikipedia.org/wiki/UNIX_System_V): 1.3, 3.5, 4.2, 4.4, 5.1, 5.2, 5.3, 5.4, 11.2, 12.2, 12.3, 12.4, 20
- [telnet](https://en.wikipedia.org/wiki/Telnet): 1.5, 4.4, 16.1, 16.2
- [Terminal.app](https://en.wikipedia.org/wiki/Terminal_(macOS)): 14.4
- termtosvg: 18.20
- tic, infocmp, tput, toe: 11.2, 11.3, 12.3
- [tmux](https://en.wikipedia.org/wiki/Tmux): 1.5, 1.8, 7.3, 9.3, 10.4, 10.6, 11.3, 14.4, 15.3, 15.4, 17.5, 17.7, 18.1, 18.5, 18.7, 18.8, 18.11, 18.13, 18.14, 18.16, 18.22, 20
- [ttyrec](https://en.wikipedia.org/wiki/Ttyrec): 17.6, 17.9, 18.20, 18.25, 20
- tuios: 1.5, 14.7, 15.4, 17.5, 18.1, 18.4, 18.5, 18.13, 18.14, 18.15, 18.16, 18.17, 18.19, 18.20, 18.22, 18.23, 18.24, 18.25, 19.4, 19.5, 19.6, 19.7, 19.8, 19.9, 20
- tuios-web: 18.23, 19.5
- [Unix (Research editions)](https://en.wikipedia.org/wiki/Research_Unix): 1.2, 1.3, 2.5, 3.2, 3.3, 3.4, 3.5, 4.1, 4.3, 5.2, 20
- [util-linux](https://en.wikipedia.org/wiki/Util-linux): 6.5, 17.6, 18.18
- v86: 18.23
- VHS (Charm): 18.20, 18.25, 20
- [vi / vim](https://en.wikipedia.org/wiki/Vi_(text_editor)): 4.1, 7.3, 7.7, 8.3, 10.3, 10.4, 11.1, 11.2, 12.6, 13.10, 14.3, 14.7, 18.5, 18.8, 18.12, 18.17, 18.22, 18.23
- [VS Code](https://en.wikipedia.org/wiki/Visual_Studio_Code): 14.7
- VTE: 10.1, 10.2, 10.4, 10.5, 10.9, 13.11, 14.2
- WezTerm: 10.4, 10.6, 10.8, 13.8, 13.10, 13.11, 14.4, 14.6, 15.4
- [Windows Terminal](https://en.wikipedia.org/wiki/Windows_Terminal): 9.6, 10.4, 10.6, 10.9, 13.3, 13.10, 13.11, 14.5
- [WSL](https://en.wikipedia.org/wiki/Windows_Subsystem_for_Linux): 14.5
- [X Window System](https://en.wikipedia.org/wiki/X_Window_System): 10.2, 13.6, 13.11, 14.1, 14.2, 20
- [xterm](https://en.wikipedia.org/wiki/Xterm): 1.1, 1.5, 2.4, 4.5, 5.5, 7.3, 8.2, 8.7, 9.3, 9.4, 9.5, 9.7, 10.1, 10.2, 10.3, 10.4, 10.6, 10.8, 11.2, 11.3, 11.4, 12.3, 12.5, 13.3, 13.6, 13.7, 13.10, 14.1, 14.2, 14.3, 14.7, 15.5, 18.5, 18.6, 18.8, 18.9, 18.18, 18.19, 18.20, 18.23, 19.4, 19.5, 20
- xterm-pty: 18.23
- xterm.js: 14.7, 18.20, 18.23, 19.4, 19.5
- Zellij: 15.4
- [zsh](https://en.wikipedia.org/wiki/Z_shell): 1.4, 10.3, 10.4, 12.6, 18.11, 18.14, 18.15, 18.18

## Standards and specifications

- [ANSI X3.4 (ASCII)](https://en.wikipedia.org/wiki/ASCII): 2.1, 2.4, 2.5, 8.4, 9.1, 13.7, 16.1, 18.21, 20
- [ANSI X3.64](https://en.wikipedia.org/wiki/ANSI_escape_code): 1.7, 8.5, 9.2, 20
- asciicast: 17.6, 18.18, 18.19, 18.20, 20
- COOP and COEP: 18.23, 19.5
- [CP437](https://en.wikipedia.org/wiki/Code_page_437): 13.4
- [DEC Special Graphics](https://en.wikipedia.org/wiki/DEC_Special_Graphics): 8.5, 9.1, 13.2
- [ECMA-35 / ISO 2022](https://en.wikipedia.org/wiki/ISO%2FIEC_2022): 2.1, 9.1, 13.2, 13.3, 20
- [ECMA-48 / ISO 6429](https://en.wikipedia.org/wiki/ANSI_escape_code): 1.7, 5.5, 6.2, 9.2, 9.3, 9.4, 9.5, 10.1, 15.2, 20
- FIPS 86: 9.2
- [ISO 8859](https://en.wikipedia.org/wiki/ISO%2FIEC_8859): 8.6, 13.4, 13.6
- [ITA2 (Baudot–Murray)](https://en.wikipedia.org/wiki/Baudot_code): 2.1
- JSPI: 19.7, 19.9
- kitty graphics protocol: 9.3, 10.6, 14.6
- kitty keyboard protocol: 1.8, 7.3, 10.8, 11.3, 15.1
- OSC 52 clipboard: 9.7, 10.4, 18.7
- OSC 8 hyperlinks: 9.5, 10.5, 20
- [POSIX](https://en.wikipedia.org/wiki/POSIX): 1.6, 2.5, 3.3, 3.4, 4.2, 4.5, 4.6, 5.3, 5.5, 7, 13.8, 14.5, 18.23, 20
- [PSF (PC Screen Font)](https://en.wikipedia.org/wiki/PC_Screen_Font): 6.2, 13.5
- [ReGIS](https://en.wikipedia.org/wiki/ReGIS): 8.5, 8.6, 10.6, 20
- RFC 4254 (SSH): 16.3
- RFC 854 (Telnet): 16.1
- RFC 89: 2.7
- [RS-232](https://en.wikipedia.org/wiki/RS-232): 2.3, 20
- [Single UNIX Specification](https://en.wikipedia.org/wiki/Single_UNIX_Specification): 1.2, 4.4, 4.6, 5.4, 6.4, 12.4, 20
- [Sixel](https://en.wikipedia.org/wiki/Sixel): 8.6, 9.3, 10.6, 13.3, 14.2, 14.5
- T.416 (ITU-T): 9.4, 10.1
- [termcap](https://en.wikipedia.org/wiki/Termcap): 1.7, 4.1, 8.3, 11.1, 11.2, 12.1, 20
- [terminfo](https://en.wikipedia.org/wiki/Terminfo): 1.7, 10.1, 11.1, 11.2, 11.3, 11.4, 12.2, 12.3, 12.5, 13.2, 14.3, 18.5, 20
- [termios](https://en.wikipedia.org/wiki/POSIX_terminal_interface): 1.4, 2.3, 2.5, 3.3, 4.3, 4.6, 5.1, 5.2, 5.3, 6.3, 7.2, 7.6, 7.7, 16.3, 17.3, 18.1, 18.2, 18.3, 18.22, 20
- [Unicode](https://en.wikipedia.org/wiki/Unicode): 10.6, 13.2, 13.5, 13.6, 13.7, 13.8, 13.10, 14.2, 17.8, 18.1, 18.8, 18.21
- [UTF-8](https://en.wikipedia.org/wiki/UTF-8): 6.2, 7.3, 7.6, 9.1, 9.3, 10.2, 12.3, 13.2, 13.6, 13.7, 17.8, 18.1, 18.9, 18.11, 18.17, 18.18, 18.24, 18.25, 20
- WASI: 18.23, 19.7
- [Web Workers](https://en.wikipedia.org/wiki/Web_worker): 18.23, 19.1
- [WebAssembly](https://en.wikipedia.org/wiki/WebAssembly): 14.7, 15.4, 18.22, 18.23, 18.24, 18.25, 19.1, 19.2, 19.3, 19.4, 19.5, 19.6, 19.7, 19.9
- X/Open Curses: 5.5, 12.4
- [XLFD](https://en.wikipedia.org/wiki/X_logical_font_description): 13.6

