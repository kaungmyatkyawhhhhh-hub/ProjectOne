# GYM ARC Santa hat v3: SMOOTH plush (owner, 6 Dec 2026: "dont make santa hat lowpoly") + a WIGGLING droop
# (owner: "the part where it droops down can move like when u walk it also wiggles and when u jump it wiggles too").
# Skill: roblox-3d-model-from-sheet. Sheet: santahat_smooth_sheet.png (Gemini). Numbers: build_spec_smooth.json
# (Gemini's spec + the fit values that already sit right on the R15 head: cuff inner 0.64, front bottom -0.40, 5 deg back tilt).
# ONE skinned mesh (cuff + crown + pom) with 4 bones: Root (cuff, lower crown), Bend, Tip, Pom. A client spring
# (Shared.HatWiggle) swings the bones from the head's motion. One baked texture (velvet + fur grain + AO), drawn at
# 2048 and Lanczos'd to 1024, plus a normal map for the fur tufts.
# Run: "C:\Program Files\Blender Foundation\Blender 3.6\blender.exe" --background --factory-startup --python build_santahat_smooth.py -- <outdir>
# Frame: 1 unit = 1 stud. Origin = head HatAttachment (top centre of the head). Blender Z = up, +Y = face front.
import bpy, bmesh, math, os, random, sys, json
from mathutils import Vector, Matrix, noise

OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else os.path.dirname(os.path.abspath(__file__))
GATE = os.path.join(OUT, "gate_smooth"); os.makedirs(GATE, exist_ok=True)
random.seed(7)
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene

TILT = math.radians(5.0)
FRONT_BOTTOM_Z = -0.40
# ---------------- CUFF: puffy fur band (12 lobes around, 2 soft rows), rounded pill cross-section ----------------
RI, RO, CH = 0.64, 0.82, 0.50          # inner radius, outer radius (before puff), height
B0 = -0.48                             # cuff bottom (hat-local, before tilt)
T = B0 + CH                            # cuff top
LOBES, BULGE = 12, 0.11
NU, NV = 72, 20                        # around, around-the-profile
def cuff_profile(v):                   # v 0..1 around the pill section -> (r, z, nr, nz)
    a = 2 * math.pi * v
    cr, cz = (RI + RO) / 2, B0 + CH / 2
    hr, hz = (RO - RI) / 2, CH / 2
    # superellipse = soft rounded rectangle
    c, s = math.cos(a), math.sin(a); e = 0.45
    r = cr + hr * math.copysign(abs(c) ** e, c); z = cz + hz * math.copysign(abs(s) ** e, s)
    return r, z, c, s
def puff(theta, v_out, z):
    lob = (0.5 + 0.5 * math.cos(LOBES * theta)) ** 0.4                       # rounded columns
    row = (0.5 + 0.5 * math.cos(2 * math.pi * 2 * (z - B0) / CH + math.pi)) ** 0.8  # two soft rows
    return BULGE * (0.65 * lob + 0.35 * row) * v_out
cv, cf = [], []
for i in range(NU):
    th = 2 * math.pi * i / NU
    for j in range(NV):
        r, z, nr, nz = cuff_profile(j / NV)
        outward = max(0.0, nr) ** 0.7 + 0.5 * max(0.0, abs(nz)) * (1 if nr > -0.3 else 0)  # outer wall + top/bottom puff
        d = puff(th, min(1.0, outward), z)
        rr = r + d * max(nr, 0.25 if nr > -0.3 else 0); zz = z + d * nz * 0.6
        rr += 0.012 * noise.noise(Vector((math.cos(th) * 3, math.sin(th) * 3, z * 3)))
        cv.append(Vector((rr * math.cos(th), rr * math.sin(th), zz)))
for i in range(NU):
    for j in range(NV):
        a, b = i * NV + j, i * NV + (j + 1) % NV
        c, d_ = ((i + 1) % NU) * NV + (j + 1) % NV, ((i + 1) % NU) * NV + j
        cf.append((a, d_, c, b))

# ---------------- CROWN: velvet tube along a bent spine, tip droops to the side (+X, 15 deg back) ----------------
dd = Vector((math.cos(math.radians(-4)), math.sin(math.radians(-4)), 0))   # droop direction (+X = avatar's left, a bit back)
SP = [Vector((0, 0, T - 0.22)), Vector((0, 0, T + 0.30)), dd * 0.10 + Vector((0, 0, T + 0.66)), dd * 0.36 + Vector((0, 0, T + 0.82)),
      dd * 0.76 + Vector((0, 0, T + 0.66)), dd * 1.04 + Vector((0, 0, T + 0.28)), dd * 1.13 + Vector((0, 0, T - 0.04))]
PROF = [(0.0, 0.60), (0.12, 0.63), (0.22, 0.69), (0.35, 0.65), (0.50, 0.50), (0.65, 0.28), (0.80, 0.18), (0.92, 0.12), (1.0, 0.10)]
def catmull(P, t):
    n = len(P) - 1; s = min(n - 1e-6, t * n); i = int(s); u = s - i
    p0, p1, p2, p3 = P[max(i - 1, 0)], P[i], P[i + 1], P[min(i + 2, n)]
    return 0.5 * ((2 * p1) + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u * u + (-p0 + 3 * p1 - 3 * p2 + p3) * u ** 3)
def rad(t):
    for k in range(len(PROF) - 1):
        (t0, r0), (t1, r1) = PROF[k], PROF[k + 1]
        if t <= t1: u = (t - t0) / (t1 - t0); u = u * u * (3 - 2 * u); return r0 + (r1 - r0) * u
    return PROF[-1][1]
NR, NS = 36, 44
pts = [catmull(SP, i / (NS - 1)) for i in range(NS)]
# arc-length param
L = [0.0]
for i in range(1, NS): L.append(L[-1] + (pts[i] - pts[i - 1]).length)
tt = [l / L[-1] for l in L]
kv, kf, kt = [], [], []   # kt = spine param per vertex (for weights)
nrm = Vector((1, 0, 0))
frames = []
for i in range(NS):
    tan = (pts[min(i + 1, NS - 1)] - pts[max(i - 1, 0)]).normalized()
    nrm = (nrm - tan * nrm.dot(tan)).normalized(); bi = tan.cross(nrm); frames.append((tan, nrm, bi))
    for k in range(NR):
        a = 2 * math.pi * k / NR
        dirv = nrm * math.cos(a) + bi * math.sin(a)
        r = rad(tt[i])
        # fabric folds: a deep crease on the inside of the bend + two soft drapes (Gemini spec: depth 0.055 / 0.03 / 0.032)
        inner = max(0.0, dirv.dot(Vector((-dd.x, -dd.y, -0.6)).normalized()))
        g = math.exp(-((tt[i] - 0.52) / 0.08) ** 2)
        r -= 0.055 * g * inner ** 6
        r -= 0.03 * math.exp(-((tt[i] - 0.40) / 0.07) ** 2) * max(0, math.cos(3 * a + 1.2 + 6 * tt[i])) ** 4
        r -= 0.032 * math.exp(-((tt[i] - 0.62) / 0.07) ** 2) * max(0, math.cos(2 * a - 0.7 - 5 * tt[i])) ** 4
        r *= 1 + 0.018 * noise.noise(pts[i] * 2.2 + dirv)
        kv.append(pts[i] + dirv * r); kt.append(tt[i])
for i in range(NS - 1):
    for k in range(NR):
        a, b = i * NR + k, i * NR + (k + 1) % NR
        kf.append((a, b, b + NR, a + NR))
kc0 = len(kv); kv.append(pts[0] - frames[0][0] * 0.02); kt.append(0.0)
kf += [(kc0, (k + 1) % NR, k) for k in range(NR)]
kc1 = len(kv); kv.append(pts[-1] + frames[-1][0] * 0.03); kt.append(1.0)
B = (NS - 1) * NR; kf += [(B + k, B + (k + 1) % NR, kc1) for k in range(NR)]

# ---------------- POM: fluffy ball, 26 tufts ----------------
POM_R = 0.22
POM_C = dd * 1.20 + Vector((0, 0, T - 0.19))
bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1.0)
dirs = [Vector((random.gauss(0, 1), random.gauss(0, 1), random.gauss(0, 1))).normalized() for _ in range(26)]
pv = []
for v in bm.verts:
    n = v.co.normalized()
    bump = sum(max(0.0, n.dot(dk)) ** 14 for dk in dirs)
    r = POM_R * (0.9 + 0.13 * min(1.0, bump)) + 0.008 * noise.noise(n * 6)
    pv.append(POM_C + n * r)
pf = [tuple(v.index for v in f.verts) for f in bm.faces]; bm.free()

# ---------------- one mesh, tilt, drop ----------------
V = cv + kv + pv
F = [f for f in cf] + [tuple(i + len(cv) for i in f) for f in kf] + [tuple(i + len(cv) + len(kv) for i in f) for f in pf]
part = ["cuff"] * len(cv) + ["crown"] * len(kv) + ["pom"] * len(pv)
spine_t = [0.0] * len(cv) + kt + [1.0] * len(pv)
R = Matrix.Rotation(TILT, 4, "X")
V = [R @ v for v in V]
ymax = max(v.y for v in V[:len(cv)]); front_bot = min(v.z for v in V[:len(cv)] if v.y > ymax - 0.25)
dz = FRONT_BOTTOM_Z - front_bot
V = [v + Vector((0, 0, dz)) for v in V]

me = bpy.data.meshes.new("SantaHat"); me.from_pydata([tuple(v) for v in V], [], F); me.validate()
ob = bpy.data.objects.new("SantaHat", me); sc.collection.objects.link(ob)
bpy.context.view_layer.objects.active = ob; ob.select_set(True)
bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
for p in me.polygons: p.use_smooth = True
# triangulate for an honest count
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.mesh.quads_convert_to_tris(); bpy.ops.object.mode_set(mode="OBJECT")
TRIS = len(me.polygons)

# ---------------- materials (for the bake) ----------------
def hexc(h): return tuple((int(h[i:i + 2], 16) / 255.0) ** 2.2 for i in (1, 3, 5)) + (1.0,)
def make_mat(name, fur):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; N = nt.nodes
    for n in list(N): N.remove(n)
    out = N.new("ShaderNodeOutputMaterial"); bsdf = N.new("ShaderNodeBsdfPrincipled")
    tc = N.new("ShaderNodeTexCoord"); ao = N.new("ShaderNodeAmbientOcclusion"); ao.inputs["Distance"].default_value = 0.35
    nz = N.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 140 if fur else 40; nz.inputs["Detail"].default_value = 8
    nt.links.new(tc.outputs["Object"], nz.inputs["Vector"])
    ramp = N.new("ShaderNodeValToRGB")
    if fur:
        ramp.color_ramp.elements[0].color = hexc("#E4DFD4"); ramp.color_ramp.elements[1].color = hexc("#FFFFFF")
        ramp.color_ramp.elements[0].position = 0.3; ramp.color_ramp.elements[1].position = 0.75
    else:
        ramp.color_ramp.elements[0].color = hexc("#C21E2A"); ramp.color_ramp.elements[1].color = hexc("#CC2330")
        ramp.color_ramp.elements[0].position = 0.35; ramp.color_ramp.elements[1].position = 0.65
    nt.links.new(nz.outputs["Fac"], ramp.inputs["Fac"])
    shade = N.new("ShaderNodeValToRGB")  # AO -> shadow tone
    shade.color_ramp.elements[0].color = hexc("#7D0E17") if not fur else hexc("#C9C2B4")
    shade.color_ramp.elements[1].color = (1, 1, 1, 1); shade.color_ramp.elements[0].position = 0.15
    nt.links.new(ao.outputs["AO"], shade.inputs["Fac"])
    mul = N.new("ShaderNodeMixRGB"); mul.blend_type = "MULTIPLY"; mul.inputs[0].default_value = 1.0
    nt.links.new(ramp.outputs["Color"], mul.inputs[1]); nt.links.new(shade.outputs["Color"], mul.inputs[2])
    em = N.new("ShaderNodeEmission"); nt.links.new(mul.outputs[0], em.inputs["Color"])
    # fur tufts / velvet grain as bump (baked into the normal map)
    bn = N.new("ShaderNodeTexNoise"); bn.inputs["Scale"].default_value = 90 if fur else 25; bn.inputs["Detail"].default_value = 6
    nt.links.new(tc.outputs["Object"], bn.inputs["Vector"])
    bump = N.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = 0.6 if fur else 0.04; bump.inputs["Distance"].default_value = 0.02
    nt.links.new(bn.outputs["Fac"], bump.inputs["Height"]); nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
    bsdf.inputs["Base Color"].default_value = hexc("#F2EFE8" if fur else "#C8202C")
    m["em"] = em.name; m["bsdf"] = bsdf.name; m["out"] = out.name
    nt.links.new(em.outputs[0], out.inputs["Surface"])
    return m
mFur, mVel = make_mat("Fur", True), make_mat("Velvet", False)
me.materials.append(mFur); me.materials.append(mVel)
# per-face material: a face is velvet when all its verts are crown
vpart = part  # original vertex order kept by from_pydata (triangulate keeps verts)
for p in me.polygons:
    p.material_index = 1 if all(vpart[i] == "crown" for i in p.vertices) else 0

# ---------------- UVs + bake ----------------
bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.02)
bpy.ops.object.mode_set(mode="OBJECT")
BAKE = 2048
imgC = bpy.data.images.new("hat_color", BAKE, BAKE); imgN = bpy.data.images.new("hat_normal", BAKE, BAKE)
imgN.colorspace_settings.name = "Non-Color"
sc.render.engine = "CYCLES"; sc.cycles.samples = 32; sc.cycles.device = "CPU"
sc.render.bake.margin = 16
def set_target(img):
    for m in (mFur, mVel):
        N = m.node_tree.nodes; t = N.get("BakeTarget") or N.new("ShaderNodeTexImage"); t.name = "BakeTarget"; t.image = img
        for n in N: n.select = False
        t.select = True; N.active = t
set_target(imgC); bpy.ops.object.bake(type="EMIT")
imgC.filepath_raw = os.path.join(OUT, "santahat_color_2048.png"); imgC.file_format = "PNG"; imgC.save()
for m in (mFur, mVel):  # normal bake needs the BSDF on the output
    N = m.node_tree.nodes; m.node_tree.links.new(N[m["bsdf"]].outputs[0], N[m["out"]].inputs["Surface"])
set_target(imgN); bpy.ops.object.bake(type="NORMAL", normal_space="TANGENT")
imgN.filepath_raw = os.path.join(OUT, "santahat_normal_2048.png"); imgN.file_format = "PNG"; imgN.save()

# ---------------- armature: Root -> Bend -> Tip -> Pom, smooth weights along the spine ----------------
def xf(p): return R @ p + Vector((0, 0, dz))
spine = lambda t: xf(catmull(SP, t))
JOINTS = [xf(Vector((0, 0, T - 0.30))), spine(0.40), spine(0.62), spine(0.84), xf(POM_C)]
arm = bpy.data.armatures.new("HatRig"); rig = bpy.data.objects.new("HatRig", arm); sc.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig; ob.select_set(False); rig.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
names = ["Root", "Bend", "Tip", "Pom"]; prev = None
for i, nmn in enumerate(names):
    b = arm.edit_bones.new(nmn); b.head = JOINTS[i]; b.tail = JOINTS[i + 1] if i < 3 else JOINTS[4] + (JOINTS[4] - JOINTS[3]).normalized() * 0.15
    if prev: b.parent = prev; b.use_connect = False
    prev = b
bpy.ops.object.mode_set(mode="OBJECT")
groups = {n: ob.vertex_groups.new(name=n) for n in names}
CUTS = [0.40, 0.62, 0.84]
def w_of(t, pt):
    if pt == "cuff": return {"Root": 1.0}
    if pt == "pom": return {"Pom": 1.0}
    # crown: blend across each cut over +-0.08
    ws = {"Root": 1.0, "Bend": 0.0, "Tip": 0.0, "Pom": 0.0}
    order = names
    for k, c in enumerate(CUTS):
        u = max(0.0, min(1.0, (t - (c - 0.08)) / 0.16)); u = u * u * (3 - 2 * u)
        if u > 0:
            cur = order[k + 1]; prevn = order[k]
            ws[cur] = ws[prevn] * u; ws[prevn] *= (1 - u)
            # shift everything earlier into the new bone too
            for e in order[:k]: ws[cur] += ws[e] * u; ws[e] *= (1 - u)
    return {k: v for k, v in ws.items() if v > 1e-3}
for vi in range(len(me.vertices)):
    for n_, w in w_of(spine_t[vi], part[vi]).items(): groups[n_].add([vi], w, "REPLACE")
ob.parent = rig; mod = ob.modifiers.new("Armature", "ARMATURE"); mod.object = rig

# ---------------- report ----------------
allv = [v.co for v in me.vertices]
report = {"tris": TRIS, "bbox_min": [round(min(v[i] for v in allv), 3) for i in range(3)], "bbox_max": [round(max(v[i] for v in allv), 3) for i in range(3)],
          "cuff_front_bottom_z": FRONT_BOTTOM_Z, "pom_centre": [round(c, 3) for c in xf(POM_C)], "bones": names,
          "joints": [[round(c, 3) for c in j] for j in JOINTS]}
print(json.dumps(report, indent=1)); json.dump(report, open(os.path.join(OUT, "build_report_smooth.json"), "w"), indent=1)

# ---------------- preview renders (textured, EEVEE) ----------------
for m in (mFur, mVel):
    N = m.node_tree.nodes; L_ = m.node_tree.links
    t = N["BakeTarget"]; t.image = imgC
    p = N[m["bsdf"]]; L_.new(t.outputs["Color"], p.inputs["Base Color"]); p.inputs["Roughness"].default_value = 0.85
    nm = N.new("ShaderNodeNormalMap"); tn = N.new("ShaderNodeTexImage"); tn.image = imgN
    L_.new(tn.outputs["Color"], nm.inputs["Color"]); L_.new(nm.outputs["Normal"], p.inputs["Normal"])
    for uvn in (t, tn):
        uvm = N.new("ShaderNodeUVMap"); L_.new(uvm.outputs["UV"], uvn.inputs["Vector"])
    L_.new(p.outputs[0], N[m["out"]].inputs["Surface"])
sc.render.engine = "BLENDER_EEVEE"; sc.render.film_transparent = True
w = bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.9
bpy.ops.object.light_add(type="AREA", location=(3, 3, 4)); key = bpy.context.object; key.data.energy = 400; key.data.size = 3
key.rotation_euler = (Vector((0, 0, 0)) - key.location).to_track_quat("-Z", "Y").to_euler()
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
def look(loc, tgt, ortho=None, wpx=800, hpx=800, name="x.png"):
    cam.location = Vector(loc); cam.rotation_euler = (Vector(tgt) - cam.location).to_track_quat("-Z", "Y").to_euler()
    if ortho: cam.data.type = "ORTHO"; cam.data.ortho_scale = ortho
    else: cam.data.type = "PERSP"; cam.data.lens = 55
    sc.render.resolution_x, sc.render.resolution_y = wpx, hpx; sc.render.filepath = os.path.join(GATE, name); bpy.ops.render.render(write_still=True)
H = Vector((0, 0, 0.1))
ob.rotation_euler = (0, 0, 0)
look((10, 0, 0.1), H, 3.2, name="sil_side.png")      # camera on +X
look((0, 10, 0.1), H, 3.2, name="sil_front.png")     # camera on +Y (face front); droop (+X) on the viewer's LEFT here
look((0, -10, 0.1), H, 3.2, name="sil_back.png")
cam.data.type = "ORTHO"; cam.location = (0, 0, 10); cam.rotation_euler = (0, 0, 0); sc.render.filepath = os.path.join(GATE, "sil_top.png"); bpy.ops.render.render(write_still=True)
look((3.6, 4.4, 1.6), H, name="q34.png")
look((-3.0, 4.6, 1.2), H, name="q34_other.png")

# ---------------- export glb (mesh + skin) ----------------
for o in sc.objects: o.select_set(o in (ob, rig))
bpy.context.view_layer.objects.active = rig
glb = os.path.join(OUT, "SantaHatSmooth.glb")
bpy.ops.export_scene.gltf(filepath=glb, use_selection=True, export_format="GLB", export_yup=True, export_apply=False,
                          export_skins=True, export_animations=False, export_materials="NONE")
print("glb", glb, os.path.getsize(glb))
