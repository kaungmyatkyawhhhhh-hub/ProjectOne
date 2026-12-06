# GYM ARC lift VFX (6 Dec, v2 built to the Gemini sheet). Models + animates the rep / CRITICAL effects in Blender.
# Skill: roblox-3d-model-from-sheet (owner: "ALWAYS USE THAT SKILL FOR BLENDER", VFX included):
#   design sheet  sheet/liftvfx_sheet_gemini.jpg (Gemini, exploded view + 4-frame timing strip)
#   build spec    sheet/build_spec.json (Gemini's numbers: sizes in studs, proportions, colours, triangle budget, timing)
# Exports:
#   mesh/GymArcLiftVFX.fbx   every piece as its own mesh (tinted + Neon / ForceField in Roblox), about 2 units across
#   lift_vfx_curves.json     the keyframed timing of every piece (scale xyz, alpha), sampled at 30 fps; the game plays
#                            these curves (Shared.VFX.LiftFX), so Blender is where the animation is designed
# Pieces: ShockRing (rounded crested torus), CrackDark + GroundCrack (the same forking cracks: wide dark edge + glowing
#         core), Crater (dented centre), Shard1-3 (bevelled floor slabs), AuraShellA/B (flame bulbs, 7 / 5 tongues),
#         SpeedLines (12 tapered blades), SweatDrop (flattened teardrop).
import bpy, bmesh, math, random, json, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else r"D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\VFX"
OUT_MESH = os.path.join(HERE, "mesh")
os.makedirs(OUT_MESH, exist_ok=True)
SPEC = json.load(open(os.path.join(HERE, "sheet", "build_spec.json")))["pieces"]
FPS = 60
random.seed(6122026)

scn = bpy.data.scenes.get("LiftVFX") or bpy.data.scenes.new("LiftVFX")
bpy.context.window.scene = scn
for o in list(scn.collection.all_objects):
    bpy.data.objects.remove(o, do_unlink=True)
scn.render.fps = FPS

def new_obj(name, bm, smooth=True):
    me = bpy.data.meshes.new(name)
    bmesh.ops.triangulate(bm, faces=bm.faces[:])  # (Open Cloud: concave n-gons failed once; triangles only)
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = smooth
    ob = bpy.data.objects.new(name, me)
    scn.collection.objects.link(ob)
    return ob

def lathe(bm, prof, seg, wobble=None, closed_top=False):
    rings = []
    for i in range(seg):
        a = 2 * math.pi * i / seg
        w = wobble(a) if wobble else 1
        rings.append([bm.verts.new((math.cos(a) * r * w, math.sin(a) * r * w, h)) for r, h in prof])
    for i in range(seg):
        A, B = rings[i], rings[(i + 1) % seg]
        for k in range(len(prof) - 1):
            bm.faces.new((A[k], B[k], B[k + 1], A[k + 1]))
    return rings

# ---------- ShockRing: inner/outer 0.56, height 0.125 of the width, steep inner face (72 deg), rounded crest, long tail ----------
def shock_ring():
    s = SPEC["ShockRing"]["proportions"]
    ri = s["inner_to_outer_radius_ratio"]          # 0.56
    h = 0.25                                         # 0.9 / 7.2 of the diameter -> 0.25 of the radius
    band = 1 - ri
    prof = [(ri, 0), (ri + band * 0.03, h * 0.45), (ri + band * 0.10, h * 0.85), (ri + band * 0.22, h),
            (ri + band * 0.38, h * 0.96), (ri + band * 0.58, h * 0.72), (ri + band * 0.80, h * 0.35), (1.0, 0.0),
            (ri + band * 0.5, -0.01), (ri, 0)]      # closed underside so it reads solid from low angles
    amp = s["wobble_amplitude_ratio"]
    bm = bmesh.new()
    lathe(bm, prof, 64, lambda a: 1 + amp * (0.6 * math.sin(a * 6) + 0.4 * math.sin(a * 11 + 1)))
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    return new_obj("ShockRing", bm)

# ---------- cracks: 7 main cracks + 9 branches as polylines, shared by the dark edge and the glowing core ----------
def crack_lines():
    g = SPEC["GroundCrack"]["proportions"]
    lines = []
    def walk(start, ang, length, width, depth):
        pts = [start.copy()]; p = start.copy(); steps = 5; seg = length / steps
        for s_ in range(steps):
            ang += random.uniform(-0.5, 0.5)
            p = p + Vector((math.cos(ang), math.sin(ang), 0)) * seg
            pts.append(p.copy())
        lines.append((pts, width))
        return pts, ang
    crater = g["crater_radius_pct"] / 100
    width = g["crack_width_pct_of_radius"] / 100
    mains = []
    for i in range(g["main_crack_count"]):
        a = 2 * math.pi * i / g["main_crack_count"] + random.uniform(-0.25, 0.25)
        mains.append(walk(Vector((math.cos(a), math.sin(a), 0)) * crater * 0.8, a, random.uniform(0.72, 0.8), width, 0))
    for b in range(g["branch_count"]):
        pts, ang = mains[b % len(mains)]
        k = random.choice((2, 3))
        walk(pts[k], ang + random.choice((-1, 1)) * random.uniform(0.6, 1.0), random.uniform(0.22, 0.34), width * 0.6, 1)
    return lines, crater

def ribbons(name, lines, scale, z):
    bm = bmesh.new()
    for pts, w in lines:
        n = len(pts)
        for i in range(n - 1):
            p0, p1 = pts[i], pts[i + 1]
            w0 = w * scale * (1 - i / (n - 1)) + 0.004
            w1 = w * scale * (1 - (i + 1) / (n - 1)) + 0.004
            d = p1 - p0
            nrm = Vector((-d.y, d.x, 0)).normalized()
            v = [bm.verts.new(p0 + nrm * w0 + Vector((0, 0, z))), bm.verts.new(p1 + nrm * w1 + Vector((0, 0, z))),
                 bm.verts.new(p1 - nrm * w1 + Vector((0, 0, z))), bm.verts.new(p0 - nrm * w0 + Vector((0, 0, z)))]
            bm.faces.new(v)
    return new_obj(name, bm, smooth=False)

def crater(radius):
    bm = bmesh.new()
    c = bm.verts.new((0, 0, -0.01)); ring = []; rim = []
    for i in range(16):
        a = 2 * math.pi * i / 16
        r = radius * random.uniform(0.85, 1.1)
        ring.append(bm.verts.new((math.cos(a) * r * 0.6, math.sin(a) * r * 0.6, -0.006)))
        rim.append(bm.verts.new((math.cos(a) * r, math.sin(a) * r, 0.0)))
    for i in range(16):
        j = (i + 1) % 16
        bm.faces.new((c, ring[i], ring[j]))
        bm.faces.new((ring[i], rim[i], rim[j], ring[j]))
    return new_obj("Crater", bm, smooth=False)

# ---------- Shards: bevelled slabs, length 1.2 : width 1 : thickness 0.38, bevel 14% ----------
def shard(name, seed, spec):
    random.seed(seed)
    sz = spec["outer_size_studs"]
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        v.co.x *= sz["width"] / sz["width"] * 1.0
        v.co.y *= sz["depth"] / sz["width"]
        v.co.z *= sz["height"] / sz["width"]
        v.co.x += random.uniform(-0.05, 0.05); v.co.y += random.uniform(-0.05, 0.05)  # chipped, not a perfect box
    bmesh.ops.bevel(bm, geom=bm.edges[:] + bm.verts[:], offset=spec["proportions"]["bevel_pct"] / 100 * 0.5, segments=1, affect="EDGES")
    return new_obj(name, bm, smooth=False)

# ---------- AuraShell: a flame bulb (widest at 38-42% height), open bottom, tongues licking up from the top ----------
def aura_shell(name, spec, seed):
    random.seed(seed)
    p = spec["proportions"]; sz = spec["outer_size_studs"]
    H = sz["height"] / (sz["width"] / 2)   # height in units of the radius
    widest = p["widest_point_pct_of_height"] / 100
    tongues = p["flame_tongue_count"]
    SEG, ROWS = 28, 10
    bm = bmesh.new(); grid = []
    for r in range(ROWS + 1):
        t = r / ROWS
        row = []
        for i in range(SEG):
            a = 2 * math.pi * i / SEG
            # bulb: 0.75 at the feet, 1.0 at `widest`, tapering to 0.12 at the top
            if t < widest: rad = 0.75 + 0.25 * math.sin(math.pi / 2 * t / widest)
            else: rad = 0.12 + 0.88 * math.cos(math.pi / 2 * (t - widest) / (1 - widest)) ** 1.3
            lick = max(0.0, math.sin(a * tongues + seed)) ** 3     # tongue lobes round the shell
            top = max(0.0, (t - 0.55) / 0.45)                       # tongues only in the top part
            z = t * H * (0.72 + 0.28 * lick * top * 1.6)
            rad *= 1 - 0.25 * lick * top
            row.append(bm.verts.new((math.cos(a) * rad, math.sin(a) * rad, z)))
        grid.append(row)
    for r in range(ROWS):
        for i in range(SEG):
            j = (i + 1) % SEG
            bm.faces.new((grid[r][i], grid[r][j], grid[r + 1][j], grid[r + 1][i]))
    return new_obj(name, bm)

# ---------- SpeedLines: 12 tapered blades (length : width 9.5) on a ring ----------
def speed_lines():
    sp = SPEC["SpeedLines"]; cnt = sp["proportions"]["blade_count"]
    H = sp["outer_size_studs"]["height"] / (sp["outer_size_studs"]["width"] / 2)
    bm = bmesh.new(); random.seed(77)
    for i in range(cnt):
        a = 2 * math.pi * i / cnt + random.uniform(-0.1, 0.1)
        L = H * random.uniform(0.75, 1.0); w = L / sp["proportions"]["blade_length_to_width_ratio"] / 2
        h0 = random.uniform(0, H - L)
        c = Vector((math.cos(a), math.sin(a), 0)); tg = Vector((-math.sin(a), math.cos(a), 0))
        v = [bm.verts.new(c + tg * w * 0.3 + Vector((0, 0, h0))), bm.verts.new(c + tg * w + Vector((0, 0, h0 + L * 0.35))),
             bm.verts.new(c + Vector((0, 0, h0 + L))), bm.verts.new(c - tg * w + Vector((0, 0, h0 + L * 0.35))),
             bm.verts.new(c - tg * w * 0.3 + Vector((0, 0, h0)))]
        bm.faces.new(v)
    return new_obj("SpeedLines", bm, smooth=False)

# ---------- SweatDrop: teardrop, tip 58% of the height, flattened front-to-back ----------
def sweat_drop():
    sp = SPEC["SweatDrop"]; sz = sp["outer_size_studs"]; tip = sp["proportions"]["tip_to_round_ratio"]
    bm = bmesh.new(); SEG, ROWS = 10, 9; rows = []
    for r in range(ROWS + 1):
        t = r / ROWS
        z = t * sz["height"] / (sz["width"] / 2)
        if t <= 1 - tip: rad = math.sin(math.pi / 2 * (1 - abs(t - (1 - tip)) / (1 - tip)) if t < 1 - tip else math.pi / 2)
        else: rad = (1 - (t - (1 - tip)) / tip) ** 1.4
        if t == 0: rad = 0
        if r == 0 or r == ROWS: rows.append([bm.verts.new((0, 0, z))])
        else: rows.append([bm.verts.new((math.cos(2 * math.pi * i / SEG) * rad, math.sin(2 * math.pi * i / SEG) * rad * sz["depth"] / sz["width"], z)) for i in range(SEG)])
    for i in range(SEG):
        bm.faces.new((rows[0][0], rows[1][(i + 1) % SEG], rows[1][i]))
        bm.faces.new((rows[-1][0], rows[-2][i], rows[-2][(i + 1) % SEG]))
    for r in range(1, ROWS - 1):
        for i in range(SEG):
            j = (i + 1) % SEG
            bm.faces.new((rows[r][i], rows[r][j], rows[r + 1][j], rows[r + 1][i]))
    return new_obj("SweatDrop", bm)

lines, crater_r = crack_lines()
g = SPEC["GroundCrack"]["proportions"]
objs = [shock_ring(),
        ribbons("CrackDark", lines, 1.0, 0.0), ribbons("GroundCrack", lines, g["dark_edge_vs_glowing_core_ratio"], 0.004), crater(crater_r)]
shards = SPEC.get("DebrisShard")
if isinstance(shards, list):
    objs += [shard("Shard%d" % (i + 1), i + 1, s) for i, s in enumerate(shards)]
else:
    objs += [shard("Shard%d" % i, i, {"outer_size_studs": {"width": 1.15, "height": 0.36, "depth": 0.95}, "proportions": {"bevel_pct": 14}}) for i in (1, 2, 3)]
objs += [aura_shell("AuraShellA", SPEC["PowerAura"]["Shell_A"], 0.0), aura_shell("AuraShellB", SPEC["PowerAura"]["Shell_B"], 1.7),
         speed_lines(), sweat_drop()]
mat = bpy.data.materials.get("VFXWhite") or bpy.data.materials.new("VFXWhite")
for i, o in enumerate(objs):
    o.data.materials.append(mat)
    o.location.x = (i - len(objs) / 2) * 2.8

# ---------- Animation (the sheet's timing strip: anticipation 0-0.14 s in the rep, impact 0.14-0.22, widen + shards
# 0.22-0.40, fading crack 0.40-0.75; here t = 0 is the impact) ----------
KEYS = {
    "ShockRing":   [(0, .2, .2, 1.4, 1), (5, .6, .6, 1.2, 1), (16, 1, 1, .8, .7), (24, 1.12, 1.12, .5, 0)],
    "CrackDark":   [(0, .25, .25, 1, 1), (5, 1, 1, 1, 1), (24, 1, 1, 1, 1), (44, 1, 1, 1, 0)],
    "GroundCrack": [(0, .25, .25, 1, 1), (5, 1, 1, 1, 1), (16, 1, 1, 1, .9), (44, 1, 1, 1, 0)],
    "Crater":      [(0, .4, .4, 1, 1), (4, 1, 1, 1, 1), (24, 1, 1, 1, 1), (44, 1, 1, 1, 0)],
    "Shard1":      [(0, 0, 0, 0, 1), (3, 1, 1, 1, 1), (30, .85, .85, .85, 1), (38, 0, 0, 0, 0)],
    "Shard2":      [(0, 0, 0, 0, 1), (4, 1, 1, 1, 1), (26, .85, .85, .85, 1), (34, 0, 0, 0, 0)],
    "Shard3":      [(0, 0, 0, 0, 1), (2, 1, 1, 1, 1), (32, .85, .85, .85, 1), (40, 0, 0, 0, 0)],
    "AuraShellA":  [(0, .9, .9, .1, 0), (8, 1, 1, .85, .6), (16, 1.04, 1.04, 1, .55), (26, 1.08, 1.08, 1.1, .4), (36, 1.15, 1.15, 1.2, 0)],
    "AuraShellB":  [(0, .8, .8, .1, 0), (9, .95, .95, .9, .5), (19, 1, 1, 1.05, .45), (28, 1.05, 1.05, 1.15, .3), (38, 1.1, 1.1, 1.25, 0)],
    "SpeedLines":  [(0, 1.2, 1.2, .2, 0), (4, 1, 1, 1, .8), (12, .9, .9, 1.4, .6), (20, .85, .85, 1.8, 0)],
    "SweatDrop":   [(0, .6, .6, 1.5, 1), (6, 1, 1, 1, 1), (22, .9, .9, 1.1, .8), (30, .6, .6, .6, 0)],
}
curves = {}
for o in objs:
    keys = KEYS[o.name]
    o["alpha"] = 1.0
    for f, sx, sy, sz, a in keys:
        o.scale = (sx, sy, sz); o["alpha"] = float(a)  # (float: an int first key made the property an int)
        o.keyframe_insert("scale", frame=f); o.keyframe_insert('["alpha"]', frame=f)
    last = keys[-1][0]
    samples = []
    for f in range(0, last + 1, 2):
        scn.frame_set(f)
        samples.append([round(f / FPS, 4), round(o.scale.x, 4), round(o.scale.y, 4), round(o.scale.z, 4), round(float(o["alpha"]), 4)])
    curves[o.name] = samples
scn.frame_set(0)
with open(os.path.join(HERE, "lift_vfx_curves.json"), "w") as fh:
    json.dump(curves, fh, separators=(",", ":"))

for o in objs:
    o.animation_data_clear(); o.scale = (1, 1, 1); o.location = (0, 0, 0)
bpy.ops.object.select_all(action="DESELECT")
for o in objs: o.select_set(True)
bpy.context.view_layer.objects.active = objs[0]
bpy.ops.export_scene.fbx(filepath=os.path.join(OUT_MESH, "GymArcLiftVFX.fbx"), use_selection=True, apply_unit_scale=True,
                         axis_forward="-Z", axis_up="Y", bake_anim=False, add_leaf_bones=False, mesh_smooth_type="FACE")
for i, o in enumerate(objs): o.location.x = (i - len(objs) / 2) * 2.8
tris = {o.name: sum(len(p.vertices) - 2 for p in o.data.polygons) for o in objs}
print("tris", tris, "total", sum(tris.values()))
