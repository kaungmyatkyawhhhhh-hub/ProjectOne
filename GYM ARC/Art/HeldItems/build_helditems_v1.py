# GYM ARC held items (owner 29 Nov: "these look very bad like the titan serum character & every item models").
# Low-poly faceted remodels of the supplement tubs, jars, shaker, coconut, serum vial and boost can that the player holds
# (ServerStorage.HeldItems.Models.<id>). Lathe profiles (10-sided, flat facets), ridged lids, label bands with trim
# rings and RAISED emblems on the front facet (never decals). 1 unit = 1 stud; bottom of each item at z = 0.
# Front = Blender +Y (= Roblox -Z after export_yup). Objects are named <Item>_<Role>_<HEX>; Studio colours each MeshPart
# from the HEX and makes roles "Glass" see-through.
# Headless: blender -b --factory-startup --python build_helditems.py -> HeldItems.glb + gate/*.png
import bpy, bmesh, math, os
from mathutils import Vector, Euler

HERE = r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\HeldItems"
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
N = 10
PH = math.pi / 2 - math.pi / N  # a facet faces +Y (the front)
G = {}


def add(item, role, hexc, verts, faces):
    V, F = G.setdefault((item, role, hexc), [[], []])
    o = len(V)
    V += [tuple(v) for v in verts]
    F += [tuple(i + o for i in f) for f in faces]


def xf(vs, loc=(0, 0, 0), rot=(0, 0, 0)):
    M = Euler(rot).to_matrix()
    L = Vector(loc)
    return [M @ Vector(v) + L for v in vs]


def lathe(it, role, c, prof, loc, n=N, ridge=(), ridge_amt=0.05, phase=PH):
    # prof: (r, z) bottom to top; r == 0 rows collapse to one centre vertex. ridge: row indices with grip ridges.
    vs, rows = [], []
    for j, (r, z) in enumerate(prof):
        if r < 1e-6:
            rows.append([len(vs)])
            vs.append((0, 0, z))
            continue
        row = []
        for k in range(n):
            a = phase + 2 * math.pi * k / n
            rr = r * (1 - ridge_amt * (k % 2)) if j in ridge else r
            row.append(len(vs))
            vs.append((rr * math.cos(a), rr * math.sin(a), z))
        rows.append(row)
    fs = []
    for A, B in zip(rows[:-1], rows[1:]):
        if len(A) == 1 and len(B) == 1:
            continue
        if len(A) == 1:
            fs += [(A[0], B[(k + 1) % n], B[k]) for k in range(n)]
        elif len(B) == 1:
            fs += [(A[k], A[(k + 1) % n], B[0]) for k in range(n)]
        else:
            fs += [(A[k], A[(k + 1) % n], B[(k + 1) % n], B[k]) for k in range(n)]
    if len(rows[0]) > 1:
        fs.append(tuple(reversed(rows[0])))
    if len(rows[-1]) > 1:
        fs.append(tuple(rows[-1]))
    add(it, role, c, xf(vs, loc), fs)


def prism(it, role, c, pts, depth, loc, rot=(0, 0, 0)):
    n = len(pts)
    d = depth / 2
    vs = [(x, -d, z) for x, z in pts] + [(x, d, z) for x, z in pts]
    fs = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(k, n + k, n + (k + 1) % n, (k + 1) % n) for k in range(n)]
    add(it, role, c, xf(vs, loc, rot), fs)


def cyl(it, role, c, a, b, r, n=6):
    a, b = Vector(a), Vector(b)
    d = b - a
    rot = d.to_track_quat("Z", "Y").to_euler()
    ring = lambda z: [(r * math.cos(2 * math.pi * k / n), r * math.sin(2 * math.pi * k / n), z) for k in range(n)]
    h = d.length
    vs = ring(-h / 2) + ring(h / 2)
    fs = [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))] + [(k, (k + 1) % n, n + (k + 1) % n, n + k) for k in range(n)]
    add(it, role, c, xf(vs, (a + b) / 2, tuple(rot)), fs)


# --- emblems: 2D outlines (x, z), about 1 unit tall, scaled on the front facet
def star(k=5, r1=1.0, r2=0.45):
    return [((r1 if i % 2 == 0 else r2) * math.cos(math.pi / 2 + math.pi * i / k), (r1 if i % 2 == 0 else r2) * math.sin(math.pi / 2 + math.pi * i / k)) for i in range(2 * k)]


EMB = {
    "bolt": [[(-0.2, 1), (0.55, 1), (0.12, 0.18), (0.6, 0.18), (-0.38, -1), (-0.06, -0.12), (-0.55, -0.12)]],
    "plus": [[(-.34, 1), (.34, 1), (.34, .34), (1, .34), (1, -.34), (.34, -.34), (.34, -1), (-.34, -1), (-.34, -.34), (-1, -.34), (-1, .34), (-.34, .34)]],
    "drop": [[(0, 1)] + [(0.62 * math.cos(math.radians(t)), -0.3 + 0.62 * math.sin(math.radians(t))) for t in range(20, -205, -25)]],
    "star": [star()],
    "crown": [[(-1, -0.65), (1, -0.65), (1, 0.75), (0.5, 0.1), (0, 0.85), (-0.5, 0.1), (-1, 0.75)]],
    "flame": [[(0.05, 1), (0.45, 0.45), (0.6, -0.1), (0.4, -0.65), (0, -0.85), (-0.4, -0.65), (-0.6, -0.1), (-0.4, 0.4), (-0.2, 0.05), (-0.05, 0.5)]],
    "dumbbell": [[(-0.62, -0.08), (0.62, -0.08), (0.62, 0.08), (-0.62, 0.08)],
                 [(-0.55, -0.55), (-0.3, -0.55), (-0.3, 0.55), (-0.55, 0.55)], [(0.3, -0.55), (0.55, -0.55), (0.55, 0.55), (0.3, 0.55)],
                 [(-0.82, -0.35), (-0.6, -0.35), (-0.6, 0.35), (-0.82, 0.35)], [(0.6, -0.35), (0.82, -0.35), (0.82, 0.35), (0.6, 0.35)]],
    "claw": [[(x - 0.12, -0.9), (x + 0.12, -0.9), (x + 0.42, 0.9), (x + 0.2, 0.9)] for x in (-0.65, -0.15, 0.35)],
}


def emblem(it, c, kind, r, zc, size, loc, depth=0.045, n=N):
    a = r * math.cos(math.pi / n)  # the front facet's distance from the axis
    for poly in EMB[kind]:
        pts = [(x * size, z * size + zc) for x, z in poly]
        prism(it, "Emblem", c, pts, depth, Vector(loc) + Vector((0, a + depth / 2 - 0.015, 0)))


def band(it, c, r, z0, z1, loc, trim=None):
    lathe(it, "Band", c, [(r, z0), (r, z1)], loc)
    if trim:
        for z in (z0, z1 - 0.025):
            lathe(it, "Trim", trim, [(r + 0.008, z), (r + 0.008, z + 0.025)], loc)


# --- kit shapes
def tub(it, loc, body, lid, bandc, emb, embc, trim=None, band2=None):
    rb, h = 0.355, 0.76
    lathe(it, "Body", body, [(0, 0), (rb - 0.035, 0), (rb, 0.035), (rb, h - 0.02), (rb - 0.03, h), (0, h)], loc)
    lathe(it, "Lid", lid, [(0, h - 0.01), (rb + 0.025, h - 0.01), (rb + 0.03, h + 0.02), (rb + 0.03, h + 0.11), (rb + 0.005, h + 0.15),
                           (rb - 0.06, h + 0.15), (rb - 0.075, h + 0.135), (0, h + 0.135)], loc, n=20, ridge=(2, 3), ridge_amt=0.045, phase=0)
    band(it, bandc, rb + 0.012, 0.19, 0.58, loc, trim)
    if band2:
        lathe(it, "Band2", band2, [(rb + 0.012, 0.05), (rb + 0.012, 0.13)], loc)
    emblem(it, embc, emb, rb + 0.012, 0.385, 0.13, loc)


def jar(it, loc, body, lid, bandc, emb, embc, band2=None):
    rb, h = 0.28, 0.78
    lathe(it, "Body", body, [(0, 0), (rb - 0.03, 0), (rb, 0.03), (rb, h - 0.1), (rb - 0.05, h - 0.04), (0.2, h), (0, h)], loc)
    lathe(it, "Lid", lid, [(0, h - 0.01), (0.22, h - 0.01), (0.225, h + 0.02), (0.225, h + 0.14), (0.2, h + 0.165), (0, h + 0.165)], loc,
          n=20, ridge=(2, 3), ridge_amt=0.05, phase=0)
    band(it, bandc, rb + 0.012, 0.2, 0.56, loc)
    if band2:
        lathe(it, "Band2", band2, [(rb + 0.012, 0.05), (rb + 0.012, 0.12)], loc)
    emblem(it, embc, emb, rb + 0.012, 0.38, 0.12, loc)


def shaker(it, loc):
    lathe(it, "Drink", "35C8F5", [(0, 0.05), (0.24, 0.05), (0.252, 0.6), (0, 0.6)], loc)
    lathe(it, "Glass", "DDF3FA", [(0.236, 0.58), (0.258, 0.58), (0.262, 0.93), (0.236, 0.93)], loc)  # see-through upper wall
    lathe(it, "Bottom", "1F6FE0", [(0, 0), (0.23, 0), (0.258, 0.03), (0.258, 0.075), (0, 0.075)], loc)
    lathe(it, "Band", "F4F6F8", [(0.262, 0.2), (0.262, 0.48)], loc)
    emblem(it, "35C8F5", "drop", 0.262, 0.34, 0.11, loc)
    for z in (0.66, 0.74, 0.82):  # measuring ticks on the glass
        prism(it, "Ticks", "F4F6F8", [(-0.05, z), (0.05, z), (0.05, z + 0.014), (-0.05, z + 0.014)], 0.02,
              Vector(loc) + Vector((0, 0.262 * math.cos(math.pi / N) + 0.005, 0)))
    lathe(it, "Cap", "2B2B31", [(0, 0.9), (0.27, 0.9), (0.275, 0.93), (0.275, 1.03), (0.25, 1.06), (0.15, 1.09), (0, 1.09)], loc,
          n=20, ridge=(2, 3), ridge_amt=0.04, phase=0)
    lathe(it, "Spout", "8A8F98", [(0, 1.07), (0.06, 1.07), (0.055, 1.16), (0.04, 1.18), (0, 1.18)], Vector(loc) + Vector((0.09, 0.05, 0)), n=8)
    pts = [Vector(loc) + Vector((0, -0.07 + 0.1 * math.cos(t), 1.12 + 0.1 * math.sin(t))) for t in [math.pi * k / 7 for k in range(8)]]
    for a, b in zip(pts[:-1], pts[1:]):
        cyl(it, "Loop", "2B2B31", a, b, 0.022)


def coconut(it, loc):
    import random
    random.seed(3)
    prof = [(0, 0), (0.22, 0.02), (0.36, 0.13), (0.41, 0.3), (0.38, 0.47), (0.3, 0.58), (0, 0.58)]
    lathe(it, "Shell", "7A4A2A", prof, loc, n=9, phase=0.3)
    lathe(it, "Flesh", "F7F2E6", [(0, 0.575), (0.27, 0.575), (0.255, 0.6), (0, 0.6)], loc, n=9, phase=0.3)
    P = [Vector(loc) + Vector(v) for v in ((0.06, 0.02, 0.4), (0.1, 0.02, 0.88), (0.17, 0.02, 0.97), (0.33, 0.02, 1.0))]
    cols = ["3F8CFF", "F4F6F8"]
    k = 0
    for a, b in zip(P[:-1], P[1:]):
        steps = max(1, int((b - a).length / 0.09))
        for s in range(steps):
            cyl(it, "Straw" + cols[k % 2][:2], cols[k % 2], a + (b - a) * s / steps, a + (b - a) * (s + 1) / steps, 0.03)
            k += 1
    prism(it, "Leaf", "5DBB3A", [(-0.28, 0.6), (-0.05, 0.64), (0.02, 0.72), (-0.12, 0.78), (-0.3, 0.7)], 0.03, Vector(loc) + Vector((0, -0.1, 0)), (0, 0, 0.4))
    prism(it, "Umbrella", "F05A8A", [(-0.2, 0.0), (0.2, 0.0), (0, 0.12)], 0.2, Vector(loc) + Vector((-0.13, 0.1, 0.98)), (0, -0.3, 0))
    cyl(it, "Stick", "F4F6F8", Vector(loc) + Vector((-0.1, 0.1, 0.55)), Vector(loc) + Vector((-0.13, 0.1, 1.0)), 0.012, 4)


def vial(it, loc):
    glass = [(0, 0), (0.16, 0.0), (0.27, 0.08), (0.31, 0.22), (0.29, 0.36), (0.21, 0.46), (0.11, 0.54), (0.1, 0.68), (0, 0.68)]
    lathe(it, "Glass", "E8F4FF", glass, loc, n=12, phase=0)
    lathe(it, "Liquid", "F6C230", [(0, 0.03), (0.15, 0.03), (0.25, 0.1), (0.285, 0.22), (0.268, 0.34), (0, 0.34)], loc, n=12, phase=0)
    lathe(it, "Base", "C8962A", [(0, -0.02), (0.2, -0.02), (0.22, 0.03), (0.17, 0.05), (0, 0.05)], loc, n=12, phase=0)
    lathe(it, "Collar", "E3B341", [(0.11, 0.52), (0.135, 0.53), (0.135, 0.58), (0.11, 0.59)], loc, n=12, phase=0)
    lathe(it, "Cap", "8A3A1E", [(0, 0.64), (0.125, 0.64), (0.13, 0.78), (0.1, 0.82), (0, 0.82)], loc, n=12, ridge=(1, 2), ridge_amt=0.06, phase=0)
    lathe(it, "Gem", "FFE07A", [(0, 0.82), (0.05, 0.84), (0, 0.9)], loc, n=6, phase=0)
    pts = [(x * 0.1, z * 0.1 + 0.22) for x, z in star()]  # gold star badge floating on the glass front
    prism(it, "Emblem", "FFD24A", pts, 0.03, Vector(loc) + Vector((0, 0.305, 0)))


def can(it, loc):
    lathe(it, "Body", "F6C75A", [(0, 0.02), (0.2, 0.0), (0.235, 0.05), (0.235, 0.72), (0.2, 0.8), (0, 0.8)], loc)
    lathe(it, "Top", "C9CDD4", [(0, 0.79), (0.19, 0.79), (0.2, 0.82), (0.17, 0.82), (0, 0.8)], loc)
    band(it, "1D2340", 0.245, 0.22, 0.58, loc)
    emblem(it, "FFE07A", "star", 0.245, 0.4, 0.13, loc)


ITEMS = [
    ("Creatine", lambda o: tub("Creatine", o, "F2F2F2", "3A3A40", "E8343C", "bolt", "F5C542", trim="F5C542")),
    ("ProteinPowder", lambda o: tub("ProteinPowder", o, "F2F2F2", "3A3A40", "1E7BE8", "dumbbell", "F4F6F8", trim="F4F6F8")),
    ("Supplements", lambda o: jar("Supplements", o, "F4F6F8", "F4F6F8", "F39A2A", "plus", "36C26B", band2="F39A2A")),
    ("PreWorkout", lambda o: tub("PreWorkout", o, "222228", "F5D22A", "F39A2A", "bolt", "222228")),
    ("MassGainer", lambda o: tub("MassGainer", o, "222228", "F5B21E", "F5B21E", "crown", "222228")),
    ("ElitePreWorkout", lambda o: tub("ElitePreWorkout", o, "222228", "F5D22A", "8E4FE0", "bolt", "F5C542", trim="F5C542")),
    ("WheyIsolate", lambda o: jar("WheyIsolate", o, "F4F6F8", "F4F6F8", "2BC8E8", "drop", "F4F6F8")),
    ("BcaaRecovery", lambda o: tub("BcaaRecovery", o, "F2F2F2", "3FBF6A", "36C26B", "plus", "F4F6F8", band2="2E9E73")),
    ("Shake", lambda o: shaker("Shake", o)),
    ("CoconutWater", lambda o: coconut("CoconutWater", o)),
    ("TitanSerum", lambda o: vial("TitanSerum", o)),
    ("BeastFormula", lambda o: tub("BeastFormula", o, "222228", "E8443C", "E8443C", "claw", "F4F6F8")),
    ("MonsterMix", lambda o: tub("MonsterMix", o, "222228", "5FD35A", "5FD35A", "flame", "222228")),
    ("StarterBoost", lambda o: can("StarterBoost", o)),
]
for i, (name, fn) in enumerate(ITEMS):
    fn(Vector((i * 1.5, 0, 0)))

for o_ in list(bpy.data.objects):
    bpy.data.objects.remove(o_, do_unlink=True)
sc = bpy.context.scene
mats, tot = {}, 0
for (it, role, c), (V, F) in G.items():
    name = f"{it}_{role}_{c}"
    me = bpy.data.meshes.new(name)
    me.from_pydata(V, [], F)
    me.validate()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    for pl in me.polygons:
        pl.use_smooth = False
    ob = bpy.data.objects.new(name, me)
    sc.collection.objects.link(ob)
    if c not in mats:
        m = bpy.data.materials.new("H_" + c)
        m.use_nodes = True
        rgba = tuple(int(c[k:k + 2], 16) / 255 for k in (0, 2, 4)) + (1,)
        next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = rgba
        m.diffuse_color = rgba
        mats[c] = m
    me.materials.append(mats[c])
    tot += sum(len(p.vertices) - 2 for p in me.polygons)
print("objects", len(G), "TOTAL tris", tot)

cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
sc.collection.objects.link(cam)
sc.camera = cam
cam.data.type = "ORTHO"
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"
sc.display.shading.color_type = "MATERIAL"
sc.display.shading.show_object_outline = True
sc.render.resolution_x, sc.render.resolution_y = 1600, 360
cam.data.ortho_scale = len(ITEMS) * 1.5
mid = Vector(((len(ITEMS) - 1) * 0.75, 0, 0.5))
cam.location = mid + Vector((0, 12, 3.2))
cam.rotation_euler = (mid - cam.location).to_track_quat("-Z", "Y").to_euler()
sc.render.filepath = os.path.join(HERE, "gate", "front.png")
bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(cam, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "HeldItems.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "HeldItems.glb")))
