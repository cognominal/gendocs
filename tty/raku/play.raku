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
