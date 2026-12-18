#!/usr/bin/env raku
# Test a full-screen program by reading our own copy of its screen:
# the way expect, pexpect and TUI test frameworks work.
use lib $*PROGRAM.parent.add('lib');
use PtyRun; use VTScreen; use Test;

my $file = $*TMPDIR.add('demo.txt'); $file.unlink;
my $screen = Screen.new(rows => 10, cols => 40);
my $pty = PtyRun::Pty.spawn('vim', '-u', 'NONE', '-N', ~$file,
                            :rows(10), :cols(40));
$screen.reply = { $pty.send($_) };
my $done = Promise.new;
$pty.output.tap: { $screen.feed($_) }, done => { $done.keep };

# Wait until the screen matches, or give up.
sub screen-shows(Regex $rx, Real :$timeout = 5) {
    my $end = now + $timeout;
    until $screen.text ~~ $rx { return False if now > $end; sleep 0.05 }
    True;
}

ok screen-shows(/ '~' /), 'vim draws its empty-line tildes';
ok $screen.alt, 'and uses the alternate screen';
$pty.send("ihello from a pty\e");
ok screen-shows(/ 'hello from a pty' /), 'typed text appears';
is $screen.line(0), 'hello from a pty', 'on the first line';
$pty.send(":wq\r");
await Promise.anyof($done, Promise.in(5));
ok !$screen.alt, 'back on the main screen after :wq';
is $file.slurp, "hello from a pty\n", 'the file was written';
done-testing;
