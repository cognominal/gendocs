#!/usr/bin/env raku
# Copy text to the clipboard of the terminal, wherever it runs (even
# over ssh), with OSC 52. With --read, ask for it back, if allowed.
use lib $*PROGRAM.parent.add('lib');
use TermBuf;
use MIME::Base64;

multi MAIN(Str $text) {
    out OSC, '52;c;', MIME::Base64.encode-str($text, :oneline), ST;
}
multi MAIN(Bool :$read!) {
    my $answer = with-raw {
        query OSC ~ '52;c;?' ~ ST, / ']52;' .*? ["\e\\" | "\a"] /;
    }
    if $answer ~~ / ']52;' \w* ';' $<data>=(<[A..Za..z0..9+/=]>*) / {
        say MIME::Base64.decode-str(~$<data>);
    }
    else { note 'the terminal did not answer (reading is often disabled)' }
}
