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
