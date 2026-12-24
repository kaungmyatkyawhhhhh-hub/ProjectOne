"""kitlib.py: small mesh tools for crime_kit (runs inside Blender's Python: mathutils only, no bpy needed).

Everything is in ROBLOX space, in studs: X right, Y up, Z towards the viewer (front = -Z). Faces are counter-clockwise seen
from outside. Each triangle keeps its own corners, so box edges stay sharp; round things pass smooth normals.
Corner colours are stored as plain screen colours (Roblox reads them that way, not linear)."""
import json, math, random, struct
from mathutils import Vector as V, Matrix, noise
from mathutils.bvhtree import BVHTree
from mathutils.geometry import delaunay_2d_cdt


def mul(c, k):
    return tuple(max(0.0, min(255.0, x * k)) for x in c)


def mix(a, b, t):
    return tuple(x + (y - x) * t for x, y in zip(a, b))


class Mesh:
    def __init__(self, name):
        self.name, self.T, self.M = name, [], Matrix.Identity(4)   # T: (points, normals, colours, tag)
        self.tag = ''

    # ---- raw faces
    def face(self, pts, col, nrm=None, cols=None):
        """Convex polygon, counter-clockwise from outside."""
        P = [self.M @ V(p) for p in pts]
        n = None
        for i in range(1, len(P) - 1):
            c = (P[i] - P[0]).cross(P[i + 1] - P[0])
            if c.length > 1e-9 and (n is None or c.length > n.length):
                n = c
        if n is None:
            return
        n = n.normalized()
        N = [(self.M.to_3x3() @ V(q)).normalized() for q in nrm] if nrm else [n] * len(P)
        C = cols or [col] * len(P)
        for i in range(1, len(P) - 1):
            if (P[i] - P[0]).cross(P[i + 1] - P[0]).length > 1e-9:
                self.T.append(([P[0], P[i], P[i + 1]], [N[0], N[i], N[i + 1]], [C[0], C[i], C[i + 1]], self.tag))

    def solid(self, faces, mid, cols):
        """Faces of a convex solid, turned so each looks away from its middle."""
        mid = V(mid)
        for f, c in zip(faces, cols if isinstance(cols, list) else [cols] * len(faces)):
            f = [V(p) for p in f]
            n = V((0, 0, 0))
            for i in range(1, len(f) - 1):
                n += (f[i] - f[0]).cross(f[i + 1] - f[0])
            ctr = sum(f, V((0, 0, 0))) / len(f)
            self.face(f if n.dot(ctr - mid) > 0 else f[::-1], c)

    # ---- shapes
    def box(self, lo, hi, col, skip='', cuts=None, axis=0, edge=None):
        """skip: faces left out, e.g. '-y+z'. cuts: extra slices along axis (for shading)."""
        x0, y0, z0 = lo; x1, y1, z1 = hi
        st = [lo[axis]] + sorted(c for c in (cuts or []) if lo[axis] < c < hi[axis]) + [hi[axis]]
        mid = [(a + b) / 2 for a, b in zip(lo, hi)]
        F = []
        for k in range(3):
            for s, w in (('-', lo[k]), ('+', hi[k])):
                if s + 'xyz'[k] in skip:
                    continue
                a, b = [i for i in range(3) if i != k]
                runs = [(st[i], st[i + 1]) for i in range(len(st) - 1)] if axis != k else [None]
                for r in runs:
                    ra = r if r and a == axis else (lo[a], hi[a]); rb = r if r and b == axis else (lo[b], hi[b])
                    q = []
                    for u, v in ((ra[0], rb[0]), (ra[1], rb[0]), (ra[1], rb[1]), (ra[0], rb[1])):
                        p = [0, 0, 0]; p[k] = w; p[a] = u; p[b] = v; q.append(p)
                    F.append(q)
        self.solid(F, mid, col)

    def prism(self, prof, axis, a, b, col, caps='-+', cols=None, cuts=None, drop=()):
        """Convex outline pushed along an axis. prof is in the other two axes, in xyz order."""
        o = [i for i in range(3) if i != axis]
        def P(q, t):
            p = [0, 0, 0]; p[axis] = t; p[o[0]] = q[0]; p[o[1]] = q[1]; return p
        st = [a] + sorted(cuts or []) + [b]; n = len(prof); F = []; C = []
        for i in range(n):
            if i in drop: continue      # a side nobody can see
            j = (i + 1) % n
            for s in range(len(st) - 1):
                F.append([P(prof[i], st[s]), P(prof[j], st[s]), P(prof[j], st[s + 1]), P(prof[i], st[s + 1])]); C.append(cols[i] if cols else col)
        if '-' in caps: F.append([P(q, a) for q in prof]); C.append(col)
        if '+' in caps: F.append([P(q, b) for q in prof]); C.append(col)
        m = [sum(q[k] for q in prof) / n for k in (0, 1)]
        self.solid(F, P(m, (a + b) / 2), C)

    def plank(self, lo, hi, axis, up, col, ch=.05, caps='-+', cuts=None, worn=1.13):
        """A board with its two long edges on the 'up' side (such as '+y') taken off: the worn, lighter edge real wood has."""
        k = 'xyz'.index(up[1]); s = 1 if up[0] == '+' else -1; o = [i for i in range(3) if i != axis]; w = [i for i in o if i != k][0]
        t = hi[k] if s > 0 else lo[k]; f = lo[k] if s > 0 else hi[k]
        raw = [((w, lo[w]), (k, f)), ((w, hi[w]), (k, f)), ((w, hi[w]), (k, t - s * ch)), ((w, hi[w] - ch), (k, t)), ((w, lo[w] + ch), (k, t)), ((w, lo[w]), (k, t - s * ch))]
        prof = [tuple(dict(p)[i] for i in o) for p in raw]
        e = mul(col, worn)
        self.prism(prof, axis, lo[axis], hi[axis], col, caps, [col, col, e, col, e, col], cuts)

    def cyl(self, p0, p1, r, n, col, caps='', cuts=None, r1=None, phase=0., cols=None):
        p0, p1 = V(p0), V(p1); d = p1 - p0; a = d.normalized(); u = a.orthogonal().normalized(); w = a.cross(u); r1 = r if r1 is None else r1
        st = [0.] + sorted(cuts or []) + [1.]
        dirs = [u * math.cos(phase + 2 * math.pi * i / n) + w * math.sin(phase + 2 * math.pi * i / n) for i in range(n)]
        slope = (r - r1) / max(d.length, 1e-6)
        for s in range(len(st) - 1):
            A, B = p0 + d * st[s], p0 + d * st[s + 1]; ra, rb = r + (r1 - r) * st[s], r + (r1 - r) * st[s + 1]
            for i in range(n):
                j = (i + 1) % n; ni, nj = (dirs[i] + a * slope).normalized(), (dirs[j] + a * slope).normalized()
                self.face([A + dirs[i] * ra, A + dirs[j] * ra, B + dirs[j] * rb, B + dirs[i] * rb], col, [ni, nj, nj, ni])
        if '-' in caps: self.face([p0 + dirs[i] * r for i in range(n)][::-1], col)
        if '+' in caps: self.face([p1 + dirs[i] * r1 for i in range(n)], col)

    def lathe(self, c, prof, n, cols, axis=(0, 1, 0), sharp=50):
        """Outline (radius, height) turned round an axis. Going up = outside skin, going down = inside skin."""
        a = V(axis).normalized(); u = (V((1, 0, 0)) if abs(a.x) < .9 else V((0, 0, 1))); u = (u - a * u.dot(a)).normalized(); w = u.cross(a) * -1
        w = a.cross(u); c = V(c)
        seg = [V((q[1] - p[1], -(q[0] - p[0]))).normalized() for p, q in zip(prof, prof[1:])]
        def nrm(i, k):      # normal of corner k (0 start, 1 end) of segment i
            j = i + (1 if k else -1)
            if 0 <= j < len(seg) and seg[i].dot(seg[j]) > math.cos(math.radians(sharp)): return (seg[i] + seg[j]).normalized()
            return seg[i]
        D = [u * math.cos(2 * math.pi * i / n) + w * -math.sin(2 * math.pi * i / n) for i in range(n)]
        for s, (p, q) in enumerate(zip(prof, prof[1:])):
            col = cols[s] if isinstance(cols, list) else cols; na, nb = nrm(s, 0), nrm(s, 1)
            for i in range(n):
                j = (i - 1) % n; f = []; N = []
                for d, r, t in ((D[i], p, na), (D[j], p, na), (D[j], q, nb), (D[i], q, nb)):
                    f.append(c + d * r[0] + a * r[1]); N.append(d * t.x + a * t.y)
                if p[0] < 1e-6: f, N = [f[0], f[2], f[3]], [N[0], N[2], N[3]]
                elif q[0] < 1e-6: f, N = f[:3], N[:3]
                self.face(f, col, N)

    def ring(self, c, axis, R, r, n, k, col, arc=None):
        a = V(axis).normalized(); u = a.orthogonal().normalized(); w = a.cross(u); c = V(c)
        def pt(i, j):
            t = 2 * math.pi * i / n; s = 2 * math.pi * j / k; d = u * math.cos(t) + w * math.sin(t); m = d * math.cos(s) + a * math.sin(s)
            return c + d * R + m * r, m
        for i in range(n):
            for j in range(k):
                q = [pt(i, j), pt(i + 1, j), pt(i + 1, j + 1), pt(i, j + 1)]
                self.face([p for p, _ in q], col, [m for _, m in q])

    def panel(self, o, u, v, size, colfn, lines=(), pts=(), tag=None):
        """Flat sheet 0..w by 0..h at o along u, v (looks towards u x v), cut into triangles that follow `lines` (open or closed
        runs of 2D points). colfn(x, y) gives a triangle's colour from its middle, or None for a hole."""
        w, h = size; P = []; E = []; seen = {}
        def add(p):
            p = (min(max(p[0], 0), w), min(max(p[1], 0), h)); k = (round(p[0], 3), round(p[1], 3))
            if k not in seen: seen[k] = len(P); P.append(V(p))
            return seen[k]
        for L in [[(0, 0), (w, 0), (w, h), (0, h), (0, 0)]] + list(lines):
            I = [add(p) for p in L]; E += [(a, b) for a, b in zip(I, I[1:]) if a != b]
        for p in pts: add(p)
        Q, _, F, *_ = delaunay_2d_cdt(P, E, [], 0, 1e-4)
        o, u, v = V(o), V(u), V(v); old = self.tag; self.tag = tag or old
        for f in F:
            q = [Q[i] for i in f]
            if (q[1] - q[0]).cross(q[2] - q[0]) < 0: q = q[::-1]
            if abs((q[1] - q[0]).cross(q[2] - q[0])) < 1e-5: continue
            m = (q[0] + q[1] + q[2]) / 3; c = colfn(m.x, m.y)
            if c is not None: self.face([o + u * p.x + v * p.y for p in q], c)
        self.tag = old


def inside(poly, x, y):
    c = False
    for (x0, y0), (x1, y1) in zip(poly, poly[1:] + poly[:1]):
        if (y0 > y) != (y1 > y) and x < (x1 - x0) * (y - y0) / (y1 - y0) + x0: c = not c
    return c


# ---- baked shadows -------------------------------------------------------------------------------------------------------
def bake(parts, blockers, reach, k=.62, floor=.12, cap=.45, rays=64, post=None, sheets=(), simple=None, weak={}):
    """Soft corner shadows: how closed in each corner is (short rays over its open side), multiplied in as the part's own darker
    colour. No sun direction. post(part, tag, point, normal, colour, shade) can add more."""
    def grow(ms):
        P, F = [], []
        for m in ms:
            for t in m.T: F.append((len(P), len(P) + 1, len(P) + 2)); P += t[0]
        return BVHTree.FromPolygons(P, F)
    tree = grow(blockers); plain = grow(simple) if simple else tree; dirs = []
    for i in range(rays):
        z = math.sqrt(1 - (i + .5) / rays); r = math.sqrt(1 - z * z); a = i * 2.39996; dirs.append((r * math.cos(a), r * math.sin(a), z))
    memo = {}; stat = []
    for m in parts:
        out = []
        for pts, nrm, col, tag in m.T:
            mid = (pts[0] + pts[1] + pts[2]) / 3; C = []; gn = (pts[1] - pts[0]).cross(pts[2] - pts[0]); ar = gn.length / 2; gn.normalize()
            for p, n, c in zip(pts, nrm, col):
                key = tuple(round(x, 2) for x in p) + tuple(round(x, 1) for x in n)
                if key not in memo:
                    d = mid - p; s = p + d * min(.05, .12 / max(d.length, 1e-6)) + gn * .03
                    a = n.orthogonal().normalized(); b = n.cross(a); hit = 0; S = [s]; tr = tree
                    if tag in sheets:
                        tr = plain
                        for q in (a, -a, b, -b):
                            for f in (.35, .8):
                                if tr.ray_cast(s, q, f + .05)[0] is None: S.append(s + q * f)
                    for s in S:
                        for x, y, z in dirs:
                            h = tr.ray_cast(s, a * x + b * y + n * z, reach)
                            if h[0] is not None: hit += (1 - h[3] / reach) ** .6
                    memo[key] = hit / rays / len(S) * weak.get(tag, 1)
                d = min(cap, k * max(0, memo[key] - floor) / .6)
                q = tuple(255 * ((x / 255) ** (1 + .35 * d)) * (1 - d) for x in c)
                if post: q = post(m.name, tag, p, n, q, d)
                C.append(tuple(max(0, min(255, x)) for x in q)); stat.append((d, ar / 3))
            out.append((pts, nrm, C, tag))
        m.T = out
    W = sum(a for _, a in stat); print('shadow: mean %.3f, over 10%% on %.0f%% of the area, darkest %.2f' % (sum(d * a for d, a in stat) / W, 100 * sum(a for d, a in stat if d > .1) / W, max(d for d, _ in stat)))


# ---- glb --------------------------------------------------------------------------------------------------------------------
def write_glb(path, parts, markers=True, glow=()):
    """One node per part (its box middle as the node's place), plus KitRef / KitRefX markers that give the import's turn back."""
    parts = list(parts)
    if markers:
        for n, x in (('KitRef', 0), ('KitRefX', 100)):
            m = Mesh(n); m.box((x - .5, -30.5, -.5), (x + .5, -29.5, .5), (90, 90, 90)); parts.append(m)
    buf = bytearray(); views = []; accs = []; meshes = []; nodes = []; info = {}
    def add(data, ct, n, ty, target, **k):
        while len(buf) % 4: buf.append(0)
        views.append(dict(buffer=0, byteOffset=len(buf), byteLength=len(data), target=target)); buf.extend(data)
        accs.append(dict(bufferView=len(views) - 1, componentType=ct, count=n, type=ty, **k)); return len(accs) - 1
    for m in parts:
        idx = {}; P = []; N = []; C = []; I = []; allp = [p for t in m.T for p in t[0]]
        lo = [min(p[k] for p in allp) for k in range(3)]; hi = [max(p[k] for p in allp) for k in range(3)]; c = [(a + b) / 2 for a, b in zip(lo, hi)]
        for pts, nrm, col, _ in m.T:
            for p, n, q in zip(pts, nrm, col):
                e = (tuple(round(p[k] - c[k], 5) for k in range(3)), tuple(round(x, 4) for x in n), tuple(int(round(x)) for x in q))
                if e not in idx: idx[e] = len(P); P.append(e[0]); N.append(e[1]); C.append(e[2])
                I.append(idx[e])
        U = []
        for p, n in zip(P, N):      # box-projected, 1 UV = 1 stud
            k = max(range(3), key=lambda i: abs(n[i])); U.append((p[2], p[1]) if k == 0 else (p[0], p[2]) if k == 1 else (p[0], p[1]))
        at = dict(POSITION=add(b''.join(struct.pack('<3f', *p) for p in P), 5126, len(P), 'VEC3', 34962, min=[min(p[k] for p in P) for k in range(3)], max=[max(p[k] for p in P) for k in range(3)]),
                  NORMAL=add(b''.join(struct.pack('<3f', *p) for p in N), 5126, len(N), 'VEC3', 34962),
                  TEXCOORD_0=add(b''.join(struct.pack('<2f', *p) for p in U), 5126, len(U), 'VEC2', 34962),
                  COLOR_0=add(b''.join(struct.pack('<4B', *p, 255) for p in C), 5121, len(C), 'VEC4', 34962, normalized=True))
        meshes.append(dict(name=m.name, primitives=[dict(attributes=at, indices=add(struct.pack('<%dH' % len(I), *I), 5123, len(I), 'SCALAR', 34963), material=1 if m.name in glow else 0)]))
        nodes.append(dict(name=m.name, mesh=len(meshes) - 1, translation=c))
        info[m.name] = dict(centre=[round(x, 4) for x in c], size=[round(b - a, 4) for a, b in zip(lo, hi)], tris=len(m.T), verts=len(P))
    mat = lambda n: dict(name=n, pbrMetallicRoughness=dict(baseColorFactor=[1, 1, 1, 1], metallicFactor=0, roughnessFactor=.8))
    g = dict(asset=dict(version='2.0', generator='crime_kit'), scene=0, scenes=[dict(nodes=list(range(len(nodes))))], nodes=nodes, meshes=meshes,
             materials=[mat('solid'), mat('glow')], accessors=accs, bufferViews=views, buffers=[dict(byteLength=len(buf))])
    js = json.dumps(g, separators=(',', ':')).encode(); js += b' ' * (-len(js) % 4); buf += b'\0' * (-len(buf) % 4)
    with open(path, 'wb') as f:
        f.write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(buf)) + struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(buf), b'BIN\0') + bytes(buf))
    return info


# ---- checks -----------------------------------------------------------------------------------------------------------------
def flicker(parts, gap=.049):
    """Pairs of faces that look the same way, lie closer than `gap` and cover each other: those flicker in the game."""
    L = [(m.name, t[0], (t[0][1] - t[0][0]).cross(t[0][2] - t[0][0]).normalized(), t[3]) for m in parts for t in m.T]; bad = {}; G = {}
    for i, (_, p, n, _) in enumerate(L): G.setdefault(tuple(round(x, 1) for x in n), []).append(i)
    def over(a, b, n):
        u = n.orthogonal().normalized(); w = n.cross(u); A = [(p.dot(u), p.dot(w)) for p in a]; B = [(p.dot(u), p.dot(w)) for p in b]
        for q in (A, B):
            for i in range(3):
                e = (q[(i + 1) % 3][1] - q[i][1], q[i][0] - q[(i + 1) % 3][0]); l = math.hypot(*e) or 1
                a0 = [(x * e[0] + y * e[1]) / l for x, y in A]; b0 = [(x * e[0] + y * e[1]) / l for x, y in B]
                if max(a0) <= min(b0) + .004 or max(b0) <= min(a0) + .004: return False
        return True
    for I in G.values():
        n = L[I[0]][2]; I = sorted(I, key=lambda i: min(p.dot(n) for p in L[i][1])); D = [min(p.dot(n) for p in L[i][1]) for i in I]
        for a in range(len(I)):
            for b in range(a + 1, len(I)):
                if D[b] - D[a] > gap: break
                A, B = L[I[a]], L[I[b]]
                if A[2].dot(B[2]) > .999 and over(A[1], B[1], A[2]):
                    k = (A[0], A[3], B[0], B[3], round(D[b] - D[a], 3), tuple(round(x, 1) for x in A[2])); bad.setdefault(k, [0, [tuple(round(x, 2) for x in sum(q[1], V((0, 0, 0))) / 3) for q in (A, B)]])[0] += 1
    return bad


def open_edges(m, skip=()):
    """Edges with one face only, per tag: a closed solid has none. Sheets (walls, floor) do."""
    E = {}
    for pts, _, _, tag in m.T:
        k = [tuple(round(x, 3) for x in p) for p in pts]
        for a, b in ((0, 1), (1, 2), (2, 0)): E.setdefault(frozenset((k[a], k[b])), []).append(tag)
    out = {}
    for e, t in E.items():
        if len(t) == 1 and len(e) == 2: out[t[0]] = out.get(t[0], 0) + 1
    return {k: v for k, v in out.items() if k not in skip}
