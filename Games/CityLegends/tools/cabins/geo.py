"""Shapes for the cabin kit: plain numpy, metres. Every shape is (V, F) or (V, F, UV): points n x 3, triangles m x 3 (counter-clockwise seen from outside).
Local axes of a flat thing: x right, y up, z out of its face towards the viewer. Fr puts it into the car (X right, Y up, Z back, 0 = the car's root)."""
import numpy as np, shapely
from shapely.geometry import Polygon, LineString, box
from numba import njit, prange
pi = np.pi
unit = lambda v: np.asarray(v, float)/np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)
rad = np.radians

class Fr:
    """A place: origin o, axes x (right), y (up), z (out). Fr.look(o, out, up); f.at(dx, dy, dz) = moved in its own axes; f.turn('x', deg)."""
    def __init__(s, o=(0, 0, 0), x=(1, 0, 0), y=(0, 1, 0)):
        s.o = np.asarray(o, float); s.x = unit(x); s.z = unit(np.cross(s.x, y)); s.y = np.cross(s.z, s.x)
    @staticmethod
    def look(o, out, up=(0, 1, 0)): z = unit(out); return Fr(o, np.cross(up, z), np.cross(z, unit(np.cross(up, z))))
    def __call__(s, p): p = np.asarray(p, float); return s.o+p[..., :1]*s.x+p[..., 1:2]*s.y+p[..., 2:3]*s.z
    def inv(s, p): d = np.asarray(p, float)-s.o; return np.stack([d@s.x, d@s.y, d@s.z], -1)
    def at(s, dx=0, dy=0, dz=0): return Fr(s([dx, dy, dz]), s.x, s.y)
    def turn(s, ax, deg):
        a = rad(deg); c, n = np.cos(a), np.sin(a); x, y, z = s.x, s.y, s.z
        if ax == 'x': return Fr(s.o, x, c*y+n*z)
        if ax == 'y': return Fr(s.o, c*x-n*z, y)
        return Fr(s.o, c*x+n*y, c*y-n*x)

def join(*g):
    """Several shapes as one."""
    g = [x for x in g if x is not None and len(x[1])]; V, F, U, k = [], [], [], 0; uv = any(len(x) > 2 for x in g)
    for x in g: V.append(x[0]); F.append(np.asarray(x[1])+k); U.append(x[2] if len(x) > 2 else np.zeros((len(x[0]), 2))); k += len(x[0])
    return (np.concatenate(V), np.concatenate(F), np.concatenate(U)) if uv else (np.concatenate(V), np.concatenate(F))
def move(g, fr): return (fr(g[0]),)+tuple(g[1:])
def shift(g, dx=0, dy=0, dz=0): return (np.asarray(g[0], float)+[dx, dy, dz],)+tuple(g[1:])
def flip(g): return (g[0], np.asarray(g[1])[:, ::-1])+tuple(g[2:])
def mirror(g): V = np.array(g[0], float); V[:, 0] *= -1; return (V, np.asarray(g[1])[:, ::-1])+tuple(g[2:])

def grid(P, cu=False, cv=False, uv=None):
    """Skin over an m x n x 3 net of points (cu, cv: closed along the first / second way). Outside = (first way) x (second way); flip() if it is inside out."""
    P = np.asarray(P, float); m, n = P.shape[:2]; I = np.arange(m*n).reshape(m, n)
    if cu: I = np.concatenate([I, I[:1]])
    if cv: I = np.concatenate([I, I[:, :1]], 1)
    a, b, c, d = I[:-1, :-1].ravel(), I[:-1, 1:].ravel(), I[1:, 1:].ravel(), I[1:, :-1].ravel()
    V = P.reshape(-1, 3); s = np.linalg.norm(V[a]-V[c], axis=1) <= np.linalg.norm(V[b]-V[d], axis=1)+1e-9  # the shorter diagonal
    F = np.concatenate([np.where(s[:, None], np.stack([a, c, b], 1), np.stack([a, d, b], 1)), np.where(s[:, None], np.stack([a, d, c], 1), np.stack([b, d, c], 1))])
    ar = np.linalg.norm(np.cross(V[F[:, 1]]-V[F[:, 0]], V[F[:, 2]]-V[F[:, 0]]), axis=1); F = F[ar > 1e-12]
    return (V, F) if uv is None else (V, F, np.asarray(uv, float).reshape(-1, 2))

# ---------------------------------------------------------------- flat outlines (n x 2, counter-clockwise)
def rect(w, h, r=0, seg=3, cx=0, cy=0):
    r = min(r, w/2-1e-6, h/2-1e-6)
    if r <= 0: return np.array([[-w/2, -h/2], [w/2, -h/2], [w/2, h/2], [-w/2, h/2]])+[cx, cy]
    t = np.linspace(0, pi/2, seg+1); q = np.stack([np.cos(t), np.sin(t)], 1)*r; out = []
    for sx, sy, k in ((1, 1, 0), (-1, 1, 1), (-1, -1, 2), (1, -1, 3)): a = k*pi/2; R = np.array([[np.cos(a), np.sin(a)], [-np.sin(a), np.cos(a)]]); out.append(q@R+[sx*(w/2-r), sy*(h/2-r)])
    return np.concatenate(out)+[cx, cy]
def circle(r, n=24, cx=0, cy=0, ry=None): t = np.linspace(0, 2*pi, n, endpoint=False); return np.stack([np.cos(t)*r, np.sin(t)*(ry or r)], 1)+[cx, cy]
def poly(P, r=0, seg=3):
    """Any outline, its corners rounded with radius r (one number or one per corner)."""
    P = np.asarray(P, float); n = len(P); R = np.broadcast_to(r, n); out = []
    if Polygon(P).exterior.is_ccw is False: P, R = P[::-1], R[::-1]
    for i in range(n):
        a, b, c = P[i-1], P[i], P[(i+1) % n]; u, v = unit(a-b), unit(c-b); th = np.arccos(np.clip(u@v, -1, 1)); rr = min(R[i], .49*min(np.linalg.norm(a-b), np.linalg.norm(c-b))*np.tan(th/2))
        if rr < 1e-5 or th > pi-.02: out.append(b[None]); continue
        d = rr/np.tan(th/2); p0, p1 = b+u*d, b+v*d; m = b+unit(u+v)*rr/np.sin(th/2); a0, a1 = np.arctan2(*(p0-m)[::-1]), np.arctan2(*(p1-m)[::-1]); da = (a1-a0+pi) % (2*pi)-pi; k = max(1, int(round(seg*abs(da)/(pi/2)))) ; t = a0+da*np.linspace(0, 1, k+1); out.append(m+rr*np.stack([np.cos(t), np.sin(t)], 1))
    return np.concatenate(out)
def inset(P, d):
    """The outline moved inwards by d, point for point (mitred)."""
    P = np.asarray(P, float); e = unit(np.roll(P, -1, 0)-P); n = np.stack([-e[:, 1], e[:, 0]], 1); a = np.roll(n, 1, 0); m = a+n; return P+m*(d/np.maximum((m*n).sum(1), .35))[:, None]
def cuts(P, xs=(), ys=()):
    """Extra points on an outline where it crosses the lines x = ... and y = ... (so a bent panel has corners there)."""
    out = []; P = np.asarray(P, float)
    for a, b in zip(P, np.roll(P, -1, 0)):
        t = [0.]
        for k, L in ((0, xs), (1, ys)):
            for x in L:
                if (a[k]-x)*(b[k]-x) < 0: t.append((x-a[k])/(b[k]-a[k]))
        out += [a+(b-a)*q for q in sorted(t)]
    out = np.array(out); return out[np.linalg.norm(out-np.roll(out, 1, 0), axis=1) > 1e-7]
def fill(outer, holes=(), xs=(), ys=()):
    """Triangles over a flat outline with holes; xs, ys = lines where it may bend."""
    A = Polygon(outer, [h for h in holes]);
    if not A.is_valid: A = A.buffer(0)
    pieces = [A]
    for k, L in ((0, xs), (1, ys)):
        for x in L:
            nx = []
            for g in pieces:
                lo, hi = g.bounds[k], g.bounds[k+2]
                if not lo+1e-7 < x < hi-1e-7: nx.append(g); continue
                for bb in ((box(-9, -9, x, 9), box(x, -9, 9, 9)) if k == 0 else (box(-9, -9, 9, x), box(-9, x, 9, 9))):
                    q = g.intersection(bb); nx += [z for z in getattr(q, 'geoms', [q]) if z.geom_type == 'Polygon' and z.area > 1e-12]
            pieces = nx
    V = []
    for g in pieces:
        for t in shapely.constrained_delaunay_triangles(g).geoms:
            q = np.array(t.exterior.coords)[:3]
            e, f = q[1]-q[0], q[2]-q[0]
            if e[0]*f[1]-e[1]*f[0] < 0: q = q[::-1]
            V.append(q)
    V = np.array(V).reshape(-1, 2); K = np.round(V/1e-7).astype(np.int64); _, i, inv = np.unique(K, axis=0, return_index=True, return_inverse=True); F = inv.reshape(-1, 3); F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
    return V[i], F
def _ring(A, za, B, zb):
    """Wall between two outlines of the same length."""
    n = len(A); V = np.concatenate([np.c_[A, np.broadcast_to(za, n)], np.c_[B, np.broadcast_to(zb, n)]]); i = np.arange(n); j = (i+1) % n
    return V, np.concatenate([np.stack([i, i+n, j], 1), np.stack([j, i+n, j+n], 1)])

def plate(outer, depth=.006, bevel=.0015, holes=(), seg=1, uvbox=None, xs=(), ys=(), face=True, back=False, bend=None):
    """A flat piece with a soft edge: face at z = 0, walls down to z = -depth. holes = [(outline, depth, bevel)]: openings with their own soft edge and walls going in.
    uvbox (x0, y0, x1, y1, u0, v0, u1, v1): lays a piece of a picture on the face. bend(x, y) -> z: a curved face."""
    outer = cuts(outer, xs, ys); hs = [(cuts(np.asarray(h[0], float), xs, ys), h[1], h[2] if len(h) > 2 else bevel) for h in holes]; G = []
    b = min(bevel, depth*.9); V2, F2 = fill(inset(outer, b) if b else outer, [inset(h, -hb) if hb else h for h, _, hb in hs], xs, ys); top = (np.c_[V2, np.zeros(len(V2))], F2)
    prof = [(b*(1-np.sin(t)), -b*(1-np.cos(t))) for t in np.linspace(0, pi/2, seg+1)] if b else [(0, 0)]
    for (i0, z0), (i1, z1) in zip(prof, prof[1:]): G.append(_ring(inset(outer, i0) if i0 else outer, z0, inset(outer, i1) if i1 > 1e-9 else outer, z1))
    G.append(_ring(outer, -b, outer, -depth))
    if back: V3, F3 = fill(outer); G.append((np.c_[V3, np.full(len(V3), -depth)], F3[:, ::-1]))
    for h, hd, hb in hs:
        if hb: G.append(_ring(h, -hb, inset(h, -hb), 0))
        if hd: G.append(_ring(h, -hd, h, -hb))
    if not face: G = [g for g in G]
    else: G = [top]+G
    g = join(*G); V = g[0]
    if bend is not None: V = V.copy(); V[:, 2] += bend(V[:, 0], V[:, 1])
    if uvbox is None: return V, g[1]
    x0, y0, x1, y1, u0, v0, u1, v1 = uvbox; return V, g[1], np.stack([u0+(g[0][:, 0]-x0)/(x1-x0)*(u1-u0), v0+(g[0][:, 1]-y0)/(y1-y0)*(v1-v0)], 1)
def quad(w, h, uv=(0, 0, 1, 1), cx=0, cy=0, z=0):
    u0, v0, u1, v1 = uv; return np.array([[cx-w/2, cy-h/2, z], [cx+w/2, cy-h/2, z], [cx+w/2, cy+h/2, z], [cx-w/2, cy+h/2, z]]), np.array([[0, 1, 2], [0, 2, 3]]), np.array([[u0, v0], [u1, v0], [u1, v1], [u0, v1]], float)
def disc(outline, z=0): V, F = fill(outline); return np.c_[V, np.full(len(V), z)], F

# ---------------------------------------------------------------- round and long things
def rbox(w, h, d, r=.003, seg=1, faces='LRUDFB'):
    """A box with rounded edges, middle at 0. faces: which sides exist (F = towards the viewer)."""
    r = min(r, w/2-1e-5, h/2-1e-5, d/2-1e-5); t = np.linspace(-pi/4, pi/4, 2*seg+1); s = np.tan(t); c = np.concatenate([s[:seg+1], s[seg:]]); g = np.concatenate([np.full(seg+1, -1.), np.full(seg+1, 1.)]); H = np.array([w/2, h/2, d/2])-r; G = []
    for f, (a, b, k, sg) in dict(F=(0, 1, 2, 1), B=(1, 0, 2, -1), R=(1, 2, 0, 1), L=(2, 1, 0, -1), U=(2, 0, 1, 1), D=(0, 2, 1, -1)).items():
        if f not in faces: continue
        N = np.zeros((len(c), len(c), 3)); C = np.zeros_like(N); N[..., a] = c[:, None]; N[..., b] = c[None]; N[..., k] = sg; C[..., a] = g[:, None]*H[a]; C[..., b] = g[None]*H[b]; C[..., k] = sg*H[k]; G.append(grid(C+unit(N)*r))
    return join(*G)
def lathe(prof, n=24, a0=0, a1=2*pi, axis='z'):
    """prof = [(radius, z)...] from the front (high z) outwards and back, turned about z."""
    full = abs(a1-a0-2*pi) < 1e-6; t = np.linspace(a0, a1, n, endpoint=not full); P = np.array(prof, float); N = np.stack([P[:, None, 0]*np.cos(t), P[:, None, 0]*np.sin(t), np.broadcast_to(P[:, None, 1], (len(P), n))], -1)
    return grid(N, cv=full)
def frames(path, up=(0, 1, 0), closed=False):
    P = np.asarray(path, float); T = unit(np.roll(P, -1, 0)-np.roll(P, 1, 0)) if closed else unit(np.gradient(P, axis=0)); U = np.broadcast_to(np.asarray(up, float), P.shape); S = unit(np.cross(T, U)); return P, T, S, np.cross(S, T)
def sweep(path, prof, up=(0, 1, 0), closed=False, caps=True, scale=None):
    """A profile (n x 2: sideways, up) drawn along a path."""
    P, T, S, U = frames(path, up, closed); q = np.asarray(prof, float); q = np.broadcast_to(q, (len(P),)+q.shape[-2:]) if q.ndim == 2 else q
    if scale is not None: q = q*np.asarray(scale, float).reshape(len(P), 1, -1)
    N = P[:, None]+q[..., :1]*S[:, None]+q[..., 1:]*U[:, None]; g = grid(N, cu=closed, cv=True)
    if caps and not closed:
        for i, s in ((0, 1), (-1, -1)): c = N[i]; k = len(c); V = np.concatenate([c, c.mean(0)[None]]); j = np.arange(k); f = np.stack([j, (j+1) % k, np.full(k, k)], 1); g = join(g, (V, f if s > 0 else f[:, ::-1]))
    return g
def tube(path, r, n=8, up=(0, 1, 0), closed=False, caps=True): return sweep(path, circle(1, n)*(np.asarray(r, float) if np.ndim(r) == 0 else 1), up, closed, caps, None if np.ndim(r) == 0 else r)
def spline(P, n=40, closed=False):
    """A smooth line through points (Catmull-Rom, by length)."""
    from scipy.interpolate import CubicSpline
    P = np.asarray(P, float); Q = np.concatenate([P, P[:1]]) if closed else P; t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(Q, axis=0), axis=1)**.6)]; c = CubicSpline(t, Q, bc_type='periodic' if closed else 'natural'); return c(np.linspace(0, t[-1], n, endpoint=not closed))
def curve(xs, ys):
    """A smooth function through points that never overshoots."""
    from scipy.interpolate import PchipInterpolator
    f = PchipInterpolator(xs, ys); a, b = xs[0], xs[-1]; return lambda x: f(np.clip(x, a, b))
def soft(P, r=.008, seg=3):
    """An open line of 2D points with its corners rounded."""
    P = np.asarray(P, float); out = [P[0][None]]; R = np.broadcast_to(r, len(P))
    for i in range(1, len(P)-1):
        a, b, c = P[i-1:i+2]; u, v = a-b, c-b; lu, lv = np.linalg.norm(u), np.linalg.norm(v); d = min(R[i], lu*.49, lv*.49); t = np.linspace(0, 1, seg+1)[:, None]; p0, p1 = b+u/lu*d, b+v/lv*d; out.append((1-t)**2*p0+2*t*(1-t)*b+t*t*p1)
    return np.concatenate(out+[P[-1][None]])
def smooth(a, b, x): t = np.clip((np.asarray(x, float)-a)/(b-a), 0, 1); return t*t*(3-2*t)

# ---------------------------------------------------------------- light: a tree of boxes, rays, normals
def normals(V, F, crease=50.):
    """A normal per corner: smooth over edges flatter than crease, big faces count more."""
    p = V[F]; fn = np.cross(p[:, 1]-p[:, 0], p[:, 2]-p[:, 0]); ar = np.linalg.norm(fn, axis=1); fu = fn/np.maximum(ar, 1e-15)[:, None]
    _, inv = np.unique(np.round(V/2e-6).astype(np.int64), axis=0, return_inverse=True); c = inv.ravel()[F].ravel(); f = np.repeat(np.arange(len(F)), 3)
    e = np.stack([np.arccos(np.clip((unit(p[:, (i+1) % 3]-p[:, i])*unit(p[:, (i+2) % 3]-p[:, i])).sum(1), -1, 1)) for i in range(3)], 1).ravel(); w = e*np.repeat(ar, 3)
    o = np.argsort(c, kind='stable'); return _norm(c[o], f[o], o, w, fu, np.cos(rad(crease))).reshape(-1, 3, 3)
@njit(cache=True)
def _norm(c, f, o, w, fu, lim):
    n = len(c); out = np.zeros((n, 3)); i = 0
    while i < n:
        j = i
        while j < n and c[j] == c[i]: j += 1
        for a in range(i, j):
            x = y = z = 0.; g = fu[f[a]]
            for b in range(i, j):
                h = fu[f[b]]
                if g[0]*h[0]+g[1]*h[1]+g[2]*h[2] >= lim: k = w[o[b]]; x += h[0]*k; y += h[1]*k; z += h[2]*k
            l = (x*x+y*y+z*z)**.5
            if l < 1e-20: out[o[a]] = g
            else: out[o[a], 0] = x/l; out[o[a], 1] = y/l; out[o[a], 2] = z/l
        i = j
    return out
class Tree:
    """All triangles T (n x 3 x 3) for fast rays. hit(O, D, far) -> distance (inf = nothing), triangle number."""
    def __init__(s, T):
        s.T = np.ascontiguousarray(T, float); n = len(T); lo, hi = s.T.min(1), s.T.max(1); mid = (lo+hi)/2; s.i = np.arange(n); B, K = [], []; st = [(0, n, -1, 0)]
        while st:
            a, b, par, side = st.pop(); k = len(B); ix = s.i[a:b]; B.append(np.r_[lo[ix].min(0), hi[ix].max(0)]); K.append([a, b, -1, -1])
            if par >= 0: K[par][2+side] = k
            if b-a > 6: ax = np.ptp(mid[ix], axis=0).argmax(); m = (b-a)//2; s.i[a:b] = ix[np.argpartition(mid[ix, ax], m)]; st += [(a, a+m, k, 0), (a+m, b, k, 1)]
        s.B, s.K = np.array(B), np.array(K); s.S = np.ascontiguousarray(s.T[s.i])
    def hit(s, O, D, far=1e9): t, k = _rays(np.ascontiguousarray(O, float), np.ascontiguousarray(D, float), float(far), s.B, s.K, s.S); return t, np.where(k >= 0, s.i[k], -1)
@njit(cache=True, fastmath=True)
def _one(o, d, far, B, K, S):
    st = np.empty(64, np.int64); sp = 1; st[0] = 0; best = far; hit = -1; iv = np.empty(3)
    for a in range(3): iv[a] = 1/d[a] if abs(d[a]) > 1e-12 else 1e12
    while sp:
        sp -= 1; k = st[sp]; t0 = 0.; t1 = best
        for a in range(3):
            u = (B[k, a]-o[a])*iv[a]; v = (B[k, a+3]-o[a])*iv[a]
            if u > v: u, v = v, u
            t0 = max(t0, u); t1 = min(t1, v)
        if t0 > t1: continue
        if K[k, 2] >= 0: st[sp] = K[k, 2]; st[sp+1] = K[k, 3]; sp += 2; continue
        for q in range(K[k, 0], K[k, 1]):
            ax, ay, az = S[q, 0]; e1x = S[q, 1, 0]-ax; e1y = S[q, 1, 1]-ay; e1z = S[q, 1, 2]-az; e2x = S[q, 2, 0]-ax; e2y = S[q, 2, 1]-ay; e2z = S[q, 2, 2]-az
            hx = d[1]*e2z-d[2]*e2y; hy = d[2]*e2x-d[0]*e2z; hz = d[0]*e2y-d[1]*e2x; det = e1x*hx+e1y*hy+e1z*hz
            if abs(det) < 1e-16: continue
            f = 1/det; sx = o[0]-ax; sy = o[1]-ay; sz = o[2]-az; u = f*(sx*hx+sy*hy+sz*hz)
            if u < -1e-7 or u > 1+1e-7: continue
            qx = sy*e1z-sz*e1y; qy = sz*e1x-sx*e1z; qz = sx*e1y-sy*e1x; v = f*(d[0]*qx+d[1]*qy+d[2]*qz)
            if v < -1e-7 or u+v > 1+1e-7: continue
            t = f*(e2x*qx+e2y*qy+e2z*qz)
            if 1e-6 < t < best: best = t; hit = q
    return best, hit
@njit(parallel=True, cache=True, fastmath=True)
def _rays(O, D, far, B, K, S):
    n = len(O); t = np.empty(n); k = np.empty(n, np.int64)
    for i in prange(n): t[i], k[i] = _one(O[i], D[i], far, B, K, S); t[i] = t[i] if k[i] >= 0 else np.inf
    return t, k
@njit(parallel=True, cache=True, fastmath=True)
def _shade(P, N, L, far, lift, B, K, S):
    n = len(P); out = np.empty(n); m = len(L)
    for i in prange(n):
        nx, ny, nz = N[i]
        if abs(nx) < .9: tx, ty, tz = 0., nz, -ny
        else: tx, ty, tz = -nz, 0., nx
        l = (tx*tx+ty*ty+tz*tz)**.5; tx /= l; ty /= l; tz /= l; bx = ny*tz-nz*ty; by = nz*tx-nx*tz; bz = nx*ty-ny*tx; s = 0.; ro = (i*0.61803398875) % 1*6.2831853; cr = np.cos(ro); sr = np.sin(ro); o = np.empty(3); d = np.empty(3)
        o[0] = P[i, 0]+nx*lift; o[1] = P[i, 1]+ny*lift; o[2] = P[i, 2]+nz*lift
        for j in range(m):
            u = L[j, 0]*cr-L[j, 1]*sr; v = L[j, 0]*sr+L[j, 1]*cr; w = L[j, 2]
            d[0] = tx*u+bx*v+nx*w; d[1] = ty*u+by*v+ny*w; d[2] = tz*u+bz*v+nz*w
            t, k = _one(o, d, far, B, K, S); s += 1. if k < 0 else (t/far)**.7
        out[i] = s/m
    return out
def shade(P, N, tree, far=.35, rays=64, lift=.0012):
    """How open each point is, 0 (a corner) to 1: what is nearer than far darkens it."""
    k = np.arange(rays)+.5; r = np.sqrt(k/rays); a = k*2.399963; L = np.stack([r*np.cos(a), r*np.sin(a), np.sqrt(1-r*r)], 1); return _shade(np.ascontiguousarray(P, float), np.ascontiguousarray(N, float), L, float(far), float(lift), tree.B, tree.K, tree.S)
