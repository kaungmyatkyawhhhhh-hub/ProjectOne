"""The building blocks of the wheel maker v3 (27 Dec 2026). Used by the files in tools/wheels/designs/, run by
wheel_library_v3.py. How to use it: tools/wheels/README_v3.md.

A wheel face is drawn flat, seen from the front (shapes), and the kit turns the drawing into one clean mesh: the shapes'
outlines become the edges, the bowl gives the depth, every shading normal is worked out from the drawing itself (so a
face with few triangles still shades like a smooth one). The same drawing also paints the picture (machined or painted).

Lengths are in rim radii: 1 = the outer edge of the metal rim, 0.1 = about 2.5 cm on a 19 inch wheel.
Angles in degrees, 0 = right, counter-clockwise, seen from outside.
A shape's points are (u, s): u = out along the repeat's middle line, s = sideways (positive = counter-clockwise).
"""

import math

import numpy as np

RX = 0.48  # half the rim's width in the kit's frame (the same as v2)
CAP_R = 0.1  # the face is open here, under the cap
TAU = math.tau


# ------------------------------------------------------------------ shapes (signed distance: negative inside)
def smin(a, b, k):
    if k <= 0:
        return np.minimum(a, b)
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b + (a - b) * h - k * h * (1 - h)


class Shape:
    """a flat shape. a | b joins, a - b cuts, a & b keeps what both have; join / cut take soft = the size of the
    rounded corner; grow(d) makes it fatter all round (minus = thinner)"""

    def __init__(self, fn):
        self.fn, self.last = fn, None

    def __call__(self, y, z):
        # (a drawing asks for the same shape on the same points several times)
        if self.last is None or self.last[0] is not y or self.last[1] is not z:
            self.last = (y, z, self.fn(y, z))
        return self.last[2]

    def __or__(self, o):
        return Shape(lambda y, z: np.minimum(self(y, z), o(y, z)))

    def __sub__(self, o):
        return Shape(lambda y, z: np.maximum(self(y, z), -o(y, z)))

    def __and__(self, o):
        return Shape(lambda y, z: np.maximum(self(y, z), o(y, z)))

    def join(self, o, soft=0.03):
        return Shape(lambda y, z: smin(self(y, z), o(y, z), soft))

    def cut(self, o, soft=0.02):
        return Shape(lambda y, z: -smin(-self(y, z), o(y, z), soft))

    def grow(self, d):
        return Shape(lambda y, z: self(y, z) - d)

    def outline(self, d):
        """only a band of width d along the inside of the edge (a bright edge line, a raised rib)"""
        return Shape(lambda y, z: np.maximum(self(y, z), -d - self(y, z)))


def smooth_line(pts, steps=6):
    """a soft curve through the points (Catmull-Rom); every column is curved the same way (also a width)"""
    p = np.array(pts, float)
    p = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]])
    out = []
    for i in range(1, len(p) - 2):
        for t in np.arange(steps) / steps:
            a, b, c, d = p[i - 1 : i + 3]
            out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3))
    return np.vstack([out, p[-2]])


def round_corners(pts, r, steps=3):
    """cut every corner of a closed outline with a curve that starts r before the corner"""
    p = np.array(pts, float)
    if r <= 0:
        return p
    out = []
    for i in range(len(p)):
        a, b, c = p[i - 1], p[i], p[(i + 1) % len(p)]
        la, lc = np.linalg.norm(a - b), np.linalg.norm(c - b)
        s, e = b + (a - b) * min(r / la, 0.48), b + (c - b) * min(r / lc, 0.48)
        for t in np.linspace(0, 1, steps + 1):
            out.append((1 - t) ** 2 * s + 2 * t * (1 - t) * b + t * t * e)
    return np.array(out)


def _bar(pts):
    p = np.array(pts, np.float32)

    def f(u, s):
        best = None
        for a, b in zip(p[:-1], p[1:]):
            du, ds = b[0] - a[0], b[1] - a[1]
            pu, ps = u - a[0], s - a[1]
            t = np.clip((pu * du + ps * ds) / max(du * du + ds * ds, 1e-9), 0, 1)
            pu -= t * du
            ps -= t * ds
            d = np.sqrt(pu * pu + ps * ps) - (a[2] + (b[2] - a[2]) * t) / 2
            best = d if best is None else np.minimum(best, d)
        return best

    return f


def _poly(pts):
    p = np.array(pts, np.float32)

    def f(u, s):
        d = np.full(np.shape(u), 1e9, np.float32)
        inside = np.zeros(np.shape(u), bool)
        for a, b in zip(p, np.roll(p, -1, 0)):
            du, ds = b - a
            pu, ps = u - a[0], s - a[1]
            if ds != 0:
                inside ^= ((ps < 0) != (s < b[1])) & (pu < ps * (du / ds))
            t = np.clip((pu * du + ps * ds) / max(du * du + ds * ds, 1e-9), 0, 1)
            pu -= t * du
            ps -= t * ds
            d = np.minimum(d, pu * pu + ps * ps)
        d = np.sqrt(d)
        return np.where(inside, -d, d)

    return f


def disc(r):
    return Shape(lambda y, z: np.hypot(y, z) - r)


def ring(r0, r1):
    return Shape(lambda y, z: np.maximum(r0 - np.hypot(y, z), np.hypot(y, z) - r1))


# ------------------------------------------------------------------ the wheel
class Layer:
    pass


class Wheel:
    """n = how many times the design repeats round the wheel; turn = the angle of the first repeat's middle line"""

    def __init__(self, n, turn=90, sx=0.8, deep=0.0):
        self.n, self.turn = n, turn
        self.sx = sx  # how much the game squeezes the rim's width against its radius (from the tyre's real size)
        self.deep = deep
        self.layers = []
        self.mixed = False  # something repeats another number of times than the design (5 bolts, 7 spokes)
        self.bright = None  # the machined area
        self.lug = None
        self.lock = None
        self.capinfo = dict(r=0.13, height=0.012, lobes=0, lobe=0.0, dome=0.012, ring=True)
        self._bowl = ([0.12, 1.0], [0.1, 0.0])

    # ---- depth
    def bowl(self, pts):
        """the spokes' front: (radius, depth behind the rim's edge) pairs, as photo_face.py prints them"""
        self._bowl = tuple(zip(*sorted(pts)))

    def bowl_x(self, r):
        rr, dd = self._bowl
        r = np.asarray(r, float)
        # (a monotone cubic through the points: no kinks in the light)
        x = np.array([0.0] + [v for v in rr if v > 0] + [1.05]) if rr[0] > 0 else np.array(list(rr) + [1.05])
        d = np.array([dd[0]] + list(dd) + [dd[-1]]) if rr[0] > 0 else np.array(list(dd) + [dd[-1]])
        h = np.diff(x)
        m = np.diff(d) / h
        g = np.zeros(len(x))
        for i in range(1, len(x) - 1):
            if m[i - 1] * m[i] > 0:
                w1, w2 = 2 * h[i] + h[i - 1], h[i] + 2 * h[i - 1]
                g[i] = (w1 + w2) / (w1 / m[i - 1] + w2 / m[i])
        i = np.clip(np.searchsorted(x, r, side="right") - 1, 0, len(h) - 1)
        t = (r - x[i]) / h[i]
        dep = (1 + 2 * t) * (1 - t) ** 2 * d[i] + t * (1 - t) ** 2 * h[i] * g[i] + t * t * (3 - 2 * t) * d[i + 1] + t * t * (t - 1) * h[i] * g[i + 1]
        dep = dep + self.deep * np.clip((1 - r) / 0.8, 0, 1) ** 1.2
        return RX - dep / self.sx

    # ---- shapes that repeat round the wheel
    def _rep(self, f, n=None, turn=None, soft=0.0, mirror=False, reach=1):
        n = n or self.n
        self.mixed |= n % self.n != 0
        turn = math.radians(self.turn if turn is None else turn)
        step = TAU / n

        def g(y, z):
            r = np.hypot(y, z)
            a = (np.arctan2(z, y) - turn + step / 2) % step - step / 2
            r, a = r.astype(np.float32), a.astype(np.float32)
            side = np.where(a < 0, -1, 1).astype(np.float32) * step
            out = None
            # its own repeat, then the neighbour on the nearer side (and further ones for long swept spokes)
            for c in [0, 1] + [q for k in range(1, reach) for q in (-k, k + 1)] if n > 1 else [0]:
                b = a - side * c if c else a
                u, s = r * np.cos(b), r * np.sin(b)
                if mirror == "fold":
                    d = f(u, np.abs(s))
                elif mirror:
                    d = smin(f(u, s), f(u, -s), soft)
                else:
                    d = f(u, s)
                out = d if out is None else smin(out, d, soft)
            return out

        return Shape(g)

    def bar(self, pts, curve=False, mirror=False, soft=0.0, **k):
        """a spoke along the points (u, s, width). curve = a soft line through them (else straight pieces with kinks);
        mirror = also its mirror image (a pair, a V, the two arms of a Y); soft = the fillet where copies meet"""
        p = [tuple(q) if len(q) == 3 else (*q, pts[0][2]) for q in pts]
        p = smooth_line(p) if curve else np.array(p, float)
        return self._rep(_bar(p), mirror=mirror, soft=soft, **k)

    def area(self, pts, round=0.02, mirror=False, soft=0.0, **k):
        """any outline (u, s), corners rounded: a traced window, a wide blade, a pocket"""
        if mirror and soft == 0 and min(q[1] for q in pts) >= 0:
            mirror = "fold"
        return self._rep(_poly(round_corners(pts, round)), mirror=mirror, soft=soft, **k)

    def hole(self, u, s, r, r2=None, **k):
        """a round hole (r2: an oval, r along the spoke, r2 across)"""
        q = r2 or r
        return self._rep(lambda a, b: (np.hypot((a - u) / r, (b - s) / q) - 1) * min(r, q), **k)

    # ---- ready blocks
    def pair(self, s0, s1, w0, w1, r0=0.1, r1=0.99, kink=None, **k):
        """twin or V spokes: the pair's arms start s0 off the middle line at r0 and end s1 off it at the rim. kink = (u, s,
        width): a corner on the way"""
        mid = [kink] if kink else []
        return self.bar([(r0, s0, w0), *mid, (r1, s1, w1)], mirror=True, **k)

    def fork(self, rf, half, w0, wf, w1, r0=0.1, r1=0.99, soft=0.03, bend=0.0, **k):
        """a Y: a stem to radius rf, then two arms that end `half` degrees left and right of the middle at the rim. half =
        180 / n: an arm meets its neighbour's there (closed windows), less: the ends stay apart. bend > 0 bows the arms out"""
        h = math.radians(half)
        e = np.array([r1 * math.cos(h), r1 * math.sin(h)])
        m = (np.array([rf, 0]) + e) / 2 + bend * np.array([-math.sin(h / 2), math.cos(h / 2)])
        stem = self.bar([(r0, 0, w0), (rf, 0, wf)], **k)
        arm = self.bar([(rf, 0, wf * 0.8), (*m, (wf * 0.8 + w1) / 2), (*e, w1)], curve=bend != 0, mirror=True, soft=soft, **k)
        return stem.join(arm, soft)

    def loop(self, r0, s0, s1, w0, w1, r1=0.99, **k):
        """a U spoke: two bars joined round the bolt at r0, opening to s1 at the rim"""
        u = [(r0 + s0 * (1 - math.cos(a)), s0 * math.sin(a), w0) for a in np.linspace(0, math.pi / 2, 7)]
        return self.bar([*u, (r1, s1, w1)], mirror=True, **k)

    def blade(self, lean, w0, w1, r0=0.1, r1=0.99, bow=0.0, **k):
        """a directional spoke: its rim end lies `lean` degrees ahead of its foot; bow bends it (an S needs bar(curve=True))"""
        a = math.radians(lean)
        e = (r1 * math.cos(a), r1 * math.sin(a))
        m = ((r0 + e[0]) / 2 - bow * math.sin(a / 2), e[1] / 2 + bow * math.cos(a / 2))
        return self.bar([(r0, 0, w0), (*m, (w0 + w1) / 2), (*e, w1)], curve=True, reach=2, **k)

    def slot(self, r0, r1, w0, w1=None, s=0.0, **k):
        """a long narrow opening down a spoke (cut it out, or sink it for a groove)"""
        w1 = w1 or w0
        return self.bar([(r0 + w0 / 2, s, w0), (r1 - w1 / 2, s, w1)], **k)

    # ---- making the face
    def layer(self, shape, level=0.0, top=None, flank=0.06, curve=1.0, edge=0.012, wall=0.16, draft=0.12, relief=(), bowl=None):
        """one solid piece of the face. List the front pieces first: a later layer is cut away under the earlier ones.
        level   how far its front lies behind the bowl
        top     a smaller shape inside: only that is level, from its edge the metal falls by `flank` to the piece's edge
                (curve 1 = straight slope, 2 = hollow, 0.5 = round)
        edge    how wide the rounded edge is;  wall = how deep the sides go;  draft = how much they lean out
        relief  a list from sink(...) and lift(...)"""
        la = Layer()
        la.shape, la.level, la.top, la.flank, la.curve = shape, level, top, flank, curve
        la.edge, la.wall, la.draft, la.relief, la.bowl = edge, wall, draft, list(relief), bowl
        self.layers.append(la)
        return la

    def machined(self, shape):
        """where the bright cut metal shows (the picture, not the mesh)"""
        self.bright = shape if self.bright is None else self.bright | shape

    def bolts(self, r=0.218, n=5, turn=None, level=0.05, size=0.036, style="hex"):
        """level: how far the bolt heads lie behind the bowl at that radius. style: hex, round, none"""
        self.lug = dict(r=r, n=n, turn=self.turn if turn is None else turn, level=level, size=size, style=style)

    def centre_lock(self, r=0.2, teeth=10, height=0.05, style="ribbed"):
        self.lock = dict(r=r, teeth=teeth, height=height, style=style)

    def cap(self, r=0.13, height=0.012, lobes=0, lobe=0.0, dome=0.012, ring=True):
        """the centre cap or a big centre cover (r 0.3 hides the bolts); lobes = a cap with that many soft points, each
        `lobe` of the radius high; ring = a thin groove round its middle field"""
        self.capinfo = dict(r=r, height=height, lobes=lobes, lobe=lobe, dome=dome, ring=ring)

    # ---- the height field of a layer
    def height(self, la, y, z, S=None, on_top=None, flat=None):
        """on_top / flat: which triangles lie inside the crown / inside the rounded edge (so a normal beside a crease
        never picks up the other side)"""
        r = np.hypot(y, z)
        S = la.shape(y, z) if S is None else S
        x = self.bowl_x(r) - la.level / self.sx
        if la.bowl:
            x = RX - np.interp(r, *zip(*sorted(la.bowl))) / self.sx
        if la.top is not None:
            m = np.maximum(la.top(y, z), 0)
            if on_top is not None:
                m = np.where(on_top, 0, np.maximum(m, 1e-4))
            e = np.maximum(-S, 0)
            x = x - la.flank / self.sx * (m / (m + e + 1e-6)) ** la.curve
        for shape, h, e, soft in la.relief:
            t = np.clip(-shape(y, z) / e, 0, 1)
            x = x + h / self.sx * (t * t * (3 - 2 * t) if soft else t)
        e = np.clip(1 + S / la.edge, 0, 0.98)
        if flat is not None:
            e = np.where(flat, 0, np.maximum(e, 0.02))
        return x - la.edge / self.sx * (1 - np.sqrt(1 - e * e))


def sink(shape, depth, edge=0.01, soft=False):
    """press the shape into the front by depth, over a slope `edge` wide. soft = a hollow with no hard lines"""
    return (shape, -depth, edge, soft)


def lift(shape, height, edge=0.01, soft=False):
    """raise the shape above the front (a spine, a raised rim along a spoke)"""
    return (shape, height, edge, soft)


# ------------------------------------------------------------------ outlines: the zero line of a drawing on a polar grid
class Grid:
    def __init__(self, wheel, nr=480, m=2000):
        self.w = wheel
        self.r = np.linspace(0.06, 1.03, nr)
        self.at = {}
        self.nt = m // wheel.n * wheel.n
        self.a = (np.arange(self.nt) + 0.5) / self.nt * TAU

    def eval(self, shape, whole=False):
        n = 1 if whole or self.w.mixed else self.w.n
        k = self.nt // n
        rr, aa = np.meshgrid(self.r, self.a[:k], indexing="ij")
        if n not in self.at:
            self.at[n] = rr * np.cos(aa), rr * np.sin(aa)
        return np.tile(shape(*self.at[n]), (1, n)).astype(float)

    def lines(self, F, level=0.0):
        """every closed line where F = level: a list of arrays (y, z)"""
        F = F - level
        F = np.where(F == 0, 1e-9, F)
        NR, NT = F.shape
        G = np.roll(F, -1, 1)
        neg = F < 0
        # crossings on the grid's edges along the angle (h) and along the radius (v)
        links = {}
        idx = neg[:-1].astype(np.int8) + 2 * np.roll(neg, -1, 1)[:-1] + 4 * np.roll(neg, -1, 1)[1:] + 8 * neg[1:]
        ci, cj = np.nonzero((idx > 0) & (idx < 15))
        off = NR * NT
        table = {1: ("bl",), 2: ("br",), 3: ("lr",), 4: ("tr",), 6: ("bt",), 7: ("tl",), 8: ("tl",), 9: ("bt",), 11: ("tr",), 12: ("lr",), 13: ("br",), 14: ("bl",), 5: ("bl", "tr"), 10: ("br", "tl")}
        for i, j, c in zip(ci.tolist(), cj.tolist(), idx[ci, cj].tolist()):
            e = {"b": i * NT + j, "t": (i + 1) * NT + j, "l": off + i * NT + j, "r": off + i * NT + (j + 1) % NT}
            for a, b in table[c]:
                links.setdefault(e[a], []).append(e[b])
                links.setdefault(e[b], []).append(e[a])
        dr, da = self.r[1] - self.r[0], TAU / NT

        def point(e):
            if e < off:
                i, j = divmod(e, NT)
                t = F[i, j] / (F[i, j] - G[i, j])
                return self.r[i], self.a[j] + t * da
            i, j = divmod(e - off, NT)
            t = F[i, j] / (F[i, j] - F[i + 1, j])
            return self.r[i] + t * dr, self.a[j]

        out, seen = [], set()
        for start in links:
            if start in seen or len(links[start]) != 2:
                continue
            loop, cur, prev = [], start, None
            while cur is not None and cur not in seen:
                seen.add(cur)
                loop.append(point(cur))
                nxt = [q for q in links[cur] if q != prev and q not in seen]
                prev, cur = cur, (nxt[0] if nxt else None)
            if len(loop) > 12:
                p = np.array(loop)
                out.append(np.stack([p[:, 0] * np.cos(p[:, 1]), p[:, 0] * np.sin(p[:, 1])], 1))
        return out


def thin_out(P, tol):
    """keep only the points a closed 3D line needs (Douglas-Peucker). Starts at the sharpest corner, so equal windows
    get equal points"""
    n = len(P)
    k = max(3, n // 60)
    a, b = P - np.roll(P, k, 0), np.roll(P, -k, 0) - P
    cosv = (a * b).sum(1) / (np.linalg.norm(a, axis=1) * np.linalg.norm(b, axis=1) + 1e-12)
    if cosv.min() > 0.995:  # a plain circle: even steps
        r = np.linalg.norm(P - P.mean(0), axis=1).mean()
        m = int(min(n, max(16, math.ceil(math.pi / math.acos(max(0.0, 1 - tol / r))))))
        return (np.arange(m) * n / m).astype(int)
    s = int(np.argmin(np.round(cosv, 3)))
    order = np.roll(np.arange(n), -s)
    Q = P[order]
    far = int(np.argmax(np.linalg.norm(Q - Q[0], axis=1)))
    Q = np.vstack([Q, Q[:1]])
    keep = {0, far, n}
    stack = [(0, far), (far, n)]
    while stack:
        i, j = stack.pop()
        if j - i < 2:
            continue
        d = Q[j] - Q[i]
        L = np.linalg.norm(d)
        v = Q[i + 1 : j] - Q[i]
        t = np.clip(v @ d / max(L * L, 1e-12), 0, 1)
        e = np.linalg.norm(v - t[:, None] * d, axis=1)
        m = int(np.argmax(e))
        if e[m] > tol:
            m += i + 1
            keep.add(m)
            stack += [(i, m), (m, j)]
    keep = sorted(keep - {n})
    return order[np.array(keep)]


# ------------------------------------------------------------------ the mesh of one face
class Mesh:
    def __init__(self):
        self.v, self.f, self.n, self.uv = [], [], [], []

    def add(self, P, tri, nor, uv):
        """P points; tri (k, 3) indices; nor (k, 3, 3) and uv (k, 3, 2) per corner"""
        o = len(self.v)
        self.v += list(P)
        self.f += (np.asarray(tri) + o).tolist()
        self.n += np.asarray(nor).tolist()
        self.uv += np.asarray(uv).tolist()


def planar(P):
    return 0.5 + np.asarray(P)[..., :2] * 0.498


def _merge_normals(tri, nor, limit=22):
    """corners that share a point and nearly agree get one normal (soft); the others stay split (a crisp edge)"""
    c = math.cos(math.radians(limit))
    at = {}
    for i, t in enumerate(tri.tolist()):
        for k in range(3):
            at.setdefault(t[k], []).append((i, k))
    for lst in at.values():
        groups = []
        for i, k in lst:
            v = nor[i, k]
            for g in groups:
                if v @ (g[0] / np.linalg.norm(g[0])) > c:
                    g[0] = g[0] + v
                    g[1].append((i, k))
                    break
            else:
                groups.append([v.copy(), [(i, k)]])
        for s, mem in groups:
            s = s / np.linalg.norm(s)
            for i, k in mem:
                nor[i, k] = s
    return nor


def build_face(w, tol=0.0016, strips=None):
    """-> Mesh. Needs Blender's mathutils (its triangulation keeps every line of the drawing)"""
    from mathutils import Vector
    from mathutils.geometry import delaunay_2d_cdt

    grid = Grid(w)
    mesh = Mesh()
    above = None
    wall_loops = []
    centre = disc(CAP_R)
    for no, la in enumerate(w.layers):
        shape = (la.shape & disc(0.999)) - centre
        if above is not None:
            shape = shape - above.grow(-0.004)
        full = Layer()
        full.__dict__.update(la.__dict__)
        full.shape = shape
        S = grid.eval(shape)
        jobs = [(S, 0.0, tol), (S, -la.edge, tol * 1.2)]
        if la.top is not None:
            M = grid.eval(la.top)
            M = np.where(S < -la.edge * 0.5, M, np.maximum(M, 0.02))
            jobs.append((M, 0.0, tol))
            if la.curve != 1:
                t = np.maximum(M, 0) / (np.maximum(M, 0) + np.maximum(-S, 0) + 1e-6)
                jobs += [(np.where(S < 0, t, 1.0), q, tol * 1.5) for q in (0.5,)]
        for sh, h, e, soft in la.relief:
            f = np.maximum(grid.eval(sh), S + la.edge * 0.5)
            jobs += [(f, -e * q, tol * (1.6 if soft else 1.1)) for q in ((0, 0.25, 0.5, 0.75, 1) if soft else (0, 1))]
        pts, segs = [], []
        outer = []
        for F, lv, tl in jobs:
            for L in grid.lines(F, lv):
                x = w.height(full, L[:, 0], L[:, 1])
                keep = thin_out(np.column_stack([L, x * w.sx]), tl)
                if len(keep) < 3:
                    continue
                o = len(pts)
                pts += L[keep].tolist()
                m = len(keep)
                segs += [(o + i, o + (i + 1) % m) for i in range(m)]
                if F is S and lv == 0.0:
                    outer.append(L[keep])
        # inside wide flat areas: a few points so the bowl stays round
        rr = np.arange(0.18, 0.95, 0.11)
        for i, r in enumerate(rr):
            m = w.n * max(1, round(TAU * r / 0.13 / w.n))
            a = (np.arange(m) + 0.5 * (i % 2)) / m * TAU + math.radians(w.turn)
            y, z = r * np.cos(a), r * np.sin(a)
            ok = shape(y, z) < -0.045
            pts += np.column_stack([y, z])[ok].tolist()
        res = delaunay_2d_cdt([Vector(p) for p in pts], segs, [], 0, 1e-5)
        P = np.array([tuple(v) for v in res[0]])
        T = np.array([t for t in res[2] if len(t) == 3])
        C = P[T].mean(1)
        sc = shape(C[:, 0], C[:, 1])
        # (thin slices between the true outline and its straight pieces: decided by the corners' outline)
        T, C = T[sc < 1e-4], C[sc < 1e-4]
        e1, e2 = P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]
        ar = e1[:, 0] * e2[:, 1] - e1[:, 1] * e2[:, 0]
        good = np.abs(ar) > 1e-7
        T, C, ar = T[good], C[good], ar[good]
        T = np.where((ar < 0)[:, None], T[:, ::-1], T)  # (counter-clockwise seen from +X: faces the camera)
        X = w.height(full, P[:, 0], P[:, 1], np.minimum(shape(P[:, 0], P[:, 1]), 0))
        # normals from the drawing, taken a hair inside each triangle: crisp where the drawing has a crease
        tc = P[T]
        d = C[:, None, :] - tc
        ln = np.linalg.norm(d, axis=2, keepdims=True) + 1e-9
        q = tc + d / ln * np.minimum(ln * 0.4, min(0.004, la.edge * 0.33))
        h = 0.0004
        y, z = q[..., 0], q[..., 1]
        kind = dict(flat=(shape(C[:, 0], C[:, 1]) < -la.edge * 0.98)[:, None])
        if la.top is not None:
            kind["on_top"] = (la.top(C[:, 0], C[:, 1]) < 0)[:, None]
        gy = (w.height(full, y + h, z, **kind) - w.height(full, y - h, z, **kind)) / (2 * h)
        gz = (w.height(full, y, z + h, **kind) - w.height(full, y, z - h, **kind)) / (2 * h)
        N = np.stack([np.ones_like(gy), -gy, -gz], 2)
        N /= np.linalg.norm(N, axis=2, keepdims=True)
        N = _merge_normals(T, N)
        mesh.add(np.column_stack([X, P]), T, N, planar(P[T]))
        for L in outer:
            wall_loops.append((full, L))
        above = la.shape if above is None else above | la.shape
    _walls(w, mesh, wall_loops)
    return mesh


def _walls(w, mesh, loops):
    """the sides of every opening. Their picture room: narrow strips in the four corners of the picture (the face is a
    disc, so the corners are free); windows that are copies of each other share a strip"""
    groups = {}
    for la, L in loops:
        r = np.hypot(L[:, 0], L[:, 1])
        if r.max() < CAP_R + 0.02:
            continue  # (under the cap)
        seg = np.linalg.norm(np.roll(L, -1, 0) - L, axis=1)
        key = (round(float(r.mean()), 2), round(float(seg.sum()), 1), id(la))
        groups.setdefault(key, []).append((la, L, seg))
    side = 0.142
    rows = max(1, math.ceil(len(groups) / 4))
    hgt = min(0.02, (side - 0.004) / rows - 0.004)
    for gi, lst in enumerate(groups.values()):
        corner, row = gi % 4, gi // 4
        u0 = 0.003 if corner in (0, 2) else 1 - side + 0.003
        v0 = (0.003 if corner < 2 else 1 - side + 0.003) + row * (hgt + 0.004)
        ul = side - 0.006
        for la, L, seg in lst:
            m = len(L)
            r = np.hypot(L[:, 0], L[:, 1])
            # start every copy at the same place: where it is farthest out, then by angle
            nxt = np.roll(np.arange(m), -1)
            e = L[nxt] - L
            # the metal lies on one side of the line: the side normal looks into the opening
            mid = (L + L[nxt]) / 2
            nn = np.stack([e[:, 1], -e[:, 0]], 1) / (np.linalg.norm(e, axis=1, keepdims=True) + 1e-12)
            t = la.shape(mid[:, 0] + nn[:, 0] * 0.004, mid[:, 1] + nn[:, 1] * 0.004) - la.shape(mid[:, 0] - nn[:, 0] * 0.004, mid[:, 1] - nn[:, 1] * 0.004)
            if np.sign(t).sum() < 0:
                nn = -nn
                flip = True
            else:
                flip = False
            nv = nn + np.roll(nn, 1, 0)
            nv /= np.linalg.norm(nv, axis=1, keepdims=True) + 1e-12
            top = w.height(la, L[:, 0], L[:, 1], np.zeros(m))
            wall = np.full(m, la.wall) if not callable(la.wall) else np.array([la.wall(v) for v in r])
            edge = np.clip((r - 0.9) / 0.05, 0, 1)
            wall = wall * (1 - edge) + 0.035 * edge  # (at the rim the barrel takes over)
            bot = top - wall / w.sx
            low = np.where((r > 0.45) & (r < 0.84), 0.15, 0.1)  # (never into the caliper or the hat)
            bot = np.minimum(np.maximum(bot, low), top - 0.01)
            lean = la.draft * wall * (1 - edge)
            Q = L + nv * lean[:, None]
            P = np.vstack([np.column_stack([top, L]), np.column_stack([bot, Q])])
            cs = np.concatenate([[0], np.cumsum(seg)]) / seg.sum()
            T, N, UV = [], [], []
            for i in range(m):
                j = (i + 1) % m
                a, b, c, d = i, j, j + m, i + m
                k0, k1 = cs[i], cs[i + 1]

                def nrm(at, i=i):
                    v = nv[at] if nv[at] @ nn[i] > 0.82 else nn[i]
                    q = np.array([0.12, v[0], v[1]])
                    return q / np.linalg.norm(q)

                na, nb = nrm(i), nrm(j)
                ua, ub = (u0 + ul * k0, v0 + hgt), (u0 + ul * k1, v0 + hgt)
                uc, ud = (u0 + ul * k1, v0), (u0 + ul * k0, v0)
                t1, t2 = ((a, b, c), (na, nb, nb), (ua, ub, uc)), ((a, c, d), (na, nb, na), (ua, uc, ud))
                for t3, n3, u3 in (t1, t2):
                    o = (0, 2, 1) if not flip else (0, 1, 2)
                    T.append([t3[q] for q in o])
                    N.append([n3[q] for q in o])
                    UV.append([u3[q] for q in o])
            T, N, UV = np.array(T), np.array(N), np.array(UV)
            # (make sure they look into the opening)
            fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
            if (fn * N.mean(1)).sum() < 0:
                T, N, UV = T[:, ::-1], N[:, ::-1], UV[:, ::-1]
            mesh.add(P, T, N, UV)


# ------------------------------------------------------------------ pictures and numbers that come from the drawing
def cover(w, size):
    """(size, size) arrays, row 0 = the picture's bottom: solid (1 = metal), bright (1 = machined), both soft-edged"""
    a = (np.arange(size) + 0.5) / size
    y, z = np.meshgrid((a - 0.5) / 0.498, (a - 0.5) / 0.498)
    px = 1 / size / 0.498
    S = None
    for la in w.layers:
        d = la.shape(y, z)
        S = d if S is None else np.minimum(S, d)
    solid = np.clip(0.5 - S / px, 0, 1)
    bright = np.zeros_like(solid)
    if w.bright is not None:
        bright = np.clip(0.5 - w.bright(y, z) / px, 0, 1)
        bright[np.hypot(y, z) > 1.003] = 0
    return solid, bright, np.hypot(y, z), np.arctan2(z, y)
