# GYM ARC arm-wrestling room + goal pedestal kit (15 Dec 2026). Peer brief from the owner's Powerlifters screenshots
# (themed ARM WRESTLING room, a goal pedestal with a reward belt), finished to the owner's Silver's Gym rule:
# realistic, premium, muted colours, glossy gold; a backlit LED edge on the sign instead of carnival bulbs.
# Built to Gemini's sheet (kit_sheet_gemini.png) and build_spec.json (studs), same mesh language as the boss-corner kit:
# convex hulls, flat shaded, faces split into light / mid / dark tone meshes (objects <Prop>_<Tone>).
# Frame: X = width, -Y = FRONT (Roblox local +Z after import), Z = up, floor z 0. Props at (i * STEP, 0, 0).
# Headless: blender -b --factory-startup --python build_armroom.py -> ArmRoom.glb, ArmRoom.json, gate/*.png
import bpy, bmesh, math, os, random, json
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
STEP = 24
R = random.Random(42)
PAL = {
    "CharL": "#46484C", "Char": "#2B2D2F", "CharD": "#1A1B1D", "BlkL": "#2E2E33", "Blk": "#161618", "BlkD": "#0C0C0E",
    "GoldL": "#E8C77E", "Gold": "#C9A04E", "GoldD": "#8C6A2C",
    "LeaL": "#2A2A2D", "Lea": "#19191B", "LeaD": "#0E0E10",
    "LeafL": "#6E8F52", "Leaf": "#3E5F34", "LeafD": "#26402A", "EdgeL": "#8FA25E", "Edge": "#6D8149", "EdgeD": "#4B5A33",
    "FernL": "#5E8A46", "Fern": "#3F6B33", "FernD": "#2A4C24", "Soil": "#2A2019",
    "LED": "#FFF4D6", "Gem": "#E9F2FF", "Ref": "#FF00FF",
}
BLK = ("BlkL", "Blk", "BlkD"); CHAR = ("CharL", "Char", "CharD"); GOLD = ("GoldL", "Gold", "GoldD"); LEA = ("LeaL", "Lea", "LeaD")
LEAF = ("LeafL", "Leaf", "LeafD"); EDGE = ("EdgeL", "Edge", "EdgeD"); FERN = ("FernL", "Fern", "FernD")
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

def tube(p, tones, a, b, r, n=8, r2=None, rot=0.5):
    a, b = Vector(a), Vector(b); d, u, v = frame_of(b - a); pts = []
    for e, rr in ((a, r), (b, r if r2 is None else r2)):
        for k in range(n):
            t = 2 * math.pi * (k + rot) / n; pts.append(e + (u * math.cos(t) + v * math.sin(t)) * rr)
    hull(p, tones, pts)

def disc(p, tones, c, axis, r, th, n=8):
    c = Vector(c); ax = Vector(axis).normalized(); tube(p, tones, c - ax * th / 2, c + ax * th / 2, r, n)

def ring(p, tones, c, r_in, r_out, z0, z1, n=8):
    """octagonal ring band (n hull segments) between radii r_in..r_out, z0..z1"""
    c = Vector(c)
    for k in range(n):
        a0 = 2 * math.pi * (k + 0.5) / n; a1 = 2 * math.pi * (k + 1.5) / n
        pts = []
        for a in (a0, a1):
            for rr in (r_in, r_out):
                for z in (z0, z1): pts.append(c + Vector((math.cos(a) * rr, math.sin(a) * rr, z)))
        hull(p, tones, pts)

# ---------------------------------------------------------------- 1 TITLE BELT (open upright ring, plate to the front)
o = prop("TitleBelt")
RR, ARC, N = 0.95, math.radians(300), 22
RX = 1.75                                # oval: 3.5 wide like the sheet's 4.5-stud belt curled open
zc = 0.62
def bpos(t, r=RR):                       # t 0 = front centre (-Y), +-ARC/2 = the open ends at the back
    return Vector((math.sin(t) * r * RX / RR, -math.cos(t) * r, 0))
for k in range(N):
    t0 = -ARC / 2 + ARC * k / N; t1 = -ARC / 2 + ARC * (k + 1) / N
    pts = []
    for t in (t0, t1):
        h = 0.6 + 0.5 * max(0, 1 - abs(t) / 0.9)              # strap widens to 1.1 behind the centre plate
        for r in (RR - 0.04, RR + 0.04):
            for z in (zc - h / 2, zc + h / 2): pts.append(o + bpos(t, r) + Vector((0, 0, z)))
    hull("TitleBelt", LEA, pts)
def plate(t, across, th, tones, z=zc, n=8):
    nrm = Vector((math.sin(t) / RX, -math.cos(t) / RR, 0)).normalized()          # ellipse normal
    c = o + bpos(t, RR + 0.04) + nrm * th / 2 + Vector((0, 0, z))
    disc("TitleBelt", tones, c, nrm, across / 2 / math.cos(math.pi / n), th, n)
plate(0, 1.3, 0.1, GOLD); plate(0, 1.02, 0.16, GOLD, n=8); plate(0, 0.55, 0.22, GOLD, n=8)
disc("TitleBelt", flat("Gem"), o + bpos(0, RR + 0.04) + Vector((0, -0.25, zc)), (0, -1, 0), 0.12, 0.06, 8)
for s in (-1, 1):
    for a, w in ((38, 0.6), (62, 0.5)):
        plate(s * math.radians(a), w, 0.12, GOLD); plate(s * math.radians(a), w * 0.66, 0.18, GOLD, n=8)
    t = s * (ARC / 2 - 0.08)
    c = o + bpos(t, RR + 0.06) + Vector((0, 0, zc)); box("TitleBelt", GOLD, c, (0.16, 0.16, 0.5))

# ---------------------------------------------------------------- 2 GOAL PLINTH (octagonal tiers, LED groove, gold band)
o = prop("GoalPlinth")
z = 0
for i, (r, h) in enumerate(((1.75, 0.6), (1.4, 0.5), (1.05, 0.45))):
    if i == 0:
        tube("GoalPlinth", CHAR, o + Vector((0, 0, 0)), o + Vector((0, 0, 0.28)), r)
        tube("GoalPlinth", flat("LED"), o + Vector((0, 0, 0.28)), o + Vector((0, 0, 0.36)), r - 0.06)
        tube("GoalPlinth", CHAR, o + Vector((0, 0, 0.36)), o + Vector((0, 0, h)), r)
    else:
        tube("GoalPlinth", CHAR, o + Vector((0, 0, z)), o + Vector((0, 0, z + h)), r)
    if i == 1: tube("GoalPlinth", GOLD, o + Vector((0, 0, z + h - 0.06)), o + Vector((0, 0, z + h)), r + 0.02)
    z += h
tube("GoalPlinth", BLK, o + Vector((0, 0, z)), o + Vector((0, 0, z + 0.75)), 0.42, r2=0.5); z += 0.75
tube("GoalPlinth", CHAR, o + Vector((0, 0, z)), o + Vector((0, 0, z + 0.18)), 1.3, r2=1.4)
tube("GoalPlinth", GOLD, o + Vector((0, 0, z + 0.18)), o + Vector((0, 0, z + 0.22)), 1.42)
tube("GoalPlinth", BLK, o + Vector((0, 0, z + 0.22)), o + Vector((0, 0, z + 0.24)), 1.22)
PLINTH_TOP = z + 0.24

# ---------------------------------------------------------------- 3 SNAKE PLANT (tall pot, 7 sword leaves)
o = prop("SnakePlant")
tube("SnakePlant", BLK, o + Vector((0, 0, 0)), o + Vector((0, 0, 1.48)), 0.62, r2=0.75)
tube("SnakePlant", GOLD, o + Vector((0, 0, 1.48)), o + Vector((0, 0, 1.6)), 0.78)
disc("SnakePlant", flat("Soil"), o + Vector((0, 0, 1.5)), (0, 0, 1), 0.7, 0.04)
for k in range(9):
    a = k * 2 * math.pi / 9 + R.uniform(-0.2, 0.2); rr = 0.12 if k else 0.0
    h = 2.2 + 1.2 * ((k * 3) % 7) / 6
    base = o + Vector((math.cos(a) * rr * 2.2, math.sin(a) * rr * 2.2, 1.5))
    lean = Vector((math.cos(a), math.sin(a), 0)) * (0.12 + 0.1 * (k % 3)) * h
    face = Vector((-math.sin(a + 0.6), math.cos(a + 0.6), 0))
    w = 0.52; segs = [(0, 0.55), (0.45, 1.0), (0.8, 0.6), (1.0, 0.0)]
    for (t0, w0), (t1, w1) in zip(segs, segs[1:]):
        pts = []
        for t, ww in ((t0, w0), (t1, w1)):
            c = base + lean * t * t + Vector((0, 0, h * t)); nrm = face.cross(Vector((0, 0, 1)))
            for s in (-1, 1): pts.append(c + face * s * w * ww / 2)
            pts += [c + nrm * 0.035, c - nrm * 0.035]
        hull("SnakePlant", EDGE if k % 4 == 1 else LEAF, pts)

# ---------------------------------------------------------------- 4 FERN (low bowl, 12 arching blades)
o = prop("FernPlant")
tube("FernPlant", BLK, o + Vector((0, 0, 0)), o + Vector((0, 0, 0.15)), 0.5)
tube("FernPlant", BLK, o + Vector((0, 0, 0.15)), o + Vector((0, 0, 0.9)), 0.55, r2=1.1)
tube("FernPlant", GOLD, o + Vector((0, 0, 0.88)), o + Vector((0, 0, 0.95)), 1.12)
disc("FernPlant", flat("Soil"), o + Vector((0, 0, 0.88)), (0, 0, 1), 1.0, 0.04)
for k in range(12):
    a = k * 2 * math.pi / 12 + R.uniform(-0.15, 0.15); L = 1.5 + R.uniform(0, 0.4)
    d = Vector((math.cos(a), math.sin(a), 0)); side = Vector((-d.y, d.x, 0))
    pts_line = []
    for t in (0, 0.35, 0.7, 1.0):
        rise = 1.5 * t - 1.25 * t * t + (0.25 if k % 2 else 0)   # arch up, droop at the tip
        pts_line.append(o + Vector((0, 0, 0.9)) + d * (0.15 + L * t) + Vector((0, 0, rise * (0.9 + 0.3 * (k % 3) / 2))))
    wid = (0.1, 0.32, 0.26, 0.02)
    for i in range(3):
        pts = []
        for j in (i, i + 1):
            for s in (-1, 1): pts.append(pts_line[j] + side * s * wid[j] / 2)
            pts.append(pts_line[j] + Vector((0, 0, 0.03))); pts.append(pts_line[j] - Vector((0, 0, 0.03)))
        hull("FernPlant", FERN, pts)

# ---------------------------------------------------------------- 5 SIGN FRAME (wall sign, chamfered, gold bezel, LED edge)
o = prop("SignFrame")
W, H, D, C = 18.0, 4.5, 0.6, 0.9
def chamfer_rect(w, h, c):
    return [(-w / 2 + c, -h / 2), (w / 2 - c, -h / 2), (w / 2, -h / 2 + c), (w / 2, h / 2 - c), (w / 2 - c, h / 2), (-w / 2 + c, h / 2), (-w / 2, h / 2 - c), (-w / 2, -h / 2 + c)]
def slab(tones, w, h, c, y0, y1, zc=H / 2):
    hull("SignFrame", tones, [o + Vector((x, y, zc + zz)) for (x, zz) in chamfer_rect(w, h, c) for y in (y0, y1)])
slab(BLK, W, H, C, -D / 2 + 0.12, D / 2)                                    # body
slab(flat("BlkD"), W - 0.9, H - 0.9, C * 0.6, -D / 2 + 0.06, -D / 2 + 0.14)  # recessed face (text goes here)
# gold bezel: 8 bars around the outline, raised to the front
pts = chamfer_rect(W, H, C); inner = chamfer_rect(W - 0.44, H - 0.44, C * 0.8)
for i in range(8):
    a, b = pts[i], pts[(i + 1) % 8]; ai, bi = inner[i], inner[(i + 1) % 8]
    hull("SignFrame", GOLD, [o + Vector((x, y, H / 2 + zz)) for (x, zz) in (a, b, ai, bi) for y in (-D / 2 - 0.04, -D / 2 + 0.14)])
# LED edge: thin warm tube just inside the bezel
led = chamfer_rect(W - 0.62, H - 0.62, C * 0.7)
for i in range(8):
    a, b = led[i], led[(i + 1) % 8]
    tube("SignFrame", flat("LED"), o + Vector((a[0], -D / 2 + 0.02, H / 2 + a[1])), o + Vector((b[0], -D / 2 + 0.02, H / 2 + b[1])), 0.06, 6)

for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    box(nm, flat("Ref"), Vector((x, -30, 0.15)), (0.3, 0.3, 0.3))

# ---------------------------------------------------------------- objects, checks, renders, export
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob, do_unlink=True)
sc = bpy.context.scene; mats = {}; tris = {}
for (p, tone), (V, F) in G.items():
    name = f"{p}_{tone}" if not p.startswith("KitRef") else p
    me = bpy.data.meshes.new(name); me.from_pydata(V, [], F); me.validate()
    for pl in me.polygons: pl.use_smooth = False
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob)
    if tone not in mats:
        m = bpy.data.materials.new("AR_" + tone); m.use_nodes = True; h = PAL[tone]
        rgba = tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
        next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = rgba; m.diffuse_color = rgba; mats[tone] = m
    me.materials.append(mats[tone])
    if not p.startswith("KitRef"): tris[p] = tris.get(p, 0) + len(me.polygons)
total = sum(tris.values())
for p in PROPS: print(f"{p:12s} {tris[p]:5d} tris")
print("TOTAL", total, "objects", len(G), "plinth top", round(PLINTH_TOP, 3))
assert total < 6000 and max(tris.values()) < 1600, "kit over budget"
json.dump({"step": STEP, "props": PROPS, "tris": tris, "palette": PAL, "plinth_top": PLINTH_TOP}, open(os.path.join(HERE, "ArmRoom.json"), "w"), indent=1)

os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "FLAT"; sh.color_type = "MATERIAL"
sh.background_type = "VIEWPORT"; sh.background_color = (1, 0, 1)
sc.render.film_transparent = False; sc.view_settings.view_transform = "Standard"
cam.data.type = "ORTHO"; sc.render.resolution_x = sc.render.resolution_y = 420
for i, p in enumerate(PROPS):
    vs = [Vector(v) for (q, t), (V, F) in G.items() if q == p for v in V]
    lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs))); hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    c = (lo + hi) / 2; d = Vector((-0.75, -1, 0.6)).normalized()
    cam.location = c + d * 80; cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler(); cam.data.ortho_scale = (hi - lo).length * 1.05
    sc.render.filepath = os.path.join(HERE, "gate", f"ar_{i:02d}_{p}.png"); bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(cam, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "ArmRoom.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "ArmRoom.glb")))
