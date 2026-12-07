"""Frost Titan HD ice TEST (7 Dec, owner rule: skins are not low-poly). Prototype only, NOT the build:
old FT_Shard / FT_Cluster (from mesh/FrostTitanVFX.glb) next to an HD shard + HD crystal cluster:
hexagonal crystal, 3-segment bevelled edges, a faceted pyramid tip, smooth-shaded body with sharp edge creases,
an inner glowing core (smaller copy) and baked-looking fracture planes inside. EEVEE glass + screen-space refraction.
usage: "C:\\Program Files\\Blender Foundation\\Blender 3.6\\blender.exe" -b --factory-startup --python test_hd_ice.py"""
import bpy, bmesh, math, os, random
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__))
random.seed(7)
bpy.ops.wm.read_factory_settings(use_empty=True)
scn = bpy.context.scene


def mat_ice():
    m = bpy.data.materials.new("HD_Ice"); m.use_nodes = True
    m.blend_method = "BLEND"; m.use_screen_refraction = True; m.show_transparent_back = False
    nt = m.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (0.55, 0.85, 1.0, 1)
    b.inputs["Roughness"].default_value = 0.06
    b.inputs["Transmission"].default_value = 0.92
    b.inputs["IOR"].default_value = 1.31
    b.inputs["Alpha"].default_value = 0.75
    # fresnel-ish rim: layer weight facing -> lighter edge tint
    lw = nt.nodes.new("ShaderNodeLayerWeight"); lw.inputs["Blend"].default_value = 0.35
    mix = nt.nodes.new("ShaderNodeMixRGB")
    mix.inputs[1].default_value = (0.25, 0.7, 1.0, 1); mix.inputs[2].default_value = (0.9, 0.98, 1.0, 1)
    nt.links.new(lw.outputs["Facing"], mix.inputs[0]); nt.links.new(mix.outputs[0], b.inputs["Base Color"])
    return m


def mat_emit(col, s):
    m = bpy.data.materials.new("Core"); m.use_nodes = True
    nt = m.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Emission"].default_value = (*col, 1); b.inputs["Emission Strength"].default_value = s
    b.inputs["Base Color"].default_value = (*col, 1)
    return m


def mat_flat(col):
    m = bpy.data.materials.new("Old"); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*col, 1); b.inputs["Roughness"].default_value = 0.5
    return m


ICE, CORE = mat_ice(), mat_emit((0.35, 0.85, 1.0), 4.0)


def crystal(h, r, sides=6, tip=0.32, twist=0.0, name="HD"):
    """hex prism with a pyramid tip, bevelled edges, a slight taper and seeded facet tilt (natural, not jitter-noise)"""
    bm = bmesh.new()
    rings = []
    for k, (z, s) in enumerate(((0, 0.86), (h * (1 - tip) * 0.5, 1.0), (h * (1 - tip), 0.97))):
        ring = []
        for i in range(sides):
            a = 2 * math.pi * i / sides + twist
            rr = r * s * (1 + 0.07 * math.sin(i * 2.3 + k))
            ring.append(bm.verts.new((rr * math.cos(a), rr * math.sin(a), z)))
        rings.append(ring)
    top = bm.verts.new((r * 0.08, -r * 0.05, h)); bot = bm.verts.new((0, 0, -0.02))
    for a, b in zip(rings, rings[1:]):
        for i in range(sides):
            bm.faces.new((a[i], a[(i + 1) % sides], b[(i + 1) % sides], b[i]))
    for i in range(sides):
        bm.faces.new((rings[-1][i], rings[-1][(i + 1) % sides], top))
        bm.faces.new((rings[0][(i + 1) % sides], rings[0][i], bot))
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); scn.collection.objects.link(o)
    bv = o.modifiers.new("bevel", "BEVEL"); bv.width = r * 0.09; bv.segments = 3; bv.limit_method = "ANGLE"
    bv.angle_limit = math.radians(25); bv.harden_normals = True
    o.data.use_auto_smooth = True; o.data.auto_smooth_angle = math.radians(35)
    for p in o.data.polygons: p.use_smooth = True
    o.data.materials.append(ICE)
    # inner glowing core: a thin crystal inside (reads as light caught inside the ice)
    c = o.copy(); c.data = o.data.copy(); c.modifiers.clear(); scn.collection.objects.link(c)
    c.scale = (0.38, 0.38, 0.78); c.location.z = h * 0.08; c.parent = o
    c.data.materials.clear(); c.data.materials.append(CORE); c.name = name + "_Core"
    # two fracture planes inside (thin white quads, like cracks in clear ice)
    for j in range(2):
        bpy.ops.mesh.primitive_plane_add(size=1)
        f = bpy.context.active_object; f.scale = (r * 0.9, h * 0.25, 1)
        f.rotation_euler = (math.radians(80 + 15 * j), math.radians(20 - 40 * j), math.radians(60 * j))
        f.location = (0, 0, h * (0.35 + 0.2 * j)); f.parent = o
        f.data.materials.append(mat_emit((0.85, 0.97, 1.0), 0.6)); f.name = name + "_Crack%d" % j
    return o


def hd_cluster(at):
    root = crystal(1.25, 0.24, name="HDC_0"); root.location = at
    for i, (h, ang) in enumerate(((0.88, 0), (0.7, 1.6), (0.82, 3.1), (0.62, 4.6), (0.5, 5.6))):
        c = crystal(h, 0.19, twist=ang, name="HDC_%d" % (i + 1))
        c.location = Vector(at) + Vector((0.3 * math.cos(ang), 0.3 * math.sin(ang), 0))
        c.rotation_euler = (math.radians(30) * math.sin(ang + 1.57), math.radians(30) * -math.cos(ang + 1.57), ang)
    return root


# old pieces for the side-by-side
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, "..", "mesh", "FrostTitanVFX.glb"))
old = {o.name: o for o in bpy.context.selected_objects}
OLDM = mat_flat((0.55, 0.8, 0.95))
for n, o in old.items():
    if n.startswith("FT_Shard") or n.startswith("FT_Cluster"):
        o.data.materials.clear(); o.data.materials.append(OLDM); o.rotation_euler = (0, 0, 0)
        o.location = (-2.6 if n.startswith("FT_Shard") else -1.2, 0, 0.9 if n.startswith("FT_Shard") else 0.7)
    else:
        bpy.data.objects.remove(o)

s = crystal(1.8, 0.3, name="HD_Shard"); s.location = (0.6, 0, 0)
hd_cluster((2.3, 0, 0))

# scene: dark cold floor, blue world, key + rim lights, camera
bpy.ops.mesh.primitive_plane_add(size=40, location=(0, 0, -0.01))
fl = bpy.context.active_object; fl.data.materials.append(mat_flat((0.08, 0.1, 0.14)))
w = bpy.data.worlds.new("W"); scn.world = w; w.use_nodes = True
w.node_tree.nodes["Background"].inputs[0].default_value = (0.25, 0.35, 0.5, 1)
w.node_tree.nodes["Background"].inputs[1].default_value = 0.8
for loc, e, col in (((4, -5, 6), 900, (1, 0.97, 0.92)), ((-4, 4, 3), 500, (0.5, 0.8, 1)), ((0, 6, 1.5), 300, (0.6, 0.9, 1))):
    bpy.ops.object.light_add(type="AREA", location=loc); L = bpy.context.active_object
    L.data.energy = e; L.data.color = col; L.data.size = 3
    L.rotation_euler = (Vector((0, 0, 0.6)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
bpy.ops.object.camera_add(location=(0, -7.5, 2.4)); cam = bpy.context.active_object; scn.camera = cam
cam.rotation_euler = (Vector((0, 0, 0.75)) - cam.location).to_track_quat("-Z", "Y").to_euler(); cam.data.lens = 50
scn.render.engine = "BLENDER_EEVEE"
e = scn.eevee; e.use_ssr = True; e.use_ssr_refraction = True; e.use_bloom = True; e.bloom_intensity = 0.06; e.taa_render_samples = 64
scn.render.resolution_x, scn.render.resolution_y = 1600, 800
scn.view_settings.view_transform = "Filmic"
scn.render.filepath = os.path.join(HERE, "test_hd_ice.png")
bpy.ops.render.render(write_still=True)

# tri counts
dg = bpy.context.evaluated_depsgraph_get()
def tris(o):
    me = o.evaluated_get(dg).to_mesh(); n = sum(len(p.vertices) - 2 for p in me.polygons); o.evaluated_get(dg).to_mesh_clear(); return n
hd = [o for o in scn.objects if o.name.startswith("HD")]
print("TRIS HD shard", sum(tris(o) for o in hd if o.name.startswith("HD_Shard")),
      "HD cluster", sum(tris(o) for o in hd if o.name.startswith("HDC")),
      "old", {o.name: tris(o) for o in scn.objects if o.name.startswith("FT_")})
