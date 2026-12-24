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

# crown: rx, ry half widths; top / rim heights; pow = dome shape (higher = flatter top); gap = clump spacing
SHAPES = {
    # the wide rain tree umbrella
    "RainA": dict(seed=11, rx=9.0, ry=8.6, top=12.6, rim=6.6, power=2.3, gap=2.75, clump=1.75, fork=2.9, limbs=5, r0=0.60,
                  lean=(0.1, -0.1), top_s=("rainA", "rainB"), low_s=("rainC", "rainB"), edge_s=("tip", "rainA"), size=(2.9, 3.6)),
    # two-headed, leaning, one side lower
    "RainB": dict(seed=29, rx=8.8, ry=7.4, top=13.4, rim=6.2, power=1.8, gap=2.8, clump=1.75, fork=2.3, limbs=4, r0=0.54,
                  lean=(0.9, 0.3), top_s=("rainB", "rainA"), low_s=("rainC", "rainA"), edge_s=("tip", "rainB"), size=(2.9, 3.6),
                  notch=(2.1, 0.9), tilt=0.16),
    # the slim dark roadside tree of Kabar Aye (mango / mahogany type): round, taller than wide
    "Shade": dict(seed=7, rx=5.6, ry=5.3, top=13.2, rim=5.4, power=2.0, gap=2.45, clump=1.6, fork=3.6, limbs=4, r0=0.33,
                  lean=(0.35, 0.1), top_s=("broad", "broad"), low_s=("broad", "broad"), edge_s=("broad",), size=(2.5, 3.1), deep=1),
    # flame trees: low fork, long flat arms, flowers on the top of the crown
    "FlameA": dict(seed=19, rx=7.6, ry=7.2, top=9.6, rim=5.4, power=2.0, gap=2.65, clump=1.7, fork=2.1, limbs=5, r0=0.46,
                   lean=(-0.2, 0.2), top_s=("flameA", "flameA", "flameB"), low_s=("flameB", "rainB"), edge_s=("flameA", "tip"), size=(2.8, 3.5)),
    "FlameB": dict(seed=43, rx=7.0, ry=6.2, top=10.4, rim=5.6, power=1.7, gap=2.65, clump=1.7, fork=2.5, limbs=4, r0=0.42,
                   lean=(0.7, -0.2), top_s=("flameB", "flameA", "rainA"), low_s=("rainB", "rainC"), edge_s=("flameB", "tip"), size=(2.8, 3.5),
                   notch=(0.6, 0.8), tilt=-0.14),
}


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
    wraps = 2 if radii[0] > 0.25 else 1
    u_off = (seed * 0.37) % 1
    for i in range(len(pts) - 1):
        u0, u1 = u_off + dist[i] / 5.5, u_off + dist[i + 1] / 5.5
        for k in range(sides):
            k2 = (k + 1) % sides
            t0, t1 = k / sides * wraps, (k + 1) / sides * wraps   # mirrored wrap: 0..1..0
            v0 = 1 - abs(1 - t0) if wraps == 2 else 1 - abs(1 - 2 * t0)
            v1 = 1 - abs(1 - t1) if wraps == 2 else 1 - abs(1 - 2 * t1)
            v0, v1 = BV0 + (BV1 - BV0) * v0, BV0 + (BV1 - BV0) * v1
            a, b, c, d = rings[i][k], rings[i][k2], rings[i + 1][k2], rings[i + 1][k]
            g.face([a[0], b[0], c[0], d[0]], [(u0, v0), (u0, v1), (u1, v1), (u1, v0)], [a[1], b[1], c[1], d[1]])


class Crown:
    def __init__(self, s):
        self.s = s
        self.c = Vector((s["lean"][0], s["lean"][1], s["rim"] - 0.4))

    def z(self, x, y):
        """the dome's height over (x, y)"""
        s = self.s
        q = min(1.0, math.hypot((x - self.c.x) / s["rx"], (y - self.c.y) / s["ry"]))
        z = s["top"] - (s["top"] - s["rim"]) * q ** s["power"]
        z += s.get("tilt", 0) * (x - self.c.x)
        if "notch" in s:                                          # a valley between two heads
            az, dep = s["notch"]
            off = abs((x - self.c.x) * math.cos(az) + (y - self.c.y) * math.sin(az))
            z -= dep * 1.6 * math.exp(-(off / 1.5) ** 2) * (1 - q * 0.6)
        return z


def clumps_of(s, r):
    """clump centres on the dome: a relaxed scatter with gaps, a full ring at the rim, and (deep) a lower shell"""
    cr = Crown(s)
    pts = []

    def ok(p, gap):
        return all((p - q[0]).length > gap for q in pts)

    n_rim = int(2 * math.pi * (s["rx"] + s["ry"]) / 2 / (s["gap"] * 1.12))
    a0 = r.uniform(0, 6.28)
    for i in range(n_rim):
        az = a0 + 2 * math.pi * (i + r.uniform(-0.22, 0.22)) / n_rim
        q = r.uniform(0.80, 1.0)
        x, y = cr.c.x + math.cos(az) * s["rx"] * q, cr.c.y + math.sin(az) * s["ry"] * q
        pts.append((Vector((x, y, cr.z(x, y) + r.uniform(-0.5, 0.35))), "edge"))
    for _ in range(3000):
        az, q = r.uniform(0, 6.283), math.sqrt(r.random()) * 0.86
        x, y = cr.c.x + math.cos(az) * s["rx"] * q, cr.c.y + math.sin(az) * s["ry"] * q
        p = Vector((x, y, cr.z(x, y) + r.uniform(-0.45, 0.30)))
        if ok(p, s["gap"]):
            pts.append((p, "top"))
    if s.get("deep"):                                             # round crowns have leafy sides lower down
        for i in range(n_rim - 2):
            az = a0 + 0.3 + 2 * math.pi * i / (n_rim - 2)
            q = r.uniform(0.62, 0.86)
            x, y = cr.c.x + math.cos(az) * s["rx"] * q, cr.c.y + math.sin(az) * s["ry"] * q
            p = Vector((x, y, s["rim"] - r.uniform(0.7, 1.4)))
            pts.append((p, "low"))
    return cr, pts


def wing_card(g, sprite, p, yaw, lean, width, fold, ncen, cr, mirror, droop=0.0, single=False):
    """one spray on a two-winged card. p = the middle of its lower edge; yaw = the way it faces; lean = how far its top
    leans back (rad); fold = how far each wing is swept back"""
    sp = ATL["sprites"][sprite]
    x0, y0, x1, y1 = sp["rect"]
    height = width / sp["aspect"]
    o = sp["outline"]
    fwd = Vector((math.cos(yaw), math.sin(yaw), 0))
    up = Vector((0, 0, 1)) * math.cos(lean) - fwd * math.sin(lean)
    side = Vector((-math.sin(yaw), math.cos(yaw), 0))
    base = o["mid"][1]

    def vert(hx, vy):                                             # hx -1..1 across, vy = cell row (down)
        back = abs(hx) * width / 2 * math.sin(fold)
        q = p + side * (hx * width / 2 * math.cos(fold)) - fwd * back + up * ((base - vy) * height)
        q.z -= droop * abs(hx) ** 2 * width / 2
        cu = hx if not mirror else -hx
        return q, (x0 + (x1 - x0) * (cu * 0.5 + 0.5), 1 - (y0 + (y1 - y0) * vy))

    def nrm(q):
        a = q - ncen
        a = Vector((a.x, a.y, a.z * 1.5 + 0.5)).normalized()
        b = q - cr.c
        b = Vector((b.x / cr.s["rx"], b.y / cr.s["ry"], (q.z - cr.s["rim"] + 1.5) / (cr.s["top"] - cr.s["rim"] + 1.5) * 1.1)).normalized()
        return (a * 0.45 + b * 0.55 + Vector((0, 0, 0.30))).normalized()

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


def limbs_of(s, r, cr, clumps):
    """main limbs to points under the crown, then a branch from the nearest limb point to every clump"""
    base = Vector((0, 0, 0))
    fork = Vector((s["lean"][0] * 0.35, s["lean"][1] * 0.35, s["fork"]))
    a0 = r.uniform(0, 6.28)
    limbs = []
    for i in range(s["limbs"]):
        az = a0 + 2 * math.pi * (i + r.uniform(-0.18, 0.18)) / s["limbs"]
        q = r.uniform(0.50, 0.66)
        x, y = cr.c.x + math.cos(az) * s["rx"] * q, cr.c.y + math.sin(az) * s["ry"] * q
        end = Vector((x, y, cr.z(x, y) - r.uniform(1.0, 1.5)))
        start = fork + Vector((math.cos(az), math.sin(az), 0)) * s["r0"] * 0.25 + Vector((0, 0, r.uniform(-0.35, 0.05)))
        mid = start.lerp(end, r.uniform(0.38, 0.5)) + Vector((0, 0, r.uniform(-0.2, 0.7)))
        limbs.append(bez(start, mid, end, 12))
    lead = Vector((cr.c.x, cr.c.y, s["top"] - 1.6))
    limbs.append(bez(fork, fork.lerp(lead, 0.5) + Vector((r.uniform(-0.5, 0.5), r.uniform(-0.5, 0.5), 0)), lead, 12))
    twigs = []
    for p, kind in clumps:
        best = None
        for li, l in enumerate(limbs):
            for k in range(4, 13):
                d = (p - l[k]).length + max(0, l[k].z - p.z + 0.4) * 1.5
                if best is None or d < best[0]:
                    best = (d, li, k)
        twigs.append((limbs[best[1]][best[2]], p, best[0], kind))
    return base, fork, limbs, twigs


def build(name, mid=False):
    s = SHAPES[name]
    r = random.Random(s["seed"])
    cr, clumps = clumps_of(s, r)
    base, fork, limbs, twigs = limbs_of(s, r, cr, clumps)
    g = Geo()
    r0 = s["r0"]
    # wood first, then the dark tiers, then the leaves: the solid parts are drawn first and hide leaf cards behind them
    tr = bez(base, Vector((fork.x * 0.2, fork.y * 0.2, fork.z * 0.55)), fork, 5 if not mid else 2)
    if not mid:
        tr.insert(1, tr[0].lerp(tr[1], 0.45))
        rad = [r0 * 1.12, r0 * 0.93, r0 * 0.82, r0 * 0.76, r0 * 0.74, r0 * 0.74, r0 * 0.70]
        tube(g, tr, rad, 8, seed=s["seed"], flare=0.55)
    else:
        tube(g, tr, [r0 * 1.2, r0 * 0.78, r0 * 0.7], 5, seed=s["seed"])
    for i, l in enumerate(limbs):
        k = [0, 3, 6, 9, 12] if not mid else [0, 6, 12]
        w = r0 * (0.52 if i < len(limbs) - 1 else 0.46)
        if mid and i == len(limbs) - 1:
            continue
        tube(g, [l[j] for j in k], [w * (1 - 0.72 * j / 12) for j in k], 5 if not mid else 3, seed=i + 1)
    if not mid:
        seen = sorted(twigs, key=lambda t: (t[3] == "top", -t[2]))[:16]
        for i, (a, p, d, kind) in enumerate(seen):
            m = a.lerp(p, 0.5) + Vector((0, 0, 0.35))
            tube(g, bez(a, m, p - Vector((0, 0, 0.15)), 2), [0.085, 0.06, 0.03], 3, seed=i)
    for p, kind in clumps:
        if kind != "low":
            tier(g, p + Vector((0, 0, -0.10)), s["clump"] * (0.62 if kind == "top" else 0.50), r, cr, 6 if not mid else 4)
    cards = 0
    for p, kind in clumps:
        out = math.atan2(p.y - cr.c.y, p.x - cr.c.x)
        rel = math.hypot((p.x - cr.c.x) / s["rx"], (p.y - cr.c.y) / s["ry"])
        ncen = p + Vector((0, 0, -0.9))
        spin = r.uniform(0, 6.28) if rel < 0.35 else out
        if mid:
            jobs = [(0.0, 0.5, s["top_s"], 1.12, 0.0), (math.pi, 0.2, s["top_s"], 1.08, 0.15)]
        elif kind == "top":
            jobs = [(0.0, 0.62, s["top_s"], 1.0, 0.15), (2.1, 0.42, s["top_s"], 0.96, 0.28), (-2.1, 0.42, s["top_s"], 0.96, 0.28),
                    (0.0, 0.95, s["low_s"], 0.92, -0.42), (math.pi, 0.75, s["low_s"], 0.92, -0.34)]
            jobs.append((r.uniform(0.9, 1.6) * r.choice((-1, 1)), 0.95, s["low_s"], 0.85, -0.38))
        elif kind == "edge":
            jobs = [(0.0, 0.50, s["top_s"], 0.98, 0.10), (1.75, 0.30, s["edge_s"], 0.98, 0.22), (-1.75, 0.30, s["edge_s"], 0.98, 0.16),
                    (0.35, 0.70, s["low_s"], 0.95, -0.50), (math.pi, 0.55, s["low_s"], 0.85, -0.42)]
        else:
            jobs = [(0.0, 0.45, s["low_s"], 1.0, 0.1), (1.7, 0.3, s["low_s"], 0.9, -0.1), (-1.7, 0.3, s["low_s"], 0.9, -0.1)]
        for (da, reach, names, k, dz) in jobs:
            yaw = spin + da + r.uniform(-0.30, 0.30)
            w = r.uniform(*s["size"]) * k
            sp = r.choice(names)
            h = w / ATL["sprites"][sp]["aspect"]
            rr = reach * s["clump"] * 0.55
            q = p + Vector((math.cos(yaw) * rr, math.sin(yaw) * rr, dz - h * 0.42 + r.uniform(-0.12, 0.12)))
            wing_card(g, sp, q, yaw, r.uniform(0.18, 0.55), w, r.uniform(0.45, 0.72), ncen, cr, r.random() < 0.5,
                      droop=r.uniform(0.05, 0.22))
            cards += 1
    return g, cards, len(clumps)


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
