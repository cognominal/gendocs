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
