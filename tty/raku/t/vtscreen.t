# Unit tests of the screen model: run with "prove6 t" or "raku t/vtscreen.t"
use lib $*PROGRAM.parent.parent.add('lib');
use Test;
use VTScreen;

my $s = Screen.new(rows => 5, cols => 20);
$s.feed: "hello\r\nworld\e[31m red\e[0m\r\n";
is $s.line(0), 'hello', 'text lands where it is printed';
is $s.ansi-line(1), "world\e[0;31m red\e[0m", 'colours are kept';

$s.feed: "\e[1;10HX";
is $s.line(0), 'hello    X', 'CUP moves the cursor (1-based)';

$s.feed: "\e[3;1H\e[2Kline3\r\nline4\r\nline5\r\nline6";
is $s.line(4), 'line6', 'a linefeed on the last row scrolls';
is $s.history, "hello    X\n" ~ $s.text, 'the top line went to history';

$s.feed: "\e[?1049h\e[Halt screen";
ok $s.alt, 'DECSET 1049 shows the alternate screen';
is $s.line(0), 'alt screen', 'which starts blank';
$s.feed: "\e[?1049l";
is $s.line(4), 'line6', 'and the main screen comes back';

$s.feed: "\e]0;my title\a";
is $s.title, 'my title', 'OSC 0 sets the title';

my @replies;
my $q = Screen.new(:rows(3), :cols(10), reply => { @replies.push: $_ });
$q.feed: "ab\e[6n";
is-deeply @replies, ["\e[1;3R"], 'DSR 6 is answered with the cursor';

my $r = Screen.new(rows => 5, cols => 10);
$r.feed: "top\e[5;1Hbottom\e[2;4r\e[4;1H" ~ "x\n" x 3;
is $r.line(0), 'top',    'rows above the scroll region stay';
is $r.line(4), 'bottom', 'rows below it stay too';
is $r.history, $r.text, 'a region under a header feeds no history';

my $b = Screen.new(rows => 4, cols => 10);
$b.feed: "\e[4;1Hstatus\e[1;3r\e[1;1H" ~ <a b c d e>.join("\r\n");
is $b.line(3), 'status', 'a status line under the region stays';
is $b.history.lines.head(2).join(','), 'a,b',
    'a region from the top row feeds the history';
$b.feed: "\e[2S";
is $b.history.lines.head(4).join(','), 'a,b,c,d', 'and so does CSI S';

$b.feed: "\e[?1049h\e[1;3r\e[1;1H" ~ "x\r\n" x 4 ~ "\e[?1049l";
is $b.history.lines.head(5).join(','), 'a,b,c,d,e',
    'the alternate screen feeds none';
done-testing;
