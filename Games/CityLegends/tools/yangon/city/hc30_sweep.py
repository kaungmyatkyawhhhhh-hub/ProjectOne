"""High Court 30: runs a cornice profile along a plan line, with mitred corners"""
from hc30_kit import *


def mitre(path, d, closed=False):
    p = [np.array(q, float) for q in path]; out = []; n = len(p)
    for i in range(n):
        E = []
        if closed or i > 0: E.append(p[i] - p[i - 1])
        if closed or i < n - 1: E.append(p[(i + 1) % n] - p[i])
        N = [np.array([-q[1], q[0]]) / np.linalg.norm(q) for q in E]; m = N[0] if len(N) == 1 else (N[0] + N[1]) / (1 + N[0] @ N[1]); out.append(p[i] + m * d)
    return out


def sweep(path, prof, closed=False, caps=(True, True)):
    """run a profile along the plan path. prof = [(d, y), (mesh, ORN row or None, tint), (d, y), ...]"""
    pt, kind = prof[0::2], prof[1::2]; L = [mitre(path, d, closed) for d, _ in pt]; n = len(path); s = [0.0]
    for i in range(1, n + 1): s.append(s[-1] + float(np.linalg.norm(np.subtract(path[i % n], path[i - 1]))))
    for i in range(n if closed else n - 1):
        j = (i + 1) % n; e = Edge(path[i], path[j])
        for q, (k, row, col) in enumerate(kind):
            (d0, y0), (d1, y1) = pt[q], pt[q + 1]; a, b, c, d = L[q][i], L[q][j], L[q + 1][j], L[q + 1][i]; nn = e.N * (y1 - y0) + np.array([0, -(d1 - d0), 0])
            quad(k, (a[0], y0, a[1]), (b[0], y0, b[1]), (c[0], y1, c[1]), (d[0], y1, d[1]), nn, [(((p_ - np.array(path[i])) @ e.u + s[i]) / 20.8, t[1]) for p_, t in zip((a, b, c, d), orn(row, 0, 1))] if row else None, col)
    if not closed:
        for on, i, j in ((caps[0], 0, 1), (caps[1], n - 1, n - 2)):
            if not on: continue
            t = np.subtract(path[i], path[j]); c = [(L[q][i][0], pt[q][1], L[q][i][1]) for q in range(len(pt))]; m = np.mean(c, axis=0)
            for q in range(len(c)): tri("CRM", m, c[q], c[(q + 1) % len(c)], (t[0], 0, t[1]))
