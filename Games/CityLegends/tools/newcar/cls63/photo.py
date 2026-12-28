"""Cycles pictures of the finished car from the same places as the real photos.
    blender -b --factory-startup -P photo.py -- <car.blend> <out folder> [view,view..] [paint r,g,b 0-255] [samples]"""
import bpy, sys, math, os, random
from mathutils import Vector, Matrix
A = sys.argv[sys.argv.index("--") + 1:]; HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE + "/../../.."); bpy.ops.wm.open_mainfile(filepath=A[0]); OUT = A[1]; sc = bpy.context.scene
VIEWS = {  # eye, look, lens, size
 "front": ((0, -4.75, 1.05), (0, -1.6, .60), 41, (900, 600)), "front34_red": ((3.75, -6.3, 1.55), (.12, -.45, .52), 58, (900, 680)), "side": ((9.0, .05, 1.15), (0, .05, .62), 60, (900, 500)),
 "rear": ((0, 5.35, 1.15), (0, 1.6, .64), 45, (900, 600)), "rear34_white": ((-3.1, 5.9, 1.75), (-.10, .75, .55), 50, (900, 600)), "lamp": ((1.75, -3.7, 1.0), (.66, -1.98, .60), 95, (900, 600)), "pipes": ((-1.5, 4.1, .75), (-.35, 2.4, .42), 70, (900, 600)), "low": ((1.4, -3.9, .55), (.42, -2.1, .42), 70, (900, 600)), "above": ((2.6, -4.2, 3.0), (0, -.2, .6), 45, (900, 600))}
want = A[2].split(",") if len(A) > 2 and A[2] else list(VIEWS)[:5]; rgb = [(int(v) / 255) ** 2.2 for v in (A[3] if len(A) > 3 and A[3] else "92,88,82").split(",")]; spp = int(A[4]) if len(A) > 4 else 96
def mat(name, col, rough=.5, metal=0., coat=0., trans=0., emit=0.):
    m = bpy.data.materials.new(name); m.use_nodes = True; b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); b.inputs["Base Color"].default_value = (*col, 1); b.inputs["Roughness"].default_value = rough; b.inputs["Metallic"].default_value = metal; b.inputs["Clearcoat"].default_value = coat; b.inputs["Clearcoat Roughness"].default_value = .02
    if emit: b.inputs["Emission"].default_value = (*col, 1); b.inputs["Emission Strength"].default_value = emit
    if trans:
        nt = m.node_tree; g = nt.nodes.new("ShaderNodeBsdfGlossy"); g.inputs["Roughness"].default_value = .01; t = nt.nodes.new("ShaderNodeBsdfTransparent"); t.inputs["Color"].default_value = (*col, 1); f = nt.nodes.new("ShaderNodeFresnel"); f.inputs["IOR"].default_value = 1.45; x = nt.nodes.new("ShaderNodeMixShader"); o = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL")
        nt.links.new(f.outputs[0], x.inputs[0]); nt.links.new(t.outputs[0], x.inputs[1]); nt.links.new(g.outputs[0], x.inputs[2]); nt.links.new(x.outputs[0], o.inputs[0])
    return m
M = {"Body_Paint": mat("paint", rgb, .32, .55, 1.), "Body_JambCover": mat("jamb", (.01, .01, .01), .8), "SeeThrough_Window": mat("glass", (.30, .34, .33), trans=1), "SeeThrough_Lens_Red": mat("redglass", (.92, .10, .07), trans=1), "SeeThrough_Lens": mat("clear", (.96, .97, .98), trans=1), "Body_Chrome2": mat("smoke", (.22, .23, .24), .12, 1), "Body_Chrome": mat("chrome", (.82, .83, .84), .07, 1), "Body_Trim2": mat("gloss", (.006, .006, .007), .08), "Body_Trim": mat("matt", (.012, .012, .013), .55), "Body_Net": mat("net", (.012, .012, .013), .3), "Body_Dark": mat("dark", (.002, .002, .002), .9),
     "LampFx_Head": mat("led", (.55, .58, .62), .05, 0, 1), "LampFx_Drl": mat("drl", (.72, .75, .8), .08, 0, 1), "LampFx_Turn": mat("amber", (.42, .10, .02), .15), "LampFx_Tail": mat("tail", (.85, .03, .02), .15), "LampFx_Stop": mat("stop", (.80, .025, .018), .2), "LampFx_Reverse": mat("rev", (.75, .76, .78), .2), "Body_Lamp_Red": mat("lred", (.35, .01, .01), .2)}
for o in [o for o in sc.objects if o.type == "MESH"]:
    k = next((k for k in M if o.name.startswith(k)), None)
    if k: o.data.materials.clear(); o.data.materials.append(M[k])
# wheels of the other helper: one front and one rear wheel in the file, axle along x, face towards +x
g = ROOT + "/build/wheels4/bentz_cls63s/BentzCls63s_wheel.glb"
if os.path.exists(g):
    old = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=g); W = [o for o in bpy.data.objects if o not in old and o.type == "MESH"]; bpy.context.view_layer.update(); face = -1 if os.environ.get("WFACE") == "0" else 1
    for key, y, wd in (("_Front_", -1.437, .255), ("_Rear_", 1.437, .285)):
        S = [o for o in W if key in o.name]; ty = [o for o in S if "Tyre" in o.name]; P = [o.matrix_world @ v.co for o in ty for v in o.data.vertices]; lo, hi = (Vector([f(p[i] for p in P) for i in range(3)]) for f in (min, max)); c, sz = (lo + hi) / 2, hi - lo; ax = min(range(3), key=lambda i: sz[i]); R = max(sz) / 2; k = .331 / R; kw = wd / sz[ax]
        print("WHEEL", key, "axis", ax, "size", [round(v, 3) for v in sz], len(S)); turn = Matrix() if ax == 0 else Matrix.Rotation(-math.pi / 2, 4, "Z") if ax == 1 else Matrix.Rotation(math.pi / 2, 4, "Y")
        for side in (1, -1):
            fl = Matrix.Scale(side * face, 4, (1, 0, 0)); T = Matrix.Translation((side * (.800 - .0 if key == "_Front_" else .795), y, .331)) @ fl @ Matrix.Diagonal((kw, k, k, 1)) @ turn @ Matrix.Translation(-c)
            for o in S: q = o.copy(); q.data = o.data; sc.collection.objects.link(q); q.parent = None; q.matrix_world = T @ o.matrix_world
    for o in W: o.hide_render = True

def block(x, y, w, d, h, m): bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y, h / 2)); o = bpy.context.object; o.scale = (w, d, h); o.data.materials.append(m)
bpy.ops.mesh.primitive_plane_add(size=300); gr = mat("asphalt", (.055, .054, .052), .8); bpy.context.object.data.materials.append(gr); nt = gr.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); no = nt.nodes.new("ShaderNodeTexNoise"); no.inputs["Scale"].default_value = 900; cr = nt.nodes.new("ShaderNodeValToRGB"); cr.color_ramp.elements[0].color = (.022, .022, .021, 1); cr.color_ramp.elements[1].color = (.13, .128, .122, 1); nt.links.new(no.outputs[0], cr.inputs[0]); nt.links.new(cr.outputs[0], b.inputs["Base Color"]); no.inputs["Scale"].default_value = 260
random.seed(4); tree = [mat("t%d" % i, c, .9) for i, c in enumerate(((.02, .045, .012), (.035, .06, .015), (.05, .055, .02)))]
for i in range(150):
    a = random.random() * math.tau; q = 17 + random.random() * 16; bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2, radius=1.6 + random.random() * 2.2, location=(q * math.cos(a), q * math.sin(a), 1 + random.random() * 2.2)); o = bpy.context.object; o.data.materials.append(tree[i % 3]); [setattr(f, 'use_smooth', True) for f in o.data.polygons]; tx = bpy.data.textures.get('n') or bpy.data.textures.new('n', 'CLOUDS'); tx.noise_scale = .5; o.modifiers.new('s', 'SUBSURF').render_levels = 2; m = o.modifiers.new('d', 'DISPLACE'); m.texture = tx; m.strength = .9; m.texture_coords = 'GLOBAL'
block(-15, 6, 1, 18, 4, mat("wall", (.45, .42, .37), .8))
w = bpy.data.worlds.new("sky"); sc.world = w; w.use_nodes = True; sky = w.node_tree.nodes.new("ShaderNodeTexSky"); sky.sun_elevation = math.radians(48); sky.sun_rotation = math.radians(150); sky.sun_size = math.radians(3); sky.sun_intensity = .5; bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND"); w.node_tree.links.new(sky.outputs[0], bg.inputs[0]); bg.inputs[1].default_value = .13
sc.render.engine = "CYCLES"; sc.cycles.samples = spp; sc.cycles.use_denoising = True; sc.view_settings.view_transform = "Filmic"; sc.view_settings.look = "Medium High Contrast"; sc.cycles.transparent_max_bounces = 24
try:
    pr = bpy.context.preferences.addons["cycles"].preferences
    for t in ("OPTIX", "CUDA", "HIP"):
        try: pr.compute_device_type = t; pr.get_devices(); on = [d for d in pr.devices if d.type == t]
        except Exception: on = []
        if on:
            for d in pr.devices: d.use = d.type == t
            sc.cycles.device = "GPU"; print("GPU", t); break
except Exception as e: print("cpu", e)
cd = bpy.data.cameras.new("cam"); cam = bpy.data.objects.new("cam", cd); sc.collection.objects.link(cam); sc.camera = cam; cd.clip_start = .05; cd.clip_end = 500; sc.render.image_settings.file_format = "PNG"
for v in want: e, l, f, (x, y) = VIEWS[v]; cam.location = e; cam.rotation_euler = (Vector(l) - Vector(e)).to_track_quat("-Z", "Y").to_euler(); cd.lens = f; sc.render.resolution_x, sc.render.resolution_y = x, y; sc.render.filepath = os.path.join(OUT, "p_%s.png" % v); bpy.ops.render.render(write_still=True); print("PIC", v)
