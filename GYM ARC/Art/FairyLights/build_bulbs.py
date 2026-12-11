# GYM ARC FAIRY LIGHTS aura (Saturday wave 1, 12 Dec 2026): the C9 Christmas bulb charms.
# Skill: roblox-3d-model-from-sheet. Sheet: sheet_bulbs_gemini.jpg (Gemini). Profile measured from the sheet's RED bulb
# (max glass width 129 px = 1 stud): glass 1.35 tall, screw cap 0.43 tall x 0.54 wide (lip 0.59), loop 0.32.
# LOW-POLY faceted (founder 10 Dec: charms are props; owner rule 28 Nov), <= 300 tris a bulb. Pieces (= Roblox MeshParts, coloured in Studio):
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

import random
random.seed(9)
# (10 Dec, founder: the bulbs are aura CHARMS = props, so the owner's LOW-POLY rule (28 Nov) applies, and many bulbs x many
# players = lag) faceted paper-craft build: 8-sided glass, 6-sided core, rings about a diameter apart, alternate rings
# turned half a step (triangle facets), flat shaded, ~5% seeded jitter, closed apexes (no open shells). <= 300 tris a bulb.
def strip(bm, prof, sides, apex_top=None, apex_bot=None, jitter=0.05, cap_top=False, cap_bot=False):
    rings = []
    for k, (z, r) in enumerate(prof):
        off = (k % 2) * 0.5
        ring = []
        for i in range(sides):
            a = 2 * math.pi * (i + off) / sides
            rr = r * (1 + random.uniform(-jitter, jitter))
            ring.append(bm.verts.new((rr * math.cos(a), rr * math.sin(a), z)))
        rings.append(ring)
    for k in range(len(rings) - 1):
        A, B = rings[k], rings[k + 1]
        for i in range(sides):
            j = (i + 1) % sides
            if k % 2 == 0:   # B is turned +half: B[i] sits between A[i] and A[j]
                bm.faces.new((A[i], A[j], B[i])); bm.faces.new((A[j], B[j], B[i]))
            else:            # A is turned +half: A[i] sits between B[i] and B[j]
                bm.faces.new((A[i], B[j], B[i])); bm.faces.new((A[i], A[j], B[j]))
    if apex_top is not None:
        t = bm.verts.new((0, 0, apex_top)); R = rings[0]
        for i in range(sides): bm.faces.new((t, R[(i + 1) % sides], R[i]))
    elif cap_top: bm.faces.new(list(reversed(rings[0])))
    if apex_bot is not None:
        b = bm.verts.new((0, 0, apex_bot)); R = rings[-1]
        for i in range(sides): bm.faces.new((b, R[i], R[(i + 1) % sides]))
    elif cap_bot: bm.faces.new(rings[-1])
def mk(name, fn):
    bm = bmesh.new(); fn(bm)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob); return ob
P = lambda pts: [(z_of(y), d / PX / 2) for y, d in pts]
# Shell: rings from the sheet profile (top 244 .. tip 418)
shell = mk("Shell", lambda bm: strip(bm, P([(244, 76), (262, 106), (290, 128), (322, 128), (354, 110), (386, 74)]), 8,
                                      apex_bot=z_of(418), cap_top=True))
# Core: the hot spot, upper middle
core = mk("Core", lambda bm: strip(bm, P([(278, 52), (302, 66), (330, 50)]), 6, apex_top=z_of(266), apex_bot=z_of(352), jitter=0.0))
# Cap: screw base as whole bands (narrow / wide / narrow / wide)
capo = mk("Cap", lambda bm: strip(bm, P([(188, 60), (198, 72), (212, 77), (226, 70), (238, 77), (246, 77)]), 8,
                                     cap_top=True, cap_bot=True, jitter=0.03))
# Loop: a 6 x 4 faceted ring on the cap
bpy.ops.mesh.primitive_torus_add(major_radius=0.105, minor_radius=0.034, major_segments=6, minor_segments=4,
                                 location=(0, 0, z_of(167)), rotation=(math.pi / 2, 0, 0))
loop = bpy.context.active_object; loop.name = "Loop"
for p in loop.data.polygons: p.use_smooth = False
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
