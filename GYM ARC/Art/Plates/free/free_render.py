# GYM ARC heavy plates: review renders (line-up 3/4 + a close-up of the 1,000) for the unbiased review.
#   blender --background --python free_render.py -- [round]
import bpy, os, sys, math
HERE = os.path.dirname(os.path.abspath(__file__))
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
ROUND = argv[0] if argv else "r1"
REV = os.path.join(HERE, "review"); os.makedirs(REV, exist_ok=True)
import sys as _s; _s.path.insert(0, HERE)
from free_spec import DIA
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
for eng in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE", "CYCLES"):
    try: sc.render.engine = eng; break
    except TypeError: pass
if sc.render.engine == "CYCLES": sc.cycles.samples = 64
sc.render.resolution_x, sc.render.resolution_y = 1600, 900
sc.render.film_transparent = True
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND"); bg.inputs[0].default_value = (0.16, 0.16, 0.18, 1); bg.inputs[1].default_value = 1.0

def mat(lb):
    m = bpy.data.materials.new(f"m{lb}"); m.use_nodes = True
    nt = m.node_tree; p = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    def img(kind, non_color):
        t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(os.path.join(HERE, "tex", f"free_{lb}_{kind}.png"))
        if non_color: t.image.colorspace_settings.name = "Non-Color"
        return t
    nt.links.new(img("color", False).outputs[0], p.inputs["Base Color"])
    nt.links.new(img("rough", True).outputs[0], p.inputs["Roughness"])
    nt.links.new(img("metal", True).outputs[0], p.inputs["Metallic"])
    nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(img("normal", True).outputs[0], nm.inputs["Color"]); nt.links.new(nm.outputs[0], p.inputs["Normal"])
    return m

obs = {}
for i, lb in enumerate(DIA):
    bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, "mesh", f"GymArcFree_{lb}.glb"))
    ob = bpy.context.selected_objects[0]
    ob.rotation_mode = "XYZ"
    ob.scale = (DIA[lb], DIA[lb], DIA[lb])   # the mesh's t/d already = the game's drawn thickness   # PlateLook.VisualStretch: the game draws plates 1.5x thicker
    ob.location = (0, (i - 2) * 1.15, 0)
    ob.data.materials.clear(); ob.data.materials.append(mat(lb))
    obs[lb] = ob

def light(name, loc, energy, color=(1, 1, 1), size=3):
    l = bpy.data.lights.new(name, "AREA"); l.energy = energy; l.color = color; l.size = size
    o = bpy.data.objects.new(name, l); o.location = loc; sc.collection.objects.link(o)
    d = o.location.normalized(); o.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
light("key", (6, -5, 6), 900, (1, 0.95, 0.88)); light("rim", (-4, 6, 3), 600, (0.75, 0.85, 1)); light("fill", (7, 4, -1), 200)

cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
def shoot(loc, target, lens, fn):
    cam.location = loc; cam.data.lens = lens
    from mathutils import Vector
    cam.rotation_euler = (Vector(target) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(REV, "_t.png"); bpy.ops.render.render(write_still=True)
    import subprocess
    subprocess.run(["python", "-c", "from PIL import Image;a=Image.open(r'%s').convert('RGBA');b=Image.new('RGBA',a.size,(14,14,17,255));b.alpha_composite(a);b.convert('RGB').save(r'%s')" % (os.path.join(REV, "_t.png"), os.path.join(REV, fn))])
# line-up: the plates stand side by side on Y, faces toward +X; camera 3/4 in front
ys = {45: -6.6, 35: -3.6, 25: -0.6, 10: 2.4, 5: 4.6, 100: 6.9}
for lb, ob in obs.items(): ob.location = (0, ys[lb], (DIA[lb] - 2.7) / 2)
shoot((16, 0.2, 3.4), (0, 0.15, -0.15), 34, f"{ROUND}_lineup.png")
for lb, ob in obs.items(): ob.hide_render = lb != 45
obs[45].location = (0, 0, 0)
shoot((6.2, -2.8, 1.4), (0, 0, 0), 38, f"{ROUND}_close45.png")
for lb, ob in obs.items(): ob.hide_render = lb not in (45, 25, 10, 5)
for k, xx in ((45, 0), (25, 0.26), (10, 0.49), (5, 0.73)): obs[k].location = (xx, 0, 0)
shoot((3.2, -5.2, 1.5), (0.5, 0, 0), 40, f"{ROUND}_stack.png")
print("RENDERED", ROUND)
