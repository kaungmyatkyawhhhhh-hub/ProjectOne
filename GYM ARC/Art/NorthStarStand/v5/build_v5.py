# North Star stand v5 add-ons (7 Dec, owner bar = Gym League's limited stand; sheet: v5/sheet_v5.png, ChatGPT).
# Low-poly toon pieces, 1 Blender unit = 1 stud, Z up, front = -Y. Each piece is built around its own pivot
# (bottom-centre) and exported in one glb; the install places them by code (layout table in README v5).
#   DAIS      elongated octagon 11 x 8 x 0.4: navy top, gold rim, gold neon strip on the sides (proud, no z-fight),
#             red corner caps
#   ART BOARD square 2.8 frame on two legs (screen bottom ~2.3 up): gold frame, red inner line, navy screen
#             (SurfaceGui face), pine sprigs + berries on the top corners. Built once; placed twice.
#   BUY PAD   low slanted console 2.4 x 1.4, back 1.2 / front 0.7: gold body, navy slanted screen, green glow rim
#   HALO      vertical ring r 2.5 (gold neon) with 8 four-point stars
import bpy, bmesh, math, os, random
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__)); random.seed(5)
bpy.ops.wm.read_factory_settings(use_empty=True)
COL = {"navy": "#14203A", "gold": "#FFC83D", "red": "#C8102E", "green": "#1E6B3A", "neon": "#FFD86A", "glowgreen": "#39FF6A", "snow": "#F4FBFF"}
PARTS = {}
def add(name, colour, verts, faces):
    p = PARTS.setdefault(name, [colour, [], []]); o = len(p[1])
    p[1] += [Vector(v) for v in verts]; p[2] += [tuple(i + o for i in f) for f in faces]
def prism(name, colour, outline, z0, z1, offset=(0, 0, 0)):
    """vertical prism of a convex outline (x, y) from z0 to z1"""
    ox, oy, oz = offset; n = len(outline)
    vs = [(x + ox, y + oy, z0 + oz) for x, y in outline] + [(x + ox, y + oy, z1 + oz) for x, y in outline]
    fs = [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))] + [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
    add(name, colour, vs, fs)
def box(name, colour, c, s, rot=None):
    hx, hy, hz = s[0] / 2, s[1] / 2, s[2] / 2
    vs = [Vector((x, y, z)) for x in (-hx, hx) for y in (-hy, hy) for z in (-hz, hz)]
    if rot: vs = [rot @ v for v in vs]
    vs = [v + Vector(c) for v in vs]
    fs = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    add(name, colour, vs, fs)
def octo(w, d, ch):
    a, b = w / 2, d / 2
    return [(-a + ch, -b), (a - ch, -b), (a, -b + ch), (a, b - ch), (a - ch, b), (-a + ch, b), (-a, b - ch), (-a, -b + ch)]
def grow(pts, g):
    out = []
    n = len(pts)
    for i in range(n):
        p = Vector((*pts[i], 0)); q = Vector((*pts[(i + 1) % n], 0)); r = Vector((*pts[i - 1], 0))
        e1 = (q - p).normalized(); e0 = (p - r).normalized()
        n0 = Vector((e0.y, -e0.x, 0)); n1 = Vector((e1.y, -e1.x, 0)); m = (n0 + n1).normalized()
        out.append(tuple((p + m * g / max(m.dot(n0), 0.3)).xy))
    return out
def leaf(c, yaw, pitch, L, W):
    d = Vector((math.cos(yaw) * math.cos(pitch), math.sin(yaw) * math.cos(pitch), math.sin(pitch)))
    side = d.cross(Vector((0, 0, 1))); side = side.normalized() if side.length > 1e-4 else Vector((1, 0, 0))
    up = side.cross(d).normalized()
    a, b, t = c, c + d * L, c + d * L * 0.45
    vs = [a, t + side * W / 2 + up * 0.03, b, t - side * W / 2 + up * 0.03, t - up * 0.04]
    add("Pine", "green", vs, [(0, 1, 2), (0, 2, 3), (0, 4, 1), (1, 4, 2), (2, 4, 3), (3, 4, 0)])
def berry(c, r):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=r)
    add("Berries", "red", [v.co + c for v in bm.verts], [tuple(v.index for v in f.verts) for f in bm.faces]); bm.free()
def star4(name, colour, c, R, r, depth, axis):
    """4-point star facing along axis ('y' = in the XZ plane)"""
    pts = []
    for i in range(8):
        a = math.pi / 2 * (i // 2) + (math.pi / 4 if i % 2 else 0)
        rr = R if i % 2 == 0 else r
        pts.append((math.cos(a) * rr, math.sin(a) * rr))
    vs = [Vector((c[0] + x, c[1] - depth / 2, c[2] + z)) for x, z in pts] + [Vector((c[0] + x, c[1] + depth / 2, c[2] + z)) for x, z in pts]
    vs += [Vector((c[0], c[1] - depth, c[2])), Vector((c[0], c[1] + depth, c[2]))]
    fs = [(16, (i + 1) % 8, i) for i in range(8)] + [(17, 8 + i, 8 + (i + 1) % 8) for i in range(8)] + [(i, (i + 1) % 8, 8 + (i + 1) % 8, 8 + i) for i in range(8)]
    add(name, colour, vs, fs)

# ---------------- DAIS (pivot: floor centre)
out = octo(11, 8, 1.7)
prism("DaisBody", "navy", out, 0, 0.3)
prism("DaisRim", "gold", grow(out, 0.04), 0.3, 0.4)
top_in = grow(out, -0.12)
prism("DaisTop", "navy", top_in, 0.4, 0.42)                     # the walking top (sits on the rim's top face, 0.02 proud)
for i in range(8):                                               # neon strip along each side face, 0.03 proud of the body
    p, q = Vector((*out[i], 0)), Vector((*out[(i + 1) % 8], 0)); e = q - p; L = e.length
    nrm = Vector((e.y, -e.x, 0)).normalized()
    rot = Matrix.Rotation(math.atan2(e.y, e.x), 3, "Z")
    box("DaisNeon", "neon", (p + e / 2 + nrm * 0.03) + Vector((0, 0, 0.15)), (L - 0.9, 0.05, 0.1), rot)
for x, y in out:                                                 # red corner caps (wrap each corner, a bit proud)
    box("DaisCaps", "red", (x * 0.99, y * 0.99, 0.21), (0.5, 0.5, 0.44), Matrix.Rotation(math.atan2(y, x) + math.pi / 4, 3, "Z"))

# ---------------- ART BOARD (pivot: floor centre under the board; screen faces -Y)
OX = 20.0                                                        # built off to the side in Blender, re-centred at export
W, H, FW, D = 2.8, 2.8, 0.28, 0.3
zb = 2.2; zc = zb + H / 2
outer = [(-W / 2, zb), (W / 2, zb), (W / 2, zb + H), (-W / 2, zb + H)]
def ring_xz(name, colour, o, i, y0, y1):
    n = len(o); vs = []
    for y in (y0, y1):
        vs += [(OX + x, y, z) for x, z in o]
    for y in (y0, y1):
        vs += [(OX + x, y, z) for x, z in i]
    fs = []
    for k in range(n):
        j = (k + 1) % n
        fs += [(k, j, n + j, n + k), (2 * n + j, 2 * n + k, 3 * n + k, 3 * n + j), (k, 2 * n + k, 2 * n + j, j), (n + j, 3 * n + j, 3 * n + k, n + k)]
    add(name, colour, vs, fs)
def rect(cx, cz, w, h): return [(cx - w / 2, cz - h / 2), (cx + w / 2, cz - h / 2), (cx + w / 2, cz + h / 2), (cx - w / 2, cz + h / 2)]
ring_xz("ArtFrame", "gold", rect(0, zc, W, H), rect(0, zc, W - 2 * FW, H - 2 * FW), -D / 2, D / 2)
ring_xz("ArtRedLine", "red", rect(0, zc, W - 2 * FW, H - 2 * FW), rect(0, zc, W - 2 * FW - 0.16, H - 2 * FW - 0.16), -D / 2 + 0.06, D / 2 - 0.04)
sw = W - 2 * FW - 0.16
box("ArtScreen", "navy", (OX, 0.02, zc), (sw, D - 0.12, sw))      # screen face at y -0.10 (SurfaceGui Front)
for sx in (-0.8, 0.8):
    box("ArtLegs", "gold", (OX + sx, 0.04, zb / 2), (0.2, 0.2, zb + 0.02))
    box("ArtLegs", "gold", (OX + sx, 0.04, 0.05), (0.42, 0.42, 0.1))  # foot
for sx in (-1, 1):
    c = Vector((OX + sx * (W / 2 - 0.15), -0.12, zb + H - 0.1))
    for yaw, pitch in [(math.pi / 2 + sx * 1.2, 0.5), (math.pi / 2 + sx * 0.4, 0.9), (math.pi / 2 - sx * 0.5, 0.35), (-math.pi / 2 + sx * 0.3, 0.6)]:
        leaf(c, yaw + random.uniform(-0.15, 0.15) + math.pi, pitch, 0.8, 0.3)
    for o in [(-0.1, 0.0), (0.1, 0.05), (0.0, -0.12)]:
        berry(c + Vector((o[0] * 1.4, -0.16, o[1] * 1.4)), 0.12)

# ---------------- BUY PAD (pivot: floor centre; the slanted screen faces -Y and up)
BX = -20.0
bw, bd, hb, hf = 2.4, 1.4, 1.2, 0.7
prof = [(-bd / 2, 0), (bd / 2, 0), (bd / 2, hb), (-bd / 2, hf)]   # (y, z) side profile, front at -y
vs = [(BX + x, y, z) for x in (-bw / 2, bw / 2) for y, z in prof]
add("BuyBody", "gold", vs, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)])
# slanted screen + green rim: inset quads lifted 0.03 / 0.05 along the slope normal
sl = Vector((0, bd, hb - hf)).normalized(); nrm = Vector((0, -(hb - hf), bd)).normalized()
def slope_quad(name, colour, inx, iny, lift, thick):
    a = Vector((BX, -bd / 2, hf)); L = math.hypot(bd, hb - hf)
    pts = []
    for sx, sy in ((-1, 0), (1, 0), (1, 1), (-1, 1)):
        u = iny + (L - 2 * iny) * sy
        pts.append(a + Vector((sx * (bw / 2 - inx), 0, 0)) + sl * u)
    vs = [p + nrm * 0.005 for p in pts] + [p + nrm * (lift + thick) for p in pts]
    add(name, colour, vs, [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)])
slope_quad("BuyGlow", "glowgreen", 0.12, 0.1, 0.0, 0.04)
slope_quad("BuyScreen", "navy", 0.24, 0.22, 0.04, 0.03)        # SurfaceGui face: its top (normal = slope normal)
star4("BuyStar", "gold", (BX, -bd / 2 - 0.04, hf * 0.5), 0.32, 0.1, 0.08, "y")

# ---------------- HALO (pivot: ring centre; ring in the XZ plane, faces -Y)
HX, R, tube, seg = 40.0, 2.5, 0.09, 24
bm = bmesh.new()
rings = []
for i in range(seg):
    a = 2 * math.pi * i / seg
    cen = Vector((HX + math.cos(a) * R, 0, math.sin(a) * R)); rad = Vector((math.cos(a), 0, math.sin(a)))
    rings.append([cen + rad * math.cos(t) * tube + Vector((0, 1, 0)) * math.sin(t) * tube for t in (0, math.pi / 2, math.pi, 1.5 * math.pi)])
vs = [v for r in rings for v in r]; fs = []
for i in range(seg):
    j = (i + 1) % seg
    for k in range(4): fs.append((i * 4 + k, j * 4 + k, j * 4 + (k + 1) % 4, i * 4 + (k + 1) % 4))
add("HaloRing", "neon", vs, fs); bm.free()
for i in range(8):
    a = 2 * math.pi * i / 8 + math.pi / 2
    star4("HaloStars", "gold", (HX + math.cos(a) * R, 0, math.sin(a) * R), 0.38 if i % 2 == 0 else 0.26, 0.09, 0.1, "y")

# ---------------- build objects, group per piece, re-centre, export
GROUP = {"Dais": ["DaisBody", "DaisRim", "DaisTop", "DaisNeon", "DaisCaps"], "ArtBoard": ["ArtFrame", "ArtRedLine", "ArtScreen", "ArtLegs", "Pine", "Berries"],
         "BuyPad": ["BuyBody", "BuyGlow", "BuyScreen", "BuyStar"], "Halo": ["HaloRing", "HaloStars"]}
SHIFT = {"ArtBoard": Vector((-OX, 0, 0)), "BuyPad": Vector((-BX, 0, 0)), "Halo": Vector((-HX, 0, 0)), "Dais": Vector()}
def hexrgb(h): h = h.lstrip("#"); return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)) + (1,)
objs = {}; tot = 0
for g, names in GROUP.items():
    for nm in names:
        colour, V, F = PARTS[nm]
        me = bpy.data.meshes.new(nm); me.from_pydata([tuple(v + SHIFT[g]) for v in V], [], F); me.validate()
        b = bmesh.new(); b.from_mesh(me); bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-5); bmesh.ops.triangulate(b, faces=b.faces)
        bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(me); b.free()
        for p in me.polygons: p.use_smooth = False
        m = bpy.data.materials.get(colour) or bpy.data.materials.new(colour); m.use_nodes = True
        next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = hexrgb(COL[colour])
        me.materials.append(m)
        ob = bpy.data.objects.new(g + "_" + nm, me); bpy.context.scene.collection.objects.link(ob); objs[ob.name] = ob; tot += len(me.polygons)
        print("PART", ob.name, colour, len(me.polygons), [round(x, 2) for x in ob.dimensions])
print("TOTAL", tot)
# look render: each piece side by side in a 3/4 view
sc = bpy.context.scene
offs = {"Dais": Vector((0, 0, 0)), "ArtBoard": Vector((7.5, 0, 0)), "BuyPad": Vector((0, -6, 0)), "Halo": Vector((-8, 0, 0))}
for ob in objs.values(): ob.location = offs[ob.name.split("_")[0]]
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 26
cam.location = (8, -22, 9); cam.rotation_euler = (math.radians(68), 0, math.radians(18))
L = bpy.data.objects.new("L", bpy.data.lights.new("L", "SUN")); sc.collection.objects.link(L); L.rotation_euler = (0.8, 0.2, 0.6); L.data.energy = 4
w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; w.node_tree.nodes["Background"].inputs[0].default_value = (0.5, 0.45, 0.45, 1)
sc.render.resolution_x, sc.render.resolution_y = 1400, 800
try: sc.render.engine = "BLENDER_EEVEE"
except TypeError: pass
sc.render.filepath = os.path.join(HERE, "look_v5.png"); bpy.ops.render.render(write_still=True)
for ob in objs.values(): ob.location = (0, 0, 0)
bpy.ops.object.select_all(action="DESELECT")
for ob in objs.values(): ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "NorthStarStand_v5.glb"), use_selection=True, export_format="GLB", export_yup=True, export_materials="NONE")
print("glb", os.path.getsize(os.path.join(HERE, "NorthStarStand_v5.glb")))
