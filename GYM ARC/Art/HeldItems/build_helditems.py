# GYM ARC held items (owner 29 Nov: "these look very bad like the titan serum character & every item models").
# Low-poly faceted remodels of the supplement tubs, jars, shaker, coconut, serum vial and boost can that the player holds
# (ServerStorage.HeldItems.Models.<id>). Lathe profiles (10-sided, flat facets), ridged lids, label bands with trim
# rings and RAISED emblems on the front facet (never decals). 1 unit = 1 stud; bottom of each item at z = 0.
# Front = Blender +Y (= Roblox -Z after export_yup). Objects are named <Item>_<Role>_<HEX>; Studio colours each MeshPart
# from the HEX and makes roles "Glass" see-through.
# Headless: blender -b --factory-startup --python build_helditems.py -> HeldItems.glb + gate/*.png
import bpy, bmesh, math, os
from mathutils import Vector, Euler

HERE = r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\HeldItems"
os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
N = 10
PH = math.pi / 2 - math.pi / N  # a facet faces +Y (the front)
G = {}


def add(item, role, hexc, verts, faces):
    V, F = G.setdefault((item, role, hexc), [[], []])
    o = len(V)
    V += [tuple(v) for v in verts]
    F += [tuple(i + o for i in f) for f in faces]


def xf(vs, loc=(0, 0, 0), rot=(0, 0, 0)):
    M = Euler(rot).to_matrix()
    L = Vector(loc)
    return [M @ Vector(v) + L for v in vs]


def lathe(it, role, c, prof, loc, n=N, ridge=(), ridge_amt=0.05, phase=PH):
    # prof: (r, z) bottom to top; r == 0 rows collapse to one centre vertex. ridge: row indices with grip ridges.
    vs, rows = [], []
    for j, (r, z) in enumerate(prof):
        if r < 1e-6:
            rows.append([len(vs)])
            vs.append((0, 0, z))
            continue
        row = []
        for k in range(n):
            a = phase + 2 * math.pi * k / n
            rr = r * (1 - ridge_amt * (k % 2)) if j in ridge else r
            row.append(len(vs))
            vs.append((rr * math.cos(a), rr * math.sin(a), z))
        rows.append(row)
    fs = []
    for A, B in zip(rows[:-1], rows[1:]):
        if len(A) == 1 and len(B) == 1:
            continue
        if len(A) == 1:
            fs += [(A[0], B[(k + 1) % n], B[k]) for k in range(n)]
        elif len(B) == 1:
            fs += [(A[k], A[(k + 1) % n], B[0]) for k in range(n)]
        else:
            fs += [(A[k], A[(k + 1) % n], B[(k + 1) % n], B[k]) for k in range(n)]
    if len(rows[0]) > 1:
        fs.append(tuple(reversed(rows[0])))
    if len(rows[-1]) > 1:
        fs.append(tuple(rows[-1]))
    add(it, role, c, xf(vs, loc), fs)


def prism(it, role, c, pts, depth, loc, rot=(0, 0, 0)):
    n = len(pts)
    d = depth / 2
    vs = [(x, -d, z) for x, z in pts] + [(x, d, z) for x, z in pts]
    fs = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(k, n + k, n + (k + 1) % n, (k + 1) % n) for k in range(n)]
    add(it, role, c, xf(vs, loc, rot), fs)


def cyl(it, role, c, a, b, r, n=6):
    a, b = Vector(a), Vector(b)
    d = b - a
    rot = d.to_track_quat("Z", "Y").to_euler()
    ring = lambda z: [(r * math.cos(2 * math.pi * k / n), r * math.sin(2 * math.pi * k / n), z) for k in range(n)]
    h = d.length
    vs = ring(-h / 2) + ring(h / 2)
    fs = [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))] + [(k, (k + 1) % n, n + (k + 1) % n, n + k) for k in range(n)]
    add(it, role, c, xf(vs, (a + b) / 2, tuple(rot)), fs)


# --- emblems: 2D outlines (x, z), about 1 unit tall, scaled on the front facet
def star(k=5, r1=1.0, r2=0.45):
    return [((r1 if i % 2 == 0 else r2) * math.cos(math.pi / 2 + math.pi * i / k), (r1 if i % 2 == 0 else r2) * math.sin(math.pi / 2 + math.pi * i / k)) for i in range(2 * k)]


EMB = {
    "bolt": [[(-0.2, 1), (0.55, 1), (0.12, 0.18), (0.6, 0.18), (-0.38, -1), (-0.06, -0.12), (-0.55, -0.12)]],
    "plus": [[(-.34, 1), (.34, 1), (.34, .34), (1, .34), (1, -.34), (.34, -.34), (.34, -1), (-.34, -1), (-.34, -.34), (-1, -.34), (-1, .34), (-.34, .34)]],
    "drop": [[(0, 1)] + [(0.62 * math.cos(math.radians(t)), -0.3 + 0.62 * math.sin(math.radians(t))) for t in range(20, -205, -25)]],
    "star": [star()],
    "crown": [[(-1, -0.65), (1, -0.65), (1, 0.75), (0.5, 0.1), (0, 0.85), (-0.5, 0.1), (-1, 0.75)]],
    "flame": [[(0.05, 1), (0.45, 0.45), (0.6, -0.1), (0.4, -0.65), (0, -0.85), (-0.4, -0.65), (-0.6, -0.1), (-0.4, 0.4), (-0.2, 0.05), (-0.05, 0.5)]],
    "dumbbell": [[(-0.62, -0.08), (0.62, -0.08), (0.62, 0.08), (-0.62, 0.08)],
                 [(-0.55, -0.55), (-0.3, -0.55), (-0.3, 0.55), (-0.55, 0.55)], [(0.3, -0.55), (0.55, -0.55), (0.55, 0.55), (0.3, 0.55)],
                 [(-0.82, -0.35), (-0.6, -0.35), (-0.6, 0.35), (-0.82, 0.35)], [(0.6, -0.35), (0.82, -0.35), (0.82, 0.35), (0.6, 0.35)]],
    "claw": [[(x - 0.12, -0.9), (x + 0.12, -0.9), (x + 0.42, 0.9), (x + 0.2, 0.9)] for x in (-0.65, -0.15, 0.35)],
}


def emblem(it, c, kind, r, zc, size, loc, depth=0.045, n=N):
    a = r * math.cos(math.pi / n)  # the front facet's distance from the axis
    for poly in EMB[kind]:
        pts = [(x * size, z * size + zc) for x, z in poly]
        prism(it, "Emblem", c, pts, depth, Vector(loc) + Vector((0, a + depth / 2 - 0.015, 0)))


def band(it, c, r, z0, z1, loc, trim=None):
    lathe(it, "Band", c, [(r, z0), (r, z1)], loc)
    if trim:
        for z in (z0, z1 - 0.025):
            lathe(it, "Trim", trim, [(r + 0.008, z), (r + 0.008, z + 0.025)], loc)


# --- kit shapes (v2, 29 Nov: owner "these look very bad"; reviewers: "inventory art and 3D items don't match".
# Every item now copies the owner's own icon picture: same lid / neck ring / label band / bottom ring colours and emblem.)
# (29 Nov: one concave 7-gon made Roblox's mesh import fail with "Unknown Error"; two convex pieces upload fine)
EMB["arrow"] = [[(-0.25, -1), (0.25, -1), (0.25, 0.2), (-0.25, 0.2)], [(-0.62, 0.15), (0.62, 0.15), (0, 1)]]
EMB["shield"] = [[(-0.95, 0.75), (0, 1), (0.95, 0.75), (0.85, -0.25), (0, -1), (-0.85, -0.25)]]
EMB["T"] = [[(-0.6, 0.6), (0.6, 0.6), (0.6, 0.3), (0.18, 0.3), (0.18, -0.6), (-0.18, -0.6), (-0.18, 0.3), (-0.6, 0.3)]]
EMB["hex"] = [[(math.cos(math.pi / 6 + math.pi * k / 3), math.sin(math.pi / 6 + math.pi * k / 3)) for k in range(6)]]
EMB["diamond"] = [[(0, 1), (0.8, 0), (0, -1), (-0.8, 0)]]
DARK = "34343C"


def cone(it, role, c, a, b, r, n=5):
    a, b = Vector(a), Vector(b)
    rot = (b - a).to_track_quat("Z", "Y").to_euler()
    h = (b - a).length
    vs = [(r * math.cos(2 * math.pi * k / n), r * math.sin(2 * math.pi * k / n), 0) for k in range(n)] + [(0, 0, h)]
    fs = [tuple(range(n - 1, -1, -1))] + [(k, (k + 1) % n, n) for k in range(n)]
    add(it, role, c, xf(vs, a, tuple(rot)), fs)


def tub(it, loc, body, lid, lidtop, band=None, emb="bolt", embc="F5C542", embz=0.37, neck=None, bottom=None):
    # owner icon tub: wide body, thick bevelled lid with a lighter top, optional dark neck / bottom rings and a label band
    rb, h = 0.38, 0.72
    lathe(it, "Body", body, [(0, 0), (rb - 0.04, 0), (rb, 0.04), (rb, h - 0.02), (rb - 0.03, h), (0, h)], loc)
    lathe(it, "Lid", lid, [(0, h - 0.01), (rb + 0.02, h - 0.01), (rb + 0.035, h + 0.025), (rb + 0.035, h + 0.12), (rb + 0.01, h + 0.16),
                           (rb - 0.05, h + 0.16), (0, h + 0.16)], loc, n=20, phase=0)
    lathe(it, "LidTop", lidtop, [(0, h + 0.155), (rb - 0.045, h + 0.155), (rb - 0.06, h + 0.172), (0, h + 0.172)], loc, n=20, phase=0)
    if neck:
        lathe(it, "Neck", neck, [(rb + 0.01, h - 0.15), (rb + 0.01, h - 0.01)], loc)
    if bottom:
        lathe(it, "Bottom", bottom, [(rb - 0.03, -0.005), (rb + 0.01, 0.03), (rb + 0.01, 0.11), (rb - 0.03, 0.11)], loc)
    r = rb
    if band:
        z0, z1, c = band
        lathe(it, "Band", c, [(rb + 0.012, z0), (rb + 0.012, z1)], loc)
        r = rb + 0.012
    emblem(it, embc, emb, r, embz, 0.14, loc)


def shaker(it, loc):
    lathe(it, "Body", "3A9BEF", [(0, 0), (0.23, 0), (0.26, 0.035), (0.262, 0.86), (0.25, 0.9), (0, 0.9)], loc)
    lathe(it, "Band", "F4F6F8", [(0.272, 0.2), (0.272, 0.46)], loc)
    emblem(it, "3A9BEF", "drop", 0.272, 0.33, 0.1, loc)
    lathe(it, "Collar", "4A4D55", [(0.255, 0.86), (0.275, 0.87), (0.275, 0.95), (0.255, 0.96)], loc, n=20, phase=0)
    lathe(it, "Cap", "2B2B31", [(0, 0.94), (0.27, 0.94), (0.275, 0.97), (0.275, 1.05), (0.25, 1.08), (0.15, 1.1), (0, 1.1)], loc,
          n=20, ridge=(2, 3), ridge_amt=0.04, phase=0)
    lathe(it, "Spout", "9AA0A8", [(0, 1.08), (0.07, 1.08), (0.065, 1.17), (0.045, 1.2), (0, 1.2)], Vector(loc) + Vector((-0.1, 0.03, 0)), n=8)
    pts = [Vector(loc) + Vector((0.1 + 0.11 * math.cos(t), 0, 1.12 + 0.11 * math.sin(t))) for t in [math.pi * k / 7 for k in range(8)]]
    for p, q in zip(pts[:-1], pts[1:]):
        cyl(it, "Loop", "2B2B31", p, q, 0.025)


def coconut(it, loc):
    prof = [(0, 0), (0.22, 0.02), (0.36, 0.13), (0.41, 0.3), (0.38, 0.47), (0.3, 0.58), (0, 0.58)]
    lathe(it, "Shell", "7A4A2A", prof, loc, n=9, phase=0.3)
    lathe(it, "Flesh", "FAF8F2", [(0, 0.575), (0.31, 0.575), (0.29, 0.605), (0, 0.605)], loc, n=9, phase=0.3)
    cyl(it, "Straw", "6CC8F5", Vector(loc) + Vector((-0.05, 0, 0.4)), Vector(loc) + Vector((-0.24, 0, 1.06)), 0.032, 6)
    prism(it, "Leaf", "6CCB4A", [(0.3, 0.6), (0.12, 0.66), (0.02, 0.7), (0.14, 0.73), (0.3, 0.68)], 0.04, Vector(loc) + Vector((0, -0.05, 0.005)))


def titan(it, loc):
    P = math.pi / 2 - math.pi / 12
    glass = [(0, 0), (0.2, 0), (0.33, 0.08), (0.39, 0.24), (0.37, 0.42), (0.27, 0.55), (0.14, 0.62), (0.13, 0.66), (0, 0.66)]
    lathe(it, "Glass", "FFE7A8", glass, loc, n=12, phase=P)
    lathe(it, "Liquid", "F7B52A", [(0, 0.03), (0.19, 0.03), (0.31, 0.1), (0.365, 0.24), (0.35, 0.41), (0.255, 0.53), (0, 0.53)], loc, n=12, phase=P)
    lathe(it, "Metal", DARK, [(0, -0.03), (0.24, -0.03), (0.3, 0.02), (0.3, 0.07), (0.2, 0.07), (0, 0.07)], loc, n=12, phase=P)
    lathe(it, "Metal", DARK, [(0.398, 0.12), (0.405, 0.15), (0.405, 0.2), (0.398, 0.23)], loc, n=12, phase=P)
    lathe(it, "Metal", DARK, [(0.33, 0.48), (0.335, 0.5), (0.31, 0.53), (0.3, 0.52)], loc, n=12, phase=P)
    lathe(it, "Metal", DARK, [(0, 0.6), (0.17, 0.6), (0.18, 0.64), (0.17, 0.7), (0.15, 0.71), (0, 0.71)], loc, n=12, phase=P)
    lathe(it, "Cap", DARK, [(0, 0.7), (0.12, 0.7), (0.125, 0.8), (0.1, 0.83), (0, 0.83)], loc, n=12, ridge=(1, 2), ridge_amt=0.06, phase=P)
    lathe(it, "Gold", "E8B840", [(0, 0.83), (0.06, 0.83), (0.05, 0.88), (0, 0.9)], loc, n=6, phase=0)
    # pressure gauge on the upper right, facing front-right
    g0 = Vector(loc) + Vector((-0.24, 0.16, 0.5))  # (x < 0 = viewer's right, as in the owner's icon)
    d = Vector((-0.6, 0.8, 0)).normalized()
    cyl(it, "Metal", DARK, g0, g0 + d * 0.12, 0.022)
    cyl(it, "Gauge", "E8B840", g0 + d * 0.1, g0 + d * 0.15, 0.085, 10)
    cyl(it, "Dial", "F4F0E6", g0 + d * 0.15, g0 + d * 0.158, 0.065, 10)
    # (review ITEMS-2: "metallic gold trim, gauge needle") thin gold rims on each dark band, a red needle on the dial
    for z in (0.115, 0.228):
        lathe(it, "Trim", "F2C04A", [(0.41, z), (0.41, z + 0.012)], loc, n=12, phase=P)
    lathe(it, "Trim", "F2C04A", [(0.182, 0.695), (0.182, 0.71)], loc, n=12, phase=P)
    nb = g0 + d * 0.162
    cyl(it, "Needle", "E8343C", nb, nb + Vector((0.035, 0.0, 0.045)), 0.008, 4)
    emblem(it, "2A2A33", "shield", 0.405, 0.3, 0.15, loc, depth=0.07, n=12)
    emblem(it, "F5C542", "T", 0.405 + 0.05, 0.31, 0.12, loc, depth=0.04, n=12)


def monster(it, loc):
    P = math.pi / 2 - math.pi / 12
    lathe(it, "Glass", "D6C2F5", [(0, 0), (0.33, 0), (0.37, 0.05), (0.38, 0.6), (0.34, 0.66), (0, 0.66)], loc, n=12, phase=P)
    lathe(it, "Liquid", "8E3FE8", [(0, 0.03), (0.35, 0.03), (0.355, 0.33), (0, 0.33)], loc, n=12, phase=P)
    lathe(it, "Liquid2", "52D65A", [(0, 0.33), (0.355, 0.33), (0.355, 0.58), (0, 0.58)], loc, n=12, phase=P)
    lathe(it, "Metal", DARK, [(0.3, -0.01), (0.395, 0.02), (0.395, 0.1), (0.36, 0.1)], loc, n=12, phase=P)
    lathe(it, "Metal", DARK, [(0.395, 0.29), (0.395, 0.38)], loc, n=12, phase=P)
    lathe(it, "Metal", DARK, [(0, 0.6), (0.36, 0.6), (0.4, 0.63), (0.4, 0.74), (0.36, 0.78), (0, 0.78)], loc, n=12, phase=P)
    for k in range(3):  # three vent posts on the lid, glowing tips
        x = (k - 1) * 0.2
        lathe(it, "Metal", DARK, [(0, 0.77), (0.06, 0.77), (0.06, 0.88), (0, 0.88)], Vector(loc) + Vector((x, 0, 0)), n=6, phase=0)
        lathe(it, "Tip", "D88CFF", [(0, 0.88), (0.045, 0.88), (0, 0.94)], Vector(loc) + Vector((x, 0, 0)), n=6, phase=0)
    for a in (math.pi / 2 - 0.9, math.pi / 2 + 0.9):  # vertical straps either side of the plate
        p0 = Vector(loc) + Vector((0.395 * math.cos(a), 0.395 * math.sin(a), 0.08))
        cyl(it, "Metal", DARK, p0, p0 + Vector((0, 0, 0.55)), 0.035, 4)
    # (review ITEMS-2: "gold rivets, cyan liquid accents")
    lathe(it, "Accent", "3FE8F0", [(0.358, 0.31), (0.358, 0.35)], loc, n=12, phase=P)
    for a in (math.pi / 2 - 0.9, math.pi / 2 + 0.9):
        for z in (0.15, 0.5):
            q = Vector(loc) + Vector((0.43 * math.cos(a), 0.43 * math.sin(a), z))
            cyl(it, "Rivet", "F2C04A", q - Vector((0.025 * math.cos(a), 0.025 * math.sin(a), 0)), q + Vector((0.01 * math.cos(a), 0.01 * math.sin(a), 0)), 0.022, 6)
    emblem(it, "2A2A33", "hex", 0.395, 0.34, 0.17, loc, depth=0.07, n=12)
    emblem(it, "C45CFF", "claw", 0.395 + 0.05, 0.34, 0.09, loc, depth=0.04, n=12)


def beast(it, loc):
    P = math.pi / 2 - math.pi / 12
    lathe(it, "Glass", "F5B8B8", [(0, 0), (0.36, 0), (0.38, 0.05), (0.2, 0.52), (0.12, 0.6), (0.11, 0.66), (0, 0.66)], loc, n=12, phase=P)
    lathe(it, "Liquid", "E0242C", [(0, 0.03), (0.35, 0.03), (0.365, 0.06), (0.22, 0.44), (0, 0.44)], loc, n=12, phase=P)
    lathe(it, "Metal", DARK, [(0, -0.03), (0.37, -0.03), (0.41, 0.01), (0.41, 0.08), (0.36, 0.1), (0, 0.1)], loc, n=12, phase=P)
    for k in range(10):  # spiked base
        a = 2 * math.pi * k / 10 + math.pi / 2
        b0 = Vector(loc) + Vector((0.39 * math.cos(a), 0.39 * math.sin(a), 0.04))
        cone(it, "Spike", "C8CCD4", b0, b0 + Vector((0.13 * math.cos(a), 0.13 * math.sin(a), -0.02)), 0.04)
    lathe(it, "Metal", DARK, [(0, 0.56), (0.15, 0.56), (0.17, 0.6), (0.17, 0.7), (0.14, 0.73), (0, 0.73)], loc, n=12, phase=P)
    for s in (-1, 1):  # horns curling up and out from the collar
        h0 = Vector(loc) + Vector((s * 0.14, 0, 0.66))
        h1 = h0 + Vector((s * 0.12, 0, 0.06))
        cone(it, "Horn", "B81E26", h0, h1 + Vector((s * 0.02, 0, 0.01)), 0.06, 6)
        cone(it, "Horn", "B81E26", h1, h1 + Vector((s * 0.05, 0, 0.2)), 0.045, 6)
    # (review ITEMS-2: "silver spike tips, angular metallic trim")
    lathe(it, "Trim", "C8CCD4", [(0.414, 0.06), (0.414, 0.08)], loc, n=12, phase=P)
    lathe(it, "Trim", "C8CCD4", [(0.174, 0.675), (0.174, 0.69)], loc, n=12, phase=P)
    emblem(it, "2A2A33", "diamond", 0.3, 0.2, 0.12, loc, depth=0.12, n=12)
    emblem(it, "FF3A3A", "diamond", 0.3 + 0.09, 0.2, 0.06, loc, depth=0.04, n=12)


def badge2x(it, loc, r=0.38, zc=0.19):
    # (owner 29 Nov, "okay change it": the Starter Boost icon's 2X badge, now on the model too) a dark plate with raised
    # gold "2X", all convex pieces (a concave n-gon breaks Open Cloud uploads). u = viewer's right = Blender -X, so x = -u.
    a = r * math.cos(math.pi / N)
    def put(c, polys, u0, size, depth):
        for poly in polys:
            pts = [(-(u * size + u0), z * size + zc) for u, z in poly]
            prism(it, "Badge", c, pts, depth, Vector(loc) + Vector((0, a + depth / 2 - 0.015, 0)))
    put(DARK, [[(-1, -0.55), (1, -0.55), (1, 0.55), (-1, 0.55)]], 0, 0.125, 0.03)
    two = [[(-0.7, 0.7), (0.7, 0.7), (0.7, 1), (-0.7, 1)], [(0.4, 0), (0.7, 0), (0.7, 0.85), (0.4, 0.85)],
           [(-0.7, -0.15), (0.7, -0.15), (0.7, 0.15), (-0.7, 0.15)], [(-0.7, -0.85), (-0.4, -0.85), (-0.4, 0), (-0.7, 0)],
           [(-0.7, -1), (0.7, -1), (0.7, -0.7), (-0.7, -0.7)]]
    ex = [[(-0.8, 1), (-0.42, 1), (0.8, -1), (0.42, -1)], [(0.42, 1), (0.8, 1), (-0.42, -1), (-0.8, -1)]]
    put("F5C542", two, -0.052, 0.05, 0.055)
    put("F5C542", ex, 0.055, 0.05, 0.055)


ITEMS = [
    ("Creatine", lambda o: tub("Creatine", o, "F2F2F2", "4A4A52", "F6F6F6", band=(0.17, 0.55, "E8343C"), emb="bolt", embc="F5C542")),
    ("ProteinPowder", lambda o: tub("ProteinPowder", o, "F2F2F2", "4A4A52", "F6F6F6", band=(0.17, 0.55, "2E8FE8"), emb="star", embc="F8F8F8")),
    ("Supplements", lambda o: tub("Supplements", o, "F5B52A", "F4F6F8", "FFFFFF", band=(0.2, 0.62, "F8F8F8"), emb="plus", embc="36C26B", embz=0.36)),
    ("PreWorkout", lambda o: tub("PreWorkout", o, "F5C518", "F5D22A", "FFEE9A", emb="bolt", embc=DARK, neck=DARK, bottom=DARK, embz=0.34)),
    ("MassGainer", lambda o: tub("MassGainer", o, "F7E05E", "F7D63A", "FFF3B0", emb="arrow", embc="2A2A30", neck=DARK, bottom=DARK, embz=0.34)),
    ("ElitePreWorkout", lambda o: tub("ElitePreWorkout", o, "9B4FE0", "F5D22A", "FFEE9A", emb="bolt", embc="F5C542", neck=DARK, bottom=DARK, embz=0.34)),
    ("WheyIsolate", lambda o: tub("WheyIsolate", o, "F4F6F8", "F4F6F8", "FFFFFF", band=(0.12, 0.5, "2BC8E8"), emb="drop", embc="F8F8F8", embz=0.31)),
    ("BcaaRecovery", lambda o: tub("BcaaRecovery", o, "3FC46A", "5FD88A", "B0F0C8", band=(0.5, 0.68, "F8F8F8"), emb="plus", embc="F8F8F8", embz=0.27)),
    ("Shake", lambda o: shaker("Shake", o)),
    ("CoconutWater", lambda o: coconut("CoconutWater", o)),
    ("TitanSerum", lambda o: titan("TitanSerum", o)),
    ("BeastFormula", lambda o: beast("BeastFormula", o)),
    ("MonsterMix", lambda o: monster("MonsterMix", o)),
    ("StarterBoost", lambda o: (tub("StarterBoost", o, "F07A10", "F5D22A", "FFEE9A", emb="bolt", embc="F5C542", neck=DARK, bottom=DARK, embz=0.42), badge2x("StarterBoost", o))),
]

for i, (name, fn) in enumerate(ITEMS):
    fn(Vector((i * 1.5, 0, 0)))

for o_ in list(bpy.data.objects):
    bpy.data.objects.remove(o_, do_unlink=True)
sc = bpy.context.scene
mats, tot = {}, 0
for (it, role, c), (V, F) in G.items():
    name = f"{it}_{role}_{c}"
    me = bpy.data.meshes.new(name)
    me.from_pydata(V, [], F)
    me.validate()
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    for pl in me.polygons:
        pl.use_smooth = False
    ob = bpy.data.objects.new(name, me)
    sc.collection.objects.link(ob)
    if c not in mats:
        m = bpy.data.materials.new("H_" + c)
        m.use_nodes = True
        rgba = tuple(int(c[k:k + 2], 16) / 255 for k in (0, 2, 4)) + (1,)
        next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = rgba
        m.diffuse_color = rgba
        mats[c] = m
    me.materials.append(mats[c])
    tot += sum(len(p.vertices) - 2 for p in me.polygons)
print("objects", len(G), "TOTAL tris", tot)

cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
sc.collection.objects.link(cam)
sc.camera = cam
cam.data.type = "ORTHO"
sc.render.engine = "BLENDER_WORKBENCH"
sc.display.shading.light = "STUDIO"
sc.display.shading.color_type = "MATERIAL"
sc.display.shading.show_object_outline = True
sc.render.resolution_x, sc.render.resolution_y = 1600, 360
cam.data.ortho_scale = len(ITEMS) * 1.5
mid = Vector(((len(ITEMS) - 1) * 0.75, 0, 0.5))
cam.location = mid + Vector((0, 12, 3.2))
cam.rotation_euler = (mid - cam.location).to_track_quat("-Z", "Y").to_euler()
sc.render.filepath = os.path.join(HERE, "gate", "front.png")
bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(cam, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "HeldItems.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "HeldItems.glb")))
