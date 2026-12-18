#!/bin/sh
# Rebuild ../tty.md and ../tty.pdf (in ~/gendocs) from the parts.
set -e
cd "$(dirname "$0")"
for p in p5c p5d p5e; do python3 expand.py $p.src.md > $p.md; done
cat p1.md p2.md p3.md p4.md p5.md p5b.md p5c.md p5d.md p5e.md p6.md > body.md
python3 build_index.py body.md > p7.md
cat body.md p7.md > ../tty.md
python3 topdf.py ../tty.md tty.html
chromium --headless --no-pdf-header-footer --print-to-pdf="$PWD/../tty.pdf" \
    tty.html 2>/dev/null
pdfinfo ../tty.pdf | grep Pages
