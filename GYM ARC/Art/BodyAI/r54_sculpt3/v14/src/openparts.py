# which parts of base.npz have an edge that is not shared by exactly two triangles (same merge as closed.py)
import numpy as np, os; H = os.path.dirname(os.path.abspath(__file__)); B = np.load(f'{H}/base.npz'); o = []
for n in ('UpperTorso', 'UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg'):
    V, F = B[n + '_V'], B[n + '_F']; _, i = np.unique(np.round(V, 4), axis=0, return_inverse=True); f = i.ravel()[F]; f = f[(f[:, 0] != f[:, 1]) & (f[:, 1] != f[:, 2]) & (f[:, 0] != f[:, 2])]; e = np.sort(np.r_[f[:, :2], f[:, 1:], f[:, [2, 0]]], 1); _, c = np.unique(e, axis=0, return_counts=True)
    if (c != 2).any(): o.append(n)
print(','.join(o))
