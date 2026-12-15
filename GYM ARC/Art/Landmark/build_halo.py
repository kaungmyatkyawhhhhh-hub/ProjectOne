# GYM ARC landmark "The ARC" (15 Dec 2026): suspended halo over the spine (centre world (0,16,-40), ceiling at +10).
# Ring: black steel box-section halo r 8 with a white LED channel underneath (Neon in Studio) and a brushed inner lip.
# Crest: double-sided disc at the centre, brass rim, GYM ARC plates (SurfaceGui) facing +z / -z. 4 ring cables + 2 crest cables.
import bpy, os, math
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, "..", "Benches", "build_benches.py"), encoding="utf-8").read()
exec(src.split("# =========================================================== FLAT")[0])
PAL.update({"Ring": "#1A1C1F", "LED": "#F2F4F8", "Brass": "#B08D57", "Cable": "#8A9098", "Crest": "#141517", "Plate": "#141517"})
VAR, OX = "Arc", 0.0

def ring(key, R, w, h, cy=0.0, n=64, axis="y", cz=0.0):
    """box-section ring: radius R (to section centre), section w (radial) x h (axial)"""
    bm = bmk(key); rings = []
    for i in range(n):
        a = 2 * math.pi * i / n; c, s = math.cos(a), math.sin(a); vs = []
        for (dr, dh) in ((-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)):
            r = R + dr
            p = (r * c, cy + dh, cz + r * s) if axis == "y" else (r * c, cy + r * s, cz + dh)
            vs.append(bm.verts.new(B(p)))
        rings.append(vs)
    for i in range(n):
        A, Bv = rings[i], rings[(i + 1) % n]
        for k in range(4): bm.faces.new((A[k], A[(k + 1) % 4], Bv[(k + 1) % 4], Bv[k]))

ring("Ring", 8.0, 0.7, 1.0)                      # main halo
ring("Ring", 8.0, 0.82, 0.12, cy=0.5)            # top cap lip
ring("LED", 8.0, 0.36, 0.06, cy=-0.52)           # LED channel underneath
ring("Brass", 7.62, 0.05, 0.5, cy=-0.1)          # thin brushed inner band (the one brass accent)
for i in range(4):                               # ring cables + clamps
    a = math.pi / 4 + i * math.pi / 2; x, z = 8.0 * math.cos(a), 8.0 * math.sin(a)
    cyl("Cable", (x, 0.5, z), (x, 10.0, z), 0.035, 6)
    box("Ring", (x, 0.62, z), (0.3, 0.2, 0.3), 0.03)
    cyl("Cable", (x, 9.85, z), (x, 10.0, z), 0.18, 10)
# crest: vertical disc facing +-z, brass rim, plates both sides
cyl("Crest", (0, 0, -0.16), (0, 0, 0.16), 2.6, 40)
ring("Brass", 2.68, 0.16, 0.4, axis="z")
for s in (-1, 1): box("Plate", (0, 0, s * 0.17), (4.3, 1.5, 0.02), 0.005)
for x in (-1.2, 1.2):
    cyl("Cable", (x, 2.3, 0), (x, 10.0, 0), 0.03, 6)
    cyl("Cable", (x, 9.85, 0), (x, 10.0, 0), 0.15, 10)
    box("Crest", (x, 2.35, 0), (0.18, 0.22, 0.4), 0.02)

VAR, OX = "Ref", 0.0
for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    bpy.ops.mesh.primitive_cube_add(size=0.3, location=(x, -30, 0.15)); bpy.context.active_object.name = nm
src2 = src.split("mats = {}; tris = {}")[1].split("os.makedirs")[0]
exec("mats = {}; tris = {}" + src2)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "MATERIAL"
sh.show_cavity = True; sh.background_type = "VIEWPORT"; sh.background_color = (1, 0, 1)
sc.view_settings.view_transform = "Standard"; sc.render.resolution_x = 900; sc.render.resolution_y = 600; cam.data.lens = 30
t = Vector((0, 0, 1)); cam.location = Vector((6, 22, -9)); cam.rotation_euler = (t - cam.location).to_track_quat("-Z", "Y").to_euler()
sc.render.filepath = os.path.join(HERE, "gate", "halo.png"); bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(cam, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "Halo.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "Halo.glb")))
