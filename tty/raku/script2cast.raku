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
