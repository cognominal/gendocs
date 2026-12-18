#!/usr/bin/env raku
# Ask the terminal about itself. Each answer arrives on our input.
use lib $*PROGRAM.parent.add('lib');
use TermBuf;

my %questions =
    'cursor position (CSI 6n)' => (csi('n', 6), / '[' \d+ ';' \d+ 'R' /),
    'device attributes (DA1)'  => (csi('c'), / '[?' <[\d;]>* 'c' /),
    'secondary DA (DA2)'       => (csi('c', '>'), / '[>' <[\d;]>* 'c' /),
    'version (XTVERSION)'      => (csi('q', '>'), / 'P>|' .*? "\e\\" /),
    'text area in cells'       => (csi('t', 18), / '[8;' \d+ ';' \d+ 't' /),
    'text area in pixels'      => (csi('t', 14), / '[4;' \d+ ';' \d+ 't' /),
    'mode 2026 (DECRQM)'       => (csi('$p', '?2026'), / '[?2026;' \d '$y' /),
    'background (OSC 11)'      => (OSC ~ '11;?' ~ ST,
                                   / ']11;' .*? ["\e\\" | "\a"] /);

my %answers;
with-raw {
    for %questions.sort -> (:$key, :value(($q, $rx))) {
        %answers{$key} = query($q, $rx, :timeout(0.3));
    }
}
for %answers.sort {
    say .key.fmt('%-26s'),
        .value ?? .value.subst("\e", '^[', :g) !! '(no answer)';
}
