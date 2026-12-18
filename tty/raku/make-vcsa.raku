#!/usr/bin/env raku
# Write a small /dev/vcsa-style file, to try vcsa.raku without root:
# 3 rows of 10 columns, cursor at column 3 of row 2, grey on blue.
my @rows = 'hello', 'world', '';
my $b = Buf.new(3, 10, 2, 1);           # rows, cols, cursor x, cursor y
for @rows -> $text {
    $b.push: |(.ord, 0x17) for $text.fmt('%-10s').comb;
}
spurt 'fake.vcsa', $b;
