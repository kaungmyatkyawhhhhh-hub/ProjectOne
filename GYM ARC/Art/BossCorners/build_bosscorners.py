# GYM ARC boss corners kit (15 Dec 2026). Owner: gym-bro legend parody bosses get their own corners in the map
# (ZAZZ, BARRY WHEELZ, SAM SULKY, ARNIE STRONGEGGER, RONNIE COLDMAN).
# Built to Gemini's exploded prop sheet (kit_sheet_gemini.png) and its numeric spec (build_spec.json, studs).
# Faceted low-poly like the Gem Mine kit: every solid is a convex hull, flat shaded, faces split into light / mid / dark
# tone meshes by their normal (objects <Prop>_<Tone>, one MeshPart per tone in Studio).
# Frame of each prop: X = width, -Y = the FRONT (faces the room; Roblox +Z local after import), Z = up; floor at z 0,
# prop centred on its origin. Props sit at (i * STEP, 0, 0) in PROPS order. KitRef / KitRefX markers (import yaw).
# Headless: blender -b --factory-startup --python build_bosscorners.py -> BossCorners.glb, BossCorners.json, gate/*.png
import bpy, bmesh, math, os, random, json
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
STEP = 16
R = random.Random(15)
PAL = {
    "CharL": "#4A4A54", "Char": "#2D2D34", "CharD": "#1C1C21", "BlkL": "#3A3A42", "Blk": "#1E1E22", "BlkD": "#121215",
    "SteelL": "#B4B9BF", "Steel": "#7A7F85", "SteelD": "#4E5258",
    "GoldL": "#E2BF73", "Gold": "#C49A48", "GoldD": "#8C6A2C",
    "LeaL": "#8E5E3C", "Lea": "#6E472D", "LeaD": "#48301E",
    "ChalkL": "#FFFFFF", "Chalk": "#F0F0F2", "ChalkD": "#CACAD2",
    "CardL": "#C4A67C", "Card": "#A88B63", "CardD": "#7E6646",
    "EggL": "#FBF3E6", "Egg": "#EFE2CC", "EggD": "#CDBDA2",
    "Rice": "#E8E2D4", "Chicken": "#C4955A", "Broc": "#4E7A3A",
    "Lid": "#C9D9DF", "Board": "#26262C", "LED": "#EBF4FF", "Ref": "#FF00FF",
}
BLK = ("BlkL", "Blk", "BlkD"); CHAR = ("CharL", "Char", "CharD"); STEEL = ("SteelL", "Steel", "SteelD"); GOLD = ("GoldL", "Gold", "GoldD")
LEA = ("LeaL", "Lea", "LeaD"); CHALK = ("ChalkL", "Chalk", "ChalkD"); CARD = ("CardL", "Card", "CardD"); EGG = ("EggL", "Egg", "EggD")
def flat(t): return (t, t, t)
G = {}; PROPS = []
LIGHT = Vector((-0.45, -0.55, 0.7)).normalized()

def prop(name):
    PROPS.append(name); return Vector(((len(PROPS) - 1) * STEP, 0, 0))

def add(p, tone, verts, faces):
    V, F = G.setdefault((p, tone), [[], []]); o = len(V)
    V += [tuple(v) for v in verts]; F += [tuple(i + o for i in f) for f in faces]

def hull(p, tones, pts):
    bm = bmesh.new()
    for q in pts: bm.verts.new(q)
    bmesh.ops.convex_hull(bm, input=bm.verts)
    for v in [v for v in bm.verts if not v.link_faces]: bm.verts.remove(v)
    bmesh.ops.triangulate(bm, faces=bm.faces); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        n = f.normal; s = n.dot(LIGHT)
        if n.z > 0.7: k = 0
        elif n.z < -0.45: k = 2
        else: k = 0 if s > 0.42 else (2 if s < -0.3 else 1)
        add(p, tones[k], [v.co.copy() for v in f.verts], [(0, 1, 2)])
    bm.free()

def frame_of(d):
    d = d.normalized(); up = Vector((0, 0, 1)) if abs(d.z) < 0.95 else Vector((1, 0, 0))
    u = d.cross(up).normalized(); return d, u, d.cross(u).normalized()

def box(p, tones, c, s):
    c = Vector(c); hull(p, tones, [c + Vector((sx * s[0] / 2, sy * s[1] / 2, sz * s[2] / 2)) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)])

def tube(p, tones, a, b, r, n=6, r2=None, rot=0.0):
    """n-sided faceted prism from a to b (radius r, end radius r2)"""
    a, b = Vector(a), Vector(b); d, u, v = frame_of(b - a); pts = []
    for e, rr in ((a, r), (b, r if r2 is None else r2)):
        for k in range(n):
            t = 2 * math.pi * (k + rot) / n; pts.append(e + (u * math.cos(t) + v * math.sin(t)) * rr)
    hull(p, tones, pts)

def sq(p, tones, a, b, w):
    tube(p, tones, a, b, w * 0.7071, 4, rot=0.5)

def hexdb(p, o, axis, length, r, head, gold=True):
    """hex dumbbell: two hex heads + knurled handle (6-sided), gold number plate on the front head face"""
    o = Vector(o); ax = Vector(axis).normalized(); half = length / 2
    for s in (-1, 1):
        c = o + ax * s * (half - head / 2)
        tube(p, CHAR, c - ax * head / 2, c + ax * head / 2, r, 6, rot=0.5)
    tube(p, STEEL, o - ax * (half - head), o + ax * (half - head), r * 0.28, 6)
    if gold:
        c = o + ax * (half - 0.02); tube(p, GOLD, c, c + ax * 0.05, r * 0.55, 6, rot=0.5)

def disc(p, tones, c, axis, r, th, n=8):
    c = Vector(c); ax = Vector(axis).normalized(); tube(p, tones, c - ax * th / 2, c + ax * th / 2, r, n)

# ---------------------------------------------------------------- 1 HEAVY DUMBBELL RACK (RONNIE COLDMAN)
o = prop("HeavyDBRack")
for sx in (-1, 1):
    x = sx * 3.2
    sq("HeavyDBRack", BLK, o + Vector((x, -1.3, 0.1)), o + Vector((x, -0.25, 3.7)), 0.3)          # front leg
    sq("HeavyDBRack", BLK, o + Vector((x, 1.3, 0.1)), o + Vector((x, 0.35, 3.7)), 0.3)            # back leg
    box("HeavyDBRack", BLK, o + Vector((x, 0, 0.1)), (0.32, 2.9, 0.2))                          # floor foot
    box("HeavyDBRack", BLK, o + Vector((x, 0.05, 3.75)), (0.34, 0.9, 0.22))                     # top cap
    for y in (-1.4, 1.4): box("HeavyDBRack", BLK, o + Vector((x, y, 0.06)), (0.5, 0.3, 0.12))  # rubber feet
for (y, z) in ((-0.75, 1.15), (0.65, 1.35), (-0.45, 2.75), (0.55, 2.95)):                       # sloped trays: front rail lower
    sq("HeavyDBRack", BLK, o + Vector((-3.25, y, z)), o + Vector((3.25, y, z)), 0.26)
for i, x in enumerate((-2.0, 0.0, 2.0)):
    hexdb("HeavyDBRack", o + Vector((x, -0.05, 1.25 + 0.62)), (0, -1, -0.14), 2.0, 0.62, 0.62)   # bottom tier: giant
    hexdb("HeavyDBRack", o + Vector((x, 0.05, 2.85 + 0.52)), (0, -1, -0.14), 1.75, 0.52, 0.52)   # top tier

# ---------------------------------------------------------------- 2 CHALK BOWL (BARRY WHEELZ)
o = prop("ChalkBowl")
disc("ChalkBowl", BLK, o + Vector((0, 0, 0.1)), (0, 0, 1), 0.9, 0.2, 8)
tube("ChalkBowl", BLK, o + Vector((0, 0, 0.2)), o + Vector((0, 0, 0.45)), 0.42, 8, r2=0.28)
tube("ChalkBowl", BLK, o + Vector((0, 0, 0.45)), o + Vector((0, 0, 2.5)), 0.26, 8)
disc("ChalkBowl", GOLD, o + Vector((0, 0, 2.55)), (0, 0, 1), 0.36, 0.1, 8)
tube("ChalkBowl", BLK, o + Vector((0, 0, 2.6)), o + Vector((0, 0, 3.32)), 0.55, 8, r2=1.2)
disc("ChalkBowl", CHALK, o + Vector((0, 0, 3.33)), (0, 0, 1), 1.02, 0.04, 8)
for k in range(7):
    a = k * 2.3 + 0.4; rr = 0.25 + 0.55 * ((k * 37) % 10) / 10
    c = o + Vector((math.cos(a) * rr, math.sin(a) * rr, 3.45)); yaw = R.uniform(0, math.pi)
    d = Vector((math.cos(yaw), math.sin(yaw), 0)); e = Vector((-d.y, d.x, 0)); s = R.uniform(0.32, 0.42)
    hull("ChalkBowl", CHALK, [c + d * sx * s / 2 + e * sy * s / 2 + Vector((0, 0, sz * 0.13 + R.uniform(-.02, .02))) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)])

# ---------------------------------------------------------------- 3 RECORD BOARD (BARRY WHEELZ / ARNIE)
o = prop("RecordBoard")
for sx in (-1, 1):
    x = sx * 2.55
    sq("RecordBoard", BLK, o + Vector((x, 0, 0.1)), o + Vector((x, 0, 5.3)), 0.28)
    box("RecordBoard", BLK, o + Vector((x, 0, 0.1)), (0.3, 1.9, 0.2))
    for sy in (-1, 1): sq("RecordBoard", BLK, o + Vector((x, sy * 0.85, 0.15)), o + Vector((x, 0, 1.3)), 0.18)
    disc("RecordBoard", GOLD, o + Vector((x, 0, 5.38)), (0, 0, 1), 0.2, 0.12, 6)
box("RecordBoard", ("Board",) * 3, o + Vector((0, 0, 3.3)), (4.8, 0.14, 3.4))
for (c, s) in (((0, -0.08, 5.06), (5.2, 0.2, 0.2)), ((0, -0.08, 1.54), (5.2, 0.2, 0.2)), ((-2.5, -0.08, 3.3), (0.2, 0.2, 3.32)), ((2.5, -0.08, 3.3), (0.2, 0.2, 3.32))):
    box("RecordBoard", GOLD, o + Vector(c), s)

# ---------------------------------------------------------------- 4 GARAGE SHELF (SAM SULKY)
o = prop("GarageShelf")
W, D, H = 4.2, 1.7, 6.0
for sx in (-1, 1):
    for sy in (-1, 1):
        sq("GarageShelf", BLK, o + Vector((sx * W / 2, sy * D / 2, 0)), o + Vector((sx * W / 2, sy * D / 2, H)), 0.16)
for z in (0.45, 2.75, 5.05):
    for sy in (-1, 1): sq("GarageShelf", BLK, o + Vector((-W / 2, sy * D / 2, z)), o + Vector((W / 2, sy * D / 2, z)), 0.16)
    for sx in (-1, 1): sq("GarageShelf", BLK, o + Vector((sx * W / 2, -D / 2, z)), o + Vector((sx * W / 2, D / 2, z)), 0.14)
    for i in range(1, 10):
        x = -W / 2 + W * i / 10
        box("GarageShelf", BLK, o + Vector((x, 0, z + 0.04)), (0.05, D, 0.05))
    box("GarageShelf", BLK, o + Vector((0, 0, z + 0.02)), (W, 0.05, 0.05))

# ---------------------------------------------------------------- 5 MEAL PREP + EGG CRATE (SAM SULKY), sits on a shelf
o = prop("MealPrep")
def container(c, fill):
    c = Vector(c)
    box("MealPrep", BLK, c + Vector((0, 0, 0.14)), (1.2, 0.9, 0.28))
    box("MealPrep", flat("Rice"), c + Vector((-0.2, 0, 0.32)), (0.7, 0.78, 0.08))
    box("MealPrep", flat(fill), c + Vector((0.33, 0, 0.33)), (0.42, 0.7, 0.1))
    box("MealPrep", flat("Lid"), c + Vector((0, 0, 0.36)), (1.24, 0.94, 0.16))
container(o + Vector((-1.3, 0.25, 0)), "Chicken"); container(o + Vector((-1.3, 0.25, 0.46)), "Broc"); container(o + Vector((-1.3, 0.25, 0.92)), "Chicken")
box("MealPrep", CARD, o + Vector((0.55, 0.2, 0.08)), (1.9, 1.6, 0.16))
for i in range(6):
    for j in range(5):
        c = o + Vector((0.55 - 0.775 + i * 0.31, 0.2 - 0.62 + j * 0.31, 0.27))
        pts = [c + Vector((0, 0, 0.19)), c + Vector((0, 0, -0.1))]
        for k in range(6):
            t = 2 * math.pi * k / 6 + i * 0.5
            pts.append(c + Vector((math.cos(t) * 0.125, math.sin(t) * 0.125, 0.0)))
            pts.append(c + Vector((math.cos(t + 0.52) * 0.09, math.sin(t + 0.52) * 0.09, 0.12)))
        hull("MealPrep", EGG, pts)
tube("MealPrep", BLK, o + Vector((1.9, 0.35, 0)), o + Vector((1.9, 0.35, 1.45)), 0.5, 8)
tube("MealPrep", GOLD, o + Vector((1.9, 0.35, 0.55)), o + Vector((1.9, 0.35, 1.0)), 0.51, 8)
tube("MealPrep", BLK, o + Vector((1.9, 0.35, 1.45)), o + Vector((1.9, 0.35, 1.68)), 0.46, 8)
tube("MealPrep", flat("Lid"), o + Vector((0.3, -0.85, 0)), o + Vector((0.3, -0.85, 0.75)), 0.22, 8, r2=0.24)
tube("MealPrep", BLK, o + Vector((0.3, -0.85, 0.75)), o + Vector((0.3, -0.85, 0.98)), 0.24, 8, r2=0.18)

# ---------------------------------------------------------------- 6 GOLDEN ERA BENCH + vintage dumbbell stand (ARNIE)
o = prop("GoldenBench")
box("GoldenBench", LEA, o + Vector((-0.6, 0, 1.7)), (4.8, 1.4, 0.4))
box("GoldenBench", LEA, o + Vector((-0.6, 0, 1.92)), (4.6, 1.25, 0.06))
box("GoldenBench", BLK, o + Vector((-0.6, 0, 1.42)), (4.4, 0.6, 0.18))
for x in (-2.4, 1.2):
    for sx in (-1, 1): sq("GoldenBench", STEEL, o + Vector((x + sx * 0.38, 0, 0.15)), o + Vector((x + sx * 0.18, 0, 1.36)), 0.2)
    sq("GoldenBench", STEEL, o + Vector((x, -0.75, 0.12)), o + Vector((x, 0.75, 0.12)), 0.22)
    for sy in (-1, 1): box("GoldenBench", BLK, o + Vector((x, sy * 0.85, 0.12)), (0.3, 0.2, 0.26))
xs = 3.6
box("GoldenBench", BLK, o + Vector((xs, -0.2, 0.06)), (1.2, 1.2, 0.12))
sq("GoldenBench", BLK, o + Vector((xs, -0.2, 0.1)), o + Vector((xs, -0.2, 1.7)), 0.2)
box("GoldenBench", GOLD, o + Vector((xs, -0.2, 1.72)), (0.3, 1.3, 0.12))
for sy in (-1, 1):
    box("GoldenBench", GOLD, o + Vector((xs, -0.2 + sy * 0.55, 1.86)), (0.3, 0.1, 0.24))
    c = o + Vector((xs, -0.2 + sy * 0.4, 2.0)); ax = Vector((1, 0, 0))
    for s in (-1, 1):
        disc("GoldenBench", STEEL, c + ax * s * 0.42, ax, 0.34, 0.22, 8)
        disc("GoldenBench", STEEL, c + ax * s * 0.58, ax, 0.26, 0.1, 8)
    tube("GoldenBench", STEEL, c - ax * 0.62, c + ax * 0.62, 0.07, 6)

# ---------------------------------------------------------------- 7 MIRROR LIGHT BAR (ZAZZ), wall prop: wall plane at y 0.3
o = prop("LightBar")
box("LightBar", BLK, o + Vector((0, 0.18, 3.6)), (0.32, 0.18, 7.0))
for z in (0.9, 6.3): box("LightBar", BLK, o + Vector((0, 0.0, z)), (0.22, 0.42, 0.22))
tube("LightBar", flat("LED"), o + Vector((0, -0.22, 0.4)), o + Vector((0, -0.22, 6.8)), 0.17, 8)
for z in (0.32, 6.88): disc("LightBar", GOLD, o + Vector((0, -0.22, z)), (0, 0, 1), 0.2, 0.16, 8)

# markers (import yaw + origin), as in the Gem Mine kits
for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    box(nm, flat("Ref"), Vector((x, -30, 0.15)), (0.3, 0.3, 0.3))

# ---------------------------------------------------------------- to Blender objects, checks, render, export
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob, do_unlink=True)
sc = bpy.context.scene; mats = {}; tris = {}
for (p, tone), (V, F) in G.items():
    name = f"{p}_{tone}" if not p.startswith("KitRef") else p
    me = bpy.data.meshes.new(name); me.from_pydata(V, [], F); me.validate()
    for pl in me.polygons: pl.use_smooth = False
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob)
    if tone not in mats:
        m = bpy.data.materials.new("BC_" + tone); m.use_nodes = True; h = PAL[tone]
        rgba = tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
        next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = rgba; m.diffuse_color = rgba; mats[tone] = m
    me.materials.append(mats[tone])
    if not p.startswith("KitRef"): tris[p] = tris.get(p, 0) + len(me.polygons)
total = sum(tris.values())
for p in PROPS: print(f"{p:12s} {tris[p]:5d} tris")
print("TOTAL", total, "objects", len(G))
assert total < 6000 and max(tris.values()) < 1200, "kit over budget"
json.dump({"step": STEP, "props": PROPS, "tris": tris, "palette": PAL}, open(os.path.join(HERE, "BossCorners.json"), "w"), indent=1)

os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "FLAT"; sh.color_type = "MATERIAL"
sc.display.shading.background_type = "VIEWPORT"; sc.display.shading.background_color = (1, 0, 1)
sc.render.film_transparent = False; sc.view_settings.view_transform = "Standard"
cam.data.type = "ORTHO"; sc.render.resolution_x = sc.render.resolution_y = 420
for i, p in enumerate(PROPS):
    vs = [Vector(v) for (q, t), (V, F) in G.items() if q == p for v in V]
    lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs))); hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    c = (lo + hi) / 2; d = Vector((-0.75, -1, 0.6)).normalized()          # sheet view: 3/4 front, from the left and above
    cam.location = c + d * 80; cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler(); cam.data.ortho_scale = (hi - lo).length * 1.05
    sc.render.filepath = os.path.join(HERE, "gate", f"bc_{i:02d}_{p}.png"); bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(cam, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "BossCorners.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "BossCorners.glb")))
