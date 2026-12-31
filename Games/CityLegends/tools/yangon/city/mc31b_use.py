"""mc31b_use.py: the finished floor of mc31b_field.py (run that first), and the invisible boxes that carry wheels and feet."""
import os, pickle
import numpy as np
import mc31_spec as S
X0, Z0, Q = 34560, 27020, 2
globals().update(pickle.load(open(os.path.join(S.ROOT, "build/swarm31/plaza_melia/work/field.pkl"), "rb"))); NZ, NX = FF.shape


def F(x, z):
    u, v = np.clip((np.asarray(x, float) - X0) * Q - .5, 0, NX - 2), np.clip((np.asarray(z, float) - Z0) * Q - .5, 0, NZ - 2); i, j = u.astype(int), v.astype(int); a, b = u - i, v - j
    return FF[j, i] * (1 - a) * (1 - b) + FF[j, i + 1] * a * (1 - b) + FF[j + 1, i] * (1 - a) * b + FF[j + 1, i + 1] * a * b


def boxes(kerb=.62):
    """tilted boxes, largest first: only where the new floor lies more than .12 over the old one, or over a slot. x y z, sx sy sz, and the up axis"""
    T = np.where(INS, FF + kerb - .12, FF); need = (land | INS) & (T - base > .12); o = []
    def go(j, i, n):
        m = need[j:j + n, i:i + n]
        if not m.any(): return
        ok = (land | INS)[j:j + n, i:i + n]; h = T[j:j + n, i:i + n]; zz, xx = np.mgrid[0:m.shape[0], 0:m.shape[1]]; A = np.stack([xx.ravel(), zz.ravel(), np.ones(m.size)], 1).astype(float); w = ok.ravel()
        c, *_ = np.linalg.lstsq(A[w], h.ravel()[w], rcond=None); e = np.abs(A[w] @ c - h.ravel()[w]).max() if w.sum() > 3 else 9; one = len(np.unique(INS[j:j + n, i:i + n][ok])) == 1
        if ok.all() and one and e < .10 or n <= 3:
            if n <= 3 and ok.mean() < .7: return
            q = (n - 1) / 2; y = c @ (q, q, 1); u = np.array((-c[0] * Q, 1, -c[1] * Q)); u /= np.linalg.norm(u); s = n / Q; p = np.array((X0 + (i + n / 2) / Q, y, Z0 + (j + n / 2) / Q)) - u * .5; o.append([*p.round(3), s + .04, 1, s + .04, *u.round(4)]); return
        a = n // 2
        for dj in (0, a):
            for di in (0, a): go(j + dj, i + di, a)
    for j in range(0, NZ, 24):
        for i in range(0, 520, 24): go(j, i, 24)
    return o
if __name__ == "__main__": b = boxes(); print(len(b), np.unique([q[3] for q in b], return_counts=True))
