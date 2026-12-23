# closed.py <letters> : every part closed after merging equal points? open or overused edges per part (0 = closed), with where they are
import sys, os, numpy as np, trimesh
H = os.path.dirname(os.path.abspath(__file__)); D = sys.argv[2] if len(sys.argv) > 2 else H; bad = 0
for l in sys.argv[1].split(','):
    for n, g in trimesh.load(f'{D}/Body30{l}.glb', process=False).geometry.items():
        V = np.asarray(g.vertices); _, i, inv = np.unique(np.round(V, 5), axis=0, return_index=True, return_inverse=True); F = inv.ravel()[np.asarray(g.faces)]; dead = (F[:, 0] == F[:, 1]) | (F[:, 1] == F[:, 2]) | (F[:, 0] == F[:, 2]); F = F[~dead]; E = np.sort(np.r_[F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]], 1); u, c = np.unique(E, axis=0, return_counts=True); o = u[c != 2]
        if len(o) or dead.any(): bad += len(o) > 0; print(l, n, 'edges not shared by exactly 2:', len(o), 'zero triangles:', int(dead.sum()), 'at', V[i[o[:3, 0]]].round(3).tolist() if len(o) else '')
print('closed PASS' if not bad else f'closed FAIL {bad} parts')
