"""Which car gets which surface of the library, most wrong first.  python table.py -> tools/cabins/surfaces/table.json and .txt
From the driver's eye 3,600 rays (the 60 degree view, 16:9): what share of the cabin each part fills, what it wears today, and what it should wear (by name, then colour)."""
import contextlib, io, json, os, re, sys
H = os.path.dirname(os.path.abspath(__file__)); R = os.path.abspath(H+'/../../..')+'/'; sys.path[:0] = [R+'build/swarm31/cabins', R+'tools/cabins', R+'tools/cars']
import numpy as np, scene, geo as G
cars = open(R+'src/shared/Cars.lua', encoding='utf8').read(); NAMES = dict(re.findall(r'Id = "(\w+)", Name = "([^"]+)"', cars)); OUT = ('Body_Paint', 'Body_Grille', 'Body_Trim', 'SeeThrough', 'Body_Mirror', 'Body_Chrome', 'Body_Light', 'Body_Lamp')
RULE = [('suede|alcantara|hood', None), ('carpet|floor|mat$|boot', 'CL_LuxPile'), ('roof|headliner|lining|ceiling|pillar', 'CL_LuxLining'), ('carbon', 'CL_LuxTwill'), ('piano|gloss|screen', None), ('metal|chrome|alu|satin|gearlever|pedal|paddle', 'CL_LuxSatin'), ('leather|seat|red|steeringwheel', 'CL_LuxNappa'), ('hard|plastic|stalk|dull', 'CL_CabinHard')]
def want(n, col, m):
    low = n.lower()
    for k, v in RULE:
        if re.search(k, low): return v
    return 'CL_LuxSatin' if m > .5 else 'split' if re.search(r'cabin|interior|dash', low) else None
def one(cid):
    s = scene.load(cid); e = np.array(s['eye'], float); L = [l for l in s['L'] if len(l['P']) and not l['glass'] and l['src'] != 'live']; T = np.concatenate([l['P'] for l in L]); own = np.concatenate([np.full(len(l['P']), i) for i, l in enumerate(L)])
    y, x = np.mgrid[.5:45, .5:80]; t = np.tan(np.radians(30)); d = np.stack([(x/40-1)*t*16/9, (1-y/22.5)*t, -np.ones_like(x)], -1).reshape(-1, 3); a = np.radians(-12); d = np.stack([d[:, 0], d[:, 1]*np.cos(a)-d[:, 2]*np.sin(a), d[:, 1]*np.sin(a)+d[:, 2]*np.cos(a)], -1); d /= np.linalg.norm(d, axis=1)[:, None]
    q, h = G.Tree(T).hit(np.repeat(e[None], len(d), 0), d, 30); ok = (h >= 0) & np.isfinite(q); ok[ok] &= q[ok] < 7; n = np.bincount(own[h[ok]], minlength=len(L)); inside = [i for i, l in enumerate(L) if n[i] and not l['name'].startswith(OUT)]; all_ = max(n[inside].sum(), 1); rows, bad = [], 0
    for i in sorted(inside, key=lambda i: -n[i]):
        l = L[i]; share = n[i]/all_
        if share < .01: continue
        w = want(l['name'], l['col'], l['m']); new = l['src'] == 'cabin' and cid in scene.CABINS; w = None if new and w == 'split' else 'split' if w and l['pic'] and not new and share > .25 else w; k = 0 if w is None else .35 if new else 1.0
        if w: bad += share*k; rows.append(dict(part=l['name'], share=round(float(share), 3), colour=[int(v) for v in l['col'][:3]], now='own new cabin' if new else 'printed picture' if l['pic'] else 'plain colour', give=w))
    return dict(id=cid, name=NAMES.get(cid, cid), wrong=round(float(bad), 3), parts=rows)
if __name__ == '__main__':
    A = []
    for c in sys.argv[1:] or [c for c in scene.ALL if c != 'bentz_s680']:
        try:
            with contextlib.redirect_stdout(io.StringIO()): A.append(one(c))
        except Exception as x: print(c, 'NOT READ', repr(x)[:90])
    A.sort(key=lambda a: -a['wrong']); json.dump(A, open(H+'/table.json', 'w', encoding='utf8'), indent=0, ensure_ascii=False)
    def line(i, a):
        by = {}
        for r in a['parts']: by.setdefault(r['give'], []).append(r['share'])
        return '%2d %-24s %3.0f%%  %s' % (i+1, a['id'], a['wrong']*100, ', '.join('%s %.0f%%' % (k.replace('CL_', ''), sum(v)*100) for k, v in sorted(by.items(), key=lambda q: -sum(q[1]))))
    t = '\n'.join(line(i, a) for i, a in enumerate(A)); open(H+'/table.txt', 'w', encoding='utf8').write('rank, car, how much of what the driver sees wears the wrong surface, what to give (split = one printed part that holds several surfaces: resurface.py with a small design like cars/bentz_s680.py)\n'+t+'\n'); print(t)
