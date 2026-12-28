"""LX 570: our own changes and new pieces. change(B, Z): B = {part: [P (n,3,3), N, U]}, Z = sorted.npz -> B. Runs inside Blender (ray trees).
Left lamp shapes are written once and mirrored. Metres."""
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

SOLID = lambda n: not n.startswith(("SeeThrough", "LampFx", "Body_Cabin"))
unit = lambda v: v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)
face_n = lambda P: unit(np.cross(P[:, 1] - P[:, 0], P[:, 2] - P[:, 0]))


def tree(P): return BVHTree.FromPolygons(P.reshape(-1, 3).tolist(), np.arange(len(P) * 3).reshape(-1, 3).tolist(), all_triangles=True)
def put(B, name, P, N):
    P, N = np.asarray(P, float), np.asarray(N, float); U = np.zeros((len(P), 3, 2)); old = B.get(name); B[name] = [np.concatenate(x) for x in zip(old, (P, N, U))] if old else [P, N, U]
def take(B, name, k): got = [x[k] for x in B[name]]; B[name] = [x[~k] for x in B[name]]; return got


def sheet(G):
    """grid of points (a, b, 3) -> triangles and smooth normals (seen from outside: a x b)"""
    G = np.asarray(G, float); da, db = np.gradient(G, axis=0), np.gradient(G, axis=1); n = unit(np.cross(da, db)); P, N = [], []
    for q, o in ((G, P), (n, N)):
        a, b, c, d = q[:-1, :-1], q[1:, :-1], q[1:, 1:], q[:-1, 1:]; o.append(np.stack([a, b, c], 2).reshape(-1, 3, 3)); o.append(np.stack([a, c, d], 2).reshape(-1, 3, 3))
    return np.concatenate(P), np.concatenate(N)


def drape(T, X, Zz, way, depth):
    """points at (X, Zz) seen from behind (+1) or in front (-1) laid on the skin T, `depth` m under it (minus = proud)"""
    out = np.zeros(X.shape + (3,)); miss = 0
    for i in np.ndindex(X.shape):
        h = T.ray_cast(Vector((X[i], way * 4, Zz[i])), Vector((0, -way, 0)))
        if h[0] is None: miss += 1; out[i] = np.nan; continue
        n = np.array(h[1]); n = n if n[1] * way > 0 else -n; out[i] = np.array(h[0]) - n * depth
    if miss: print("DRAPE missed", miss, "of", X.size, "at x", X.min(), X.max(), "z", Zz.min(), Zz.max())
    return out


def both(B, name, P, N, split=False):
    """the left piece and its mirror image"""
    m = np.array([-1, 1, 1]); put(B, name + ("L" if split else ""), P, N); put(B, name + ("R" if split else ""), (P * m)[:, ::-1], (N * m)[:, ::-1])


def strip(T, quad, way, depth, na=14, nb=4, crown=0.):
    """a band between four corners (x, z): start low, start high, end high, end low"""
    a, b = np.meshgrid(np.linspace(0, 1, na), np.linspace(0, 1, nb), indexing="ij"); q = np.array(quad, float); f = lambda c: (1 - a) * ((1 - b) * q[0, c] + b * q[1, c]) + a * ((1 - b) * q[3, c] + b * q[2, c])
    return lay(T, f(0), f(1), way, depth - crown * np.sin(b * np.pi))


def lay(T, X, Zz, way, depth):
    G = np.zeros(X.shape + (3,)); D = np.broadcast_to(depth, X.shape); S = drape(T, X, Zz, way, 0.); E = drape(T, X, Zz, way, 1e-3); G = S + (E - S) * (D * 1e3)[..., None]
    P, N = sheet(G); ok = np.isfinite(P).all((1, 2)); P, N = P[ok], np.nan_to_num(N[ok]); f = face_n(P)
    if len(P) and (f[:, 1] * way).mean() < 0: P, N, f = P[:, ::-1], N[:, ::-1], -f
    bad = (N * f[:, None]).sum(2) < 0; N[bad] *= -1; flat = np.linalg.norm(N, axis=2) < .5; N[flat] = np.repeat(f[:, None], 3, 1)[flat]; return P, N


def button(T, x, z, way, r, up, segs=20, sx=1., power=2.):
    """a flat round (or rounded box) cap laid on the skin, `up` proud, with a rounded edge"""
    prof = [(0, 1), (.55, 1), (.86, 1), (.95, .82), (1, .45), (1.02, -.3)]; t = np.linspace(0, 2 * np.pi, segs + 1); c, s = np.cos(t), np.sin(t); k = (np.abs(c) ** power + np.abs(s) ** power) ** (-1 / power)
    X = np.array([[x + r * sx * q * a * b for a, b in zip(c, k)] for q, _ in prof]); Zz = np.array([[z + r * q * a * b for a, b in zip(s, k)] for q, _ in prof]); D = np.array([[-up * h] * len(t) for _, h in prof]); P, N = lay(T, X, Zz, way, D)
    return P, N


def shell(B, name, src, off, split=True):
    P, N = src[0], unit(src[1]); P = P + N * off
    if not split: return put(B, name, P, N)
    k = P[:, :, 0].mean(1) > 0; put(B, name + "L", P[k], N[k]); put(B, name + "R", P[~k], N[~k])


def pick(B, name, x0, y0, z0, x1, y1, z1):
    C = B[name][0].mean(1); C[:, 0] = np.abs(C[:, 0]); return ((C >= [x0, y0, z0]) & (C <= [x1, y1, z1])).all(1)


def change(B, Z):
    import lx570_steps as st
    for n, (P, N, U) in B.items():   # corners lit from the wrong side (more than 60 degrees off their face): the face's own direction
        f = np.repeat(face_n(P)[:, None], 3, 1); bad = (unit(N) * f).sum(2) < .5; N[bad] = f[bad]
    st.sunroof(B); st.pinholes(B); st.badge(B); st.covers(B); st.tail(B); st.front(B); st.inner_paint(B); st.clean(B)
    return B
