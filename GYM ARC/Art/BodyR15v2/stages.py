"""Project each part's low topology onto every stage surface (same vertices/UVs/faces -> one normal map per part)."""
import numpy as np, glob, os
from scipy import ndimage
P = 'out/parts'; g0 = np.load(f'{P}/grid.npy'); lo = g0[:3]; VOX = g0[3]
STAGES = [0, .2, .4, .6, .8, 1.0, 1.4]
def read(p):
    V, T, F = [], [], []
    for l in open(p):
        if l.startswith('v '): V.append([float(x) for x in l.split()[1:4]])
        elif l.startswith('vt '): T.append([float(x) for x in l.split()[1:3]])
        elif l.startswith('f '): F.append([[int(x) for x in t.split('/')[:2]] for t in l.split()[1:]])
    return np.array(V), np.array(T), F
def sample(D, p):
    k = ((p - lo) / VOX).T; return ndimage.map_coordinates(D, k, order=1, mode='nearest')
tot = {}
for topo in sorted(glob.glob(f'{P}/*_topo.obj')):
    part = os.path.basename(topo)[:-9]; V, T, F = read(topo)
    for g in STAGES:
        if g in (0, .2, .4): continue   # made directly by dec_uv.py
        D = np.load(f'{P}/D_{part}_{g}.npy').astype(np.float32); v = V.copy()
        for it in range(24):
            d = sample(D, v); e = VOX
            gr = np.stack([(sample(D, v + e * np.eye(3)[i]) - sample(D, v - e * np.eye(3)[i])) / (2 * e) for i in range(3)], 1)
            gn = np.maximum((gr ** 2).sum(1), 1e-6)
            v = v - np.clip(d / gn, -.03, .03)[:, None] * gr
        with open(f'{P}/{part}_g{g}.obj', 'w') as o:
            o.write(''.join('v %.4f %.4f %.4f\n' % tuple(p) for p in v)); o.write(''.join('vt %.5f %.5f\n' % tuple(t) for t in T))
            o.write(''.join('f ' + ' '.join(f'{a}/{b}' for a, b in f_) + '\n' for f_ in F))
        tot[g] = tot.get(g, 0) + len(F)
    print(part, 'res', np.abs(sample(D, v)).max().round(4))
print(tot)
