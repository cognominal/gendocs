unit module Tuios;
use JSON::Fast;

# The socket of a tuios daemon: the default one, or a named one
# started with "tuios --server NAME".
sub socket-path(Str $server? --> IO::Path) is export {
    my $run = (%*ENV<XDG_RUNTIME_DIR> // "/run/user/{+$*USER}").IO;
    $server ?? $run.add("tuios/servers/$server/tuios.sock")
            !! $run.add('tuios/tuios.sock');
}

# One connection to the daemon. The protocol is one JSON object per
# line each way; replies carry the id of their request, so several
# requests can be in flight on one connection.
class Connection is export {
    has Proc::Async $.sock;           # socat, holding the socket for us
    has Int $!next-id = 0;
    has %!waiting;                    # id => Vow of the reply's Promise
    has %!verb;                       # id => verb, to spot stream-pane
    # The reader runs on another thread than the callers. A Raku hash
    # must not be changed by two threads at once, so both take this lock.
    has Lock $!lock = Lock.new;
    has Supplier $!events = Supplier.new;
    # Frames arrive right behind the stream-pane reply, often before
    # the caller has tapped .frames: a preserving Supplier keeps them.
    has Supplier $!frames = Supplier::Preserving.new;
    has Buf $!buf = Buf.new;
    has Bool $!binary = False;        # after stream-pane: binary frames

    method connect(Str :$server --> Connection) {
        my $sock = Proc::Async.new(:w, 'socat', '-',
                                   'UNIX-CONNECT:' ~ socket-path($server));
        my $c = self.bless(:$sock);
        $c!read;
        $sock.start;
        $c.call('hello', client => 'raku-tutorial', protocol => 1);
        $c;
    }

    # Bytes arrive in pieces of any size: keep what is not yet a full
    # line (or frame) in $!buf for the next piece.
    method !read {
        $!sock.stdout(:bin).tap: -> $bytes {
            $!buf.append: $bytes;
            loop {
                if $!binary {
                    last if $!buf.elems < 5;
                    my $len = $!buf.read-uint32(1, BigEndian);
                    last if $!buf.elems < 5 + $len;
                    $!frames.emit: (chr($!buf[0]), $!buf.subbuf(5, $len));
                    $!buf = $!buf.subbuf(5 + $len);
                }
                else {
                    my $nl = (^$!buf.elems).first({ $!buf[$_] == 10 });
                    last without $nl;
                    my $line = $!buf.subbuf(0, $nl).decode;
                    $!buf = $!buf.subbuf($nl + 1);
                    self!message(from-json $line);
                }
            }
        }, done => { $!events.done; $!frames.done };
    }

    method !message(%m) {
        my ($vow, $verb) = $!lock.protect: {
            %m<id>.defined
                ?? (%!waiting{%m<id>}:delete, %!verb{%m<id>}:delete)
                !! (Nil, Nil)
        };
        if $vow {
            # the reply to stream-pane is the last line: frames follow
            $!binary = True if $verb eq 'stream-pane' and not %m<error>;
            %m<error> ?? $vow.break(%m<error>) !! $vow.keep(%m<result>);
        }
        else { $!events.emit(%m) }    # a line with no request: an event
    }

    # Send a request; the Promise is kept with the result, or broken
    # with the error object ({code, message, hint}).
    method request(Str $verb, *%params --> Promise) {
        my $id = $!lock.protect: { ++$!next-id };
        my $p = Promise.new;
        $!lock.protect: { %!waiting{$id} = $p.vow; %!verb{$id} = $verb };
        $!sock.print: to-json({ :$id, :$verb, :%params }, :!pretty) ~ "\n";
        $p;
    }
    method call(Str $verb, *%params) { await self.request($verb, |%params) }

    method events(--> Supply) { $!events.Supply }
    method frames(--> Supply) { $!frames.Supply }

    # Send a frame on a stream-pane connection: I (input) or L (lease).
    method send-frame(Str $type, Blob $payload) {
        my $head = Buf.new($type.ord);
        $head.write-uint32(1, $payload.elems, BigEndian);
        $!sock.write: $head ~ $payload;
    }
    method close { $!sock.close-stdin }
}
