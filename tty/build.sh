#!/bin/sh
# Rebuild ../tty.md and ../tty.pdf (in ~/gendocs) from the parts.
set -e
cd "$(dirname "$0")"
for p in p5c p5d p5e; do python3 expand.py $p.src.md > $p.md; done
cat p1.md p2.md p3.md p4.md p5.md p5b.md p5c.md p5d.md p5e.md p5f.md p5g.md p6.md > body.md
python3 build_index.py body.md > p7.md
cat body.md p7.md > ../tty.md
pdf() {
    chromium --headless --no-pdf-header-footer --generate-pdf-document-outline \
        --print-to-pdf="$PWD/../tty.pdf" tty.html 2>/dev/null
}
# Pass 1 prints the contents with placeholder pages; pass 2 with the
# pages that pass 1 put each part and section on.
python3 topdf.py ../tty.md tty.html
pdf
python3 -c 'import json, sys; sys.path.insert(0, "."); from toc import dests
json.dump(dests("../tty.pdf"), open("pages.json", "w"))'
python3 topdf.py ../tty.md tty.html pages.json
pdf
pdfinfo ../tty.pdf | grep Pages
