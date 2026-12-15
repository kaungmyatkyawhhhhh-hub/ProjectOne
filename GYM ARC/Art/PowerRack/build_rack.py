# GYM ARC power rack + lifting platform (15 Dec 2026). Fitted to the live SquatRack layout (machine-local, measured in Studio):
# posts x +-1.9, z 1.8 (front) / -1.0 (back), bottom y 0.24, top 8.05; bar y 5.35 z 1.55; plate peg y 1.33 z -1.0 x 2.2..3.3; platform 6x6 at z 0.6.
# Kept live in Studio: Bar, Body (plates), NumberFace, SpotPoints. Helpers come from ../Benches/build_benches.py.
# Spec (commercial 3x3 rack): 11-gauge 3x3 uprights with a hole ladder on front/back faces, top crossmembers, pull-up bar,
# J-hooks with UHMW, pipe safeties with pins, plate pegs, bolted joints, floor runners with gussets + rubber feet, badge;
# platform = oak centre boards + rubber side mats in a steel edge frame.
import bpy, os
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, "..", "Benches", "build_benches.py"), encoding="utf-8").read()
exec(src.split("# =========================================================== FLAT")[0])
PAL.update({"Oak": "#5A3E2B", "Mat": "#2A2B2E"})
VAR, OX = "Rack", 0.0
Y0, YT = 0.24, 8.05
PX, PZF, PZB = 1.9, 1.8, -1.0

def upright(x, z):
    tube("Frame", (x, Y0, z), (x, YT - 0.02, z), 0.3, 0.03)
    box("Plastic", (x, YT + 0.03, z), (0.32, 0.05, 0.32), 0.02)               # end cap
    y = 1.0
    while y <= 7.2 + 1e-6:
        for s in (-1, 1): cyl("Hole", (x, y, z + s * 0.151), (x, y, z + s * 0.142), 0.045, 6)
        y += 0.25
    box("Frame", (x, Y0 + 0.03, z), (0.55, 0.06, 0.55), 0.015)                 # base plate
    for dx in (-0.2, 0.2):
        for dz in (-0.2, 0.2): hexbolt((x + dx, Y0 + 0.06, z + dz), (0, 1, 0), 0.03)

for z in (PZF, PZB):
    for x in (-PX, PX): upright(x, z)
# floor runners (sides) + back floor crossmember, gussets, rubber feet, end caps
for x in (-PX, PX):
    tube("Frame", (x, Y0 + 0.1, -1.45), (x, Y0 + 0.1, 2.55), 0.3, 0.03, h=0.2)
    for zz in (-1.45, 2.55):
        box("Rubber", (x, Y0 + 0.0, zz - 0.15 * (1 if zz > 0 else -1)), (0.34, 0.04, 0.3), 0.01)
        box("Plastic", (x, Y0 + 0.1, zz + 0.015 * (1 if zz > 0 else -1)), (0.26, 0.16, 0.03), 0.008)
    for z in (PZF, PZB):
        for s in (-1, 1):
            hull("Frame", [(x + dx, Y0 + 0.2, z + s * 0.15) for dx in (-0.025, 0.025)] + [(x + dx, Y0 + 0.2, z + s * 0.5) for dx in (-0.025, 0.025)] + [(x + dx, Y0 + 0.55, z + s * 0.15) for dx in (-0.025, 0.025)])
tube("Frame", (-PX, Y0 + 0.1, PZB), (PX, Y0 + 0.1, PZB), 0.3, 0.03, h=0.2)
# top crossmembers + side tops, bolted
for z in (PZF, PZB): tube("Frame", (-PX - 0.15, YT - 0.15, z), (PX + 0.15, YT - 0.15, z), 0.3, 0.03)
for x in (-PX, PX): tube("Frame", (x, YT - 0.15, PZB), (x, YT - 0.15, PZF), 0.3, 0.03)
for x in (-PX, PX):
    for z in (PZF, PZB):
        sz = 1 if z > 0 else -1
        for dy in (-0.07, 0.07): hexbolt((x + 0.08 * (1 if x > 0 else -1), YT - 0.15 + dy, z + sz * 0.15), (0, 0, sz), 0.028)
# pull-up bar on front brackets
for x in (-1.2, 1.2):
    box("Frame", (x, YT - 0.15, PZF + 0.3), (0.06, 0.26, 0.5), 0.01)
    hexbolt((x + 0.03, YT - 0.15, PZF + 0.45), (1, 0, 0), 0.025)
cyl("Chrome", (-PX - 0.1, YT - 0.2, PZF + 0.45), (PX + 0.1, YT - 0.2, PZF + 0.45), 0.075, 14)
for s in (-1, 1): cyl("Plastic", (s * (PX + 0.1), YT - 0.2, PZF + 0.45), (s * (PX + 0.13), YT - 0.2, PZF + 0.45), 0.09, 14)
# J-hooks on the inner (-z) face of the front posts, cup under the bar
yb = 5.35 - 0.11 - 0.035
for x in (-PX, PX):
    zf = PZF - 0.15 - 0.015
    box("Steel", (x, 5.30, zf), (0.32, 0.55, 0.03), 0.01)
    zl = 1.55 - 0.17
    box("Steel", (x, yb - 0.02, (zf + zl) / 2), (0.32, 0.04, zf - zl), 0.01)
    box("Steel", (x, yb + 0.1, zl), (0.32, 0.28, 0.04), 0.012)
    box("Plastic", (x, yb + 0.02, (zf + zl) / 2), (0.28, 0.04, zf - zl - 0.04), 0.01)
    hexbolt((x, 5.45, zf - 0.015), (0, 0, -1), 0.03)
# pipe safeties through the front/back faces + pins
for x in (-PX, PX):
    cyl("Chrome", (x, 3.25, PZB - 0.4), (x, 3.25, PZF + 0.4), 0.065, 12)
    for z in (PZB - 0.35, PZF + 0.35):
        cyl("Steel", (x - 0.12, 3.25, z), (x + 0.12, 3.25, z), 0.022, 8)
        cyl("Plastic", (x + 0.12, 3.25, z), (x + 0.16, 3.25, z), 0.04, 10)
# plate pegs on the back posts' outer faces
for s in (-1, 1):
    x0 = s * (PX + 0.15)
    box("Frame", (x0 + s * 0.02, 1.33, PZB), (0.04, 0.4, 0.4), 0.01)
    cyl("Chrome", (x0 + s * 0.04, 1.33, PZB), (s * 3.45, 1.33, PZB), 0.1, 14)
    cyl("Steel", (x0 + s * 0.04, 1.33, PZB), (x0 + s * 0.12, 1.33, PZB), 0.15, 14)
    cyl("Plastic", (s * 3.45, 1.33, PZB), (s * 3.48, 1.33, PZB), 0.12, 14)
    for dy in (-0.14, 0.14): hexbolt((x0 + s * 0.04, 1.33 + dy, PZB + 0.14), (s, 0, 0), 0.022)
badge((0, YT - 0.15, PZF + 0.165))
# platform: steel edge frame, oak centre boards, rubber sides
PC, PH = 0.6, 0.22
box("Frame", (0, PH / 2 - 0.01, PC), (6.0, PH - 0.02, 6.0), 0.02)
for i in range(6):
    zz = PC - 2.94 + 0.49 * i + 0.245
    box("Oak", (0, PH - 0.005, zz), (3.2, 0.03, 0.47), 0.008)
for s in (-1, 1):
    box("Mat", (s * 2.35, PH - 0.005, PC), (1.42, 0.03, 5.9), 0.01)
    box("Frame", (s * 1.62, PH + 0.002, PC), (0.04, 0.03, 5.9), 0.005)

VAR, OX = "Ref", 0.0
for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    bpy.ops.mesh.primitive_cube_add(size=0.3, location=(x, -30, 0.15)); bpy.context.active_object.name = nm

src2 = src.split("mats = {}; tris = {}")[1].split("os.makedirs")[0]
exec("mats = {}; tris = {}" + src2)
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "MATERIAL"
sh.show_cavity = True; sh.cavity_type = "BOTH"; sh.background_type = "VIEWPORT"; sh.background_color = (1, 0, 1)
sc.view_settings.view_transform = "Standard"; sc.render.resolution_x = 900; sc.render.resolution_y = 700; cam.data.lens = 35
for nm, tgt, off in (("rack", (0, -0.6, 4.0), (8, -11, 5)), ("rack_close", (1.9, -1.6, 5.3), (1.4, -2.4, 0.6)), ("rack_base", (1.9, 1.0, 0.8), (2.0, -2.6, 1.2))):
    t = Vector(tgt); cam.location = t + Vector(off); cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(HERE, "gate", nm + ".png"); bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(cam, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "PowerRack.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "PowerRack.glb")))
