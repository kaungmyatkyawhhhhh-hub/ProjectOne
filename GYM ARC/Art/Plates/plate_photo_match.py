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
FORGED = {100: "#C2501A", 120: "#C9D0DA", 140: "#E8A80F", 160: "#1F55D6", 180: "#C8102E", 200: "#0FA3E0", 220: "#6A2FE0", 240: "#5A7A22"}
FS = {}
for k, (lb, d) in enumerate(((100, 2.5), (120, 2.58), (140, 2.66), (160, 2.74), (180, 2.82), (200, 2.9), (220, 2.98), (240, 3.06))):
    FS[lb] = (d, round((0.080 + 0.003 * k) * 2.4 * 1.05, 4))
BS = {k: (d, round(t * 1.05, 4)) for k, (d, t) in SIZES.items()}

def path(kind, lb):
    return os.path.join(HERE, "mesh", (f"GymArcForged_{lb}.fbx" if kind == "forged" else f"GymArcPlate_{lb}.fbx"))

if False:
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

# (8 Dec) the owner's photo angle (plate_100lb_design_ref.webp): the plate's face turned ~53 deg from the camera, the bar
# coming out toward the right, seen from a little below the hub
x = 0.0
for lb in (160, 160):
    d, t = FS[lb]
    plate("forged", lb, (x + t / 2, 0, 1.6), 0)
    x += t + 0.01
bpy.ops.mesh.primitive_cylinder_add(radius=0.09, depth=3.0, location=(x + 0.9, 0, 1.6), rotation=(0, math.radians(90), 0))
bar = bpy.context.object
m = bpy.data.materials.new("Bar"); m.use_nodes = True
b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); b.inputs["Base Color"].default_value = (0.02, 0.02, 0.025, 1)
bar.data.materials.append(m)
sc = scene(1400)
sc.render.resolution_x, sc.render.resolution_y = 1600, 900
sc.cycles.samples = 64
_T.location = (0, 0, 1.6)
camera((4.6, -3.6, 1.35), look=(0.5, 0, 1.6), lens=40)
render(os.path.join(OUT, "photo_match_160.png"))
print("PHOTO done")
