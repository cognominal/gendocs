unit module Render;
use VTScreen;

# What is on the real terminal, cell by cell, so that each frame
# sends only the cells that changed: what curses calls "curscr".
class Renderer is export {
    has Int $.top  = 0;       # where the pane starts on the real screen
    has Int $.left = 0;
    has @!front;              # [row][col] = "sgr|char" last drawn
    has Int $.sent is rw = 0; # bytes written, to watch the savings

    method invalidate { @!front = () }

    method frame(Screen $s --> Str) {
        my $out = '';
        my $pen = '';
        for ^$s.rows -> $r {
            my @line := $s.grid[$r];
            my $cursor-ok = False;     # is the real cursor where we write?
            for ^$s.cols -> $c {
                my $cell = @line[$c];
                my $key = $cell.pen.sgr ~ '|' ~ $cell.ch;
                if (@!front[$r][$c] // '') eq $key {
                    $cursor-ok = False; next;
                }
                @!front[$r][$c] = $key;
                $out ~= "\e[{$!top + $r + 1};{$!left + $c + 1}H"
                    unless $cursor-ok;
                if $cell.pen.sgr ne $pen {
                    $pen = $cell.pen.sgr; $out ~= "\e[{$pen}m";
                }
                $out ~= $cell.ch;
                $cursor-ok = True;
            }
        }
        $out ~= "\e[0m" if $pen && $pen ne '0';
        # finally put the cursor where the program left it
        $out ~= "\e[{$!top + $s.row + 1};{$!left + $s.col + 1}H";
        $out ~= $s.cursor-visible ?? "\e[?25h" !! "\e[?25l";
        $!sent += $out.encode.bytes;
        $out;
    }
}
