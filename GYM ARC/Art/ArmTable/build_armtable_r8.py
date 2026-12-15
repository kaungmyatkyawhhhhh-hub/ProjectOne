# GYM ARC arm wrestling hall table + stool (15 Dec 2026). Sheet: sheet_gemini.png, spec: build_spec.json (Gemini).
# Sheet wins over spec: the V-braces sit on the LONG sides (front view), not the ends.
# Table-local Roblox coords: floor y=0, top surface y=3.2, players across X (stools at x=+-2.2), pegs at the Z ends.
# Blender (x, y, z) = local (x, -z, y). Stool built at the origin (one mesh, placed twice in Studio).
# Mesh keys -> MeshParts: Top, Trim, Accent, Pad, Piping, Stitch, Frame, Steel, Rubber, Plate | Stool_Seat, Stool_Piping, Stool_Stitch, Stool_Frame, Stool_Steel, Stool_Rubber
# Number text and table numbers are SurfaceGui in Studio (no mesh text: it shards at low mesh quality).
import bpy, bmesh, math, os
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob, do_unlink=True)
sc = bpy.context.scene
PAL = {"Welt": "#E8541A", "Grip": "#1A1B1D", "Bolt": "#7A828E", "Badge": "#16181C", "Top": "#141415", "Trim": "#0B0B0C", "Accent": "#FF5A12", "Pad": "#202123", "Piping": "#3A3C40", "Stitch": "#6E7177",
       "Frame": "#18191B", "Steel": "#5A5D62", "Rubber": "#0D0E0F", "Plate": "#A0A4AB", "Seat": "#1F2022",
       "Mat": "#1B1C1E", "MatEdge": "#FF5A12", "Shade": "#141416", "Glow": "#FFE2B8", "LampSteel": "#3A3C40", "RailPost": "#18191B", "RailBar": "#5A5D62"}
BMS = {}; PRE = "T"; OX = 0.0

def bmk(key):
    k = PRE + "_" + key
    if k not in BMS: BMS[k] = bmesh.new()
    return BMS[k]

def B(p): return Vector((p[0] + OX, -p[2], p[1]))

def hull(key, pts):
    bm = bmk(key); vs = [bm.verts.new(B(p)) for p in pts]
    res = bmesh.ops.convex_hull(bm, input=vs)
    bmesh.ops.delete(bm, geom=[v for v in res["geom_interior"] if isinstance(v, bmesh.types.BMVert)], context="VERTS")

def cbox_pts(hx, hy, hz, c):
    """r5: ROUNDED bevel (3 segments, smooth-shaded by the 38 deg split) so every edge catches a highlight;
    the r1-r4 single 45 deg chamfer split flat and read as 'harsh 90 degree Roblox primitives' (blind reviews)."""
    c = min(c, hx * 0.45, hy * 0.45, hz * 0.45); pts = []
    A = [0, math.pi / 4, math.pi / 2]
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1):
                for a in A:
                    for b in A:
                        d = (math.cos(a) * math.cos(b), math.sin(a), math.cos(a) * math.sin(b))
                        pts.append((sx * (hx - c + c * d[0]), sy * (hy - c + c * d[1]), sz * (hz - c + c * d[2])))
    return pts

def xf(pts, center, rot=Matrix.Identity(3)):
    c = Vector(center); return [c + rot @ Vector(p) for p in pts]

def box(key, center, size, c=0.02, rot=Matrix.Identity(3)):
    hull(key, xf(cbox_pts(size[0] / 2, size[1] / 2, size[2] / 2, c), center, rot))

def frame_of(d):
    d = d.normalized(); up = Vector((0, 1, 0)) if abs(d.y) < 0.9 else Vector((1, 0, 0))
    x = up.cross(d).normalized(); y = d.cross(x)
    return Matrix((x, y, d)).transposed()

def tube(key, a, b, w, c=0.02, h=None):
    a, b = Vector(a), Vector(b); d = b - a
    box(key, (a + b) / 2, (w, h or w, d.length), c, frame_of(d))

def cyl(key, a, b, r, n=16):
    a, b = Vector(a), Vector(b); R = frame_of(b - a); pts = []
    for e in (a, b):
        for k in range(n):
            t = 2 * math.pi * k / n; pts.append(e + R @ Vector((r * math.cos(t), r * math.sin(t), 0)))
    hull(key, pts)

def rrect(hw, hl, r, n=4):
    r = max(0.001, min(r, hw * 0.95, hl * 0.95)); out = []
    for cx, cz, a0 in ((hw - r, hl - r, 0), (-(hw - r), hl - r, 90), (-(hw - r), -(hl - r), 180), (hw - r, -(hl - r), 270)):
        for k in range(n + 1):
            t = math.radians(a0 + 90 * k / n); out.append((cx + r * math.cos(t), cz + r * math.sin(t)))
    return out

def loop_tube(key, path, yv, rp, m=6, close=True):
    """small round tube along a closed xz path at height yv (piping welts, rings)"""
    bm = bmk(key); n = len(path); rings = []
    for i, (x, z) in enumerate(path):
        x0, z0 = path[i - 1]; x1, z1 = path[(i + 1) % n]; tx, tz = x1 - x0, z1 - z0; L = math.hypot(tx, tz) or 1; nx, nz = tz / L, -tx / L
        rings.append([bm.verts.new(B((x + nx * rp * math.cos(2 * math.pi * k / m), yv + rp * math.sin(2 * math.pi * k / m), z + nz * rp * math.cos(2 * math.pi * k / m)))) for k in range(m)])
    for i in range(n if close else n - 1):
        A, C = rings[i], rings[(i + 1) % n]
        for k in range(m): bm.faces.new((A[k], A[(k + 1) % m], C[(k + 1) % m], C[k]))

def ribbon(key, path, yv, w=0.012):
    loop_tube(key, path, yv, max(w, 0.008), 4)       # closed thin welt (no one-sided strips)

def cushion(key, cx, cz, hw, hl, y0, t, r, crown=0.03):
    """stitched vinyl pad: rounded, crowned body + piping welt + top stitch (pad sits on y0, thickness t)"""
    rings = [(y0, 0.02), (y0 + 0.02, 0.0), (y0 + t * 0.62, 0.0), (y0 + t * 0.78, 0.01), (y0 + t * 0.9, 0.03), (y0 + t - crown * 0.5, 0.06), (y0 + t, 0.12)]
    pts = []
    for (y, ins) in rings:
        for (x, z) in rrect(hw - ins, hl - ins, max(0.02, r - ins), 4): pts.append((cx + x, y, cz + z))
    hull(key, pts)
    loop_tube("Piping", [(cx + x, cz + z) for (x, z) in rrect(hw + 0.002, hl + 0.002, r, 6)], y0 + t * 0.78, 0.009, 6)
    ribbon("Stitch", [(cx + x, cz + z) for (x, z) in rrect(hw - 0.07, hl - 0.07, max(0.02, r - 0.06), 3)], y0 + t - crown * 0.4 + 0.003, 0.006)

def lathe(key, prof, n=24, cx=0.0, cz=0.0):
    bm = bmk(key); rings = []
    for (r, y) in prof:
        rings.append([bm.verts.new(B((cx + r * math.cos(2 * math.pi * k / n), y, cz + r * math.sin(2 * math.pi * k / n)))) for k in range(n)] if r > 1e-4 else [bm.verts.new(B((cx, y, cz)))])
    for i in range(len(rings) - 1):
        A, C = rings[i], rings[i + 1]
        if len(A) == 1: [bm.faces.new((A[0], C[(k + 1) % n], C[k])) for k in range(n)]
        elif len(C) == 1: [bm.faces.new((A[k], A[(k + 1) % n], C[0])) for k in range(n)]
        else: [bm.faces.new((A[k], A[(k + 1) % n], C[(k + 1) % n], C[k])) for k in range(n)]

# ============================================================ TABLE (sheet-measured: 86.25 px/stud, floor y417, top surface y141)
PRE, OX = "T", 0.0
W, L = 2.6, 3.9; TOPY = 3.2; TT = 0.2      # r3: compact real-table proportions (r2 2.96 x 5.14 read as a desk slab)
hull("Trim", [(x, y, z) for (y, o) in ((TOPY - TT, 0.0), (TOPY - TT + 0.02, 0.02), (TOPY - 0.03, 0.02), (TOPY - 0.004, 0.0)) for (x, z) in rrect(W / 2 + o, L / 2 + o, 0.12 + o, 5)])
hull("Top", [(x, y, z) for y in (TOPY - 0.05, TOPY + 0.006) for (x, z) in rrect(W / 2 - 0.06, L / 2 - 0.06, 0.08, 5)])
loop_tube("Accent", rrect(W / 2 + 0.021, L / 2 + 0.021, 0.14, 5), TOPY - 0.1, 0.014, 6)      # slim orange inlay in the dark edge lip (a ring, never a hull)
# elbow pads (low, 0.83 square, diagonal) + hand pads (tall 0.46, across X, beside the pegs)
EP = ((-0.66, -0.52), (0.66, 0.52)); HZ = 1.28
for (cx, cz) in EP: cushion("Pad", cx, cz, 0.36, 0.36, TOPY + 0.06, 0.16, 0.16, crown=0.05)
for sz in (-1, 1): cushion("Pad", 0.0, sz * HZ, 0.55, 0.14, TOPY + 0.06, 0.27, 0.12, crown=0.05)
for (cx, cz, hw, hl) in ((EP[0][0], EP[0][1], 0.39, 0.39), (EP[1][0], EP[1][1], 0.39, 0.39), (0, -HZ, 0.59, 0.18), (0, HZ, 0.59, 0.18)):
    hull("Mount", [(cx + x, y, cz + z) for (y, o) in ((TOPY - 0.004, 0.0), (TOPY + 0.045, 0.0), (TOPY + 0.062, 0.018)) for (x, z) in rrect(hw + 0.03 - o, hl + 0.03 - o, 0.14, 5)])   # gunmetal base plate, chamfered
    for (bx, bz) in ((hw - 0.005, hl - 0.005), (-(hw - 0.005), hl - 0.005), (hw - 0.005, -(hl - 0.005)), (-(hw - 0.005), -(hl - 0.005))):
        if hw > 0.3 or abs(bz) > 0.1: cyl("Bolt", (cx + bx, TOPY + 0.055, cz + bz), (cx + bx, TOPY + 0.078, cz + bz), 0.026, 6)      # hex fasteners
# grip pegs at the Z ends: flange + bolts + shaft + grip rings + domed cap (dia 0.16, 0.65 tall)
for s in (-1, 1):
    z = s * 1.7
    lathe("Mount", [(0, TOPY - 0.004), (0.17, TOPY - 0.004), (0.17, TOPY + 0.02), (0.15, TOPY + 0.032), (0, TOPY + 0.032)], 28, cz=z)
    for a in range(4):
        t = math.pi / 4 + a * math.pi / 2; cyl("Bolt", (0.125 * math.cos(t), TOPY + 0.025, z + 0.125 * math.sin(t)), (0.125 * math.cos(t), TOPY + 0.05, z + 0.125 * math.sin(t)), 0.022, 6)
    T0 = TOPY + 0.03
    lathe("Mount", [(0, T0), (0.1, T0), (0.1, T0 + 0.03), (0.082, T0 + 0.07), (0.076, T0 + 0.12), (0.076, T0 + 0.135), (0, T0 + 0.135)], 24, cz=z)          # flared lower collar
    lathe("Grip", [(0, T0 + 0.15)] + [((0.086 if k % 2 == 0 else 0.08) - 0.014 * math.sin(math.pi * k / 20), T0 + 0.15 + k * 0.0175) for k in range(21)] + [(0, T0 + 0.5)], 24, cz=z)    # knurled ridges
    lathe("Mount", [(0, T0 + 0.135), (0.088, T0 + 0.135), (0.09, T0 + 0.142), (0.088, T0 + 0.15), (0, T0 + 0.15)], 24, cz=z)
    lathe("Mount", [(0, T0 + 0.5), (0.088, T0 + 0.5), (0.09, T0 + 0.507), (0.088, T0 + 0.514), (0, T0 + 0.514)], 24, cz=z)
    lathe("Mount", [(0, T0 + 0.514), (0.074, T0 + 0.514), (0.074, T0 + 0.535), (0, T0 + 0.535)], 24, cz=z)   # contoured rubber grip
    lathe("Mount", [(0, T0 + 0.535), (0.074, T0 + 0.535), (0.1, T0 + 0.56), (0.105, T0 + 0.6), (0.09, T0 + 0.63), (0.05, T0 + 0.655), (0, T0 + 0.66)], 24, cz=z)                 # flared domed cap
box("Steel", (0, TOPY - 0.004, 0), (W - 0.3, 0.02, 0.03), 0.006)                       # centre line
# apron 2.69 .. underside of top
AY0, AY1 = 2.69, TOPY - TT
LX, LZ, LW = W / 2 - 0.25, L / 2 - 0.27, 0.27        # r6: 0.36 legs read "squat scaffolding" (blind r5)
for sx in (-1, 1): box("Frame", (sx * (W / 2 - 0.12), (AY0 + AY1) / 2, 0), (0.1, AY1 - AY0, L - 0.3), 0.015)
for sz in (-1, 1): box("Frame", (0, (AY0 + AY1) / 2, sz * (L / 2 - 0.12)), (W - 0.3, AY1 - AY0, 0.1), 0.015)
# number plates on the long-side aprons (sheet front view; text = SurfaceGui in Studio)
for sx in (-1, 1):
    x = sx * (W / 2 - 0.07 + 0.008)
    box("Plate", (x + sx * 0.012, (AY0 + AY1) / 2, 0), (0.035, 0.27, 0.62), 0.012)                    # brushed bezel
    box("Badge", (x + sx * 0.022, (AY0 + AY1) / 2, 0), (0.03, 0.2, 0.52), 0.008)                      # dark badge (text = SurfaceGui)
# legs: 0.34 square tubes, collar under the apron, levelling foot (narrower, 0.14 tall)
for sx in (-1, 1):
    for sz in (-1, 1):
        x, z = sx * LX, sz * LZ
        box("Frame", (x, (0.14 + AY1) / 2, z), (LW, AY1 - 0.14, LW), 0.045)
        box("Frame", (x, AY0 - 0.03, z), (LW + 0.04, 0.05, LW + 0.04), 0.012)
        box("Frame", (x, 0.17, z), (LW + 0.03, 0.06, LW + 0.03), 0.012)
        cyl("Steel", (x, 0.1, z), (x, 0.14, z), 0.05, 8)
        cyl("Rubber", (x, 0.0, z), (x, 0.1, z), 0.13, 16)
# long sides: foot rail (y 0.65) + V braces from the leg tops down to the rail near the centre
RY = 0.65
for sx in (-1, 1):
    x = sx * LX
    tube("Frame", (x, RY, -LZ + LW / 2), (x, RY, LZ - LW / 2), 0.11, 0.02)
    for sz in (-1, 1): tube("Frame", (x, RY + 0.08, sz * 0.3), (x, AY0 - 0.02, sz * (LZ - LW / 2 + 0.02)), 0.15, 0.02, h=0.1)
    for sz in (-1, 1):
        for (gy, gz) in ((RY + 0.1, sz * 0.3), (AY0 - 0.2, sz * (LZ - LW / 2 - 0.12))):       # gusset plates + 2 bolts each
            box("Frame", (x + sx * 0.06, gy, gz), (0.03, 0.28, 0.36), 0.01)
            for dz in (-0.11, 0.11): cyl("Bolt", (x + sx * 0.07, gy, gz + dz), (x + sx * 0.1, gy, gz + dz), 0.024, 6)
# short ends: low rail across X + centre post (apron to rail), as the sheet's side view
for sz in (-1, 1):
    z = sz * LZ
    tube("Frame", (-LX + LW / 2, RY, z), (LX - LW / 2, RY, z), 0.11, 0.02)
    tube("Frame", (0, RY + 0.07, z), (0, AY0, z), 0.12, 0.02)
# bolts on the apron corners
for sx in (-1, 1):
    for sz in (-1, 1):
        for dy in (0.07, -0.07): cyl("Bolt", (sx * (W / 2 - 0.065), (AY0 + AY1) / 2 + dy, sz * (L / 2 - 0.45)), (sx * (W / 2 - 0.035), (AY0 + AY1) / 2 + dy, sz * (L / 2 - 0.45)), 0.022, 6)

# ============================================================ HALL KIT: floor mat (per table), pendant lamp, crowd rail segment
PRE, OX = "M", 0.0
hull("Mat", [(x, y, z) for (y, o) in ((0.0, 0.0), (0.07, 0.06), (0.1, 0.12)) for (x, z) in rrect(3.25 - o, 2.95 - o, 0.3, 4)])
loop_tube("MatEdge", rrect(3.05, 2.75, 0.24, 5), 0.1, 0.02, 6)          # narrow stripe inset on the mat top (r3: broad band read as cheap neon)
# ============================================================ STOOL (origin, seat top y=1.8)
PRE, OX = "S", 0.0
# stool from the sheet (scaled to seat top 1.8): seat r 0.5 x 0.37 thick, post r 0.08, foot ring r 0.46 at y 0.71, domed base r 0.5
lathe("Seat", [(0, 1.875), (0.18, 1.88), (0.34, 1.895), (0.44, 1.9), (0.5, 1.885), (0.535, 1.845), (0.55, 1.77), (0.548, 1.62), (0.53, 1.54), (0.48, 1.5), (0, 1.5)], 40)   # r6: thicker, dished top
circ = [(0.538 * math.cos(2 * math.pi * k / 28), 0.505 * math.sin(2 * math.pi * k / 28)) for k in range(28)]
loop_tube("Welt", [(1.025 * x, 1.025 * z) for (x, z) in circ], 1.83, 0.009, 6)
ribbon("Stitch", [(0.42 * math.cos(2 * math.pi * k / 28), 0.42 * math.sin(2 * math.pi * k / 28)) for k in range(28)], 1.9015, 0.006)
lathe("Frame", [(0, 1.51), (0.38, 1.51), (0.34, 1.47), (0.1, 1.45), (0, 1.45)], 20)
lathe("Steel", [(0, 1.46), (0.1, 1.46), (0.1, 1.38), (0.075, 1.36), (0.075, 0.9), (0.105, 0.88), (0.105, 0.3), (0, 0.3)], 20)   # gas-lift post
ring = [(0.43 * math.cos(2 * math.pi * k / 24), 0.43 * math.sin(2 * math.pi * k / 24)) for k in range(24)]
loop_tube("Steel", ring, 0.71, 0.05, 6)
lathe("Steel", [(0, 0.77), (0.16, 0.77), (0.17, 0.74), (0.17, 0.68), (0.16, 0.65), (0, 0.65)], 20)
for a in range(4):
    t = math.pi / 4 + a * math.pi / 2; tube("Steel", (0.11 * math.cos(t), 0.71, 0.11 * math.sin(t)), (0.41 * math.cos(t), 0.71, 0.41 * math.sin(t)), 0.075, 0.015, h=0.06)
lathe("Frame", [(0, 0.36), (0.13, 0.36), (0.15, 0.3), (0.15, 0.2), (0.12, 0.17), (0, 0.17)], 24)          # 5-star hub
for a in range(5):
    t = 2 * math.pi * a / 5 + math.pi / 2; c, sn = math.cos(t), math.sin(t)
    tube("Frame", (0.1 * c, 0.28, 0.1 * sn), (0.52 * c, 0.12, 0.52 * sn), 0.13, 0.03, h=0.1)                       # star leg
    lathe("Rubber", [(0, 0.09), (0.07, 0.09), (0.085, 0.06), (0.085, 0.0), (0, 0.0)], 14, cx=0.52 * c, cz=0.52 * sn)   # foot pad
lathe("Steel", [(0, 0.34), (0.11, 0.34), (0.11, 0.28), (0, 0.28)], 16)        # post base collar

# ============================================================ LAMP (origin = shade rim centre) + RAIL segment (4 long, along X)
PRE = "L"
lathe("Shade", [(0, 0.62), (0.12, 0.62), (0.12, 0.56), (0.35, 0.5), (0.75, 0.3), (0.92, 0.02), (0.9, 0.0), (0.86, 0.02), (0.68, 0.26), (0.3, 0.42), (0.1, 0.46), (0, 0.46)], 32)
lathe("Glow", [(0, 0.06), (0.84, 0.06), (0.84, 0.03), (0, 0.03)], 32)
lathe("LampSteel", [(0, 0.62), (0.035, 0.62), (0.035, 6.92), (0, 6.92)], 8)
lathe("LampSteel", [(0, 6.92), (0.15, 6.92), (0.15, 7.0), (0, 7.0)], 16)
PRE = "R"
for x in (-2.0, 2.0):
    lathe_x = x
    lathe("RailPost", [(0.0, 0.0), (0.2, 0.0), (0.2, 0.05), (0.07, 0.08), (0.06, 1.15), (0.09, 1.2), (0, 1.22)], 16, cx=x)
cyl("RailBar", (-2.0, 1.15, 0), (2.0, 1.15, 0), 0.06, 12)
cyl("RailBar", (-2.0, 0.6, 0), (2.0, 0.6, 0), 0.035, 10)

# KitRef markers
PRE = "Ref"
for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    bpy.ops.mesh.primitive_cube_add(size=0.3, location=(x, -30, 0.15)); bpy.context.active_object.name = nm

STOOL_X = 6.0   # stool mesh sits beside the table in the file (moved back to origin in Studio by its own pivot)
mats = {}; tris = {}
for k, bm in BMS.items():
    if len(bm.verts) == 0: continue
    key = k.split("_", 1)[1]
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.edges.ensure_lookup_table()
    sharp = [e for e in bm.edges if len(e.link_faces) == 2 and e.calc_face_angle(0) > math.radians(50)]
    bmesh.ops.split_edges(bm, edges=sharp)          # crisp box edges, smooth round parts (Gemini r1: faceted pegs/stools)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    off = {"S": (STOOL_X, 0, 0), "M": (0, 0, 0), "L": (14, 0, 0), "R": (20, 0, 0)}.get(k.split("_")[0])
    if off: bmesh.ops.translate(bm, verts=bm.verts, vec=Vector(off))
    nm = {"S": "Stool_", "M": "Mat_", "L": "Lamp_", "R": "Rail_"}.get(k.split("_")[0], "") + key
    me = bpy.data.meshes.new(nm); bm.to_mesh(me); bm.free()
    uv = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        n = poly.normal; ax = max(range(3), key=lambda i: abs(n[i]))
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            a, b = [(co.y, co.z), (co.x, co.z), (co.x, co.y)][ax]; uv.data[li].uv = (a, b)
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(nm, me); sc.collection.objects.link(ob)
    if key not in mats:
        mt = bpy.data.materials.new("AT_" + key); mt.use_nodes = True; h = PAL.get(key, "#808080")
        rgba = tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
        bs = next(n for n in mt.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); bs.inputs["Base Color"].default_value = rgba; mt.diffuse_color = rgba; mats[key] = mt
    me.materials.append(mats[key]); tris[nm] = len(me.polygons)
print("tris", tris); [print(p, sum(v for k, v in tris.items() if (k.startswith(p) if p else "_" not in k))) for p in ("", "Stool_", "Mat_", "Lamp_", "Rail_")]
# ============================================================ r7: baked colour + AO atlases (one per group)
# Why: 7 blind reviews (4.5-5.5) kept calling the props "flat"; tiled 1024 maps drew at a low mip as camo, so bake the
# LOW-frequency shading (contact AO, cavity darkening) into one atlas per group: survives low mips, 3 texture packs total.
# Colours = the r7 in-Studio look (gemini_paintover_r6.png target). Lamp/Rail keep box UVs and plain materials.
BAKECOL = {"Top": "#1E1F22", "Trim": "#202226", "Accent": "#A86A1A", "Pad": "#1D1E21", "Piping": "#0B0C0D", "Stitch": "#4A4C52",
           "Frame": "#34373D", "Steel": "#5A5E66", "Rubber": "#101112", "Plate": "#30333A", "Badge": "#0E0F11", "Mount": "#2A2C31",
           "Grip": "#26282C", "Bolt": "#4E535B", "Welt": "#0B0C0D", "Seat": "#1D1E21", "Mat": "#1A1B1E", "MatEdge": "#8A5E1C"}
STOOLCOL = {"Steel": "#24262A", "Frame": "#26292E"}
def lin(h): return tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
if os.environ.get("ATBAKE") == "1":
    sc.render.engine = "CYCLES"; sc.cycles.samples = 24; sc.cycles.device = "CPU"
    w = bpy.data.worlds.new("W"); w.use_nodes = True; sc.world = w
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND"); bg.inputs[0].default_value = (1, 1, 1, 1); bg.inputs[1].default_value = 1.0
    groups = {"table": [o for o in sc.objects if "_" not in o.name and not o.name.startswith("KitRef")],
              "stool": [o for o in sc.objects if o.name.startswith("Stool_")], "mat": [o for o in sc.objects if o.name.startswith("Mat_")]}
    for gname, objs in groups.items():
        res = 2048 if gname == "table" else 1024
        bpy.ops.object.select_all(action="DESELECT")
        for o in objs: o.select_set(True)
        bpy.context.view_layer.objects.active = objs[0]
        bpy.ops.object.mode_set(mode="EDIT"); bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0.003, scale_to_bounds=False)
        bpy.ops.object.mode_set(mode="OBJECT")
        img = bpy.data.images.new("atlas_" + gname, res, res); img.colorspace_settings.name = "sRGB"
        keep = {}
        for o in objs:
            key = o.name.split("_", 1)[1] if gname != "table" else o.name
            col = (STOOLCOL.get(key) if gname == "stool" else None) or BAKECOL.get(key, "#303030")
            mt = bpy.data.materials.new("B_" + o.name); mt.use_nodes = True
            bs = next(n for n in mt.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); bs.inputs["Base Color"].default_value = lin(col)
            tn = mt.node_tree.nodes.new("ShaderNodeTexImage"); tn.image = img; mt.node_tree.nodes.active = tn
            keep[o.name] = list(o.data.materials); o.data.materials.clear(); o.data.materials.append(mt)
        bpy.ops.object.bake(type="DIFFUSE", pass_filter={"DIRECT", "INDIRECT", "COLOR"}, margin=6, use_clear=True)
        img.filepath_raw = os.path.join(HERE, "tex", "atlas_" + gname + ".png"); img.file_format = "PNG"; img.save()
        for o in objs:
            o.data.materials.clear()
            for m in keep[o.name]: o.data.materials.append(m)
        print("baked", gname, len(objs))
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "ArmTable.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "ArmTable.glb")))
