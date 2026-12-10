# GYM ARC FAIRY LIGHTS aura (Saturday wave 1, 12 Dec 2026): the C9 Christmas bulb charms.
# Skill: roblox-3d-model-from-sheet. Sheet: sheet_bulbs_gemini.jpg (Gemini). Profile measured from the sheet's RED bulb
# (max glass width 129 px = 1 stud): glass 1.35 tall, screw cap 0.43 tall x 0.54 wide (lip 0.59), loop 0.32.
# Smooth premium look (owner 6 Dec: worn cosmetics are not low-poly): 64 sides, smooth shading, 8 SOFT ridges on the glass
# (the sheet's top view), 4 screw ribs on the cap. Pieces (= Roblox MeshParts, coloured in Studio):
#   Shell (glass, see-through colour), Core (hot filament glow, Neon), Cap (brushed gold), Loop (gold ring).
# Run: "C:\Program Files\Blender Foundation\Blender 3.6\blender.exe" --background --factory-startup --python build_bulbs.py -- <outdir>
# Frame: 1 unit = 1 stud, Blender Z up, origin = the bulb's centre (the charm pivot).
import bpy, bmesh, math, os, sys, json
from mathutils import Vector

OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else os.path.dirname(os.path.abspath(__file__))
GATE = os.path.join(OUT, "gate"); os.makedirs(GATE, exist_ok=True)
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene
PX = 129.0
# sheet rows (y px) -> glass diameter (px); top of glass y=244, tip y=418
GLASS = [(244, 74), (252, 87), (260, 100), (268, 109), (276, 119), (284, 121), (292, 126), (300, 129), (316, 129), (324, 127),
         (332, 125), (340, 120), (348, 116), (356, 107), (364, 102), (372, 92), (380, 82), (388, 71), (396, 58), (404, 44), (412, 27), (418, 0)]
TOP_Y, TIP_Y = 148, 418
CY = (TOP_Y + TIP_Y) / 2            # the bulb's centre = origin
def z_of(y): return (CY - y) / PX
N = 36

def lathe(name, prof, ridges=0, depth=0.0, cap_top=True, cap_bot=True, n=None):
    N_ = n or N
    """prof: [(z, r)] top -> bottom. ridges: soft lobes around (radius x (1 + depth*cos))"""
    bm = bmesh.new()
    rings = []
    for z, r in prof:
        ring = []
        for i in range(N_):
            a = 2 * math.pi * i / N_
            rr = r * (1 + depth * math.cos(ridges * a)) if ridges else r
            ring.append(bm.verts.new((rr * math.cos(a), rr * math.sin(a), z)))
        rings.append(ring)
    for k in range(len(rings) - 1):
        for i in range(N_):
            j = (i + 1) % N_
            bm.faces.new((rings[k][i], rings[k][j], rings[k + 1][j], rings[k + 1][i]))
    if cap_top: bm.faces.new(list(reversed(rings[0])))
    if cap_bot: bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob)
    return ob

def smooth_profile(points, steps=2):
    out = []
    for k in range(len(points) - 1):
        (y0, d0), (y1, d1) = points[k], points[k + 1]
        for s in range(steps):
            t = s / steps
            out.append((y0 + (y1 - y0) * t, d0 + (d1 - d0) * t))
    out.append(points[-1])
    return out

# ---- Shell: the glass, 8 soft ridges, a round tip (last rings ease in so it isn't a spike) ----
prof = [(z_of(y), max(d, 0.0) / PX / 2) for y, d in smooth_profile(GLASS)]
prof[-1] = (prof[-1][0], 0.0)
tip = prof[-2]
prof[-1] = (tip[0] - 0.02, 0.0)
shell = lathe("Shell", prof[:-1] + [(prof[-1][0], 0.0001)], ridges=8, depth=0.035, cap_top=True, cap_bot=False)
# ---- Core: a hot glowing teardrop inside (about 45% of the glass) ----
CORE = [(268, 30), (276, 50), (288, 62), (300, 66), (316, 62), (332, 50), (346, 30), (354, 0)]   # a small soft glow, upper middle (the sheet's hot spot)
core_prof = [(z_of(y), d / PX / 2) for y, d in smooth_profile(CORE)]
core = lathe("Core", core_prof[:-1] + [(core_prof[-1][0], 0.0001)], cap_top=True, cap_bot=False, n=16)
# ---- Cap: screw base y 188..244, 4 rounded threads, a lip at the bottom ----
cap = []
for k in range(25):
    y = 188 + (244 - 188) * k / 24
    th = 0.5 + 0.5 * math.cos(2 * math.pi * 4 * (y - 196) / (236 - 196)) if 196 <= y <= 236 else 0.0
    d = 70 + 5 * th
    if y > 236: d = 76
    if y < 192: d = 62 + (y - 188) * 2
    cap.append((z_of(y), d / PX / 2))
capo = lathe("Cap", cap, n=28)
# ---- Loop: a ring standing on the cap ----
bpy.ops.mesh.primitive_torus_add(major_radius=0.105, minor_radius=0.032, major_segments=20, minor_segments=8,
                                 location=(0, 0, z_of(167)), rotation=(math.pi / 2, 0, 0))
loop = bpy.context.active_object; loop.name = "Loop"
for p in loop.data.polygons: p.use_smooth = True

parts = [shell, core, capo, loop]
tris = 0
for o in parts:
    o.data.calc_loop_triangles(); tris += len(o.data.loop_triangles)

# ---- materials (preview only; Roblox colours them) ----
def mat(name, col, emit=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*col, 1)
    if emit:
        b.inputs["Emission"].default_value = (*col, 1); b.inputs["Emission Strength"].default_value = emit
    b.inputs["Roughness"].default_value = 0.25
    return m
shell.data.materials.append(mat("glass", (0.85, 0.06, 0.05), 2.0))
core.data.materials.append(mat("core", (1.0, 0.75, 0.4), 6.0))
capo.data.materials.append(mat("gold", (0.75, 0.55, 0.22)))
loop.data.materials.append(mat("gold2", (0.75, 0.55, 0.22)))

# ---- gate: ortho side silhouette at the sheet's scale vs the sheet's red bulb ----
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"
W, H = 180, 285                       # the sheet crop x 200..380, y 140..425
cam.data.ortho_scale = max(W, H) / PX   # (ortho scale = the LONGER side)
cam.location = ((290 - 290) / PX, -10, (CY - (140 + H / 2)) / PX); cam.rotation_euler = (math.pi / 2, 0, 0)
cam.location.x = ((200 + W / 2) - 287.5) / PX   # the sheet bulb's centre line is x 287.5
sc.render.engine = "BLENDER_EEVEE"; sc.render.film_transparent = True
sc.render.resolution_x, sc.render.resolution_y = W, H
sc.world = bpy.data.worlds.new("w"); sc.world.color = (0.05, 0.05, 0.05)
sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun); sun.rotation_euler = (0.6, 0.3, 0.4)
sc.render.filepath = os.path.join(GATE, "side.png"); bpy.ops.render.render(write_still=True)
# a three-quarter preview
cam.data.type = "PERSP"; cam.data.lens = 70; cam.location = (2.2, -4.2, 1.2)
d = Vector((0, 0, 0)) - cam.location; cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
sc.render.resolution_x, sc.render.resolution_y = 600, 600
sc.render.filepath = os.path.join(GATE, "preview.png"); bpy.ops.render.render(write_still=True)

# ---- export ----
bpy.ops.object.select_all(action="DESELECT")
for o in parts: o.select_set(True)
glb = os.path.join(OUT, "FairyBulb.glb")
bpy.ops.export_scene.gltf(filepath=glb, use_selection=True, export_format="GLB", export_yup=True, export_apply=True, export_materials="NONE")
rep = {"tris": tris, "parts": {o.name: [round(v, 3) for v in o.dimensions] for o in parts}}
json.dump(rep, open(os.path.join(OUT, "build_report.json"), "w"), indent=1)
print("REPORT", rep)
