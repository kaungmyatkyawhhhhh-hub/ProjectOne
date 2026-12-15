# GYM ARC heavy plates: review renders (line-up 3/4 + a close-up of the 1,000) for the unbiased review.
#   blender --background --python heavy_render.py -- [round]
import bpy, os, sys, math
HERE = os.path.dirname(os.path.abspath(__file__))
argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
ROUND = argv[0] if argv else "r1"
REV = os.path.join(HERE, "review"); os.makedirs(REV, exist_ok=True)
DIA = {300: 3.62, 400: 3.68, 500: 3.74, 750: 3.80, 1000: 3.88}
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
        t = nt.nodes.new("ShaderNodeTexImage"); t.image = bpy.data.images.load(os.path.join(HERE, "tex", f"heavy_{lb}_{kind}.png"))
        if non_color: t.image.colorspace_settings.name = "Non-Color"
        return t
    nt.links.new(img("color", False).outputs[0], p.inputs["Base Color"])
    nt.links.new(img("rough", True).outputs[0], p.inputs["Roughness"])
    nt.links.new(img("metal", True).outputs[0], p.inputs["Metallic"])
    nm = nt.nodes.new("ShaderNodeNormalMap"); nt.links.new(img("normal", True).outputs[0], nm.inputs["Color"]); nt.links.new(nm.outputs[0], p.inputs["Normal"])
    return m

obs = {}
for i, lb in enumerate(DIA):
    bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, "mesh", f"GymArcHeavy_{lb}.glb"))
    ob = bpy.context.selected_objects[0]
    ob.rotation_mode = "XYZ"
    ob.scale = (DIA[lb] * 1.5, DIA[lb], DIA[lb])   # PlateLook.VisualStretch: the game draws plates 1.5x thicker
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
for lb, ob in obs.items(): ob.location.y = (list(DIA).index(lb) - 2) * 4.2
shoot((24, -6, 5), (0, 0, 0), 32, f"{ROUND}_lineup.png")
for lb, ob in obs.items(): ob.hide_render = lb != 1000
obs[1000].location.y = 0
shoot((8.5, -4.0, 2.0), (0, 0, 0), 38, f"{ROUND}_close1000.png")
for lb, ob in obs.items(): ob.hide_render = lb != 500
obs[500].location.y = 0
shoot((2.2, -6.5, 1.6), (0, 0, 0), 40, f"{ROUND}_edge500.png")
print("RENDERED", ROUND)
