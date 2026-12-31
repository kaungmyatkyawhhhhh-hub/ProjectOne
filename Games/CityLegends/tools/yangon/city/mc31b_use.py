"""mc31b_use.py: the finished floor of mc31b_field.py (run that first), and the invisible boxes that carry wheels and feet."""
import os, pickle
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")
import numpy as np
import mc31_spec as S
X0, Z0, Q = 34560, 27020, 2
globals().update(pickle.load(open(os.path.join(S.ROOT, "build/swarm31/plaza_melia/work/field.pkl"), "rb"))); NZ, NX = FF.shape


def F(x, z):
    u, v = np.clip((np.asarray(x, float) - X0) * Q - .5, 0, NX - 2), np.clip((np.asarray(z, float) - Z0) * Q - .5, 0, NZ - 2); i, j = u.astype(int), v.astype(int); a, b = u - i, v - j
    return FF[j, i] * (1 - a) * (1 - b) + FF[j, i + 1] * a * (1 - b) + FF[j + 1, i] * (1 - a) * b + FF[j + 1, i + 1] * a * b


def boxes(kerb=.62):
    """tilted boxes, largest first: only where the new floor lies more than .16 over the old one, or over a slot. x y z, sx sy sz, and the up axis"""
    o = []
    def go(j, i, n, T, need, zone, least):
        m = need[j:j + n, i:i + n]
        if not m.any(): return
        ok = zone[j:j + n, i:i + n]; h = T[j:j + n, i:i + n]; zz, xx = np.mgrid[0:m.shape[0], 0:m.shape[1]]; A = np.stack([xx.ravel(), zz.ravel(), np.ones(m.size)], 1).astype(float); w = ok.ravel()
        c, *_ = np.linalg.lstsq(A[w], h.ravel()[w], rcond=None); e = np.abs(A[w] @ c - h.ravel()[w]).max() if w.sum() > 3 else 9
        if ok.all() and e < .17 or n <= 6:
            if n <= 6 and (ok.mean() < (.2 if (base[j:j + n, i:i + n] < 0).any() and Z0 + j / Q < 27625 else .55) or m.mean() < .12): return
            q = (n - 1) / 2; y = c @ (q, q, 1); u = np.array((-c[0] * Q, 1, -c[1] * Q)); u /= np.linalg.norm(u); s = n / Q; p = np.array((X0 + (i + n / 2) / Q, y, Z0 + (j + n / 2) / Q)) - u * .5; o.append([*p.round(3), s + .04, 1, s + .04, *u.round(4)]); return
        if n <= least: return
        a = n // 2
        for dj in (0, a):
            for di in (0, a): go(j + dj, i + di, a, T, need, zone, least)
    for j in range(0, NZ, 24):
        for i in range(0, 520, 24): 
            go(j, i, 24, FF, land & ~INS & (FF - base > .16), land & ~INS, 6); go(j, i, 24, FF + kerb - .12, INS, INS, 12)
    for z0 in (27556, 27564, 27572, 27594, 27602, 27610):                # the seam where a mall ramp's floor meets the road
        j = int((z0 + 2 - Z0) * Q); i = np.where(land[j])[0]; i = i[i > (34610 - X0) * Q][0]; x = X0 + i / Q; y0, y1 = base[j, i - 3], float(F(x + 2.5, z0 + 2)); a = (y1 - y0) / 4; u = np.array((-a, 1, 0)); u /= np.linalg.norm(u); c = np.array((x + .5, (y0 + y1) / 2, z0 + 2)) - u * .5; o.append([*c.round(3), 4.2, 1, 8.1, *u.round(4)])
    return o
if __name__ == "__main__": b = boxes(); print(len(b), np.unique([q[3] for q in b], return_counts=True))
