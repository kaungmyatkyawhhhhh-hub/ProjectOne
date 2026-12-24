"""City Legends broadleaf trees v2 (24 Dec 2026, owner: "These trees look so low quality" + "max realism and not lag").

"C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b --factory-startup --python tools/trees/tree_mesh.py -- [render [views]] [only=RainA] [leaf=3]

Real tree plan: trunk with a root flare -> limbs that rise out of a low fork and arch outwards -> branches -> leaf cards on an
umbrella (or round) crown. All cards have the same leaf size and no stretch; they are single-sided and look outwards.
1. clump(): three crossed upright cards all over the crown, and one that looks all the way round at every limb / branch end.
2. ceiling(): tilted cards that close the underside. shade(): bigger sprays inside the crown that look up at the sky (full
   shadow, closed from above; the street never sees them).
3. comb(): from 48 eye points, cards that show as a needle or stand alone against the sky are turned, lowered or taken out.
4. smooth(): steep cards that raise the crown's outline by more than SPIKE sink until they don't.
5. grow(hidden): only now the wood is cut back to where it ends inside the leaves; bare branches and stubs are left out.
`leaf` in SHAPES = the best of eight random starts (leaf=<n> tries another). A full run takes about 5 minutes. Afterwards: the
same-plane test (tools/trees/overlap.py), the daylight tests (seam.py, daylight.py) and Roblox Playbook/Tools/model_gate.py --max-tris 11500.
Writes imports/trees/broadleaf.glb (metres, origin = trunk foot): <shape> (near) and <shape>_Far for every shape in SHAPES, and
imports/trees/broadleaf.json (size / centre in studs, Roblox axes X, Y up, Z = -Blender Y; triangles).
"""
import json
import math
import os
import random
import sys

import bpy
import numpy as np
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
IMP = os.path.join(ROOT, "imports", "trees")
OUTR = os.path.join(ROOT, "build", "trees", "v2")
ATL = json.load(open(os.path.join(IMP, "tree_atlas.json")))
ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
ONLY = [a[5:].split(",") for a in ARGS if a.startswith("only=")]

# rx, ry crown half widths (m); top / rim = height of the crown's top and of its lower edge; power = dome shape (higher =
# flatter top); flat = how flat the lobes are; lobe = size of the leaf masses the crown is made of; rings = lobes per ring from the rim inwards
SHAPES = {
    # the wide rain tree umbrella
    "RainA": dict(seed=11, leaf=7, rx=9.0, ry=8.6, top=12.8, rim=6.2, power=2.4, lobe=(2.9, 3.6), rings=((0.70, 9), (0.33, 5), (0.0, 1)),
                  fork=2.9, limbs=5, r0=0.60, lean=(0.1, -0.1), top_s=("rainA", "rainB"), low_s=("rainC", "rainB"),
                  edge_s=("tip", "rainA", "rainB")),
    # two-headed, leaning, one side lower
    "RainB": dict(seed=29, leaf=1, rx=8.7, ry=7.2, top=13.4, rim=6.0, power=1.9, lobe=(2.6, 3.7), rings=((0.70, 8), (0.36, 4)),
                  fork=2.3, limbs=4, r0=0.54, lean=(0.9, 0.3), top_s=("rainB", "rainA"), low_s=("rainC", "rainA"),
                  edge_s=("tip", "rainB", "rainA"), tilt=0.16),
    # the slim dark roadside tree of Kabar Aye (mango / mahogany type): taller than wide
    "Shade": dict(seed=7, leaf=5, rx=5.3, ry=5.0, top=12.9, rim=5.6, power=2.2, lobe=(2.3, 2.9), rings=((0.62, 6), (0.56, 5), (0.26, 3)),
                  fork=3.4, limbs=4, r0=0.33, lean=(0.35, 0.1), top_s=("broad", "broad", "broadB"), low_s=("broad", "broadB"), edge_s=("broadB",), drop=(2.9, 0.8, 0), flat=0.66),
    # flame trees: low fork, long flat arms, flowers on the top of the crown
    "FlameA": dict(seed=19, rx=7.8, ry=7.4, top=9.8, rim=5.3, power=2.2, lobe=(2.5, 3.2), rings=((0.70, 8), (0.34, 4)),
                   fork=2.1, limbs=5, r0=0.46, lean=(-0.2, 0.2), top_s=("flameA", "flameA", "flameA", "flameB"), ceil=0.90, low_s=("rainC", "flameB", "rainB"),
                   edge_s=("flameA", "flameA", "flameB")),
    "FlameB": dict(seed=43, leaf=3, rx=7.2, ry=6.2, top=10.4, rim=5.4, power=1.8, lobe=(2.3, 3.2), rings=((0.70, 7), (0.32, 3)),
                   fork=2.5, limbs=4, r0=0.42, lean=(0.7, -0.2), top_s=("flameB", "flameA", "flameA"), ceil=0.90, low_s=("rainC", "flameB", "rainB"),
                   edge_s=("flameA", "flameB"), tilt=-0.14),
}


class Geo:
    def __init__(self):
        self.v, self.f, self.uv, self.n, self.c = [], [], [], [], []

    def add_v(self, p, c=1.0):
        self.v.append(Vector(p))
        self.c.append(c)                                          # shade baked in the vertex colour (far trees only)
        return len(self.v) - 1

    def face(self, ids, uvs, nrm):
        self.f.append(ids)
        self.uv.append(uvs)
        self.n.append(nrm)

    def tris(self):
        return sum(len(f) - 2 for f in self.f)


def bez(a, b, c, n):
    return [a * (1 - t) ** 2 + b * 2 * t * (1 - t) + c * t * t for t in (i / n for i in range(n + 1))]


# the bark's edges stay well inside the strip: far away the picture is blurred (mip levels) and the clear rows beside it mix in,
# dots of daylight along every limb. 40 rows at the top and 16 at the bottom are solid up to level 5 = a small phone at 200
# studs (tools/trees/seam.py checks it; the strip starts at row 872, off the 32-row grid, so its top needs more)
BU0, BV0, BU1, BV1 = ATL["bark"][0], 16 / 1024, ATL["bark"][2], 1 - (872 + 40) / 1024


FLAT = {3: 2.0, 4: 1.2, 5: 0.8, 8: 0.3}             # how much a side keeps its own flat normal


def along(l, t):
    """the point at t (0-1) of a line of points"""
    k = min(len(l) - 2, int(t * (len(l) - 1)))
    return l[k].lerp(l[k + 1], t * (len(l) - 1) - k)


def tube(g, pts, radii, sides, seed=0, flare=0.0, r=None):
    """bark tube; the bark strip runs along the branch (U, 1024 px = 9 m: long furrows) and wraps twice round a thick trunk"""
    rings, prev, dist = [], None, [0.0]
    for i in range(1, len(pts)):
        dist.append(dist[-1] + (pts[i] - pts[i - 1]).length)
    for i, p in enumerate(pts):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        a = Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((1, 0, 0))
        x = d.cross(a).normalized() if prev is None else (prev - d * prev.dot(d)).normalized()
        y = d.cross(x).normalized()
        prev = x
        ring = []
        for k in range(sides):
            an = 2 * math.pi * k / sides
            w = 1.0
            if flare and i == 0:                                  # root buttresses at the foot
                w = 1.0 + flare * (0.5 + 0.5 * math.cos(3 * an + seed))
            nrm = x * math.cos(an) + y * math.sin(an)
            ring.append((g.add_v(p + nrm * radii[i] * w), nrm))
        rings.append(ring)
    wraps = 2 if radii[0] > 0.25 and sides % 2 == 0 else 1
    u_off = (seed * 0.37) % 1
    for i in range(len(pts) - 1):
        u0, u1 = u_off + dist[i] / 9.0, u_off + dist[i + 1] / 9.0
        for k in range(sides):
            k2 = (k + 1) % sides
            v0 = (k / sides * wraps) % 1                          # (the strip tiles top-bottom)
            v1 = v0 + wraps / sides
            v0, v1 = BV0 + (BV1 - BV0) * v0, BV0 + (BV1 - BV0) * v1
            a, b, c, d = rings[i][k], rings[i][k2], rings[i + 1][k2], rings[i + 1][k]
            f = (a[1] + b[1]).normalized() * FLAT[sides]              # (round normals on 3 sides point past the viewer: white edges)
            g.face([a[0], b[0], c[0], d[0]], [(u0, v0), (u0, v1), (u1, v1), (u1, v0)], [(f + q[1]).normalized() for q in (a, b, c, d)])


class Crown:
    """an umbrella (or round) dome made of lobes, the leaf masses a real crown is built of"""

    def __init__(self, s, r):
        self.s = s
        self.c = Vector((s["lean"][0], s["lean"][1], s["rim"] - 0.4))
        self.lobes = []
        self.flat = s.get("flat", 0.52)
        for i, (q, n) in enumerate(s["rings"]):
            a0 = r.uniform(0, 6.28)
            for k in range(n):
                az = a0 + 2 * math.pi * (k + r.uniform(-0.2, 0.2)) / n
                qq = q * r.uniform(0.88, 1.10)
                x, y = self.c.x + math.cos(az) * s["rx"] * qq, self.c.y + math.sin(az) * s["ry"] * qq
                rad = r.uniform(*s["lobe"])
                z = self.z(x, y) - rad * self.flat - (s.get("drop", (0, 0, 0))[i]) + r.uniform(-0.55, 0.45)
                self.lobes.append((Vector((x, y, z)), rad))

    def z(self, x, y):
        s = self.s
        q = min(1.0, math.hypot((x - self.c.x) / s["rx"], (y - self.c.y) / s["ry"]))
        return s["top"] - (s["top"] - s["rim"]) * q ** s["power"] + s.get("tilt", 0) * (x - self.c.x)


    def roof(self, x, y):
        """height of the crown's outside over (x, y); past the lobes: the height of the nearest lobe's hem"""
        best = None
        for c, rad in self.lobes:
            q = math.hypot(x - c.x, y - c.y) / rad
            z = c.z + rad * self.flat * (math.sqrt(1 - q * q) if q < 1 else -(q - 1) * 0.8)
            best = z if best is None else max(best, z)
        return best


def leaf_points(cr, r):
    """points over the outside of the joined lobes: (point, outward normal, lobe index)"""
    cand = []
    for li, (c, rad) in enumerate(cr.lobes):
        for _ in range(420):
            zz = r.uniform(-0.22, 1.0)
            az = r.uniform(0, 6.283)
            rr = math.sqrt(1 - zz * zz)
            u = Vector((rr * math.cos(az), rr * math.sin(az), zz))
            p = c + Vector((u.x * rad, u.y * rad, u.z * rad * cr.flat))
            if any(lj != li and Vector((p.x - d.x, p.y - d.y, (p.z - d.z) / cr.flat)).length < q * 0.86 for lj, (d, q) in enumerate(cr.lobes)):
                continue
            n = Vector((u.x / rad, u.y / rad, u.z / (rad * cr.flat))).normalized()
            cand.append((p, n, li))
    r.shuffle(cand)
    return cand


def spread(cand, step):
    """the points kept so that no two are closer than step (nearer allowed in height)"""
    keep = []
    for t in cand:
        p = t[0]
        if all(((p.x - q[0].x) ** 2 + (p.y - q[0].y) ** 2 + ((p.z - q[0].z) * 1.45) ** 2) > step * step for q in keep):
            keep.append(t)
    return keep


LEAF = 0.86                                        # size of a leaf spray on the tree / its real size, the same for EVERY card


def corners(cr, c):
    """the four corners of a card plan c = [sprite, p, face, up, scale, mirror, look] + their place in the atlas cell"""
    sprite, p, face, up, scale, mirror, look = c
    sp = ATL["sprites"][sprite]
    w = sp["metres"] * LEAF * scale
    h = w / sp["aspect"]
    t, b, lt, lb, rt, rb = sp["card"]
    face = face.normalized()
    up = (up - face * up.dot(face)).normalized()
    side = up.cross(face)
    uv = [(lb, b), (rb, b), (rt, t), (lt, t)]
    if mirror:                                      # the outline is mirrored with the picture
        uv = [(1 - rb, b), (1 - lb, b), (1 - lt, t), (1 - rt, t)]
    q = [p + side * ((u - 0.5) * w) + up * ((0.5 - v) * h) for u, v in uv]
    # no corner stands higher than the crown itself: seen edge-on it would be a spike against the sky
    over = min(1.2, max(0, max(k.z - cr.roof(k.x, k.y) for k in q) - (0.02 if look == "top" else -0.30)))
    q = [k - Vector((0, 0, over)) for k in q]
    return q, [((1 - u) if mirror else u, v) for u, v in uv], face


def draw(g, cr, c):
    """one leaf spray on a flat four-sided card (2 triangles) that looks along its face; up = the way the spray grows"""
    q, uv, face = corners(cr, c)
    x0, y0, x1, y1 = ATL["sprites"][c[0]]["rect"]
    want = Vector((c[1].x - cr.c.x, c[1].y - cr.c.y, 0))
    want = want.normalized() if want.length > 0.2 else Vector((0, 0, 0))
    ns = []
    for k in q:
        # The mesh is single-sided (DoubleSided off): a leaf whose normal points away from the view, or square to it, washes
        # out white in Roblox (stage test, 24 Dec), so a normal bends towards the crown's own shape only a little
        if c[6] == "under":
            ns.append((want * 0.45 + face * 0.80).normalized())
        else:
            hgt = max(0.0, min(1.0, (k.z - cr.s["rim"]) / (cr.s["top"] - cr.s["rim"])))
            m = (want * 0.75 + Vector((0, 0, 0.08 + 0.22 * hgt))).normalized()
            ns.append((face * 1.15 + m * 1.00 * max(0.12, face.dot(m))).normalized())
    c.append(ns)
    g.face([g.add_v(k) for k in q], [(x0 + (x1 - x0) * u, 1 - (y0 + (y1 - y0) * v)) for u, v in uv], ns)


# ---- edge-on cards against the sky: found and turned
CELL, GX, GY = 0.02, 150, 130


class Views:
    """the eye points: 24 round the tree at 14 m and 16 at 30 m (a car), 8 at 6 m (on foot); all look at the crown"""

    def __init__(self):
        e = [(d, 2 * math.pi * (k + o) / n) for d, n, o in ((14, 24, 0), (30, 16, 0.5), (6, 8, 0.25)) for k in range(n)]
        self.eye = np.array([(d * math.cos(a), d * math.sin(a), 2.0) for d, a in e])
        f = np.array([(0, 0, 8.0)]) - self.eye
        self.f = f / np.linalg.norm(f, axis=1)[:, None]
        r = np.cross(self.f, (0, 0, 1.0))
        self.r = r / np.linalg.norm(r, axis=1)[:, None]
        self.u = np.cross(self.r, self.f)

    def cells(self, P):                                            # P (..., 3) -> index per view (views, ...), -1 = off
        out = []
        for e, f, r, u in zip(self.eye, self.f, self.r, self.u):
            d = P - e
            z = d @ f
            x, y = np.floor(d @ r / np.maximum(z, 0.3) / CELL).astype(int) + GX // 2, np.floor(d @ u / np.maximum(z, 0.3) / CELL).astype(int) + GY // 2
            i = x * GY + y
            i[(x < 0) | (y < 0) | (x >= GX) | (y >= GY) | (z < 0.3)] = -1
            out.append(i)
        return np.array(out)


def grid(n, m, shrink):
    u, v = np.meshgrid(np.linspace(0.5 - shrink / 2, 0.5 + shrink / 2, n), np.linspace(0.5 - shrink / 2, 0.5 + shrink / 2, m))
    return u.ravel(), v.ravel()


def on_card(Q, u, v):
    """points of the quads Q (n, 4, 3: bottom left, bottom right, top right, top left)"""
    lo = Q[:, None, 0] + (Q[:, None, 1] - Q[:, None, 0]) * u[None, :, None]
    hi = Q[:, None, 3] + (Q[:, None, 2] - Q[:, None, 3]) * u[None, :, None]
    return lo + (hi - lo) * v[None, :, None]


def comb(cr, cards, r, most, passes=8):
    """turns or lowers every card that shows from somewhere as a needle (edge-on against the sky) or as an ear (a whole spray
    that stands out of the crown on its own); passes 2 to 5 take the worst ones out, down to `most` cards.
    Returns the count of such cards per pass, and hidden(points): the share of the views in which a point has leaves before
    or behind it"""
    V = Views()
    n = len(V.eye)
    full, few = grid(12, 7, 0.80), grid(6, 4, 1.0)
    row = np.arange(n)[:, None, None]
    log = []

    def shape(cs):
        G = [corners(cr, c) for c in cs]
        Q = np.array([[tuple(k) for k in g[0]] for g in G])
        d = V.eye[:, None] - Q.mean(1)[None]
        return Q, (d / np.linalg.norm(d, axis=2)[..., None] * np.array([tuple(g[2]) for g in G])[None]).sum(2)

    def splat(Q, D):
        """the cells a card fills, for the views that see it well (views * (gx * gy) + cell)"""
        I = V.cells(on_card(Q, *full))
        I = np.where((I >= 0) & (D[..., None] > 0.45), I + row * (GX * GY), -1)
        return I

    def score(Q, D, cover):
        I = V.cells(on_card(Q, *few))
        bare = ((cover[np.maximum(I, 0) + row * (GX * GY)] == 0) & (I >= 0)).mean(2)
        return (bare * ((D > 0) & (D < 0.42)) + 2.4 * np.maximum(0, bare - 0.45) * (D >= 0.42)).sum(0)

    def measure():
        """each card against the others"""
        Q, D = shape(cards)
        I = splat(Q, D)
        cover = np.zeros(n * GX * GY, np.int32)
        np.add.at(cover, I[I >= 0], 1)
        sc = np.zeros(len(cards))
        own = [I[:, i][I[:, i] >= 0] for i in range(len(cards))]
        for i in range(len(cards)):
            np.subtract.at(cover, own[i], 1)
            sc[i] = score(Q[i:i + 1], D[:, i:i + 1], cover)[0]
            np.add.at(cover, own[i], 1)
        return cover, own, sc

    for it in range(passes + 1):
        cover, own, sc = measure()
        log.append(int((sc > 0.6).sum()))
        worst = [i for i in np.argsort(-sc) if cards[i][6] != "top"]
        if it == passes:                                            # what is still a needle or an ear goes
            for _ in range(4):
                out = [i for i in np.argsort(-sc)[:12] if sc[i] > 0.7]
                if not out:
                    break
                for i in sorted(out, reverse=True):
                    del cards[i]
                cover, own, sc = measure()
            log.append(int((sc > 0.6).sum()))
            break
        gone = set(worst[:max(0, math.ceil((len(cards) - most) / max(1, 5 - it)))]) if it else set()
        for i in np.argsort(-sc):
            if sc[i] < 0.12:
                break
            c = cards[i]
            if c[6] == "top":
                continue
            if i in gone:
                np.subtract.at(cover, own[i], 1)
                continue
            az, el = math.atan2(c[2].y, c[2].x), math.asin(max(-1, min(1, c[2].normalized().z)))
            lim = (-1.05, -0.45) if c[6] == "under" else (-0.55, 0.16)
            tries = [c]
            for _ in range(26):
                a, e = az + r.uniform(-1.0, 1.0), max(lim[0], min(lim[1], el + r.uniform(-0.35, 0.35)))
                face = Vector((math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e)))
                up = Vector((0, 0, 1 if c[3].z > 0 else -1)) if c[6] != "under" else -Vector((math.cos(a), math.sin(a), 0.5))
                move = Vector((cr.c.x - c[1].x, cr.c.y - c[1].y, 0)) * r.choice((0, 0, 0, 0.05, 0.10)) - Vector((0, 0, r.choice((0, 0.15, 0.3, 0.5))))
                tries.append([c[0], c[1] + move, face, up, c[4], c[5], c[6]])
            np.subtract.at(cover, own[i], 1)
            q, d = shape(tries)
            ts = score(q, d, cover)
            k = int(np.argmin(ts))
            if ts[k] < ts[0] * 0.85:
                cards[i] = tries[k]
            else:
                k = 0
            j = splat(q[k:k + 1], d[:, k:k + 1])
            np.add.at(cover, j[j >= 0], 1)
        for i in sorted(gone, reverse=True):
            del cards[i]
    smooth(cr, cards, V)
    # no two cards on one plane (flicker): tested on the corners as they are drawn; the later one sinks until it is clear
    done = []
    for c in cards:
        for _ in range(60):
            q, _, f = corners(cr, c)
            mid = sum(q, Vector()) / 4
            if not any(f.dot(g) > 0.999 and (mid - m).length < 6 and max(abs((k - m).dot(g)) for k in q) < 0.05 for m, g in done):
                break
            c[1] = c[1] - Vector((0, 0, 0.05)) - f * (0.02 if f.z < 0.5 else 0)
        done.append((mid, f))

    def hidden(points):
        Q, D = shape(cards)
        I = splat(Q, D)
        seen = np.zeros(n * GX * GY, bool)
        seen[I[I >= 0]] = True
        P = np.array([tuple(p) for p in points])
        J = V.cells(P)
        near = np.linalg.norm(P[:, None] - Q.mean(1)[None], axis=2)      # it also has to end in a clump, not in front of the leaves
        return (seen[np.maximum(J, 0) + row[..., 0] * (GX * GY)] | (J < 0)).mean(0) * ((near < 1.2).sum(1) >= 3)
    return log, hidden


SPIKE = 0.30                                       # metres a steep spray may raise the crown's outline


def smooth(cr, cards, V):
    """sprays that stand steeply (over 35 degrees off the crown's surface) and rise out of the crown's outline sink until they
    raise it by less than SPIKE from every eye point; one that would have to sink over 1.6 m goes"""
    cell, nx = 0.012, 260
    u, v = grid(30, 12, 0.92)
    views = range(40)                                              # (those at 14 and 30 m)
    sunk = {}

    def steep(c):
        x, y = c[1].x, c[1].y
        g = Vector((cr.roof(x - 0.3, y) - cr.roof(x + 0.3, y), cr.roof(x, y - 0.3) - cr.roof(x, y + 0.3), 0.6)).normalized()
        return math.degrees(math.acos(min(1, abs(c[2].normalized().dot(g))))) > 35

    log = []
    for it in range(14):
        P = on_card(np.array([[tuple(k) for k in corners(cr, c)[0]] for c in cards]), u, v)
        rise = np.zeros(len(cards))
        for w in views:
            d = P - V.eye[w]
            z = d @ V.f[w]
            x = np.clip(np.floor(d @ V.r[w] / z / cell).astype(int) + nx // 2, 0, nx - 1)
            y = d @ V.u[w] / z
            top = np.full((len(cards), nx), -9.0)
            np.maximum.at(top, (np.arange(len(cards))[:, None], x), y)
            who = top.argmax(0)
            first = top.max(0)
            top[who, np.arange(nx)] = -9.0
            rest = top.max(0)
            dist = np.linalg.norm(V.eye[w][:2])
            half = int(1.3 / dist / cell)
            for k in np.nonzero(first > -9)[0]:
                win = rest[max(0, k - half):k + half + 1]
                if (win > -9).mean() > 0.8:                        # (the crown's left and right ends have no neighbours to compare)
                    r_ = (first[k] - max(rest[k], np.median(win[win > -9]))) * dist
                    rise[who[k]] = max(rise[who[k]], r_)
        out = [i for i in range(len(cards)) if rise[i] > SPIKE and cards[i][6] != "top" and steep(cards[i])]
        log.append(len(out))
        if not out or it == 13:
            break
        for i in sorted(out, reverse=True):
            c = cards[i]
            sunk[id(c)] = sunk.get(id(c), 0) + rise[i]
            if sunk[id(c)] > 1.6:
                del cards[i]
                continue
            z0 = sum(k.z for k in corners(cr, c)[0]) / 4
            while sum(k.z for k in corners(cr, c)[0]) / 4 > z0 - rise[i]:
                c[1] = c[1] - Vector((0, 0, 0.08))
    print("steep sprays that raise the outline by more than %.2f m, per round:" % SPIKE, log)


def washed(cards, V):
    """share of (card, view) pairs in which a card is seen, yet its normal points past the viewer: Roblox draws that pale"""
    n = bad = 0
    for c in cards:
        f = c[2].normalized()
        for e in V.eye:
            v = (Vector(e) - c[1]).normalized()
            if v.dot(f) > 0.25:
                n += 1
                bad += min(k.dot(v) for k in c[7]) < 0.15
    return bad / n


def clump(cards, r, cr, p, n, s, look="out"):
    """three crossed cards round p that look outwards (n), two of them 46 degrees left and right; on the roof they look all the way round. Hardly
    any roll: a rolled card seen edge-on sticks its far corner out of the crown as a spike; a level one stays behind the
    dome-shaped card that crosses it"""
    roof = n.z > 0.80 or look == "end"                             # (single-sided cards: a branch end needs leaves to every side)
    az = math.atan2(n.y, n.x) + r.uniform(-0.35, 0.35) if not roof else r.uniform(0, 6.28)
    k = r.uniform(0.94, 1.06)
    odd = r.choice((-1, 1))
    for j in (-1, 0, 1):
        a = az + (j * math.radians(120) if roof else math.radians((-46, 22 * odd, 46)[j + 1])) + r.uniform(-0.14, 0.14)
        el = math.radians((-16 if look == "end" else 9 if roof else -20 + 30 * max(0.0, n.z)) + r.uniform(-7, 7))     # (from the road one always looks up)
        face = Vector((math.cos(a) * math.cos(el), math.sin(a) * math.cos(el), math.sin(el)))
        up = Vector((0, 0, -1 if n.z < -0.08 else 1)) + Vector((-math.sin(a), math.cos(a), 0)) * r.uniform(-0.13, 0.13)   # (the hem hangs)
        if n.z < (-0.08 if s["top_s"][0][0] == "f" else 0.05):
            names = s["low_s"]
        else:
            names = s["top_s"] if j == 0 or r.random() < 0.65 else s["edge_s"]
        q = p + face * r.uniform(0.05, 0.22) + Vector((0, 0, r.uniform(-0.12, 0.10) - (0.12 if j == 0 else 0)))
        cards.append([r.choice(names), q, face, up, k * (0.94 if j == 0 else 1), r.random() < 0.5, look])


def ceiling(cards, r, cr, s, step):
    """the shaded underside: cards tilted 30-55 degrees out of the flat layer, every way round, so that few of them are
    edge-on from eye height and the middle of the crown closes"""
    cand = []
    for li, (c, rad) in enumerate(cr.lobes):
        for _ in range(160):
            a, q = r.uniform(0, 6.28), math.sqrt(r.random()) * 0.86
            p = c + Vector((math.cos(a) * rad * q, math.sin(a) * rad * q, rad * cr.flat * (r.uniform(-0.32, 0.12) - 0.10 * (1 - q))))
            cand.append((p, li))
    r.shuffle(cand)
    for p, li in spread(cand, step):
        a = r.uniform(0, 6.28)
        el = math.radians(-90 + r.uniform(30, 55))
        face = Vector((math.cos(a) * math.cos(el), math.sin(a) * math.cos(el), math.sin(el)))
        # (the spray grows down the slope: its ragged tips hang lowest, its straight stalk side is up in the crown)
        up = -Vector((math.cos(a), math.sin(a), 0.5)) + Vector((-math.sin(a), math.cos(a), 0)) * r.uniform(-0.5, 0.5)
        cards.append([r.choice(s["low_s"]), p, face, up, r.uniform(0.96, 1.08), r.random() < 0.5, "under"])


def shade(cards, r, cr, s):
    """larger sprays inside the crown that look up at the sky: the mesh is single-sided, so without them the sun shines through
    and the tree throws the shadow of a bare skeleton. From the street one looks at their backs: not drawn. From a flyover they
    close the crown"""
    cand = []
    for li, (c, rad) in enumerate(cr.lobes):
        for _ in range(90):
            a, q = r.uniform(0, 6.28), math.sqrt(r.random()) * 0.50        # (a spray is as wide as half a lobe: none past the rim)
            cand.append((c + Vector((math.cos(a) * rad * q, math.sin(a) * rad * q, rad * cr.flat * (0.55 * math.sqrt(1 - q * q) - 0.12))), li))
    r.shuffle(cand)
    lo, hi = 0.8, 5.0
    for _ in range(9):
        mid = (lo + hi) / 2
        lo, hi = (lo, mid) if len(spread(cand, mid)) <= SHADE_CARDS else (mid, hi)
    for p, li in spread(cand, hi):
        a, el = math.atan2(p.y - cr.c.y, p.x - cr.c.x) + r.uniform(-0.8, 0.8), math.radians(r.uniform(88, 90))      # (tilted ones show as pale lines from far away)
        face = Vector((math.cos(a) * math.cos(el), math.sin(a) * math.cos(el), math.sin(el)))
        b = r.uniform(0, 6.28)
        cards.append([r.choice(s["top_s"]), p, face, Vector((math.cos(b), math.sin(b), 0)), 1.6, r.random() < 0.5, "top"])


def limbs_of(s, r, cr):
    """main limbs to the biggest far lobes, then a branch from the nearest limb point to every other lobe"""
    base = Vector((0, 0, 0))
    fork = Vector((s["lean"][0] * 0.35, s["lean"][1] * 0.35, s["fork"]))
    n = s["limbs"]
    a0 = r.uniform(0, 6.28)
    limbs, used = [], set()
    for i in range(n):
        want = a0 + 2 * math.pi * i / n
        best = max((k for k in range(len(cr.lobes)) if k not in used), key=lambda k: (
            math.cos(math.atan2(cr.lobes[k][0].y - fork.y, cr.lobes[k][0].x - fork.x) - want) * 3
            + 0.25 * (cr.lobes[k][0] - fork).length))
        used.add(best)
        end = cr.lobes[best][0] - Vector((0, 0, cr.lobes[best][1] * cr.flat * 0.25))
        az = math.atan2(end.y - fork.y, end.x - fork.x)
        start = fork + Vector((math.cos(az), math.sin(az), 0)) * s["r0"] * 0.22 + Vector((0, 0, -0.28 * i + 0.05))
        h = end.z - start.z
        mid = Vector((start.x + (end.x - start.x) * r.uniform(0.24, 0.40), start.y + (end.y - start.y) * r.uniform(0.24, 0.40),
                      start.z + h * r.uniform(0.62, 0.86)))
        l = bez(start, mid, end, 12)
        wob = Vector((-math.sin(az), math.cos(az), 0)) * r.uniform(-0.5, 0.5)
        limbs.append([q + wob * math.sin(k / 12 * 2 * math.pi) + Vector((0, 0, r.uniform(-0.12, 0.12) if 0 < k < 12 else 0))
                      for k, q in enumerate(l)])
    twigs = []
    for li, (c, rad) in enumerate(cr.lobes):
        if li in used:
            continue
        best = None
        for l in limbs:
            for k in range(3, 11):
                d = (c - l[k]).length + max(0, l[k].z - c.z + 0.8) * 1.5
                if best is None or d < best[0]:
                    best = (d, l[k])
        twigs.append((best[1], c - Vector((0, 0, rad * cr.flat * 0.3)), best[0]))
    return base, fork, limbs, twigs


MAX_TRIS = 2090
GROW = 1.14
LEAF_SEED = next((int(a[5:]) for a in ARGS if a.startswith("leaf=")), None)
SHADE_CARDS = 46
CEIL = float(next((a[5:] for a in ARGS if a.startswith("ceil=")), 0.72))     # ceiling cards stand this much closer than clumps


def build(name):
    s = SHAPES[name]
    r = random.Random(s["seed"])
    cr = Crown(s, r)
    if name != "Shade":                                            # comb() draws the loose sprays in: start wider, end as wide as the far tree
        cr.lobes = [(Vector((cr.c.x + (c.x - cr.c.x) * GROW, cr.c.y + (c.y - cr.c.y) * GROW, c.z)), rad * 1.04) for c, rad in cr.lobes]
    base, fork, limbs, twigs = limbs_of(s, r, cr)
    cand = leaf_points(cr, r)
    r0 = s["r0"]
    arms = []                                                       # [points, radii, sides, seed, shortest it may be cut to]
    for i, l in enumerate(limbs):
        joints = [k / 12 for k in range(13) for a, _, _ in twigs if (l[k] - a).length < 1e-6]
        arms.append([l, (r0 * 0.56, r0 * 0.056), 5, i + 1, max([0.5] + [j + 0.06 for j in joints])])
    for i, (a, p, d) in enumerate(twigs):
        h = max(0.3, p.z - a.z)
        m = Vector((a.x + (p.x - a.x) * 0.38, a.y + (p.y - a.y) * 0.38, a.z + h * 0.72)) + Vector((r.uniform(-0.3, 0.3), r.uniform(-0.3, 0.3), 0))
        arms.append([bez(a, m, p, 12), (0.15, 0.03), 3, i, 0.2])
    ends = [(q[0][12], q[0][12] - q[0][8]) for q in arms]

    def grow(hidden=None):
        """the wood; with hidden: every limb and branch is cut back to where it is inside the leaves from nearly every side"""
        g = Geo()
        tr = bez(base, Vector((fork.x * 0.2, fork.y * 0.2, fork.z * 0.55)), fork, 5)
        tr.insert(1, tr[0].lerp(tr[1], 0.45))
        tr[-1] = tr[-1] + (tr[-1] - tr[-2]).normalized() * 0.08      # its top closes almost flat, under the limbs (higher = a sawn-off peg between them)
        tube(g, tr, [r0 * k for k in (1.12, 0.93, 0.82, 0.76, 0.74, 0.72, 0.04)], 8, seed=s["seed"], flare=0.55)
        drawn = []                                                  # the limbs' own straight pieces: a branch starts on one of them
        for l, (r1, r2), sides, sd, least in arms:
            t = 1.0
            if hidden:
                at = [k / 24 for k in range(24, -1, -1) if k / 24 >= least] or [least]
                ok = hidden([along(l, u) for u in at])
                t = next((u for u, h in zip(at, ok) if h > 0.96), at[-1] if sides == 5 else 0)
                if t == 0 or (sides == 3 and (along(l, t) - l[0]).length < 1.0):      # bare all the way, or only a stub: left out
                    continue
            k = [0, 2, 4, 6, 9, 12] if sides == 5 else [0, 4, 8, 12]
            line = [along(l, j / 12 * t) for j in k]
            rad = [r1 + (r2 - r1) * j / 12 for j in k]
            if sides == 5:
                drawn += [(a, b) for a, b in zip(line, line[1:])]
                line[0] = Vector((fork.x, fork.y, line[0].z)).lerp(line[0], 0.25) - Vector((0, 0, r0 * 0.75))   # the open foot of a limb sits deep in
                rad[0] = r0 * 0.40                                                                             # the trunk: no step at the fork
            else:
                line[0] = min((a + (b - a) * max(0, min(1, (line[0] - a).dot(b - a) / (b - a).length_squared)) for a, b in drawn),
                              key=lambda q: (q - line[0]).length)
            tube(g, line, rad, sides, seed=sd)
        return g
    wood = grow()
    leaf = LEAF_SEED if LEAF_SEED is not None else s.get("leaf", 0)      # (the best of eight tries each: fewest needles)
    seed = r.random() + leaf

    def leaves(step):
        q, cards = random.Random(seed), []
        for p, d in ends:                                          # no limb or branch ends in the air
            clump(cards, q, cr, p + d.normalized() * 0.25, Vector((d.x, d.y, 0)).normalized(), s, "end")
        shade(cards, q, cr, s)
        ceiling(cards, q, cr, s, step * s.get("ceil", CEIL))
        for p, nn, li in spread(cand, step):
            clump(cards, q, cr, p - nn * 0.35, nn, s)
        return cards
    lo, hi = 0.7, 3.0                                             # as many leaves as the budget allows
    for _ in range(9):
        mid = (lo + hi) / 2
        lo, hi = (lo, mid) if 2 * len(leaves(mid)) + wood.tris() <= MAX_TRIS + 330 else (mid, hi)
    cards = leaves(hi)
    log, hidden = comb(cr, cards, random.Random(5 + leaf), (MAX_TRIS - wood.tris()) // 2)
    print(name, "needles and ears per pass:", log)
    wood = grow(hidden)                                            # drawn first in the mesh: the solid parts hide leaf cards behind them
    g = Geo()
    for c in cards:
        draw(g, cr, c)
    print(name, "washed-out share of card views (per pass): %.3f" % washed(cards, Views()))
    o = len(wood.v)
    wood.v += g.v
    wood.c += g.c
    wood.f += [[i + o for i in f] for f in g.f]
    wood.uv += g.uv
    wood.n += g.n
    return wood, len(cards), len(cr.lobes)


FAR_TOP, FAR_LOW = 0.84, 0.50                      # shade of a far tier, top and hem (matched to the near trees at 500 studs)


def build_far(name):
    """the far tree, opaque (a far tree has no SurfaceAppearance: 27,000 of them, and Roblox cuts no holes without one):
    the same trunk and limbs, and one jagged leafy hat per lobe, so the outline is still this tree with sky under it"""
    s = SHAPES[name]
    r = random.Random(s["seed"])
    cr = Crown(s, r)
    base, fork, limbs, _ = limbs_of(s, r, cr)
    g = Geo()
    tube(g, [base, fork], [s["r0"] * 1.05, s["r0"] * 0.8], 4, seed=s["seed"])
    for i, l in enumerate(limbs):
        tube(g, [l[0], l[12]], [s["r0"] * 0.55, s["r0"] * 0.2], 3, seed=i + 1)
    for li, (c, rad) in enumerate(cr.lobes):
        sp = r.choice(s["top_s"] if c.z > s["rim"] else s["low_s"])
        x0, y0, x1, y1 = ATL["sprites"][sp]["rect"]
        flame = sp.startswith("flame")                            # (flame sprays: the flowers are in the upper half)
        um, vm = (x0 + x1) / 2, 1 - (y0 + y1) / 2 + (y1 - y0) * (0.12 if flame else -0.02)
        su, sv = (x1 - x0) * 0.33, (y1 - y0) * (0.24 if flame else 0.34)
        m = 4 if li < s["rings"][0][1] and li % 3 < 2 else 3      # fewer corners on the inner lobes
        a0 = r.uniform(0, 6.28)

        tint = r.uniform(0.88, 1.08)

        def ring(n, w0, w1, z0, z1, lift, shade):
            out = []
            for k in range(n):
                a = a0 + 2 * math.pi * k / n
                w = rad * (w1 if k % 2 else w0) * r.uniform(0.94, 1.06)
                p = c + Vector((math.cos(a) * w, math.sin(a) * w, rad * r.uniform(z0, z1)))
                o = Vector((p.x - cr.c.x, p.y - cr.c.y, 0)).normalized()
                q = w / rad / 1.12
                out.append((g.add_v(p, shade * tint * r.uniform(0.9, 1.1)), (o * 0.5 + Vector((math.cos(a), math.sin(a), 0)) * 0.6 + Vector((0, 0, lift))).normalized(),
                            (um + math.cos(a) * su * q, vm + math.sin(a) * sv * q)))
            return out

        def tri(*t):
            g.face([q[0] for q in t], [q[2] for q in t], [q[1] for q in t])
        up = ring(m, 0.52, 0.66, cr.flat * 0.78, cr.flat * 1.0, 1.3, FAR_TOP)       # a rounded leafy tier, no underside
        low = ring(2 * m, 0.90, 1.12, -0.34, -0.02, 0.25, FAR_LOW)                       # (from the road a far tree is never seen from below)
        tri(up[0], up[1], up[2])
        if m == 4:
            tri(up[0], up[2], up[3])
        for k in range(m):
            u, u2 = up[k], up[(k + 1) % m]
            l0, l1, l2 = low[2 * k], low[2 * k + 1], low[(2 * k + 2) % (2 * m)]
            tri(u, l0, l1)
            tri(u, l1, u2)
            tri(u2, l1, l2)
    return g


# ------------------------------------------------------------------------------------------------ blender
_mat = {}


def leaf_material(image, solid=False):
    if (image, solid) in _mat:
        return _mat[image, solid]
    m = bpy.data.materials.new("TreeAtlas")
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    t = nt.nodes.new("ShaderNodeTexImage")
    t.image = bpy.data.images.load(os.path.join(IMP, image), check_existing=True)
    nt.links.new(t.outputs["Color"], b.inputs["Base Color"])
    if not solid:
        nt.links.new(t.outputs["Alpha"], b.inputs["Alpha"])
    b.inputs["Roughness"].default_value = 1.0
    b.inputs["Specular"].default_value = 0.0
    m.blend_method = "CLIP"
    m.shadow_method = "CLIP"
    m.alpha_threshold = 0.5
    m.use_backface_culling = True
    _mat[image, solid] = m
    return m


def to_object(name, g, solid=False):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in g.v], [], g.f)
    uvl = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        for k, l in enumerate(poly.loop_indices):
            uvl.data[l].uv = g.uv[poly.index][k]
        poly.use_smooth = True
    me.use_auto_smooth = True
    me.normals_split_custom_set([tuple(n) for f in g.n for n in f])
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    if solid:
        col = me.color_attributes.new("Col", "BYTE_COLOR", "CORNER")
        for l in me.loops:
            k = min(1.0, g.c[l.vertex_index])
            col.data[l.index].color = (k, k, k, 1)        # (the .glb carries linear values and Roblox multiplies by them as they are)
    me.materials.append(leaf_material("tree_atlas.png", solid))
    return ob


def bbox_studs(ob):
    vs = [v.co for v in ob.data.vertices]
    mn = Vector((min(v.x for v in vs), min(v.z for v in vs), min(-v.y for v in vs))) * 3
    mx = Vector((max(v.x for v in vs), max(v.z for v in vs), max(-v.y for v in vs))) * 3
    return {"size": list(mx - mn), "centre": list((mx + mn) / 2)}


def setup_render(w=1400, h=800):
    sc = bpy.context.scene
    sc.render.engine = "BLENDER_EEVEE"
    sc.eevee.use_soft_shadows = True
    sc.eevee.shadow_cascade_size = "4096"
    sc.eevee.taa_render_samples = 32
    sc.render.resolution_x, sc.render.resolution_y = w, h
    sc.view_settings.view_transform = "Standard"
    world = bpy.data.worlds.new("W")
    world.use_nodes = True
    bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs["Color"].default_value = (0.50, 0.64, 0.80, 1)
    bg.inputs["Strength"].default_value = 0.75
    sc.world = world
    sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN"))
    sun.data.energy = 4.2
    sun.data.angle = 0.03
    sun.rotation_euler = (math.radians(42), 0, math.radians(40))
    sc.collection.objects.link(sun)
    bpy.ops.mesh.primitive_plane_add(size=600)
    gm = bpy.data.materials.new("Ground")
    gm.use_nodes = True
    next(n for n in gm.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (0.20, 0.22, 0.11, 1)
    bpy.context.object.data.materials.append(gm)
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    return sc, cam


def shoot(sc, cam, pos, at, fov, path):
    cam.location = Vector(pos)
    cam.data.sensor_fit = "VERTICAL"
    cam.data.angle = math.radians(fov)
    cam.rotation_euler = (Vector(at) - Vector(pos)).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)


def main():
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    names = [n for n in SHAPES if not ONLY or n in ONLY[0]]
    info, near, far = {}, {}, {}
    for n in names:
        g, cards, nc = build(n)
        near[n] = to_object(n, g)
        info[n] = dict(tris=g.tris(), cards=cards, lobes=nc, **bbox_studs(near[n]))
        g = build_far(n)
        far[n] = to_object(n + "_Far", g, True)
        info[n + "_Far"] = dict(tris=g.tris(), cards=0, **bbox_studs(far[n]))
    for k, v in info.items():
        print("%-11s tris %5d cards %4d  size %s" % (k, v["tris"], v["cards"], [round(x, 1) for x in v["size"]]))
    if not ONLY:
        json.dump(info, open(os.path.join(IMP, "broadleaf.json"), "w"), indent=1)
        for ob in bpy.data.objects:
            ob.select_set(True)
        bpy.ops.export_scene.gltf(filepath=os.path.join(IMP, "broadleaf.glb"), use_selection=True, export_format="GLB",
                                  export_yup=True, export_image_format="NONE", export_normals=True, export_apply=False)
    if "render" in ARGS:
        sc, cam = setup_render()
        x = 0
        for i, n in enumerate(names):
            near[n].location = (i * 20, 0, 0)
            far[n].location = (i * 20, 200, 0)
        L = (len(names) - 1) * 20
        shoot(sc, cam, (L / 2, -46 if L else -30, 2.2), (L / 2, 0, 6.0), 32 if L else 34, os.path.join(OUTR, "r_row.png"))
        shoot(sc, cam, (-14, -16, 1.8), (0 if not L else 8, 0, 6.5), 60, os.path.join(OUTR, "r_street.png"))
        shoot(sc, cam, (L / 2, -50, 38), (L / 2, 0, 6.0), 34, os.path.join(OUTR, "r_above.png"))
        shoot(sc, cam, (2.5, -7.0, 1.6), (0, 0, 7.5), 70, os.path.join(OUTR, "r_under.png"))
        for n in names:                                           # the driver's view 40 studs from a tree
            x = near[n].location.x
            shoot(sc, cam, (x, -13.3, 2.0), (x, 0, 6.0), 70, os.path.join(OUTR, "r40_%s.png" % n))
        shoot(sc, cam, (L / 2, 200 - 46, 2.2), (L / 2, 200, 6.0), 32, os.path.join(OUTR, "r_far.png"))
        for view, turn in (("front", 0), ("back", 180), ("side", 90), ("34", 45)) if "views" in ARGS else ():     # model_gate's pictures
            for n in names:
                near[n].rotation_euler.z = math.radians(turn)
            shoot(sc, cam, (L / 2, -46 if L else -30, 2.2), (L / 2, 0, 6.0), 32 if L else 34, os.path.join(IMP, "trees_%s.png" % view))


if __name__ == "__main__":
    main()
