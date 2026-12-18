import sys
sys.path.insert(0, sys.path[0])
from links import linkify
from markdown_it import MarkdownIt
import json
from toc import toc_html
md = MarkdownIt('commonmark').enable('table')
body = linkify(md.render(open(sys.argv[1]).read()))
# argv[3], on the second pass: the JSON page of each anchor
pages = json.load(open(sys.argv[3])) if len(sys.argv) > 3 else None
i = body.find('<h1 id="p1">')
body = body[:i] + toc_html(body, pages) + body[i:]
css = """
@page { size: A4; margin: 18mm 18mm 18mm 18mm; }
body { font-family: 'DejaVu Serif', Georgia, serif; font-size: 10.5pt; line-height: 1.4; }
h1 { font-size: 20pt; page-break-before: always; margin-top: 0; }
h1:first-of-type { page-break-before: avoid; }
h2 { font-size: 14pt; }
p.subtitle { font-size: 15pt; font-style: italic; margin-top: -0.4em; } h3 { font-size: 12pt; margin-top: 1.4em; page-break-after: avoid; }
h4 { font-size: 11pt; margin-top: 1.2em; page-break-after: avoid; }
code, pre { font-family: 'DejaVu Sans Mono', monospace; font-size: 9pt; }
pre { background: #f4f4f4; padding: 6px 8px; white-space: pre-wrap; page-break-inside: avoid; }
table { border-collapse: collapse; margin: 0.8em 0; font-size: 10pt; }
th, td { border: 1px solid #aaa; padding: 2px 8px; text-align: left; }
a { color: #1a4f9c; text-decoration: none; word-break: break-all; }
li { margin: 0.15em 0; }
ul.toc { list-style: none; padding: 0; font-size: 9.5pt; }
ul.toc li { margin: 0; }
ul.toc li.tp { font-weight: bold; margin-top: 0.5em; page-break-after: avoid; }
ul.toc li.ts { padding-left: 2em; }
ul.toc a { color: inherit; display: flex; word-break: normal; }
ul.toc a span:first-child { flex: 1; }
ul.toc .pg { padding-left: 1em; }
"""
open(sys.argv[2], 'w').write(f'<!DOCTYPE html><html><head><meta charset="utf-8"><title>Terminals and ttys in Unix</title><style>{css}</style></head><body>{body}</body></html>')
