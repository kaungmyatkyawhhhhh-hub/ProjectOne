# GYM ARC NORTH STAR v2 (7 Dec 2026). Owner: "the vfx sucks. we gotta make all vfx in blender and not just the star",
# "it look just like a part floating", "2 stars revolving around each other ... it has to look INSANE".
# EVERY layer is made here in Blender (EEVEE + its own bloom), nothing is drawn in Python:
#   glowA / glowB        the light bloom round each star (ice / gold), 512
#   flareA / flareB      lens-flare cross + ring round each star, 512
#   trailA / trailB      the comet trails that draw each star's coil (ice / gold), 512 x 128
#   flame/  16 frames    the AURA FLAME loop (ice + gold cosmic flame tongues with star specks), 256 each -> 4x4
#   burst2/ 16 frames    STARBURST v2: the two stars collide (white flash) then a ring of light + spark streaks, 256 -> 4x4
#   sigil                the GROUND SIGIL: a constellation ring under the feet (top-down), 512
#   SunStar.glb          STAR B mesh: the gold SUN star (low-poly core + 12 flame rays), tone pieces Sun_Core/Sun_Rays/Sun_Ring
# Renders on BLACK with bloom (EEVEE bloom never reaches the alpha of a transparent film); pack_v2.py turns black into
# alpha (additive art: alpha = brightest channel) and packs the flipbooks. Only packing happens outside Blender.
# Headless: blender.exe -b --factory-startup --python render_v2.py
import bpy, bmesh, math, os, random
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(HERE, "tex_raw2")
for d in ("flame", "burst2"):
    os.makedirs(os.path.join(RAW, d), exist_ok=True)
random.seed(712202602)
sc = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)
sc.render.engine = "BLENDER_EEVEE"
sc.eevee.use_bloom = True
sc.eevee.bloom_threshold = 0.6
sc.eevee.bloom_knee = 0.5
sc.eevee.bloom_radius = 6.0
sc.eevee.bloom_intensity = 0.35
sc.eevee.taa_render_samples = 32
sc.render.film_transparent = False
sc.render.image_settings.file_format = "PNG"
sc.render.image_settings.color_mode = "RGB"
sc.view_settings.view_transform = "Standard"
world = bpy.data.worlds.new("W"); world.use_nodes = True
world.node_tree.nodes["Background"].inputs[0].default_value = (0, 0, 0, 1)
sc.world = world
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.location = (0, 0, 10)

def lin(h):
    return tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1.0,)

def clear():
    for o in list(sc.objects):
        if o.type != "CAMERA":
            bpy.data.objects.remove(o, do_unlink=True)

def shot(path, w, h, scale, bloom=0.35, radius=6.0):
    sc.eevee.bloom_intensity = bloom; sc.eevee.bloom_radius = radius
    sc.render.resolution_x, sc.render.resolution_y = w, h
    cam.data.ortho_scale = scale
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)

def emis(name, hexcol, strength):
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    em = nt.nodes.new("ShaderNodeEmission"); em.inputs[0].default_value = lin(hexcol); em.inputs[1].default_value = strength
    out = nt.nodes.new("ShaderNodeOutputMaterial"); nt.links.new(em.outputs[0], out.inputs[0])
    return m

def radial_mat(name, stops, strength, power=1.0):
    """emission on a disc: colour + strength from the distance to the centre (stops: [(pos, hex, strength_mul)])"""
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    tc = nt.nodes.new("ShaderNodeTexCoord")
    ln = nt.nodes.new("ShaderNodeVectorMath"); ln.operation = "LENGTH"
    nt.links.new(tc.outputs["Object"], ln.inputs[0])
    pw = nt.nodes.new("ShaderNodeMath"); pw.operation = "POWER"; pw.inputs[1].default_value = power
    nt.links.new(ln.outputs["Value"], pw.inputs[0])
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    cr = ramp.color_ramp
    while len(cr.elements) > 1: cr.elements.remove(cr.elements[-1])
    for i, (pos, hexcol, mul) in enumerate(stops):
        e = cr.elements[0] if i == 0 else cr.elements.new(pos)
        e.position = pos
        c = lin(hexcol)
        e.color = (c[0] * mul, c[1] * mul, c[2] * mul, 1)
    nt.links.new(pw.outputs[0], ramp.inputs[0])
    em = nt.nodes.new("ShaderNodeEmission"); em.inputs[1].default_value = strength
    nt.links.new(ramp.outputs["Color"], em.inputs[0])
    out = nt.nodes.new("ShaderNodeOutputMaterial"); nt.links.new(em.outputs[0], out.inputs[0])
    return m

def mesh_obj(name, verts, faces, m):
    me = bpy.data.meshes.new(name); me.from_pydata(verts, [], faces); me.update()
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob)
    ob.data.materials.append(m)
    return ob

def disc(name, r, m, z=0.0, n=64, at=(0, 0)):
    v = [(at[0], at[1], z)] + [(at[0] + r * math.cos(2 * math.pi * i / n), at[1] + r * math.sin(2 * math.pi * i / n), z) for i in range(n)]
    f = [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)]
    ob = mesh_obj(name, v, f, m)
    return ob

def annulus(name, r0, r1, m, z=0.0, n=160):
    v, f = [], []
    for i in range(n):
        a = 2 * math.pi * i / n
        v += [(r0 * math.cos(a), r0 * math.sin(a), z), (r1 * math.cos(a), r1 * math.sin(a), z)]
    for i in range(n):
        j = (i + 1) % n
        f.append((2 * i, 2 * i + 1, 2 * j + 1, 2 * j))
    return mesh_obj(name, v, f, m)

def spike(name, length, width, ang, m, z=0.0, at=(0, 0)):
    c, s = math.cos(ang), math.sin(ang)
    pts = [(length, 0), (0, width), (-length, 0), (0, -width)]
    v = [(at[0] + x * c - y * s, at[1] + x * s + y * c, z) for x, y in pts]
    return mesh_obj(name, v, [(0, 1, 2, 3)], m)

def star4(name, r, m, z=0.0, at=(0, 0), ang=0.0, inner=0.22):
    pts = []
    for i in range(8):
        a = ang + math.pi / 4 * i
        rr = r if i % 2 == 0 else r * inner
        pts.append((at[0] + rr * math.cos(a), at[1] + rr * math.sin(a), z))
    v = [(at[0], at[1], z)] + pts
    f = [(0, 1 + i, 1 + (i + 1) % 8) for i in range(8)]
    return mesh_obj(name, v, f, m)

# ---------------------------------------------------------------- glow + flare (per star colour)
COL = {
    "A": {"core": "#FFFFFF", "mid": "#A8E2FF", "edge": "#3A7BD5", "spike": "#DDF4FF"},  # ice North Star
    "B": {"core": "#FFFFFF", "mid": "#FFD36A", "edge": "#FF8A1A", "spike": "#FFF0C8"},  # gold sun
}
for key, c in COL.items():
    clear()
    m = radial_mat("glow" + key, [(0.0, c["core"], 5.0), (0.06, c["mid"], 2.4), (0.22, c["edge"], 0.7), (0.55, c["edge"], 0.12), (0.92, "#000000", 0)], 1.0, 1.0)
    disc("glow", 1.0, m, n=96)
    shot(os.path.join(RAW, f"glow{key}.png"), 512, 512, 2.05, bloom=0.15, radius=3.0)
    clear()
    sm = emis("spike" + key, c["spike"], 3.0)
    for i in range(4):
        spike(f"long{i}", 0.98, 0.018, math.pi / 2 * i, sm)
    for i in range(4):
        spike(f"short{i}", 0.5, 0.013, math.pi / 4 + math.pi / 2 * i, emis("s2" + key + str(i), c["mid"], 2.0))
    annulus("ring", 0.30, 0.312, emis("ring" + key, c["mid"], 1.6))
    disc("core", 0.05, emis("core" + key, "#FFFFFF", 8.0))
    shot(os.path.join(RAW, f"flare{key}.png"), 512, 512, 2.3, bloom=0.2, radius=3.0)

# ---------------------------------------------------------------- trails (comet strips: bright head left, dust tail right)
def trail(key, c):
    clear()
    n = 64
    v, f = [], []
    for i in range(n + 1):
        x = -1 + 2 * i / n
        u = i / n
        w = 0.22 * (1 - u) ** 1.4 + 0.012
        v += [(x, w, 0), (x, -w, 0)]
    for i in range(n):
        f.append((2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2))
    m = bpy.data.materials.new("trail" + key); m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ"); nt.links.new(tc.outputs["Object"], sep.inputs[0])
    mr = nt.nodes.new("ShaderNodeMapRange"); mr.inputs[1].default_value = -1; mr.inputs[2].default_value = 1
    nt.links.new(sep.outputs[0], mr.inputs[0])
    ramp = nt.nodes.new("ShaderNodeValToRGB"); cr = ramp.color_ramp
    stops = [(0.0, "#FFFFFF", 2.2), (0.1, c["mid"], 1.6), (0.55, c["edge"], 0.8), (1.0, "#000000", 0)]
    while len(cr.elements) > 1: cr.elements.remove(cr.elements[-1])
    for i, (pos, hexcol, mul) in enumerate(stops):
        e = cr.elements[0] if i == 0 else cr.elements.new(pos)
        e.position = pos; col = lin(hexcol); e.color = (col[0] * mul, col[1] * mul, col[2] * mul, 1)
    nt.links.new(mr.outputs[0], ramp.inputs[0])
    em = nt.nodes.new("ShaderNodeEmission"); nt.links.new(ramp.outputs[0], em.inputs[0])
    out = nt.nodes.new("ShaderNodeOutputMaterial"); nt.links.new(em.outputs[0], out.inputs[0])
    mesh_obj("band", v, f, m)
    # star specks scattered along the tail, thinning out
    sm = emis("speck" + key, c["spike"], 4.0)
    for i in range(46):
        u = random.random() ** 0.8
        x = -1 + 2 * u
        w = 0.22 * (1 - u) ** 1.4 + 0.06
        y = random.uniform(-1, 1) * w * 1.6
        star4(f"sp{i}", 0.018 + 0.03 * (1 - u) * random.random(), sm, z=0.01, at=(x, y), ang=random.random())
    shot(os.path.join(RAW, f"trail{key}.png"), 512, 128, 2.1, bloom=0.12, radius=2.0)
for key in ("A", "B"):
    trail(key, COL[key])

# ---------------------------------------------------------------- aura flame loop (16 frames, loops: crossfaded scroll)
clear()
fm = bpy.data.materials.new("flame"); fm.use_nodes = True
nt = fm.node_tree; nt.nodes.clear()
tc = nt.nodes.new("ShaderNodeTexCoord")
sep = nt.nodes.new("ShaderNodeSeparateXYZ"); nt.links.new(tc.outputs["Object"], sep.inputs[0])
def noise_at(offset_name):
    add = nt.nodes.new("ShaderNodeVectorMath"); add.operation = "ADD"; add.name = offset_name
    nt.links.new(tc.outputs["Object"], add.inputs[0])
    sc_ = nt.nodes.new("ShaderNodeVectorMath"); sc_.operation = "MULTIPLY"; sc_.inputs[1].default_value = (2.2, 1.2, 1)
    nt.links.new(add.outputs[0], sc_.inputs[0])
    nz = nt.nodes.new("ShaderNodeTexNoise"); nz.inputs["Scale"].default_value = 2.4; nz.inputs["Detail"].default_value = 6
    nz.inputs["Roughness"].default_value = 0.55
    nt.links.new(sc_.outputs[0], nz.inputs["Vector"])
    return add, nz
addA, nzA = noise_at("offA")
addB, nzB = noise_at("offB")
mixn = nt.nodes.new("ShaderNodeMix") if bpy.app.version >= (3, 4, 0) else nt.nodes.new("ShaderNodeMixRGB")
mixn.data_type = "FLOAT" if hasattr(mixn, "data_type") else None
mixn.name = "loopmix"
# inputs for ShaderNodeMix FLOAT: [0]=Factor, [2]=A float, [3]=B float; result output [0]
nt.links.new(nzA.outputs["Fac"], mixn.inputs[2]); nt.links.new(nzB.outputs["Fac"], mixn.inputs[3])
# flame shape: a teardrop: strong at the bottom centre, thin and gone at the top; x falloff narrows with height
ymap = nt.nodes.new("ShaderNodeMapRange"); ymap.inputs[1].default_value = -1; ymap.inputs[2].default_value = 1
nt.links.new(sep.outputs[1], ymap.inputs[0])  # 0 bottom .. 1 top
ax = nt.nodes.new("ShaderNodeMath"); ax.operation = "ABSOLUTE"; nt.links.new(sep.outputs[0], ax.inputs[0])
inv = nt.nodes.new("ShaderNodeMath"); inv.operation = "SUBTRACT"; inv.inputs[0].default_value = 1.05
nt.links.new(ymap.outputs[0], inv.inputs[1])                   # width allowance 1.05 at bottom -> 0.05 top
wdt = nt.nodes.new("ShaderNodeMath"); wdt.operation = "MULTIPLY"; wdt.inputs[1].default_value = 0.85
nt.links.new(inv.outputs[0], wdt.inputs[0])
xs = nt.nodes.new("ShaderNodeMath"); xs.operation = "DIVIDE"; nt.links.new(ax.outputs[0], xs.inputs[0]); nt.links.new(wdt.outputs[0], xs.inputs[1])
xm = nt.nodes.new("ShaderNodeMath"); xm.operation = "SUBTRACT"; xm.inputs[0].default_value = 1.0; nt.links.new(xs.outputs[0], xm.inputs[1])
xm.use_clamp = True
ym = nt.nodes.new("ShaderNodeMath"); ym.operation = "SUBTRACT"; ym.inputs[0].default_value = 1.0; nt.links.new(ymap.outputs[0], ym.inputs[1])
shape = nt.nodes.new("ShaderNodeMath"); shape.operation = "MULTIPLY"; nt.links.new(xm.outputs[0], shape.inputs[0]); nt.links.new(ym.outputs[0], shape.inputs[1])
# flame value = shape - (1 - noise) * 0.9, sharpened
nz1 = nt.nodes.new("ShaderNodeMath"); nz1.operation = "MULTIPLY_ADD"; nz1.inputs[1].default_value = 2.6; nz1.inputs[2].default_value = -1.75
nt.links.new(mixn.outputs[0], nz1.inputs[0])
val = nt.nodes.new("ShaderNodeMath"); val.operation = "ADD"; nt.links.new(shape.outputs[0], val.inputs[0]); nt.links.new(nz1.outputs[0], val.inputs[1])
val2 = nt.nodes.new("ShaderNodeMath"); val2.operation = "MULTIPLY"; val2.inputs[1].default_value = 1.15; val2.use_clamp = True
nt.links.new(val.outputs[0], val2.inputs[0])
ramp = nt.nodes.new("ShaderNodeValToRGB"); cr = ramp.color_ramp
stops = [(0.0, "#000000", 0), (0.1, "#1E4FA8", 0.8), (0.35, "#5FB4FF", 1.4), (0.6, "#BFE6FF", 1.8), (0.8, "#FFD36A", 2.0), (1.0, "#FFF6D8", 2.6)]
while len(cr.elements) > 1: cr.elements.remove(cr.elements[-1])
for i, (pos, hexcol, mul) in enumerate(stops):
    e = cr.elements[0] if i == 0 else cr.elements.new(pos)
    e.position = pos; col = lin(hexcol); e.color = (col[0] * mul, col[1] * mul, col[2] * mul, 1)
nt.links.new(val2.outputs[0], ramp.inputs[0])
em = nt.nodes.new("ShaderNodeEmission"); nt.links.new(ramp.outputs[0], em.inputs[0])
out = nt.nodes.new("ShaderNodeOutputMaterial"); nt.links.new(em.outputs[0], out.inputs[0])
plane = mesh_obj("flame", [(-1, -1, 0), (1, -1, 0), (1, 1, 0), (-1, 1, 0)], [(0, 1, 2, 3)], fm)
# star specks riding up inside the flame (same in every frame, moved up by the loop phase, wrapped)
specks = []
spm = emis("fspeck", "#FFFFFF", 6.0)
for i in range(14):
    x0 = random.uniform(-0.45, 0.45); y0 = random.uniform(-1, 1); r = random.uniform(0.02, 0.045)
    specks.append((star4(f"fs{i}", r, spm, z=0.02, at=(0, 0), ang=random.random()), x0, y0))
L = 1.6  # the scroll length of one loop (noise space)
for fr in range(16):
    p = fr / 16
    nt.nodes["offA"].inputs[1].default_value = (0, -p * L, 0)
    nt.nodes["offB"].inputs[1].default_value = (0, -p * L + L, 0)
    nt.nodes["loopmix"].inputs[0].default_value = p
    for ob, x0, y0 in specks:
        y = ((y0 + 1 + p * 2) % 2) - 1
        fade = max(0.0, 1 - (y + 1) / 2) ** 0.7
        ob.location = (x0 * (1.1 - (y + 1) / 2), y, 0)
        ob.scale = (fade, fade, fade)
    shot(os.path.join(RAW, "flame", f"{fr:02d}.png"), 256, 256, 2.0, bloom=0.1, radius=2.0)

# ---------------------------------------------------------------- STARBURST v2 (16 frames over 0.95 s)
def ease_out(x): return 1 - (1 - x) ** 3
spark_dirs = [(random.uniform(0, 2 * math.pi), random.uniform(0.7, 1.0), random.choice(["#FFFFFF", "#A8E2FF", "#FFD36A"])) for _ in range(18)]
for fr in range(16):
    clear()
    t = fr / 15
    # 0-0.15: the two stars meet (ice + gold cores side by side closing in)
    if t < 0.2:
        g = t / 0.2
        sep_ = 0.35 * (1 - g)
        disc("a", 0.07 + 0.05 * g, radial_mat(f"ba{fr}", [(0, "#FFFFFF", 8), (0.5, "#A8E2FF", 3), (1, "#000000", 0)], 1), at=(-sep_, 0))
        disc("b", 0.06 + 0.05 * g, radial_mat(f"bb{fr}", [(0, "#FFFFFF", 8), (0.5, "#FFD36A", 3), (1, "#000000", 0)], 1), at=(sep_, 0))
    # flash: a white-hot core that peaks at 0.2 and fades by 0.55
    fl = max(0.0, 1 - abs(t - 0.22) / 0.33)
    if fl > 0:
        disc("flash", 0.12 + 0.35 * fl, radial_mat(f"fl{fr}", [(0, "#FFFFFF", 4 * fl), (0.35, "#FFF6D8", 1.5 * fl), (0.7, "#FFD36A", 0.3 * fl), (1, "#000000", 0)], 1), z=0.01)
    if t >= 0.18:
        x = min(1.0, (t - 0.18) / 0.82)
        r = 0.12 + 0.8 * ease_out(x)
        a = (1 - x) ** 1.3
        annulus("ring", r - 0.05 * (1 - x) - 0.01, r, emis(f"rg{fr}", "#7CCBFF", 3 * a), z=0.02)
        annulus("ring2", r * 0.8 - 0.03 * (1 - x) - 0.008, r * 0.8, emis(f"rg2{fr}", "#FFB627", 2.6 * a), z=0.02)
        for i, (ang, sp, col) in enumerate(spark_dirs):
            d0 = 0.1 + 0.85 * ease_out(x) * sp
            ln_ = 0.12 * (1 - x) + 0.02
            spike(f"sk{i}", ln_, 0.014, ang, emis(f"sk{fr}_{i}", col, 6 * a), z=0.03, at=(d0 * math.cos(ang), d0 * math.sin(ang)))
        for i in range(4):  # 4 long light rays that grow then thin
            spike(f"ray{i}", 0.9 * ease_out(min(1, x * 2.2)) * (1 - 0.3 * x), 0.02 * (1 - x) + 0.003, math.pi / 4 + math.pi / 2 * i,
                  emis(f"ry{fr}_{i}", "#FFFFFF", 4 * a), z=0.025)
    shot(os.path.join(RAW, "burst2", f"{fr:02d}.png"), 256, 256, 2.2, bloom=0.12, radius=2.0)

# ---------------------------------------------------------------- GROUND SIGIL (top-down constellation ring)
clear()
gold = emis("sg", "#FFD36A", 2.4); ice = emis("si", "#A8E2FF", 2.0); white = emis("sw", "#FFFFFF", 5.0)
annulus("r1", 0.93, 0.95, gold); annulus("r2", 0.80, 0.805, ice); annulus("r3", 0.42, 0.43, gold)
for i in range(72):  # tick marks between the two outer rings, every 4th long
    a = 2 * math.pi * i / 72
    l0, l1 = (0.81, 0.92) if i % 6 == 0 else (0.85, 0.9)
    w = 0.006 if i % 6 == 0 else 0.004
    c, s = math.cos(a), math.sin(a)
    v = [(l0 * c - w * s, l0 * s + w * c, 0.01), (l1 * c - w * s, l1 * s + w * c, 0.01), (l1 * c + w * s, l1 * s - w * c, 0.01), (l0 * c + w * s, l0 * s - w * c, 0.01)]
    mesh_obj(f"t{i}", v, [(0, 1, 2, 3)], gold)
nodes = []
for i in range(8):  # 8 star nodes on the middle band + lines between them (a constellation ring)
    a = 2 * math.pi * i / 8 + (0.12 if i % 2 else 0)
    r = 0.62 + (0.08 if i % 2 else -0.04)
    nodes.append((r * math.cos(a), r * math.sin(a)))
for i in range(8):
    (x0, y0), (x1, y1) = nodes[i], nodes[(i + 1) % 8]
    dx, dy = x1 - x0, y1 - y0; ln_ = math.hypot(dx, dy); nx, ny = -dy / ln_ * 0.005, dx / ln_ * 0.005
    mesh_obj(f"l{i}", [(x0 + nx, y0 + ny, 0.01), (x1 + nx, y1 + ny, 0.01), (x1 - nx, y1 - ny, 0.01), (x0 - nx, y0 - ny, 0.01)], [(0, 1, 2, 3)], ice)
for i, (x, y) in enumerate(nodes):
    star4(f"n{i}", 0.05 if i % 2 == 0 else 0.035, white, z=0.02, at=(x, y), ang=0.0)
star4("centre", 0.16, white, z=0.02, ang=math.pi / 4, inner=0.18)
star4("centre2", 0.24, gold, z=0.015, ang=0.0, inner=0.12)
shot(os.path.join(RAW, "sigil.png"), 512, 512, 2.1, bloom=0.08, radius=1.5)

# ---------------------------------------------------------------- STAR B: the SUN STAR mesh (low-poly, faceted)
clear()
for m in list(bpy.data.materials): pass
def tone(name, hexcol):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); b.inputs["Base Color"].default_value = lin(hexcol)
    return m
bm = bmesh.new()
bmesh.ops.create_icosphere(bm, subdivisions=2, radius=0.34)
me = bpy.data.meshes.new("Sun_Core"); bm.to_mesh(me); bm.free()
core = bpy.data.objects.new("Sun_Core", me); sc.collection.objects.link(core); core.data.materials.append(tone("Sun_Core", "#FFF6D8"))
core.scale = (1, 1, 0.62)  # a lens-shaped core (thin in depth like the ice star)
# 12 flame rays in the star's plane (XY), alternating long / short, each a 4-sided pyramid with a slight curl
rv, rf = [], []
for i in range(12):
    a = 2 * math.pi * i / 12
    L = 0.86 if i % 2 == 0 else 0.62
    base_r, half = 0.28, 0.11 if i % 2 == 0 else 0.085
    c, s = math.cos(a), math.sin(a)
    curl = 0.12
    tip = (L * math.cos(a + curl), L * math.sin(a + curl), 0)
    b0 = (base_r * c - half * s, base_r * s + half * c, 0)
    b1 = (base_r * c + half * s, base_r * s - half * c, 0)
    up = (base_r * c, base_r * s, 0.07); dn = (base_r * c, base_r * s, -0.07)
    k = len(rv); rv += [tip, b0, up, b1, dn]
    rf += [(k, k + 1, k + 2), (k, k + 2, k + 3), (k, k + 3, k + 4), (k, k + 4, k + 1)]
rays = mesh_obj("Sun_Rays", rv, rf, tone("Sun_Rays", "#FFB627"))
ring = bpy.data.objects.new("Sun_Ring", bpy.data.meshes.new("Sun_Ring")); sc.collection.objects.link(ring)
bm = bmesh.new()
n = 24
for i in range(n):
    a = 2 * math.pi * i / n
    for rr, zz in ((0.40, 0.03), (0.46, 0.0), (0.40, -0.03)):
        bm.verts.new((rr * math.cos(a), rr * math.sin(a), zz))
bm.verts.ensure_lookup_table()
for i in range(n):
    j = (i + 1) % n
    for t in range(3):
        a0, a1 = bm.verts[i * 3 + t], bm.verts[i * 3 + (t + 1) % 3]
        b0, b1 = bm.verts[j * 3 + t], bm.verts[j * 3 + (t + 1) % 3]
        bm.faces.new((a0, a1, b1, b0))
bmesh.ops.triangulate(bm, faces=bm.faces[:])
bm.to_mesh(ring.data); bm.free()
ring.data.materials.append(tone("Sun_Ring", "#FF8A1A"))
for ob in (core, rays, ring):
    bpy.context.view_layer.objects.active = ob
    for o in sc.objects: o.select_set(o == ob)
    bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode="OBJECT")
    for p in ob.data.polygons: p.use_smooth = False
tris = sum(len(o.data.polygons) for o in (core, rays, ring))
print("SUN tris", tris)
for o in sc.objects: o.select_set(o.name in ("Sun_Core", "Sun_Rays", "Sun_Ring"))
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "SunStar.glb"), use_selection=True, export_format="GLB", export_yup=True, export_apply=True)
# a look render of the sun star (front, lit) for the sheet compare
sun_l = bpy.data.objects.new("L", bpy.data.lights.new("L", "SUN")); sc.collection.objects.link(sun_l); sun_l.rotation_euler = (0.6, -0.4, 0.3)
sun_l.data.energy = 3
world.node_tree.nodes["Background"].inputs[0].default_value = (0.05, 0.05, 0.08, 1)
shot(os.path.join(HERE, "gate", "sunstar_front.png"), 512, 512, 2.0)
print("NS2 DONE")
