#!/usr/bin/env raku
# Print what happens in a tuios session as it happens: commands that
# start and finish (from the shells' OSC 133 marks), full-screen
# programs that switch to the alternate screen, windows that open.
use lib $*PROGRAM.parent.add('lib');
use Tuios;

sub MAIN(Str :$server = 'tutorial', Str :$session = 'demo', Real :$for) {
    my $t = Connection.connect(:$server);
    $t.call('subscribe', :$session, types => <
        window-created window-closed window-exit window-retitled
        command-started command-finished mode-changed >);
    my %name;                                 # window id => short name
    react {
        whenever $t.events -> %e {
            my $id = %e<window> // '?';
            my $w  = %name{$id} //= $id.substr(0, 8);
            my $when = DateTime.new(%e<time> / 1e9).local.hh-mm-ss;
            given %e<type> {
                when 'command-started'  { say "$when $w \$ %e<cmdline>" }
                when 'command-finished' {
                    say "$when $w   exit %e<exit_code> in %e<duration_ms> ms";
                }
                when 'mode-changed' {
                    say "$when $w   %e<mode> {%e<enabled> ?? 'on' !! 'off'}";
                }
                default { say "$when $w   $_" }
            }
        }
        whenever Promise.in($for || Inf) { done }    # --for=SECONDS
    }
}
