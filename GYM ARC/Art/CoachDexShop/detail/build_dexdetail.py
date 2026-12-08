# GYM ARC Coach Dex shop DETAIL PACK (8 Dec 2026). Owner on the stocked shop: "there no details here".
# Props modelled from the Gemini prop sheet (detail/propsheet_gemini.png), low-poly flat-shaded, one mesh per
# (prop, colour) named "<Prop>__<Colour>". Every prop is built at its own origin: bottom-centre at (0,0,0),
# front = -Y, up = Z, 1 unit = 1 stud. Studio places them from the layout table (place_dexdetail.luau).
# Every primitive is oriented as its own CLOSED solid before it is split by colour (the sign lesson: never re-guess
# normals on open colour pieces). Gate: front-ray test per prop + silhouette IoU vs the sheet (gate_silhouette.py).
# Headless: blender -b --factory-startup --python build_dexdetail.py -> DexDetail.glb + gate/*.png + gate/props.json
import bpy, bmesh, math, os, json, random
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__))
random.seed(7)

def hexc(h):
    h = h.lstrip("#"); c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c) + (1,)

COL = {"Tan": "c79a5b", "Hole": "3a2a1c", "WoodDark": "5a3820", "Steel": "a9b0b8", "SteelDark": "6c737c",
       "BandRed": "e0353a", "BandYellow": "f4c430", "BandGreen": "3fb34f", "GloveBlack": "2a2a2e",
       "GloveOrange": "f27a1a", "White": "f2f2ee", "Chalk": "fbfbf7", "BucketRed": "d83a34", "Tray": "4a3324",
       "CupPaper": "f3ead8", "LiqGreen": "8fd16a", "LiqBlue": "5aa7e0", "LiqPurple": "a070d0", "LiqTan": "d9a868",
       "Glass": "cfe8f2", "Gold": "f2b632", "Label": "efe6cf", "Screen": "1d2b24", "ScreenGlow": "8ff0b0",
       "Card": "c99a5c", "CardTop": "b3844a", "Tape": "e9dcb4", "Chalkboard": "23302a", "Chain": "8d939b",
       "PlateRed": "d6343a", "PlateRim": "8f1d22", "LetterFace": "ffc23a", "LetterSide": "c8641c",
       "SignDark": "2c3036", "RailDark": "26292e", "Hub": "aab1ba"}
COL = {k: hexc(v) for k, v in COL.items()}
PARTS = {}   # (prop, colour) -> [verts, faces]

def add(prop, c, verts, faces, orient=True):
    if orient:
        bm = bmesh.new(); vv = [bm.verts.new(tuple(v)) for v in verts]
        for fc in faces:
            try: bm.faces.new([vv[i] for i in fc])
            except ValueError: pass
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        verts = [tuple(v.co) for v in bm.verts]; faces = [[v.index for v in f.verts] for f in bm.faces]; bm.free()
    a = PARTS.setdefault((prop, c), [[], []]); o = len(a[0])
    a[0] += [tuple(v) for v in verts]; a[1] += [tuple(i + o for i in f) for f in faces]

def box(prop, c, x0, x1, y0, y1, z0, z1, M=None):
    x0, x1 = sorted((x0, x1)); y0, y1 = sorted((y0, y1)); z0, z1 = sorted((z0, z1))
    v = [Vector((x, y, z)) for z in (z0, z1) for y in (y0, y1) for x in (x0, x1)]
    if M: v = [M @ p for p in v]
    add(prop, c, v, [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)])

def cyl(prop, c, cx, cy, z0, z1, r, n=8, r1=None, axis="z", M=None, rot=0.5):
    r1 = r if r1 is None else r1; v = []
    for zz, rr in ((z0, r), (z1, r1)):
        for i in range(n):
            a = 2 * math.pi * (i + rot) / n; u, w = rr * math.cos(a), rr * math.sin(a)
            if axis == "z": p = Vector((cx + u, cy + w, zz))
            elif axis == "y": p = Vector((cx + u, zz, cy + w))
            else: p = Vector((zz, cx + u, cy + w))
            v.append(M @ p if M else p)
    f = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [tuple(range(n - 1, -1, -1)), tuple(range(n, 2 * n))]
    add(prop, c, v, f)

def ring(prop, c, cx, cz, y0, y1, r0, r1, n=12, M=None):
    """flat annulus facing -Y (a disc rim / a hole frame)"""
    P = lambda r, y: [Vector((cx + r * math.cos(2 * math.pi * (i + .5) / n), y, cz + r * math.sin(2 * math.pi * (i + .5) / n))) for i in range(n)]
    v = P(r1, y0) + P(r1, y1) + P(r0, y0) + P(r0, y1)
    if M: v = [M @ p for p in v]
    f = []
    for i in range(n):
        j = (i + 1) % n
        f += [(i, j, n + j, n + i), (2 * n + j, 2 * n + i, 3 * n + i, 3 * n + j), (n + i, n + j, 3 * n + j, 3 * n + i), (j, i, 2 * n + i, 2 * n + j)]
    add(prop, c, v, f)

def loop_band(prop, c, cx, top, w, h, th, d, n=10):
    """a flat resistance band loop hanging from a bar: a stadium-shaped ring in the XZ plane, depth d along Y"""
    def stad(sc):
        pts = []; r = w * sc / 2; hh = h - w
        for i in range(n + 1):                       # bottom half-circle
            a = math.pi + math.pi * i / n; pts.append((cx + r * math.cos(a), top - hh - w / 2 + r * math.sin(a)))
        for i in range(n + 1):                       # top half-circle
            a = math.pi * i / n; pts.append((cx + r * math.cos(a), top - w / 2 + r * math.sin(a) * 0.6))
        return pts
    o, inn = stad(1.0), stad((w - 2 * th) / w)
    m = len(o); v = []
    for y in (-d / 2, d / 2):
        v += [Vector((x, y, z)) for x, z in o] + [Vector((x, y, z)) for x, z in inn]
    f = []
    for i in range(m):
        j = (i + 1) % m
        f += [(i, j, m + j, m + i), (2 * m + i, 2 * m + m + i, 2 * m + m + j, 2 * m + j),
              (i, 2 * m + i, 2 * m + j, j), (m + i, m + j, 3 * m + j, 3 * m + i)]
    add(prop, c, v, f)

# ------------------------------------------------------------------ glyph text (shapely-clean, like the sign)
GLY = json.load(open(os.path.join(HERE, "glyphs_detail.json")))
def text_solid(prop, key, cx, cz, yfront, depth, face, side, sx=1.0):
    """extrude a clean glyph set (fitted at origin in clean_glyphs_detail.py) at (cx, cz), front at yfront"""
    bm = bmesh.new(); vmap = {}
    def V(x, z, y):
        k = (round(x, 5), round(z, 5), round(y, 5))
        if k not in vmap: vmap[k] = bm.verts.new((x, y, z))
        return vmap[k]
    yb = yfront + depth
    for p in GLY[key]:
        T = lambda q: (cx + q[0] * sx, cz + q[1])
        for t in p["tris"]:
            for yy, order in ((yfront, t), (yb, t[::-1])):
                try: bm.faces.new([V(*T(q), yy) for q in order])
                except ValueError: pass
        for r in [p["ext"]] + p["holes"]:
            for i in range(len(r)):
                a, b = T(r[i]), T(r[(i + 1) % len(r)])
                try: bm.faces.new([V(a[0], a[1], yfront), V(a[0], a[1], yb), V(b[0], b[1], yb), V(b[0], b[1], yfront)])
                except ValueError: pass
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); bm.normal_update()
    for f in bm.faces:
        if f.normal.y > 0.9: continue          # backs sit on the plate: never seen
        c = face if f.normal.y < -0.9 else side
        add(prop, c, [v.co.copy() for v in f.verts], [tuple(range(len(f.verts)))], orient=False)
    bm.free()

# ------------------------------------------------------------------ props
def pegboard(prop, W, H, holes_x, holes_z, skip=()):
    """tan perforated board in a dark wood frame; holes are shallow dark sockets (recessed look, own depth)"""
    box(prop, "WoodDark", -W / 2, W / 2, 0, 0.08, 0, H)                         # back frame / body
    box(prop, "Tan", -W / 2 + 0.12, W / 2 - 0.12, -0.04, 0.0, 0.12, H - 0.12)   # perforated face
    for x0, x1, z0, z1 in ((-W / 2, -W / 2 + 0.12, 0, H), (W / 2 - 0.12, W / 2, 0, H), (-W / 2 + 0.12, W / 2 - 0.12, 0, 0.12), (-W / 2 + 0.12, W / 2 - 0.12, H - 0.12, H)):
        box(prop, "WoodDark", x0, x1, -0.08, 0.0, z0, z1)                       # raised frame
    for i in range(holes_x):
        for k in range(holes_z):
            x = -W / 2 + 0.3 + i * (W - 0.6) / (holes_x - 1); z = 0.3 + k * (H - 0.6) / (holes_z - 1)
            if any(abs(x - sx) < sr and abs(z - sz) < sr for sx, sz, sr in skip): continue
            cyl(prop, "Hole", x, -0.045, z - 0.0, z + 0.0, 0.055, 6, axis="y") if False else \
                box(prop, "Hole", x - 0.05, x + 0.05, -0.055, -0.035, z - 0.05, z + 0.05)

def peg_hook(prop):
    box(prop, "SteelDark", -0.08, 0.08, -0.04, 0.0, -0.15, 0.15)               # wall plate
    cyl(prop, "Steel", 0, 0, 0.0, -0.55, 0.035, 6, axis="y")                    # arm (along -Y)
    cyl(prop, "Steel", 0, -0.55 + 0.035, 0.0, 0.12, 0.035, 6, axis="xz") if False else \
        box(prop, "Steel", -0.035, 0.035, -0.6, -0.53, -0.03, 0.14)             # upturned tip

def bands(prop):
    box(prop, "SteelDark", -0.6, -0.5, -0.05, 0.0, -0.2, 0.2)                   # wall bracket
    cyl(prop, "Steel", 0, 0, -0.6, 0.62, 0.045, 6, axis="x")                    # bar along X at z 0
    box(prop, "Steel", 0.58, 0.66, -0.04, 0.04, 0.0, 0.14)                       # upturned bar tip
    for i, (c, h) in enumerate((("BandRed", 0.95), ("BandYellow", 0.88), ("BandGreen", 1.0))):
        loop_band(prop, c, -0.34 + i * 0.36, 0.08, 0.32, h, 0.07, 0.05)

def glove(prop, cx, mirror):
    s = -1 if mirror else 1
    box(prop, "GloveBlack", cx - 0.2, cx + 0.2, -0.07, 0.07, 0.15, 0.55)        # palm
    for i in range(4):                                                            # finger stubs (fingerless: short)
        fx = cx - 0.15 + i * 0.1
        box(prop, "GloveBlack", fx - 0.04, fx + 0.04, -0.06, 0.06, 0.55, 0.66 + (0.03 if i in (1, 2) else 0))
    box(prop, "GloveBlack", cx + s * 0.2, cx + s * 0.3, -0.06, 0.06, 0.3, 0.5)  # thumb
    box(prop, "GloveOrange", cx - 0.17, cx + 0.17, -0.075, -0.07, 0.3, 0.5)     # orange back panel (on the palm face)
    box(prop, "GloveOrange", cx - 0.23, cx + 0.23, -0.09, 0.09, 0.0, 0.15)      # wrist strap
    box(prop, "GloveBlack", cx - 0.08, cx + 0.08, -0.1, -0.09, 0.03, 0.12)       # strap tab

def gloves(prop):
    glove(prop, -0.27, False); glove(prop, 0.27, True)

def chalk_bucket(prop):
    cyl(prop, "White", 0, 0, 0, 0.7, 0.36, 10, r1=0.43)                         # tapered bucket
    cyl(prop, "BucketRed", 0, 0, 0.22, 0.42, 0.395, 10, r1=0.415)               # red band (a ring proud of the wall)
    cyl(prop, "White", 0, 0, 0.7, 0.78, 0.46, 10)                               # rim
    cyl(prop, "Chalk", 0, 0, 0.66, 0.8, 0.4, 10)                                # chalk surface
    box(prop, "Chalk", -0.15, 0.18, -0.12, 0.16, 0.8, 1.0)                       # chalk block
    for s in (-1, 1): box(prop, "SteelDark", s * 0.46, s * 0.5, -0.03, 0.03, 0.4, 0.6)   # handle ears
    for i in range(7):                                                            # wire handle arc (down the front)
        a0, a1 = math.pi * i / 7, math.pi * (i + 1) / 7
        x0, z0 = 0.48 * math.cos(a0), 0.6 - 0.25 * math.sin(a0); x1, z1 = 0.48 * math.cos(a1), 0.6 - 0.25 * math.sin(a1)
        box(prop, "SteelDark", min(x0, x1), max(x0, x1) + 0.02, -0.46, -0.42, min(z0, z1) - 0.02, max(z0, z1) + 0.02)

def scoop(prop):
    cyl(prop, "White", 0, 0, 0, 0.26, 0.12, 8, r1=0.15)                         # cup
    cyl(prop, "Label", 0, 0, 0.2, 0.265, 0.13, 8)                                # powder heap level
    M = Matrix.Translation((0.12, 0, 0.2)) @ Matrix.Rotation(math.radians(-22), 4, "Y")
    box(prop, "White", 0.0, 0.46, -0.035, 0.035, -0.025, 0.025, M)               # handle, rising

def sample_tray(prop):
    box(prop, "Tray", -0.48, 0.48, -0.3, 0.3, 0, 0.04)
    for x0, x1, y0, y1 in ((-0.48, 0.48, -0.3, -0.26), (-0.48, 0.48, 0.26, 0.3), (-0.48, -0.44, -0.3, 0.3), (0.44, 0.48, -0.3, 0.3)):
        box(prop, "Tray", x0, x1, y0, y1, 0.04, 0.09)                           # tray lip
    for (x, y), liq in zip(((-0.25, -0.1), (0.0, 0.1), (0.25, -0.1), (0.05, -0.16)), ("LiqTan", "LiqGreen", "LiqPurple", "LiqBlue")):
        cyl(prop, "CupPaper", x, y, 0.04, 0.34, 0.08, 8, r1=0.105)
        cyl(prop, liq, x, y, 0.27, 0.31, 0.095, 8)

def tip_jar(prop):
    cyl(prop, "Glass", 0, 0, 0, 0.44, 0.28, 10)                                 # glass body (transparent part)
    cyl(prop, "Glass", 0, 0, 0.44, 0.52, 0.28, 10, r1=0.21)                     # shoulder
    cyl(prop, "Gold", 0, 0, 0.52, 0.63, 0.23, 10)                               # lid
    for (x, y, z) in ((-0.08, -0.05, 0.0), (0.07, 0.04, 0.0), (0.0, -0.08, 0.05), (0.1, -0.09, 0.03), (-0.1, 0.07, 0.04)):
        cyl(prop, "Gold", x, y, z + 0.01, z + 0.05, 0.08, 8)                    # coins inside
    box(prop, "Label", -0.17, 0.17, -0.29, -0.282, 0.2, 0.38)                   # paper label on the front

def scale(prop):
    box(prop, "SteelDark", -0.45, 0.45, -0.35, 0.35, 0.05, 0.3)                 # body
    for x in (-0.38, 0.38):
        for y in (-0.28, 0.28): box(prop, "RailDark", x - 0.05, x + 0.05, y - 0.05, y + 0.05, 0, 0.05)   # feet
    box(prop, "Steel", -0.4, 0.4, -0.25, 0.33, 0.3, 0.38)                        # platform
    box(prop, "Steel", -0.42, 0.42, -0.4, -0.25, 0.05, 0.27)                     # display lip (front)
    box(prop, "Screen", -0.17, 0.17, -0.41, -0.4, 0.1, 0.22)                     # screen
    box(prop, "ScreenGlow", -0.12, 0.08, -0.413, -0.41, 0.13, 0.19)              # digits glow
    for x in (-0.3, 0.27): box(prop, "RailDark", x - 0.04, x + 0.04, -0.413, -0.4, 0.13, 0.19)   # buttons

def display_case(prop, W=1.8, D=0.8, H=0.85):
    box(prop, "WoodDark", -W / 2, W / 2, -D / 2, D / 2, 0, 0.14)                # base
    t = 0.045
    for x in (-W / 2 + t, W / 2 - t):
        for y in (-D / 2 + t, D / 2 - t): box(prop, "Gold", x - t, x + t, y - t, y + t, 0.14, H)    # posts
    for z in (0.14 + t, H - t):
        for y in (-D / 2 + t, D / 2 - t): box(prop, "Gold", -W / 2, W / 2, y - t, y + t, z - t, z + t)   # rails
        for x in (-W / 2 + t, W / 2 - t): box(prop, "Gold", x - t, x + t, -D / 2, D / 2, z - t, z + t)
    g = prop
    box(g, "Glass", -W / 2 + 2 * t, W / 2 - 2 * t, -D / 2 + 0.03, -D / 2 + 0.05, 0.14 + 2 * t, H - 2 * t)  # front pane
    box(g, "Glass", -W / 2 + 2 * t, W / 2 - 2 * t, D / 2 - 0.05, D / 2 - 0.03, 0.14 + 2 * t, H - 2 * t)   # back pane
    box(g, "Glass", -W / 2 + 0.03, -W / 2 + 0.05, -D / 2 + 2 * t, D / 2 - 2 * t, 0.14 + 2 * t, H - 2 * t)
    box(g, "Glass", W / 2 - 0.05, W / 2 - 0.03, -D / 2 + 2 * t, D / 2 - 2 * t, 0.14 + 2 * t, H - 2 * t)
    box(g, "Glass", -W / 2 + 2 * t, W / 2 - 2 * t, -D / 2 + 2 * t, D / 2 - 2 * t, H - 0.05, H - 0.03)  # lid

def kick_plate(prop, L=11.7, H=0.4):
    box(prop, "SteelDark", -L / 2, L / 2, -0.05, 0.0, 0, H)
    n = int(L / 0.3)
    for i in range(n):
        x = -L / 2 + 0.15 + i * (L - 0.3) / (n - 1)
        for k, z in enumerate((0.12, 0.28)):
            xx = x + (0.075 if k else 0)
            if abs(xx) > L / 2 - 0.12: continue
            # a diamond tread: a thin rhombus prism raised 0.02
            v = [Vector((xx - 0.08, -0.05, z)), Vector((xx, -0.05, z + 0.03)), Vector((xx + 0.08, -0.05, z)), Vector((xx, -0.05, z - 0.03))]
            v += [p + Vector((0, -0.025, 0)) for p in v]
            add(prop, "Steel", v, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)])
    for x in (-L / 2 + 0.12, L / 2 - 0.12):
        for z in (0.1, 0.3): cyl(prop, "Steel", x, z, -0.05, -0.08, 0.035, 6, axis="y")   # screws

def logo_plate(prop):
    """counter-front emblem: a red bumper plate with rims + hub, a dark label band with raised gold GYM ARC"""
    R = 0.95
    cyl(prop, "PlateRed", 0, R, 0.0, -0.12, R, 16, axis="y")
    ring(prop, "PlateRim", 0, R, -0.12, -0.18, R - 0.2, R + 0.0, 16)
    ring(prop, "PlateRim", 0, R, -0.12, -0.16, 0.42, 0.52, 12)
    cyl(prop, "Hub", 0, R, -0.12, -0.2, 0.3, 10, axis="y")
    cyl(prop, "Hole", 0, R, -0.2, -0.21, 0.12, 8, axis="y")
    box(prop, "SignDark", -1.15, 1.15, -0.26, -0.18, R - 0.27, R + 0.27)          # label band across the plate
    for x in (-1.05, 1.05): cyl(prop, "Hub", x, R, -0.26, -0.3, 0.06, 6, axis="y")
    text_solid(prop, "GYMARC", 0.0, R, -0.36, 0.1, "LetterFace", "LetterSide")

def menu_board(prop, W=6.0, H=1.45):
    box(prop, "WoodDark", -W / 2, W / 2, 0, 0.1, 0, H)
    box(prop, "Chalkboard", -W / 2 + 0.14, W / 2 - 0.14, -0.02, 0.0, 0.14, H - 0.14)
    for x0, x1, z0, z1 in ((-W / 2, -W / 2 + 0.14, 0, H), (W / 2 - 0.14, W / 2, 0, H), (-W / 2, W / 2, 0, 0.14), (-W / 2, W / 2, H - 0.14, H)):
        box(prop, "WoodDark", x0, x1, -0.06, 0.0, z0, z1)
    for x in (-W / 2 + 0.5, W / 2 - 0.5):                                         # chains up to the awning
        for k in range(4):
            z = H + 0.05 + k * 0.14
            box(prop, "Chain", x - 0.035, x + 0.035, 0.02, 0.08, z, z + 0.11) if k % 2 == 0 else \
                box(prop, "Chain", x - 0.012, x + 0.012, 0.0, 0.1, z, z + 0.11)

def fridge_sign(prop):
    """dark plaque over the fridge's white header strip, raised COLD DRINKS letters"""
    box(prop, "SignDark", -1.75, 1.75, 0, 0.06, 0, 0.62)
    for x in (-1.6, 1.6): cyl(prop, "Hub", x, 0.31, 0.0, -0.03, 0.05, 6, axis="y")
    text_solid(prop, "COLD", 0.0, 0.31, -0.1, 0.1, "White", "SteelDark")

def price_rail(prop, L):
    box(prop, "RailDark", -L / 2, L / 2, -0.06, 0.0, 0, 0.32)
    box(prop, "Gold", -L / 2, L / 2, -0.08, -0.06, 0.28, 0.32)                     # gold lip on top

def weight_rail(prop, L, keys):
    box(prop, "RailDark", -L / 2, L / 2, -0.06, 0.0, 0, 0.36)
    box(prop, "Gold", -L / 2, L / 2, -0.08, -0.06, 0.32, 0.36)
    for key, x, c in keys:
        text_solid(prop, key, x, 0.16, -0.12, 0.06, c, "SteelDark")

def stock_box(prop, W=0.9, D=0.7, H=0.7):
    box(prop, "Card", -W / 2, W / 2, -D / 2, D / 2, 0, H - 0.05)
    box(prop, "CardTop", -W / 2 + 0.01, W / 2 - 0.01, -D / 2 - 0.01, D / 2 + 0.01, H - 0.05, H)
    box(prop, "Tape", -0.09, 0.09, -D / 2 - 0.015, D / 2 + 0.015, H - 0.002, H + 0.01)
    box(prop, "Tape", -0.09, 0.09, -D / 2 - 0.015, -D / 2 - 0.01, H - 0.25, H)

def back_cabinet(prop, W, H=0.95, D=0.6):
    """low closed cabinet doors for the bottom shelf bay behind Dex (stock behind doors), knobs"""
    box(prop, "WoodDark", -W / 2, W / 2, -D, 0, 0, H)
    n = 3
    for i in range(n):
        x0 = -W / 2 + 0.06 + i * (W - 0.12) / n; x1 = x0 + (W - 0.12) / n - 0.06
        box(prop, "Card", x0, x1, -D - 0.04, -D, 0.08, H - 0.08)                  # door panel (lighter wood)
        box(prop, "Gold", (x0 + x1) / 2 - 0.05, (x0 + x1) / 2 + 0.05, -D - 0.1, -D - 0.04, H / 2 - 0.05, H / 2 + 0.05)

PROPS = {
    "PegboardGear": lambda p: pegboard(p, 2.7, 4.6, 7, 11),
    "PegboardPlates": lambda p: pegboard(p, 3.9, 5.9, 9, 13),
    "PegHook": peg_hook, "Bands": bands, "Gloves": gloves, "ChalkBucket": chalk_bucket, "Scoop": scoop,
    "SampleTray": sample_tray, "TipJar": tip_jar, "Scale": scale, "DisplayCase": display_case,
    "KickPlate": kick_plate, "LogoPlate": logo_plate, "MenuBoard": menu_board, "FridgeSign": fridge_sign,
    "PriceRail": lambda p: price_rail(p, 6.4),
    "WeightRailTop": lambda p: weight_rail(p, 3.9, (("W25", -0.9, "BandYellow"), ("W10", 0.9, "BandGreen"))),
    "WeightRailBot": lambda p: weight_rail(p, 3.9, (("W35", -0.9, "GloveOrange"), ("W5", 0.9, "White"))),
    "StockBox": stock_box, "StockBoxSmall": lambda p: stock_box(p, 0.6, 0.5, 0.5),
    "BackCabinet": lambda p: back_cabinet(p, 6.2),
}

def main():
    for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
    for name, fn in PROPS.items(): fn(name)
    OFF = {name: (i * 10.0, 0.0, 0.0) for i, name in enumerate(PROPS)}
    sc = bpy.context.scene; objs = []; info = {}
    for (prop, c), (v, f) in PARTS.items():
        me = bpy.data.meshes.new(prop + "__" + c); me.from_pydata(v, [], f); me.validate()
        bm = bmesh.new(); bm.from_mesh(me); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5); bm.to_mesh(me); bm.free()
        me.transform(Matrix.Translation(OFF[prop]))
        for p in me.polygons: p.use_smooth = False
        o = bpy.data.objects.new(prop + "__" + c, me); sc.collection.objects.link(o)
        m = bpy.data.materials.get("M_" + c) or bpy.data.materials.new("M_" + c); m.use_nodes = True
        next(nd for nd in m.node_tree.nodes if nd.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = COL[c]
        m.diffuse_color = COL[c]; me.materials.append(m); o["prop"] = prop; objs.append(o)
    # front-ray gate per prop + bboxes for the placement script
    from mathutils.bvhtree import BVHTree
    tris_total = 0
    for prop in sorted({o["prop"] for o in objs}):
        os_ = [o for o in objs if o["prop"] == prop]
        V, F = [], []
        for o in os_:
            off = len(V); V += [v.co.copy() for v in o.data.vertices]; F += [[i + off for i in p.vertices] for p in o.data.polygons]
        V = [v - Vector(OFF[prop]) for v in V]
        bvh = BVHTree.FromPolygons(V, F)
        xs = [v.x for v in V]; ys = [v.y for v in V]; zs = [v.z for v in V]
        hits = back = 0
        for i in range(41):
            for k in range(41):
                x = min(xs) + (max(xs) - min(xs)) * (i + .5) / 41; z = min(zs) + (max(zs) - min(zs)) * (k + .5) / 41
                loc, n, idx, d = bvh.ray_cast(Vector((x, min(ys) - 5, z)), Vector((0, 1, 0)))
                if loc is None: continue
                hits += 1
                if n.y > 0.3 and abs(n.x) < 0.8 and abs(n.z) < 0.8: back += 1
        tris = sum(len(p.vertices) - 2 for o in os_ for p in o.data.polygons); tris_total += tris
        info[prop] = {"off": OFF[prop], "min": [min(xs), min(ys), min(zs)], "max": [max(xs), max(ys), max(zs)], "tris": tris,
                      "parts": [o.name for o in os_], "front_hits": hits, "back_facing": back}
        print("PROP %-15s tris %5d parts %d hits %4d back %d size %.2f x %.2f x %.2f" % (prop, tris, len(os_), hits, back, max(xs) - min(xs), max(ys) - min(ys), max(zs) - min(zs)))
    print("TOTAL TRIS", tris_total, "MESHES", len(objs))
    os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
    AV = [o.matrix_world @ v.co for o in objs for v in o.data.vertices]
    info["_ALL"] = {"min": [min(v[i] for v in AV) for i in range(3)], "max": [max(v[i] for v in AV) for i in range(3)]}
    json.dump(info, open(os.path.join(HERE, "gate", "props.json"), "w"), indent=1)
    # silhouette renders: each prop alone, ortho front, white on black
    cam = bpy.data.objects.new("C", bpy.data.cameras.new("C")); sc.collection.objects.link(cam); sc.camera = cam
    cam.data.type = "ORTHO"; cam.rotation_euler = (math.radians(65), 0, 0)
    sc.render.engine = "BLENDER_WORKBENCH"; sc.display.shading.light = "FLAT"; sc.display.shading.color_type = "MATERIAL"
    sc.render.resolution_x = sc.render.resolution_y = 256
    sc.world = bpy.data.worlds.new("W"); sc.world.color = (1, 0, 1)
    for prop, d in info.items():
        for o in objs: o.hide_render = o["prop"] != prop
        if prop == "_ALL": continue
        cx = d["off"][0] + (d["min"][0] + d["max"][0]) / 2; cz = (d["min"][2] + d["max"][2]) / 2
        cam.data.ortho_scale = max(d["max"][0] - d["min"][0], d["max"][2] - d["min"][2]) * 1.15
        cy = (d["min"][1] + d["max"][1]) / 2
        cam.location = (cx, cy - 10 * math.sin(math.radians(65)), cz + 10 * math.cos(math.radians(65)))
        cam.data.ortho_scale *= 1.1
        sc.render.filepath = os.path.join(HERE, "gate", "r_" + prop + ".png"); bpy.ops.render.render(write_still=True)
    for o in objs: o.hide_render = False
    bpy.data.objects.remove(cam, do_unlink=True)
    for o in objs: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "DexDetail.glb"), use_selection=True, export_format="GLB", export_yup=True)

main()
