# GYM ARC arm-wrestling room, part 2 (15 Dec 2026): the gold neon "ARM WRESTLING" sign on black marble, and the marble
# feature wall that carries the MOST WINS / WIN STREAK boards. Peer brief from the owner's Powerlifters shots (huge gold
# neon sign on black marble with gold veins), in the owner's Silver's Gym finish: subtle warm gold, not candy.
#   NeonLetters  channel letters: brushed-gold returns (sides) + a Neon face (Roblox Neon reads at graphics 1)
#   MarbleFascia 20.6 x 6.6 x 0.8 black marble slab over the room's gantry, gold veins proud on the front face
#   MarbleWall   14 x 9 x 0.8 black marble feature wall, veins on both faces, gold base + cap
# Frame as the other kits: X = width, -Y = FRONT (Roblox local +Z), Z = up, pieces at (i * STEP, 0, 0), KitRef markers.
# Headless: blender -b --factory-startup --python build_neon_marble.py -> NeonMarble.glb, NeonMarble.json, gate/nm_*.png
import bpy, bmesh, math, os, random, json
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
STEP = 30
R = random.Random(7)
PAL = {"Marble": "#141416", "Vein": "#B8924A", "GoldSide": "#8C6A2C", "Neon": "#F2C46A", "Cap": "#C9A04E", "Ref": "#FF00FF"}
PROPS = []
OBJS = []

def prop(name):
    PROPS.append(name); return Vector(((len(PROPS) - 1) * STEP, 0, 0))

def mesh_obj(name, V, F):
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in V], [], F); me.validate()
    for p in me.polygons: p.use_smooth = False
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob); OBJS.append(ob); return ob

def box_vf(c, s, V, F):
    o = len(V); c = Vector(c)
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1): V.append(c + Vector((sx * s[0] / 2, sy * s[1] / 2, sz * s[2] / 2)))
    for f in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)): F.append(tuple(o + i for i in f))

def veins(o, w, h, y, count, V, F, seed):
    """gold veins: wandering polylines across a w x h face at depth y (front = -y), 4-sided strips 0.05 wide"""
    r = random.Random(seed)
    for k in range(count):
        # spread across the slab, loose diagonals (-35 deg) with a little wander, like real Nero Marquina veins
        x = -w / 2 - 2 + (w + 4) * (k + r.uniform(0.1, 0.9)) / count; z = h + 0.5 if k % 3 else r.uniform(h * 0.3, h)
        ang = -0.62 + r.uniform(-0.25, 0.25)
        pts = [Vector((x, 0, z))]
        for _ in range(40):
            ang += r.uniform(-0.3, 0.3); ang = max(-1.1, min(-0.2, ang)); step = r.uniform(0.5, 1.2)
            x += math.cos(ang) * step; z += math.sin(ang) * step
            if z < 0 or x > w / 2 + 3: break
            pts.append(Vector((x, 0, z)))
        def clip(p): return Vector((max(-w / 2 + 0.05, min(w / 2 - 0.05, p.x)), 0, max(0.05, min(h - 0.05, p.z))))
        pts = [p for p in pts if -w / 2 + 0.05 < p.x < w / 2 - 0.05 and 0.05 < p.z < h - 0.05]
        pts = [p for i, p in enumerate(pts) if i == 0 or (p - pts[i - 1]).length > 0.05]
        if len(pts) < 2: continue
        wid = r.uniform(0.03, 0.07)
        for a, b in zip(pts, pts[1:]):
            d = (b - a).normalized(); n = Vector((-d.z, 0, d.x)) * wid / 2
            base = len(V)
            for p in (a - n, a + n, b + n, b - n): V.append(o + Vector((p.x, y, p.z)))
            F.append((base, base + 3, base + 2, base + 1) if y < 0 else (base, base + 1, base + 2, base + 3))  # outward: -Y on the front

def slab(name, w, h, d, both, vein_count, seed, cap=False):
    o = prop(name); V, F = [], []
    box_vf(o + Vector((0, 0, h / 2)), (w, d, h), V, F)
    mesh_obj(f"{name}_Marble", V, F)
    V, F = [], []
    veins(o, w, h, -d / 2 - 0.012, vein_count, V, F, seed)
    if both: veins(o, w, h, d / 2 + 0.012, vein_count, V, F, seed + 1)
    mesh_obj(f"{name}_Vein", V, F)
    V, F = [], []
    box_vf(o + Vector((0, 0, h + 0.06)), (w + 0.12, d + 0.12, 0.12), V, F)          # gold cap
    box_vf(o + Vector((0, 0, 0.06 if cap else -0.06)), (w + 0.12, d + 0.12, 0.12), V, F)  # gold base / bottom trim
    mesh_obj(f"{name}_Cap", V, F)

# ---------------------------------------------------------------- 1 NEON LETTERS
o = prop("NeonLetters")
cu = bpy.data.curves.new("txt", "FONT"); cu.body = "ARM\nWRESTLING"
try:
    cu.font = bpy.data.fonts.load("C:/Windows/Fonts/bahnschrift.ttf")
except Exception as e:
    print("font fallback", e)
cu.size = 3.7; cu.extrude = 0.14; cu.align_x = "CENTER"; cu.resolution_u = 3; cu.space_character = 1.06; cu.space_line = 0.92
tob = bpy.data.objects.new("txt", cu); bpy.context.scene.collection.objects.link(tob)
dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(tob.evaluated_get(dg))
bpy.data.objects.remove(tob, do_unlink=True)
bm = bmesh.new(); bm.from_mesh(me)
bmesh.ops.triangulate(bm, faces=bm.faces)
# stand it up: text +Z (its front) -> -Y, base on z 0, centred
for v in bm.verts: v.co = Vector((v.co.x, -v.co.z, v.co.y))
zs = [v.co.z for v in bm.verts]; xs = [v.co.x for v in bm.verts]
for v in bm.verts: v.co += Vector((-(min(xs) + max(xs)) / 2, 0, -min(zs))) + o
bm.normal_update()
Vf, Ff, Vs, Fs = [], [], [], []
for f in bm.faces:
    tgt = (Vf, Ff) if f.normal.y < -0.9 else (Vs, Fs)
    b = len(tgt[0]); push = Vector((0, -0.006, 0)) if tgt[0] is Vf else Vector()
    tgt[0].extend([v.co.copy() + push for v in f.verts]); tgt[1].append(tuple(b + i for i in range(len(f.verts))))
bm.free()
mesh_obj("NeonLetters_Neon", Vf, Ff); mesh_obj("NeonLetters_GoldSide", Vs, Fs)
TEXT_W = max(xs) - min(xs); TEXT_H = max(zs) - min(zs)

# ---------------------------------------------------------------- 2 MARBLE FASCIA, 3 MARBLE WALL
slab("MarbleFascia", 20.6, 6.6, 0.8, False, 8, 11)
slab("MarbleWall", 14.0, 9.0, 0.8, True, 7, 23, cap=True)

for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    V, F = [], []; box_vf(Vector((x, -30, 0.15)), (0.3, 0.3, 0.3), V, F); mesh_obj(nm, V, F)

# ---------------------------------------------------------------- materials, checks, renders, export
mats = {}
tris = {}
for ob in OBJS:
    tone = ob.name.split("_")[-1] if not ob.name.startswith("KitRef") else "Ref"
    if tone not in mats:
        m = bpy.data.materials.new("NM_" + tone); m.use_nodes = True; h = PAL[tone]
        rgba = tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
        next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = rgba; m.diffuse_color = rgba; mats[tone] = m
    ob.data.materials.append(mats[tone])
    if not ob.name.startswith("KitRef"):
        p = ob.name.split("_")[0]; tris[p] = tris.get(p, 0) + sum(len(pl.vertices) - 2 for pl in ob.data.polygons)
for p in PROPS: print(f"{p:13s} {tris[p]:5d} tris")
print("TOTAL", sum(tris.values()), "text", round(TEXT_W, 2), "x", round(TEXT_H, 2))
assert sum(tris.values()) < 9000
json.dump({"step": STEP, "props": PROPS, "tris": tris, "palette": PAL, "text_w": TEXT_W, "text_h": TEXT_H}, open(os.path.join(HERE, "NeonMarble.json"), "w"), indent=1)

sc = bpy.context.scene
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "FLAT"; sh.color_type = "MATERIAL"
sh.background_type = "VIEWPORT"; sh.background_color = (1, 0, 1); sc.view_settings.view_transform = "Standard"
cam.data.type = "ORTHO"; sc.render.resolution_x = 900; sc.render.resolution_y = 420
for i, p in enumerate(PROPS):
    c = Vector((i * STEP, 0, 3.5)); d = Vector((-0.3, -1, 0.15)).normalized()
    cam.location = c + d * 80; cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler(); cam.data.ortho_scale = 23
    sc.render.filepath = os.path.join(HERE, "gate", f"nm_{i:02d}_{p}.png"); bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(cam, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "NeonMarble.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "NeonMarble.glb")))
