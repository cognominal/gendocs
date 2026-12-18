import re, sys, json, subprocess, urllib.parse, concurrent.futures as cf
sys.path.insert(0, '.')
from terms import TERMS
text = open(sys.argv[1]).read()
# split into sections
secs = []  # (label, text)
cur, buf, part = None, [], None
stop = False
for line in text.split('\n'):
    m = re.match(r'^# Part (\d+)\.', line)
    if m:
        if cur: secs.append((cur, '\n'.join(buf)))
        part = int(m.group(1)); cur, buf = (str(part) if part < 19 else None), []
        if part >= 20: cur = None
        continue
    m = re.match(r'^### (\d+\.\d+) ', line)
    if m and part and part < 19:
        if cur: secs.append((cur, '\n'.join(buf)))
        cur, buf = m.group(1), [line]; continue
    buf.append(line)
if cur: secs.append((cur, '\n'.join(buf)))
# also the timeline as "19"
tl = re.search(r'# Part 19\..*?(?=# Part 20\.)', text, re.S)
if tl: secs.append(('19', tl.group(0)))
secs = [(l, re.sub(r'\s+', ' ', t)) for l, t in secs]
def key(l): return tuple(int(x) for x in l.split('.'))
def wurl(t): return 'https://en.wikipedia.org/wiki/' + urllib.parse.quote(t.replace(' ', '_'), safe='()_,.\'')
def check(t):
    r = subprocess.run(['curl', '-s', '-o', '/dev/null', '-w', '%{http_code}', '-A', 'tty-doc-index-check/1.0', wurl(t)], capture_output=True, text=True)
    return t, r.stdout.strip()
titles = sorted({t[3] for t in TERMS if t[3]})
with cf.ThreadPoolExecutor(8) as ex: status = dict(ex.map(check, titles))
bad = {t: c for t, c in status.items() if c != '200'}
print('bad wiki:', bad, file=sys.stderr)
out = ['# Part 22. Index', '',
 'Numbers are sections (4.5) or, for text that comes before a part\'s first',
 'section, parts (4). 19 is the timeline. A name in a link opens its',
 'Wikipedia article; names without a link have no article, or none that',
 'was found.', '']
cats = []
for c in [t[0] for t in TERMS]:
    if c not in cats: cats.append(c)
missing = []
for c in cats:
    out += [f'## {c}', '']
    items = sorted([t for t in TERMS if t[0] == c], key=lambda t: t[1].lower())
    for _, disp, rx, wt in items:
        r = re.compile(rx)
        hits = sorted({l for l, t in secs if r.search(t)}, key=key)
        # drop a part number when one of its sections is listed
        hits = [h for h in hits if '.' in h or not any(x.startswith(h + '.') for x in hits)]
        if not hits: missing.append(disp); continue
        name = f'[{disp}]({wurl(wt)})' if wt and wt not in bad else disp
        out.append(f'- {name}: {", ".join(hits)}')
    out.append('')
print('no hits:', missing, file=sys.stderr)
print('\n'.join(out))
