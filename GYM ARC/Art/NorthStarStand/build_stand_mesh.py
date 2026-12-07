# GYM ARC North Star stand (7 Dec 2026), from sheet.png (ChatGPT; Gemini failed twice).
# FRONT view centre x 335, ground y 437. 1 Blender unit = 1 stud, S = 6 / 340 (base tier = 6 studs across the flats).
# Origin = bottom centre of the plinth. Front = -Y. One object per exploded-view part, one colour each = one MeshPart.
# Headless: blender -b --factory-startup --python build_stand_mesh.py -- [sheet]
#   sheet pose -> gate/front.png, gate/side.png (sign at the sheet's height, for the IoU gate)
#   export pose -> NorthStarStand.glb (sign raised so its bottom clears the avatar's head, sign x1.25)
import bpy, bmesh, math, os, sys, random
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__))
SHEET_POSE = "sheet" in sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else False
CX, GY = 335, 437
S = 6 / 340
X = lambda px: (px - CX) * S
Z = lambda py: (GY - py) * S
random.seed(7)
COL = {"navy": "#14203A", "gold": "#FFC83D", "green": "#1E6B3A", "red": "#C8102E", "snow": "#F4FBFF", "glow": "#FFD86A"}
def hexrgb(h):
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(((v + 0.055) / 1.055) ** 2.4 if v > 0.04045 else v / 12.92 for v in c) + (1,)
PARTS = {}  # name -> [colour, verts, faces]

def add(name, colour, verts, faces):
    p = PARTS.setdefault(name, [colour, [], []])
    o = len(p[1]); p[1] += [Vector(v) for v in verts]; p[2] += [tuple(i + o for i in f) for f in faces]

N = 8
ROT = math.pi / 8                      # a flat facet faces the front (-Y)
def ring(apo, z, n=N, rot=ROT):
    R = apo / math.cos(math.pi / n)
    return [Vector((R * math.cos(rot - math.pi / 2 + 2 * math.pi * i / n), R * math.sin(rot - math.pi / 2 + 2 * math.pi * i / n), z)) for i in range(n)]

def stack(name, colour, prof, n=N):
    """closed faceted solid from (apothem_px, y_px) pairs, bottom to top"""
    rs = [ring(a * S, Z(y), n) for a, y in prof]
    verts = [v for r in rs for v in r]
    faces = [tuple(range(n - 1, -1, -1)), tuple(range((len(rs) - 1) * n, len(rs) * n))]
    for k in range(len(rs) - 1):
        faces += [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for i in range(n)]
    add(name, colour, verts, faces)

def box(name, colour, c, size, m=Matrix.Identity(3)):
    hx, hy, hz = size[0] / 2, size[1] / 2, size[2] / 2
    vs = [c + m @ Vector((sx * hx, sy * hy, sz * hz)) for sz in (-1, 1) for sy in (-1, 1) for sx in (-1, 1)]
    add(name, colour, vs, [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)])

def slab(name, colour, pts2d, y0, y1, origin=Vector((0, 0, 0))):
    """extrude a convex/simple 2D outline (x, z) between depths y0 (front) and y1 (back); fan-capped (convex only)"""
    n = len(pts2d)
    fr = [origin + Vector((x, y0, z)) for x, z in pts2d]; bk = [origin + Vector((x, y1, z)) for x, z in pts2d]
    faces = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)]
    add(name, colour, fr + bk, faces)

def star4(name, colour, c, r_out, r_in, depth, normal_y=-1, tilt=0.0):
    """faceted 4-point star: flat back, raised centre point (paper-craft pyramids)"""
    pts = []
    for i in range(8):
        a = math.pi / 2 + i * math.pi / 4
        r = r_out if i % 2 == 0 else r_in
        pts.append(Vector((r * math.cos(a), 0, r * math.sin(a))))
    m = Matrix.Rotation(tilt, 3, "X")
    back = [c + m @ p for p in pts]
    tip = c + m @ Vector((0, normal_y * depth, 0))
    verts = back + [tip, c]
    faces = [(8, i, (i + 1) % 8) if normal_y < 0 else (8, (i + 1) % 8, i) for i in range(8)]
    faces += [(9, (i + 1) % 8, i) if normal_y < 0 else (9, i, (i + 1) % 8) for i in range(8)]
    add(name, colour, verts, faces)

# ---------- BASE TIER: chamfered navy octagon (front px half-widths 150/168/168/158), gold band on its top edge
stack("BaseTier", "navy", [(150, 437), (168, 416), (168, 391), (160, 384), (150, 377)])
stack("BaseTrim", "gold", [(171, 393), (171, 384)])   # thin gold band round the top edge; its cap hides inside the navy
# ---------- MIDDLE TIER: evergreen drum, alternating red facet panels, gold corner posts, gold top rim
mid_a, mid_lo, mid_hi = 128, 372, 309
stack("MiddleTier", "green", [(mid_a, mid_lo), (mid_a, mid_hi)])
lo = ring(mid_a * S + 0.02, Z(mid_lo - 8)); hi = ring(mid_a * S + 0.02, Z(mid_hi + 8))
for i in range(N):
    if i % 2 == 0:   # facets 0, 2, 4, 6 = the diagonals (facet 7 = front, keeps the plaque)
        j = (i + 1) % N
        a, b, c, d = lo[i], lo[j], hi[j], hi[i]
        inset = lambda p, q: p.lerp(q, 0.16)
        a2, b2, c2, d2 = inset(a, b), inset(b, a), inset(c, d), inset(d, c)
        out = ((a2 + b2) / 2).normalized() * 0.0
        nrm = Vector(((a2 + b2) / 2).xy.to_3d()).normalized() * 0.05
        add("MiddlePanels", "red", [a2, b2, c2, d2, a2 + nrm, b2 + nrm, c2 + nrm, d2 + nrm],
            [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
R_mid = mid_a * S / math.cos(math.pi / N)
for k, v in enumerate(ring(mid_a * S, 0)):
    if k in (0, 7): continue          # the two front corners sit behind the plaque
    d = v.normalized()
    m = Matrix.Rotation(math.atan2(d.y, d.x), 3, "Z")
    h = Z(mid_hi - 6) - Z(mid_lo + 2)
    box("CornerPosts", "gold", Vector((v.x, v.y, 0)) + d * 0.05 + Vector((0, 0, Z(mid_lo + 2) + h / 2)), (0.34, 0.34, h), m)
stack("MiddleRim", "gold", [(mid_a + 4, mid_hi + 5), (mid_a + 4, mid_hi - 3), (mid_a - 6, mid_hi - 6)])
# ---------- TOP DISC: gold rim + snow-white standing disc
stack("TopRim", "gold", [(100, mid_hi - 4), (100, 298)])
stack("TopDisc", "snow", [(95, 299), (95, 289), (88, 285)])
TOP_Z = Z(285)
# ---------- LIGHT RING: thin glowing octagon floating round the disc (y 272-280)
ra, rb = ring(108 * S, Z(281)), ring(108 * S, Z(273))
rai, rbi = ring(102 * S, Z(281)), ring(102 * S, Z(273))
vs = ra + rb + rai + rbi
fs = []
for i in range(N):
    j = (i + 1) % N
    fs += [(i, j, N + j, N + i), (2 * N + j, 2 * N + i, 3 * N + i, 3 * N + j), (N + i, N + j, 3 * N + j, 3 * N + i), (j, i, 2 * N + i, 2 * N + j)]
add("LightRing", "glow", vs, fs)
# ---------- FRONT PLAQUE (green, gold rim) across the front facets: NORTH STAR + LIMITED pill sit on it
front_y = -(mid_a * S)
pw, pz0, pz1 = 94 * S, Z(376), Z(316)
cut = 8 * S
outline = [(-pw + cut, pz0), (pw - cut, pz0), (pw, pz0 + cut), (pw, pz1 - cut), (pw - cut, pz1), (-pw + cut, pz1), (-pw, pz1 - cut), (-pw, pz0 + cut)]
slab("PlaqueRim", "gold", outline, front_y - 0.12, front_y + 0.78)
inner = [(x * 0.94, (z - (pz0 + pz1) / 2) * 0.86 + (pz0 + pz1) / 2) for x, z in outline]
slab("Plaque", "green", inner, front_y - 0.16, front_y - 0.10)
# ---------- LETTERING (modelled block letters, Arial Black, low curve resolution)
def text(name, colour, body, width, height, cx, cz, y_front, depth):
    cu = bpy.data.curves.new(name, "FONT"); cu.body = body
    try: cu.font = bpy.data.fonts.load(r"C:\Windows\Fonts\ariblk.ttf")
    except Exception as e: print("font", e)
    cu.resolution_u = 2; cu.extrude = 0.5; cu.align_x = "CENTER"; cu.align_y = "CENTER"
    ob = bpy.data.objects.new(name, cu); bpy.context.scene.collection.objects.link(ob)
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
    bpy.data.objects.remove(ob, do_unlink=True)
    vs = [v.co.copy() for v in me.vertices]
    minx = min(v.x for v in vs); maxx = max(v.x for v in vs); miny = min(v.y for v in vs); maxy = max(v.y for v in vs)
    sx = width / (maxx - minx); sz = height / (maxy - miny)
    out = [Vector(((v.x - (minx + maxx) / 2) * sx + cx, y_front + (0.5 - v.z) / 1.0 * depth, (v.y - (miny + maxy) / 2) * sz + cz)) for v in vs]
    add(name, colour, out, [tuple(p.vertices) for p in me.polygons])
    bpy.data.meshes.remove(me)
text("Lettering", "gold", "NORTH STAR", 158 * S, 24 * S, 0, Z(338), front_y - 0.30, 0.20)
# LIMITED pill: red capsule (8-sided ends) + raised white letters
pill_w, pill_h, pcz = 52 * S, 11 * S, Z(364)
pts = []
for i in range(5):
    a = -math.pi / 2 + i * math.pi / 4
    pts.append((pill_w - pill_h + pill_h * math.cos(a), pcz + pill_h * math.sin(a)))
for i in range(5):
    a = math.pi / 2 + i * math.pi / 4
    pts.append((-pill_w + pill_h + pill_h * math.cos(a), pcz + pill_h * math.sin(a)))
slab("LimitedPill", "red", pts, front_y - 0.24, front_y - 0.14)
text("LimitedText", "snow", "LIMITED", 70 * S, 11 * S, 0, pcz, front_y - 0.30, 0.10)
# ---------- STAR EMBLEM on the base tier's front facet + red gem
base_front = -(168 * S)
star4("StarEmblem", "gold", Vector((0, base_front - 0.02, Z(404))), 27 * S, 9 * S, 0.2)
gem = [Vector((0, 0, 9 * S)), Vector((9 * S, 0, 0)), Vector((0, 0, -9 * S)), Vector((-9 * S, 0, 0))]
gc = Vector((0, base_front - 0.12, Z(404)))
add("EmblemGem", "red", [gc + g for g in gem] + [gc + Vector((0, -0.2, 0)), gc + Vector((0, 0.1, 0))],
    [(4, 1, 0), (4, 2, 1), (4, 3, 2), (4, 0, 3), (5, 0, 1), (5, 1, 2), (5, 2, 3), (5, 3, 0)])
# ---------- SIGN (board + frame + posts + crest + pine corners), built at the sheet's height, then moved for export
SIGN_Y = 2.75                      # depth behind the plinth centre (on the base tier, behind the middle tier)
bw, bz0, bz1 = 130 * S, Z(222), Z(95)
cc = 20 * S
frame_out = [(-bw + cc, bz0), (bw - cc, bz0), (bw, bz0 + cc), (bw, bz1 - cc), (bw - cc, bz1), (-bw + cc, bz1), (-bw, bz1 - cc), (-bw, bz0 + cc)]
fw = 11 * S
bcz = (bz0 + bz1) / 2
def shrink(pts, d):
    out = []
    for x, z in pts:
        out.append((x - math.copysign(d, x), z - math.copysign(d, z - bcz)))
    return out
frame_in = shrink(frame_out, fw)
# frame = outer slab minus inner window, built as a closed ring solid
n = len(frame_out)
# v4 (7 Dec, owner 3/4 view: the board edge read paper-thin): a deeper gold bezel, 0.4 out in front, 0.32 behind (the wall
# leaves ~0.4 behind); the board face and the trim stay where they were, so the live SignBoard mapping is unchanged
y0, y1 = SIGN_Y - 0.4, SIGN_Y + 0.32
vs = [Vector((x, y0, z)) for x, z in frame_out] + [Vector((x, y1, z)) for x, z in frame_out] + \
     [Vector((x, y0, z)) for x, z in frame_in] + [Vector((x, y1, z)) for x, z in frame_in]
fs = []
for i in range(n):
    j = (i + 1) % n
    fs += [(i, n + i, n + j, j), (2 * n + j, 3 * n + j, 3 * n + i, 2 * n + i), (j, 2 * n + j, 2 * n + i, i), (n + i, 3 * n + i, 3 * n + j, n + j)]
add("SignFrame", "gold", vs, fs)
slab("SignBoard", "navy", frame_in, SIGN_Y - 0.12, SIGN_Y + 0.16)          # recessed face; the screen (SurfaceGui part) sits in front of it in Studio
# (v3) evergreen inner trim ring between the gold frame and the navy face
trim_in = shrink(frame_in, 6 * S)
n2 = len(frame_in); ty0, ty1 = SIGN_Y - 0.16, SIGN_Y + 0.14
vs = [Vector((x, ty0, z)) for x, z in frame_in] + [Vector((x, ty1, z)) for x, z in frame_in] + [Vector((x, ty0, z)) for x, z in trim_in] + [Vector((x, ty1, z)) for x, z in trim_in]
fs = []
for i in range(n2):
    j = (i + 1) % n2
    fs += [(i, n2 + i, n2 + j, j), (2 * n2 + j, 3 * n2 + j, 3 * n2 + i, 2 * n2 + i), (j, 2 * n2 + j, 2 * n2 + i, i), (n2 + i, 3 * n2 + i, 3 * n2 + j, n2 + j)]
add("SignTrim", "green", vs, fs)
for px in (250, 420):
    x = X(px)
    box("SignPosts", "gold", Vector((x, SIGN_Y, (Z(380) + bz0) / 2)), (0.27, 0.27, bz0 - Z(380)))
star4("StarCrest", "gold", Vector((0, SIGN_Y - 0.2, bz1 + 22 * S)), 32 * S, 9 * S, 0.3)
star4("StarCrest", "gold", Vector((0, SIGN_Y + 0.2, bz1 + 22 * S)), 32 * S, 9 * S, 0.3, normal_y=1)
def leaf(c, yaw, pitch, L, W):
    m = Matrix.Rotation(yaw, 3, "Y") @ Matrix.Rotation(pitch, 3, "X")
    pts = [Vector((0, 0, 0)), Vector((W, -0.06, L * 0.45)), Vector((0, 0, L)), Vector((-W, -0.06, L * 0.45)), Vector((0, -0.12, L * 0.4)), Vector((0, 0.08, L * 0.4))]
    add("PineCorners", "green", [c + m @ p for p in pts], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4), (0, 5, 1), (1, 5, 2), (2, 5, 3), (3, 5, 0)])
def berry(c, r):
    t = (1 + 5 ** 0.5) / 2
    vs = [Vector(v).normalized() * r + c for v in [(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t), (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)]]
    fs = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8), (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
    add("Berries", "red", vs, fs)
for side in (-1, 1):
    c = Vector((side * (bw - 14 * S), SIGN_Y - 0.25, bz1 - 6 * S))
    for k, (yaw, pitch) in enumerate([(-0.9, 0.1), (0.0, 0.0), (0.9, -0.1), (side * 1.9, 0.15), (-side * 0.45, 0.2)]):
        leaf(c, yaw + random.uniform(-0.1, 0.1), pitch, 0.62 + random.uniform(-0.06, 0.06), 0.2)
    for o in [(-0.12, -0.06), (0.1, -0.1), (0.0, 0.1)]:
        berry(c + Vector((o[0] + side * 0.05, -0.18, o[1] - 0.05)), 0.12)

SIGN_PARTS = ["SignFrame", "SignBoard", "SignTrim", "SignPosts", "StarCrest", "PineCorners", "Berries"]
if not SHEET_POSE:
    # export pose: sign x1.25 about its own centre, bottom raised to 8.8 studs (clears a 6-stud avatar on the 2.7-stud disc);
    # posts re-made to reach the base tier
    # v3 (7 Dec, founder: the posts read as plain yellow blocks): board bottom at 10.8 (clears big avatars with antlers),
    # posts = navy octagon columns with a stepped gold foot, gold collars and a flared gold capital, pine + berry sprigs at
    # the top, and a sagging pine garland swag under the board instead of the plain crossbar
    k = 1.25; centre = Vector((0, SIGN_Y, bcz)); lift = 10.8 - (centre.z + (bz0 - centre.z) * k)
    for nm in SIGN_PARTS:
        if nm == "SignPosts": continue
        p = PARTS[nm]; p[1] = [centre + (v - centre) * k + Vector((0, 0, lift)) for v in p[1]]
    del PARTS["SignPosts"]
    top = 10.8 + 0.05
    def column(name, colour, cx, cy, prof, n=8):
        rs = [[Vector((cx + r * math.cos(math.pi / n + 2 * math.pi * i / n), cy + r * math.sin(math.pi / n + 2 * math.pi * i / n), z)) for i in range(n)] for r, z in prof]
        verts = [v for r in rs for v in r]
        faces = [tuple(range(n - 1, -1, -1)), tuple(range((len(rs) - 1) * n, len(rs) * n))]
        for j in range(len(rs) - 1):
            faces += [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for i in range(n)]
        add(name, colour, verts, faces)
    foot = 0.12 # v4: the posts stand beside the plinth's back corners now, so they go down to the floor (stepped foot from 0)
    for side in (-1, 1):
        x = side * 2.5 # v4: posts out under the frame corners (were 2.06): the aura's orbit (up to ~3.3 from the head) cleared them by only ~0.1
        column("SignShafts", "navy", x, SIGN_Y, [(0.2, foot + 0.2), (0.2, top - 0.4)])
        column("SignPosts", "gold", x, SIGN_Y, [(0.38, foot - 0.12), (0.38, foot + 0.1), (0.3, foot + 0.18), (0.27, foot + 0.34)])   # stepped foot
        for zc in (foot + 2.6, foot + 5.2, foot + 7.8):
            column("SignPosts", "gold", x, SIGN_Y, [(0.25, zc - 0.08), (0.27, zc), (0.25, zc + 0.08)])                               # collars
        column("SignPosts", "gold", x, SIGN_Y, [(0.23, top - 0.5), (0.27, top - 0.3), (0.36, top - 0.12), (0.36, top + 0.02)])     # capital
        # pine + berry sprig wrapped round the top of the post
        c = Vector((x, SIGN_Y - 0.28, top - 0.75))
        for yaw, pitch in [(-1.2, 0.3), (-0.4, 0.15), (0.4, 0.15), (1.2, 0.3), (side * 2.2, 0.5)]:
            leaf(c, yaw + random.uniform(-0.12, 0.12), math.pi + pitch, 0.55 + random.uniform(-0.05, 0.05), 0.18)
        for o in [(-0.1, 0.0), (0.1, -0.05), (0.0, -0.18)]:
            berry(c + Vector((o[0], -0.12, o[1])), 0.1)
    # the swag: a sagging pine garland between the post tops, under the board, berries on every other cluster
    x0 = 2.5 - 0.25; zt = top - 0.35; sag = 0.75; NS = 15
    for i in range(NS):
        u = i / (NS - 1); x = -x0 + 2 * x0 * u; z = zt - sag * (1 - (2 * u - 1) ** 2)
        c = Vector((x, SIGN_Y - 0.3, z))
        for yaw in (-1.35, 1.35, 0.0):
            leaf(c, yaw + random.uniform(-0.2, 0.2), math.pi * 0.5 + random.uniform(-0.25, 0.25), 0.68 + random.uniform(-0.06, 0.06), 0.24)
        if i % 2 == 1:
            berry(c + Vector((0.05, -0.2, -0.08)), 0.1)
    SIGN_PARTS = SIGN_PARTS + ["SignShafts"]

for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene; tot = 0
for name, (colour, V, F) in PARTS.items():
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in V], [], F); me.validate()
    bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.triangulate(bm, faces=bm.faces); bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    ob = bpy.data.objects.new(name, me); ob["ns_part"] = colour
    mt = bpy.data.materials.get("NS_" + colour)
    if not mt:
        mt = bpy.data.materials.new("NS_" + colour); mt.use_nodes = True
        rgba = hexrgb(COL[colour])
        bsdf = next(nd for nd in mt.node_tree.nodes if nd.type == "BSDF_PRINCIPLED"); bsdf.inputs["Base Color"].default_value = rgba; mt.diffuse_color = rgba
    me.materials.append(mt); sc.collection.objects.link(ob); tot += len(me.polygons)
    print("PART", name, colour, len(me.polygons), "tris", "bbox", [round(min(v.co[i] for v in me.vertices), 3) for i in range(3)], [round(max(v.co[i] for v in me.vertices), 3) for i in range(3)])
print("TOTAL", tot)

if SHEET_POSE:
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
    cam.data.type = "ORTHO"; cam.data.ortho_scale = 1536 * S
    sc.render.engine = "BLENDER_WORKBENCH"; sc.display.shading.light = "FLAT"; sc.display.shading.color_type = "MATERIAL"
    sc.render.film_transparent = True; sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = 1536, 1024, 100
    os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
    cam.location = ((768 - CX) * S, -40, Z(512)); cam.rotation_euler = (math.pi / 2, 0, 0)
    sc.render.filepath = os.path.join(HERE, "gate", "front.png"); bpy.ops.render.render(write_still=True)
    cam.location = (-40, 0, Z(512)); cam.rotation_euler = (math.pi / 2, 0, -math.pi / 2)
    sc.render.filepath = os.path.join(HERE, "gate", "side.png"); bpy.ops.render.render(write_still=True)
    # 3/4 look render
    cam.data.type = "PERSP"; cam.data.lens = 50
    cam.location = (-9, -11, 5.5); cam.rotation_euler = (math.radians(72), 0, math.radians(-39))
    sc.display.shading.light = "STUDIO"
    sc.render.filepath = os.path.join(HERE, "gate", "look_sheetpose.png"); bpy.ops.render.render(write_still=True)
else:
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
    sc.render.engine = "BLENDER_WORKBENCH"; sc.display.shading.light = "STUDIO"; sc.display.shading.color_type = "MATERIAL"
    sc.render.film_transparent = True; sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = 1024, 1024, 100
    cam.data.lens = 40; cam.location = (-11, -15, 7.5); cam.rotation_euler = (math.radians(75), 0, math.radians(-36))
    sc.render.filepath = os.path.join(HERE, "gate", "look_export.png"); bpy.ops.render.render(write_still=True)
    cam.location = (-4.5, -9, 9.5); cam.rotation_euler = (math.radians(86), 0, math.radians(-24))
    sc.render.filepath = os.path.join(HERE, "gate", "look_sign_v3.png"); bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam, do_unlink=True)
    for o in sc.objects: o.select_set("ns_part" in o)
    signonly = "signonly" in (sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    if signonly:
        for o in sc.objects: o.select_set(o.name in SIGN_PARTS)
    out = os.path.join(HERE, "NorthStarSign_v4.glb" if signonly else "NorthStarStand.glb")
    bpy.ops.export_scene.gltf(filepath=out, use_selection=True, export_format="GLB", export_yup=True)
    print("glb", os.path.getsize(out))
