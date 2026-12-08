# (7 Dec 2026) Forged plates 100-240 rebuilt in the approved 5-45 moulded style. This script:
#   * runs the plate_gates_v2 topology gate (non-manifold, open edges outside the letter base, exact coplanar overlap)
#     and the backface render on every forged mesh
#   * renders ONE line-up of every plate (5 ... 75 bumpers, 100 ... 240 forged) with their real prints + finish, sizes to
#     scale, so the 100+ plates can be checked as the same set as 5-45
#   blender --background --python plate_lineup.py
import bpy, os, sys, math
HERE = r'D:/ObsidianOne/Claude+Obsidian/GYM ARC/Art/Plates'
src = open(os.path.join(HERE, "plate_gates_v2.py"), encoding="utf-8").read()
src = src.split("d, t = SIZES[LB]")[0]
sys.argv = [sys.argv[0]]
exec(compile(src, "plate_gates_v2", "exec"))

FORGED = {100: "#B4562A", 120: "#C9D0DA", 140: "#E3A81B", 160: "#4F72C2", 180: "#B3122B", 200: "#1A9FD0", 220: "#6B3FD0", 240: "#4F6130"}
FS = {}
for k, (lb, d) in enumerate(((100, 2.5), (120, 2.58), (140, 2.66), (160, 2.74), (180, 2.82), (200, 2.9), (220, 2.98), (240, 3.06))):
    FS[lb] = (d, round((0.080 + 0.003 * k) * 2.4 * 1.05, 4))   # (8 Dec: every plate x1.05 thick)
SIZES = {k: (d, round(t * 1.05, 4)) for k, (d, t) in SIZES.items()}
OUT = os.path.join(HERE, "check")

def mat(ob, kind, lb, hexcol, metal_min=0.0):
    global COLS
    COLS = dict(COLS)
    COLS[lb] = hexcol
    globals()["COLS"] = COLS
    material(ob, lb, kind=kind)

# ---- gates on the forged meshes ----
gate = []
for lb, (d, t) in ([] if os.environ.get('NOGATES') else FS.items()):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    ob = load(os.path.join(HERE, "mesh", f"GymArcForged_{lb}.fbx"), d, t)
    gate.append((lb, topo(ob)))
    sc = scene(240)
    material(ob, lb, backface=True)
    sc.cycles.samples = 4
    for k, loc in {"px": (6, 0, 0), "nx": (-6, 0, 0), "py": (0, 6, 0), "q": (4, -3, 2)}.items():
        camera(loc, ortho=d * 1.3)
        render(os.path.join(OUT, f"bf_f{lb}_{k}.png"))
for lb, g in gate:
    print("TOPO forged", lb, g)

# ---- the line-up ----
bpy.ops.wm.read_factory_settings(use_empty=True)
items = [("bumper", lb, os.path.join(HERE, "mesh", f"GymArcPlate_{lb}.fbx"), SIZES[lb]) for lb in (5, 10, 25, 35, 45, 55, 65, 75)]
items += [("forged", lb, os.path.join(HERE, "mesh", f"GymArcForged_{lb}.fbx"), FS[lb]) for lb in FS]
x = 0.0
obs = []
for kind, lb, path, (d, t) in items:
    ob = load(path, d, t)
    COLS[lb] = FORGED[lb] if kind == "forged" else COLS[lb]
    material(ob, lb, kind=kind)
    ob.rotation_euler = (0, 0, math.radians(90 - 25))   # face (+X) turned toward the camera (-Y), a little angled
    ob.location = (x + d / 2, 0, d / 2)
    x += d + 0.35
    obs.append(ob)
sc = scene(1600)
sc.render.resolution_x, sc.render.resolution_y = 3200, 760
sc.cycles.samples = 48
_T.location = (x / 2, 0, 1.2)
bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, 0))
fl = bpy.context.object
m = bpy.data.materials.new("F")
m.use_nodes = True
next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (0.03, 0.03, 0.035, 1)
fl.data.materials.append(m)
camera((x / 2, -x * 0.62, 2.2), look=(x / 2, 0, 1.25), lens=50)
cam = bpy.context.scene.camera
cam.data.type = "ORTHO"
cam.data.ortho_scale = x + 0.6
render(os.path.join(OUT, "lineup_all_plates.png"))
print("LINEUP done")
