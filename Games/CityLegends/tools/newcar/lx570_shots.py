"""LX 570: Cycles pictures.  blender -b --factory-startup -P lx570_shots.py -- <out prefix> <views json or file> [paint r,g,b] [size] [samples] [blend]
view: [name, eye xyz, look xyz, lens mm]. The model's own wheels stand in (only for the picture)."""
import bpy, sys, json, os, math
import numpy as np
from mathutils import Vector
a = sys.argv[sys.argv.index("--") + 1:]; ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")); D = ROOT + "/build/new4/lexis_lx570/"
V = json.load(open(a[1])) if os.path.exists(a[1]) else json.loads(a[1]); paint = a[2] if len(a) > 2 else "-"; W = int(a[3]) if len(a) > 3 else 900; S = int(a[4]) if len(a) > 4 else 48
bpy.ops.wm.open_mainfile(filepath=a[5] if len(a) > 5 else D + "body2.blend"); sc = bpy.context.scene
def mat(name, c, r, m=0, **k):
    t = bpy.data.materials.new(name); t.use_nodes = True; b = next(q for q in t.node_tree.nodes if q.type == "BSDF_PRINCIPLED"); b.inputs["Base Color"].default_value = [(v / 255) ** 2.2 for v in c] + [1]; b.inputs["Roughness"].default_value = r; b.inputs["Metallic"].default_value = m
    for q, v in k.items(): b.inputs[q].default_value = v
    return t
for t in bpy.data.materials:
    if t.name.startswith("SeeThrough"):  # clear glass that reflects: a see-through layer, as the game draws it
        n = t.node_tree; b = next(q for q in n.nodes if q.type == "BSDF_PRINCIPLED"); o = next(q for q in n.nodes if q.type == "OUTPUT_MATERIAL"); tr = n.nodes.new("ShaderNodeBsdfTransparent"); mx = n.nodes.new("ShaderNodeMixShader"); fr = n.nodes.new("ShaderNodeFresnel"); mp = n.nodes.new("ShaderNodeMath"); fr.inputs[0].default_value = 1.5
        gl = n.nodes.new("ShaderNodeBsdfGlossy"); gl.inputs[1].default_value = .02; tint = {"SeeThrough_Window": (.16, .18, .19, 1), "SeeThrough_Lens": (.97, .98, .98, 1), "SeeThrough_Lens_Red": (.62, .02, .03, 1)}[t.name]; tr.inputs[0].default_value = tint
        base = {"SeeThrough_Window": .02, "SeeThrough_Lens": .01, "SeeThrough_Lens_Red": .01}[t.name]; mp.operation = "MULTIPLY_ADD"; mp.inputs[1].default_value = 1 - base; mp.inputs[2].default_value = base
        n.links.new(fr.outputs[0], mp.inputs[0]); n.links.new(mp.outputs[0], mx.inputs[0]); n.links.new(tr.outputs[0], mx.inputs[1]); n.links.new(gl.outputs[0], mx.inputs[2]); n.links.new(mx.outputs[0], o.inputs[0])
    if t.name == "Body_Paint" and paint != "-": next(q for q in t.node_tree.nodes if q.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = [(float(v) / 255) ** 2.2 for v in paint.split(",")] + [1]
for o in list(sc.objects):
    if o.name.startswith("LampFx"):
        lit = os.environ.get("LIT", "").split(","); role = o.name[7:]; o.hide_render = not any(q and role.startswith(q) for q in lit)
        if not o.hide_render:
            c = (1, .3, .0) if "Turn" in role else (1, .02, .02) if role.startswith(("Tail", "Stop")) else (.9, .95, 1); t = mat("lit" + role, (0, 0, 0), .5); b = next(q for q in t.node_tree.nodes if q.type == "BSDF_PRINCIPLED"); b.inputs["Emission"].default_value = (*c, 1); b.inputs["Emission Strength"].default_value = 3; o.data.materials.clear(); o.data.materials.append(t)
Z = np.load(D + "w/sorted.npz")
for word, m in (("gum", mat("tyre", (26, 26, 27), .8)), ("rims_2", mat("rim", (190, 192, 196), .25, .9)), ("rims_1", mat("rimd", (60, 61, 65), .35, .7)), ("brake", mat("disc", (120, 120, 122), .35, 1))):
    k = (Z["part"] == "-wheel") & np.char.startswith(Z["mat"], word)
    p = Z["P"][k]; me = bpy.data.meshes.new(word); me.from_pydata(p.reshape(-1, 3).tolist(), [], np.arange(len(p) * 3).reshape(-1, 3).tolist()); me.materials.append(m); me.polygons.foreach_set("use_smooth", [True] * len(p)); me.use_auto_smooth = True; me.normals_split_custom_set(Z["N"][k].reshape(-1, 3).tolist()); sc.collection.objects.link(bpy.data.objects.new(word, me))
def box(x0, y0, z0, x1, y1, z1, m): bpy.ops.mesh.primitive_cube_add(size=1, location=((x0 + x1) / 2, (y0 + y1) / 2, (z0 + z1) / 2), scale=(x1 - x0, y1 - y0, z1 - z0)); bpy.context.object.data.materials.append(m)
g = mat("asphalt", (92, 92, 90), .85); box(-60, -60, -1.018, 60, 60, -.018, g)
wall, trees = mat("wall", (168, 162, 150), .9), mat("trees", (44, 62, 34), 1)   # a street round it: a black car is only what it mirrors
for x0, y0, x1, y1, h, m in ((-26, -40, -22, -6, 5, wall), (-26, -2, -22, 14, 8, trees), (-26, 18, -22, 40, 6, wall), (22, -40, 26, -12, 7, trees), (22, -8, 26, 10, 5, wall), (22, 14, 26, 40, 8, trees), (-18, -34, -4, -30, 6, trees), (2, -34, 18, -30, 4.5, wall), (-18, 30, 0, 34, 5, wall), (4, 30, 18, 34, 7, trees)): box(x0, y0, -.1, x1, y1, h, m)
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; n = w.node_tree; sky = n.nodes.new("ShaderNodeTexSky"); sky.sky_type = "NISHITA"; sky.sun_elevation = math.radians(48); sky.sun_rotation = math.radians(200); sky.sun_size = math.radians(1.2); sky.sun_intensity = .5; bg = next(q for q in n.nodes if q.type == "BACKGROUND"); bg.inputs[1].default_value = .22; n.links.new(sky.outputs[0], bg.inputs[0])
sc.render.engine = "CYCLES"; sc.cycles.samples = S; sc.cycles.use_denoising = True; sc.cycles.max_bounces = 8; sc.cycles.transparent_max_bounces = 24; sc.view_settings.view_transform = "Filmic"; sc.view_settings.look = "Medium High Contrast"
sc.render.resolution_x, sc.render.resolution_y = W, int(W * .64); sc.render.threads_mode = "FIXED"; sc.render.threads = 8
cd = bpy.data.cameras.new("c"); cam = bpy.data.objects.new("c", cd); sc.collection.objects.link(cam); sc.camera = cam
for name, eye, look, lens in V:
    cam.location = eye; cam.rotation_euler = (Vector(look) - Vector(eye)).to_track_quat("-Z", "Y").to_euler(); cd.lens = lens; sc.render.filepath = a[0] + name + ".png"; bpy.ops.render.render(write_still=True)
