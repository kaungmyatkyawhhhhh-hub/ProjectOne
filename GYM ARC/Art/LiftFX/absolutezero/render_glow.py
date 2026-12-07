"""ABSOLUTE ZERO glow layers as EEVEE renders (8 Dec 2026, worker lift-fx; drop rule: every glow layer an EEVEE render).
Emissive geometry from sheet/build_spec.json FREEZE_FLASH on black, EEVEE bloom, orthographic 512 px -> glow_raw/<name>.png.
Then post_glow.py turns each into a white sprite (alpha = brightness) for tinting in game.
  az_flash   the freeze flash: 4 long + 4 short rays, white-hot core, soft halo (spec ratios)
  az_glint   the rep tink: a small sharp 4-ray glint
  az_ring    a thin glowing ring (top view) for the rep / shock frost ring glow
usage: blender -b --factory-startup --python render_glow.py"""
import bpy, bmesh, math, os, json
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__))
F = json.load(open(os.path.join(HERE, "sheet", "build_spec.json")))["pieces"]["FREEZE_FLASH"]
OUT = os.path.join(HERE, "glow_raw"); os.makedirs(OUT, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scn = bpy.context.scene


def emit_mat(name, strength):
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    e = nt.nodes.new("ShaderNodeEmission"); e.inputs["Strength"].default_value = strength
    o = nt.nodes.new("ShaderNodeOutputMaterial"); nt.links.new(e.outputs[0], o.inputs[0])
    return m


def halo_mat(name, strength, falloff, radius=1.0):
    """radial gradient emission (1 at the centre -> 0 at the edge)"""
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    tc = nt.nodes.new("ShaderNodeTexCoord"); grad = nt.nodes.new("ShaderNodeTexGradient"); grad.gradient_type = "SPHERICAL"
    mp = nt.nodes.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value = (1 / radius, 1 / radius, 1 / radius)  # gradient reaches 0 at the disk edge
    pw = nt.nodes.new("ShaderNodeMath"); pw.operation = "POWER"; pw.inputs[1].default_value = falloff
    e = nt.nodes.new("ShaderNodeEmission"); mx = nt.nodes.new("ShaderNodeMath"); mx.operation = "MULTIPLY"; mx.inputs[1].default_value = strength
    o = nt.nodes.new("ShaderNodeOutputMaterial")
    nt.links.new(tc.outputs["Object"], mp.inputs[0]); nt.links.new(mp.outputs[0], grad.inputs[0])
    nt.links.new(grad.outputs[1], pw.inputs[0]); nt.links.new(pw.outputs[0], mx.inputs[0])
    nt.links.new(mx.outputs[0], e.inputs["Strength"]); nt.links.new(e.outputs[0], o.inputs[0])
    return m


def mesh_obj(name, bm, m):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); scn.collection.objects.link(o); o.data.materials.append(m)
    return o


def ray(bm, ang, length, base_w, z=0.0):
    """a tapered diamond ray from the centre: a thin quad-diamond (centre -> tip), base half-width at 12% length"""
    d = Vector((math.cos(ang), math.sin(ang), 0)); n = Vector((-d.y, d.x, 0))
    v = [bm.verts.new(Vector((0, 0, z))), bm.verts.new(d * length * 0.12 + n * base_w / 2 + Vector((0, 0, z))),
         bm.verts.new(d * length + Vector((0, 0, z))), bm.verts.new(d * length * 0.12 - n * base_w / 2 + Vector((0, 0, z)))]
    bm.faces.new(v)


def disk(bm, r, seg=48, z=0.0):
    c = bm.verts.new((0, 0, z)); ring = [bm.verts.new((r * math.cos(2 * math.pi * i / seg), r * math.sin(2 * math.pi * i / seg), z)) for i in range(seg)]
    for i in range(seg): bm.faces.new((c, ring[i], ring[(i + 1) % seg]))


def clear():
    for o in list(scn.objects):
        if o.type == "MESH": bpy.data.objects.remove(o)


cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); scn.collection.objects.link(cam); scn.camera = cam
cam.data.type = "ORTHO"; cam.data.ortho_scale = 2.0; cam.location = (0, 0, 5)
scn.world = bpy.data.worlds.new("w"); scn.world.use_nodes = True
scn.world.node_tree.nodes["Background"].inputs[0].default_value = (0, 0, 0, 1)
scn.render.engine = "BLENDER_EEVEE"; e = scn.eevee; e.use_bloom = True; e.bloom_threshold = 0.6; e.bloom_radius = 5.5
e.bloom_intensity = 0.25; e.bloom_knee = 0.5; e.taa_render_samples = 32
scn.render.resolution_x = scn.render.resolution_y = 512; scn.view_settings.view_transform = "Standard"
scn.render.image_settings.color_mode = "RGB"


def render(name):
    scn.render.filepath = os.path.join(OUT, name + ".png"); bpy.ops.render.render(write_still=True)


# --- az_flash: size 2 (camera frame) == spec size 1 -> ray length fractions x 2
hot = emit_mat("hot", 6.0)
bm = bmesh.new()
for a in F["long_ray_angles_deg"]: ray(bm, math.radians(a), F["long_ray_length_fraction"] * 1.9, F["long_ray_base_width_fraction"] * 2, 0.02)
for a in F["short_ray_angles_deg"]: ray(bm, math.radians(a), F["short_ray_length_fraction"] * 2, F["short_ray_base_width_fraction"] * 2, 0.02)
disk(bm, F["core_radius_fraction"] * 2, z=0.03)
mesh_obj("flash", bm, hot)
bm = bmesh.new(); disk(bm, F["halo_radius_fraction"] * 2, 64)
mesh_obj("halo", bm, halo_mat("halo", 0.9, 2.2, F["halo_radius_fraction"] * 2))
render("az_flash")

# --- az_glint: sharp small sparkle (rep tink)
clear(); bm = bmesh.new()
for a in (0, 90, 180, 270): ray(bm, math.radians(a), 0.92, 0.07, 0.02)
for a in (45, 135, 225, 315): ray(bm, math.radians(a), 0.32, 0.04, 0.02)
disk(bm, 0.07, z=0.03)
mesh_obj("glint", bm, emit_mat("hot2", 5.0))
bm = bmesh.new(); disk(bm, 0.45, 64); mesh_obj("glintHalo", bm, halo_mat("gh", 0.6, 2.6, 0.45))
render("az_glint")

# --- az_ring: a thin glowing ring (inner radius 0.78, band 0.05) with bloom
clear(); bm = bmesh.new(); seg = 128; r0, r1 = 0.76, 0.80
A = [bm.verts.new((r0 * math.cos(2 * math.pi * i / seg), r0 * math.sin(2 * math.pi * i / seg), 0)) for i in range(seg)]
B = [bm.verts.new((r1 * math.cos(2 * math.pi * i / seg), r1 * math.sin(2 * math.pi * i / seg), 0)) for i in range(seg)]
for i in range(seg): bm.faces.new((A[i], B[i], B[(i + 1) % seg], A[(i + 1) % seg]))
mesh_obj("ring", bm, emit_mat("hot3", 2.2))
render("az_ring")
print("GLOW ok")
