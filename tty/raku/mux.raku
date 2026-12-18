#!/usr/bin/env raku
# mux.raku: run a command in a framed pane, like a one-pane tmux.
#   Ctrl-] c   save the pane's text to pane.txt (our "capture-pane")
#   Ctrl-] q   quit
use lib $*PROGRAM.parent.add('lib');
use TermBuf; use VTScreen; use PtyRun; use Render;

sub MAIN(*@cmd) {
    @cmd ||= %*ENV<SHELL> // 'sh';
    my $size = term-size(1);
    my ($rows, $cols) = $size.rows - 3, $size.cols - 2;  # frame + status

    my $screen = Screen.new(:$rows, :$cols);
    my $pty    = PtyRun::Pty.spawn(|@cmd, :$rows, :$cols);
    my $render = Renderer.new(top => 1, left => 1);
    $screen.reply = { $pty.send($_) };          # answer CSI 6n etc.

    sub frame-and-status($msg = '') {
        my $h = '─' x $cols;
        out "\e[H\e[2J", "┌$h┐";
        out goto($_ + 2, 1), '│', goto($_ + 2, $cols + 2), '│' for ^$rows;
        out goto($rows + 2, 1), "└$h┘";
        out goto($rows + 3, 1), "\e[7m mux: {@cmd} {$msg} \e[0m\e[K";
        $render.invalidate;
    }

    out "\e[?1049h";                            # our own alternate screen
    with-raw {
        frame-and-status;
        my $dirty = True;
        my $prefix = False;
        my $keys = Supplier.new;                 # a thread reads the keyboard
        start { loop { my $b = read-some(); $keys.emit($b) if $b } }
        react {
            whenever $pty.output -> $s { $screen.feed($s); $dirty = True }
            whenever $pty.output.Promise { done }          # child exited
            whenever Supply.interval(1/30) {               # at most 30 fps
                if $dirty {
                    out $render.frame($screen);
                    $dirty = False;
                }
            }
            whenever signal(SIGWINCH) {
                my $sz = term-size(1);
                ($rows, $cols) = $sz.rows - 3, $sz.cols - 2;
                $screen.resize($rows, $cols);
                $pty.resize($rows, $cols);     # the child gets SIGWINCH
                frame-and-status; $dirty = True;
            }
            whenever $keys.Supply -> $bytes {
                my $pass = Buf.new;      # for the child, in one write
                for $bytes.list -> $b {
                    if $prefix {
                        $prefix = False;
                        given $b.chr {
                            when 'q' { done }
                            when 'c' {
                                spurt 'pane.txt', $screen.history ~ "\n";
                                frame-and-status('(saved pane.txt)');
                                $dirty = True;
                            }
                        }
                    }
                    elsif $b == 0x1d { $prefix = True }   # Ctrl-]
                    else { $pass.push: $b }
                }
                # one write: a UTF-8 character split over two writes
                # can confuse the line editor on the other side
                $pty.send($pass) if $pass;
            }
        }
    }
    out "\e[?1049l";
    note "sent {$render.sent} bytes to the terminal";
    exit;
}
