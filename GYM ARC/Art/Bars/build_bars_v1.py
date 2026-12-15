# GYM ARC bar redesign (15 Dec 2026, owner: "our bar models are ugly ... full on details on everything and model them").
# Contract: sheet/exploded.jpeg (parts), sheet/lineup.jpeg (6 tiers), sheet/detail.jpeg (caps, collars, half section),
# build_spec.json (Gemini numbers). Game sizes win over the sheet where they differ (shaft 6.0 x 0.22, sleeve 0.34 x 1.81).
# Run: blender -b -P build_bars.py -- [render|export|all]
#
# Pieces per tier (one mesh per colour region, so each is one MeshPart in Roblox):
#   Shaft            smooth shaft + knurl-mark ring grooves + collar shoulders (6.0 long, centred)
#   ShaftKnurl       the raised knurl bands (centre + 2 grip bands); diamond knurl is a tiling normal map (0.003 studs deep:
#                    too fine for geometry at this size)
#   Collar           inner collar / plate stop (tier shape: plain, stepped, hammered, ringed, chevron rim, laurel face)
#   CollarInlay      tier inlays on the collar (gold laurel leaves, chevron engraving floors) [tiers 5, 6]
#   Joint            snap ring + bronze bushing lips seen between collar and sleeve
#   Sleeve           sleeve tube (grooves = normal map), inner flange, outer lip; stretchable along X in game
#   SleeveInlay      gold inlay band [tier 6]
#   Bushing          bronze bushing ring visible at the sleeve's outer end
#   EndCap           end cap with recess, chamfer, stamped GYM ARC text, pins/rings per tier
#   EndCapInlay      gold inlays on the cap (ring, text, star) [tiers 4-6 as the sheet shows]
#   Clip             spring clip coil + arms;  ClipGrip  rubber handle pads
import bpy, bmesh, math, os, sys, json, random
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
SPEC = json.load(open(os.path.join(HERE, "build_spec.json")))
MODE = (sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv and len(sys.argv) > sys.argv.index("--") + 1 else "all")

SEG = 32          # round parts (smooth-shaded, so 32 reads round at game distance)
SEG_SMALL = 24

def srgb(h):
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(((x / 12.92) if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4) for x in c) + (1.0,)

# ---------------------------------------------------------------- tiers (colours/finish from build_spec.json)
T = {t["tier_id"]: t for t in SPEC["six_bar_tiers"]}
def part(tier, *keys):
    p = T[tier]["parts"]
    for k in keys:
        if k in p: return p[k]
    raise KeyError(keys)
GOLD_ENGRAVE = {"hex": "#8C6420", "roughness": 0.45, "metalness": 0.9}
RUBBER = {"hex": "#141416", "roughness": 0.8, "metalness": 0.0}
TIER_NAMES = {1: "GYM BAR", 2: "POWER BAR", 3: "BLACK IRON BAR", 4: "TITAN BAR", 5: "JUGGERNAUT BAR", 6: "LEGEND BAR"}

# ---------------------------------------------------------------- textures (procedural, saved to tex/)
TEX = os.path.join(HERE, "tex"); os.makedirs(TEX, exist_ok=True)
def make_textures():
    import numpy as np
    N = 512
    y, x = np.mgrid[0:N, 0:N] / N
    def save(name, rgb):
        img = bpy.data.images.new(name, N, N, alpha=False)
        a = np.ones((N, N, 4), np.float32); a[..., :3] = rgb
        img.pixels = a[::-1].ravel()
        img.filepath_raw = os.path.join(TEX, name + ".png"); img.file_format = "PNG"; img.save()
        return img
    def normal_from(h, strength):
        gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * strength
        gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * strength
        n = np.dstack([-gx, gy, np.ones_like(h)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
        return n * 0.5 + 0.5
    # knurl: 16 x 16 sharp diamond pyramids per tile (u = around, v = along)
    k = 16
    fu, fv = (x * k + y * k) % 1.0, (x * k - y * k) % 1.0
    h = 1 - np.maximum(np.abs(fu - 0.5), np.abs(fv - 0.5)) * 2
    h = np.clip(h * 1.6, 0, 1)
    save("bar_knurl_n", normal_from(h, 6.0))
    ao = 0.55 + 0.45 * h
    save("bar_knurl_ao", np.dstack([ao, ao, ao]))
    # sleeve grooves: 24 fine machined rings per tile along v
    g = np.abs(np.sin(np.pi * y * 24)) ** 0.25
    save("bar_groove_n", normal_from(g, 2.0))
    # hammered black iron: soft random dents
    rng = np.random.default_rng(7); d = np.zeros((N, N))
    for _ in range(90):
        cx, cy, r = rng.random(), rng.random(), 0.04 + rng.random() * 0.07
        dx = np.minimum(np.abs(x - cx), 1 - np.abs(x - cx)); dy = np.minimum(np.abs(y - cy), 1 - np.abs(y - cy))
        d -= np.clip(1 - (dx * dx + dy * dy) / (r * r), 0, 1) ** 2
    save("bar_hammer_n", normal_from(d, 3.0))

# ---------------------------------------------------------------- mesh helpers
def new_obj(name, bm, mat=None, smooth=True, coll=None, angle=32):
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)   # every closed island faces OUT (Roblox draws one side)
    if smooth:
        bm.normal_update()
        sharp = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(angle)]
        if sharp: bmesh.ops.split_edges(bm, edges=sharp)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = smooth
    ob = bpy.data.objects.new(name, me)
    (coll or bpy.context.scene.collection).objects.link(ob)
    if mat: ob.data.materials.append(mat)
    return ob

def lathe(bm, prof, seg=SEG, uv_mode=None, x0=0.0):
    """Surface of revolution about X. prof = [(x, r), ...] in order; r == 0 ends close on the axis.
    uv_mode 'tile': u = around * 4 tiles, v = x / 0.25 (for knurl/groove normal maps)."""
    uvl = bm.loops.layers.uv.verify()
    rings = []
    for (x, r) in prof:
        if r <= 1e-6:
            rings.append([bm.verts.new((x + x0, 0, 0))])
        else:
            rings.append([bm.verts.new((x + x0, r * math.cos(2 * math.pi * i / seg), r * math.sin(2 * math.pi * i / seg))) for i in range(seg)])
    for a, b in zip(rings, rings[1:]):
        for i in range(seg):
            j = (i + 1) % seg
            if len(a) == 1 and len(b) == 1: continue
            if len(a) == 1: vs = [a[0], b[j], b[i]]
            elif len(b) == 1: vs = [a[i], a[j], b[0]]
            else: vs = [a[i], a[j], b[j], b[i]]
            try: f = bm.faces.new(vs)
            except ValueError: continue
            for l in f.loops:
                co = l.vert.co; ang = (math.atan2(co.z, co.y) / (2 * math.pi)) % 1.0
                if l.vert in a and i == seg - 1 and len(a) > 1 and a.index(l.vert) == 0: ang = 1.0
                if l.vert in b and i == seg - 1 and len(b) > 1 and b.index(l.vert) == 0: ang = 1.0
                l[uvl].uv = (ang * 4, co.x / 0.25)
    return rings

def ring_solid(x0, x1, r_in, r_out, cham=0.0, seg=SEG):
    x0, x1 = min(x0, x1), max(x0, x1)   # (a reversed range folded the chamfer points into a self-crossing ring)
    bm = bmesh.new()
    c = cham
    prof = [(x0, r_in), (x0, r_out - c), (x0 + c, r_out), (x1 - c, r_out), (x1, r_out - c), (x1, r_in), (x0, r_in)]
    lathe(bm, prof[:-1] + [(x0, r_in)], seg)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-6)
    return bm

def add_bm(dst, src, mat=Matrix()):
    me = bpy.data.meshes.new("_tmp"); src.to_mesh(me); src.free()
    me.transform(mat); dst.from_mesh(me); bpy.data.meshes.remove(me)

def text_mesh(body, size, depth, center=(0, 0, 0), rot=None, spacing=1.0):
    cu = bpy.data.curves.new("_t", "FONT"); cu.body = body; cu.size = size; cu.extrude = depth
    cu.align_x = "CENTER"; cu.align_y = "CENTER"; cu.space_line = spacing; cu.resolution_u = 2
    try: cu.font = bpy.data.fonts.load("C:/Windows/Fonts/arialbd.ttf", check_existing=True)
    except Exception: pass
    ob = bpy.data.objects.new("_t", cu); bpy.context.scene.collection.objects.link(ob)
    dg = bpy.context.evaluated_depsgraph_get(); ev = ob.evaluated_get(dg)
    me = bpy.data.meshes.new_from_object(ev); bpy.data.objects.remove(ob); bpy.data.curves.remove(cu)
    bm = bmesh.new(); bm.from_mesh(me); bpy.data.meshes.remove(me)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    m = rot or Matrix()
    bmesh.ops.transform(bm, matrix=Matrix.Translation(center) @ m, verts=bm.verts)
    return bm

def face_x(x, sign=-1):
    """Text/inlay frame on an end face at axial position x, looking down -X (sign=-1 = the left end, face points -X)."""
    # text is built in XY (Z up = extrude); turn so its normal points along sign*X and it reads upright (+Z game up)
    return Matrix.Rotation(sign * math.pi / 2, 4, "Y") @ Matrix.Rotation(-sign * math.pi / 2, 4, "Z") if sign < 0 else Matrix.Rotation(math.pi / 2, 4, "Y") @ Matrix.Rotation(math.pi / 2, 4, "Z")

def star_bm(r_out, r_in, depth, n=5):
    bm = bmesh.new()
    top, bot = [], []
    for i in range(2 * n):
        r = r_out if i % 2 == 0 else r_in; a = math.pi / 2 + i * math.pi / n
        top.append(bm.verts.new((r * math.cos(a), r * math.sin(a), depth)))
        bot.append(bm.verts.new((r * math.cos(a), r * math.sin(a), 0)))
    ct, cb = bm.verts.new((0, 0, depth)), bm.verts.new((0, 0, 0))
    for i in range(2 * n):
        j = (i + 1) % (2 * n)
        bm.faces.new([ct, top[i], top[j]]); bm.faces.new([cb, bot[j], bot[i]])
        bm.faces.new([top[j], top[i], bot[i], bot[j]])
    return bm

def leaf_bm(length, width, depth, seg=6):
    """A laurel leaf: pointed ellipse, raised, bevelled top (lens profile)."""
    bm = bmesh.new(); pts = []
    for i in range(seg * 2):
        t = i / (seg * 2) * 2 * math.pi
        pts.append((length / 2 * math.cos(t), width / 2 * math.sin(t) * abs(math.sin(t)) ** 0.15))
    bot = [bm.verts.new((x, y, 0)) for x, y in pts]
    mid = [bm.verts.new((x * 0.8, y * 0.55, depth)) for x, y in pts]
    ridge = bm.verts.new((0, 0, depth * 1.3))
    n = len(pts)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([bot[i], bot[j], mid[j], mid[i]]); bm.faces.new([mid[i], mid[j], ridge])
    bm.faces.new(list(reversed(bot)))
    return bm

# ---------------------------------------------------------------- materials (render only; Roblox gets Color + Metal per MeshPart)
def mat_from(name, p, normal_img=None, ao_img=None, scale=1.0):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree; bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = srgb(p["hex"])
    bsdf.inputs["Metallic"].default_value = p.get("metalness", 0.9)
    bsdf.inputs["Roughness"].default_value = max(0.18, p.get("roughness", 0.3))
    if normal_img:
        tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = bpy.data.images.load(os.path.join(TEX, normal_img + ".png"), check_existing=True)
        tex.image.colorspace_settings.name = "Non-Color"
        nm = nt.nodes.new("ShaderNodeNormalMap"); nm.inputs["Strength"].default_value = scale
        nt.links.new(tex.outputs["Color"], nm.inputs["Color"]); nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
    if ao_img:
        tex = nt.nodes.new("ShaderNodeTexImage"); tex.image = bpy.data.images.load(os.path.join(TEX, ao_img + ".png"), check_existing=True)
        mix = nt.nodes.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.blend_type = "MULTIPLY"; mix.inputs[0].default_value = 1.0
        mix.inputs[6].default_value = srgb(p["hex"]); nt.links.new(tex.outputs["Color"], mix.inputs[7])
        nt.links.new(mix.outputs[2], bsdf.inputs["Base Color"])
    return m

# ---------------------------------------------------------------- the pieces (left side; bar centre at x = 0, left = -x)
G = SPEC["geometry_specification_per_side"]
SHAFT_R = 0.11
COLLAR_X0, COLLAR_X1 = -3.0, -3.15         # collar sits just outside the shaft end (plates stop against its outer face)
COLLAR_R = 0.28                             # spec 0.56 dia
SLEEVE_R = 0.17
SLEEVE_X0 = -3.20                           # sleeve starts after the snap ring + bronze bushing lip
SLEEVE_LEN = 1.81
SLEEVE_X1 = SLEEVE_X0 - SLEEVE_LEN

def build_shaft(tier, coll):
    """Shaft across the whole bar (-3..3): smooth body, mark-ring grooves, shoulders; knurl bands as their own mesh."""
    knurl = [(-0.225, 0.225), (-2.588, -1.072), (1.072, 2.588)]   # centre + both grip bands (x ranges)
    marks = [-2.6, -1.06, 1.06, 2.6]
    r, rk, gw, gd = SHAFT_R, SHAFT_R + 0.002, 0.016, 0.006
    # smooth body profile with grooves; knurl regions are dropped to r - 0.001 under the knurl sleeve mesh
    stops = sorted([(-3.0, "end"), (3.0, "end")] + [(m, "mark") for m in marks] + [(a, "k0") for a, b in knurl] + [(b, "k1") for a, b in knurl], key=lambda s: s[0])
    prof = [(-3.0, 0.0), (-3.0, r - 0.006), (-2.994, r)]
    for x, kind in stops:
        if kind == "mark":
            prof += [(x - gw / 2 - 0.003, r), (x - gw / 2, r - gd), (x + gw / 2, r - gd), (x + gw / 2 + 0.003, r)]
    prof += [(2.994, r), (3.0, r - 0.006), (3.0, 0.0)]
    prof.sort(key=lambda p: (p[0], 0 if p[1] == 0.0 and p[0] < 0 else 1))
    bm = bmesh.new(); lathe(bm, prof, SEG)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-7)
    shaft = new_obj(f"T{tier}_Shaft", bm, mat_from(f"T{tier}_shaft", part(tier, "shaft", "shaft_and_knurl")), coll=coll)
    bm = bmesh.new()
    for a, b in knurl:
        lathe(bm, [(a, 0.0), (a, r - 0.001), (a + 0.004, rk), (b - 0.004, rk), (b, r - 0.001), (b, 0.0)], SEG)
    p = dict(part(tier, "shaft", "shaft_and_knurl")); p["roughness"] = p["roughness"] + 0.12
    kn = new_obj(f"T{tier}_ShaftKnurl", bm, mat_from(f"T{tier}_knurl", p, "bar_knurl_n", "bar_knurl_ao", 1.0 if tier != 2 else 1.6), coll=coll)
    return [shaft, kn]

def collar_profile(tier):
    x0, x1, R, rb = COLLAR_X0, COLLAR_X1, COLLAR_R, SHAFT_R + 0.002
    c = 0.014
    if tier == 2:   # stepped: raised inner ring on the face (sheet: concentric step)
        return [(x0, rb), (x0, R - c), (x0 - c, R), (x1 + c, R), (x1, R - c), (x1, R * 0.72), (x1 - 0.012, R * 0.70), (x1 - 0.012, rb + 0.03), (x1, rb), (x0, rb)]
    if tier == 4:   # titan: three ring ridges round the rim + ring grooves on the face
        prof = [(x0, rb), (x0, R - c), (x0 - c, R)]
        w = (abs(x1 - x0) - 2 * c) / 3
        for i in range(3):
            xa = x0 - c - i * w
            prof += [(xa - 0.006, R), (xa - w / 2, R + 0.006), (xa - w + 0.006, R), (xa - w + 0.001, R - 0.008)] if i < 2 else [(xa - 0.006, R), (xa - w / 2, R + 0.006), (xa - w + 0.004, R)]
        prof += [(x1, R - c), (x1, rb), (x0, rb)]
        inner = [(x0, rb)]
        for rr in (0.18, 0.215, 0.25):
            inner += [(x0, rr - 0.006), (x0 + 0.004, rr), (x0, rr + 0.006)]
        return inner + prof[1:]
    face = lambda x, ra, rb_: [(x, ra + (rb_ - ra) * k / 4) for k in range(1, 4)]
    return [(x0, rb)] + face(x0, rb, R - c) + [(x0, R - c), (x0 - c, R), (x1 + c, R), (x1, R - c)] + face(x1, R - c, rb) + [(x1, rb), (x0, rb)]

def build_collar(tier, coll):
    p = part(tier, "inner_collar")
    bm = bmesh.new(); lathe(bm, collar_profile(tier)[:-1] + [collar_profile(tier)[0]], SEG)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-7)
    out = []
    if tier == 3:   # hammered: lumpy outline + dented faces (flat-shaded facets catch the light like forged iron)
        rnd = random.Random(31)
        bumps = [(rnd.random() * 2 * math.pi, 0.02 + rnd.random() * 0.03, 0.4 + rnd.random() * 0.5) for _ in range(9)]
        for v in bm.verts:
            rr = math.hypot(v.co.y, v.co.z)
            if rr < SHAFT_R + 0.01: continue
            a = math.atan2(v.co.z, v.co.y)
            k = sum(d * math.exp(-((math.atan2(math.sin(a - a0), math.cos(a - a0))) / w) ** 2) for a0, d, w in bumps)
            s = (rr - k * (rr / COLLAR_R) ** 3) / rr
            v.co.y *= s; v.co.z *= s
            v.co.x += (rnd.random() - 0.5) * 0.008 * (rr / COLLAR_R)
        ob = new_obj(f"T{tier}_Collar", bm, mat_from(f"T{tier}_collar", p, "bar_hammer_n", None, 0.6), smooth=True, angle=65, coll=coll)
    else:
        ob = new_obj(f"T{tier}_Collar", bm, mat_from(f"T{tier}_collar", p), coll=coll)
    out.append(ob)
    # inlays
    if tier == 5:   # chevrons engraved round the rim: dark engraved floors sunk into the gold rim
        bm = bmesh.new()
        n = 24; w = abs(COLLAR_X1 - COLLAR_X0) * 0.7; xm = (COLLAR_X0 + COLLAR_X1) / 2
        for i in range(n):
            a = 2 * math.pi * i / n
            for side in (-1, 1):
                # each chevron arm: a thin box on the rim, angled 40 deg
                s = bmesh.new(); bmesh.ops.create_cube(s, size=1.0)
                bmesh.ops.scale(s, vec=(w * 0.62, 0.013, 0.006), verts=s.verts)
                bmesh.ops.rotate(s, verts=s.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(side * math.radians(40), 3, "Z"))
                bmesh.ops.translate(s, verts=s.verts, vec=(0, side * w * 0.19, 0))
                # local box: X = along the bar, Y = around the rim, Z = radial (sunk 0.002 into the gold rim)
                m = Matrix.Rotation(a, 4, "X") @ Matrix.Translation((xm, 0, COLLAR_R - 0.0015))
                add_bm(bm, s, m)
        out.append(new_obj(f"T{tier}_CollarInlay", bm, mat_from(f"T{tier}_engrave", GOLD_ENGRAVE), smooth=False, coll=coll))
    if tier == 6:   # gold laurel wreath on the inner face (the lifter's side): two branches from the bottom up to the top
        bm = bmesh.new()
        rs, n = 0.205, 11
        for side in (-1, 1):
            for i in range(n):
                t = (i + 0.5) / n
                a = -math.pi / 2 + side * (0.32 + t * (math.pi - 0.62))
                py, pz = rs * math.cos(a), rs * math.sin(a)
                ty, tz = -math.sin(a) * side, math.cos(a) * side            # along the branch (upward)
                for k in (-1, 1):                                            # a leaf pair: one outward, one inward
                    oy, oz = math.cos(a) * k, math.sin(a) * k                # radial out (k=1) / in (k=-1)
                    ang = math.radians(38)
                    dy, dz = ty * math.cos(ang) + oy * math.sin(ang), tz * math.cos(ang) + oz * math.sin(ang)
                    L = 0.052 - 0.014 * t
                    cy, cz = py + dy * L * 0.5, pz + dz * L * 0.5
                    s_ = leaf_bm(L, 0.021 - 0.005 * t, 0.006)
                    m = Matrix(((0, 0, 1, COLLAR_X0 + 0.0005), (dy, -dz, 0, cy), (dz, dy, 0, cz), (0, 0, 0, 1)))
                    add_bm(bm, s_, m)
            # the stem: short tubes along the branch
            for i in range(n):
                t0, t1 = i / n, (i + 1) / n
                a0, a1 = (-math.pi / 2 + side * (0.32 + tt * (math.pi - 0.62)) for tt in (t0, t1))
                p0 = Vector((COLLAR_X0 + 0.003, rs * math.cos(a0), rs * math.sin(a0))); p1 = Vector((COLLAR_X0 + 0.003, rs * math.cos(a1), rs * math.sin(a1)))
                s_ = bmesh.new(); bmesh.ops.create_cone(s_, cap_ends=True, segments=6, radius1=0.004, radius2=0.004, depth=(p1 - p0).length)
                d = (p1 - p0).normalized(); m = Matrix.Translation((p0 + p1) / 2) @ d.to_track_quat("Z", "X").to_matrix().to_4x4()
                add_bm(bm, s_, m)
        out.append(new_obj(f"T{tier}_CollarInlay", bm, mat_from(f"T{tier}_gold", part(tier, "laurel_and_inlays")), smooth=False, coll=coll))
    return out

def build_joint(tier, coll):
    """Snap ring (steel) at the collar's outer side + bronze bushing lip, the visible shaft-to-sleeve joint."""
    bm = ring_solid(COLLAR_X1 - 0.004, COLLAR_X1 - 0.02, SHAFT_R - 0.01, 0.19, 0.003, SEG)
    out = [new_obj(f"T{tier}_Joint", bm, mat_from(f"T{tier}_snap", part(tier, "snap_ring")), coll=coll)]
    bm = ring_solid(SLEEVE_X0 + 0.03, SLEEVE_X0, SHAFT_R - 0.01, 0.182, 0.003, SEG)   # x0 > x1 on the left side: ring_solid is direction-agnostic after recalc
    out.append(new_obj(f"T{tier}_JointBushing", bm, mat_from(f"T{tier}_bronze", part(tier, "bushing")), coll=coll))
    return out

def build_sleeve(tier, coll):
    p = part(tier, "sleeve"); R, x0, x1 = SLEEVE_R, SLEEVE_X0, SLEEVE_X1
    fl = 0.205   # inner flange (sheet: sleeve's thick inner ring)
    prof = [(x0, 0.10), (x0, fl - 0.008), (x0 - 0.008, fl), (x0 - 0.06, fl), (x0 - 0.075, R + 0.004), (x0 - 0.085, R),
            (x1 + 0.012, R), (x1, R - 0.01), (x1, 0.156), (x1 + 0.006, 0.150), (x1 + 0.006, 0.10)]
    bm = bmesh.new(); lathe(bm, prof + [(x0, 0.10)], SEG)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-7)
    nmap = "bar_hammer_n" if tier == 3 else "bar_groove_n"
    out = [new_obj(f"T{tier}_Sleeve", bm, mat_from(f"T{tier}_sleeve", p, nmap, None, 0.35 if tier == 3 else 0.5), coll=coll)]
    if tier == 6:
        xa = x0 - 0.42
        bm = ring_solid(xa, xa - 0.022, R - 0.004, R + 0.0025, 0.001, SEG)
        out.append(new_obj(f"T{tier}_SleeveInlay", bm, mat_from(f"T{tier}_gold", part(tier, "sleeve_gold_inlay")), coll=coll))
    return out

def build_endcap(tier, coll):
    """Flush, near full-width cap (sheet: the cap face fills the sleeve end) with a shallow recess and bold stamped text."""
    x = SLEEVE_X1 - 0.006     # cap face sits 0.006 proud of the sleeve end
    body = part(tier, "end_cap_body", "end_cap")
    R, rr = 0.158, 0.128
    prof = [(x + 0.05, 0.0), (x + 0.05, R - 0.01), (x + 0.004, R), (x, R - 0.006), (x, rr + 0.004), (x + 0.003, rr), (x + 0.003, 0.0)]
    bm = bmesh.new(); lathe(bm, prof, SEG)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-7)
    out = [new_obj(f"T{tier}_EndCap", bm, mat_from(f"T{tier}_cap", body), coll=coll)]
    face = x + 0.003               # recess floor
    rot = Matrix.Rotation(-math.pi / 2, 4, "Y") @ Matrix.Rotation(-math.pi / 2, 4, "Z")   # text XY -> YZ plane, extrude -X
    inlay_p = part(tier, "end_cap_inlay", "laurel_and_inlays") if tier in (5, 6) else body
    tgt_inlay = []
    if tier == 6:
        tgt_inlay.append(star_bm(0.062, 0.025, 0.006))
        for k in (-1, 0, 1):
            s = star_bm(0.013, 0.0055, 0.004); bmesh.ops.translate(s, verts=s.verts, vec=(k * 0.034, 0.094 - abs(k) * 0.007, 0)); tgt_inlay.append(s)
        t = text_mesh("GYM ARC", 0.026, 0.003, (0, -0.088, 0)); tgt_inlay.append(t)
        for r0 in (0.118,):
            s = ring_solid(0, 0.004, r0 - 0.004, r0, 0, SEG); bmesh.ops.rotate(s, verts=s.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(-math.pi / 2, 3, "Y")); tgt_inlay.append(s)
    else:
        tgt_inlay.append(text_mesh("GYM\nARC", 0.105, 0.005, (0, 0, 0), spacing=0.82))
        if tier in (4, 5):
            for r0 in ((0.122, 0.108) if tier == 4 else (0.118,)):
                s = ring_solid(0, 0.004, r0 - 0.005, r0, 0, SEG); bmesh.ops.rotate(s, verts=s.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(-math.pi / 2, 3, "Y")); tgt_inlay.append(s)
        if tier in (1, 2, 3, 4, 5):   # pin dimples (stamped holes): two small raised studs read as pins at game scale
            for k in (1, -1):
                s = ring_solid(0, 0.003, 0.0, 0.009, 0, 12); bmesh.ops.rotate(s, verts=s.verts, cent=(0, 0, 0), matrix=Matrix.Rotation(-math.pi / 2, 3, "Y"))
                bmesh.ops.translate(s, verts=s.verts, vec=(0, k * 0.112, 0)); tgt_inlay.append(s)   # (was along the extrude axis: both pins landed in the centre)
    bm = bmesh.new()
    for s in tgt_inlay:
        add_bm(bm, s, Matrix.Translation((face, 0, 0)) @ rot)
    name = f"T{tier}_EndCapInlay" if tier in (4, 5, 6) else f"T{tier}_EndCapMark"
    if tier in (5, 6): mp = inlay_p
    else:   # stamped: the same metal, darker and satin in the stamp (reads on chrome like the sheet's caps)
        import colorsys
        h = body["hex"].lstrip("#"); r_, g_, b_ = (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
        hh, ll, ss = colorsys.rgb_to_hls(r_, g_, b_); r_, g_, b_ = colorsys.hls_to_rgb(hh, ll * 0.55, ss)
        mp = {"hex": "#%02X%02X%02X" % (int(r_ * 255), int(g_ * 255), int(b_ * 255)), "roughness": body["roughness"] + 0.25, "metalness": body["metalness"]}
    out.append(new_obj(name, bm, mat_from(f"T{tier}_capmark", mp), smooth=False, coll=coll))
    return out

def build_clip(tier, coll):
    """Spring clip: a 2-turn wire coil hugging the sleeve + two arms with rubber pads (exploded sheet)."""
    wire = 0.018; rc = SLEEVE_R + wire + 0.004; turns = 2.0; pitch = 0.05
    xc = SLEEVE_X1 + 0.35       # parked near the sleeve end for the render (the game places it after the last plate)
    cu = bpy.data.curves.new("_clip", "CURVE"); cu.dimensions = "3D"; cu.bevel_depth = wire; cu.bevel_resolution = 2; cu.use_fill_caps = True
    sp = cu.splines.new("POLY"); pts = []
    n = 64
    for i in range(n + 1):
        t = i / n; a = math.pi / 2 + t * turns * 2 * math.pi
        pts.append((xc - pitch * turns / 2 + pitch * turns * t, rc * math.cos(a), rc * math.sin(a)))
    a_end = math.pi / 2 + turns * 2 * math.pi
    arm = [(xc + pitch * turns / 2 + 0.01, rc * math.cos(a_end) + 0.09, rc * math.sin(a_end) + 0.24)]
    pts = [(xc - pitch * turns / 2 - 0.01, rc * math.cos(math.pi / 2) - 0.09, rc * math.sin(math.pi / 2) + 0.24)] + pts + arm
    sp.points.add(len(pts) - 1)
    for p_, c in zip(sp.points, pts): p_.co = (*c, 1)
    ob = bpy.data.objects.new("_clip", cu); bpy.context.scene.collection.objects.link(ob)
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
    bpy.data.objects.remove(ob); bpy.data.curves.remove(cu)
    bm = bmesh.new(); bm.from_mesh(me); bpy.data.meshes.remove(me)
    out = [new_obj(f"T{tier}_Clip", bm, mat_from(f"T{tier}_clip", part(tier, "spring_clip")), coll=coll)]
    bm = bmesh.new()
    for (x, y, z) in (pts[0], pts[-1]):
        s = bmesh.new(); bmesh.ops.create_cone(s, cap_ends=True, segments=12, radius1=0.03, radius2=0.034, depth=0.11)
        for v in s.verts: v.co.z += 0.055
        d = Vector((0, y, z - rc * 0.0)).normalized()
        m = Matrix.Translation((x, y, z)) @ d.to_track_quat("Z", "X").to_matrix().to_4x4()
        add_bm(bm, s, m)
    out.append(new_obj(f"T{tier}_ClipGrip", bm, mat_from("rubber", RUBBER), coll=coll))
    return out

def build_tier(tier):
    coll = bpy.data.collections.new(f"T{tier}_{TIER_NAMES[tier].replace(' ', '')}"); bpy.context.scene.collection.children.link(coll)
    obs = []
    for f in (build_shaft, build_collar, build_joint, build_sleeve, build_endcap, build_clip):
        obs += f(tier, coll)
    return coll, obs

def tri_count(obs):
    n = 0
    for ob in obs:
        if ob.type == "MESH":
            for p in ob.data.polygons: n += len(p.vertices) - 2
    return n

# ---------------------------------------------------------------- scene / renders
def setup_render():
    sc = bpy.context.scene
    for eng in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT", "CYCLES"):
        try: sc.render.engine = eng; break
        except TypeError: continue
    sc.render.film_transparent = False
    w = sc.world or bpy.data.worlds.new("W"); sc.world = w; w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND"); bg.inputs[0].default_value = (0.012, 0.012, 0.014, 1); bg.inputs[1].default_value = 1.0
    sc.view_settings.view_transform = "AgX" if "AgX" in [i.identifier for i in sc.view_settings.bl_rna.properties["view_transform"].enum_items] else "Filmic"
    # soft studio: big key from upper front, cool rim from behind, warm fill below (premium late-night gym)
    def area(name, loc, rot, size, power, col):
        l = bpy.data.lights.new(name, "AREA"); l.size = size; l.energy = power; l.color = col
        o = bpy.data.objects.new(name, l); o.location = loc; o.rotation_euler = rot; sc.collection.objects.link(o)
    area("Key", (0, -4, 4), (math.radians(45), 0, 0), 6, 900, (1.0, 0.96, 0.9))
    area("Rim", (0, 5, 2.5), (math.radians(-60), 0, math.radians(180)), 8, 700, (0.75, 0.85, 1.0))
    area("Fill", (0, -3, -2), (math.radians(130), 0, 0), 6, 150, (1.0, 0.85, 0.7))
    # a long soft strip for chrome reflections (a gym ceiling light)
    area("Strip", (0, -1.5, 5), (0, 0, 0), 12, 500, (1, 1, 1))

def cam(name, loc, look, ortho=None, lens=50):
    c = bpy.data.cameras.new(name)
    if ortho: c.type = "ORTHO"; c.ortho_scale = ortho
    else: c.lens = lens
    o = bpy.data.objects.new(name, c); o.location = loc
    d = Vector(look) - Vector(loc); o.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.collection.objects.link(o); return o

def render(path, camobj, res=(1600, 900)):
    sc = bpy.context.scene; sc.camera = camobj; sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.filepath = path; bpy.ops.render.render(write_still=True)

def main():
    for ob in list(bpy.data.objects): bpy.data.objects.remove(ob)
    make_textures(); setup_render()
    OUT = os.path.join(HERE, "render"); os.makedirs(OUT, exist_ok=True)
    tiers = {}
    for t in range(1, 7):
        coll, obs = build_tier(t); tiers[t] = (coll, obs)
    stats = {f"T{t}": {"tris_left_half_plus_full_shaft": tri_count(o)} for t, (c, o) in tiers.items()}
    json.dump(stats, open(os.path.join(HERE, "tri_stats.json"), "w"), indent=1)
    print("TRIS", stats)
    if MODE in ("render", "all"):
        # LINEUP: the left half of each bar, stacked like sheet/lineup.jpeg (tier 1 on top)
        for t, (coll, obs) in tiers.items():
            for ob in obs: ob.location.z += (6 - t) * 0.75 + 0.0
        c = cam("LineupCam", (-2.75, -12, 1.875), (-2.75, 0, 1.875), ortho=6.6)
        render(os.path.join(OUT, "lineup_side.png"), c, (1600, 1150))
        c = cam("Lineup34", (-8.8, -4.6, 4.6), (-3.6, 0, 1.9), lens=55)
        render(os.path.join(OUT, "lineup_34.png"), c, (1600, 1150))
        # END CAPS face-on (looking +X at the left ends)
        clips = [ob for t, (cc, oo) in tiers.items() for ob in oo if "Clip" in ob.name]
        for ob in clips: ob.hide_render = True
        l = bpy.data.lights.new("CapKey", "AREA"); l.size = 3; l.energy = 400
        lo = bpy.data.objects.new("CapKey", l); lo.location = (-8, -2.5, 4); bpy.context.scene.collection.objects.link(lo)
        lo.rotation_euler = (Vector((-4.8, 0, 1.9)) - lo.location).to_track_quat("-Z", "Y").to_euler()
        c = cam("CapCam", (-9.5, 0, 1.875), (-4.8, 0, 1.875), ortho=4.4)
        render(os.path.join(OUT, "endcaps_face.png"), c, (700, 1300))
        for ob in clips: ob.hide_render = False
        bpy.data.objects.remove(lo)
        # per-tier hero close-ups (3/4 on the sleeve end + collar)
        for t, (coll, obs) in tiers.items():
            z = (6 - t) * 0.75
            for tt, (cc, oo) in tiers.items():
                cc.hide_render = tt != t
            c = cam(f"Hero{t}", (-6.3, -1.55, z + 0.9), (-3.85, 0, z), lens=50)
            render(os.path.join(OUT, f"hero_T{t}.png"), c, (1400, 900))
            c = cam(f"CollarFace{t}", (-1.4, -0.55, z + 0.32), (-3.1, 0, z), lens=70)
            render(os.path.join(OUT, f"collar_T{t}.png"), c, (900, 900))
        for tt, (cc, oo) in tiers.items(): cc.hide_render = False
    if MODE in ("export", "all"):
        # one glb per tier: every piece named <Piece> (MeshPart names), at its place on the LEFT half (bar centre = origin,
        # +X = toward the bar centre after the glb turn: check in Studio). Not uploaded until the owner clears the account.
        MESH = os.path.join(HERE, "mesh"); os.makedirs(MESH, exist_ok=True)
        for t, (coll, obs) in tiers.items():
            for ob in obs: ob.location.z = 0
            bpy.ops.object.select_all(action="DESELECT")
            for ob in obs:
                ob.select_set(True); ob["piece"] = ob.name.split("_", 1)[1]
            bpy.context.view_layer.objects.active = obs[0]
            bpy.ops.export_scene.gltf(filepath=os.path.join(MESH, f"Bar_T{t}_{TIER_NAMES[t].replace(' ', '')}.glb"),
                                      use_selection=True, export_apply=True, export_materials="EXPORT", export_yup=True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "bars.blend"))

main()
