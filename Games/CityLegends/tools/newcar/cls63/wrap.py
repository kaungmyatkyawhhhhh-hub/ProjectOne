"""A bumper skin as a distance r(angle, z) from an upright axis: flat outlines in (u, z), u = angle x 1.15 (about metres along the skin)."""
import numpy as np
from .lib import *
K = 1.15

class Skin:
    """back: axis at y = c, looking +y (rear bumper) or -y (front)"""
    def __init__(s, c, back, r): s.c, s.g, s.r = c, (1 if back else -1), r
    def at(s, u, z):
        t = np.asarray(u) / K; r = s.r(t, z); return np.stack([r * np.sin(t), s.c + s.g * r * np.cos(t), z + 0 * r], -1)
    def nor(s, u, z, e=.004): a, b = s.at(u + e, z) - s.at(u - e, z), s.at(u, z + e) - s.at(u, z - e); return unit(np.cross(a, b) * -s.g)
    def u_of_x(s, x, z):
        x, z = np.broadcast_arrays(np.asarray(x, float), np.asarray(z, float)); lo, hi = np.zeros(x.shape), np.full(x.shape, 1.2)
        for _ in range(40): m = (lo + hi) / 2; k = s.r(m, z) * np.sin(m) < x; lo, hi = np.where(k, m, lo), np.where(k, hi, m)
        return (lo + hi) / 2 * K
    def xz(s, pts): p = np.asarray(pts, float); return np.stack([s.u_of_x(p[:, 0], p[:, 1]), p[:, 1]], 1)

def panel(sk, outer, holes, step, nfix=None, out=0.):
    """the skin inside `outer`, without `holes` (all (n,2) in u, z); out = moved along the normal"""
    v, f = fill(outer, holes, step); P, N = sk.at(v[:, 0], v[:, 1]), sk.nor(v[:, 0], v[:, 1])
    if nfix is not None: N = nfix(v, P, N)
    P = P + N * out; return face_out(piece(P[f], N[f]))

def edge(sk, line, closed, rad, depth, seg=4, flip=1, out=0., back=None):
    """the edge of a hole rolls inwards: a round of radius rad, then a wall `depth` deep. line runs so that the hole lies on one side (flip = -1: the other).
    back: direction of the wall (default: against the skin's normal)"""
    line = np.asarray(line, float); P, N = sk.at(line[:, 0], line[:, 1]), sk.nor(line[:, 0], line[:, 1]); P = P + N * out; mid = np.abs(line[:, 0]) < 1e-6; N[mid, 0] = 0; N = unit(N)
    t = unit(np.roll(P, -1, 0) - np.roll(P, 1, 0)) if closed else unit(np.gradient(P, axis=0)); h = unit(np.cross(N, t)) * flip; h[mid, 0] = 0; h = unit(h); V, M = [], []
    for a in np.linspace(0, np.pi / 2, seg): V.append(P + rad * np.sin(a) * h - rad * (1 - np.cos(a)) * N); M.append(np.cos(a) * N + np.sin(a) * h)
    b = -N if back is None else np.broadcast_to(np.asarray(back, float), N.shape); V.append(V[-1] + depth * b); M.append(M[-1])
    V, M = np.array(V), np.array(M); return face_out(piece(grid(V, closed_v=closed), grid(M, closed_v=closed)))

def curve(xs, Y):
    """smooth line through points that never swings past them; Y (k,) or (k,m) -> f(x) with x (n,) or (m,) going with the columns"""
    xs, Y = np.asarray(xs, float), np.asarray(Y, float); h = np.diff(xs); one = Y.ndim == 1; W = Y[:, None] if one else Y; d = np.diff(W, axis=0) / h[:, None]; D = np.zeros_like(W); D[0], D[-1] = d[0], d[-1]
    if len(xs) > 2:
        a, b = d[:-1], d[1:]; w1, w2 = (2 * h[1:] + h[:-1])[:, None], (h[1:] + 2 * h[:-1])[:, None]; k = a * b > 0; D[1:-1] = np.where(k, (w1 + w2) / (w1 / np.where(k, a, 1) + w2 / np.where(k, b, 1)), 0)
    def f(x):
        x = np.clip(np.asarray(x, float), xs[0], xs[-1]); q = x.ravel(); i = np.clip(np.searchsorted(xs, q) - 1, 0, len(xs) - 2); H = h[i]; s = (q - xs[i]) / H; j = 0 if one else np.arange(W.shape[1])
        return ((1 + 2 * s) * (1 - s) ** 2 * W[i, j] + s * (1 - s) ** 2 * H * D[i, j] + s * s * (3 - 2 * s) * W[i + 1, j] - s * s * (1 - s) * H * D[i + 1, j]).reshape(x.shape)
    return f

def table(ts, zs, R):
    """smooth surface through a table: ts degrees, zs heights, R[z][t] -> f(theta, z)"""
    ts, zs, R = np.radians(np.asarray(ts, float)), np.asarray(zs, float), np.asarray(R, float); o = np.argsort(zs); zs = zs[o]; rows = [curve(np.concatenate([-ts[:0:-1], ts]), np.concatenate([r[:0:-1], r])) for r in R[o]]
    def f(t, z): t, z = np.broadcast_arrays(np.asarray(t, float), np.asarray(z, float)); return curve(zs, np.stack([g(t.ravel()) for g in rows]))(z.ravel()).reshape(t.shape)
    return f

def cut_curve(cuts, sk, top):
    """the cut's outer line on the left side: points sorted by angle, only those on the outermost skin"""
    p = cuts.reshape(-1, 3); p = p[p[:, 0] > -1e-4]; t = np.arctan2(p[:, 0], (p[:, 1] - sk.c) * sk.g); r = np.hypot(p[:, 0], p[:, 1] - sk.c); k = (r > .95) & (t < np.radians(top)); p, t, r = p[k], t[k], r[k]
    b = np.floor(t / np.radians(.4)).astype(int); big = np.array([r[abs(b - i) <= 1].max() for i in b]); k = r > big - .012; p, t, r = p[k], t[k], r[k]
    _, i = np.unique(np.round(p, 4), axis=0, return_index=True); p, t, r = p[i], t[i], r[i]; o = np.argsort(t); p, t, r = p[o], t[o], r[o]
    keep = [0]
    for i in range(1, len(t)):
        if t[i] - t[keep[-1]] > 2e-4: keep.append(i)
    return p[keep], t[keep], r[keep]
