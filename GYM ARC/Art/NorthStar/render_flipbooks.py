# GYM ARC NORTH STAR: the 2D effect textures, RENDERED IN BLENDER from 2D geometry built to the Gemini sheet + spec
# (sheet/northstar_vfx_sheet_gemini.jpg, sheet/build_spec.json). Blender renders the crisp emissive shapes on a transparent
# film; compose_textures.py then adds the soft bloom (blurred glow) and packs the sheets.
#   burst/   16 frames: the STARBURST (8 rays: 4 cardinal 2.8 / 4 diagonal 2.25, a thin ring at 0.55 of the rays, a bright
#            core), spec timing 0.25 -> 1.2 s: rays 0 -> 0.65 (CubicOut) -> 1.0 -> 1.12, ring 0 -> 0.75 -> 1.0 -> 1.2,
#            stardust flying out from frame 2 (0.55 s)
#   twinkle/ 16 frames: a 4-point twinkle that opens, turns 45 deg and closes (stardust, constellation nodes)
#   dust/    4 cells: 4-point twinkle, soft dot, 8-point star, small twinkle (STARDUST 2x2 atlas, spec weights)
#   trail.png  the STAR TRAIL: white -> #FFF3A8 -> #7CCBFF -> #3A7BD5 band with tiny sparkles (spec gradient stops)
#   constellation.png  6 nodes + 5 glowing lines, node positions traced from the sheet
# Headless: blender.exe -b --factory-startup --python render_flipbooks.py
import bpy, bmesh, math, os, random, json
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
RAW = os.path.join(HERE, "tex_raw")
for d in ("burst", "twinkle", "dust"):
    os.makedirs(os.path.join(RAW, d), exist_ok=True)
random.seed(7122026)
sc = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)
for eng in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT"):
    try: sc.render.engine = eng; break
    except TypeError: pass
sc.render.film_transparent = True
sc.render.image_settings.file_format = "PNG"
sc.render.image_settings.color_mode = "RGBA"
sc.view_settings.view_transform = "Standard"
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.type = "ORTHO"; cam.location = (0, 0, 10)

def hexlin(h, a=1.0):
    return tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (a,)
MATS = {}
def mat(hexcol, strength=1.0):
    key = (hexcol, strength)
    if key in MATS: return MATS[key]
    m = bpy.data.materials.new("m" + hexcol + str(strength)); m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    em = nt.nodes.new("ShaderNodeEmission"); em.inputs[0].default_value = hexlin(hexcol); em.inputs[1].default_value = strength
    out = nt.nodes.new("ShaderNodeOutputMaterial"); nt.links.new(em.outputs[0], out.inputs[0])
    MATS[key] = m
    return m

def poly(name, pts, hexcol, z=0.0, strength=1.0):
    bm = bmesh.new()
    vs = [bm.verts.new((p[0], p[1], z)) for p in pts]
    if name.startswith("star"):  # concave stars: a fan from the centre (a plain n-gon triangulates wrong)
        cx = sum(p[0] for p in pts) / len(pts); cy = sum(p[1] for p in pts) / len(pts)
        c = bm.verts.new((cx, cy, z))
        for i in range(len(vs)):
            bm.faces.new((c, vs[i], vs[(i + 1) % len(vs)]))
    else:
        bm.faces.new(vs)
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob)
    ob.data.materials.append(mat(hexcol, strength))
    return ob

def clear():
    for o in list(sc.objects):
        if o.type == "MESH": bpy.data.objects.remove(o, do_unlink=True)

def ray(angle, length, base, hexcol, z=0.0):
    a = math.radians(angle); d = Vector((math.cos(a), math.sin(a))); n = Vector((-d.y, d.x))
    return poly("ray", [n * base, d * length, -n * base, -d * base * 0.5], hexcol, z)

def star4(cx, cy, r, w, rot, hexcol, z=0.0, diag=0.0):
    pts = []
    for i in range(8):
        ang = math.radians(rot + i * 45)
        rr = r if i % 2 == 0 else (w if diag == 0 else diag)
        pts.append((cx + math.cos(ang) * rr, cy + math.sin(ang) * rr))
    return poly("star", pts, hexcol, z)

def star8(cx, cy, r_long, r_short, valley, hexcol, z=0.0):
    pts = []
    for i in range(16):
        ang = math.radians(90 + i * 22.5)
        rr = valley if i % 2 else (r_long if (i // 2) % 2 == 0 else r_short)
        pts.append((cx + math.cos(ang) * rr, cy + math.sin(ang) * rr))
    return poly("star8", pts, hexcol, z)

def ring(r, t, hexcol, z=0.0, seg=72):
    pts_o = [(math.cos(2 * math.pi * i / seg) * (r + t), math.sin(2 * math.pi * i / seg) * (r + t)) for i in range(seg)]
    pts_i = [(math.cos(2 * math.pi * i / seg) * (r - t), math.sin(2 * math.pi * i / seg) * (r - t)) for i in range(seg)]
    bm = bmesh.new()
    vo = [bm.verts.new((x, y, z)) for x, y in pts_o]; vi = [bm.verts.new((x, y, z)) for x, y in pts_i]
    for i in range(seg):
        j = (i + 1) % seg
        bm.faces.new((vo[i], vo[j], vi[j], vi[i]))
    me = bpy.data.meshes.new("ring"); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new("ring", me); sc.collection.objects.link(ob); ob.data.materials.append(mat(hexcol))
    return ob

def disc(r, hexcol, z=0.0, seg=32, cx=0.0, cy=0.0):
    return poly("disc", [(cx + math.cos(2 * math.pi * i / seg) * r, cy + math.sin(2 * math.pi * i / seg) * r) for i in range(seg)], hexcol, z)

def render(path, size, scale, w=None):
    sc.render.resolution_x = w or size; sc.render.resolution_y = size
    cam.data.ortho_scale = scale
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)

SPEC = json.load(open(os.path.join(HERE, "sheet", "build_spec.json")))
SB = SPEC["parts"]["STARBURST"]["proportions"]
CARD, DIAG = SB["cardinal_ray_length_studs"], SB["diagonal_ray_length_studs"]
BASE = SB["ray_base_width_studs"] / 2 * 2.4  # (x2.4: at 128 px a cell the spec width is 1.4 px and the rays vanish)
RING_K = SB["outer_ring_radius_to_max_ray_radius_ratio"]

def cubic_out(x): return 1 - (1 - x) ** 3
def burst_at(t):  # spec timing (seconds from the trigger), returns ray scale, ring scale, opacity
    if t < 0.55:
        k = cubic_out((t - 0.25) / 0.30); return 0.65 * k, 0.75 * k, 1.0
    if t < 0.85:
        k = (t - 0.55) / 0.30; return 0.65 + 0.35 * k, 0.75 + 0.25 * k, 1.0 - 0.05 * k
    k = (t - 0.85) / 0.35; return 1.0 + 0.12 * k, 1.0 + 0.2 * k, 0.95 * (1 - k * k)

# ---------- STARBURST, 16 frames ----------
dust = [(random.uniform(0, 360), random.uniform(0.45, 1.0), random.uniform(0.05, 0.11)) for _ in range(14)]
opac = []
for f in range(16):
    clear()
    t = 0.25 + (1.2 - 0.25) * f / 15
    rs, gs, op = burst_at(t)
    opac.append(op)
    if rs > 0.01:
        for i in range(8):
            L = (CARD if i % 2 == 0 else DIAG) * rs
            ray(90 + i * 45, L, BASE * (0.6 + 0.4 * rs), "#FFF3A8" if i % 2 == 0 else "#FFE999", 0.0)
            ray(90 + i * 45, L * 0.82, BASE * 0.45, "#FFFFFF", 0.01)
        ring(CARD * RING_K * gs, 0.05, "#FFF1C2", 0.02)
    disc(0.32 * (0.6 + 0.4 * min(1, rs * 1.5)), "#FFFFFF", 0.03)
    disc(0.20, "#FFFFFF", 0.04)
    if t >= 0.55:  # stardust flying out (frame 2 on)
        k = (t - 0.55) / 0.65
        for ang, sp, r in dust:
            d = 1.2 + sp * 2.0 * k
            star4(math.cos(math.radians(ang)) * d, math.sin(math.radians(ang)) * d, r * (1 - 0.6 * k), r * 0.25, ang, "#E3F6FF" if r < 0.08 else "#FFF3A8", 0.05)
    render(os.path.join(RAW, "burst", "f%02d.png" % f), 256, 6.4)

# ---------- TWINKLE, 16 frames ----------
for f in range(16):
    clear()
    p = math.sin(math.pi * (f + 0.5) / 16)
    star4(0, 0, 0.95 * p + 0.05, 0.09 * p + 0.02, 45 * f / 15, "#FFFFFF", 0.0)
    star4(0, 0, 0.45 * p, 0.06 * p + 0.01, 45 + 45 * f / 15, "#FFF3A8", -0.01)
    disc(0.12 * p + 0.04, "#FFFFFF", 0.02)
    render(os.path.join(RAW, "twinkle", "f%02d.png" % f), 128, 2.2)

# ---------- STARDUST 2x2 ----------
cells = [lambda: (star4(0, 0, 0.95, 0.12, 0, "#FFFFFF"), disc(0.14, "#FFFFFF", 0.01)),
         lambda: (disc(0.42, "#FFF3A8"), disc(0.24, "#FFFFFF", 0.01)),
         lambda: (star8(0, 0, 0.85, 0.6, 0.2, "#FFE999"), star8(0, 0, 0.5, 0.35, 0.12, "#FFF3A8", 0.01), disc(0.12, "#FFFFFF", 0.02)),
         lambda: (star4(0, 0, 0.7, 0.08, 45, "#E3F6FF"), disc(0.1, "#FFFFFF", 0.01))]
for i, fn in enumerate(cells):
    clear(); fn()
    render(os.path.join(RAW, "dust", "c%d.png" % i), 128, 2.4)

# ---------- STAR TRAIL (spec gradient stops), 512 x 64; U = along the trail (0 = the hand) ----------
clear()
stops = [(0.0, "#FFFFFF"), (0.35, "#FFF3A8"), (0.7, "#7CCBFF"), (1.0, "#3A7BD5")]
N = 48
def lerp_hex(t):
    for (a, ca), (b, cb) in zip(stops, stops[1:]):
        if t <= b:
            k = (t - a) / (b - a)
            A = [int(ca[i:i + 2], 16) for i in (1, 3, 5)]; B = [int(cb[i:i + 2], 16) for i in (1, 3, 5)]
            return "#%02X%02X%02X" % tuple(int(A[j] + (B[j] - A[j]) * k) for j in range(3))
    return stops[-1][1]
for i in range(N):
    x0, x1 = -4 + 8 * i / N, -4 + 8 * (i + 1) / N
    h0, h1 = 0.42 * (1 - i / N) ** 0.8 + 0.04, 0.42 * (1 - (i + 1) / N) ** 0.8 + 0.04
    poly("band", [(x0, -h0), (x1, -h1), (x1, h1), (x0, h0)], lerp_hex(i / N), 0.0)
for _ in range(26):
    u = random.uniform(0.05, 0.95); x = -4 + 8 * u; y = random.uniform(-0.3, 0.3) * (1 - u)
    star4(x, y, random.uniform(0.05, 0.12), 0.015, random.uniform(0, 45), "#FFFFFF", 0.02)
render(os.path.join(RAW, "trail.png"), 64, 8.0, w=512)

# ---------- CONSTELLATION (node positions traced from the sheet panel), 1024 x 512 ----------
clear()
nodes_px = [(620, 352, 0.7), (673, 298, 1.0), (742, 340, 0.6), (866, 385, 1.0), (946, 292, 1.0), (974, 357, 0.6)]
cxp, cyp = 797, 338
pts = [((x - cxp) / 200 * 3.4 / 2 * 1.15, -(y - cyp) / 200 * 3.4 / 2 * 1.15, s) for x, y, s in nodes_px]
for (x0, y0, _), (x1, y1, _) in zip(pts, pts[1:]):
    d = Vector((x1 - x0, y1 - y0)); n = Vector((-d.y, d.x)).normalized() * 0.02
    poly("line", [(x0 + n.x, y0 + n.y), (x1 + n.x, y1 + n.y), (x1 - n.x, y1 - n.y), (x0 - n.x, y0 - n.y)], "#CFEFFF", 0.0)
for x, y, s in pts:
    star4(x, y, 0.36 * s, 0.05 * s, 0, "#FFFFFF", 0.02)
    star4(x, y, 0.18 * s, 0.03 * s, 45, "#FFF3A8", 0.01)
    disc(0.07 * s, "#FFFFFF", 0.03, cx=x, cy=y)
render(os.path.join(RAW, "constellation.png"), 256, 4.6, w=512)

json.dump({"burst_opacity": opac}, open(os.path.join(RAW, "timing.json"), "w"))
print("NSFLIP done")
