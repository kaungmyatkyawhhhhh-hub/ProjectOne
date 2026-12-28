"""python tools/newcar/m3f80/closing.py  (after build.py): Roblox does not draw the back of a face. Every triangle that an outside eye meets from behind gets a second one, facing the other way, 0.4 mm off so that Blender does not weld the two."""
import sys; sys.argv = [sys.argv[0], 'raw']
import numpy as np, check as C
FILE = C.OUT+'parts.npz'; solid = np.array([not k.startswith('SeeThrough') for k in C.K])[C.own]; hit = np.zeros(len(C.P), int)
V = [(np.cos(a)*np.cos(e), np.sin(a)*np.cos(e), np.sin(e)) for e in np.radians((-14, 0, 12, 30, 55)) for a in np.radians(np.arange(0, 360, 30)+7)]
V += [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (.3, 1, .1), (-.3, 1, .1), (.1, 1, .2), (-.1, 1, .2), (1, .2, .4), (-1, .2, .4), (1, .5, 0), (1, -.5, 0), (-1, .5, 0), (-1, -.5, 0)]
for v in V:
    w, a, b, c, W, z, ix = C.look(v, sel=solid); i = ix[..., 0]; hole = (i >= 0)&((C.f[i]*w).sum(-1) < -.02); z2 = C.look(v, sel=~solid)[5]; hole &= (z2[..., 0] > 1e8)&(z[..., 0] < 1e8)
    n = np.bincount(i[hole], minlength=len(C.P)); hit = np.maximum(hit, n)
Z = dict(np.load(FILE)); tot = 0
for q, k in enumerate(C.K):
    j = np.where((C.own == q)&(hit >= 4)&solid)[0]
    if not len(j): continue
    j0 = j-np.where(C.own == q)[0][0]; p, n = Z[k+'/p'], Z[k+'/n']; assert abs(p[j0]-C.P[j]).max() < 1e-4, k
    Z[k+'/p'] = np.concatenate([p, (p[j0]-n[j0]*.0004)[:, ::-1]]); Z[k+'/n'] = np.concatenate([n, -n[j0][:, ::-1]]); tot += len(j); print('closed', k, len(j))
C.Z.close(); np.savez(FILE, **Z); print('closed in all', tot, 'triangles', sum(len(v) for k, v in Z.items() if k.endswith('/p')))
