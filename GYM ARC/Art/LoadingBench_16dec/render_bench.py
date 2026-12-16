# GYM ARC loading screen (16 Dec, owner: "make our loading screen like silver's gym"): a plain graphite figure
# bench-pressing on black, 16 frames of one looping rep. Background Blender:
#   blender.exe -b --factory-startup -P render_bench.py -- <outdir>
import bpy, math, sys, os
from mathutils import Vector

OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else os.path.join(os.path.dirname(__file__), "frames")
os.makedirs(OUT, exist_ok=True)
N = 16
RES = 512

for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene

def mat(name, hexc, rough=0.8, metal=0.0):
	m = bpy.data.materials.new(name); m.use_nodes = True
	b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
	c = tuple(((int(hexc[i:i+2], 16) / 255) ** 2.2) for i in (0, 2, 4))
	b.inputs["Base Color"].default_value = (*c, 1)
	b.inputs["Roughness"].default_value = rough
	b.inputs["Metallic"].default_value = metal
	return m

M_BODY = mat("body", "5C5F66", 0.85)
M_TEE = mat("tee", "3E4148", 0.9)
M_SHORTS = mat("shorts", "33353B", 0.9)
M_PAD = mat("pad", "1E1E22", 0.6)
M_FRAME = mat("frame", "3C3D42", 0.5, 0.6)
M_BAR = mat("bar", "B9BCC2", 0.3, 1.0)
M_PLATE = mat("plate", "2B2C31", 0.45, 0.2)
M_RIM = mat("rim", "45474D", 0.4, 0.3)

def box(name, size, loc, m, bevel=0.03, rot=None):
	bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
	o = bpy.context.object; o.name = name; o.scale = size
	if rot is not None: o.rotation_mode = "QUATERNION"; o.rotation_quaternion = rot
	bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
	if bevel:
		md = o.modifiers.new("b", "BEVEL"); md.width = bevel; md.segments = 3
	o.data.materials.append(m)
	bpy.ops.object.shade_smooth()
	return o

def limb(name, a, b, thick, m, tag):
	a, b = Vector(a), Vector(b)
	d = b - a
	q = Vector((0, 0, 1)).rotation_difference(d.normalized())
	o = box(name, (thick, thick, d.length + thick * 0.5), (a + b) / 2, m, 0.035, q)
	o["dyn"] = tag
	return o

def cyl(name, r, depth, loc, m, axis="Y", verts=48, tag=None):
	bpy.ops.mesh.primitive_cylinder_add(vertices=verts, radius=r, depth=depth, location=loc,
		rotation=(math.pi / 2, 0, 0) if axis == "Y" else (0, 0, 0))
	o = bpy.context.object; o.name = name; o.data.materials.append(m)
	md = o.modifiers.new("b", "BEVEL"); md.width = min(0.01, depth * 0.3); md.segments = 2
	bpy.ops.object.shade_smooth()
	if tag: o["dyn"] = tag
	return o

# bench (along X), pad top at z = 0.46
box("Pad", (1.25, 0.32, 0.09), (0.05, 0, 0.415), M_PAD, 0.03)
box("Rail", (1.05, 0.08, 0.06), (0.05, 0, 0.34), M_FRAME, 0.01)
for x in (-0.45, 0.55):
	box("Leg", (0.06, 0.06, 0.31), (x, 0, 0.16), M_FRAME, 0.01)
	box("Foot", (0.08, 0.46, 0.04), (x, 0, 0.02), M_FRAME, 0.01)
# rack uprights behind the head
for y in (-0.5, 0.5):
	box("Upright", (0.07, 0.07, 1.25), (0.9, y, 0.62), M_FRAME, 0.01)
	box("Hook", (0.12, 0.05, 0.05), (0.84, y, 1.12), M_FRAME, 0.01)
box("RackBase", (0.12, 1.1, 0.05), (0.9, 0, 0.025), M_FRAME, 0.01)

# the figure (blocky, R15-like proportions), lying on its back, head toward +X
TOP = 0.46
box("Torso", (0.62, 0.42, 0.22), (0.18, 0, TOP + 0.11), M_TEE, 0.05)
box("Hips", (0.2, 0.4, 0.2), (-0.2, 0, TOP + 0.1), M_SHORTS, 0.04)
box("Head", (0.26, 0.26, 0.26), (0.66, 0, TOP + 0.15), M_BODY, 0.07)
box("Neck", (0.08, 0.12, 0.12), (0.52, 0, TOP + 0.12), M_BODY, 0.02)
for s in (-1, 1):
	hip, knee, foot = (-0.24, s * 0.11, TOP + 0.1), (-0.62, s * 0.15, TOP + 0.16), (-0.66, s * 0.19, 0.06)
	limb("Thigh", hip, knee, 0.17, M_SHORTS, None)
	limb("Shin", knee, foot, 0.14, M_BODY, None)
	box("Shoe", (0.24, 0.12, 0.08), (-0.6, s * 0.19, 0.04), M_SHORTS, 0.03)
	# short sleeves on the shoulders
	box("Sleeve", (0.16, 0.12, 0.17), (0.36, s * 0.26, TOP + 0.13), M_TEE, 0.04)

SH = {1: Vector((0.36, 0.27, TOP + 0.14)), -1: Vector((0.36, -0.27, TOP + 0.14))}
UP, FORE = 0.31, 0.30
GRIP = 0.4
BAR_X = 0.32

def elbow(s, hand):
	S = SH[s]; d = hand - S; L = d.length
	L = min(L, UP + FORE - 1e-4)
	a = (UP * UP - FORE * FORE + L * L) / (2 * L)
	h = math.sqrt(max(UP * UP - a * a, 0))
	dirv = d.normalized()
	pole = Vector((0, s * 1.0, -0.6))
	pole = (pole - dirv * pole.dot(dirv)).normalized()
	return S + dirv * a + pole * h

def pose(z):
	for o in [o for o in bpy.data.objects if o.get("dyn")]: bpy.data.objects.remove(o, do_unlink=True)
	for s in (-1, 1):
		hand = Vector((BAR_X, s * GRIP, z))
		e = elbow(s, hand)
		limb("UpperArm", SH[s], e, 0.13, M_BODY, "arm")
		limb("Forearm", e, hand, 0.12, M_BODY, "arm")
		o = box("Hand", (0.1, 0.09, 0.1), hand, M_BODY, 0.03); o["dyn"] = "arm"
	cyl("Bar", 0.018, 1.7, (BAR_X, 0, z), M_BAR, tag="bar")
	for s in (-1, 1):
		cyl("Collar", 0.035, 0.05, (BAR_X, s * 0.6, z), M_BAR, tag="bar")
		for i, (r, w) in enumerate(((0.19, 0.045), (0.15, 0.035))):
			y = s * (0.655 + i * 0.05)
			cyl("Plate", r, w, (BAR_X, y, z), M_PLATE, tag="bar")
			cyl("PlateRim", r * 0.42, w + 0.006, (BAR_X, y, z), M_RIM, tag="bar")

# camera: a 3/4 view from the feet side, a little above
cam = bpy.data.cameras.new("cam"); cam.lens = 50
co = bpy.data.objects.new("Camera", cam); sc.collection.objects.link(co); sc.camera = co
co.location = (0.1, -3.25, 1.45)
tgt = Vector((0.1, 0, 0.66))
co.rotation_euler = (tgt - co.location).to_track_quat("-Z", "Y").to_euler()

def light(name, kind, loc, energy, size, color=(1, 1, 1)):
	ld = bpy.data.lights.new(name, kind); ld.energy = energy; ld.color = color
	if kind == "AREA": ld.size = size
	lo = bpy.data.objects.new(name, ld); sc.collection.objects.link(lo); lo.location = loc
	lo.rotation_euler = (tgt - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
light("Key", "AREA", (-1.2, -1.8, 2.6), 200, 2.0, (1, 0.97, 0.93))
light("Rim", "AREA", (1.6, 1.6, 1.8), 220, 1.5, (0.85, 0.9, 1))
light("Fill", "AREA", (-2.5, 0.5, 1.0), 40, 2.5)

w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND"); bg.inputs[0].default_value = (0, 0, 0, 1); bg.inputs[1].default_value = 0
for eng in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
	try: sc.render.engine = eng; break
	except TypeError: pass
sc.render.resolution_x = sc.render.resolution_y = RES
sc.render.film_transparent = True
sc.render.image_settings.file_format = "PNG"; sc.render.image_settings.color_mode = "RGBA"
try: sc.view_settings.view_transform = "AgX"
except Exception: pass

LO, HI = TOP + 0.33, TOP + 0.70
for i in range(N):
	t = i / N
	# bottom at t=0.5: down slower than up (a real rep), cosine eased
	k = 0.5 + 0.5 * math.cos(2 * math.pi * t)
	pose(LO + (HI - LO) * k)
	sc.render.filepath = os.path.join(OUT, f"f{i:02d}.png")
	bpy.ops.render.render(write_still=True)
print("DONE", OUT)
