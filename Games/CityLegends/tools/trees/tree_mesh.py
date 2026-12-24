"""City Legends broadleaf trees v2 (24 Dec 2026, owner: "These trees look so low quality" + "max realism and not lag").

"C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b --factory-startup --python tools/trees/tree_mesh.py -- [render [views]] [only=RainA]

Real tree plan: trunk with a root flare -> limbs that arch out of a low fork -> branches -> leaf clumps that sit on an
umbrella (or round) crown with air between them. Each clump = leaf sprays (tools/trees/tree_atlas.py) on two-winged cards:
the wings are folded forwards, so a card is never seen edge-on as a streak and only ragged leaf tips make the outline;
its shape is cut to the leaves (little see-through area = little overdraw). Under the leaf masses lies a layer of sprays that look down (the shaded ceiling
seen from the pavement). The mesh is single-sided; leaf normals = the way the leaf looks + outwards from the crown.
Writes imports/trees/broadleaf.glb (metres, origin = trunk foot): <shape> (near) and <shape>_Far for every shape in SHAPES, and
imports/trees/broadleaf.json (size / centre in studs, Roblox axes X, Y up, Z = -Blender Y; triangles).
"""
import json
import math
import os
import random
import sys

import bpy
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
    "RainA": dict(seed=11, rx=9.0, ry=8.6, top=12.8, rim=6.2, power=2.4, lobe=(2.9, 3.6), rings=((0.70, 9), (0.33, 5), (0.0, 1)),
                  fork=2.9, limbs=5, r0=0.60, lean=(0.1, -0.1), top_s=("rainA", "rainB"), low_s=("rainC", "rainB"),
                  edge_s=("tip", "rainA", "rainB"), size=(2.7, 3.7), step=1.08),
    # two-headed, leaning, one side lower
    "RainB": dict(seed=29, rx=8.7, ry=7.2, top=13.4, rim=6.0, power=1.9, lobe=(2.6, 3.7), rings=((0.70, 8), (0.36, 4)),
                  fork=2.3, limbs=4, r0=0.54, lean=(0.9, 0.3), top_s=("rainB", "rainA"), low_s=("rainC", "rainA"),
                  edge_s=("tip", "rainB", "rainA"), size=(2.7, 3.7), step=1.08, tilt=0.16),
    # the slim dark roadside tree of Kabar Aye (mango / mahogany type): taller than wide
    "Shade": dict(seed=7, rx=5.3, ry=5.0, top=12.9, rim=5.6, power=2.2, lobe=(2.3, 2.9), rings=((0.62, 6), (0.56, 5), (0.26, 3)),
                  fork=3.4, limbs=4, r0=0.33, lean=(0.35, 0.1), top_s=("broad", "broad", "broadB"), low_s=("broad", "broadB"), edge_s=("broadB",),
                  size=(2.2, 3.0), step=0.98, drop=(2.9, 0.8, 0), flat=0.66),
    # flame trees: low fork, long flat arms, flowers on the top of the crown
    "FlameA": dict(seed=19, rx=7.8, ry=7.4, top=9.8, rim=5.3, power=2.2, lobe=(2.5, 3.2), rings=((0.70, 8), (0.34, 4)),
                   fork=2.1, limbs=5, r0=0.46, lean=(-0.2, 0.2), top_s=("flameA", "flameA", "flameB"), low_s=("flameB", "rainC", "flameA"),
                   edge_s=("flameA", "flameA", "tip"), size=(2.3, 3.1), step=0.93),
    "FlameB": dict(seed=43, rx=7.2, ry=6.2, top=10.4, rim=5.4, power=1.8, lobe=(2.3, 3.2), rings=((0.70, 7), (0.32, 3)),
                   fork=2.5, limbs=4, r0=0.42, lean=(0.7, -0.2), top_s=("flameB", "flameA", "flameB"), low_s=("flameB", "rainC", "rainB"),
                   edge_s=("flameB", "flameA", "tip"), size=(2.3, 3.1), step=0.92, tilt=-0.14),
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


BU0, BV0, BU1, BV1 = ATL["bark"][0], 1 - ATL["bark"][3], ATL["bark"][2], 1 - ATL["bark"][1]


def tube(g, pts, radii, sides, seed=0, flare=0.0, r=None):
    """bark tube; the bark strip runs along the branch (U, 1024 px = 5.5 m) and wraps twice round a thick trunk"""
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
        u0, u1 = u_off + dist[i] / 5.5, u_off + dist[i + 1] / 5.5
        for k in range(sides):
            k2 = (k + 1) % sides
            v0 = (k / sides * wraps) % 1                          # (the strip tiles top-bottom)
            v1 = v0 + wraps / sides
            v0, v1 = BV0 + (BV1 - BV0) * v0, BV0 + (BV1 - BV0) * v1
            a, b, c, d = rings[i][k], rings[i][k2], rings[i + 1][k2], rings[i + 1][k]
            g.face([a[0], b[0], c[0], d[0]], [(u0, v0), (u0, v1), (u1, v1), (u1, v0)], [a[1], b[1], c[1], d[1]])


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


def leaf_points(cr, r, step):
    """points spread evenly over the outside of the joined lobes: (point, outward normal, lobe index)"""
    cand = []
    for li, (c, rad) in enumerate(cr.lobes):
        for _ in range(420):
            zz = r.uniform(-0.42, 1.0)
            az = r.uniform(0, 6.283)
            rr = math.sqrt(1 - zz * zz)
            u = Vector((rr * math.cos(az), rr * math.sin(az), zz))
            p = c + Vector((u.x * rad, u.y * rad, u.z * rad * cr.flat))
            if any(lj != li and Vector((p.x - d.x, p.y - d.y, (p.z - d.z) / cr.flat)).length < q * 0.86 for lj, (d, q) in enumerate(cr.lobes)):
                continue
            n = Vector((u.x / rad, u.y / rad, u.z / (rad * cr.flat))).normalized()
            cand.append((p, n, li))
    r.shuffle(cand)
    keep = []
    for p, n, li in cand:
        if all(((p.x - q.x) ** 2 + (p.y - q.y) ** 2 + ((p.z - q.z) * 1.45) ** 2) > step * step for q, _, _ in keep):
            keep.append((p, n, li))
    return keep


def wing_card(g, sprite, p, face, up, width, fold, ncen, cr, mirror, droop=0.0, look="out", back=False):
    """one spray on a two-winged card. p = the middle of the card; face = the way it looks; up = the way the spray grows
    (its stalk end is the other one: keep that inside the crown); fold = how far each wing is swept FORWARD, towards face:
    then the straight middle edge lies inside the crown and only ragged leaf tips make the outline"""
    sp = ATL["sprites"][sprite]
    x0, y0, x1, y1 = sp["rect"]
    height = width / sp["aspect"]
    o = sp["outline"]
    up = up.normalized()
    face = (face - up * face.dot(up)).normalized()
    side = up.cross(face)

    def vert(hx, vy):                                             # hx -1..1 across, vy = cell row (down)
        sweep = abs(hx) * width / 2 * math.sin(fold)
        q = p + side * (hx * width / 2 * math.cos(fold)) + face * (sweep - width * 0.10) + up * ((0.5 - vy) * height)
        q.z -= droop * abs(hx) ** 2 * width / 2
        cu = hx if not mirror else -hx
        return q, (x0 + (x1 - x0) * (cu * 0.5 + 0.5), 1 - (y0 + (y1 - y0) * vy))

    # The mesh is single-sided (DoubleSided off): a leaf whose normal points away from the view, or square to it, washes
    # out white in Roblox (stage test, 24 Dec), and DoubleSided turns bent normals the wrong way on a card's back. So
    # every visible side has its own faces, and its normal = the way that side looks + outwards from the crown + a bit up
    def nrm(q, wing):
        a = Vector((q.x - cr.c.x, q.y - cr.c.y, 0))
        a = a.normalized() if a.length > 0.2 else Vector((0, 0, 0))
        if look == "under":
            return (a * 0.45 + wing * 0.80).normalized()
        c = q - ncen
        c = Vector((c.x, c.y, 0))
        c = c.normalized() if c.length > 0.2 else Vector((0, 0, 0))
        h = max(0.0, min(1.0, (q.z - cr.s["rim"]) / (cr.s["top"] - cr.s["rim"])))
        want = (c * 0.30 + a * 0.50 + Vector((0, 0, 0.20 + 0.40 * h))).normalized()
        return (wing * 0.75 + want * 1.25 * max(0.12, wing.dot(want))).normalized()     # (bends only as far as it is seen)

    le, ri = (o["l"], o["r"]) if not mirror else (o["r"], o["l"])
    mt, mb = vert(0, o["mid"][0]), vert(0, o["mid"][1])
    lt, lb = vert(-1, le[0]), vert(-1, le[1])
    rt, rb = vert(1, ri[0]), vert(1, ri[1])
    ids = {k: g.add_v(q[0]) for k, q in (("mt", mt), ("mb", mb), ("lt", lt), ("lb", lb), ("rt", rt), ("rb", rb))}
    at = dict(mt=mt, mb=mb, lt=lt, lb=lb, rt=rt, rb=rb)
    for ring in (("lb", "mb", "mt", "lt"), ("mb", "rb", "rt", "mt")):
        w = (at[ring[1]][0] - at[ring[0]][0]).cross(at[ring[3]][0] - at[ring[0]][0]).normalized()
        g.face([ids[k] for k in ring], [at[k][1] for k in ring], [nrm(at[k][0], w) for k in ring])
        if back:
            b = ring[::-1]
            g.face([g.add_v(at[k][0]) for k in b], [at[k][1] for k in b], [nrm(at[k][0], -w) for k in b])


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
        start = fork + Vector((math.cos(az), math.sin(az), 0)) * s["r0"] * 0.25 + Vector((0, 0, r.uniform(-0.35, 0.05)))
        mid = start.lerp(end, r.uniform(0.40, 0.52)) + Vector((0, 0, r.uniform(0.1, 1.0)))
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


# radians each wing is swept forward. Small: with a sharp fold the far wing turns its (undrawn) back to the view and the
# fold line shows as a straight cut, and seen from the road the two wings make a "^" (stage pictures at 40 studs, 24 Dec)
FOLD = (0.10, 0.30)


def build(name):
    s = SHAPES[name]
    r = random.Random(s["seed"])
    cr = Crown(s, r)
    base, fork, limbs, twigs = limbs_of(s, r, cr)
    pts = leaf_points(cr, r, s["step"])
    g = Geo()
    r0 = s["r0"]
    # wood first, then the leaves: the solid parts are drawn first and hide leaf cards behind them
    tr = bez(base, Vector((fork.x * 0.2, fork.y * 0.2, fork.z * 0.55)), fork, 5)
    tr.insert(1, tr[0].lerp(tr[1], 0.45))
    tube(g, tr, [r0 * k for k in (1.12, 0.93, 0.82, 0.76, 0.74, 0.74, 0.70)], 8, seed=s["seed"], flare=0.55)
    for i, l in enumerate(limbs):
        k = [0, 3, 6, 9, 12]
        tube(g, [l[j] for j in k], [r0 * 0.54 * (1 - 0.88 * j / 12) for j in k], 5, seed=i + 1)
    for i, (a, p, d) in enumerate(twigs):
        m = a.lerp(p, 0.5) + Vector((r.uniform(-0.3, 0.3), r.uniform(-0.3, 0.3), 0.3))
        tube(g, bez(a, m, p, 2), [0.13, 0.085, 0.04], 4, seed=i)
        # two forks off every branch end
        for sgn in (-1, 1):
            e = p + Vector((r.uniform(0.8, 1.5) * sgn, r.uniform(-1.3, 1.3), r.uniform(0.2, 0.7)))
            tube(g, [m.lerp(p, 0.5), e], [0.06, 0.025], 3, seed=i)
    cards = 0
    Z = Vector((0, 0, 1))
    for li, (c, rad) in enumerate(cr.lobes):                      # the shaded leaf layer inside every lobe, seen from below
        a0 = r.uniform(0, 6.28)
        for k in range(3):
            a = a0 + k * 2.1 + r.uniform(-0.3, 0.3)
            out = Vector((math.cos(a), math.sin(a), 0))
            w = rad * r.uniform(0.95, 1.15)
            wing_card(g, r.choice(s["low_s"]), c + out * (rad * 0.30) + Z * (rad * cr.flat * r.uniform(-0.15, 0.30)),
                      -Z + out * r.uniform(0.35, 0.8), out + Z * r.uniform(-0.1, 0.3), w, r.uniform(0.04, 0.16), None, cr, r.random() < 0.5, look="under")
            cards += 1
    for p, n, li in pts:
        c, rad = cr.lobes[li]
        ncen = c - Vector((0, 0, rad * 0.35))
        flat = Vector((n.x, n.y, 0))
        flat = flat.normalized() if flat.length > 0.25 else Vector((math.cos(li * 2.4 + cards), math.sin(li * 2.4 + cards), 0))
        tang = Vector((-flat.y, flat.x, 0)) * r.choice((-1, 1))
        away = Vector((p.x - cr.c.x, p.y - cr.c.y, 0))
        away = away.normalized() if away.length > 0.1 else flat
        k = r.uniform(*s["size"])
        turn = r.uniform(-0.6, 0.6)
        look = "out"
        out = (flat * math.cos(turn) + tang * math.sin(turn)).normalized()
        if n.z < -0.10:                                           # the ceiling: lies outwards, seen from below
            sp = r.choice(s["low_s"])
            up, face = out + Z * r.uniform(-0.10, 0.25), -Z + out * r.uniform(0.5, 1.0)
            look = "under"
        elif n.z < 0.45 and r.random() < 0.40:                    # side on: the outline stays leafy from every side
            sp = r.choice(s["edge_s"])
            up, face = Z * 0.75 + away * r.uniform(0.35, 0.8), tang
            look = "side"
        else:
            sp = r.choice(s["top_s"] if n.z > 0.05 else s["low_s"])
            back = r.uniform(0.9, 2.2) if n.z > 0.55 and r.random() < 0.55 else 0.75      # part of the roof lies back: it
            up, face = Z + out * (r.uniform(0.15, 0.55) - back * max(0, n.z)), out + Z * 0.3   # is seen from above too
        wing_card(g, sp, p - n * r.uniform(0.0, 0.35), face, up, k, r.uniform(*FOLD), ncen, cr, r.random() < 0.5,
                  droop=r.uniform(0.0, 0.10), look=look, back=look == "side")
        cards += 1
    return g, cards, len(cr.lobes)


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
