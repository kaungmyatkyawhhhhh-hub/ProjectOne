# (8 Dec 2026, owner: "on plates like these, there is the texture on the sides too and its also thick, but in our game
# there is no texture on the side") close-up of the plate RIMS after the rim-UV fold (plate_mesh_v2.py) + x1.05 thickness:
#   * topology gate on every bumper + forged mesh
#   * check/rim_closeup.png: a loaded-bar stack like the owner's reference photo (3 plates a side, seen from the rim side)
#     and single plates turned edge-on, every design
#   blender --background --python plate_rim_check.py
import bpy, os, sys, math
HERE = r'D:/ObsidianOne/Claude+Obsidian/GYM ARC/Art/Plates'
src = open(os.path.join(HERE, "plate_gates_v2.py"), encoding="utf-8").read()
src = src.split("d, t = SIZES[LB]")[0]
sys.argv = [sys.argv[0]]
exec(compile(src, "plate_gates_v2", "exec"))
OUT = os.path.join(HERE, "check")
FORGED = {100: "#B4562A", 120: "#C9D0DA", 140: "#E3A81B", 160: "#4F72C2", 180: "#B3122B", 200: "#1A9FD0", 220: "#6B3FD0", 240: "#4F6130"}
FS = {}
for k, (lb, d) in enumerate(((100, 2.5), (120, 2.58), (140, 2.66), (160, 2.74), (180, 2.82), (200, 2.9), (220, 2.98), (240, 3.06))):
    FS[lb] = (d, round((0.080 + 0.003 * k) * 2.4 * 1.05, 4))
BS = {k: (d, round(t * 1.05, 4)) for k, (d, t) in SIZES.items()}

def path(kind, lb):
    return os.path.join(HERE, "mesh", (f"GymArcForged_{lb}.fbx" if kind == "forged" else f"GymArcPlate_{lb}.fbx"))

if not os.environ.get("NOGATES"):
    for kind, table in (("bumper", BS), ("forged", FS)):
        for lb, (d, t) in table.items():
            bpy.ops.wm.read_factory_settings(use_empty=True)
            print("TOPO", kind, lb, topo(load(path(kind, lb), d, t), 0.86 if kind == "forged" else 0.59))

bpy.ops.wm.read_factory_settings(use_empty=True)
def plate(kind, lb, loc, rot_z):
    d, t = (FS if kind == "forged" else BS)[lb]
    ob = load(path(kind, lb), d, t)
    if kind == "forged":
        COLS[lb] = FORGED[lb]
    material(ob, lb, kind=kind)
    ob.rotation_euler = (0, 0, math.radians(rot_z))
    ob.location = loc
    return ob, d, t

# row 1: a bar stack like the reference (240 camo x2 + 180 speckle, outer face toward +X, seen three-quarter from the rim)
x = 0.0
for kind, lb in (("forged", 240), ("forged", 240), ("forged", 180), ("forged", 100)):
    d, t = FS[lb]
    plate(kind, lb, (x + t / 2, 0, 1.6), 0)
    x += t + 0.01
bpy.ops.mesh.primitive_cylinder_add(radius=0.07, depth=3.2, location=(0.6, 0, 1.6), rotation=(0, math.radians(90), 0))
# row 2: single plates turned so face + rim both show
y = 4.0
for kind, lb in (("bumper", 45), ("forged", 100), ("forged", 140), ("forged", 160), ("forged", 200), ("forged", 220), ("forged", 240)):
    d, t = (FS if kind == "forged" else BS)[lb]
    plate(kind, lb, (y, 0, d / 2 + 0.02), 90 - 62)
    y += d * 0.62 + 0.3
sc = scene(1400)
sc.render.resolution_x, sc.render.resolution_y = 2800, 1100
sc.cycles.samples = 48
bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, 0))
fl = bpy.context.object
m = bpy.data.materials.new("F")
m.use_nodes = True
next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (0.03, 0.03, 0.035, 1)
fl.data.materials.append(m)
mid = y / 2
_T.location = (mid, 0, 1.4)
camera((mid + 1.0, -y * 0.55, 3.2), look=(mid, 0, 1.3), lens=50)
cam = bpy.context.scene.camera
cam.data.type = "ORTHO"
cam.data.ortho_scale = y + 0.8
render(os.path.join(OUT, "rim_closeup.png"))
print("RIM done")
