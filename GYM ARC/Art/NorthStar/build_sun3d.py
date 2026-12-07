# Star B v3 (7 Dec, founder: "if it's North Star FX it must be the mesh star"): a true 3D faceted sun.
# Faceted icosphere core + 12 long spikes (icosahedron vertices) + 20 short spikes (face centres), all centred on 0.
# Low-poly toon style (flat shaded, 4-sided spikes). Same outer radius as the old flat sun (0.625 studs).
import bpy, bmesh, math, os, random
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__)); random.seed(7)
bpy.ops.wm.read_factory_settings(use_empty=True)
def obj(name, bm):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o
ico = bmesh.new(); bmesh.ops.create_icosphere(ico, subdivisions=1, radius=1)
dirs12 = [v.co.normalized() for v in ico.verts]
dirs20 = [sum((v.co for v in f.verts), Vector()).normalized() for f in ico.faces]
ico.free()
core = bmesh.new(); bmesh.ops.create_icosphere(core, subdivisions=2, radius=0.31)
for v in core.verts: v.co *= 1 + random.uniform(-0.05, 0.05)
o_core = obj("NS_Sun3DCore", core)
rays = bmesh.new()
def spike(d, r0, r1, w):
    a = d.orthogonal().normalized(); b = d.cross(a).normalized()
    base = [rays.verts.new(d * r0 + (a * math.cos(t) + b * math.sin(t)) * w) for t in (0, math.pi / 2, math.pi, 1.5 * math.pi)]
    tip = rays.verts.new(d * r1)
    for i in range(4): rays.faces.new((base[i], base[(i + 1) % 4], tip))
    rays.faces.new(list(reversed(base)))
for d in dirs12: spike(d, 0.22, 0.66, 0.1)
for d in dirs20: spike(d, 0.24, 0.43, 0.055)
bmesh.ops.recalc_face_normals(rays, faces=rays.faces)
o_rays = obj("NS_Sun3DRays", rays)
for o in (o_core, o_rays): print("PART", o.name, len(o.data.polygons), "faces", [round(x, 3) for x in o.dimensions])
# look render
sc = bpy.context.scene
for o, col in ((o_core, (1, 0.96, 0.9, 1)), (o_rays, (0.78, 0.06, 0.18, 1))):
    m = bpy.data.materials.new(o.name); m.use_nodes = True
    next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = col
    o.data.materials.append(m)
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.location = (1.6, -2.2, 1.0); cam.rotation_euler = (math.radians(70), 0, math.radians(36))
L = bpy.data.objects.new("L", bpy.data.lights.new("L", "SUN")); sc.collection.objects.link(L); L.rotation_euler = (0.7, 0.2, 0.5); L.data.energy = 4
sc.render.resolution_x = sc.render.resolution_y = 512
try: sc.render.engine = "BLENDER_EEVEE"
except TypeError: pass
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
sc.render.filepath = os.path.join(HERE, "gate", "sun3d_look.png"); bpy.ops.render.render(write_still=True)
bpy.ops.object.select_all(action="DESELECT")
for o in (o_core, o_rays): o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "Sun3D.glb"), use_selection=True, export_format="GLB", export_yup=True, export_materials="NONE")
print("glb", os.path.getsize(os.path.join(HERE, "Sun3D.glb")))
