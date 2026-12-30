"""30 Dec 2026: where two traffic lanes of one road lie on ONE line, cars drove inside each other (Bo Min Gaung Street, Baho Road,
Parami Road, Bogyoke Aung San Road ...). The outer one now ends there: its cars change into the inner one, and back out where the road is wide again.
Writes into src/shared/YangonLanes1to1_*.lua: merged = { from, to, ... } (points; RivieraTraffic.build makes no lane there) and the links.
  python tools/yangon/city/lanes_merge30.py [--write]      without --write it only counts (after a write: 0 left = right)"""
import re, math, sys, collections
F = [f'src/shared/YangonLanes1to1_{i}.lua' for i in range(1, 31)]
SIDE = 4.5
T = {f: open(f, encoding='utf8', newline='').read() for f in F}
rx = re.compile(r'\{ road = "([^"]*)"([^\n]*?)pts = \{\s*([^}]*)\}')
L = []
for f in F:
    for m in rx.finditer(T[f]):
        h = m.group(2)
        p = [float(a) for a in m.group(3).split(',') if a.strip()]
        way, lane = re.search(r'way = (-?\d+)', h), re.search(r'lane = (-?\d+)', h)
        r = re.search(r'merged = \{ ([\d, ]+) \}', h)
        L.append(dict(f=f, road=m.group(1), way=way and way.group(1), lane=lane and int(lane.group(1)), closed='closed = true' in h, head=m.group(0)[:m.group(0).index('pts = {')],
                      first=m.group(3)[:60], P=[p[k:k+3] for k in range(0, len(p)-2, 3)], old=[int(a) for a in r.group(1).split(',')] if r else []))
grid = collections.defaultdict(list)
C = 30
for li, l in enumerate(L, 1):
    for k, q in enumerate(l['P'], 1):
        grid[(int(q[0]//C), int(q[2]//C))].append((li, k))
def d(l, k):
    P = l['P']; a, b = P[max(k-2, 0)], P[min(k, len(P)-1)]
    n = math.hypot(b[0]-a[0], b[2]-a[2]) or 1
    return (b[0]-a[0])/n, (b[2]-a[2])/n
dup = {}          # (lane, k) -> (keeper, k)
for li, l in enumerate(L, 1):
    for a in range(0, len(l['old']), 2):
        for k in range(l['old'][a], l['old'][a+1]+1): dup[(li, k)] = None
new = collections.Counter(); runs = {}
for lj, l in enumerate(L, 1):
    if l['closed'] or not l['way']: continue
    tw = {}
    for k, q in enumerate(l['P'], 1):
        if (lj, k) in dup: continue
        u, best = d(l, k), None
        cx, cz = int(q[0]//C), int(q[2]//C)
        for ex in (-1, 0, 1):
            for ez in (-1, 0, 1):
                for li, kk in grid.get((cx+ex, cz+ez), ()):
                    a = L[li-1]
                    if li >= lj or (li, kk) in dup or a['closed'] or a['road'] != l['road'] or a['way'] != l['way']: continue
                    w = a['P'][kk-1]; v = d(a, kk)
                    if u[0]*v[0]+u[1]*v[1] < .95 or abs(w[1]-q[1]) > 5: continue
                    dx, dz = w[0]-q[0], w[2]-q[2]
                    al, si = abs(dx*u[0]+dz*u[1]), abs(dx*u[1]-dz*u[0])
                    if al <= 13 and si < SIDE and (best is None or al+si*3 < best[0]): best = (al+si*3, li, kk)
        if best: tw[k] = best[1:]
    if not tw: continue
    ks = sorted(tw); R = [[ks[0], ks[0]]]
    for k in ks[1:]:                                   # gaps under 8 points: one stretch, no weaving
        if k - R[-1][1] <= 8 and tw[k][0] == tw[R[-1][1]][0]: R[-1][1] = k
        else: R.append([k, k])
    N = len(l['P'])
    R = [r for r in R if r[1]-r[0] >= 3]
    for r in R:
        if r[0] <= 6: r[0] = 1                         # a stub of a few points is no lane of its own
        if r[1] >= N-6: r[1] = N
    out = []
    for r in R:
        kk = [k for k in ks if r[0] <= k <= r[1]]; li = collections.Counter(tw[k][0] for k in kk).most_common(1)[0][0]
        kk = [k for k in kk if tw[k][0] == li]
        def twin(k, kk=kk, li=li):
            j = min(kk, key=lambda a: abs(a-k)); return min(max(tw[j][1]+k-j, 1), len(L[li-1]['P']))
        out.append((r[0], r[1], li, {k: twin(k) for k in range(r[0], r[1]+1)}))
        new[(l['road'], lj, li)] += r[1]-r[0]
        for k in range(r[0], r[1]+1): dup[(lj, k)] = (li, twin(k))
    runs[lj] = out
print(len(L), 'lanes;', len(runs), 'share a line,', sum(new.values())*24, 'studs')
for a, c in new.most_common(8): print('  ', c*24, a)
if '--write' in sys.argv:
    rl = re.compile(r'(\{ )(\d+), (\d+), (\d+), (\d+)( \})')
    def at(li, k):
        t = dup.get((li, k))
        return t if t else (li, k)
    moved = 0
    def link(m):
        global moved
        a, ka, b, kb = map(int, m.group(2, 3, 4, 5))
        a2, ka2 = at(a, ka); b2, kb2 = at(b, kb)
        if (a, ka, b, kb) != (a2, ka2, b2, kb2): moved += 1
        if a2 == b2 and a != b: return '{ 0 }'         # both are the same lane now
        return f'{{ {a2}, {ka2}, {b2}, {kb2} }}'
    for f in F:
        i = T[f].rindex('links = {'); body, links = T[f][:i], T[f][i:]
        links = rl.sub(link, links); links = re.sub(r'[ \t]*\{ 0 \},?\r?\n', '', links)
        add = []
        for lj, rs in runs.items():
            l = L[lj-1]
            if l['f'] != f: continue
            N = len(l['P'])
            for a, b, li, tk in rs:
                M = len(L[li-1]['P'])
                if a > 2: add.append((lj, a, li, min(tk[a]+2, M-1)))
                if b < N-2: add.append((li, max(tk[b]-1, 2), lj, min(b+2, N-1)))
            nh = l['head'] + 'merged = { ' + ', '.join(f'{a}, {b}' for a, b, _, _ in rs) + ' }, '
            s = l['head'] + 'pts = {'; k = None
            for m in re.finditer(re.escape(s), body):
                if body[m.end():m.end()+90].strip().startswith(l['first'].strip()): k = m.start(); break
            assert k is not None, lj
            body = body[:k] + nh + body[k+len(l['head']):]
        nl = '\r\n' if '\r\n' in links else '\n'
        links = links.replace('links = {', 'links = {' + ''.join(f'{nl}\t\t{{ {a}, {b}, {c}, {e} }},' for a, b, c, e in add), 1)
        if body + links != T[f]: open(f, 'w', encoding='utf8', newline='').write(body + links)
    print('links moved', moved)
