import sys
sys.path.insert(0, sys.path[0])
from links import linkify
from markdown_it import MarkdownIt
md = MarkdownIt('commonmark').enable('table')
body = linkify(md.render(open(sys.argv[1]).read()))
css = """
@page { size: A4; margin: 18mm 18mm 18mm 18mm; }
body { font-family: 'DejaVu Serif', Georgia, serif; font-size: 10.5pt; line-height: 1.4; }
h1 { font-size: 20pt; page-break-before: always; margin-top: 0; }
h1:first-of-type { page-break-before: avoid; }
h2 { font-size: 14pt; } h3 { font-size: 12pt; margin-top: 1.4em; page-break-after: avoid; }
h4 { font-size: 11pt; margin-top: 1.2em; page-break-after: avoid; }
code, pre { font-family: 'DejaVu Sans Mono', monospace; font-size: 9pt; }
pre { background: #f4f4f4; padding: 6px 8px; white-space: pre-wrap; page-break-inside: avoid; }
table { border-collapse: collapse; margin: 0.8em 0; font-size: 10pt; }
th, td { border: 1px solid #aaa; padding: 2px 8px; text-align: left; }
a { color: #1a4f9c; text-decoration: none; word-break: break-all; }
li { margin: 0.15em 0; }
"""
open(sys.argv[2], 'w').write(f'<!DOCTYPE html><html><head><meta charset="utf-8"><title>Terminals and ttys in Unix</title><style>{css}</style></head><body>{body}</body></html>')
