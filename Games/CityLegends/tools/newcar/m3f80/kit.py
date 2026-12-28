"""Sheet-metal kit for the G 63 (28 Dec 2026): plain numpy + shapely, no Blender. Metres, front -Y, up +Z, left +X.
A car like this is flat panels with small crisp bevels, so every panel is a 2D outline laid on a surface S(u, v), its rim rolled over
with a small radius and folded inwards: the gaps between two panels are then real gaps with real depth.
Bag.add(part, points (n,3,3), normals (n,3,3)). side='both' also lays the mirror image."""
import numpy as np, math
import shapely, shapely.affinity, shapely.geometry as sg
from shapely.geometry import Polygon, box

class Bag:
    def __init__(s): s.d = {}
    def add(s, part, P, N, mirror=False):
        P = np.asarray(P, float).reshape(-1, 3, 3); N = np.asarray(N, float).reshape(-1, 3, 3)
        a = np.linalg.norm(np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]), axis=1); k = a > 1e-10; P, N = P[k], N[k]
        N = N/np.maximum(np.linalg.norm(N, axis=2, keepdims=True), 1e-9)
        g = np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]); f = (g*N.sum(1)).sum(1) < 0   # winding follows the shading
        P[f], N[f] = P[f][:, ::-1], N[f][:, ::-1]
        s.d.setdefault(part, []).append((P, N))
        if mirror: m = np.array([-1, 1, 1.]); s.d.setdefault(other(part), []).append(((P*m)[:, ::-1], (N*m)[:, ::-1]))
    def done(s): return {k: (np.concatenate([a for a, _ in v]), np.concatenate([b for _, b in v])) for k, v in s.d.items()}

def other(p):                                  # the mirrored part's name: DoorL -> DoorR, _L -> _R
    if p.startswith(('LampFx', 'Body_Lamp')) and p.endswith('L'): return p[:-1]+'R'
    if p.startswith('L|'): return 'R|'+other(p[2:])
    if p.startswith('L2|'): return 'R2|'+other(p[3:])
    return p[:-2]+'_R' if p.endswith('_L') else p

# ---- 2D outlines ----
def rounded(pts, r=.02, n=5):                  # corners cut by an arc; r = one number or one per corner
    p = [np.array(q[:2], float) for q in pts]; R = [q[2] if len(q) > 2 else r for q in pts]; out = []
    for i, c in enumerate(p):
        a, b = p[i-1]-c, p[(i+1) % len(p)]-c; la, lb = np.linalg.norm(a), np.linalg.norm(b); a, b = a/la, b/lb
        w = math.acos(np.clip(a@b, -1, 1)); rr = R[i]
        if rr <= 0 or w > math.pi-.02: out.append(c); continue
        t = min(rr/math.tan(w/2), la*.48, lb*.48); rr = t*math.tan(w/2); m = (a+b)/np.linalg.norm(a+b); o = c+m*rr/math.sin(w/2)
        s, e = c+a*t-o, c+b*t-o; an = math.acos(np.clip(s@e/(np.linalg.norm(s)*np.linalg.norm(e)), -1, 1)); k = max(2, int(math.ceil(n*an/(math.pi/2))))
        for j in range(k+1):
            f = j/k; out.append(o+(s*math.sin((1-f)*an)+e*math.sin(f*an))/math.sin(an) if an > 1e-6 else o+s)
    return np.array(out)
def rect(u0, v0, u1, v1, r=.01, n=5): return rounded([(u0, v0), (u1, v0), (u1, v1), (u0, v1)], r, n)
def circle(u, v, r, n=48, ry=None): t = np.linspace(0, 2*np.pi, n, endpoint=False); return np.stack([u+r*np.cos(t), v+(ry or r)*np.sin(t)], 1)
def ccw(p): p = np.asarray(p, float); x, y = p.T; return p if (x*np.roll(y, -1)-np.roll(x, -1)*y).sum() > 0 else p[::-1]
def clean(p, e=1e-5): p = np.asarray(p, float); k = np.linalg.norm(p-np.roll(p, 1, 0), axis=1) > e; return p[k]
def densify(p, m):
    out = []
    for a, b in zip(p, np.roll(p, -1, 0)): k = max(1, int(math.ceil(np.linalg.norm(b-a)/m))); out += [a+(b-a)*i/k for i in range(k)]
    return np.array(out)
def normals2(p):                               # outward corner directions of a ccw loop, long enough that both edges move by 1
    e = np.roll(p, -1, 0)-p; e /= np.maximum(np.linalg.norm(e, axis=1, keepdims=True), 1e-12); n = np.stack([e[:, 1], -e[:, 0]], 1); q = np.roll(n, 1, 0)
    m = n+q; m /= np.maximum(np.linalg.norm(m, axis=1, keepdims=True), 1e-9); return m/np.maximum((m*n).sum(1), .5)[:, None]

def fill(poly, gu, gv):                        # polygon cut by the grid lines -> 2D triangles
    gu, gv = sorted(set(gu)), sorted(set(gv))
    x0, y0, x1, y1 = poly.bounds; U = [x0-1]+[g for g in gu if x0 < g < x1]+[x1+1]; V = [y0-1]+[g for g in gv if y0 < g < y1]+[y1+1]; T = []
    if not poly.is_valid: print('  crossed outline', [round(b, 3) for b in poly.bounds]); poly = poly.buffer(0)
    shapely.prepare(poly)
    for a, b in zip(U, U[1:]):
        for c, d in zip(V, V[1:]):
            q = box(a, c, b, d); q = q if poly.contains(q) else poly.intersection(q)
            for g in getattr(q, 'geoms', [q]):
                if g.geom_type != 'Polygon' or g.area < 1e-10: continue
                for t in shapely.constrained_delaunay_triangles(g).geoms: T.append(np.array(t.exterior.coords)[:3])
    return np.array(T)

# ---- panels ----
def flat(o, u, v):                             # a plane: origin, u axis, v axis
    o, u, v = (np.array(q, float) for q in (o, u, v)); n = np.cross(u, v); n /= np.linalg.norm(n)
    return lambda q: (o+q[..., :1]*u+q[..., 1:2]*v, np.broadcast_to(n, q.shape[:-1]+(3,)))
def surf(f, h=1e-3):                           # any f(u, v) -> xyz arrays; direction by differences; smooth=True by nature
    def S(q):
        u, v = q[..., 0], q[..., 1]; P = np.stack(f(u, v), -1); a = np.stack(f(u+h, v), -1)-np.stack(f(u-h, v), -1); b = np.stack(f(u, v+h), -1)-np.stack(f(u, v-h), -1)
        n = np.cross(a, b); return P, n/np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-12)
    return S
def flip(S): return lambda q: (S(q)[0], -S(q)[1])

def inn(S, d): return lambda q: (S(q)[0]-S(q)[1]*d, S(q)[1])      # the same surface, d further in (minus = out)
def grow(p, d, n=5): q = Polygon(p).buffer(d, quad_segs=n); return np.array(q.exterior.coords)[:-1]
def pieces(geom, least=1e-4): return [(np.array(g.exterior.coords)[:-1], [np.array(h.coords)[:-1] for h in g.interiors]) for g in getattr(geom, 'geoms', [geom]) if g.geom_type == 'Polygon' and g.area > least]
def rim(bag, part, S, loop, out, r, depth, mirror, steps=3, lift=0, dirn=None):
    """loop: ccw points of the flat part's edge; out: 2D outward directions. Rolls over by r, then goes in by depth (from the face)."""
    r = np.broadcast_to(np.asarray(r, float), (len(loop),))[:, None]; ang = np.linspace(0, np.pi/2, steps+1); rows = []
    for t in ang:
        q = loop+out*(r*math.sin(t)); P, n = S(q); e = S(q+out*1e-3)[0]-P; e /= np.maximum(np.linalg.norm(e, axis=1, keepdims=True), 1e-12)
        rows.append((P-n*(r*(1-math.cos(t)))+n*lift, n*math.cos(t)+e*math.sin(t)))
    P, N = rows[-1]; n = S(loop+out*r)[1] if dirn is None else -dirn(loop, S(loop+out*r)[1], out) if callable(dirn) else -np.broadcast_to(np.array(dirn, float), P.shape); rows.append((P-n*np.maximum(depth-r, 0), N))
    strip(bag, part, rows, mirror); return rows[-1][0]
def strip(bag, part, rows, mirror=False, closed=True):
    for (A, a), (B, b) in zip(rows, rows[1:]):
        i = np.arange(len(A) if closed else len(A)-1); j = (i+1) % len(A)
        bag.add(part, np.concatenate([np.stack([A[i], A[j], B[j]], 1), np.stack([A[i], B[j], B[i]], 1)]), np.concatenate([np.stack([a[i], a[j], b[j]], 1), np.stack([a[i], b[j], b[i]], 1)]), mirror)

def panel(bag, part, S, outer, holes=(), r=.004, depth=.02, hr=None, hdepth=None, gu=(), gv=(), seg=.12, mirror=False, lift=0, steps=3, face=True, back=False, hpart=None, dirn=None):
    """The metal sheet: outline outer minus holes on S, every rim rolled over by r and folded in to depth. back=True closes it behind."""
    hr = (.004 if callable(r) else r) if hr is None else hr; hdepth = depth if hdepth is None else hdepth
    if not callable(r) and r > .0008:                # a corner tighter than the rolled edge would fold over itself
        g = Polygon(ccw(clean(outer))); k = np.array(g.exterior.coords)[:-1]
        if not Polygon(k-normals2(ccw(k))*r).is_valid or Polygon(k-normals2(ccw(k))*r).area < g.area*.05: outer = np.array(g.buffer(-r*1.08, quad_segs=4).buffer(r*1.08, quad_segs=4).exterior.coords)[:-1]
    o = ccw(clean(densify(np.asarray(outer, float), seg))); no = normals2(o); r = np.array([r(*q) for q in o]) if callable(r) else np.full(len(o), float(r)); oi = o-no*r[:, None]
    H = [ccw(clean(densify(np.asarray(h, float), seg))) for h in holes]; nh = [normals2(h) for h in H]; hi = [h+n*hr for h, n in zip(H, nh)]
    if face:
        T = fill(Polygon(oi, hi), gu, gv); P, n = S(T); bag.add(part, P+n*lift, n, mirror)
        if back: bag.add(part, P-n*depth, -n, mirror)
    rim(bag, part, S, oi, no, r, depth, mirror, steps, lift, dirn)
    for h, n in zip(hi, nh): rim(bag, hpart or part, S, h, -n, hr, hdepth, mirror, steps, lift)

# ---- solids ----
def sweep(bag, part, path, prof, up=(0, 0, 1), mirror=False, closed=False, caps=True, sharp=40, scale=None):
    """A 2D profile (closed ccw loop, x = sideways, y = up) pulled along a path of points. Edges flatter than `sharp` degrees shade smooth."""
    path = np.asarray(path, float); n = len(path); up = np.asarray(up, float); prof = ccw(clean(prof))
    d = np.roll(path, -1, 0)-np.roll(path, 1, 0) if closed else np.gradient(path, axis=0); 
    a = (np.roll(path, -1, 0)-path) if closed else np.vstack([path[1:]-path[:-1], path[-1:]-path[-2:-1]]); b = np.roll(a, 1, 0) if closed else np.vstack([a[:1], a[:-1]])
    a, b = (q/np.maximum(np.linalg.norm(q, axis=1, keepdims=True), 1e-12) for q in (a, b)); t = a+b; t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-12)
    ups = np.broadcast_to(up, (n, 3)) if up.ndim == 1 else up; s = np.cross(t, ups); s /= np.maximum(np.linalg.norm(s, axis=1, keepdims=True), 1e-12); w = np.cross(s, t)
    mit = 1/np.maximum((t*a).sum(1), .35); sc = np.ones(n) if scale is None else np.asarray(scale)
    R = path[:, None]+(s*mit[:, None]*sc[:, None])[:, None]*prof[None, :, :1]+(w*sc[:, None])[:, None]*prof[None, :, 1:]
    e = np.roll(prof, -1, 0)-prof; e /= np.linalg.norm(e, axis=1, keepdims=True); en = np.stack([e[:, 1], -e[:, 0]], 1); pn = np.roll(en, 1, 0); sm = (en*pn).sum(1) > math.cos(math.radians(sharp))
    av = en+pn; av /= np.maximum(np.linalg.norm(av, axis=1, keepdims=True), 1e-9); n0 = np.where(sm[:, None], av, en); s1 = np.roll(sm, -1); n1 = np.where(s1[:, None], np.roll(av, -1, 0), en)
    D = lambda v2: s[:, None]*v2[None, :, :1]+w[:, None]*v2[None, :, 1:]
    A, B = D(n0), D(n1); m = np.arange(n if closed else n-1); k = (m+1) % n; j = np.arange(len(prof)); jj = (j+1) % len(prof)
    q = lambda X, i, z: X[i][:, z].reshape(-1, 3)
    P0, P1, P2, P3 = q(R, m, j), q(R, m, jj), q(R, k, jj), q(R, k, j); N0, N1, N2, N3 = q(A, m, j), q(B, m, j), q(B, k, j), q(A, k, j)
    bag.add(part, np.concatenate([np.stack([P0, P1, P2], 1), np.stack([P0, P2, P3], 1)]), np.concatenate([np.stack([N0, N1, N2], 1), np.stack([N0, N2, N3], 1)]), mirror)
    if caps and not closed:
        T = np.array([np.array(g.exterior.coords)[:3] for g in shapely.constrained_delaunay_triangles(Polygon(prof)).geoms])
        for i, sg_ in ((0, -1), (-1, 1)): bag.add(part, path[i]+T[..., :1]*s[i]*sc[i]+T[..., 1:]*w[i]*sc[i], np.broadcast_to(t[i]*sg_, T.shape[:2]+(3,)), mirror)
def lathe(bag, part, o, axis, prof, n=48, mirror=False, sharp=35, up=(0, 0, 1), arc=None):
    """prof: open list of (radius, along the axis), outside on the right-hand side when walking it; turned round the axis."""
    o, ax = np.array(o, float), np.array(axis, float); ax /= np.linalg.norm(ax); up = (1, 0, 0) if abs(ax@np.array(up, float)) > .99 else up; u = np.cross(up, ax); u /= np.linalg.norm(u); v = np.cross(ax, u); p = np.array(prof, float)
    a0, a1 = arc or (0, 2*np.pi); th = np.linspace(a0, a1, n+1); C = np.cos(th)[:, None]*u+np.sin(th)[:, None]*v; e = p[1:]-p[:-1]; e /= np.maximum(np.linalg.norm(e, axis=1, keepdims=True), 1e-12); en = np.stack([e[:, 1], -e[:, 0]], 1)
    def corner(i, k):                      # the direction at corner k of piece i
        j = i+(1 if k else -1)
        if 0 <= j < len(en) and en[i]@en[j] > math.cos(math.radians(sharp)): m = en[i]+en[j]; return m/np.linalg.norm(m)
        return en[i]
    for i in range(len(en)):
        A, B = [o+C*p[k, 0]+ax*p[k, 1] for k in (i, i+1)]; na, nb = [C*q[0]+ax*q[1] for q in (corner(i, 0), corner(i, 1))]
        strip(bag, part, [(A, na), (B, nb)], mirror, closed=False)
def block(bag, part, c, size, r=.004, axes=None, mirror=False, steps=2):
    """A box with rolled edges: centre, full sizes, corner radius, axes (3 rows) when turned."""
    M = np.eye(3) if axes is None else np.array(axes, float); h = np.array(size, float)/2; r = min(r, h.min()*.95); k = steps
    t = np.linspace(-np.pi/4, np.pi/4, 2*k+1); g = np.tan(t); lines = lambda H: np.concatenate([[-H], [H]]) 
    for ax in range(3):
        a, b = [(1, 2), (2, 0), (0, 1)][ax]; rows = [np.concatenate([-(h[q]-r)+(g[:k+1])*r, (h[q]-r)+(g[k:])*r]) for q in (a, b)]
        gg = np.concatenate([g[:k+1], g[k:]]); base = [np.concatenate([np.full(k+1, -(h[q]-r)), np.full(k+1, h[q]-r)]) for q in (a, b)]
        A, B = np.meshgrid(np.arange(len(gg)), np.arange(len(gg)), indexing='ij'); d = np.zeros(A.shape+(3,)); d[..., ax] = 1; d[..., a] = gg[A]; d[..., b] = gg[B]
        d /= np.linalg.norm(d, axis=-1, keepdims=True); core = np.zeros_like(d); core[..., ax] = h[ax]-r; core[..., a] = base[0][A]; core[..., b] = base[1][B]
        for sgn in (1, -1):
            dd, cc = d.copy(), core.copy(); dd[..., ax] *= sgn; cc[..., ax] *= sgn; P = np.array(c)+(cc+dd*r)@M; n = dd@M
            q = lambda X: (X[:-1, :-1].reshape(-1, 3), X[1:, :-1].reshape(-1, 3), X[1:, 1:].reshape(-1, 3), X[:-1, 1:].reshape(-1, 3)); p, m = q(P), q(n)
            bag.add(part, np.concatenate([np.stack([p[0], p[1], p[2]], 1), np.stack([p[0], p[2], p[3]], 1)]), np.concatenate([np.stack([m[0], m[1], m[2]], 1), np.stack([m[0], m[2], m[3]], 1)]), mirror)
def tube(bag, part, path, r, n=10, mirror=False, closed=False, up=(0, 0, 1)): sweep(bag, part, path, circle(0, 0, r, n), up, mirror, closed, sharp=80)
