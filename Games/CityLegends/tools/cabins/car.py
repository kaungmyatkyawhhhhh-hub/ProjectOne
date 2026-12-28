"""The car around the cabin, in the kit's axes: metres, X right, Y up, Z back, 0 = the car's root (studs in the game = 3 x this; CarModels in Studio = 1 x this).
Needs build/cabins27/<id>/car.npz (dump_car.py) and build/moves/parts_in_studio.txt (every part as it is in Studio)."""
import numpy as np, os, json
from geo import *
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE+'/../..'); WORK = ROOT+'/build/cabins27/'
def comps(p, tol=2e-4):
    """Which loose piece each triangle belongs to."""
    from scipy.sparse import coo_matrix; from scipy.sparse.csgraph import connected_components
    _, i = np.unique(np.round(p.reshape(-1, 3)/tol).astype(np.int64), axis=0, return_inverse=True); i = i.reshape(-1, 3); n = i.max()+1; e = np.concatenate([i[:, :2], i[:, 1:]]); return connected_components(coo_matrix((np.ones(len(e)), (e[:, 0], e[:, 1])), (n, n)), False)[1][i[:, 0]]
def studio_parts(cid):
    """The parts in Studio: (name, middle, size) in metres from the root. The doors version where there is one."""
    R = {}; on = None
    for l in open(ROOT+'/build/moves/parts_in_studio.txt', encoding='utf8'):
        l = l.strip()
        if l.startswith('#'): on = l[1:]; R[on] = []; continue
        if l and on: n, c, s = l.split('|'); R[on].append((n, np.array(c.split(), float)/3, np.array(s.split(), float)/3))
    f = WORK+cid+'/studio.txt'                              # a car that is not in the game yet: the list made by tools/newcar/npz_for_cabin.py
    if not (R.get(cid+'@doors') or R.get(cid)) and os.path.exists(f): return [(n, np.array(c.split(), float)/3, np.array(s.split(), float)/3) for n, c, s in (l.strip().split('|') for l in open(f, encoding='utf8') if '|' in l)]
    return R.get(cid+'@doors') or R.get(cid)
class Car:
    def __init__(s, cid):
        s.id = cid; Z = np.load(WORK+cid+'/car.npz'); ks = sorted({k.rsplit('/', 1)[0] for k in Z.files}); s.studio = studio_parts(cid); raw = {k: Z[k+'/p'].astype(float) for k in ks}
        f = lambda p, d=np.zeros(3): np.stack([-p[..., 0], p[..., 2], p[..., 1]], -1)+d
        D = []                                              # where the root is: every part of the game file against the same part in Studio
        for k in ks:
            if not k.startswith('game/'): continue
            q = f(raw[k]).reshape(-1, 3); lo, hi = q.min(0), q.max(0)
            for n, c, z in s.studio:
                if n == k[5:].split('__')[-1] and abs(z-(hi-lo)).max() < .005 and (abs(c-(lo+hi)/2)[0] < .05): D.append(c-(lo+hi)/2)
        s.off = np.median(D, 0); s.fit = float(np.abs(np.array(D)-s.off).max())
        s.P, s.N, s.UV = {}, {}, {}
        for k in ks:
            if k.startswith('game/'): s.P[k[5:]] = f(raw[k], s.off); s.N[k[5:]] = f(Z[k+'/n'].astype(float)); s.UV[k[5:]] = Z[k+'/uv'].astype(float)
        g = np.concatenate([s.P[k].reshape(-1, 3) for k in s.P if 'Window' in k]); b = [k for k in ks if k.startswith('src/')]   # the source file by its glass
        w = [k for k in b if any(x in k.lower() for x in ('whindow', 'window', 'glass'))]
        if w:
            q = np.concatenate([f(raw[k]).reshape(-1, 3) for k in w]); s.scale = float(np.median(np.ptp(g, axis=0)/np.ptp(q, axis=0))); d = (g.min(0)+g.max(0))/2-s.scale*(q.min(0)+q.max(0))/2
            for k in b: s.P[k] = f(raw[k])*s.scale+d; s.N[k] = f(Z[k+'/n'].astype(float)); s.UV[k] = Z[k+'/uv'].astype(float)
    def tris(s, want): L = [s.P[k] for k in s.P if want(k)]; return np.concatenate(L) if L else np.zeros((0, 3, 3))
    def tree(s, want): return Tree(s.tris(want))
