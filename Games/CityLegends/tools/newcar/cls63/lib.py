"""Small geometry kit for extra_bentz_cls63s.py. A piece = [P, N, U]: triangles (n,3,3) in metres, corner normals (n,3,3), uv (n,3,2).
Car: front -Y, up +Z, left +X, ground 0. All shapes are made for the left side (x > 0) or the whole width and mirrored with mir()."""
import numpy as np
from mathutils.geometry import delaunay_2d_cdt
from mathutils import Vector

def unit(v): return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)
def facen(P): return unit(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]))
def ss(x, a=0., b=1.): t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def piece(P, N=None, U=None):
    P = np.asarray(P, float); a = np.linalg.norm(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]), axis=1); k = a > 1e-10; P = P[k]
    N = np.repeat(facen(P)[:, None], 3, 1) if N is None else unit(np.asarray(N, float)[k]); U = P[:, :, [0, 2]].copy() if U is None else np.asarray(U, float)[k]
    return [P, N, U]
def join(*L): L = [q for q in L if len(q[0])]; return [np.concatenate([q[i] for q in L]) for i in range(3)]
def mir(q): f = np.array([-1, 1, 1.]); return [(q[0] * f)[:, ::-1], (q[1] * f)[:, ::-1], q[2][:, ::-1]]
def both(q): return join(q, mir(q))
def face_out(q):
    """turn triangles round that look against their own normals"""
    k = (facen(q[0]) * q[1].sum(1)).sum(1) < 0
    for i in range(3): q[i] = q[i].copy(); q[i][k] = q[i][k][:, ::-1]
    return q
def smooth(P, deg=35, U=None):
    """corner normals from the shape: faces that meet under `deg` share theirs"""
    n = np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]); fn = unit(n); _, ix = np.unique(np.round(P.reshape(-1, 3), 5), axis=0, return_inverse=True); ix = ix.ravel()
    od = np.argsort(ix, kind="stable"); cut = np.flatnonzero(np.diff(ix[od])) + 1; N = np.zeros((len(ix), 3)); c = np.cos(np.radians(deg)); f = np.arange(len(ix)) // 3
    e = np.stack([unit(P[:, 1] - P[:, 0]), unit(P[:, 2] - P[:, 1]), unit(P[:, 0] - P[:, 2])], 1); w = np.arccos(np.clip(-(e * np.roll(e, 1, 1)).sum(2), -1, 1)).ravel()
    for g in np.split(od, cut): a = fn[f[g]]; N[g] = ((a @ a.T > c)[:, :, None] * (a * w[g][:, None])[None]).sum(1)
    return piece(P, N.reshape(-1, 3, 3), U)
def grid(V, closed_u=False, closed_v=False):
    """V (a,b,3) -> triangles"""
    if closed_u: V = np.concatenate([V, V[:1]])
    if closed_v: V = np.concatenate([V, V[:, :1]], 1)
    a, b, c, d = V[:-1, :-1], V[1:, :-1], V[1:, 1:], V[:-1, 1:]
    return np.concatenate([np.stack([a, b, c], 2).reshape(-1, 3, 3), np.stack([a, c, d], 2).reshape(-1, 3, 3)])
def loft(V, deg=40, closed_u=False, closed_v=False, ref=None, flip=False):
    """a skin over a grid of points; ref = a point the skin must look away from (or flip)"""
    P = grid(np.asarray(V, float), closed_u, closed_v); 
    if ref is not None: flip = ((facen(P) * (P.mean(1) - np.asarray(ref))).sum(1)).sum() < 0
    return smooth(P[:, ::-1] if flip else P, deg)
def sweep(path, prof, up=(0, 0, 1), deg=40, caps=True, scale=None):
    """prof (m,2: side, up) closed, clockwise or not, carried along path (n,3)"""
    path = np.asarray(path, float); t = unit(np.gradient(path, axis=0)); up = np.asarray(up, float); s = unit(np.cross(t, up)); w = np.cross(s, t); prof = np.asarray(prof, float)
    k = np.ones(len(path)) if scale is None else np.asarray(scale, float); V = path[:, None] + (s[:, None] * prof[None, :, :1] + w[:, None] * prof[None, :, 1:]) * k[:, None, None]
    P = [grid(V, closed_v=True)]
    if caps:
        for V0, r in ((V[0], 1), (V[-1], -1)): c = V0.mean(0); Q = np.stack([np.repeat(c[None], len(V0), 0), V0, np.roll(V0, -1, 0)], 1)[:, ::r]; P.append(Q)
    P = np.concatenate(P); vol = (P[:, 0] - path.mean(0)) * np.cross(P[:, 1] - path.mean(0), P[:, 2] - path.mean(0)); return smooth(P[:, ::-1] if vol.sum() < 0 else P, deg)
def rrect(w, h, r, n=5, skew=0.):
    """round-cornered rectangle, points against the clock, middle 0; skew: x += skew * y"""
    p = []
    for cx, cy, a in ((w / 2 - r, h / 2 - r, 0), (-w / 2 + r, h / 2 - r, 90), (-w / 2 + r, -h / 2 + r, 180), (w / 2 - r, -h / 2 + r, 270)):
        for t in np.radians(a + np.linspace(0, 90, n)): p.append((cx + r * np.cos(t), cy + r * np.sin(t)))
    p = np.array(p); p[:, 0] += skew * p[:, 1]; return p
def round_poly(pts, r, n=5):
    """polygon with every corner rounded (r: one number or one per corner), points in the same order"""
    pts = np.asarray(pts, float); r = np.broadcast_to(r, len(pts)); out = []
    for i, p in enumerate(pts):
        if r[i] <= 0: out.append(p[None]); continue
        a, b = unit(pts[i - 1] - p), unit(pts[(i + 1) % len(pts)] - p); h = np.arccos(np.clip(a @ b, -1, 1)) / 2; d = min(r[i] / np.tan(h), .45 * np.linalg.norm(pts[i - 1] - p), .45 * np.linalg.norm(pts[(i + 1) % len(pts)] - p)); t = np.linspace(0, 1, n)[:, None]
        out.append((1 - t) ** 2 * (p + a * d) + 2 * t * (1 - t) * p + t * t * (p + b * d))
    return np.concatenate(out)
def dense(p, step, closed=True):
    """more points on a line, none further apart than step; the old points stay"""
    p = np.asarray(p, float); q = np.concatenate([p, p[:1]]) if closed else p; out = []
    for a, b in zip(q[:-1], q[1:]): k = max(1, int(np.ceil(np.linalg.norm(b - a) / step))); out.append(a + (b - a) * (np.arange(k) / k)[:, None])
    return np.concatenate(out + ([] if closed else [q[-1:]]))
def inside(p, poly):
    x, y = p[:, 0], p[:, 1]; a, b = poly, np.roll(poly, -1, 0); r = np.zeros(len(p), bool)
    for (x0, y0), (x1, y1) in zip(a, b):
        if y0 != y1: r ^= ((y0 > y) != (y1 > y)) & (x < (x1 - x0) * (y - y0) / (y1 - y0) + x0)
    return r
def fill(outer, holes, step, keep=.45):
    """triangles (index lists) and points of a flat shape with holes: outer (n,2), holes [(m,2)], inside points on a staggered net"""
    L = [np.asarray(outer, float)] + [np.asarray(h, float) for h in holes]; sx, sy = np.broadcast_to(step, 2); lo, hi = L[0].min(0), L[0].max(0)
    X, Y = np.meshgrid(np.arange(lo[0], hi[0], sx), np.arange(lo[1], hi[1], sy)); X[1::2] += sx / 2; g = np.stack([X.ravel(), Y.ravel()], 1); k = inside(g, L[0])
    for h in L[1:]: k &= ~inside(g, h)
    g = g[k]; B = np.concatenate(L) / [sx, sy]; q = g / [sx, sy]
    if len(q): d = np.sqrt(((q[:, None] - B[None]) ** 2).sum(2)).min(1); g = g[d > keep]
    pts = np.concatenate(L + [g]); E = []; o = 0
    for h in L: E += [(o + i, o + (i + 1) % len(h)) for i in range(len(h))]; o += len(h)
    v, _, f, *_ = delaunay_2d_cdt([Vector(p) for p in pts], E, [], 0, 1e-7); v = np.array([p[:] for p in v]); f = np.array([t[:] for t in f if len(t) == 3]); m = v[f].mean(1); k = inside(m, L[0])
    for h in L[1:]: k &= ~inside(m, h)
    return v, f[k]
def clip(q, g):
    """keep the part of a piece where g(points) > 0 -> (piece, cut lines [(2,3)])"""
    P, N, U = q; s = g(P.reshape(-1, 3)).reshape(-1, 3); full = (s >= 0).all(1); some = ~full & (s > 0).any(1); out = [[P[full]], [N[full]], [U[full]]]; cuts = []
    for i in np.flatnonzero(some):
        pv = [np.concatenate([P[i, j], N[i, j], U[i, j], s[i, j:j + 1]]) for j in range(3)]; r = []; c = []
        for j in range(3):
            a, b = pv[j], pv[(j + 1) % 3]
            if a[-1] >= 0: r.append(a)
            if (a[-1] >= 0) != (b[-1] >= 0): m = a + (b - a) * (a[-1] / (a[-1] - b[-1])); r.append(m); c.append(m[:3])
        for j in range(1, len(r) - 1): t = np.array([r[0], r[j], r[j + 1]]); out[0].append(t[None, :, :3]); out[1].append(t[None, :, 3:6]); out[2].append(t[None, :, 6:8])
        if len(c) == 2: cuts.append(np.array(c))
    return [np.concatenate(o) for o in out], np.array(cuts).reshape(-1, 2, 3)
def islands(P):
    _, ix = np.unique(np.round(P.reshape(-1, 3) / 2e-4).astype(np.int64), axis=0, return_inverse=True); ix = ix.reshape(-1, 3); lab = np.arange(ix.max() + 1)
    while True:
        m = lab[ix].min(1); new = lab.copy()
        for c in range(3): np.minimum.at(new, ix[:, c], m)
        new = new[new]
        if (new == lab).all(): return lab[ix[:, 0]]
        lab = new
def cast(P, O, d, N=None):
    """first hit of rays: distance (nan = none), and the smooth normal there"""
    a = P[:, 0]; e1 = P[:, 1] - a; e2 = P[:, 2] - a; O, d = np.broadcast_arrays(np.atleast_2d(O), np.atleast_2d(d)); out = np.full(len(O), np.nan); nn = np.zeros((len(O), 3))
    for i, (o, q) in enumerate(zip(O, d)):
        p = np.cross(q, e2); det = (e1 * p).sum(1); ok = abs(det) > 1e-13; inv = np.where(ok, 1 / np.where(ok, det, 1), 0); s = o - a; u = (s * p).sum(1) * inv; w = np.cross(s, e1); v = (w @ q) * inv; t = (e2 * w).sum(1) * inv
        k = np.flatnonzero(ok & (u >= -1e-5) & (v >= -1e-5) & (u + v <= 1 + 1e-5) & (t > 0))
        if len(k):
            j = k[t[k].argmin()]; out[i] = t[j]
            if N is not None: nn[i] = N[j, 0] * (1 - u[j] - v[j]) + N[j, 1] * u[j] + N[j, 2] * v[j]
    return (out, unit(nn)) if N is not None else out
