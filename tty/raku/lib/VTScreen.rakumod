unit module VTScreen;

# A pen is the set of attributes that SGR changes. Cells keep the pen
# that was current when they were written. Pens are shared, not copied.
class Pen is export {
    has Str  $.fg = '';      # '' = default, else '31', '38;5;208', ...
    has Str  $.bg = '';
    has Bool $.bold = False;
    has Bool $.italic = False;
    has Bool $.underline = False;
    has Bool $.inverse = False;

    method sgr(--> Str) {       # the SGR parameters that draw this pen
        my @p = 0;
        @p.push: 1 if $!bold;      @p.push: 3 if $!italic;
        @p.push: 4 if $!underline; @p.push: 7 if $!inverse;
        @p.push: $!fg if $!fg;     @p.push: $!bg if $!bg;
        @p.join(';');
    }

    # Apply the parameters of one "CSI ... m" and return the new pen.
    method apply(@p is copy --> Pen) {
        @p = 0 unless @p;
        my %a = :$!fg, :$!bg, :$!bold, :$!italic, :$!underline, :$!inverse;
        while @p {
            given @p.shift {
                when 0  { %a = fg => '', bg => '' }
                when 1  { %a<bold> = True }
                when 3  { %a<italic> = True }
                when 4  { %a<underline> = True }
                when 7  { %a<inverse> = True }
                when 22 { %a<bold> = False }
                when 23 { %a<italic> = False }
                when 24 { %a<underline> = False }
                when 27 { %a<inverse> = False }
                when (30..37) | (90..97) { %a<fg> = ~$_ }
                when (40..47) | (100..107) { %a<bg> = ~$_ }
                when 39 { %a<fg> = '' }
                when 49 { %a<bg> = '' }
                when 38 | 48 {            # 38;5;n or 38;2;r;g;b
                    my $k = $_ == 38 ?? 'fg' !! 'bg';
                    my $mode = @p.shift // 0;
                    my @rest = $mode == 5 ?? @p.splice(0, 1)
                            !! $mode == 2 ?? @p.splice(0, 3) !! ();
                    %a{$k} = ($_, $mode, |@rest).join(';');
                }
            }
        }
        Pen.new(|%a);
    }
}

my constant DEFAULT = Pen.new;

class Cell is export {
    has Str $.ch  = ' ';
    has Pen $.pen = DEFAULT;
}
my constant BLANK = Cell.new;

class Screen is export {
    has Int $.rows;
    has Int $.cols;
    has @.grid;              # rows of Cells: the visible screen
    has @.scrollback;        # lines that scrolled off the top
    has Int $.max-scrollback = 1000;
    has Int $.row = 0;       # cursor, 0-based
    has Int $.col = 0;
    has Bool $!wrap-next = False;   # the "pending wrap" state (13.8)
    has Pen $!pen = DEFAULT;
    has Int $!top = 0;              # scrolling region
    has Int $!bottom;
    has @!saved;                    # DECSC: row, col, pen
    has @!main;                     # main grid while the alternate is shown
    has Bool $.alt = False;
    has Bool $.cursor-visible = True;
    has Str $.title = '';
    has &.reply is rw = -> $ { };   # where answers to queries go

    # parser state
    has Str $!state = 'ground';
    has Str $!buf = '';

    submethod TWEAK { $!bottom = $!rows - 1; @!grid = self!blank-grid }

    method !blank-line { [BLANK xx $!cols] }
    method !blank-grid { [self!blank-line xx $!rows] }

    # ---- the parser: one character at a time ------------------------------
    # .ords, not .comb: "\r\n" is a single grapheme in Raku.
    method feed(Str $s) { self!char(.chr) for $s.ords; self }

    method !char(Str $c) {
        given $!state {
            when 'ground' {
                if $c eq "\e"   { $!state = 'escape'; $!buf = '' }
                elsif $c.ord < 0x20 || $c.ord == 0x7f { self!control($c) }
                else            { self!print($c) }
            }
            when 'escape' {
                if    $c eq '[' { $!state = 'csi' }
                elsif $c eq ']' { $!state = 'osc' }
                elsif $c eq 'P' | '_' | '^' { $!state = 'string' }
                elsif $c eq '(' | ')' | '#' | ' ' { $!state = 'esc-int' }
                else            { $!state = 'ground'; self!esc($c) }
            }
            when 'esc-int' { $!state = 'ground' }   # charset etc.: ignored
            when 'csi' {
                if $c.ord ~~ 0x40..0x7e {
                    $!state = 'ground'; self!csi($!buf, $c);
                }
                elsif $c eq "\e" { $!state = 'escape'; $!buf = '' }
                else { $!buf ~= $c }
            }
            when 'osc' | 'string' {
                if $c eq "\a" {
                    self!osc($!buf) if $!state eq 'osc';
                    $!state = 'ground';
                }
                elsif $c eq "\e" { $!state = $!state ~ '-esc' }
                else { $!buf ~= $c }
            }
            when 'osc-esc' | 'string-esc' {      # ESC \ ends the string
                self!osc($!buf) if $!state eq 'osc-esc';
                $!state = 'ground';
            }
        }
    }

    method !control($c) {
        given $c.ord {
            when 0x08 { $!col-- if $!col > 0; $!wrap-next = False }
            when 0x09 { $!col = min($!cols - 1, ($!col div 8 + 1) * 8) }
            when 0x0a | 0x0b | 0x0c { self!linefeed }
            when 0x0d { $!col = 0; $!wrap-next = False }
            default   { }                    # BEL and the rest: ignored
        }
    }

    method !esc($c) {
        given $c {
            when '7' { @!saved = $!row, $!col, $!pen }
            when '8' { ($!row, $!col, $!pen) = @!saved if @!saved }
            when 'D' { self!linefeed }
            when 'E' { $!col = 0; self!linefeed }
            when 'M' { self!reverse-index }
            when 'c' { self.reset }
        }
    }

    method !print($c) {
        if $!wrap-next { $!col = 0; self!linefeed; $!wrap-next = False }
        @!grid[$!row][$!col] = Cell.new(ch => $c, pen => $!pen);
        if $!col == $!cols - 1 { $!wrap-next = True } else { $!col++ }
    }

    method !linefeed {
        $!wrap-next = False;
        if $!row == $!bottom { self.scroll-up(1) }
        elsif $!row < $!rows - 1 { $!row++ }
    }
    method !reverse-index {
        if $!row == $!top { self.scroll-down(1) } elsif $!row > 0 { $!row-- }
    }

    # Scroll the region up: lines leave at the top. On the main screen,
    # a region that starts at the top row feeds the scrollback, as in xterm.
    method scroll-up(Int $n) {
        for ^$n {
            my $gone = @!grid.splice($!top, 1)[0];
            @!grid.splice($!bottom, 0, (self!blank-line,));
            if $!top == 0 && !$!alt {
                @!scrollback.push: $gone;
                @!scrollback.shift if @!scrollback > $!max-scrollback;
            }
        }
    }
    method scroll-down(Int $n) {
        for ^$n {
            @!grid.splice($!bottom, 1);
            @!grid.splice($!top, 0, (self!blank-line,));
        }
    }

    method !csi(Str $body, Str $final) {
        my $private = $body.starts-with('?') || $body.starts-with('>');
        my $lead = $private ?? $body.substr(0, 1) !! '';
        my @p = $body.substr($lead.chars).split(';')
                     .map({ $_ eq '' ?? 0 !! +$_ });
        my $n = max(1, @p[0] // 1);        # the usual "count" parameter
        $!wrap-next = False unless $final eq 'm';
        given $final {
            when 'A' { $!row = max($!top, $!row - $n) }
            when 'B' { $!row = min($!bottom, $!row + $n) }
            when 'C' { $!col = min($!cols - 1, $!col + $n) }
            when 'D' { $!col = max(0, $!col - $n) }
            when 'E' { $!row = min($!bottom, $!row + $n); $!col = 0 }
            when 'F' { $!row = max($!top, $!row - $n); $!col = 0 }
            when 'G' { $!col = ($n - 1) min ($!cols - 1) }
            when 'd' { $!row = ($n - 1) min ($!rows - 1) }
            when 'H' | 'f' {
                $!row = (max(1, @p[0] // 1) - 1) min ($!rows - 1);
                $!col = (max(1, @p[1] // 1) - 1) min ($!cols - 1);
            }
            when 'J' { self.erase-display(@p[0] // 0) }
            when 'K' { self.erase-line(@p[0] // 0) }
            when 'X' { self!fill($!row, $!col, $!col + $n - 1) }
            when '@' { my @l := @!grid[$!row];
                       @l.splice($!col, 0, BLANK xx $n); @l.splice($!cols) }
            when 'P' { my @l := @!grid[$!row];
                       @l.splice($!col, $n); @l.append(BLANK xx $n) }
            when 'L' | 'M' {
                if $!top <= $!row <= $!bottom {
                    my $t = $!top; $!top = $!row;
                    $final eq 'L' ?? self.scroll-down($n)
                                  !! self!scroll-region-up($n);
                    $!top = $t; $!col = 0;
                }
            }
            when 'S' { self.scroll-up($n) }
            when 'T' { self.scroll-down($n) }
            when 'm' { $!pen = $!pen.apply(@p) unless $private }
            when 'r' {
                $!top    = (max(1, @p[0] // 1) - 1);
                $!bottom = ((@p[1] || $!rows) - 1) min ($!rows - 1);
                ($!row, $!col) = 0, 0;
            }
            when 'h' | 'l' { self!mode($lead, @p, $final eq 'h') }
            when 'n' {
                &!reply("\e[{$!row + 1};{$!col + 1}R") if @p[0] == 6;
            }
            when 'c' { &!reply("\e[?1;2c") unless $private }
        }
    }

    # Scrolling caused by DL never feeds the scrollback.
    method !scroll-region-up($n) {
        for ^$n {
            @!grid.splice($!top, 1);
            @!grid.splice($!bottom, 0, (self!blank-line,));
        }
    }

    method !mode($lead, @p, Bool $on) {
        return unless $lead eq '?';
        for @p {
            when 25   { $!cursor-visible = $on }
            when 1049 { $on ?? self.enter-alt !! self.leave-alt }
        }
    }

    method enter-alt {
        return if $!alt;
        @!saved = $!row, $!col, $!pen;
        @!main = @!grid; @!grid = self!blank-grid; $!alt = True;
    }
    method leave-alt {
        return unless $!alt;
        @!grid = @!main; $!alt = False;
        ($!row, $!col, $!pen) = @!saved;
    }

    method !osc(Str $s) {
        my ($code, $text) = $s.split(';', 2);
        $!title = $text // '' if $code eq '0' | '2';
    }

    method !fill($r, $from, $to) {
        @!grid[$r][$_] = Cell.new(pen => Pen.new(bg => $!pen.bg))
            for max(0, $from) .. min($!cols - 1, $to);
    }
    method erase-line($mode) {
        given $mode {
            when 0 { self!fill($!row, $!col, $!cols - 1) }
            when 1 { self!fill($!row, 0, $!col) }
            when 2 { self!fill($!row, 0, $!cols - 1) }
        }
    }
    method erase-display($mode) {
        given $mode {
            when 0 { self.erase-line(0);
                     self!fill($_, 0, $!cols) for $!row ^.. $!rows - 1 }
            when 1 { self.erase-line(1); self!fill($_, 0, $!cols) for ^$!row }
            when 2 { self!fill($_, 0, $!cols) for ^$!rows }
            when 3 { @!scrollback = () }
        }
    }

    method reset {
        @!grid = self!blank-grid; ($!row, $!col) = 0, 0; $!pen = DEFAULT;
        $!top = 0; $!bottom = $!rows - 1; $!alt = False;
    }

    # ---- reading the buffer back -------------------------------------
    # Plain text of one grid line, without trailing blanks.
    sub text-of(@line) { @line.map(*.ch).join.trim-trailing }

    method text(--> Str)  { @!grid.map(&text-of).join("\n") }
    method line(Int $r)   { text-of(@!grid[$r]) }
    method history(--> Str) {
        (|@!scrollback, |@!grid).map(&text-of).join("\n");
    }

    # The same with escape sequences, like "tmux capture-pane -e".
    method ansi-line(Int $r --> Str) {
        my $out = ''; my $sgr = '0';
        for @!grid[$r].list -> $cell {
            if $cell.pen.sgr ne $sgr {
                $sgr = $cell.pen.sgr; $out ~= "\e[{$sgr}m";
            }
            $out ~= $cell.ch;
        }
        $sgr eq '0' ?? $out.trim-trailing !! $out ~ "\e[0m";
    }

    # ---- resizing: keep the text, cut or pad the lines ---------------
    method resize(Int $rows, Int $cols) {
        for @!grid, @!scrollback -> @lines {
            for @lines -> @l {
                @l.splice($cols) if @l > $cols;
                @l.append(BLANK xx ($cols - @l)) if @l < $cols;
            }
        }
        while @!grid > $rows {         # shrink: push lines into history
            if $!row > 0 { @!scrollback.push: @!grid.shift; $!row-- }
            else { @!grid.pop }
        }
        @!grid.push([BLANK xx $cols]) while @!grid < $rows;
        ($!rows, $!cols) = $rows, $cols;
        ($!top, $!bottom) = 0, $rows - 1;
        $!row min= $rows - 1; $!col min= $cols - 1;
    }
}
