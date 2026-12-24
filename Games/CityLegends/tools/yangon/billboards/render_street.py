"""render_street.py: the finished boards beside a road from a driver's eyes, day and night (Blender 3.6 headless, Cycles).
blender -b --factory-startup -P render_street.py -- <out dir> <day|night> <L|S|walk|shelter> [ad number]   Studs; the driver heads along -Z."""
import bpy, sys, os, math, random
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from render_board import *
G = os.path.abspath(os.path.join(HERE, "..", "..", "..")); a = sys.argv[sys.argv.index("--") + 1:]; out, when, shot = a[:3]; pick = int(a[3]) if len(a) > 3 else 4
night = when == "night"; random.seed(4); clear()
S = bpy.context.scene
def tiled(name, path, scale, tint=(1, 1, 1), rough=.9):
    m = mat(name, image(path), rough=rough, cull=False); nt = m.node_tree; t = next(n for n in nt.nodes if n.type == "TEX_IMAGE"); c = nt.nodes.new("ShaderNodeTexCoord"); mp = nt.nodes.new("ShaderNodeMapping"); mp.inputs["Scale"].default_value = (1 / scale,) * 3
    nt.links.new(c.outputs["Object"], mp.inputs[0]); nt.links.new(mp.outputs[0], t.inputs[0]); pb = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); x = nt.nodes.new("ShaderNodeMixRGB"); x.blend_type = "MULTIPLY"; x.inputs[0].default_value = 1; x.inputs[2].default_value = (*tint, 1); nt.links.new(t.outputs[0], x.inputs[1]); nt.links.new(x.outputs[0], pb.inputs["Base Color"]); return m
def box(x0, y0, z0, x1, y1, z1, m):
    me = bpy.data.meshes.new("b"); v = [bl((x, y, z)) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)]; me.from_pydata(v, [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]); me.materials.append(m); o = bpy.data.objects.new("b", me); bpy.context.collection.objects.link(o); return o
road = tiled("road", G + "/imports/road_surface/asphalt_color.png", 16, (.62, .62, .63)); conc = tiled("pave", G + "/imports/road_surface/concrete_color.png", 14, (.8, .77, .72))
paint = mat("paint", col=(.62, .62, .6), cull=False); red = mat("red", col=(.42, .05, .04), cull=False); white = mat("white", col=(.6, .6, .57), cull=False); grass = mat("grass", col=(.085, .12, .035), rough=1, cull=False); dirt = mat("dirt", col=(.2, .15, .1), rough=1, cull=False)
box(-66, -1, -900, 6.6, 0, 60, road); box(8, -1, -900, 21, .45, 60, conc); box(21, -1, -900, 400, .3, 60, grass); box(-500, -1, -900, -67, .4, 60, grass); box(-31, 0, -900, -29, .6, 60, white)
for z in range(-900, 60, 8): box(6.6, -1, z, 8, .55, z + 4, red); box(6.6, -1, z + 4, 8, .55, z + 8, white)
for z in range(-880, 40, 27):
    for x in (-6, -18, -42, -54): box(x - .22, 0, z, x + .22, .03, z + 9, paint)
# buildings behind the grass: painted walls, window bays, slabs, water tanks
gls = mat("gls", col=(.04, .055, .06), rough=.15, cull=False); lit = mat("lit", col=(1, .8, .5), emit=2.2 if night else 0, emit_col=(1, .72, .4, 1), cull=False)
def house(x0, z0, w, d, floors, col, face=-1):
    wall = mat("wall", col=col, cull=False); H = floors * 10 + 1; box(x0, 0, z0, x0 + d, H, z0 + w, wall)
    fx = x0 if face < 0 else x0 + d
    for f in range(floors):
        box(fx - .5, f * 10 + 9.6, z0 - .3, fx + .5, f * 10 + 10.2, z0 + w + .3, white)
        for i in range(int(w // 7)): zz = z0 + 2 + i * 7; g = lit if night and random.random() < .45 else gls; box(fx - .15, f * 10 + 3, zz, fx + .15, f * 10 + 8, zz + 4, g)
        for i in range(int(d // 8)): xx = x0 + 2 + i * 8; g = lit if night and random.random() < .4 else gls; box(xx, f * 10 + 3, z0 + w - .15, xx + 4, f * 10 + 8, z0 + w + .15, g)
    box(x0 + d * .3, H, z0 + w * .3, x0 + d * .6, H + 6, z0 + w * .6, wall)
z = -150; cols = [(.55, .5, .4), (.42, .5, .5), (.6, .56, .5), (.5, .36, .28), (.62, .6, .52), (.35, .42, .36)]
while z > -900: w = random.choice((30, 42, 50)); house(62 + random.uniform(0, 14), z - w, w, 45, random.choice((3, 4, 5, 6, 8)), random.choice(cols)); z -= w + random.uniform(4, 22)
z = -60
while z > -900: w = random.choice((30, 42, 50)); house(-150 - random.uniform(0, 10), z - w, w, 45, random.choice((3, 4, 6, 7)), random.choice(cols), 1); z -= w + random.uniform(4, 30)
wall = mat("cw", col=(.5, .47, .4), cull=False); box(50, 0, -900, 50.8, 6.5, 40, wall)
# the game's own street trees and vans
bpy.ops.import_scene.gltf(filepath=G + "/imports/trees/broadleaf.glb"); tr = {o.name: o for o in bpy.context.selected_objects if o.type == "MESH"}
at = image(G + "/imports/trees/tree_atlas.png"); lm = mat("leaf", at, rough=.85); nt = lm.node_tree; t = next(n for n in nt.nodes if n.type == "TEX_IMAGE"); mx = next(n for n in nt.nodes if n.type == "MIX_SHADER"); g = next(n for n in nt.nodes if n.type == "NEW_GEOMETRY"); th = nt.nodes.new("ShaderNodeMath"); th.operation = "LESS_THAN"; th.inputs[1].default_value = .5; nt.links.new(t.outputs["Alpha"], th.inputs[0]); mm = nt.nodes.new("ShaderNodeMath"); mm.operation = "MAXIMUM"; nt.links.new(th.outputs[0], mm.inputs[0]); nt.links.new(g.outputs["Backfacing"], mm.inputs[1]); nt.links.new(mm.outputs[0], mx.inputs[0])
for o in tr.values(): o.hide_render = True
def tree(kind, x, z, k=3.0):
    s = tr[kind]; o = s.copy(); o.data = s.data.copy(); vc = o.data.color_attributes; 
    if vc: vc[0].name = "Col"
    o.data.materials.clear(); o.data.materials.append(lm); o.hide_render = False; bpy.context.collection.objects.link(o); o.parent = None; o.location = bl((x, .3, z)); o.rotation_mode = "XYZ"; o.rotation_euler = (math.pi / 2 if s.parent is None and False else s.matrix_world.to_euler()[0], 0, random.uniform(0, 6.28)); o.scale = (k, k, k)
for z in range(-250, -900, -62): tree(random.choice(("RainA", "Shade", "RainB")), 28 + random.uniform(-3, 5), z, 2.7)
for z in range(-20, -900, -70): tree(random.choice(("RainA", "Shade", "FlameA")), -86 + random.uniform(-6, 6), z, 2.7)
def car(f, x, z, col, back=True):
    bpy.ops.import_scene.gltf(filepath=G + "/imports/sync/traffic_cars/" + f); new = list(bpy.context.selected_objects); e = bpy.data.objects.new("car", None); bpy.context.collection.objects.link(e)
    for o in new:
        if o.parent is None: o.parent = e
    for m in {s.material for o in new if o.type == "MESH" for s in o.material_slots}:
        if m and "Paint" in m.name:
            for n in m.node_tree.nodes:
                if n.type == "BSDF_PRINCIPLED": n.inputs["Base Color"].default_value = (*col, 1); n.inputs["Roughness"].default_value = .25
    e.scale = (3, 3, 3); e.location = bl((x, 0, z)); e.rotation_euler = (0, 0, 0 if back else math.pi)
car("Traffic_A_probox.glb", 0, -62, (.66, .66, .64)); car("Traffic_C_hiace.glb", -12, -96, (.55, .57, .6)); car("Traffic_H_carry.glb", -12, -190, (.1, .16, .3)); car("Traffic_D_ybs.glb", -48, -150, (.5, .08, .06), False)
# power poles with their bundles
pm = mat("pole", col=(.42, .41, .38), cull=False); wm = mat("wire", col=(.02, .02, .02), cull=False); prev = None
for i, z in enumerate(range(-14, -900, -105)):
    box(10, 0, z - .5, 11, 30, z + .5, pm); box(7.5, 27, z - .2, 13.5, 27.5, z + .2, pm)
    if prev is not None:
        for (x, y, r) in ((8, 27.8, .06), (13, 27.8, .06), (10.6, 21, .22), (10.4, 19.6, .15)):
            c = bpy.data.curves.new("w", "CURVE"); c.dimensions = "3D"; c.bevel_depth = r; s = c.splines.new("POLY"); s.points.add(12)
            for k in range(13): t = k / 12; s.points[k].co = (*bl((x, y - 4 * t * (1 - t) * 3.4, prev + (z - prev) * t)), 1)
            c.materials.append(wm); bpy.context.collection.objects.link(bpy.data.objects.new("w", c))
    prev = z
    if night:
        l = bpy.data.lights.new("lamp", "POINT"); l.energy = 26000; l.color = (.95, .97, 1); l.shadow_soft_size = .5; o = bpy.data.objects.new("lamp", l); bpy.context.collection.objects.link(o); o.location = bl((3, 25, z)); box(2, 25.4, z - .4, 10, 25.7, z + .4, pm)
# the board
P = lambda n: os.path.join(IMP, n); st = mat("steel", image(P("board_steel.png")), vcol=True); gl = mat("glass", col=(1, .97, .9), emit=9 if night else 0, emit_col=(1, .96, .86, 1))
wide = [mat("ad%d" % k, image(P("ads_wide_%d.png" % (k + 1))), emit=1.0 if night else 0, rough=.55) for k in range(2)]
if night:
    for m in wide: next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = (0, 0, 0, 1); [m.node_tree.links.remove(l) for l in list(m.node_tree.links) if l.to_socket.name == "Base Color"]
def floodlit(m, lamps):
    nt = m.node_tree; pb = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); l = next(l for l in nt.links if l.to_socket.name == "Emission"); src = l.from_socket; nt.links.remove(l)
    uv = nt.nodes.new("ShaderNodeTexCoord"); sp = nt.nodes.new("ShaderNodeSeparateXYZ"); nt.links.new(uv.outputs["UV"], sp.inputs[0]); fr = nt.nodes.new("ShaderNodeMath"); fr.operation = "MULTIPLY"; fr.inputs[1].default_value = 4; nt.links.new(sp.outputs["Y"], fr.inputs[0]); f2 = nt.nodes.new("ShaderNodeMath"); f2.operation = "FRACT"; nt.links.new(fr.outputs[0], f2.inputs[0])
    r = nt.nodes.new("ShaderNodeValToRGB"); e = r.color_ramp.elements; e[0].position = 0; e[0].color = (.2, .2, .22, 1); e[1].position = 1; e[1].color = (.78, .77, .74, 1); k = r.color_ramp.elements.new(.72); k.color = (1, .99, .95, 1); k = r.color_ramp.elements.new(.35); k.color = (.5, .5, .51, 1); nt.links.new(f2.outputs[0], r.inputs[0])
    x = nt.nodes.new("ShaderNodeMixRGB"); x.blend_type = "MULTIPLY"; x.inputs[0].default_value = 1; nt.links.new(src, x.inputs[1]); nt.links.new(r.outputs[0], x.inputs[2]); nt.links.new(x.outputs[0], pb.inputs["Emission"])
if night: [floodlit(m, 3) for m in wide]
def board(size, x, z, ad1, ad2=0, yaw=math.pi):
    steel("BB" + size, st, (x, .3, z), yaw); steel("LN" + size, gl, (x, .3, z), yaw)
    for s, k in ((-1, ad1), (1, ad2)):
        if s > 0 and size == "S": break
        i = k % 4; ad(size, s, wide[k // 4], (2 / 1024, (i * 256 + 2) / 1024, 1022 / 1024, (i * 256 + 254) / 1024), (x, .3, z), yaw)
size = "S" if shot == "S" else "L"; bx, bz = (25, -92) if size == "S" else (31, -118)
board(size, bx, bz, pick, (pick + 3) % 8)
if size == "L": board("S", 27, -430, (pick + 5) % 8)
if night: world((.012, .016, .03), 1.0)
else:
    w = world((.5, .6, .8), 1); nt = w.node_tree; sk = nt.nodes.new("ShaderNodeTexSky"); sk.sun_elevation = math.radians(48); sk.sun_rotation = math.radians(205); sk.sun_disc = False; sk.dust_density = 2.2; b = next(x for x in nt.nodes if x.type == "BACKGROUND"); nt.links.new(sk.outputs[0], b.inputs[0]); b.inputs[1].default_value = .17; sun((-.45, -1, -.62), 3.6)
if shot == "walk": cam((13, 5.4, bz + 34), (bx - 1, 17, bz), 62)
elif shot == "near": cam((-1, 4.6, -44), (20, 15, bz), 60)
else: cam((-1, 4.2, 6), (12, 13, -100), 55)
S.view_settings.view_transform = "Filmic"; vt = S.view_settings
os.makedirs(out, exist_ok=True); s = S; s.render.engine = "CYCLES"; s.cycles.samples = 48; s.cycles.use_denoising = True; s.render.resolution_x, s.render.resolution_y = 1280, 640; s.cycles.transparent_max_bounces = 48; s.render.threads_mode = "FIXED"; s.render.threads = 6
s.view_settings.look = "Medium High Contrast"; s.view_settings.exposure = .35 if not night else .1
s.render.filepath = os.path.join(out, f"{shot}_{when}.png"); bpy.ops.render.render(write_still=True)
