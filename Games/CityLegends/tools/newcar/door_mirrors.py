"""Door mirror glasses of a new car, read from its shape, for the living mirror pictures (tools/moves/screens_measured.json, rows M).
  python tools/newcar/door_mirrors.py <car id> ...   (28 Dec 2026; the old cars were measured in Studio from their old steering wheel)
at = middle from the steering wheel of the new inside (that wheel counts as the "old" one: living.old_wheel in the car's json).
Looks for the biggest flat, rear-facing piece in the mirror's place; prints size and part, writes a picture of the outline.
Compare "at" with a sister car: car.npz of the M3 F80 counts from another zero point, its rows were moved by hand (-0.39103 up, -0.11618 back)."""
import json, os, sys
import numpy as np
R = os.path.abspath(os.path.dirname(os.path.abspath(__file__))+'/../..'); sys.path.insert(0, R+'/tools/cabins')
from car import Car
from collections import defaultdict
F = R+'/tools/moves/screens_measured.json'; old = json.load(open(F))
def glass(c, side):
    best = None
    for k, T in c.P.items():
        if 'LampFx' in k or 'Jamb' in k or not k: continue
        n = np.cross(T[:, 1]-T[:, 0], T[:, 2]-T[:, 0]); a = np.linalg.norm(n, axis=1)/2; n = n/(2*a[:, None]+1e-12); m = T.mean(1)
        x0 = -1 if side == 'L' else 1; lo, hi = np.sort([[x0*.76, .12, -1.1], [x0*1.25, .75, -.3]], axis=0)
        ok = (n[:, 2] > .75) & (a > 1e-8) & ((m > lo) & (m < hi)).all(1); ix = np.where(ok)[0]
        if len(ix) == 0: continue
        key = defaultdict(list)                       # connected through equal corners
        for i in ix:
            for p in T[i]: key[tuple(np.round(p, 4))].append(i)
        par = {i: i for i in ix}
        def root(i):
            while par[i] != i: par[i] = par[par[i]]; i = par[i]
            return i
        for v in key.values():
            for j in v[1:]:
                if n[v[0]]@n[j] > .985: par[root(j)] = root(v[0])
        g = defaultdict(list)
        for i in ix: g[root(i)].append(i)
        for v in g.values():
            A = a[v].sum()
            if best is None or A > best[0]: best = (A, k, T[v], (n[v]*a[v][:, None]).sum(0))
    return best
def row(T, f, hub):
    f = f/np.linalg.norm(f); r = np.cross((0, 1, 0), f); r /= np.linalg.norm(r); u = np.cross(f, r); q = T.reshape(-1, 3); x, y, z = q@r, q@u, q@f
    w, h = np.ptp(x), np.ptp(y); x0, y1 = x.min(), y.max(); at = r*(x0+w/2)+u*(y1-h/2)+f*np.median(z)
    X, Y = (T@r-x0)/w, (y1-T@u)/h; o = ''
    for i in range(12):
        s = (i+.5)/12; xs = []
        for tx, ty in zip(X, Y):
            for a in range(3):
                b = (a+1) % 3
                if (ty[a]-s)*(ty[b]-s) <= 0 and ty[a] != ty[b]: xs.append(tx[a]+(s-ty[a])/(ty[b]-ty[a])*(tx[b]-tx[a]))
        lo, hi = (min(xs), max(xs)) if xs else (.5, .5); o += '%02d%02d' % (min(99, round(lo*100)), min(99, round(hi*100)))
    return dict(at=[round(float(v), 5) for v in at-hub], f=[round(float(v), 5) for v in f], w=round(float(w), 5), h=round(float(h), 5), push=round(float((z.max()-np.median(z))), 5), o=o)
for i in sys.argv[1:]:
    p = R+'/imports/sync/cabins27/%s.json' % i; j = json.load(open(p, encoding='utf8')); hub = np.array(j['living']['hub']); c = Car(i); M = {}
    for s in 'LR':
        A, k, T, f = glass(c, s); M[s] = row(T, f, hub); print(i, s, k, 'area %.4f of box %.4f' % (A, M[s]['w']*M[s]['h']), M[s])
    old['M'][i] = M; j['living']['old_wheel'] = j['living']['hub']; json.dump(j, open(p, 'w', encoding='utf8'))
json.dump(old, open(F, 'w'))
