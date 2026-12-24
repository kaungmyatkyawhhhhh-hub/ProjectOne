"""City Legends broadleaf trees v2 (24 Dec 2026, owner: "These trees look so low quality" + "max realism and not lag").

"C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b --factory-startup --python tools/trees/tree_mesh.py -- [render] [only=RainA]

Real tree plan: trunk with a root flare -> limbs that arch out of a low fork -> branches -> leaf clumps that sit on an
umbrella (or round) crown with air between them. Each clump = leaf sprays (tools/trees/tree_atlas.py) on two-winged cards:
the wings are folded about 65 degrees, so a card is never seen edge-on as a streak, and its outline is cut to the leaves
(little see-through area = little overdraw). Under every clump lies one small dark leafy tier (opaque). Leaf normals follow
the clump and the crown, so the tree is lit as one round mass.
Writes imports/trees/broadleaf.glb (metres, origin = trunk foot): <shape>, <shape>_Mid for every shape in SHAPES, and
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
# flatter top); lobe = size of the leaf masses the crown is made of; rings = lobes per ring from the rim inwards
SHAPES = {
    # the wide rain tree umbrella
    "RainA": dict(seed=11, rx=9.0, ry=8.6, top=12.8, rim=6.2, power=2.4, lobe=(2.9, 3.6), rings=((0.70, 9), (0.33, 5), (0.0, 1)),
                  fork=2.9, limbs=5, r0=0.60, lean=(0.1, -0.1), top_s=("rainA", "rainB"), low_s=("rainC", "rainB"),
                  edge_s=("tip", "rainA", "rainB"), size=(2.7, 3.7), step=1.16),
    # two-headed, leaning, one side lower
    "RainB": dict(seed=29, rx=8.7, ry=7.2, top=13.4, rim=6.0, power=1.9, lobe=(2.6, 3.7), rings=((0.70, 8), (0.36, 4)),
                  fork=2.3, limbs=4, r0=0.54, lean=(0.9, 0.3), top_s=("rainB", "rainA"), low_s=("rainC", "rainA"),
                  edge_s=("tip", "rainB", "rainA"), size=(2.7, 3.7), step=1.16, tilt=0.16),
    # the slim dark roadside tree of Kabar Aye (mango / mahogany type): taller than wide
    "Shade": dict(seed=7, rx=5.4, ry=5.1, top=13.6, rim=5.6, power=2.2, lobe=(2.2, 2.9), rings=((0.60, 6), (0.45, 5), (0.0, 1)),
                  fork=3.6, limbs=4, r0=0.33, lean=(0.35, 0.1), top_s=("broad",), low_s=("broad",), edge_s=("broad",),
                  size=(2.2, 3.0), step=1.02, drop=(0, 2.6, 0)),
    # flame trees: low fork, long flat arms, flowers on the top of the crown
    "FlameA": dict(seed=19, rx=7.8, ry=7.4, top=9.8, rim=5.3, power=2.2, lobe=(2.5, 3.2), rings=((0.70, 8), (0.34, 4)),
                   fork=2.1, limbs=5, r0=0.46, lean=(-0.2, 0.2), top_s=("flameA", "flameA", "flameB"), low_s=("rainC", "rainB"),
                   edge_s=("flameB", "tip", "flameA"), size=(2.7, 3.6), step=1.15),
    "FlameB": dict(seed=43, rx=7.2, ry=6.2, top=10.4, rim=5.4, power=1.8, lobe=(2.3, 3.2), rings=((0.70, 7), (0.32, 3)),
                   fork=2.5, limbs=4, r0=0.42, lean=(0.7, -0.2), top_s=("flameB", "flameA", "rainA"), low_s=("rainB", "rainC"),
                   edge_s=("flameB", "tip"), size=(2.7, 3.6), step=1.15, tilt=-0.14),
}
FLAT = 0.52                                  # lobes are wider than tall


class Geo:
    def __init__(self):
        self.v, self.f, self.uv, self.n = [], [], [], []

    def add_v(self, p):
        self.v.append(Vector(p))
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
        for i, (q, n) in enumerate(s["rings"]):
            a0 = r.uniform(0, 6.28)
            for k in range(n):
                az = a0 + 2 * math.pi * (k + r.uniform(-0.2, 0.2)) / n
                qq = q * r.uniform(0.88, 1.10)
                x, y = self.c.x + math.cos(az) * s["rx"] * qq, self.c.y + math.sin(az) * s["ry"] * qq
                rad = r.uniform(*s["lobe"])
                z = self.z(x, y) - rad * FLAT - (s.get("drop", (0, 0, 0))[i]) + r.uniform(-0.55, 0.45)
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
            p = c + Vector((u.x * rad, u.y * rad, u.z * rad * FLAT))
            if any(lj != li and Vector((p.x - d.x, p.y - d.y, (p.z - d.z) / FLAT)).length < q * 0.86 for lj, (d, q) in enumerate(cr.lobes)):
                continue
            n = Vector((u.x / rad, u.y / rad, u.z / (rad * FLAT))).normalized()
            cand.append((p, n, li))
    r.shuffle(cand)
    keep = []
    for p, n, li in cand:
        if all(((p.x - q.x) ** 2 + (p.y - q.y) ** 2 + ((p.z - q.z) * 1.45) ** 2) > step * step for q, _, _ in keep):
            keep.append((p, n, li))
    return keep


def wing_card(g, sprite, p, face, up, width, fold, ncen, cr, mirror, droop=0.0, look="out"):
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
        q = p + side * (hx * width / 2 * math.cos(fold)) + face * (sweep - width * 0.22) + up * ((0.5 - vy) * height)
        q.z -= droop * abs(hx) ** 2 * width / 2
        cu = hx if not mirror else -hx
        return q, (x0 + (x1 - x0) * (cu * 0.5 + 0.5), 1 - (y0 + (y1 - y0) * vy))

    # Roblox turns the normal round on a card's back, and a sunlit leaf whose normal is square to the view washes out
    # white (stage test, 24 Dec): so the normal always keeps a good part of the way the card looks, never straight up
    def nrm(q):
        a = Vector((q.x - cr.c.x, q.y - cr.c.y, 0))
        a = a.normalized() if a.length > 0.2 else Vector((0, 0, 0))
        fh = Vector((face.x, face.y, 0))
        if look == "under":
            return (a * 0.45 + face * 0.75).normalized()
        if look == "side":
            return (fh * 0.80 + a * 0.45 + Vector((0, 0, 0.15))).normalized()
        c = q - ncen
        c = Vector((c.x, c.y, 0))
        c = c.normalized() if c.length > 0.2 else Vector((0, 0, 0))
        lift = 0.40 + 0.35 * max(0.0, min(1.0, (q.z - cr.s["rim"]) / (cr.s["top"] - cr.s["rim"])))
        return (fh.normalized() * 0.62 + c * 0.30 + a * 0.25 + Vector((0, 0, lift))).normalized()

    le, ri = (o["l"], o["r"]) if not mirror else (o["r"], o["l"])
    mt, mb = vert(0, o["mid"][0]), vert(0, o["mid"][1])
    lt, lb = vert(-1, le[0]), vert(-1, le[1])
    rt, rb = vert(1, ri[0]), vert(1, ri[1])
    i_mt, i_mb = g.add_v(mt[0]), g.add_v(mb[0])
    i_lt, i_lb, i_rt, i_rb = (g.add_v(q[0]) for q in (lt, lb, rt, rb))
    # wound so the front (seen from where the card faces) is the front face
    g.face([i_lb, i_mb, i_mt, i_lt], [lb[1], mb[1], mt[1], lt[1]], [nrm(q[0]) for q in (lb, mb, mt, lt)])
    g.face([i_mb, i_rb, i_rt, i_mt], [mb[1], rb[1], rt[1], mt[1]], [nrm(q[0]) for q in (mb, rb, rt, mt)])


def tier(g, c, rad, r, cr, sides=6):
    """the dark leafy tier inside a clump: a low hexagonal hat, opaque"""
    u0, v0, u1, v1 = ATL["dense"]
    v0, v1 = 1 - v1, 1 - v0
    a0 = r.uniform(0, 6.28)
    top = g.add_v(c + Vector((0, 0, rad * 0.34)))
    off = r.uniform(0, 0.25)
    ring = []
    for k in range(sides):
        a = a0 + 2 * math.pi * k / sides
        w = rad * r.uniform(0.82, 1.12)
        ring.append((g.add_v(c + Vector((math.cos(a) * w, math.sin(a) * w, -rad * r.uniform(0.02, 0.22)))), a))
    su, sv = (u1 - u0), (v1 - v0)

    def uv(a, q):
        return (u0 + su * (0.30 + off + 0.28 * q * math.cos(a)), v0 + sv * (0.5 + 0.48 * q * math.sin(a)))
    for k in range(sides):
        a, b = ring[k], ring[(k + 1) % sides]
        na = Vector((math.cos(a[1]) * 0.6, math.sin(a[1]) * 0.6, 0.8)).normalized()
        nb = Vector((math.cos(b[1]) * 0.6, math.sin(b[1]) * 0.6, 0.8)).normalized()
        g.face([top, a[0], b[0]], [uv(0, 0), uv(a[1], 1), uv(b[1], 1)], [Vector((0, 0, 1)), na, nb])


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
        end = cr.lobes[best][0] - Vector((0, 0, cr.lobes[best][1] * FLAT * 0.25))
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
        twigs.append((best[1], c - Vector((0, 0, rad * FLAT * 0.3)), best[0]))
    return base, fork, limbs, twigs


def build(name, mid=False):
    s = SHAPES[name]
    r = random.Random(s["seed"])
    cr = Crown(s, r)
    base, fork, limbs, twigs = limbs_of(s, r, cr)
    pts = leaf_points(cr, r, s["step"] * (1.75 if mid else 1.0))
    g = Geo()
    r0 = s["r0"]
    # wood first, then the dark tiers, then the leaves: the solid parts are drawn first and hide leaf cards behind them
    tr = bez(base, Vector((fork.x * 0.2, fork.y * 0.2, fork.z * 0.55)), fork, 5 if not mid else 2)
    if not mid:
        tr.insert(1, tr[0].lerp(tr[1], 0.45))
        tube(g, tr, [r0 * k for k in (1.12, 0.93, 0.82, 0.76, 0.74, 0.74, 0.70)], 8, seed=s["seed"], flare=0.55)
    else:
        tube(g, tr, [r0 * 1.2, r0 * 0.78, r0 * 0.7], 5, seed=s["seed"])
    for i, l in enumerate(limbs):
        k = [0, 2, 4, 6, 9, 12] if not mid else [0, 6, 12]
        tube(g, [l[j] for j in k], [r0 * 0.54 * (1 - 0.74 * j / 12) for j in k], 5 if not mid else 3, seed=i + 1)
    if not mid:
        for i, (a, p, d) in enumerate(twigs):
            m = a.lerp(p, 0.5) + Vector((r.uniform(-0.3, 0.3), r.uniform(-0.3, 0.3), 0.3))
            tube(g, bez(a, m, p, 3), [0.13, 0.10, 0.075, 0.04], 4, seed=i)
            # two forks off every branch end
            for sgn in (-1, 1):
                e = p + Vector((r.uniform(0.8, 1.5) * sgn, r.uniform(-1.3, 1.3), r.uniform(0.2, 0.7)))
                tube(g, [m.lerp(p, 0.5), e], [0.06, 0.025], 3, seed=i)
    cards = 0
    Z = Vector((0, 0, 1))
    for li, (c, rad) in enumerate(cr.lobes):                      # the shaded leaf layer inside every lobe, seen from below
        a0 = r.uniform(0, 6.28)
        for k in range(3 if not mid else 1):
            a = a0 + k * 2.1 + r.uniform(-0.3, 0.3)
            out = Vector((math.cos(a), math.sin(a), 0))
            w = rad * r.uniform(0.95, 1.15) * (1.0 if not mid else 1.5)
            wing_card(g, r.choice(s["low_s"]), c + out * (rad * 0.30 if not mid else 0) + Z * (rad * FLAT * r.uniform(-0.15, 0.30)),
                      -Z + out * 0.3, out + Z * r.uniform(-0.1, 0.3), w, r.uniform(0.2, 0.4), None, cr, r.random() < 0.5, look="under")
            cards += 1
    for p, n, li in pts:
        c, rad = cr.lobes[li]
        ncen = c - Vector((0, 0, rad * 0.35))
        flat = Vector((n.x, n.y, 0))
        flat = flat.normalized() if flat.length > 0.25 else Vector((math.cos(li * 2.4 + cards), math.sin(li * 2.4 + cards), 0))
        tang = Vector((-flat.y, flat.x, 0)) * r.choice((-1, 1))
        away = Vector((p.x - cr.c.x, p.y - cr.c.y, 0))
        away = away.normalized() if away.length > 0.1 else flat
        k = r.uniform(*s["size"]) * (1.32 if mid else 1.0)
        turn = r.uniform(-0.7, 0.7)
        look = "out"
        out = (flat * math.cos(turn) + tang * math.sin(turn)).normalized()
        if n.z < -0.10:                                           # the ceiling: lies outwards, seen from below
            sp = r.choice(s["low_s"])
            up, face = out + Z * r.uniform(-0.10, 0.25), -Z + out * 0.4
            look = "under"
        elif n.z < 0.45 and r.random() < 0.40:                    # side on: the outline stays leafy from every side
            sp = r.choice(s["edge_s"])
            up, face = Z * 0.75 + away * r.uniform(0.35, 0.8), tang
            look = "side"
        else:
            sp = r.choice(s["top_s"] if n.z > 0.05 else s["low_s"])
            up, face = Z + out * (r.uniform(0.15, 0.55) - 0.75 * max(0, n.z)), out + Z * 0.3
        wing_card(g, sp, p - n * r.uniform(0.0, 0.35), face, up, k, r.uniform(0.38, 0.66), ncen, cr, r.random() < 0.5,
                  droop=r.uniform(0.0, 0.18), look=look)
        cards += 1
    return g, cards, len(cr.lobes)


# ------------------------------------------------------------------------------------------------ blender
_mat = {}


def leaf_material(image):
    if image in _mat:
        return _mat[image]
    m = bpy.data.materials.new("TreeAtlas")
    m.use_nodes = True
    nt = m.node_tree
    b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    t = nt.nodes.new("ShaderNodeTexImage")
    t.image = bpy.data.images.load(os.path.join(IMP, image), check_existing=True)
    nt.links.new(t.outputs["Color"], b.inputs["Base Color"])
    nt.links.new(t.outputs["Alpha"], b.inputs["Alpha"])
    b.inputs["Roughness"].default_value = 1.0
    b.inputs["Specular"].default_value = 0.0
    m.blend_method = "CLIP"
    m.shadow_method = "CLIP"
    m.alpha_threshold = 0.5
    m.use_backface_culling = False
    _mat[image] = m
    return m


def to_object(name, g, image="tree_atlas.png"):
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
    me.materials.append(leaf_material(image))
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
    info, near, midd = {}, {}, {}
    for n in names:
        g, cards, nc = build(n)
        near[n] = to_object(n, g)
        info[n] = dict(tris=g.tris(), cards=cards, clumps=nc, **bbox_studs(near[n]))
        g, cards, nc = build(n, True)
        midd[n] = to_object(n + "_Mid", g)
        info[n + "_Mid"] = dict(tris=g.tris(), cards=cards, **bbox_studs(midd[n]))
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
            midd[n].location = (i * 20, 200, 0)
        L = (len(names) - 1) * 20
        shoot(sc, cam, (L / 2, -46 if L else -30, 2.2), (L / 2, 0, 6.0), 32 if L else 34, os.path.join(OUTR, "r_row.png"))
        shoot(sc, cam, (-14, -16, 1.8), (0 if not L else 8, 0, 6.5), 60, os.path.join(OUTR, "r_street.png"))
        shoot(sc, cam, (2.5, -7.0, 1.6), (0, 0, 7.5), 70, os.path.join(OUTR, "r_under.png"))
        shoot(sc, cam, (L / 2, 200 - 46, 2.2), (L / 2, 200, 6.0), 32, os.path.join(OUTR, "r_mid.png"))


main()
