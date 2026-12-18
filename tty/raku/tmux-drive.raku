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
