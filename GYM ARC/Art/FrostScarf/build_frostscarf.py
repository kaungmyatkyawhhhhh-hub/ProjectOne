# GYM ARC FROST SCARF (7 Dec 2026, WINTER LIFTS: the Blizzard Climb's step 1, 400 Candy Canes; replaces the Blizzard
# Boss title after titles were removed from the game).
# Skill: roblox-3d-model-from-sheet (wearable = smooth premium UGC, not low-poly).
# Sheets: frostscarf_turnaround.jpg (FRONT + TOP views win; the SIDE view disagrees with them), frostscarf_exploded.jpg.
# One object per exploded-sheet part: Wrap, Knot, Tails, Stripes, Fringe, PinRim, PinGem.
# Run: "C:\Program Files\Blender Foundation\Blender 3.6\blender.exe" --background --factory-startup --python build_frostscarf.py -- <outdir>
# Frame: 1 unit = 1 stud. Origin = UpperTorso NeckAttachment (top centre of the torso). Blender Z = up, +Y = chest front.
import bpy, math, os, sys, json
from mathutils import Vector

OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else os.path.dirname(os.path.abspath(__file__))
GATE = os.path.join(OUT, "gate"); os.makedirs(GATE, exist_ok=True)
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene

# ---- numbers (sheet FRONT view: wrap 352 px wide = WRAP_W studs; tails measured in the same px) ----
WRAP_W = 1.46            # outer width of the neck wrap (inner ~0.78: an R15 neck + collar room)
PX = WRAP_W / 352.0
R_MAJ = 0.56             # ring centre radius
A_RAD, B_VERT = 0.19, 0.27   # tube half-thickness (radial) / half-height
Z_WRAP = 0.10            # ring centre above the neck attachment
TILT = 0.05              # front lower / back higher
TAIL_W, TAIL_T = 0.48, 0.085
TAILS = [  # x at the top (image-left = +X when looking from the front), drop below the wrap (px from the sheet), side lean
    {"name": "Long", "x": 0.33, "len": 250 * PX * 1.0, "lean": 0.05, "start_z": -0.04},
    {"name": "Short", "x": -0.27, "len": 230 * PX * 0.92, "lean": -0.04, "start_z": -0.08},
]

def make_obj(name, verts, faces, smooth=True, angle=60):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], [], faces)
    me.validate(); me.update()
    ob = bpy.data.objects.new(name, me)
    sc.collection.objects.link(ob)
    for p in me.polygons: p.use_smooth = smooth
    me.use_auto_smooth = True
    me.auto_smooth_angle = math.radians(angle)
    return ob

def merged(name, parts, smooth=True, angle=60):
    vs, fs = [], []
    for v, f in parts:
        o = len(vs); vs += v; fs += [tuple(i + o for i in face) for face in f]
    return make_obj(name, vs, fs, smooth, angle)

# ---------------- NECK WRAP: a puffy torus, a soft crease round its outer middle (the sheet's two-layer look) ----------------
def wrap_point(phi, th, grow=1.0):
    # phi round the neck (0 = front +Y), th round the tube (0 = outward)
    crease = 1 - 0.10 * math.exp(-(th / 0.33) ** 2)                 # the outer crease between the two puffs
    fold = 1 + 0.035 * math.sin(5 * phi + 0.6) + 0.02 * math.sin(9 * phi)
    a, b = A_RAD * crease * fold * grow, B_VERT * fold * grow
    r = R_MAJ + a * math.cos(th)
    z = Z_WRAP + b * math.sin(th) - TILT * math.cos(phi)
    return Vector((r * math.sin(phi), r * math.cos(phi), z))

def torus(n_phi=64, n_th=22, grow=1.0):
    vs, fs = [], []
    for i in range(n_phi):
        phi = 2 * math.pi * i / n_phi
        for j in range(n_th):
            vs.append(wrap_point(phi, 2 * math.pi * j / n_th, grow))
    for i in range(n_phi):
        for j in range(n_th):
            a = i * n_th + j; b = i * n_th + (j + 1) % n_th
            c = ((i + 1) % n_phi) * n_th + (j + 1) % n_th; d = ((i + 1) % n_phi) * n_th + j
            fs.append((a, b, c, d))
    return vs, fs
wrap = make_obj("Wrap", *torus())

# ---------------- KNOT: a squashed puffy ball over the long tail's top, at the front ----------------
def blob(c, rx, ry, rz, n=24, m=16, wob=0.06):
    vs, fs = [], []
    for i in range(m + 1):
        v = math.pi * i / m
        for j in range(n):
            u = 2 * math.pi * j / n
            k = 1 + wob * math.sin(3 * u) * math.sin(v)
            vs.append(Vector((c[0] + rx * k * math.sin(v) * math.cos(u), c[1] + ry * k * math.sin(v) * math.sin(u), c[2] + rz * math.cos(v))))
    for i in range(m):
        for j in range(n):
            a = i * n + j; b = i * n + (j + 1) % n; c2 = (i + 1) * n + (j + 1) % n; d = (i + 1) * n + j
            fs.append((a, d, c2, b))
    return vs, fs
KNOT_C = (TAILS[0]["x"] - 0.02, R_MAJ + 0.07, Z_WRAP - 0.06)
knot = make_obj("Knot", *blob(KNOT_C, 0.22, 0.14, 0.22))

# ---------------- TAILS: a soft rounded-rectangle ribbon swept down over the chest, flared at the end ----------------
def section(w, t, n=20):
    # rounded rectangle (superellipse) in (width, thickness)
    pts = []
    for k in range(n):
        u = 2 * math.pi * k / n
        cu, su = math.cos(u), math.sin(u)
        pts.append((w / 2 * math.copysign(abs(cu) ** 0.45, cu), t / 2 * math.copysign(abs(su) ** 0.7, su)))
    return pts

def tail_path(tl, s):
    x = tl["x"] + tl["lean"] * s
    y = R_MAJ + 0.02 + 0.16 * s + 0.05 * math.sin(math.pi * s)      # lies out over the chest
    z = tl["start_z"] - tl["len"] * s
    return Vector((x, y, z))

def sweep(tl, s0, s1, steps, grow=1.0, sec_n=20):
    vs, fs = [], []
    for i in range(steps + 1):
        s = s0 + (s1 - s0) * i / steps
        p = tail_path(tl, s)
        p2 = tail_path(tl, min(1, s + 0.01)); p1 = tail_path(tl, max(0, s - 0.01))
        T = (p2 - p1).normalized()
        N = T.cross(Vector((1, 0, 0))).normalized()     # thickness direction (towards the chest / out)
        B = N.cross(T).normalized()                     # width direction
        flare = 1 + 0.16 * s ** 2
        ripple = 1 + 0.03 * math.sin(7 * s * math.pi)
        for (w, t) in section(TAIL_W * flare * ripple * grow, TAIL_T * grow, sec_n):
            vs.append(p + B * w + N * t)
    n = sec_n
    for i in range(steps):
        for j in range(n):
            a = i * n + j; b = i * n + (j + 1) % n; c = (i + 1) * n + (j + 1) % n; d = (i + 1) * n + j
            fs.append((a, d, c, b))
    # caps
    for ring in (0, steps):
        ci = len(vs); vs.append(sum((vs[ring * n + j] for j in range(n)), Vector()) / n)
        for j in range(n):
            a, b = ring * n + j, ring * n + (j + 1) % n
            fs.append((a, b, ci) if ring == 0 else (b, a, ci))
    return vs, fs

tails = merged("Tails", [sweep(tl, 0.0, 1.0, 30) for tl in TAILS])
# two white STRIPE bands near each tail end: the same ribbon a little fatter over a short stretch
STRIPE_AT = [(0.80, 0.86), (0.89, 0.93)]
stripes = merged("Stripes", [sweep(tl, a, b, 4, grow=1.035) for tl in TAILS for a, b in STRIPE_AT])

# ---------------- FRINGE: 5 soft tassels on each tail end ----------------
def capsule(top, down, r, length, n=8, m=5):
    vs, fs = [], []
    rows = []
    # cylinder rings from the top down, then a hemisphere at the bottom
    prof = [(r * 0.9, 0.0), (r, -length * 0.25), (r, -length * 0.75)]
    for k in range(1, m + 1):
        a = math.pi / 2 * k / m
        prof.append((r * math.cos(a), -length * 0.75 - r * math.sin(a)))
    for rr, zz in prof:
        ring = []
        for j in range(n):
            u = 2 * math.pi * j / n
            vs.append(top + Vector((rr * math.cos(u), rr * math.sin(u), 0)) + down * (-zz))
            ring.append(len(vs) - 1)
        rows.append(ring)
    for i in range(len(rows) - 1):
        for j in range(n):
            fs.append((rows[i][j], rows[i + 1][j], rows[i + 1][(j + 1) % n], rows[i][(j + 1) % n]))
    return vs, fs
fr = []
for tl in TAILS:
    p = tail_path(tl, 1.0)
    w = TAIL_W * 1.16
    for k in range(5):
        off = (k - 2) / 4 * (w - 0.07)
        fr.append(capsule(p + Vector((off, 0, 0.01)), Vector((0, 0.03, -1)).normalized(), 0.036, 0.17))
fringe = merged("Fringe", fr)

# ---------------- SNOWFLAKE PIN on the knot: a gold hexagon rim + a six-arm ice gem ----------------
def prism(points2d, depth, centre, normal):
    # points in the plane facing `normal`; extrude toward +normal
    n = Vector(normal).normalized()
    up = Vector((0, 0, 1)); side = up.cross(n).normalized(); up = n.cross(side).normalized()
    c = Vector(centre)
    vs = [c + side * x + up * y for x, y in points2d] + [c + side * x + up * y + n * depth for x, y in points2d]
    k = len(points2d)
    fs = [tuple(range(k - 1, -1, -1)), tuple(range(k, 2 * k))]
    for i in range(k):
        fs.append((i, (i + 1) % k, k + (i + 1) % k, k + i))
    return vs, fs
pin_c = Vector(KNOT_C) + Vector((0, 0.115, 0.01))
hex_o = [(0.125 * math.cos(math.pi / 6 + i * math.pi / 3), 0.125 * math.sin(math.pi / 6 + i * math.pi / 3)) for i in range(6)]
pinrim = make_obj("PinRim", *prism(hex_o, 0.035, pin_c, (0, 1, 0.12)), smooth=False)
star = []
for i in range(12):
    a = math.pi / 2 + i * math.pi / 6
    rad = 0.098 if i % 2 == 0 else 0.042
    star.append((rad * math.cos(a), rad * math.sin(a)))
pingem = make_obj("PinGem", *prism(star, 0.05, pin_c + Vector((0, 0.025, 0.003)), (0, 1, 0.12)), smooth=False)

# ---------------- colours ----------------
COL = {"Wrap": "#7FC8F0", "Knot": "#7FC8F0", "Tails": "#7FC8F0", "Stripes": "#F4F8FF", "Fringe": "#DDF1FF", "PinRim": "#F2B51F", "PinGem": "#CFF3FF"}
def hexc(h):
    h = h.lstrip("#"); return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)) + (1,)
for ob in bpy.data.objects:
    m = bpy.data.materials.new(ob.name + "Mat"); m.use_nodes = True
    bsdf = next(nd for nd in m.node_tree.nodes if nd.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = hexc(COL[ob.name])
    m.diffuse_color = hexc(COL[ob.name])
    ob.data.materials.append(m)

# ---------------- report ----------------
tris = {ob.name: sum(len(p.vertices) - 2 for p in ob.data.polygons) for ob in bpy.data.objects}
mn = Vector((1e9,) * 3); mx = Vector((-1e9,) * 3)
for ob in bpy.data.objects:
    for v in ob.data.vertices:
        mn = Vector(map(min, mn, v.co)); mx = Vector(map(max, mx, v.co))
rep = {"tris": tris, "total_tris": sum(tris.values()), "bbox_min": list(mn), "bbox_max": list(mx), "size": list(mx - mn)}
json.dump(rep, open(os.path.join(OUT, "build_report.json"), "w"), indent=1)
print("REPORT", json.dumps(rep))

# ---------------- gate renders on magenta: FRONT (as the sheet), TOP, SIDE, 3/4 ----------------
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "MATERIAL"
sc.render.film_transparent = False
if not sc.world: sc.world = bpy.data.worlds.new("W")
sc.world.color = (1, 0, 1)
sc.render.resolution_x = 800; sc.render.resolution_y = 800
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 2.2
ctr = (mn + mx) / 2
def shot(name, pos, rot):
    cam.location = ctr + Vector(pos); cam.rotation_euler = rot
    sc.render.filepath = os.path.join(GATE, name + ".png"); bpy.ops.render.render(write_still=True)
shot("front", (0, 5, 0), (math.pi / 2, 0, math.pi))
shot("side", (5, 0, 0), (math.pi / 2, 0, math.pi / 2))
shot("top", (0, 0, 5), (0, 0, math.pi))
shot("three_quarter", (3.0, 3.8, 1.6), (math.radians(72), 0, math.radians(142)))
bpy.data.objects.remove(cam, do_unlink=True)

bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "FrostScarf.glb"), export_format="GLB", use_selection=True, export_apply=True)
print("DONE")
