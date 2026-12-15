# GYM ARC benches (15 Dec 2026): FlatBench (+uprights), InclineBench (+uprights), CrunchBench.
# Fitted to the live part layout (machine-local coords, measured in Studio). Sheet: sheet_chatgpt.png.
# Kept live in Studio (scripted / animated, not modelled here): Bar, Plate*, Load, SpotPoints.
# Blender (x, y, z) = machine-local (x, -z, y). Variants side by side: Flat x 0, Incline x 40, Crunch x 80.
# Materials: Frame, Pad, Piping, Stitch, Board, Rubber, Steel, Chrome, Plastic (UHMW liners, caps, knobs), Hole, Label.
import bpy, bmesh, math, os
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob, do_unlink=True)
sc = bpy.context.scene
PAL = {"Frame": "#45484D", "Pad": "#2A2B2E", "Piping": "#C9CCD0", "Stitch": "#D2D4D8", "Board": "#1A1B1D", "Rubber": "#1E2023",
       "Steel": "#8A9098", "Chrome": "#C4C8CE", "Plastic": "#121314", "Hole": "#0B0C0E", "Label": "#9EA3AA"}
BMS = {}
OX = 0.0          # current variant x offset (blender)
VAR = "Flat"

def bmk(key):
    k = VAR + "_" + key
    if k not in BMS: BMS[k] = bmesh.new()
    return BMS[k]

def B(p):          # machine-local Vector/tuple -> blender
    return Vector((p[0] + OX, -p[2], p[1]))

def hull(key, pts):
    bm = bmk(key); vs = [bm.verts.new(B(p)) for p in pts]
    res = bmesh.ops.convex_hull(bm, input=vs)
    bmesh.ops.delete(bm, geom=[v for v in res["geom_interior"] if isinstance(v, bmesh.types.BMVert)], context="VERTS")

def cbox_pts(hx, hy, hz, c):
    c = min(c, hx * 0.45, hy * 0.45, hz * 0.45); pts = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1):
                pts += [(sx * hx, sy * (hy - c), sz * (hz - c)), (sx * (hx - c), sy * hy, sz * (hz - c)), (sx * (hx - c), sy * (hy - c), sz * hz)]
    return pts

def xf(pts, center, rot=Matrix.Identity(3)):
    c = Vector(center); return [c + rot @ Vector(p) for p in pts]

def box(key, center, size, c=0.03, rot=Matrix.Identity(3)):
    hull(key, xf(cbox_pts(size[0] / 2, size[1] / 2, size[2] / 2, c), center, rot))

def frame_of(d):
    d = d.normalized(); up = Vector((0, 1, 0)) if abs(d.y) < 0.9 else Vector((1, 0, 0))
    x = up.cross(d).normalized(); y = d.cross(x)
    return Matrix((x, y, d)).transposed()

def tube(key, a, b, w, c=0.035, h=None):
    a, b = Vector(a), Vector(b); d = b - a
    box(key, (a + b) / 2, (w, h or w, d.length), c, frame_of(d))

def cyl(key, a, b, r, n=12):
    a, b = Vector(a), Vector(b); R = frame_of(b - a); pts = []
    for e in (a, b):
        for k in range(n):
            t = 2 * math.pi * k / n; pts.append(e + R @ Vector((r * math.cos(t), r * math.sin(t), 0)))
    hull(key, pts)

def hexbolt(a, normal, r=0.045):   # washer + hex head on a surface point, pointing along normal
    a, n = Vector(a), Vector(normal).normalized()
    cyl("Steel", a, a + n * 0.012, r * 1.4, 12); cyl("Steel", a + n * 0.012, a + n * 0.045, r, 6)

def rrect(hw, hl, r, n=5):
    r = max(0.001, min(r, hw * 0.95, hl * 0.95)); out = []
    for cx, cz, a0 in ((hw - r, hl - r, 0), (-(hw - r), hl - r, 90), (-(hw - r), -(hl - r), 180), (hw - r, -(hl - r), 270)):
        for k in range(n + 1):
            t = math.radians(a0 + 90 * k / n); out.append((cx + r * math.cos(t), cz + r * math.sin(t)))
    return out

def rotx(deg):
    a = math.radians(deg); return Matrix(((1, 0, 0), (0, math.cos(a), -math.sin(a)), (0, math.sin(a), math.cos(a))))

def pad(center, size, ang=0.0):
    """stitched vinyl pad: crowned rounded body + piping welt + double top stitch + side seam stitch + board under it"""
    w, t0, l = size; t = t0 * 0.78; hw, hl = w / 2, l / 2; R = rotx(ang); C = Vector(center) + rotx(ang) @ Vector((0, (t0 - t) / 2, 0))
    def P(x, y, z): return C + R @ Vector((x, y, z))
    rings = [(-t / 2, 0.035, 0.2), (-t / 2 + 0.035, 0.0, 0.22), (t / 2 - 0.1, 0.0, 0.22), (t / 2 - 0.055, 0.012, 0.21), (t / 2 - 0.025, 0.04, 0.19), (t / 2, 0.085, 0.15)]
    hull("Pad", [P(x, y, z) for (y, ins, r) in rings for (x, z) in rrect(hw - ins, hl - ins, r)])
    # piping welt round the top edge
    path = rrect(hw + 0.005, hl + 0.005, 0.22, 7); n = len(path); m = 8; rp = 0.03; yv = t / 2 - 0.06
    bm = bmk("Piping"); rings_v = []
    for i, (x, z) in enumerate(path):
        x0, z0 = path[i - 1]; x1, z1 = path[(i + 1) % n]; tx, tz = x1 - x0, z1 - z0; L = math.hypot(tx, tz); nx, nz = tz / L, -tx / L
        ring = []
        for k in range(m):
            a = 2 * math.pi * k / m; o = rp * math.cos(a); u = rp * math.sin(a)
            ring.append(bm.verts.new(B(P(x + nx * o, yv + u, z + nz * o))))
        rings_v.append(ring)
    for i in range(n):
        A, Bv = rings_v[i], rings_v[(i + 1) % n]
        for k in range(m): bm.faces.new((A[k], A[(k + 1) % m], Bv[(k + 1) % m], Bv[k]))
    # stitch lines: two on top, one on the side seam
    def ribbon(pathpts, ymk, outward=False):
        bm = bmk("Stitch"); vs = []
        for i, (x, z) in enumerate(pathpts):
            x0, z0 = pathpts[i - 1]; x1, z1 = pathpts[(i + 1) % len(pathpts)]; tx, tz = x1 - x0, z1 - z0; L = math.hypot(tx, tz); nx, nz = tz / L, -tx / L
            if outward: vs.append((bm.verts.new(B(P(x + nx * 0.004, ymk - 0.008, z + nz * 0.004))), bm.verts.new(B(P(x + nx * 0.004, ymk + 0.008, z + nz * 0.004)))))
            else: vs.append((bm.verts.new(B(P(x - nx * 0.008, ymk, z - nz * 0.008))), bm.verts.new(B(P(x + nx * 0.008, ymk, z + nz * 0.008)))))
        for i in range(len(vs)):
            a, b = vs[i], vs[(i + 1) % len(vs)]; bm.faces.new((a[0], a[1], b[1], b[0]))
    ribbon(rrect(hw - 0.16, hl - 0.16, 0.1, 4), t / 2 + 0.004)
    ribbon(rrect(hw - 0.21, hl - 0.21, 0.04, 4), t / 2 + 0.004)
    ribbon(rrect(hw + 0.001, hl + 0.001, 0.22, 7), -t / 2 + 0.1, outward=True)
    # board under the pad
    box("Board", P(0, -t / 2 - 0.06, 0), (w - 0.12, 0.12, l - 0.12), 0.03, R)
    for zz in (-hl * 0.6, 0, hl * 0.6):          # T-nut bolts under the board
        for xx in (-0.25, 0.25): hexbolt(P(xx, -t / 2 - 0.12, zz), R @ Vector((0, -1, 0)), 0.025)

def post(x, z, h, holes_from=2.0, holes_to=4.5, face=1):
    """3x3 upright: tube, black cap, hole ladder (both faces), foot + plate + bolts, gussets, weld bead"""
    tube("Frame", (x, 0.08, z), (x, h, z), 0.36, 0.04)
    box("Plastic", (x, h + 0.035, z), (0.4, 0.07, 0.4), 0.025)
    y = holes_from
    while y <= holes_to + 1e-6:
        for s in (-1, 1): cyl("Hole", (x, y, z + s * 0.181), (x, y, z + s * 0.17), 0.048, 10)
        y += 0.25
    box("Frame", (x, 0.1, z), (0.6, 0.2, 1.8), 0.04)                                  # foot
    box("Frame", (x, 0.04, z), (0.72, 0.08, 0.72), 0.02)                              # base plate
    for dx in (-0.26, 0.26):
        for dz in (-0.26, 0.26): hexbolt((x + dx, 0.08, z + dz), (0, 1, 0), 0.035)
    for dz in (-0.75, 0.75): box("Rubber", (x, 0.015, z + dz), (0.64, 0.03, 0.26), 0.01)
    for s in (-1, 1):                                                                 # gussets foot->post (front/back)
        hull("Frame", [(x + dx, 0.2, z + s * 0.18) for dx in (-0.03, 0.03)] + [(x + dx, 0.2, z + s * 0.62) for dx in (-0.03, 0.03)] + [(x + dx, 0.72, z + s * 0.18) for dx in (-0.03, 0.03)])
    box("Frame", (x, 0.215, z), (0.42, 0.03, 0.42), 0.012)                            # weld bead ring (reads as fillet)
    # pop-pin on the outer face (pin + pull knob)
    sx = 1 if x > 0 else -1
    cyl("Steel", (x + sx * 0.18, 3.9, z), (x + sx * 0.3, 3.9, z), 0.03, 8)
    cyl("Plastic", (x + sx * 0.3, 3.9, z), (x + sx * 0.38, 3.9, z), 0.06, 12)

def jhook(x, z_post, y_bar, z_bar):
    """J-hook: back plate on the post's bench-facing face, cup under the bar, front lip, UHMW liner"""
    zf = z_post + 0.18; yb = y_bar - 0.11 - 0.04          # cup floor top
    box("Steel", (x, y_bar - 0.05, zf + 0.015), (0.34, 0.5, 0.03), 0.01)
    zl = z_bar + 0.16
    box("Steel", (x, yb - 0.02, (zf + zl) / 2), (0.34, 0.04, zl - zf), 0.01)
    box("Steel", (x, yb + 0.1, zl), (0.34, 0.28, 0.04), 0.012)
    box("Plastic", (x, yb + 0.02, (zf + zl) / 2), (0.3, 0.04, zl - zf - 0.04), 0.01)
    hexbolt((x, y_bar + 0.12, zf + 0.03), (0, 0, 1), 0.03)

def horn(x0, x1, y, z):
    cyl("Chrome", (x0, y, z), (x1, y, z), 0.11, 16)
    s = 1 if x1 > x0 else -1
    cyl("Steel", (x0 + s * 0.06, y, z), (x0 + s * 0.14, y, z), 0.18, 16)
    cyl("Plastic", (x1, y, z), (x1 + s * 0.02, y, z), 0.12, 16)

def leg_assembly(z, y_top, width=0.36, rubber_feet_x=None):
    tube("Frame", (0, 0.18, z), (0, y_top, z), width if width < 0.6 else 0.36, 0.035)
    if rubber_feet_x:
        tube("Frame", (-rubber_feet_x - 0.1, 0.1, z), (rubber_feet_x + 0.1, 0.1, z), 0.2, 0.03, h=0.4)
        for fx in (-rubber_feet_x, rubber_feet_x):
            box("Rubber", (fx, 0.0 + 0.015, z), (0.3, 0.03, 0.3), 0.01)
        for sx in (-1, 1): box("Plastic", (sx * (rubber_feet_x + 0.115), 0.1, z), (0.03, 0.18, 0.38), 0.01)   # end caps
    for s in (-1, 1):   # gussets leg->foot crossbar
        hull("Frame", [(s * dx, 0.2, z + dz) for dx in (0.18,) for dz in (-0.03, 0.03)] + [(s * 0.55, 0.2, z + dz) for dz in (-0.03, 0.03)] + [(s * 0.18, 0.55, z + dz) for dz in (-0.03, 0.03)])

def badge(center, normal_z=1):
    c = Vector(center); box("Label", c, (0.46, 0.16, 0.02), 0.006)
    for dx in (-0.19, 0.19): cyl("Steel", c + Vector((dx, 0, 0.01 * normal_z)), c + Vector((dx, 0, 0.02 * normal_z)), 0.015, 6)

# =========================================================== FLAT
VAR, OX = "Flat", 0.0
pad((0, 1.60, 0.25), (1.5, 0.4, 6.4))
box("Frame", (0, 1.25, 0.25), (0.9, 0.2, 6.1), 0.03)                                  # pad base channel
for zz in (-1.4, 2.9):
    leg_assembly(zz, 1.16, rubber_feet_x=0.7 if zz > 0 else None)
    for s in (-1, 1): hexbolt((s * 0.3, 1.15, zz), (0, -1, 0), 0.035)
tube("Frame", (0, 0.1, -2.12), (0, 0.1, 3.1), 0.36, 0.035, h=0.2)                     # floor rail
box("Frame", (0, 0.1, -1.4), (0.8, 0.2, 0.5), 0.03)                                   # back leg floor saddle
for zz in (-1.4, 2.9):
    for s in (-1, 1): hull("Frame", [(s * 0.18, 0.2, zz + dz) for dz in (-0.03, 0.03)] + [(s * 0.4, 0.2, zz + dz) for dz in (-0.03, 0.03)] + [(s * 0.18, 0.42, zz + dz) for dz in (-0.03, 0.03)])
tube("Frame", (-1.9, 0.32, -2.3), (1.9, 0.32, -2.3), 0.35, 0.035, h=0.25)               # crossbar
for x in (-1.9, 1.9):
    post(x, -2.3, 4.9, 1.5, 4.5); jhook(x, -2.3, 4.40, -2.05)
    sx = 1 if x > 0 else -1                                                            # spotter step: bracket + tread
    box("Frame", (x + sx * 0.48, 0.84, -2.6), (0.9, 0.06, 0.7), 0.02)
    box("Rubber", (x + sx * 0.48, 0.885, -2.6), (0.86, 0.03, 0.66), 0.01)
    for i in range(-3, 4): box("Rubber", (x + sx * 0.48 + i * 0.11, 0.905, -2.6), (0.04, 0.02, 0.6), 0.005)
    tube("Frame", (x + sx * 0.18, 0.84, -2.6), (x + sx * 0.18, 0.4, -2.3), 0.1, 0.02)
horn(1.9, 3.3, 0.70, -2.3); horn(1.9, 2.75, 2.14, -2.3)
badge((0, 0.62, 3.09))

# =========================================================== INCLINE
VAR, OX = "Incline", 40.0
pad((0, 2.75, -1.21), (1.5, 0.4, 4.2), 30)
pad((0, 1.90, 0.90), (1.5, 0.4, 1.8))
R30 = rotx(30)
box("Frame", Vector((0, 2.75, -1.21)) + R30 @ Vector((0, -0.35, 0)), (0.9, 0.2, 3.9), 0.03, R30)   # back pad base
box("Frame", (0, 1.55, 0.9), (0.9, 0.2, 1.6), 0.03)                                    # seat base
tube("Frame", (0, 0.18, -1.4), (0, 2.15, -1.4), 0.4, 0.04)                             # back post
a = Vector((0, 1.30, -0.30)); d = R30 @ Vector((0, 0, 1.1)); tube("Frame", a - d, a + d, 0.3, 0.035)   # brace
for sx in (-1, 1):                                                                     # adjustment ladder plates with holes
    box("Frame", a + Vector((sx * 0.17, 0.06, 0)), (0.03, 0.26, 2.0), 0.01, R30)
    for i in range(-3, 4):
        hp = a + Vector((sx * 0.186, 0.1, 0)) + R30 @ Vector((0, 0, i * 0.26))
        cyl("Hole", hp, hp + Vector((sx * 0.006, 0, 0)), 0.045, 10)
cyl("Steel", (0.2, 1.05, 0.9), (0.34, 1.05, 0.9), 0.03, 8); cyl("Plastic", (0.34, 1.05, 0.9), (0.42, 1.05, 0.9), 0.065, 12)       # seat pop-pin
cyl("Steel", a + Vector((0.18, 0.1, 0.26)), a + Vector((0.32, 0.1, 0.26)), 0.03, 8); cyl("Plastic", a + Vector((0.32, 0.1, 0.26)), a + Vector((0.4, 0.1, 0.26)), 0.065, 12)
tube("Frame", (0, 0.18, 0.9), (0, 1.45, 0.9), 0.4, 0.04)                               # seat post
tube("Frame", (0, 0.1, -2.7), (0, 0.1, 2.3), 0.36, 0.035, h=0.2)                       # floor rail
tube("Frame", (-0.8, 0.1, 2.1), (0.8, 0.1, 2.1), 0.4, 0.03, h=0.2)                      # front foot
for fx in (-0.7, 0.7): box("Rubber", (fx, 0.015, 2.1), (0.3, 0.03, 0.3), 0.01)
for sx in (-1, 1): box("Plastic", (sx * 0.815, 0.1, 2.1), (0.03, 0.18, 0.38), 0.01)
tube("Frame", (0, 0.18, 2.0), (0, 0.75, 2.0), 0.25, 0.03)                              # roller post
cyl("Pad", (-0.7, 0.75, 2.0), (0.7, 0.75, 2.0), 0.19, 20)                             # foot roller
for sx in (-1, 1): cyl("Plastic", (sx * 0.7, 0.75, 2.0), (sx * 0.73, 0.75, 2.0), 0.12, 16)
for zz in (-1.4, 0.9):
    for s in (-1, 1): hull("Frame", [(s * 0.2, 0.2, zz + dz) for dz in (-0.03, 0.03)] + [(s * 0.45, 0.2, zz + dz) for dz in (-0.03, 0.03)] + [(s * 0.2, 0.5, zz + dz) for dz in (-0.03, 0.03)])
tube("Frame", (-1.9, 0.32, -2.0), (1.9, 0.32, -2.0), 0.35, 0.035, h=0.25)
tube("Frame", (-2.075, 6.3, -2.0), (2.075, 6.3, -2.0), 0.35, 0.035, h=0.25)             # top bar
for x in (-1.9, 1.9):
    post(x, -2.0, 6.2, 2.0, 5.0); jhook(x, -2.0, 5.10, -1.75)
    for s in (-1, 1): hull("Frame", [(x + s * 0.18, 6.17, -2.0 + dz) for dz in (-0.03, 0.03)] + [(x + s * 0.45, 6.17, -2.0 + dz) for dz in (-0.03, 0.03)] + [(x + s * 0.18, 5.9, -2.0 + dz) for dz in (-0.03, 0.03)])
horn(-1.9, -2.56, 1.15, -2.0)
badge((0, 0.62, -0.18 + 1.1))

# =========================================================== CRUNCH
VAR, OX = "Crunch", 80.0
pad((0, 1.60, 0.25), (1.5, 0.4, 6.4))
box("Frame", (0, 1.25, 0.25), (0.9, 0.2, 6.1), 0.03)
for zz in (-2.5, 3.0):    # A-frame legs: two raked tubes into a wide floor foot
    for s in (-1, 1): tube("Frame", (s * 0.12, 1.15, zz), (s * 0.6, 0.18, zz), 0.3, 0.035)
    tube("Frame", (-0.8, 0.1, zz), (0.8, 0.1, zz), 0.4, 0.03, h=0.2)
    for fx in (-0.65, 0.65): box("Rubber", (fx, 0.015, zz), (0.3, 0.03, 0.36), 0.01)
    for sx in (-1, 1): box("Plastic", (sx * 0.815, 0.1, zz), (0.03, 0.18, 0.38), 0.01)
    box("Frame", (0, 1.12, zz), (0.5, 0.1, 0.4), 0.02)
    for s in (-1, 1): hexbolt((s * 0.17, 1.15, zz + 0.12), (0, -1, 0), 0.03)
tube("Frame", (0, 1.2, 3.0), (0, 2.8, 3.0), 0.3, 0.035)                                # roller arm
tube("Frame", (0, 2.05, 3.0), (0, 2.05, 3.25), 0.2, 0.03)
for (yy, zz) in ((2.55, 3.0), (2.05, 3.25)):
    cyl("Pad", (-0.8, yy, zz), (0.8, yy, zz), 0.21, 20)
    for sx in (-1, 1): cyl("Plastic", (sx * 0.8, yy, zz), (sx * 0.83, yy, zz), 0.13, 16)
    cyl("Steel", (-0.84, yy, zz), (0.84, yy, zz), 0.03, 8)
tube("Frame", (0, 0.1, -2.5), (0, 0.1, 3.0), 0.36, 0.035, h=0.2)                       # floor rail
tube("Frame", (0.18, 0.1, 1.2), (1.8, 0.1, 1.2), 0.3, 0.03, h=0.2)                      # cross tube to the plate stand
for s in (-1, 1): hull("Frame", [(1.8 + dx, 0.2, 1.2 + s * 0.15) for dx in (-0.03, 0.03)] + [(1.8 + dx, 0.2, 1.2 + s * 0.45) for dx in (-0.03, 0.03)] + [(1.8 + dx, 0.55, 1.2 + s * 0.15) for dx in (-0.03, 0.03)])
tube("Frame", (1.8, 0.0, 1.2), (1.8, 0.62, 1.2), 0.3, 0.03)                            # plate stand
box("Frame", (1.8, 0.04, 1.2), (0.7, 0.08, 0.7), 0.02)
for dx in (-0.26, 0.26):
    for dz in (-0.26, 0.26): hexbolt((1.8 + dx, 0.08, 1.2 + dz), (0, 1, 0), 0.03)
badge((0, 0.75, 3.15 + 0.0))

# KitRef markers
VAR, OX = "Ref", 0.0
for nm, x in (("KitRef", 0), ("KitRefX", 100)):
    bpy.ops.mesh.primitive_cube_add(size=0.3, location=(x, -30, 0.15)); bpy.context.active_object.name = nm

mats = {}; tris = {}
for k, bm in BMS.items():
    if bm.verts.__len__() == 0: continue
    key = k.split("_", 1)[1]
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    me = bpy.data.meshes.new(k); bm.to_mesh(me); bm.free()
    uv = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        n = poly.normal; ax = max(range(3), key=lambda i: abs(n[i]))
        for li in poly.loop_indices:
            co = me.vertices[me.loops[li].vertex_index].co
            a, b = [(co.y, co.z), (co.x, co.z), (co.x, co.y)][ax]; uv.data[li].uv = (a, b)
    ob = bpy.data.objects.new(k, me); sc.collection.objects.link(ob)
    if key not in mats:
        mt = bpy.data.materials.new("BN_" + key); mt.use_nodes = True; h = PAL[key]
        rgba = tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
        bs = next(n for n in mt.node_tree.nodes if n.type == "BSDF_PRINCIPLED"); bs.inputs["Base Color"].default_value = rgba; mt.diffuse_color = rgba; mats[key] = mt
    me.materials.append(mats[key]); tris[k] = len(me.polygons)
print("tris", tris, "total", sum(tris.values()))

os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "STUDIO"; sh.color_type = "MATERIAL"
sh.show_cavity = True; sh.cavity_type = "BOTH"; sh.background_type = "VIEWPORT"; sh.background_color = (1, 0, 1)
sc.view_settings.view_transform = "Standard"; sc.render.resolution_x = 900; sc.render.resolution_y = 700; cam.data.lens = 40
for nm, ox, t in (("flat", 0, (0, 0, 1.8)), ("incline", 40, (0, 0.5, 2.4)), ("crunch", 80, (0, 0, 1.4))):
    tgt = Vector((ox + t[0], t[1], t[2])); cam.location = tgt + Vector((6.5, -7.5, 4.0)); cam.rotation_euler = (tgt - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(HERE, "gate", f"bench_{nm}.png"); bpy.ops.render.render(write_still=True)
    tgt2 = Vector((ox, -0.5, 1.5)); cam.location = tgt2 + Vector((1.8, -2.6, 0.8)); cam.rotation_euler = (tgt2 - cam.location).to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = os.path.join(HERE, "gate", f"bench_{nm}_close.png"); bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(cam, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "Benches.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "Benches.glb")))
