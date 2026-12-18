import re
EXCL = re.compile(r'(bash|zsh|vim|Vim|version|Linux|section|glibc|X|OS|Unicode|readline|patch|ncurses|kitty|Python|SSH|termcap|tmux|screen|v|V)\s*$')
TOK = re.compile(r'(?<![\w.])(\d+\.\d+)(?![\w]|\.\d)')

def linkify(html):
    heads = set(re.findall(r'<h3>(\d+\.\d+) ', html))
    parts = set(re.findall(r'<h1>Part (\d+)\.', html))
    html = re.sub(r'<h3>(\d+\.\d+) ', lambda m: f'<h3 id="s{m.group(1)}">{m.group(1)} ', html)
    html = re.sub(r'<h1>Part (\d+)\.', lambda m: f'<h1 id="p{m.group(1)}">Part {m.group(1)}.', html)
    def sec(n): return f'<a href="#s{n}">{n}</a>'
    def prt(n, txt=None): return f'<a href="#p{n}">{txt or n}</a>'
    def toks(s):
        def r(m):
            if m.group(1) not in heads or EXCL.search(s[:m.start()]): return m.group(0)
            return sec(m.group(1))
        return TOK.sub(r, s)
    def text(s, in_index):
        if in_index:
            # "Name: 1.2, 4, 17" at the end of an index item
            m = re.search(r'(: )([\d., ]+)$', s)
            if m:
                refs = ', '.join(sec(x) if x in heads else prt(x) if x in parts else x
                                 for x in m.group(2).split(', '))
                return s[:m.start()] + ': ' + refs
            return s
        s = re.sub(r'\(([^()<>]*)\)', lambda m: '(' + toks(m.group(1)) + ')', s)
        s = re.sub(r'\b([Ss]ee\s+)([\d., and]+)', lambda m: m.group(1) + toks(m.group(2)), s)
        s = re.sub(r'(?<=\s)\((\d{1,2})\)', lambda m: '(' + prt(m.group(1)) + ')' if m.group(1) in parts else m.group(0), s)
        s = re.sub(r'\b([Pp]arts? )(\d{1,2})\b(?!\.\d)', lambda m: prt(m.group(2), m.group(1) + m.group(2)) if m.group(2) in parts else m.group(0), s)
        return s
    # number the source list of part 20 and link the [n] citations to it
    i = html.find('<h1 id="p20"')
    j = html.find('<ol>', i); k = html.find('</ol>', j)
    n = iter(range(1, 1000))
    html = html[:j] + re.sub(r'<li>', lambda m: f'<li id="ref{next(n)}">', html[j:k]) + html[k:]
    refs = set(re.findall(r'<li id="ref(\d+)"', html))
    def cite(s):
        return re.sub(r'\[(\d+(?:, ?\d+)*)\]', lambda m: '[' + ', '.join(
            f'<a href="#ref{x.strip()}">{x.strip()}</a>' if x.strip() in refs else x
            for x in m.group(1).split(',')) + ']', s)
    out, skip, in_index = [], 0, False
    for piece in re.split(r'(<[^>]+>)', html):
        if piece.startswith('<'):
            tag = re.match(r'</?(\w+)', piece)
            if tag and tag.group(1) in ('code', 'pre', 'a', 'h1', 'h2', 'h3'):
                skip += -1 if piece.startswith('</') else 1
            if piece.startswith('<h1 id="p22"'): in_index = True
            out.append(piece)
        else:
            out.append(piece if skip else cite(text(piece, in_index)))
    return ''.join(out)
