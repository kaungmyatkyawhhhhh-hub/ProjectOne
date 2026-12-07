# North Star stand v5 VFX pieces + floating board (7 Dec, owner liked Gym League set 2; sheet: v5/sheet_vfx.png).
# Low-poly flat-shaded meshes, 1 unit = 1 stud, Z up, faces -Y. Each piece is centred on its own pivot.
#   SWIRL  flat 4-arm spiral disc r 2.2 (gold arms, white core star), coin-thin; client spins it
#   BOLT   zigzag lightning prism 4 tall (pale gold); client flashes it now and then (not with Reduced Motion)
#   SHARD  6-sided crystal 1.6 long, gold + light facets; client bobs/spins
#   SPARK  small puffy 4-point star; client pool rises + fades
#   RING   flat floor ring r 2.3-2.6 with 8 small stars (gold neon); client pulses
#   BOARD  floating square board 3.6: outer gold neon frame, red neon line, Christmas rainbow edge
#          (red/gold/green/white runs), navy screen (SurfaceGui Front); client turns it by yaw + bobs
import bpy, bmesh, math, os, random
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__)); random.seed(11)
bpy.ops.wm.read_factory_settings(use_empty=True)
COL = {"navy": "#14203A", "gold": "#FFC83D", "red": "#E03A3A", "green": "#2BD45A", "white": "#FFF6DC", "pale": "#FFF0B0", "neon": "#FFD86A"}
PARTS = {}
def add(name, colour, verts, faces):
    p = PARTS.setdefault(name, [colour, [], []]); o = len(p[1])
    p[1] += [Vector(v) for v in verts]; p[2] += [tuple(i + o for i in f) for f in faces]
def slab_xz(name, colour, poly, y0, y1, off):
    """prism of a convex/simple polygon in the XZ plane, from y0 to y1"""
    n = len(poly); ox, oz = off
    vs = [(ox + x, y0, oz + z) for x, z in poly] + [(ox + x, y1, oz + z) for x, z in poly]
    fs = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)]
    add(name, colour, vs, fs)
def star_pts(R, r, k=4, rot=0.0):
    return [((R if i % 2 == 0 else r) * math.cos(rot + math.pi * i / k), (R if i % 2 == 0 else r) * math.sin(rot + math.pi * i / k)) for i in range(2 * k)]
def puffy_star(name, colour, c, R, r, depth, k=4, rot=0.0):
    pts = star_pts(R, r, k, rot); n = len(pts)
    vs = [Vector((c[0] + x, c[1], c[2] + z)) for x, z in pts] + [Vector((c[0], c[1] - depth, c[2])), Vector((c[0], c[1] + depth, c[2]))]
    fs = [(n, (i + 1) % n, i) for i in range(n)] + [(n + 1, i, (i + 1) % n) for i in range(n)]
    add(name, colour, vs, fs)

# ---------------- SWIRL (pivot centre, disc in XZ, faces -Y)
SX = 0.0
for arm in range(4):
    a0 = arm * math.pi / 2; seg = 9; L = []
    for s in range(seg + 1):
        t = s / seg; r = 0.4 + 1.8 * t; a = a0 + 2.3 * t; w = 0.95 * (1 - t) ** 0.8 + 0.06
        c = Vector((math.cos(a) * r, math.sin(a) * r)); tang = Vector((-math.sin(a) * r * 2.3 + math.cos(a) * 1.8, math.cos(a) * r * 2.3 + math.sin(a) * 1.8)).normalized()
        nrm = Vector((tang.y, -tang.x))
        L.append((c + nrm * w / 2, c - nrm * w / 2))
    vs = []
    for y in (-0.03, 0.03):
        for p, q in L: vs += [(SX + p.x, y, p.y), (SX + q.x, y, q.y)]
    m = 2 * (seg + 1); fs = []
    for s in range(seg):
        i = 2 * s
        fs += [(i, i + 2, i + 3, i + 1), (m + i, m + i + 1, m + i + 3, m + i + 2), (i, m + i, m + i + 2, i + 2), (i + 1, i + 3, m + i + 3, m + i + 1)]
    fs += [(0, 1, m + 1, m), (2 * seg, m + 2 * seg, m + 2 * seg + 1, 2 * seg + 1)]
    add("SwirlArms", "gold", vs, fs)
puffy_star("SwirlCore", "white", (SX, 0, 0), 0.85, 0.28, 0.14, k=4, rot=math.pi / 4)

# ---------------- BOLT (pivot centre, in XZ, 4 tall)
BX = 8.0
from mathutils.geometry import tessellate_polygon
def flat_poly(name, colour, poly, y0, y1, ox):
    tris = tessellate_polygon([[Vector((x, z, 0)) for x, z in poly]]); n = len(poly)
    vs = [(ox + x, y0, z) for x, z in poly] + [(ox + x, y1, z) for x, z in poly]
    fs = [tuple(t) for t in tris] + [tuple(n + i for i in reversed(t)) for t in tris] + [(i, n + i, n + (i + 1) % n, (i + 1) % n) for i in range(n)]
    add(name, colour, vs, fs)
BOLT = [(-0.15, 2.0), (0.75, 2.0), (0.2, 0.45), (0.7, 0.45), (-0.55, -2.0), (-0.1, -0.15), (-0.55, -0.15)]
CORE = [(0.05, 1.8), (0.48, 1.8), (-0.02, 0.28), (0.38, 0.28), (-0.38, -1.4), (-0.22, -0.32), (-0.38, -0.32)]
flat_poly("BoltEdge", "gold", BOLT, -0.06, 0.06, BX)
flat_poly("BoltCore", "white", CORE, -0.08, 0.08, BX)
# ---------------- SHARD (pivot centre, long axis Z)
HX = 12.0; Rr, h0, h1 = 0.3, 0.7, 0.6
ring_lo = [Vector((HX + math.cos(2 * math.pi * i / 6) * Rr, math.sin(2 * math.pi * i / 6) * Rr, -h0)) for i in range(6)]
ring_hi = [Vector((HX + math.cos(2 * math.pi * i / 6) * Rr * 0.92, math.sin(2 * math.pi * i / 6) * Rr * 0.92, h0)) for i in range(6)]
top, bot = Vector((HX, 0, h0 + h1)), Vector((HX, 0, -h0 - 0.6))
for i in range(6):
    j = (i + 1) % 6; c = "ShardGold" if i % 2 == 0 else "ShardLight"; col = "gold" if i % 2 == 0 else "white"
    add(c, col, [ring_lo[i], ring_lo[j], ring_hi[j], ring_hi[i]], [(0, 1, 2, 3)])
    add(c, col, [ring_hi[i], ring_hi[j], top], [(0, 1, 2)])
    add(c, col, [ring_lo[j], ring_lo[i], bot], [(0, 1, 2)])

# ---------------- SPARK (pivot centre)
puffy_star("Spark", "white", (16.0, 0, 0), 0.28, 0.08, 0.07)

# ---------------- RING (pivot centre, flat in XY)
RX, r0, r1, sg = 22.0, 2.3, 2.6, 24
vs = []
for z in (0, 0.05):
    for i in range(sg):
        a = 2 * math.pi * i / sg
        vs += [(RX + math.cos(a) * r1, math.sin(a) * r1, z), (RX + math.cos(a) * r0, math.sin(a) * r0, z)]
fs = []; m = 2 * sg
for i in range(sg):
    a, b = 2 * i, 2 * ((i + 1) % sg)
    fs += [(a, a + 1, b + 1, b), (m + a, m + b, m + b + 1, m + a + 1), (a, b, m + b, m + a), (a + 1, m + a + 1, m + b + 1, b + 1)]
add("RingBand", "neon", vs, fs)
for i in range(8):
    a = 2 * math.pi * i / 8; c = (RX + math.cos(a) * 2.45, math.sin(a) * 2.45)
    pts = star_pts(0.42, 0.13, 4, a)
    n = len(pts)
    vs = [(c[0] + x, c[1] + y, 0.03) for x, y in pts] + [(c[0] + x, c[1] + y, 0.09) for x, y in pts] + [(c[0], c[1], 0.16)]
    fs = [(2 * n, n + i2, n + (i2 + 1) % n) for i2 in range(n)] + [tuple(range(n - 1, -1, -1))] + [(i2, (i2 + 1) % n, n + (i2 + 1) % n, n + i2) for i2 in range(n)]
    add("RingStars", "gold", vs, fs)

# ---------------- BOARD (pivot centre of the screen, faces -Y)
BOX = 30.0; S = 3.6
def ring(name, colour, o, i, y0, y1):
    """square ring in XZ: outer half-size o, inner half-size i"""
    oo = [(-o, -o), (o, -o), (o, o), (-o, o)]; ii = [(-i, -i), (i, -i), (i, i), (-i, i)]
    vs = [(BOX + x, y0, z) for x, z in oo] + [(BOX + x, y1, z) for x, z in oo] + [(BOX + x, y0, z) for x, z in ii] + [(BOX + x, y1, z) for x, z in ii]
    fs = []
    for k in range(4):
        j = (k + 1) % 4
        fs += [(k, j, 8 + j, 8 + k), (4 + j, 4 + k, 12 + k, 12 + j), (k, 4 + k, 4 + j, j), (8 + j, 12 + j, 12 + k, 8 + k)]
    add(name, colour, vs, fs)
h = S / 2
def octring(name, colour, o, i, ch, y0, y1):
    oo = [(-o + ch, -o), (o - ch, -o), (o, -o + ch), (o, o - ch), (o - ch, o), (-o + ch, o), (-o, o - ch), (-o, -o + ch)]
    ii = [(-i, -i), (i, -i), (i, -i), (i, i), (i, i), (-i, i), (-i, i), (-i, -i)]
    n = 8; vs = [(BOX + x, y0, z) for x, z in oo] + [(BOX + x, y1, z) for x, z in oo] + [(BOX + x, y0, z) for x, z in ii] + [(BOX + x, y1, z) for x, z in ii]
    fs = []
    for k in range(n):
        j = (k + 1) % n
        fs += [(k, j, 2 * n + j, 2 * n + k), (n + j, n + k, 3 * n + k, 3 * n + j), (k, n + k, n + j, j), (2 * n + j, 3 * n + j, 3 * n + k, 2 * n + k)]
    add(name, colour, vs, fs)
octring("FrameOuter", "neon", h, h - 0.3, 0.45, -0.2, 0.2)
ring("FrameRed", "red", h - 0.3, h - 0.42, -0.16, 0.16)
# rainbow edge: 12 runs (3 per side) in red / gold / green / white, a flat band h-0.42 .. h-0.56
e0, e1 = h - 0.42, h - 0.56; cyc = [("FrameRbRed", "red"), ("FrameRbGold", "gold"), ("FrameRbGreen", "green"), ("FrameRbWhite", "white")]
corners_o = [(-e0, -e0), (e0, -e0), (e0, e0), (-e0, e0)]; corners_i = [(-e1, -e1), (e1, -e1), (e1, e1), (-e1, e1)]
run = 0
for k in range(4):
    j = (k + 1) % 4
    for t in range(3):
        u0, u1 = t / 3, (t + 1) / 3
        lerp = lambda a, b, u: (a[0] + (b[0] - a[0]) * u, a[1] + (b[1] - a[1]) * u)
        po0, po1 = lerp(corners_o[k], corners_o[j], u0), lerp(corners_o[k], corners_o[j], u1)
        pi0, pi1 = lerp(corners_i[k], corners_i[j], u0), lerp(corners_i[k], corners_i[j], u1)
        nm, col = cyc[run % 4]; run += 1
        q = [po0, po1, pi1, pi0]
        vs = [(BOX + x, -0.13, z) for x, z in q] + [(BOX + x, 0.13, z) for x, z in q]
        add(nm, col, vs, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)])
sq = [(-e1, -e1), (e1, -e1), (e1, e1), (-e1, e1)]
slab_xz("BoardScreen", "navy", sq, -0.08, 0.1, (BOX, 0))           # screen face y -0.08 (SurfaceGui Front, inset behind the bands)

# ---------------- objects, group, re-centre, export
GROUP = {"Swirl": ["SwirlArms", "SwirlCore"], "Bolt": ["BoltEdge", "BoltCore"], "Shard": ["ShardGold", "ShardLight"], "Spark": ["Spark"],
         "Ring": ["RingBand", "RingStars"], "Board": ["FrameOuter", "FrameRed", "FrameRbRed", "FrameRbGold", "FrameRbGreen", "FrameRbWhite", "BoardScreen"]}
SHIFT = {"Swirl": Vector((-SX, 0, 0)), "Bolt": Vector((-BX, 0, 0)), "Shard": Vector((-HX, 0, 0)), "Spark": Vector((-16, 0, 0)),
         "Ring": Vector((-RX, 0, 0)), "Board": Vector((-BOX, 0, 0))}
def hexrgb(hh): hh = hh.lstrip("#"); return tuple(int(hh[i:i + 2], 16) / 255 for i in (0, 2, 4)) + (1,)
objs = {}; tot = 0
for g, names in GROUP.items():
    for nm in names:
        colour, V, F = PARTS[nm]
        me = bpy.data.meshes.new(nm); me.from_pydata([tuple(v + SHIFT[g]) for v in V], [], F); me.validate()
        b = bmesh.new(); b.from_mesh(me); bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-5); bmesh.ops.triangulate(b, faces=b.faces)
        bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(me); b.free()
        for p in me.polygons: p.use_smooth = False
        mt = bpy.data.materials.get(colour) or bpy.data.materials.new(colour); mt.use_nodes = True
        bs = next(n for n in mt.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); bs.inputs["Base Color"].default_value = hexrgb(COL[colour])
        try: bs.inputs["Emission"].default_value = hexrgb(COL[colour]); bs.inputs["Emission Strength"].default_value = 0.6
        except Exception: pass
        me.materials.append(mt)
        ob = bpy.data.objects.new(g + "_" + nm, me); bpy.context.scene.collection.objects.link(ob); objs[ob.name] = ob; tot += len(me.polygons)
        print("PART", ob.name, colour, len(me.polygons), [round(x, 2) for x in ob.dimensions])
print("TOTAL", tot)
sc = bpy.context.scene
offs = {"Swirl": (0, 0, 3), "Bolt": (5, 0, 3), "Shard": (7.5, 0, 3), "Spark": (9.5, 0, 3), "Ring": (0, 0, -1), "Board": (8, 0, -1)}
for ob in objs.values(): ob.location = offs[ob.name.split("_")[0]]
cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam; cam.data.lens = 30
cam.location = (5, -20, 6); cam.rotation_euler = (math.radians(78), 0, math.radians(0))
Lt = bpy.data.objects.new("L", bpy.data.lights.new("L", "SUN")); sc.collection.objects.link(Lt); Lt.rotation_euler = (0.9, 0.2, 0.4); Lt.data.energy = 3
wd = bpy.data.worlds.new("w"); sc.world = wd; wd.use_nodes = True; wd.node_tree.nodes["Background"].inputs[0].default_value = (0.08, 0.09, 0.14, 1)
sc.render.resolution_x, sc.render.resolution_y = 1400, 800
try: sc.render.engine = "BLENDER_EEVEE"
except TypeError: pass
sc.render.filepath = os.path.join(HERE, "look_vfx.png"); bpy.ops.render.render(write_still=True)
for ob in objs.values(): ob.location = (0, 0, 0)
bpy.ops.object.select_all(action="DESELECT")
for ob in objs.values(): ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "NorthStarVFX_v5.glb"), use_selection=True, export_format="GLB", export_yup=True, export_materials="NONE")
print("glb", os.path.getsize(os.path.join(HERE, "NorthStarVFX_v5.glb")))
