# Plate forge moment v2b (8 Dec 2026, worker lift-fx): founder rule "NO ViewportFrame" -> an EEVEE FLIPBOOK of the
# strikes, rendered from the gated meshes (mesh/PlateForge.glb) + a hot plate built from the sheet's HOT PLATE (12-gon:
# rim, raised band, recessed face, hub, hole). 20 fps, 27 frames (3 sheets of 3x3 at 341 px):
#   f0-3 the hot plate drops on the anvil | strikes: wind-up, strike, impact at f8 / f14 / f20 (flash light, mesh sparks +
#   ember chips, the plate heats toward white) | f21-26 the hammer lifts back to rest, the plate settles to orange
# Stills (same camera) for the game's cool-down: still_anvil.png (anvil + resting hammer, no plate), still_plate.png
# (the plate in WHITE, transparent: tinted per tier in game), still_hot.png (the plate orange-hot, transparent).
# Run: blender -b --factory-startup --python render_flip.py
import bpy, math, os, random
from mathutils import Vector, Matrix, Euler
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "flip")
random.seed(11)
bpy.ops.wm.read_factory_settings(use_empty=True)
scn = bpy.context.scene
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE, "mesh", "PlateForge.glb"))
O = {o.name: o for o in bpy.data.objects}
# bake the importer's Y-up conversion into the meshes so every piece sits in the Blender frame at the origin
bpy.ops.object.select_all(action="SELECT")
bpy.context.view_layer.objects.active = next(iter(O.values()))
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
C = lambda h: tuple(int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)) + (1,)
def lin(c): return tuple(((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c[:3]) + (1,)

def mat(name, col, rough=0.55, metal=0.3, emit=None, strength=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = lin(col); b.inputs["Roughness"].default_value = rough; b.inputs["Metallic"].default_value = metal
    if emit: b.inputs["Emission"].default_value = lin(emit); b.inputs["Emission Strength"].default_value = strength
    return m, b
def setmat(o, m):
    o.data.materials.clear(); o.data.materials.append(m)
    for p in o.data.polygons: p.use_smooth = False

setmat(O["PF_Anvil"], mat("anvil", C("#2E3138"), 0.45, 0.6)[0])
setmat(O["PF_AnvilFace"], mat("face", C("#7A808B"), 0.3, 0.8)[0])
setmat(O["PF_HammerHead"], mat("head", C("#5B616C"), 0.5, 0.45)[0])
setmat(O["PF_HammerHandle"], mat("wood", C("#8A5A32"), 0.7, 0.0)[0])
setmat(O["PF_HammerWrap"], mat("wrap", C("#3B2A20"), 0.8, 0.0)[0])
spark_src, chip_src = O["PF_Spark"], [O["PF_Chip1"], O["PF_Chip2"], O["PF_Chip3"]]
spark_m = mat("spark", C("#FFD27A"), emit=C("#FFB347"), strength=18)[0]
chip_m = mat("chip", C("#FF9A2E"), emit=C("#FF8A1A"), strength=10)[0]
for o in [spark_src] + chip_src: setmat(o, spark_m if o is spark_src else chip_m); o.hide_render = True; o.location = (0, 0, -50)

# ---- the hot plate (sheet HOT PLATE: 12 sides; radii of the hole / hub / face / band / rim as measured)
import bmesh
R, TH = 1.6, 0.36
prof = [(0.14, 0.30), (0.30, 0.40), (0.33, 0.22), (0.68, 0.22), (0.72, 0.42), (0.80, 0.42), (0.86, 0.34), (1.0, 0.18)]  # (r frac, half-height frac of TH)
bm = bmesh.new(); N = 12
rings_t, rings_b = [], []
for rf, hf in prof:
    rings_t.append([bm.verts.new((math.cos(i * 2 * math.pi / N) * rf * R, math.sin(i * 2 * math.pi / N) * rf * R, hf * TH)) for i in range(N)])
    rings_b.append([bm.verts.new((v.co.x, v.co.y, -v.co.z)) for v in rings_t[-1]])
def band(a, b, flip=False):
    for i in range(N):
        q = (a[i], a[(i + 1) % N], b[(i + 1) % N], b[i])
        bm.faces.new(q[::-1] if flip else q)
for k in range(len(prof) - 1):
    band(rings_t[k], rings_t[k + 1]); band(rings_b[k], rings_b[k + 1], True)
band(rings_t[-1], rings_b[-1]); band(rings_t[0], rings_b[0], True)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
me = bpy.data.meshes.new("Plate"); bm.to_mesh(me); bm.free()
plate = bpy.data.objects.new("Plate", me); scn.collection.objects.link(plate)
pm, pb = mat("plate", C("#3A3A40"), 0.4, 0.5, emit=C("#FF5A10"), strength=0)
setmat(plate, pm)
FACE_Z = 4.375
REST = Vector((0.0, 0.0, FACE_Z + TH * 0.42))

# ---- the hammer: an empty at the grip; local -X toward the plate, swing about local Y (positive = raised)
grip = bpy.data.objects.new("Grip", None); scn.collection.objects.link(grip)
for n in ("PF_HammerHead", "PF_HammerHandle", "PF_HammerWrap"): O[n].parent = grip
HEAD = 5.25
d = Vector((1.0, 0.22, 0)).normalized()  # from the right: the handle reads side-on to the camera
GRIP = REST + d * HEAD + Vector((0, 0, TH * 0.42 + 1.42))
grip.location = GRIP
yaw = math.atan2(-d.y, -d.x)  # local -X -> toward the plate... (-X rotated by yaw must equal -d)
yaw = math.atan2(d.y, d.x)
def hammer(f, deg):
    grip.rotation_mode = "XYZ"  # pitch about the hammer's own Y first, then the yaw
    grip.rotation_euler = (0, math.radians(deg), yaw)
    grip.keyframe_insert("rotation_euler", frame=f)

# ---- keys
FPS, LAST = 20, 26
scn.frame_start, scn.frame_end = 0, LAST
def plate_at(f, z_off=0.0, squash=1.0):
    plate.location = REST + Vector((0, 0, z_off)); plate.scale = (1 + (1 - squash) * 0.6, 1 + (1 - squash) * 0.6, squash)
    plate.keyframe_insert("location", frame=f); plate.keyframe_insert("scale", frame=f)
def heat(f, h):
    # h: 0 dark, 1 orange-hot, 1.5 white-hot
    col = Vector(lin(C("#FF5A10"))[:3]).lerp(Vector(lin(C("#FFE9B0"))[:3]), max(0, min(1, (h - 1) * 2)))
    pb.inputs["Emission"].default_value = (*col, 1); pb.inputs["Emission"].keyframe_insert("default_value", frame=f)
    pb.inputs["Emission Strength"].default_value = 2.2 * h; pb.inputs["Emission Strength"].keyframe_insert("default_value", frame=f)
plate_at(0, 2.6); plate_at(3, 0.0); plate_at(4, 0.0, 0.9); plate_at(5, 0.0)
heat(0, 0.8)
hammer(0, 42)
light = bpy.data.objects.new("Flash", bpy.data.lights.new("Flash", "POINT")); scn.collection.objects.link(light)
light.data.color = (1.0, 0.72, 0.4); light.location = REST + Vector((-1.2, -1.6, 0.5))
def flash(f, e):
    light.data.energy = e; light.data.keyframe_insert("energy", frame=f)
flash(0, 0)
glow = bpy.data.objects.new("Glow", bpy.data.lights.new("Glow", "POINT")); scn.collection.objects.link(glow)
glow.data.color = (1.0, 0.45, 0.15); glow.location = REST + Vector((0, -0.5, 0.8)); glow.data.energy = 500
hot = 0.8
for k, impact in enumerate((8, 14, 20)):
    hammer(impact - 4, 42); hammer(impact - 2, 68); hammer(impact - 1, 30); hammer(impact, 0); hammer(impact + 2, 34)
    flash(impact - 1, 0); flash(impact, 900 if k == 2 else 600); flash(impact + 2, 0)
    plate_at(impact - 1, 0.0); plate_at(impact, 0.0, 0.86); plate_at(impact + 1, 0.0)
    hot = [1.0, 1.18, 1.35][k]
    heat(impact - 1, [0.8, 1.0, 1.25][k]); heat(impact, hot)
    # sparks + chips: fly out from the impact, gravity, gone after 6 frames
    at = REST + Vector((0, 0, TH * 0.5))
    for i in range(16 if k == 2 else 11):
        chip = i % 4 == 3
        src = chip_src[i % 3] if chip else spark_src
        o = src.copy(); o.data = src.data; scn.collection.objects.link(o); o.hide_render = False
        a = random.random() * math.pi * 2
        v = Vector((math.cos(a), math.sin(a), 0.5 + random.random() * 0.9)).normalized() * (9 + random.random() * 6) * (0.6 if chip else 1)
        life = 4 + random.randint(0, 1)
        s = (0.2 + random.random() * 0.1) if not chip else 0.45
        for j in range(-1, life + 1):
            f = impact + j
            t = max(j, 0) / FPS
            p = at + v * t + Vector((0, 0, -16 * t * t))
            vel = v + Vector((0, 0, -32 * t))
            o.location = p
            # the streak's tip is -X: point -X along the velocity
            o.rotation_mode = "QUATERNION"
            o.rotation_quaternion = (-vel).to_track_quat("X", "Z") if not chip else Euler((j, j * 0.7, 0)).to_quaternion()
            sc = 0 if (j < 0 or j >= life) else s * (1 - j / (life + 1) * 0.5)
            o.scale = (sc, sc * 0.8, sc * 0.8)
            for path in ("location", "rotation_quaternion", "scale"): o.keyframe_insert(path, frame=f)
hammer(24, 42); hammer(LAST, 42)
heat(23, 1.0); heat(LAST, 1.0)
for fc in [c for a in bpy.data.actions for c in a.fcurves]:
    for kp in fc.keyframe_points: kp.interpolation = "LINEAR"

# ---- stage: a dark warm backdrop + a floor disc, a key light, EEVEE bloom
world = bpy.data.worlds.new("w"); scn.world = world; world.use_nodes = True
bg = world.node_tree.nodes["Background"]; bg.inputs[0].default_value = lin(C("#140E14")); bg.inputs[1].default_value = 1.0
floor = bpy.data.objects.new("Floor", bpy.data.meshes.new("Floor")); scn.collection.objects.link(floor)
bm = bmesh.new(); bmesh.ops.create_circle(bm, cap_ends=True, radius=30, segments=24); bm.to_mesh(floor.data); bm.free()
setmat(floor, mat("floor", C("#241C22"), 0.9, 0.0)[0])
key = bpy.data.objects.new("Key", bpy.data.lights.new("Key", "SUN")); scn.collection.objects.link(key)
key.data.energy = 2.2; key.data.color = (1.0, 0.88, 0.78); key.rotation_euler = (math.radians(50), 0, math.radians(-40))
rim = bpy.data.objects.new("Rim", bpy.data.lights.new("Rim", "SUN")); scn.collection.objects.link(rim)
rim.data.energy = 1.4; rim.data.color = (0.55, 0.7, 1.0); rim.rotation_euler = (math.radians(60), 0, math.radians(150))
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); scn.collection.objects.link(cam); scn.camera = cam
cam.data.lens = 46
target = Vector((1.0, 0.4, 4.4))
cam.location = target + Vector((-7.5, -13.5, 6.2))
cam.rotation_euler = (target - cam.location).to_track_quat("-Z", "Y").to_euler()
e = scn.eevee
e.use_bloom = True; e.bloom_intensity = 0.09; e.bloom_threshold = 0.9; e.bloom_radius = 5.5
e.taa_render_samples = 32
scn.view_settings.view_transform = "Filmic"; scn.view_settings.look = "Medium High Contrast"
scn.render.engine = "BLENDER_EEVEE"
scn.render.resolution_x = scn.render.resolution_y = 512
scn.render.image_settings.file_format = "PNG"
import sys
only = os.environ.get("PF_FRAMES")
# (founder quality bar: >= 24 fps, ~50 frames, >= 256 px) the 1.3 s of keys are sampled at 48 frames over 1.5 s (32 fps
# in game) with sub-frames, so the strike itself gets in-between frames
N_OUT = 48
frames = range(N_OUT) if not only else [int(x) for x in only.split(",")]
for i in frames:
    t = i * LAST / (N_OUT - 1)
    scn.frame_set(int(t), subframe=t - int(t))
    scn.render.filepath = os.path.join(OUT, "f_%02d.png" % i)
    bpy.ops.render.render(write_still=True)
import json
json.dump({"frames": N_OUT, "fps": 32, "impact": [math.ceil(f * (N_OUT - 1) / LAST) for f in (8, 14, 20)]}, open(os.path.join(OUT, "timing.json"), "w"))
# ---- stills for the cool-down (frame LAST pose)
scn.frame_set(LAST)
plate.hide_render = True; glow.hide_render = True
scn.render.filepath = os.path.join(OUT, "still_anvil.png"); bpy.ops.render.render(write_still=True)
for o in scn.objects:
    if o.type == "MESH" and o is not plate: o.hide_render = True
plate.hide_render = False
scn.render.film_transparent = True; e.use_bloom = False
pb.inputs["Emission Strength"].default_value = 0
for fc in list(pm.node_tree.animation_data.action.fcurves): pm.node_tree.animation_data.action.fcurves.remove(fc)
pb.inputs["Base Color"].default_value = (0.8, 0.8, 0.8, 1); pb.inputs["Metallic"].default_value = 0.2
scn.render.filepath = os.path.join(OUT, "still_plate.png"); bpy.ops.render.render(write_still=True)
pb.inputs["Base Color"].default_value = lin(C("#3A1A10")); pb.inputs["Emission"].default_value = lin(C("#FF5A10")); pb.inputs["Emission Strength"].default_value = 3.5
scn.render.filepath = os.path.join(OUT, "still_hot.png"); bpy.ops.render.render(write_still=True)
print("done")
