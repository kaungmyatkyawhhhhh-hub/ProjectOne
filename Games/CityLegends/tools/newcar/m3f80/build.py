"""python tools/newcar/m3f80/build.py -> build/new4/bnw_m3_f80/parts.npz"""
import sys, os, time, importlib, numpy as np; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from kit import *
OUT = os.path.abspath(HERE+'/../../../build/new4/bnw_m3_f80')+'/'
def tuck(D, need=.009):
    """the M4's dark inner sheets lay close under its own skin: where they come nearer than `need` to today's skin they are pushed inwards"""
    from scipy.spatial import cKDTree; from shape import m4pts, M4; from flank import clear_doors; import numpy as np; import shape
    q, m = [], []
    for k, (P, N) in D.items():
        if 'Body_Paint' in k and 'Jamb' not in k:
            L = np.linalg.norm(P-np.roll(P, 1, 1), axis=2).max(1); n = np.clip(np.ceil(L/.012).astype(int), 1, 25)
            for c in np.unique(n): i, j = np.meshgrid(np.arange(c), np.arange(c), indexing='ij'); b = np.stack([(i+1/3)/c, (j+1/3)/c], -1).reshape(-1, 2); b = b[b.sum(1) < 1]; b = np.c_[b, 1-b.sum(1)]; q.append(np.einsum('kb,tbc->tkc', b, P[n == c]).reshape(-1, 3)); m.append(np.einsum('kb,tbc->tkc', b, N[n == c]).reshape(-1, 3))
    q, m = np.concatenate(q), np.concatenate(m); m /= np.maximum(np.linalg.norm(m, axis=1, keepdims=True), 1e-9); T = cKDTree(q)
    for k in ('Body_JambCover', 'Body_Under', 'Body_Trim'):
        P, N = D[k]; Z = np.load(OUT+'keep.npz')[k+'/p']; own = len(Z); p = P[:own].reshape(-1, 3).copy()          # kept pieces are laid first
        for _ in range(3): d, i = T.query(p, distance_upper_bound=.03); ok = np.isfinite(d); i = np.where(ok, i, 0); dep = -((p-q[i])*m[i]).sum(1); mv = np.where(ok&((k != 'Body_Trim')|((abs(p[:, 0]) > .60)&(p[:, 1] < -.6)&(p[:, 1] > -1.6)&(p[:, 2] > .84))), np.clip(need-dep, 0, .03), 0); p -= m[i]*mv[:, None]
        P = P.copy(); P[:own] = clear_doors(p.reshape(-1, 3, 3)); D[k] = (P, N); print('tucked', k, int((mv > 0).sum()))
    return D
if __name__ == '__main__':
    t = time.time(); B = Bag()
    for m in (sys.argv[1].split(',') if len(sys.argv) > 1 else ('kept', 'flank', 'top', 'boot', 'lamps', 'extra')):
        if os.path.exists(f'{HERE}/{m}.py'): importlib.import_module(m).build(B)
    from boot import trim_bumper; B.d['Body_Paint_BumperR'] = [trim_bumper(*[np.concatenate(v) for v in zip(*B.d['Body_Paint_BumperR'])])]
    D = tuck(B.done()); import numpy as np
    for k, (P, N) in D.items():                    # a direction that could not be worked out = the triangle's own
        bad = ~np.isfinite(N).all((1, 2)); g = np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]); g /= np.maximum(np.linalg.norm(g, axis=1, keepdims=True), 1e-12); N[bad] = g[bad][:, None]
        if bad.any(): print('no direction', k, bad.sum())
        if k.startswith(('LampFx', 'SeeThrough')): continue
        u = N/np.maximum(np.linalg.norm(N, axis=2, keepdims=True), 1e-9); d = (u*g[:, None]).sum(2); tn = d.mean(1) < -.3                 # turned faces over, wrongly lit corners get their own face's direction
        P[tn] = P[tn][:, ::-1]; N[tn] = N[tn][:, ::-1]; g[tn] *= -1; u[tn] = u[tn][:, ::-1]; d = (u*g[:, None]).sum(2); far = d < .45; N[far] = np.repeat(g[:, None], 3, 1)[far]
    for k, (P, N) in list(D.items()): ok = np.linalg.norm(np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]), axis=1) > 2e-9; D[k] = (P[ok], N[ok])
    import covers; B2 = Bag(); covers.lines(B2, D); q = B2.done()['Body_Trim']; D['Body_Trim'] = tuple(np.concatenate([a, b]) for a, b in zip(D['Body_Trim'], q))
    np.savez(OUT+'parts.npz', **{k+s: v[i].astype(np.float32) for k, v in D.items() for i, s in enumerate(('/p', '/n'))})
    print('triangles', sum(len(v[0]) for v in D.values()), {k: len(v[0]) for k, v in sorted(D.items())}, round(time.time()-t, 1), 's')
