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
