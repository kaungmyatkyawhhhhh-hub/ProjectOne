# GYM ARC exposed spiral duct, 8-stud segment along local z (15 Dec 2026). Replaces the box ducts (2.2 x 1.4) at y 25.3.
# Seg = body + spiral seam ridges + joint flanges + hanger band with two threaded rods; SegD = same + drop diffuser underneath.
# Helpers from ../Benches/build_benches.py. Matte black (late-night look).
import bpy, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, "..", "Benches", "build_benches.py"), encoding="utf-8").read()
exec(src.split("# =========================================================== FLAT")[0])
PAL.update({"Duct": "#1C1E21", "Seam": "#25272B", "Hanger": "#3A3D42", "Grille": "#111214"})
R = 0.8

def segment(diffuser):
    cyl("Duct", (0, 0, -4.0), (0, 0, 4.0), R, 20)
    z = -3.5
    while z < 3.6:
        cyl("Seam", (0, 0, z - 0.03), (0, 0, z + 0.03), R + 0.02, 20); z += 0.7
    for z in (-3.95, 3.95): cyl("Seam", (0, 0, z - 0.05), (0, 0, z + 0.05), R + 0.05, 20)
    cyl("Hanger", (0, 0, -0.07), (0, 0, 0.07), R + 0.035, 20)
    for sx in (-1, 1):
        box("Hanger", (sx * (R + 0.06), 0.0, 0), (0.08, 0.2, 0.14), 0.01)
        cyl("Hanger", (sx * (R + 0.06), 0.1, 0), (sx * (R + 0.06), 2.6, 0), 0.03, 6)
        cyl("Hanger", (sx * (R + 0.06), 0.14, 0), (sx * (R + 0.06), 0.2, 0), 0.055, 6)
    box("Hanger", (0, 2.62, 0), (2.0, 0.08, 0.3), 0.01)
    if diffuser:
        cyl("Duct", (0, -R + 0.1, 2.0), (0, -R - 0.45, 2.0), 0.42, 16)
        cyl("Seam", (0, -R - 0.42, 2.0), (0, -R - 0.5, 2.0), 0.55, 20)
        for i, r in enumerate((0.5, 0.38, 0.26, 0.14)):
            cyl("Grille" if i % 2 == 0 else "Seam", (0, -R - 0.5, 2.0), (0, -R - 0.54 - 0.02 * i, 2.0), r, 16)

VAR, OX = "Seg", 0.0; segment(False)
VAR, OX = "SegD", 20.0; segment(True)
VAR, OX = "Ref", 0.0
for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    bpy.ops.mesh.primitive_cube_add(size=0.3, location=(x, -30, 0.15)); bpy.context.active_object.name = nm
src2 = src.split("mats = {}; tris = {}")[1].split("os.makedirs")[0]
exec("mats = {}; tris = {}" + src2)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "MATERIAL"
sh.show_cavity = True; sh.cavity_type = "BOTH"; sh.background_type = "VIEWPORT"; sh.background_color = (1, 0, 1)
sc.view_settings.view_transform = "Standard"; sc.render.resolution_x = 900; sc.render.resolution_y = 600; cam.data.lens = 35
t = Vector((20, 0, 0)); cam.location = t + Vector((5, -6, -2.5)); cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
sc.render.filepath = os.path.join(HERE, "gate", "duct.png"); bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(cam, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "Duct.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "Duct.glb")))
