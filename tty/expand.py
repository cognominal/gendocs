#!/usr/bin/env python3
"""Replace lines "@@path@@" or "@@path:FROM-TO@@" with the file (or its
lines FROM..TO) in a fenced code block, so the tutorial shows the code
that was tested. Paths are relative to this directory."""
import re, sys, pathlib
here = pathlib.Path(__file__).parent
for line in open(sys.argv[1]):
    m = re.fullmatch(r'@@([\w./-]+)(?::(\d+)-(\d+))?@@\n?', line)
    if not m:
        sys.stdout.write(line); continue
    lines = (here / m[1]).read_text().splitlines()
    if m[2]: lines = lines[int(m[2]) - 1:int(m[3])]
    lang = 'raku' if re.search(r'\.(raku|rakumod|t)$', m[1]) else ''
    sys.stdout.write(f'```{lang}\n' + '\n'.join(lines) + '\n```\n')
