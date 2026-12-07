# LIFT FX contact sheet renders (7 Dec 2026, worker lift-fx): each set's CRITICAL moment at ~0.12 s, laid out the way
# LiftFX v3 spawns it (same sizes / offsets / colours in studs), around a 5-stud stand-in lifter. EEVEE, emission + bloom.
# Run AFTER build_liftfx_sets.py (it reads mesh/LiftFXSets.glb).
# Headless: blender.exe -b --factory-startup --python render_moments.py
import bpy, math, os, random
from mathutils import Vector, Euler

HERE = os.path.dirname(os.path.abspath(__file__))
GATE = os.path.join(HERE, "gate")
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, "mesh", "LiftFXSets.glb"))
LIB = {o.name: o for o in bpy.data.objects if o.type == "MESH"}
for o in LIB.values(): o.hide_render = True; o.location = (0, 0, -100)
scn = bpy.context.scene
try: scn.render.engine = "BLENDER_EEVEE"
except TypeError: scn.render.engine = "BLENDER_EEVEE_NEXT"
scn.eevee.use_bloom = True; scn.eevee.bloom_intensity = 0.08; scn.eevee.bloom_threshold = 1.2
scn.render.resolution_x, scn.render.resolution_y = 900, 900
scn.view_settings.view_transform = "Filmic"; scn.view_settings.look = "High Contrast"
w = bpy.data.worlds.new("W"); scn.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.06, 0.065, 0.08, 1); w.node_tree.nodes["Background"].inputs[1].default_value = 1

def mat(name, rgb, emit=0.0, alpha=1.0, metal=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Metallic"].default_value = metal; b.inputs["Roughness"].default_value = 0.35
    if emit:
        key = "Emission Color" if "Emission Color" in b.inputs else "Emission"
        b.inputs[key].default_value = (*rgb, 1); b.inputs["Emission Strength"].default_value = emit
    if alpha < 1:
        b.inputs["Alpha"].default_value = alpha; m.blend_method = "BLEND"; m.shadow_method = "NONE"; m.use_backface_culling = False
    return m

def hexc(h): return tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (0, 2, 4))

SETS = {
    "Frost": ("EAF8FF", "7FC6F0", "3E86C8", 5, "rise"), "Inferno": ("FFD27A", "FF6A1A", "B3201A", 6, "rise"),
    "Thunder": ("F4FCFF", "7FE6FF", "6A5CFF", 3, "strike"), "Galaxy": ("FFE9FF", "A77BFF", "3B1E7A", 5, "rise"),
    "Gold": ("FFF3C4", "FFC94D", "8A5A12", 6, "rise"),
}
made = []
def place(src, size_longest, loc, rot=(0, 0, 0), m=None, stretch=None):
    ob = LIB[src].copy(); ob.data = LIB[src].data; scn.collection.objects.link(ob); made.append(ob)
    ob.hide_render = False
    dims = LIB[src].dimensions
    k = size_longest / max(dims)
    ob.scale = (k, k, k) if not stretch else tuple(k * s for s in stretch)
    ob.rotation_euler = Euler(rot); ob.location = loc
    if m: ob.data = ob.data.copy(); ob.data.materials.clear(); ob.data.materials.append(m)
    return ob

# floor + lifter stand-in (Blender Z up = Roblox Y)
bpy.ops.mesh.primitive_plane_add(size=40, location=(0, 0, 0)); floor = bpy.context.object
floor.data.materials.append(mat("Floor", (0.16, 0.17, 0.2)))
def lifter():
    objs = []
    for loc, sc in (((0, 0, 1.0), (0.5, 0.35, 1.0)), ((0, 0, 3.0), (1.0, 0.55, 1.0)), ((0, 0, 4.5), (0.45, 0.45, 0.45)),
                    ((1.4, 0, 3.3), (0.35, 0.35, 0.9)), ((-1.4, 0, 3.3), (0.35, 0.35, 0.9))):
        bpy.ops.mesh.primitive_cube_add(location=loc); c = bpy.context.object; c.scale = sc
        c.data.materials.append(mat("Body", (0.55, 0.42, 0.33))); objs.append(c)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.12, depth=7, location=(0, 0, 4.6), rotation=(0, math.pi / 2, 0))
    bar = bpy.context.object; bar.data.materials.append(mat("Bar", (0.7, 0.7, 0.75), metal=1)); objs.append(bar)
    for x in (-3, 3):
        bpy.ops.mesh.primitive_cylinder_add(radius=1.1, depth=0.4, location=(x, 0, 4.6), rotation=(0, math.pi / 2, 0))
        p = bpy.context.object; p.data.materials.append(mat("Plate", (0.08, 0.08, 0.09))); objs.append(p)
    return objs
lifter()
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); scn.collection.objects.link(cam); scn.camera = cam
cam.data.lens = 35; cam.location = (11, -15, 9); cam.rotation_euler = (math.radians(66), 0, math.radians(36))
sun = bpy.data.objects.new("Sun", bpy.data.lights.new("Sun", "SUN")); scn.collection.objects.link(sun)
sun.data.energy = 2.5; sun.rotation_euler = (math.radians(50), 0, math.radians(30))

rnd = random.Random(7)
for key, (c1, c2, c3, nsp, mode) in SETS.items():
    for o in made: bpy.data.objects.remove(o, do_unlink=True)
    made.clear()
    C1, C2, C3 = hexc(c1), hexc(c2), hexc(c3)
    metal = key == "Gold"
    # ring at ~0.12 s: 0.8 of full size
    place(key + "_Ring", 8 * 0.8, (0, 0, 0.45), m=mat("R", C2, emit=1.2, alpha=0.75))
    place(key + "_Ring", 5.6 * 0.86, (0, 0, 0.3), m=mat("Rc", C1, emit=4.0, alpha=0.6))
    place(key + "_Floor", 8.6, (0, 0, 0.03), m=mat("F3", C3, emit=0.3))
    place(key + "_Floor", 8.2, (0, 0, 0.07), rot=(0, 0, 0.1), m=mat("F2", C2, emit=3.0))
    cam_a = math.atan2(cam.location.y, cam.location.x)  # (owner eye: never put spikes between the camera and the lifter)
    for i in range(nsp):
        a = cam_a + math.radians(60) + (i + 0.5) / nsp * math.radians(240)
        d = Vector((math.cos(a), math.sin(a), 0))
        if mode == "strike":
            h = 7
            ob = place(key + "_Spike", h, d * 3.6 + Vector((0, 0, h / 2)), rot=(0, 0, a + math.pi / 2), m=mat("S", C1, emit=5.0), stretch=(0.6, 1, 1))
        else:
            h = 2.4 + rnd.random() * 1.4
            ob = place(key + "_Spike", h, d * 2.9 + Vector((0, 0, h / 2 - 0.1)), rot=(0, 0.32, a), m=mat("S", C2, emit=0.6, metal=1.0 if metal else 0.0))
            import mathutils
            M = mathutils.Matrix.Rotation(a, 4, "Z") @ mathutils.Matrix.Rotation(0.32, 4, "Y")
            ob.rotation_euler = M.to_euler()
    for i in range(7):
        a = i / 7 * math.tau + rnd.random()
        r, z = 3 + rnd.random() * 3, 1.5 + rnd.random() * 3.5
        place(key + "_Bit", 0.9, (math.cos(a) * r, math.sin(a) * r, z), rot=(rnd.random() * 6, rnd.random() * 6, rnd.random() * 6),
              m=mat("B", C1, emit=2.0 if not metal else 0.3, metal=1.0 if metal else 0.0))
    # crit drive aura (outer + inner) + emblem over the head (set done, shown here for the sheet)
    place(key + "_Aura", 6.2 * 1.1, (0, 0, 3.2), m=mat("A", C2, emit=1.5, alpha=0.18))
    place(key + "_Emblem", 2.2, (0, 0, 7.3), rot=(math.pi / 2, 0, math.radians(36)), m=mat("E", C2, emit=2.5, metal=1.0 if metal else 0.0))
    scn.render.filepath = os.path.join(GATE, f"moment_{key}.png")
    bpy.ops.render.render(write_still=True)
print("done")
