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
