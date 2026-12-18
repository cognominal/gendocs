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
