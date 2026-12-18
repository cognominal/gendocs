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
