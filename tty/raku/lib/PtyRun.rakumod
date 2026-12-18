unit module PtyRun;
use NativeCall;
use TermBuf;

sub posix_openpt(int32 --> int32) is native {*}
sub grantpt(int32 --> int32)      is native {*}
sub unlockpt(int32 --> int32)     is native {*}
sub ptsname(int32 --> Str)        is native {*}
sub read(int32, Buf, size_t --> ssize_t)  is native {*}
sub write(int32, Blob, size_t --> ssize_t) is native {*}
sub close(int32 --> int32)        is native {*}

constant O_RDWR   = 2;
constant O_NOCTTY = 0o400;

# Where the last complete UTF-8 character ends. Raku's streaming
# decoder would hold back the last character (a combining mark could
# follow it), which would delay the echo of the last key typed.
sub utf8-boundary(Blob $b --> Int) {
    my $i = $b.elems;
    for 1..min(3, $b.elems) -> $k {          # look back at most 3 bytes
        my $byte = $b[$b.elems - $k];
        next if $byte +& 0xC0 == 0x80;        # continuation byte
        my $len = $byte >= 0xF0 ?? 4 !! $byte >= 0xE0 ?? 3
               !! $byte >= 0xC0 ?? 2 !! 1;
        return $len > $k ?? $b.elems - $k !! $b.elems;
    }
    $i;
}

class Pty is export {
    has Int $.master;
    has Str $.slave-name;
    has Proc::Async $.proc;
    # A preserving supplier keeps what is emitted until someone taps it.
    has Supplier $!out = Supplier::Preserving.new;

    # Open a pty pair, size it, and start @cmd on the slave side.
    method spawn(*@cmd, Int :$rows = 24, Int :$cols = 80,
                 Str :$term = 'xterm-256color') {
        my $m = posix_openpt(O_RDWR +| O_NOCTTY);
        $m >= 0 && grantpt($m) == 0 && unlockpt($m) == 0
            or die "cannot create a pty";
        my $name = ptsname($m);
        set-term-size($m, $rows, $cols);    # the size lives in the kernel

        # setsid(1) -c: new session, and make fd 0 (our slave) its
        # controlling terminal. The child sees a real tty on 0, 1 and 2.
        my $slave = open $name, :rw;
        my $proc = Proc::Async.new('setsid', '-c', |@cmd);
        $proc.bind-stdin($slave);
        $proc.bind-stdout($slave);
        $proc.bind-stderr($slave);
        my %env = %*ENV; %env<TERM> = $term;
        my $promise = $proc.start(ENV => %env);
        $slave.close;        # only the child keeps the slave open now
        my $pty = self.bless(master => $m, slave-name => $name, :$proc);
        $pty!reader($promise);
    }

    # A thread that reads the master and emits strings. read() returns
    # an error (EIO) once every slave descriptor is closed.
    method !reader($promise) {
        my $m = $!master; my $out = $!out;
        start {
            my $buf = Buf.allocate(4096);
            my $pending = Buf.new;          # an incomplete UTF-8 sequence
            loop {
                my $n = read($m, $buf, 4096);
                last if $n <= 0;
                my $bytes = $pending ~ $buf.subbuf(0, $n);
                my $cut = utf8-boundary($bytes);
                $pending = $bytes.subbuf($cut);
                $out.emit: $bytes.subbuf(0, $cut).decode('utf8-c8');
            }
            await $promise;
            $out.done;
        }
        self;
    }

    method output(--> Supply) { $!out.Supply }
    method send($s) {                    # a Str, or raw bytes as a Blob
        my $b = $s ~~ Blob ?? $s !! $s.encode;
        write($!master, $b, $b.bytes);
    }
    method resize(Int $rows, Int $cols) {
        set-term-size($!master, $rows, $cols);
    }
    method close { close($!master) }
}
