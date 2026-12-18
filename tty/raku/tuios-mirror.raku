#!/usr/bin/env raku
# Mirror one tuios pane into our own emulator (VTScreen) from its raw
# byte stream, type into it, then compare our screen with what tuios
# says the pane shows. Any difference is a bug in one of the two.
use lib $*PROGRAM.parent.add('lib');
use Tuios;
use VTScreen;

sub MAIN(Str :$server = 'tutorial', Str :$session = 'demo',
         Str :$window = 'sh', Str :$type = "echo mirrored\r") {
    my $t = Connection.connect(:$server);          # for stream-pane
    my $r = $t.call('stream-pane', :$session, :$window);
    note "stream from seq $r<seq>, $r<cols>x$r<rows>, mode $r<mode>";

    my Screen $s;
    # Output frames cut the byte stream anywhere, even inside a UTF-8
    # character: a streaming decoder keeps the unfinished bytes.
    my $utf8 = Encoding::Registry.find('utf-8').decoder;
    sub write(Blob $b) {
        $utf8.add-bytes($b);
        $s.feed($utf8.consume-available-chars);
    }
    my $seq;
    react {
        whenever $t.frames -> ($type, $p) {
            given $type {
                when 'S' {                          # reset and repaint
                    $seq = $p.read-uint64(0, BigEndian);
                    $s = Screen.new(cols => $p.read-uint16(8, BigEndian),
                                    rows => $p.read-uint16(10, BigEndian));
                    write $p.subbuf(12);
                }
                when 'O' { $seq = $p.read-uint64(0, BigEndian);
                           write $p.subbuf(8) }
                when 'R' { $s.resize($p.read-uint16(10, BigEndian),
                                     $p.read-uint16(8, BigEndian)) }
                when 'E' { note "refused: ", $p.decode }
                when 'X' { note "ended: ", $p.decode; done }
                default  { }                        # a newer frame type
            }
        }
        whenever Promise.in(0.5) {                  # after the snapshot
            $t.send-frame('I', $type.encode);       # type, as keys
        }
        whenever Promise.in(2) { done }
    }
    $t.close;

    # What does tuios itself say is on the screen?
    my $c = Connection.connect(:$server);
    my @theirs = $c.call('capture-pane', :$session, :$window)<content>
                   .lines;
    $c.close;
    my @ours = $s.text.lines;
    say "ours after seq $seq:";
    say "  │$_" for @ours.grep(*.chars).tail(4);
    my @diff = (^max(@ours, @theirs)).grep: {
        (@ours[$_] // '').trim-trailing ne (@theirs[$_] // '').trim-trailing
    };
    say @diff ?? "{+@diff} lines differ, first at row {@diff[0]}:\n"
                   ~ "  ours:   {@ours[@diff[0]].raku}\n"
                   ~ "  theirs: {@theirs[@diff[0]].raku}"
              !! "identical: {+@theirs} rows";
}
