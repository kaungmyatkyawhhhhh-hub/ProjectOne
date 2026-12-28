"""Cycles pictures of the car through the cameras of the real photos (cams.json).
    blender -b --factory-startup -P shots.py -- <car.blend> <out folder> <view,view..> [paint r,g,b] [samples] [width]"""
import bpy, sys, math, os, random, json
import numpy as np
from mathutils import Matrix, Vector
A = sys.argv[sys.argv.index("--") + 1:]; HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE + "/../../.."); bpy.ops.wm.open_mainfile(filepath=A[0]); OUT = A[1]; sc = bpy.context.scene; os.makedirs(OUT, exist_ok=True)
sys.path.insert(0, HERE); import photo
want = A[2].split(","); rgb = [(int(v) / 255) ** 2.2 for v in (A[3] if len(A) > 3 and A[3] else "168,170,173").split(",")]; spp = int(A[4]) if len(A) > 4 else 64; W = int(A[5]) if len(A) > 5 else 900
def mat(name, col, rough=.5, metal=0., coat=0., trans=0., emit=0.):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); b.inputs["Base Color"].default_value = (*col, 1); b.inputs["Roughness"].default_value = rough; b.inputs["Metallic"].default_value = metal; b.inputs["Clearcoat"].default_value = coat; b.inputs["Clearcoat Roughness"].default_value = .02
    if emit: b.inputs["Emission"].default_value = (*col, 1); b.inputs["Emission Strength"].default_value = emit
    if trans:
        g = nt.nodes.new("ShaderNodeBsdfGlossy"); g.inputs["Roughness"].default_value = .01; t = nt.nodes.new("ShaderNodeBsdfTransparent"); t.inputs["Color"].default_value = (*col, 1); f = nt.nodes.new("ShaderNodeFresnel"); f.inputs["IOR"].default_value = 1.5; x = nt.nodes.new("ShaderNodeMixShader"); o = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL")
        nt.links.new(f.outputs[0], x.inputs[0]); nt.links.new(t.outputs[0], x.inputs[1]); nt.links.new(g.outputs[0], x.inputs[2]); nt.links.new(x.outputs[0], o.inputs[0])
    return m
lit = os.environ.get("LIT") == "1"
M = {"Body_Paint": mat("paint", rgb, .30, .6 if max(rgb) < .7 else 0, 1.), "SeeThrough_Window": mat("glass", (.16, .19, .19), trans=1), "SeeThrough_Lens_Red": mat("redglass", (.92, .17, .50), trans=1), "SeeThrough_Lens_Head": mat("clear", (.97, .98, .99), trans=1)}
if lit: M.update({"LampFx_Head": mat("led", (1, .97, .92), emit=14), "LampFx_Tail": mat("tl", (1, .03, .02), emit=7), "LampFx_Turn": mat("tn", (1, .35, .02), emit=6)})
for o in [o for o in sc.objects if o.type == "MESH"]:
    if o.name.startswith("LampFx") and not (lit and any(o.name.startswith(k) for k in M)): o.hide_render = True; continue
    k = next((k for k in M if o.name.startswith(k)), None)
    if k: o.data.materials.clear(); o.data.materials.append(M[k])
g = ROOT + "/build/wheels4/bentz_cla45/BentzCla45_wheel.glb"; old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=g); bpy.context.view_layer.update(); ws = [o for o in bpy.data.objects if o not in old and o.type == "MESH"]; print("WHEEL", [(o.name, [round(v, 3) for v in o.dimensions]) for o in ws])
ws = [o for o in ws if "_Front_" in o.name]; P = np.concatenate([np.array([(o.matrix_world @ v.co)[:] for v in o.data.vertices]) for o in ws]); lo, hi = P.min(0), P.max(0); sz = hi - lo; ax = int(np.argmin(sz)); r = np.delete(sz, ax).max() / 2; base = Matrix.Translation(Vector(-(lo + hi) / 2)); print("wheel box", lo, hi)
R = {0: Matrix.Identity(4), 1: Matrix.Rotation(math.radians(90), 4, "Z"), 2: Matrix.Rotation(math.radians(90), 4, "Y")}[ax]; face = os.environ.get("WFACE", "1") == "1"; s = .3226 / r
for x, y in ((1, -1.35), (-1, -1.35), (1, 1.352), (-1, 1.352)):
    for o in ws: c = o.copy(); sc.collection.objects.link(c); c.parent = None; c.matrix_world = Matrix.Translation((x * .755, y, .3226)) @ Matrix.Rotation(math.pi if (x < 0) == face else 0, 4, "Z") @ Matrix.Scale(s, 4) @ R @ base @ o.matrix_world
for o in ws: o.hide_render = True
def noise(m, a, b, scale, bump=0.):
    nt = m.node_tree; p = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); n = nt.nodes.new("ShaderNodeTexNoise"); n.inputs["Scale"].default_value = scale; n.inputs["Detail"].default_value = 8; c = nt.nodes.new("ShaderNodeValToRGB"); c.color_ramp.elements[0].color = (*a, 1); c.color_ramp.elements[1].color = (*b, 1); c.color_ramp.elements[0].position = .35; c.color_ramp.elements[1].position = .7; g = nt.nodes.new("ShaderNodeTexCoord"); nt.links.new(g.outputs["Object"], n.inputs["Vector"]); nt.links.new(n.outputs[0], c.inputs[0]); nt.links.new(c.outputs[0], p.inputs["Base Color"])
    if bump: q = nt.nodes.new("ShaderNodeBump"); q.inputs["Strength"].default_value = bump; q.inputs["Distance"].default_value = .01; nt.links.new(n.outputs[0], q.inputs["Height"]); nt.links.new(q.outputs[0], p.inputs["Normal"])
def block(x, y, w, d, h, m, z=0): bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y, z + h / 2)); o = bpy.context.object; o.scale = (w, d, h); bpy.ops.object.transform_apply(location=False); o.data.materials.append(m)
bpy.ops.mesh.primitive_plane_add(size=200); gr = mat("asphalt", (.07, .07, .07), .85); noise(gr, (.045, .045, .044), (.12, .118, .11), 160, .5); bpy.context.object.scale = (1, 1, 1); bpy.context.object.data.materials.append(gr)
br = mat("brick", (.25, .08, .05), .85); nt = br.node_tree; t = nt.nodes.new("ShaderNodeTexBrick"); t.inputs["Color1"].default_value = (.30, .085, .05, 1); t.inputs["Color2"].default_value = (.20, .05, .035, 1); t.inputs["Mortar"].default_value = (.35, .30, .26, 1); t.inputs["Scale"].default_value = 4.5; co = nt.nodes.new("ShaderNodeTexCoord"); mp = nt.nodes.new("ShaderNodeMapping"); mp.inputs["Rotation"].default_value = (0, math.radians(90), math.radians(90)); nt.links.new(co.outputs["Object"], mp.inputs[0]); nt.links.new(mp.outputs[0], t.inputs[0]); nt.links.new(t.outputs[0], next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"])
side = 1 if want[0] in ("f34R", "headlamp", "intake", "zoom1", "r34", "taillamp", "rearcorner", "diffuser") else -1
block(side * 3.6, 0, .3, 26, 5, br); block(side * 2.6, 0, 1.7, 26, .13, mat("kerb", (.22, .21, .19), .9)); random.seed(4); tree = [mat("t%d" % i, c, .9) for i, c in enumerate(((.02, .045, .012), (.035, .06, .015), (.05, .055, .02)))]
for i in range(0 if os.environ.get("NOTREE") else 60): a = -1.5 + 3 * i / 60 + (math.pi if side > 0 else 0); q = 16 + random.random() * 6; bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1.5 + random.random() * 1.8, location=(q * math.cos(a), q * math.sin(a), 1 + random.random() * 2)); bpy.context.object.data.materials.append(tree[i % 3])
w = bpy.data.worlds.new("sky"); sc.world = w; w.use_nodes = True; nt = w.node_tree; bg = next(n for n in nt.nodes if n.type == "BACKGROUND"); tc = nt.nodes.new("ShaderNodeTexCoord"); nz = nt.nodes.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 3; nz.inputs["Detail"].default_value = 6; cr = nt.nodes.new("ShaderNodeValToRGB"); cr.color_ramp.elements[0].color = (.42, .50, .62, 1); cr.color_ramp.elements[1].color = (1, 1, 1, 1); cr.color_ramp.elements[0].position = .35; cr.color_ramp.elements[1].position = .62; nt.links.new(tc.outputs["Generated"], nz.inputs[0]); nt.links.new(nz.outputs[0], cr.inputs[0]); nt.links.new(cr.outputs[0], bg.inputs[0]); bg.inputs[1].default_value = .12 if lit else 1.7
sc.render.engine = "CYCLES"; sc.cycles.samples = spp; sc.cycles.use_denoising = True; sc.view_settings.view_transform = "Filmic"; sc.view_settings.look = "Medium High Contrast"; sc.cycles.transparent_max_bounces = 24
try:
    pr = bpy.context.preferences.addons["cycles"].preferences
    for k in ("OPTIX", "CUDA", "HIP"):
        try: pr.compute_device_type = k; pr.get_devices(); on = [d for d in pr.devices if d.type == k]
        except Exception: on = []
        if on: [setattr(d, "use", d.type == k) for d in pr.devices]; sc.cycles.device = "GPU"; print("GPU", k); break
except Exception as e: print("cpu", e)
cd = bpy.data.cameras.new("cam"); cam = bpy.data.objects.new("cam", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.clip_start = .05; cd.clip_end = 300; cd.sensor_width = 36; sc.render.resolution_x = W; sc.render.resolution_y = round(W * 853 / 1280)
for v in want:
    key, c = photo.CROP[v]; q, m = photo.Q[key]; Rm = photo.rot(q[:3]); e = -Rm.T @ np.array(q[3:6]); f = math.exp(q[6]); x0, y0, cw = c or (0, 0, 1280); k = 1280 / cw; mx, my, f = (m[0] - x0) * k, (m[1] - y0) * k, f * k
    cam.matrix_world = Matrix(np.vstack([np.c_[np.stack([Rm[0], -Rm[1], -Rm[2]], 1), e], [0, 0, 0, 1]]).tolist()); cd.lens = f / 1280 * 36; cd.shift_x = (640 - mx) / 1280; cd.shift_y = (my - 426.5) / 1280; sc.render.filepath = os.path.join(OUT, v + ".png"); bpy.ops.render.render(write_still=True); print("SHOT", v)
