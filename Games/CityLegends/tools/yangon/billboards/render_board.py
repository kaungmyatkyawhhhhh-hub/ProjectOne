"""render_board.py: Blender 3.6 headless pictures of the boards: blender -b --factory-startup -P render_board.py -- <out dir> <views|...>
Reads model/boards.npz, the steel picture and (when made) the ad atlases. Back faces are cut away as Roblox does."""
import bpy, sys, os, math, json
import numpy as np
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__)); IMP = os.path.join(HERE, "..", "..", "..", "imports", "billboards")
Z = np.load(os.path.join(HERE, "model/boards.npz")); INFO = json.load(open(os.path.join(HERE, "model/boards.json")))
bl = lambda p: (p[0], -p[2], p[1])  # Roblox (x, y up, z) -> Blender
def image(p, cs="sRGB"):
    i = bpy.data.images.load(os.path.abspath(p), check_existing=True); i.colorspace_settings.name = cs; return i
def mat(name, tex=None, col=None, emit=0.0, cull=True, vcol=False, rough=.62, rect=None, emit_col=(1, .95, .85, 1)):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; n = nt.nodes; pb = next(x for x in n if x.type == "BSDF_PRINCIPLED"); out = next(x for x in n if x.type == "OUTPUT_MATERIAL")
    pb.inputs["Roughness"].default_value = rough; pb.inputs["Specular"].default_value = .3
    if tex:
        t = n.new("ShaderNodeTexImage"); t.image = tex; t.interpolation = "Linear"; src = t.outputs["Color"]
        if vcol:
            a = n.new("ShaderNodeVertexColor"); a.layer_name = "Col"; x = n.new("ShaderNodeMixRGB"); x.blend_type = "MULTIPLY"; x.inputs[0].default_value = 1; nt.links.new(src, x.inputs[1]); nt.links.new(a.outputs["Color"], x.inputs[2]); src = x.outputs["Color"]
        nt.links.new(src, pb.inputs["Base Color"])
        if emit: nt.links.new(src, pb.inputs["Emission"]); pb.inputs["Emission Strength"].default_value = emit
    else:
        pb.inputs["Base Color"].default_value = (*col, 1)
        if emit: pb.inputs["Emission"].default_value = emit_col; pb.inputs["Emission Strength"].default_value = emit
    if cull:
        g = n.new("ShaderNodeNewGeometry"); tr = n.new("ShaderNodeBsdfTransparent"); mx = n.new("ShaderNodeMixShader")
        nt.links.new(g.outputs["Backfacing"], mx.inputs[0]); nt.links.new(pb.outputs[0], mx.inputs[1]); nt.links.new(tr.outputs[0], mx.inputs[2]); nt.links.new(mx.outputs[0], out.inputs[0])
    return m
def steel(key, m, at=(0, 0, 0), yaw=0):
    P, N, U, C, T = [Z[f"{key}_{k}"] for k in "PNUCT"]; me = bpy.data.meshes.new(key)
    me.from_pydata([bl(p) for p in P], [], T.reshape(-1, 3).tolist()); uv = me.uv_layers.new(name="UV"); vc = me.vertex_colors.new(name="Col")
    uv = me.uv_layers["UV"]; L = np.array([l.vertex_index for l in me.loops]); uvs = U[L].copy(); uvs[:, 1] = 1 - uvs[:, 1]
    uv.data.foreach_set("uv", uvs.ravel()); c = np.ones((len(L), 4)); c[:, :3] = C[L] / 255.0; me.vertex_colors["Col"].data.foreach_set("color", c.ravel())
    me.use_auto_smooth = True; me.normals_split_custom_set_from_vertices([bl(q) for q in N])
    o = bpy.data.objects.new(key, me); me.materials.append(m); bpy.context.collection.objects.link(o); o.location = bl(at); o.rotation_euler = (0, 0, yaw); return o
def quad(name, pts, uvs, m):
    me = bpy.data.meshes.new(name); me.from_pydata([bl(p) for p in pts], [], [(0, 1, 2, 3)]); me.uv_layers.new(name="UV"); d = me.uv_layers["UV"].data
    for i, l in enumerate(me.loops): d[i].uv = uvs[l.vertex_index]
    me.materials.append(m); o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); return o
def ad(size, face, m, rect=(0, 0, 1, 1), at=(0, 0, 0), yaw=0):
    (w, h, d), (cx, cy, cz) = INFO[size]["face"], INFO[size]["at"]; s = face; z = cz + s * d / 2; x0, x1 = (cx + w / 2, cx - w / 2) if s < 0 else (cx - w / 2, cx + w / 2)
    u0, v0, u1, v1 = rect; o = quad("ad", [(x0, cy - h / 2, z), (x1, cy - h / 2, z), (x1, cy + h / 2, z), (x0, cy + h / 2, z)], [(u0, 1 - v1), (u1, 1 - v1), (u1, 1 - v0), (u0, 1 - v0)], m)
    o.location = bl(at); o.rotation_euler = (0, 0, yaw); return o
def cam(eye, at, fov=50, ortho=None):
    c = bpy.data.cameras.new("c"); o = bpy.data.objects.new("c", c); bpy.context.collection.objects.link(o); o.location = bl(eye); d = Vector(bl(at)) - Vector(bl(eye)); o.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    c.clip_end = 4000; c.angle = math.radians(fov)
    if ortho: c.type = "ORTHO"; c.ortho_scale = ortho
    bpy.context.scene.camera = o; return o
def world(col, k):
    w = bpy.data.worlds.new("w"); w.use_nodes = True; b = next(x for x in w.node_tree.nodes if x.type == "BACKGROUND"); b.inputs[0].default_value = (*col, 1); b.inputs[1].default_value = k; bpy.context.scene.world = w; return w
def sun(d, k, col=(1, .95, .87)):
    l = bpy.data.lights.new("s", "SUN"); l.energy = k; l.color = col; l.angle = .01; o = bpy.data.objects.new("s", l); bpy.context.collection.objects.link(o); o.rotation_euler = Vector(bl(d)).to_track_quat("-Z", "Y").to_euler(); return o
def go(path, w, h, samples=40):
    s = bpy.context.scene; s.render.engine = "CYCLES"; s.cycles.samples = samples; s.cycles.use_denoising = True; s.render.resolution_x, s.render.resolution_y = w, h; s.view_settings.view_transform = "Standard"
    s.cycles.transparent_max_bounces = 12; s.render.threads_mode = "FIXED"; s.render.threads = 6; s.render.filepath = path; bpy.ops.render.render(write_still=True)
def clear():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
def views(out):
    st = mat("steel", image(os.path.join(IMP, "board_steel.png")), vcol=True); gl = mat("glass", col=(.9, .9, .86)); vin = mat("vin", col=(.55, .56, .55)); gr = mat("ground", col=(.32, .31, .29), cull=False)
    for size, t in (("L", 34), ("S", 27)):
        clear(); steel("BB" + size, st); steel("LN" + size, gl); ad(size, -1, vin)
        if size == "L": ad(size, 1, vin)
        quad("g", [(-200, 0, 200), (200, 0, 200), (200, 0, -200), (-200, 0, -200)], [(0, 0)] * 4, gr); world((.62, .72, .85), .75); sun((-.5, -1, .75), 3.2)
        mid = t / 2
        for name, eye in (("front", (0, mid, -90)), ("back", (0, mid, 90)), ("side", (90, mid, 0))): cam(eye, (0, mid, 0), ortho=t * 1.25); go(os.path.join(out, f"{size}_{name}.png"), 800, 660, 24)
        cam((34, 5, -44), (0, t * .56, 0), 48); go(os.path.join(out, f"{size}_three_quarter.png"), 960, 760, 32)
        cam((-22, 5, 34), (0, t * .6, 0), 52); go(os.path.join(out, f"{size}_back34.png"), 960, 760, 32)
        cam((9, 6, -9), (0, 3.5, 0), 50); go(os.path.join(out, f"{size}_foot_close.png"), 700, 560, 24)
        cam((16, 14, -20), (2, 22 if size == "L" else 19, 0), 55); go(os.path.join(out, f"{size}_under_close.png"), 960, 700, 32)
if __name__ == "__main__" and "views" in sys.argv:
    views(sys.argv[sys.argv.index("--") + 1])
