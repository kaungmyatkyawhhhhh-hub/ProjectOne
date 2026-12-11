# GYM ARC thumbnail blockout (9 Dec 2026). Grey R15-style rigs, stand-in props, final camera, 1920x1080.
# Run: blender -b -P blockout.py -- <out.png>
# Concept: big smug hero (front, right of centre) mid overhead lift, a huge plate-stacked barbell BENDING over his head,
# the floor cracking under his feet; a smaller shocked rival behind on the left. One hero, one thing (giant plates), one rival.
import bpy, sys, math
from mathutils import Vector, Euler

out = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else "//blockout.png"
bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene

def mat(name, col):
    m = bpy.data.materials.new(name); m.diffuse_color = (*col, 1); return m
GREY = mat("grey", (0.72, 0.72, 0.74)); DARK = mat("dark", (0.25, 0.25, 0.27)); FLOOR = mat("floor", (0.55, 0.55, 0.57))
CRACK = mat("crack", (0.08, 0.08, 0.09)); FACE = mat("face", (0.15, 0.15, 0.16))

def box(name, size, loc, rot=(0, 0, 0), parent=None, m=GREY):
    bpy.ops.mesh.primitive_cube_add(size=1)
    o = bpy.context.object; o.name = name
    o.scale = size; o.location = loc; o.rotation_euler = Euler([math.radians(a) for a in rot])
    o.data.materials.append(m)
    bpy.ops.object.modifier_add(type="BEVEL"); o.modifiers[-1].width = 0.08; o.modifiers[-1].segments = 2
    if parent: o.parent = parent
    return o

def cyl(name, r, depth, loc, rot, parent=None, m=DARK, verts=40):
    bpy.ops.mesh.primitive_cylinder_add(radius=r, depth=depth, vertices=verts)
    o = bpy.context.object; o.name = name; o.location = loc; o.rotation_euler = Euler([math.radians(a) for a in rot])
    o.data.materials.append(m)
    if parent: o.parent = parent
    return o

def rig(name, at, scale, yaw, pose):
    root = bpy.data.objects.new(name, None); sc.collection.objects.link(root)
    root.location = at; root.scale = (scale,) * 3; root.rotation_euler = (0, 0, math.radians(yaw))
    P = lambda n, s, l, r=(0, 0, 0), m=GREY: box(f"{name}_{n}", s, l, r, root, m)
    if pose == "press":  # wide strong stance, both arms locked up over the head
        P("ULegL", (0.95, 1.0, 1.7), (-0.75, 0, 2.45), (0, -10, 0)); P("LLegL", (0.9, 0.95, 1.6), (-1.0, 0, 0.85), (0, -6, 0))
        P("ULegR", (0.95, 1.0, 1.7), (0.75, 0, 2.45), (0, 10, 0)); P("LLegR", (0.9, 0.95, 1.6), (1.0, 0, 0.85), (0, 6, 0))
        P("Hips", (2.0, 1.1, 0.7), (0, 0, 3.35))
        P("Torso", (2.9, 1.3, 2.3), (0, 0, 4.75), (4, 0, 0))
        P("Neck", (0.8, 0.8, 0.5), (0, 0, 6.0)); P("Head", (1.3, 1.2, 1.25), (0, -0.15, 6.7), (-6, 0, 0))
        P("Mouth", (0.6, 0.05, 0.12), (0.15, -0.78, 6.45), (0, 0, -10), FACE)  # smug smirk stand-in
        for s in (-1, 1):
            P(f"UArm{s}", (1.05, 1.05, 1.6), (s * 2.0, 0, 6.15), (0, s * 28, 0))
            P(f"LArm{s}", (0.95, 0.95, 1.5), (s * 2.45, 0, 7.55), (0, s * 6, 0))
            P(f"Hand{s}", (0.8, 0.8, 0.6), (s * 2.55, 0, 8.45))
    elif pose == "shock":  # small rival, hands on cheeks, leaning back
        for s in (-1, 1):
            P(f"ULeg{s}", (0.85, 0.9, 1.5), (s * 0.45, 0, 2.2)); P(f"LLeg{s}", (0.85, 0.9, 1.5), (s * 0.45, 0, 0.75))
            P(f"UArm{s}", (0.8, 0.8, 1.4), (s * 1.35, 0, 4.0), (0, -s * 25, 0))
            P(f"LArm{s}", (0.75, 0.75, 1.3), (s * 1.0, -0.4, 5.1), (-30, s * 40, 0))
        P("Torso", (2.0, 1.0, 2.0), (0, 0, 3.95), (-8, 0, 0))
        P("Head", (1.25, 1.15, 1.2), (0, 0.1, 5.65), (-12, 0, 0))
        P("Mouth", (0.35, 0.05, 0.45), (0, -0.52, 5.5), (-12, 0, 0), FACE)  # open "O"
    return root

hero = rig("Hero", (3.4, 0, 0), 1.6, -16, "press")
rival = rig("Rival", (-5.8, 6.0, 0), 1.0, 28, "shock")

# the barbell, BENT: a straight middle between the hands, outer sleeves sagging down, giant plate stacks
bar = bpy.data.objects.new("Barbell", None); sc.collection.objects.link(bar); bar.parent = hero
cyl("BarMid", 0.14, 5.4, (0, 0, 8.55), (0, 90, 0), bar)
for s in (-1, 1):
    ang = 30  # sag
    cx, cz = s * (2.7 + 1.55 * math.cos(math.radians(ang))), 8.55 - 1.55 * math.sin(math.radians(ang))
    cyl(f"Sleeve{s}", 0.17, 3.4, (cx, 0, cz), (0, s * (90 + ang), 0), bar)
    for i in range(5):  # biggest plate inside, stack outward
        d = 3.35 + i * 0.32
        px, pz = s * (2.7 + (d - 2.7) * math.cos(math.radians(ang))), 8.55 - (d - 2.7) * math.sin(math.radians(ang))
        cyl(f"Plate{s}_{i}", 2.3 - i * 0.12, 0.28, (px, 0, pz), (0, s * (90 + ang), 0), bar)

# floor + cracks radiating from the hero's feet
bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 20, 0)); bpy.context.object.data.materials.append(FLOOR)
for k, (a, l) in enumerate([(10, 4.5), (60, 3.2), (115, 4.0), (165, 3.6), (215, 2.8), (290, 3.4), (335, 3.0)]):
    r = math.radians(a)
    box(f"Crack{k}", (l, 0.12, 0.04), (3.4 + math.cos(r) * l / 2, math.sin(r) * l / 2, 0.02), (0, 0, a), m=CRACK)

# camera: low, slightly left, wide lens so the plates loom
cam_d = bpy.data.cameras.new("Cam"); cam_d.lens = 22
cam = bpy.data.objects.new("Cam", cam_d); sc.collection.objects.link(cam); sc.camera = cam
cam.location = (0.2, -20.5, 3.6)
d = Vector((0.4, 0, 7.6)) - cam.location
cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()

sun = bpy.data.lights.new("Sun", "SUN"); sun.energy = 3
so = bpy.data.objects.new("Sun", sun); sc.collection.objects.link(so); so.rotation_euler = (math.radians(50), 0, math.radians(-30))
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "MATERIAL"
sc.display.shading.show_cavity = True; sc.display.shading.show_shadows = True
sc.world = bpy.data.worlds.new("W"); sc.world.color = (0.2, 0.21, 0.23)
sc.render.resolution_x, sc.render.resolution_y = 1920, 1080
sc.render.filepath = out
bpy.ops.render.render(write_still=True)
bpy.ops.wm.save_as_mainfile(filepath=out.replace(".png", ".blend"))
print("WROTE", out)
