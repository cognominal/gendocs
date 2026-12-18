unit module TermBuf;
use NativeCall;
use Term::termios;

# --- writing --------------------------------------------------------------
constant ESC is export = "\e";
constant CSI is export = "\e[";
constant OSC is export = "\e]";
constant ST  is export = "\e\\";

sub out(*@s) is export { $*OUT.print: @s.join; $*OUT.flush }
sub csi(Str $final, *@p) is export { CSI ~ @p.join(';') ~ $final }

sub goto(Int $row, Int $col) is export { csi 'H', $row, $col }  # 1-based
sub sgr(*@p)                 is export { csi 'm', |@p }

# --- raw mode -------------------------------------------------------------
# Run &code with the terminal in raw mode; always restore it afterwards.
sub with-raw(&code, Int :$fd = 0) is export {
    my $saved = Term::termios.new(:$fd).getattr;
    my $raw   = Term::termios.new(:$fd).getattr;
    $raw.makeraw;
    $raw.cc_VMIN  = 0;      # read() may return nothing...
    $raw.cc_VTIME = 1;      # ...after 0.1 s without input
    $raw.setattr(:FLUSH);
    LEAVE $saved.setattr(:DRAIN);
    code();
}

# --- reading bytes with a timeout -------------------------------------------
sub read(int32, Buf, size_t --> ssize_t) is native {*}

# One read(2) on fd 0. Returns an empty Buf when VTIME expires.
sub read-some(Int $max = 256 --> Buf) is export {
    my $buf = Buf.allocate($max);
    my $n = read(0, $buf, $max);
    $n > 0 ?? $buf.subbuf(0, $n) !! Buf.new;
}

# Send a query and collect the reply until it matches $done
# (a regex) or $timeout seconds pass. Must be called in raw mode.
sub query(Str $q, Regex $done, Real :$timeout = 1 --> Str) is export {
    out $q;
    my $reply = '';
    my $end = now + $timeout;
    while now < $end {
        $reply ~= read-some().decode('latin-1');
        return $reply if $reply ~~ $done;
    }
    $reply;            # incomplete or no answer: the caller decides
}

# --- window size ----------------------------------------------------------
class winsize is repr('CStruct') {
    has uint16 $.rows; has uint16 $.cols;
    has uint16 $.xpixel; has uint16 $.ypixel;
}
sub ioctl(int32, ulong, winsize --> int32) is native {*}
constant TIOCGWINSZ = 0x5413;      # Linux value
constant TIOCSWINSZ = 0x5414;

sub term-size(Int $fd = 1) is export {
    my $ws = winsize.new;
    ioctl($fd, TIOCGWINSZ, $ws) == 0 or die "TIOCGWINSZ failed";
    $ws;
}
sub set-term-size(Int $fd, Int $rows, Int $cols) is export {
    ioctl($fd, TIOCSWINSZ, winsize.new(:$rows, :$cols)) == 0
        or die "TIOCSWINSZ failed";
}
