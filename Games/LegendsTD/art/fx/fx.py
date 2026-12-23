# LegendsTD effect pictures (23 Dec 2026). Renders white/grey shapes on nothing, Roblox tints them.
# blender -b -P fx.py -- <out folder>     then: python fx_pack.py (glow, sheets, preview)
import bpy, bmesh, math, os, random, sys
from mathutils import Vector
OUT = os.path.abspath(sys.argv[sys.argv.index("--") + 1])  # relative paths land on C:/ otherwise
os.makedirs(OUT, exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
S = bpy.context.scene
for e in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try: S.render.engine = e; break
    except TypeError: pass
S.render.film_transparent = True
S.render.image_settings.file_format = "PNG"; S.render.image_settings.color_mode = "RGBA"
S.view_settings.view_transform = "Standard"
S.world = bpy.data.worlds.new("w")
cd = bpy.data.cameras.new("c"); cd.type = "ORTHO"; cd.ortho_scale = 2
cam = bpy.data.objects.new("c", cd); S.collection.objects.link(cam); S.camera = cam
cam.location = (0, 0, 10)
LIGHT = Vector((-0.5, 0.65, 0.6)).normalized()

def mat(lo=0.34, bands=True, dissolve=False, flat=False):
    m = bpy.data.materials.new("m"); m.use_nodes = True; nt = m.node_tree; nt.nodes.clear(); N, L = nt.nodes.new, nt.links.new
    out = N("ShaderNodeOutputMaterial"); em = N("ShaderNodeEmission")
    if flat:
        em.inputs[0].default_value = (1, 1, 1, 1)
    else:
        g = N("ShaderNodeNewGeometry"); d = N("ShaderNodeVectorMath"); d.operation = "DOT_PRODUCT"; d.inputs[1].default_value = LIGHT
        k = N("ShaderNodeMath"); k.operation = "MULTIPLY_ADD"; k.inputs[1].default_value = .5; k.inputs[2].default_value = .5
        r = N("ShaderNodeValToRGB"); e = r.color_ramp.elements
        if bands: # three soft-edged tones: reads as one solid cloud, not as fog
            e[0].position, e[0].color = .30, (lo * .72, lo * .72, lo * .8, 1)
            e[1].position, e[1].color = .74, (1, 1, 1, 1)
            for p, v in ((.40, lo), (.52, lo * 1.06), (.60, .92)):
                x = e.new(p); x.color = (v, v, min(1, v * 1.04), 1)
        else:
            e[0].position, e[0].color = .1, (lo, lo, lo, 1); e[1].position, e[1].color = .85, (1, 1, 1, 1)
        L(g.outputs["Normal"], d.inputs[0]); L(d.outputs["Value"], k.inputs[0]); L(k.outputs[0], r.inputs[0]); L(r.outputs[0], em.inputs[0])
    if dissolve:
        t = N("ShaderNodeTexNoise"); t.inputs["Scale"].default_value = 2.6; c = N("ShaderNodeTexCoord"); L(c.outputs["Object"], t.inputs["Vector"])
        v = N("ShaderNodeValue"); v.name = "Eat"; v.outputs[0].default_value = 1
        q = N("ShaderNodeMath"); q.operation = "GREATER_THAN"; tr = N("ShaderNodeBsdfTransparent"); x = N("ShaderNodeMixShader")
        L(t.outputs[0], q.inputs[0]); L(v.outputs[0], q.inputs[1]); L(q.outputs[0], x.inputs[0]); L(em.outputs[0], x.inputs[1]); L(tr.outputs[0], x.inputs[2]); L(x.outputs[0], out.inputs[0])
    else:
        L(em.outputs[0], out.inputs[0])
    return m
def clear():
    for o in list(S.collection.objects):
        if o.type == "MESH": bpy.data.objects.remove(o, do_unlink=True)
def add(verts, faces, m, smooth=False):
    me = bpy.data.meshes.new("x"); me.from_pydata(verts, [], faces); me.update()
    me.materials.append(m)
    if smooth: me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    o = bpy.data.objects.new("x", me); S.collection.objects.link(o); return o
def ball(m, sub=4):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1); me = bpy.data.meshes.new("b"); bm.to_mesh(me); bm.free()
    me.materials.append(m); me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    o = bpy.data.objects.new("b", me); S.collection.objects.link(o); return o
def shot(name, size=512, scale=2.0):
    cd.ortho_scale = scale; S.render.resolution_x = S.render.resolution_y = size
    S.render.filepath = os.path.join(OUT, name + ".png"); bpy.ops.render.render(write_still=True)
def poly(pts, m, z=0): return add([(x, y, z) for x, y in pts], [list(range(len(pts)))], m)
flat = mat(flat=True)

# puff: a cloud that swells and breaks up into shrinking lumps
clear(); random.seed(11); m = mat(); B = []
for i in range(9):
    b = ball(m); a = i * 2.399 + random.uniform(-.3, .3); d = 0 if i == 0 else random.uniform(.34, .7)
    b["d"] = (math.cos(a) * d, math.sin(a) * d, random.uniform(-.2, .3)); b["r"] = .5 if i == 0 else random.uniform(.24, .44); b["w"] = random.uniform(-1.4, 1.4); B.append(b)
for f in range(16):
    t = f / 15; g = 1 - (1 - min(t / .3, 1)) ** 3
    for b in B:
        q = b["r"] * 1.3; r = b["r"] * (.3 + .8 * g) * max(.001, 1 - max(0, (t - .28) / (.42 + q)) ** 1.5); b.scale = (r, r, r); x, y, z = b["d"]; k = .5 + .75 * (1 - (1 - t) ** 2); b.location = (x * k * 1.25, y * k * 1.25, z); b.rotation_euler = (0, 0, b["w"] * t)
    shot(f"puff_{f:02d}", 256, 3.1)
# star: thin four-point glint
def star(n, long, thin): return [(math.cos(i * math.pi / n + math.pi / 2) * (long if i % 2 == 0 else thin), math.sin(i * math.pi / n + math.pi / 2) * (long if i % 2 == 0 else thin)) for i in range(n * 2)]
clear(); poly(star(4, .92, .10), flat); poly([(x * .55, y * .55) for x, y in [(p * .7071 - q * .7071, p * .7071 + q * .7071) for p, q in star(4, .8, .12)]], flat, .01); shot("star")
# dot, for the soft glow
clear(); o = ball(flat); o.scale = (.36, .36, .36); shot("glow")
# wave: a shock ring with a hard outside and torn licks inside
clear(); random.seed(3); n = 96; V, F = [], []
for i in range(n):
    a = i / n * math.tau; inn = .84 + .06 * math.sin(a * 7 + 1) * math.sin(a * 3) - (.10 * random.random() if i % 3 == 0 else 0)
    V += [(math.cos(a) * .95, math.sin(a) * .95, 0), (math.cos(a) * inn, math.sin(a) * inn, 0)]
for i in range(n): j = (i + 1) % n; F.append((i * 2, j * 2, j * 2 + 1, i * 2 + 1))
add(V, F, flat); shot("wave")
# claw: three crescent cuts
clear()
for k, (off, ln) in enumerate(((-.42, .72), (0, .92), (.42, .74))):
    P = []; 
    for i in range(25): t = i / 24 * 2 - 1; P.append((off + .22 * (1 - t * t) + .10 * (1 - t * t) - .1, t * ln))
    for i in range(24, -1, -1): t = i / 24 * 2 - 1; P.append((off + .22 * (1 - t * t) - .10 * (1 - t * t) ** .8 - .1, t * ln))
    V = [(x, y, 0) for x, y in P]; add(V, [(i, i + 1, 48 - i, 49 - i) for i in range(24)], flat)
shot("claw")
# note: a fat pair of notes, shaded like the props
clear(); m = mat(lo=.22, bands=False)
for x, y in ((-.42, -.55), (.36, -.4)):
    b = ball(m); b.scale = (.27, .2, .2); b.location = (x, y, 0); b.rotation_euler = (0, 0, .45)
def box(x0, y0, x1, y1, y2, y3, m): 
    v = [(x0, y0, -.08), (x1, y1, -.08), (x1, y2, -.08), (x0, y3, -.08), (x0 + .03, y0 + .02, .1), (x1 - .03, y1 + .02, .1), (x1 - .03, y2 - .03, .1), (x0 + .03, y3 - .03, .1)]
    return add(v, [(4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], m)
box(-.27, -.5, -.15, -.5, .55, .52, m); box(.51, -.35, .63, -.35, .75, .72, m); box(-.27, .34, .63, .54, .84, .62, m); shot("note", 256, 2.1)
# feather
clear(); m = mat(lo=.25, bands=False); V, F = [], []
for i in range(21):
    t = i / 20; w = .30 * math.sin(math.pi * min(1, t * .93 + .07)) ** .7 * (1 - .15 * (i % 4 == 0)); bend = .22 * math.sin(t * 2.2); y = -.85 + 1.7 * t
    V += [(bend - w, y - .10, -.10), (bend, y, .10), (bend + w, y - .10, -.10)]
for i in range(20): a = i * 3; F += [(a, a + 1, a + 4, a + 3), (a + 1, a + 2, a + 5, a + 4)]
add(V, F, m); poly([(-.03, -.98), (.03, -.98), (.05, -.6), (-.01, -.6)], m, .1); shot("feather", 256)
# chip: a broken lump, four views in one sheet
m = mat(lo=.14, bands=False)
for f in range(4):
    clear(); random.seed(20 + f); bm = bmesh.new()
    for _ in range(11):
        v = Vector((random.gauss(0, 1), random.gauss(0, 1), random.gauss(0, 1))).normalized() * random.uniform(.55, .9); bm.verts.new((v.x, v.y * .75, v.z))
    bmesh.ops.convex_hull(bm, input=bm.verts); me = bpy.data.meshes.new("h"); bm.to_mesh(me); bm.free(); me.materials.append(m); o = bpy.data.objects.new("h", me); S.collection.objects.link(o); shot(f"chip_{f:02d}", 256)
# splat: juice
clear(); random.seed(8); P = []
for i in range(120):
    a = i / 120 * math.tau; r = .5 + .1 * math.sin(a * 5 + .6) + .24 * max(0, math.sin(a * 9 + 1)) ** 6 * (1 + .5 * math.sin(a * 2)); P.append((math.cos(a) * r, math.sin(a) * r))
add([(0, 0, 0)] + [(x, y, 0) for x, y in P], [(0, i + 1, (i + 1) % 120 + 1) for i in range(120)], flat)
for _ in range(9): a = random.uniform(0, math.tau); r = random.uniform(.68, .9); b = ball(flat, 3); s = random.uniform(.03, .08); b.scale = (s, s, s); b.location = (math.cos(a) * r, math.sin(a) * r, 0)
shot("splat")
# crack: broken ground (drawn dark in the game)
clear(); random.seed(5)
def crack(x, y, a, l, w, depth):
    while l > 0:
        s = random.uniform(.08, .16); a += random.uniform(-.55, .55); x2, y2 = x + math.cos(a) * s, y + math.sin(a) * s; w2 = w * .8; nx, ny = -math.sin(a), math.cos(a)
        poly([(x + nx * w, y + ny * w), (x - nx * w, y - ny * w), (x2 - nx * w2, y2 - ny * w2), (x2 + nx * w2, y2 + ny * w2)], flat)
        if depth and random.random() < .4: crack(x2, y2, a + random.choice((-.9, .9)), l * .5, w2 * .7, depth - 1)
        x, y, w = x2, y2, w2; l -= s
for i in range(9): crack(0, 0, i / 9 * math.tau + random.uniform(-.2, .2), random.uniform(.55, .85), .055, 2)
b = ball(flat); b.scale = (.13, .11, .1); shot("crack")
# snow: six-arm crystal
clear()
for i in range(6):
    a = i * math.pi / 3; c, s = math.cos(a), math.sin(a); R = lambda x, y: (x * c - y * s, x * s + y * c)
    poly([R(0, -.05), R(.88, -.04), R(.88, .04), R(0, .05)], flat)
    for q in (.42, .64):
        for z in (1, -1): poly([R(q - .04, 0), R(q + .04, 0), R(q + .24, z * .22), R(q + .16, z * .25)], flat, .01)
shot("snow", 256)
# gust: a ribbon of wind for trails and beams, runs left to right
clear(); random.seed(2)
for k in range(7):
    y = -.72 + k * .24; w = random.uniform(.03, .10); x0, x1 = random.uniform(-1, -.5), random.uniform(.55, 1); n = 24; V = []
    for i in range(n + 1): t = i / n; x = x0 + (x1 - x0) * t; h = w * math.sin(math.pi * t) ** .6; yy = y + .07 * math.sin(t * 5 + k); V += [(x, yy + h, 0), (x, yy - h, 0)]
    add(V, [(i * 2, i * 2 + 2, i * 2 + 3, i * 2 + 1) for i in range(n)], flat)
shot("gust")
# sound: a clean sound wave, one bright line and two fading echoes inside it
clear(); n = 128
for r, w in ((.93, .030), (.79, .016), (.68, .009)):
    V = []
    for i in range(n): a = i / n * math.tau; V += [(math.cos(a) * (r + w), math.sin(a) * (r + w), 0), (math.cos(a) * (r - w), math.sin(a) * (r - w), 0)]
    add(V, [(i * 2, (i + 1) % n * 2, (i + 1) % n * 2 + 1, i * 2 + 1) for i in range(n)], flat)
shot("sound", 1024)
# shaft: light out of the open chest. Runs left to right along a beam, narrow at the chest, streaks of different strength
clear(); random.seed(6)
for k in range(11):
    y = -1 + 2 * (k + .5) / 11 + random.uniform(-.06, .06); w = random.uniform(.012, .05) * (1.25 - .6 * abs(y)); far = random.uniform(.55, 1)
    add([(-1, y * .30 - w * .5, 0), (-1, y * .30 + w * .5, 0), (far, y * .66 + w, 0), (far, y * .66 - w, 0)], [(0, 3, 2, 1)], flat)
shot("shaft")
print("FX DONE")
