"""The box tree of tools/cabins/geo.py, built with numba (450,000 triangles in half a second)."""
import numpy as np
from numba import njit


@njit(cache=True)
def _grow(lo, hi, mid, o, tmp):
    n = len(o); B = np.empty((2*n+8, 6)); K = np.full((2*n+8, 4), -1, np.int64); st = np.empty((256, 4), np.int64); st[0] = (0, n, -1, 0); sp = 1; nk = 0
    while sp:
        sp -= 1; a, b, par, side = st[sp]; k = nk; nk += 1; K[k, 0] = a; K[k, 1] = b
        w = -1.; ax = 0; cut = 0.
        for x in range(3):
            u = 1e30; v = -1e30; mu = 1e30; mv = -1e30
            for i in range(a, b): t = o[i]; u = min(u, lo[t, x]); v = max(v, hi[t, x]); mu = min(mu, mid[t, x]); mv = max(mv, mid[t, x])
            B[k, x] = u; B[k, x+3] = v
            if mv-mu > w: w = mv-mu; ax = x; cut = (mu+mv)/2
        if par >= 0: K[par, 2+side] = k
        if b-a <= 6: continue
        m = a; z = 0
        for i in range(a, b):
            t = o[i]
            if mid[t, ax] < cut: o[m] = t; m += 1
            else: tmp[z] = t; z += 1
        for i in range(z): o[m+i] = tmp[i]
        if m == a or m == b or sp > 180: m = (a+b)//2  # (all in one spot)
        st[sp] = (a, m, k, 0); st[sp+1] = (m, b, k, 1); sp += 2
    return B[:nk], K[:nk]


class Tree:
    def __init__(s, T):
        s.T = np.ascontiguousarray(T, float); lo, hi = s.T.min(1), s.T.max(1); s.i = np.arange(len(T)); s.B, s.K = _grow(lo, hi, (lo+hi)/2, s.i, np.empty(len(T), np.int64)); s.S = np.ascontiguousarray(s.T[s.i])
