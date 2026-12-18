"""The table of contents, and the PDF page of each anchor.

toc_html(html, pages) lists the parts (<h1 id="pN">) and sections
(<h3 id="sN.M">) of the rendered body; pages maps an anchor to its PDF
page, or is None on the first pass. dests(pdf) reads those pages back
from chromium's named destinations with qpdf.
"""
import json, re, subprocess

def toc_html(html, pages):
    rows = []
    for tag, ident, title in re.findall(r'<h([13]) id="([ps][\d.]+)">(.*?)</h\1>', html):
        title = re.sub(r'<[^>]+>', '', title)
        pg = pages.get(ident, '?') if pages else '000'
        cls = 'tp' if tag == '1' else 'ts'
        rows.append(f'<li class="{cls}"><a href="#{ident}"><span>{title}</span>'
                    f'<span class="pg">{pg}</span></a></li>')
    return '<h1 id="toc">Contents</h1>\n<ul class="toc">\n' + '\n'.join(rows) + '\n</ul>\n'

def dests(pdf):
    J = json.loads(subprocess.run(['qpdf', '--json', pdf], capture_output=True, check=True).stdout)
    objs = J['qpdf'][1]
    page_no = {p['object']: k + 1 for k, p in enumerate(J['pages'])}
    val = lambda r: objs[f'obj:{r}']['value'] if isinstance(r, str) and r.endswith(' R') else r
    root = val(objs['trailer']['value']['/Root'])
    out = {}
    def add(name, d):
        d = val(d)
        if isinstance(d, dict): d = val(d['/D'])
        out[name.lstrip('/').removeprefix('u:')] = page_no.get(d[0])
    if '/Dests' in root:
        for k, v in val(root['/Dests']).items(): add(k, v)
    names = val(root.get('/Names', {})) or {}
    stack = [val(names['/Dests'])] if '/Dests' in names else []
    while stack:
        node = stack.pop()
        stack += [val(k) for k in node.get('/Kids', [])]
        ns = node.get('/Names', [])
        for i in range(0, len(ns), 2):
            k = val(ns[i])
            add(k if isinstance(k, str) else str(k), ns[i + 1])
    return out
