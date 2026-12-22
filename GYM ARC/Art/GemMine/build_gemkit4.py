# GYM ARC Gem Mine kit 4 (30 Nov 2026): the machine room redress ("plain and boring" -> enchanted crystal mine).
# Built to ChatGPT's paintover + build spec (room/chatgpt_paintover_A.png, room/2026-11-30 GYM ARC Gem Mine machine room redress (enchanted crystal mine).md) and its prop sheet.
# Faceted low-poly: every solid is a convex hull, flat shaded, and its faces are split into light / mid / dark tone
# meshes by their normal, so the facets read without textures (objects <Prop>_<Tone>, one MeshPart per tone in Studio).
# Frame of each prop: X = along the wall, -Y = out of the wall into the room (Roblox +Z local), Z = up (Roblox Y).
# Wall props have the wall plane at y 0 and the floor at z 0; floor props stand on z 0 centred on the origin.
# Props sit at (i * STEP, 0, 0) in PROPS order; KitRef / KitRefX markers as in kits 1-3 (import yaw + origin).
# Headless: blender -b --factory-startup --python build_gemkit4.py -> GemKit4.glb, GemKit4.json, gate/k4_*.png
import bpy, bmesh, math, os, random, json
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
STEP = 24
R = random.Random(4)
PAL = {
    "RockL": "#5A5862", "RockM": "#45434D", "RockD": "#2F2E37", "GRockM": "#3A3842",
    "Inner": "#18283E", "Inner2": "#1F2547", "Crevice": "#171326",
    "Timber": "#644334", "TimberL": "#7A5338", "TimberD": "#44291E", "Iron": "#3B3945", "Bolt": "#777181",
    "Cyan": "#38CDE8", "CyanD": "#16769E", "CyanL": "#AEF5FF", "Mag": "#C447E8", "MagD": "#7736AB", "MagL": "#EBA3F5",
    "Cry": "#38CDE8", "CryD": "#16769E", "CryL": "#AEF5FF",          # clusters: recoloured cyan or magenta in Studio
    "Glow": "#FFD166", "LBody": "#30232B", "SeamGlow": "#C447E8", "SeamGlowL": "#EBA3F5", "SeamD": "#7736AB", "Tip": "#C53DFF",
    "Gold": "#EFC34D", "GoldL": "#FFE498", "Basin": "#10344D", "Water": "#168EAF", "WaterL": "#6ADBE9", "Ref": "#FF00FF",
    "Gravel": "#35343B", "GravelL": "#414047", "SlabL": "#4A4952", "SlabM": "#424149", "SlabD": "#34333A",
}
ROCK = ("RockL", "RockM", "RockD"); GROCK = ("RockL", "GRockM", "RockD"); WOOD = ("TimberL", "Timber", "TimberD")
CYAN = ("CyanL", "Cyan", "CyanD"); MAG = ("MagL", "Mag", "MagD"); CRY = ("CryL", "Cry", "CryD"); GOLD = ("GoldL", "Gold", "Gold")
G = {}            # (prop, tone) -> [verts, faces]
PROPS = []        # order = position along X
LIGHT = Vector((-0.45, -0.55, 0.7)).normalized()

def prop(name):
    PROPS.append(name); return Vector(((len(PROPS) - 1) * STEP, 0, 0))

def add(p, tone, verts, faces):
    V, F = G.setdefault((p, tone), [[], []]); o = len(V)
    V += [tuple(v) for v in verts]; F += [tuple(i + o for i in f) for f in faces]

def hull(p, tones, pts, gem=False):
    """convex hull of pts, each face into the light / mid / dark tone mesh by its normal"""
    bm = bmesh.new()
    for q in pts: bm.verts.new(q)
    bmesh.ops.convex_hull(bm, input=bm.verts)
    for v in [v for v in bm.verts if not v.link_faces]: bm.verts.remove(v)
    bmesh.ops.triangulate(bm, faces=bm.faces); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    for f in bm.faces:
        n = f.normal; s = n.dot(LIGHT)
        if gem: k = 0 if n.z > 0.45 else (2 if s < 0.08 else 1)       # tip facets light; the body splits main / dark by which way a facet faces
        elif n.z > 0.7: k = 0
        elif n.z < -0.45: k = 2
        else: k = 0 if s > 0.42 else (2 if s < -0.3 else 1)
        j = random.Random(hash((round(n.x, 1), round(n.y, 1), round(n.z, 1)))).random()   # same tone for coplanar tris
        if j < 0.12 and not gem: k = min(2, k + 1)
        add(p, tones[k], [v.co.copy() for v in f.verts], [(0, 1, 2)])
    bm.free()

def frame_of(d):
    d = d.normalized(); up = Vector((0, 0, 1)) if abs(d.z) < 0.95 else Vector((1, 0, 0))
    u = d.cross(up).normalized(); return d, u, d.cross(u).normalized()

def beam(p, tones, a, b, w, h, ch=0.09):
    """a chamfered timber from a to b (w across, h in the other axis)"""
    a, b = Vector(a), Vector(b); d, u, v = frame_of(b - a); pts = []
    for e in (a, b):
        for su, sv in ((1, 1), (-1, 1), (-1, -1), (1, -1)):
            pts += [e + u * su * (w / 2 - ch) + v * sv * h / 2, e + u * su * w / 2 + v * sv * (h / 2 - ch)]
    hull(p, tones, pts)

def box(p, tones, c, s):
    c = Vector(c); hull(p, tones, [c + Vector((sx * s[0] / 2, sy * s[1] / 2, sz * s[2] / 2)) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)])

def crystal(p, tones, base, d, r, length, n=6, tip=0.3, twist=None):
    base = Vector(base); d, u, v = frame_of(Vector(d)); tw = R.uniform(0, 1) if twist is None else twist; pts = [base + d * length]
    for k in range(n):
        a = 2 * math.pi * (k + tw) / n; e = u * math.cos(a) + v * math.sin(a)
        pts += [base + e * r * 0.8, base + d * length * (1 - tip) + e * r]
    hull(p, tones, pts, gem=True)

def rock(p, tones, c, s, n=11, flat=True, jit=0.22):
    c = Vector(c); pts = []
    for k in range(n):
        z = R.uniform(-1, 1); a = R.uniform(0, 2 * math.pi); q = math.sqrt(1 - z * z) * (1 + R.uniform(-jit, jit))
        pts.append(Vector((q * math.cos(a) * s[0] / 2, q * math.sin(a) * s[1] / 2, (abs(z) if flat else z) * (s[2] if flat else s[2] / 2))))
    if flat: pts += [Vector((math.cos(a) * s[0] / 2 * 0.9, math.sin(a) * s[1] / 2 * 0.9, 0)) for a in (0.3, 1.9, 3.5, 5.1)]
    hull(p, tones, [c + q for q in pts])

def spike(p, tones, base, r, h, n=5, lean=(0, 0), down=False):
    base = Vector(base); sgn = -1 if down else 1; tw = R.uniform(0, 1); pts = [base + Vector((lean[0], lean[1], sgn * h))]
    for k in range(n):
        a = 2 * math.pi * (k + tw) / n; e = Vector((math.cos(a), math.sin(a), 0))
        j1, j2 = 1 + R.uniform(-0.18, 0.18), 0.7 + R.uniform(-0.12, 0.12)        # chunky tooth, not a clean cone
        pts += [base + e * r * j1, base + e * r * j2 + Vector((lean[0] * 0.4, lean[1] * 0.4, sgn * h * (0.36 + R.uniform(0, 0.1))))]
    hull(p, tones, pts)

def poly(p, tone, pts, z=None):
    """a flat fan polygon facing +Z (or as given, counter-clockwise seen from its front)"""
    pts = [Vector(q) if z is None else Vector((q[0], q[1], z)) for q in pts]
    add(p, tone, pts, [(0, k, k + 1) for k in range(1, len(pts) - 1)])

# ---------------------------------------------------------------- timber shoring frame + lantern
o = prop("Frame")                                                     # 12.4 wide x 15.8 high, 1.0 off the wall
IRON = ("Iron", "Iron", "Iron")
def bolt(c): hull("Frame", ("Bolt", "Bolt", "Bolt"), [c + Vector((sx * 0.13, 0, sz * 0.13)) for sx in (-1, 1) for sz in (-1, 1)] + [c + Vector((0, -0.14, 0))])
for sx in (-1, 1):
    beam("Frame", WOOD, o + Vector((sx * 5.0, -1.0, 0.2)), o + Vector((sx * 5.0, -1.0, 14.5)), 1.5, 1.5, 0.14)             # posts
    beam("Frame", WOOD, o + Vector((sx * 4.8, -1.0, 10.2)), o + Vector((sx * 1.9, -1.0, 14.6)), 0.9, 0.9, 0.09)            # knee braces
    box("Frame", IRON, o + Vector((sx * 5.0, -1.0, 15.2)), (1.7, 1.7, 0.42))                                               # iron band under the beam end
    box("Frame", IRON, o + Vector((sx * 5.0, -1.0, 10.1)), (1.7, 1.7, 0.42)); bolt(o + Vector((sx * 5.0, -1.87, 10.1)))    # band at the brace foot
    rock("Frame", ROCK, o + Vector((sx * 5.0, -1.0, 0)), (2.6, 2.6, 0.7), n=9)                                             # stone footing
    bolt(o + Vector((sx * 5.0, -1.87, 15.2)))
beam("Frame", WOOD, o + Vector((-6.2, -1.0, 15.1)), o + Vector((6.2, -1.0, 15.1)), 1.4, 1.4, 0.13)                         # top beam, into the rock at both ends
box("Frame", IRON, o + Vector((0, -1.0, 14.3)), (0.2, 0.2, 0.3))                                                           # hook: the lantern hangs at (0, -1.0, 14.15)

o = prop("Lantern")                                                                                    # origin = hang point, hangs down
LB = ("LBody", "LBody", "LBody")
box("Lantern", LB, o + Vector((0, 0, -0.55)), (0.14, 0.14, 1.1))                                        # chain
hull("Lantern", LB, [o + Vector((sx * 0.5, sy * 0.5, -1.45)) for sx in (-1, 1) for sy in (-1, 1)] + [o + Vector((0, 0, -1.05))])   # cap
for sx in (-1, 1):
    for sy in (-1, 1): box("Lantern", LB, o + Vector((sx * 0.38, sy * 0.38, -1.9)), (0.11, 0.11, 0.9))
box("Lantern", ("Glow", "Glow", "Glow"), o + Vector((0, 0, -1.9)), (0.56, 0.56, 0.78))
box("Lantern", LB, o + Vector((0, 0, -2.4)), (0.95, 0.95, 0.13))
hull("Lantern", LB, [o + Vector((sx * 0.22, sy * 0.22, -2.46)) for sx in (-1, 1) for sy in (-1, 1)] + [o + Vector((0, 0, -2.75))])

# ---------------------------------------------------------------- glowing gem seams (on the wall plane, seen from -Y)
def seam(name, pts, widths, branch=None):
    o = prop(name)
    def strip(line, ws):
        P = [Vector((q[0], 0, q[1])) for q in line]
        seg = [Vector((-(P[i + 1] - P[i]).normalized().z, 0, (P[i + 1] - P[i]).normalized().x)) for i in range(len(P) - 1)]
        N = [(seg[max(i - 1, 0)] + seg[min(i, len(seg) - 1)]).normalized() for i in range(len(P))]   # mitred, so the lips join
        for i in range(len(P) - 1):
            a, b, na, nb, wa, wb = P[i], P[i + 1], N[i], N[i + 1], ws[i], ws[i + 1]
            for sg in (1, -1):                                                                 # rock lip: wall -> crest -> down into the crack
                crest = Vector((0, -0.26, 0)); la, lb = wa * 1.25 + 0.16, wb * 1.25 + 0.16; oa, ob = wa * 1.5 + 0.42, wb * 1.5 + 0.42
                O1, O2 = a + na * sg * oa, b + nb * sg * ob
                C1, C2 = a + na * sg * la + crest, b + nb * sg * lb + crest
                w1 = [(0, 2, 1), (0, 3, 2)] if sg > 0 else [(0, 1, 2), (0, 2, 3)]
                add(name, ("RockM", "RockL")[i % 2] if sg > 0 else "RockD", [o + O1, o + O2, o + C2, o + C1], w1)
                add(name, "Crevice", [o + C1, o + C2, o + b, o + a], w1)                       # the crack floor, dark
            # crystal fragments in the crack: one or two per segment, uneven, with gaps
            d = (b - a); ln = d.length; d.normalize(); w = (wa + wb) / 2
            for k in range(2 if ln > 1.6 else 1):
                t0 = R.uniform(0.08, 0.2) + k * 0.5; frag = ln * R.uniform(0.28, 0.42) * (1 if ln > 1.6 else 1.9)
                base = a + d * (ln * t0) + Vector((0, -0.02, 0)) + N[i] * R.uniform(-0.3, 0.3) * w
                axis = (d * (1 if R.random() < 0.7 else -1) + Vector((0, -R.uniform(0.25, 0.6), 0)) + N[i] * R.uniform(-0.25, 0.25)).normalized()
                crystal(name, ("SeamGlowL", "SeamGlow", "SeamD"), o + base, axis, max(0.14, w * R.uniform(0.55, 0.85)), frag, 5, 0.4)
    strip(pts, widths)
    if branch: strip(*branch)

seam("SeamA", [(-4, -0.3), (-2.6, 0.45), (-1.3, -0.35), (0.1, 0.3), (1.4, -0.5), (2.7, 0.2), (4, -0.15)], [0.12, 0.5, 0.32, 0.6, 0.38, 0.5, 0.1])
seam("SeamB", [(-1.75, 0.1), (-0.8, -0.3), (0.2, 0.25), (1.0, -0.2), (1.75, 0.05)], [0.08, 0.3, 0.22, 0.32, 0.06])
seam("SeamC", [(-1.6, -2.5), (-0.9, -1.2), (-1.3, -0.1), (-0.2, 0.9), (-0.6, 1.9), (0.5, 2.5)], [0.08, 0.3, 0.22, 0.34, 0.2, 0.06],
     ([(-0.2, 0.9), (0.9, 0.5), (1.5, 1.2), (2.2, 0.8)], [0.2, 0.22, 0.18, 0.05]))

# ---------------------------------------------------------------- stalactite with a crystal tip (origin = ceiling, hangs down)
o = prop("Stalac")
rock("Stalac", ROCK, o + Vector((0, 0, 0.5)), (3.0, 2.4, 1.6), n=12, flat=False, jit=0.25)
top, mid = [], []
for k in range(6):
    a = 2 * math.pi * (k + 0.3) / 6; e = Vector((math.cos(a), math.sin(a), 0)); top.append(o + e * 0.6 + Vector((0, 0, 0.2))); mid.append(o + e * 0.34 + Vector((0.05, 0, -1.5)))
hull("Stalac", ("RockM", "RockM", "RockD"), top + mid)
hull("Stalac", ("Tip", "Tip", "Tip"), mid + [o + Vector((0.08, 0, -2.7))], gem=True)
spike("Stalac", ROCK, o + Vector((0.95, 0.25, 0.1)), 0.42, 1.5, 5, down=True); spike("Stalac", ROCK, o + Vector((-0.9, -0.2, 0.1)), 0.38, 1.1, 5, down=True)

# ---------------------------------------------------------------- the giant geode (16 x 15 x 3.5), wall landmark
o = prop("Geode"); cz = 7.0
for k in range(14):                                              # rock shell: overlapping chunks round an arch, open at the floor
    a = math.radians(-26 + k * 17.9); rx, rz = 7.3 + R.uniform(-0.3, 0.4), 7.0 + R.uniform(-0.3, 0.5)
    c = o + Vector((math.cos(a) * rx, -1.3, cz + math.sin(a) * rz))
    rock("Geode", GROCK, c, (5.2 + R.uniform(-0.4, 0.9), 4.4, 4.4 + R.uniform(-0.3, 0.7)), n=12, flat=False, jit=0.3)
back = [o + Vector((math.cos(math.radians(t)) * 8.0, -0.15, cz + math.sin(math.radians(t)) * 7.7)) for t in range(-30, 211, 24)]
poly("Geode", "RockD", [o + Vector((6.4, -0.15, 0))] + back + [o + Vector((-6.4, -0.15, 0))])            # dark plate behind the gaps
ring = [o + Vector((math.cos(a) * 6.2, -0.35, cz + math.sin(a) * 6.0)) for a in [math.radians(t) for t in range(-40, 221, 26)]]
ring = [o + Vector((5.2, -0.35, 0))] + ring + [o + Vector((-5.2, -0.35, 0))]
cen = o + Vector((0.3, 0.25, cz - 0.6))                          # the dark inner recess: a faceted fan, centre pushed back
for k in range(len(ring) - 1): add("Geode", "Inner" if k % 3 else "Inner2", [cen, ring[k], ring[k + 1]], [(0, 2, 1)])
crystal("Geode", CYAN, o + Vector((0.2, -1.5, 1.6)), (0.06, -0.05, 1), 1.75, 12.4, 6, 0.28)
crystal("Geode", CYAN, o + Vector((-2.2, -1.3, 1.4)), (-0.22, -0.04, 1), 1.2, 9.4, 6, 0.3); crystal("Geode", CYAN, o + Vector((2.5, -1.3, 1.4)), (0.26, -0.04, 1), 1.15, 8.6, 6, 0.3)   # the crown                 # the giant one
for (x, z, dx, dz, ln, r) in ((-2.3, 1.2, -0.25, 1, 4.6, 0.8), (2.4, 1.0, 0.3, 1, 4.0, 0.75), (-1.0, 0.9, -0.1, 1, 3.2, 0.6), (1.2, 0.8, 0.12, 1, 3.4, 0.62)):
    crystal("Geode", CYAN, o + Vector((x, -1.9, z)), (dx, -0.12, dz), r, ln, 6, 0.32)                    # medium cyan, lower interior
a_deg = 4.0                                                                                               # magenta lines the rim: uneven sizes and gaps (an even ring read as a candy cane)
while a_deg < 178:
    a = math.radians(a_deg); big = R.random() < 0.4
    rim = o + Vector((math.cos(a) * (5.8 + R.uniform(-0.3, 0.2)), -1.1, cz + math.sin(a) * (5.6 + R.uniform(-0.3, 0.2))))
    d = Vector((-math.cos(a) * 0.8 + R.uniform(-0.35, 0.35), -0.45 - R.uniform(0, 0.4), -math.sin(a) * 0.8 + R.uniform(0, 0.4))).normalized()
    crystal("Geode", MAG, rim, d, (0.8 if big else 0.42) + R.uniform(0, 0.15), (3.4 if big else 1.5) + R.uniform(0, 0.9), 6, 0.36)
    a_deg += (19 if big else 11) + R.uniform(0, 6)
for (x, t) in ((-6.3, MAG), (-4.4, CYAN), (4.6, MAG), (6.4, CYAN)):                                      # small clusters, lower outer edges
    for j in range(3): crystal("Geode", t, o + Vector((x + (j - 1) * 0.45, -3.2, 0.2)), ((j - 1) * 0.35, -0.1, 1), 0.34, 1.5 + R.uniform(0, 1.0), 5, 0.35)
for x in (-7.4, -3.4, 0.2, 3.6, 7.3): rock("Geode", ROCK, o + Vector((x, -3.0 + R.uniform(-0.3, 0.3), 0)), (3.2, 2.2, 1.3), n=10)

# ---------------------------------------------------------------- wall ledges, buttress, pillar
def ledge(name, w, h, d):
    o = prop(name); pts = []                                    # origin = top centre at the wall; flat top; a deep root into the wall below
    for k in range(7):
        t = k / 6; x = (t - 0.5) * w; dep = d * (0.5 + 0.5 * math.sin(math.pi * t)) * (1 + R.uniform(-0.12, 0.12))
        pts += [o + Vector((x, 0.5, 0)), o + Vector((x, -dep, 0)), o + Vector((x * 0.9, -dep * 0.85, -h * 0.22)),
                o + Vector((x * 0.78, -dep * 0.45, -h * 0.6)), o + Vector((x * 0.62, 0.5, -h * (0.9 + R.uniform(0, 0.1))))]
    hull(name, ROCK, pts)
    rock(name, ROCK, o + Vector((w * 0.34, -0.3, -h * 0.95)), (w * 0.42, 1.6, h * 0.5), n=9, flat=False)   # a second lump under one end
ledge("LedgeA", 6.8, 4.6, 2.9); ledge("LedgeB", 4.5, 3.6, 2.2)

o = prop("Buttress")                                             # stepped rock mass at the wall base, 7 x 9 x 3
rock("Buttress", ROCK, o + Vector((0, -0.9, 0)), (7.2, 5.0, 4.6), n=13, jit=0.28)
rock("Buttress", ROCK, o + Vector((-0.9, -0.3, 3.4)), (5.0, 3.6, 3.4), n=12, jit=0.28)
rock("Buttress", ROCK, o + Vector((1.9, -1.6, 0)), (3.4, 3.4, 2.4), n=10)
rock("Buttress", ROCK, o + Vector((0.2, 0.2, 6.2)), (3.2, 2.4, 2.8), n=10)

o = prop("Pillar")                                               # floor-to-ceiling column, flared base and cap (origin = floor centre)
def ringpts(z, r, n=8, jit=0.14): return [o + Vector((math.cos(2 * math.pi * (k + 0.5 * (int(z) % 2)) / n) * r * (1 + R.uniform(-jit, jit)), math.sin(2 * math.pi * (k + 0.5 * (int(z) % 2)) / n) * r * (1 + R.uniform(-jit, jit)), z)) for k in range(n)]
hull("Pillar", ROCK, ringpts(0, 4.6) + ringpts(2.2, 3.8) + ringpts(5, 3.3))
hull("Pillar", ROCK, ringpts(4.6, 3.3) + ringpts(9, 3.2) + ringpts(12.4, 3.4))
hull("Pillar", ROCK, ringpts(12, 2.9) + ringpts(15, 4.0) + ringpts(18.5, 5.4))
rock("Pillar", ROCK, o + Vector((3.6, -1.8, 0)), (3.4, 3.0, 2.2), n=10); rock("Pillar", ROCK, o + Vector((-3.4, 2.4, 0)), (3.0, 3.2, 1.6), n=9); rock("Pillar", ROCK, o + Vector((-1.2, -3.8, 0)), (3.2, 2.4, 1.2), n=9)

# ---------------------------------------------------------------- crystal clusters, stalagmites
o = prop("ClusterL")
for (x, y, dx, dy, r, ln) in ((0, 0, 0.05, 0, 0.62, 3.9), (-0.8, 0.1, -0.5, 0.1, 0.48, 2.7), (0.85, -0.1, 0.55, -0.1, 0.5, 2.9), (0.2, -0.6, 0.15, -0.6, 0.4, 2.0), (-0.3, 0.6, -0.2, 0.7, 0.36, 1.6)):
    crystal("ClusterL", CRY, o + Vector((x, y, -0.1)), (dx, dy, 1), r, ln, 6, 0.3)
o = prop("ClusterS")
for (x, dx, r, ln) in ((0, 0.05, 0.36, 1.7), (-0.45, -0.55, 0.28, 1.2), (0.45, 0.6, 0.26, 1.05)):
    crystal("ClusterS", CRY, o + Vector((x, 0, -0.05)), (dx, R.uniform(-0.2, 0.2), 1), r, ln, 5, 0.34)
o = prop("StalagA")
spike("StalagA", ROCK, o, 0.95, 4.0, 6, (0.3, 0.1)); spike("StalagA", ROCK, o + Vector((1.25, -0.4, 0)), 0.7, 2.4, 5, (0.2, -0.15)); spike("StalagA", ROCK, o + Vector((-0.9, -0.7, 0)), 0.5, 1.25, 5)
o = prop("StalagB")
spike("StalagB", ROCK, o, 0.75, 2.5, 5, (-0.2, 0.1)); spike("StalagB", ROCK, o + Vector((0.95, 0.3, 0)), 0.5, 1.3, 5, (0.1, 0)); spike("StalagB", ROCK, o + Vector((-0.7, -0.5, 0)), 0.42, 1.0, 5)

# ---------------------------------------------------------------- crates, barrel, ore
def crate(name, s, lid=True):
    o = prop(name); h = s / 2
    box(name, ("TimberD", "TimberD", "TimberD"), o + Vector((0, 0, h)), (s - 0.26, s - 0.26, s - 0.2))
    for sx in (-1, 1):
        for sy in (-1, 1): beam(name, WOOD, o + Vector((sx * (h - 0.11), sy * (h - 0.11), 0)), o + Vector((sx * (h - 0.11), sy * (h - 0.11), s)), 0.22, 0.22, 0.04)
    for z in ((0.11, s - 0.11) if lid else (0.11,)): box(name, WOOD, o + Vector((0, 0, z)), (s, s, 0.22))
    if not lid:
        for sx in (-1, 1): beam(name, WOOD, o + Vector((sx * (h - 0.11), -h, s - 0.11)), o + Vector((sx * (h - 0.11), h, s - 0.11)), 0.22, 0.22, 0.04)
        for sy in (-1, 1): beam(name, WOOD, o + Vector((-h, sy * (h - 0.11), s - 0.11)), o + Vector((h, sy * (h - 0.11), s - 0.11)), 0.22, 0.22, 0.04)
    e, w = h - 0.2, 0.11                                         # the X braces: flat strips, proud of the panel, on all four sides
    for (ax, sg) in (("x", 1), ("x", -1), ("y", 1), ("y", -1)):
        for dg in (1, -1):
            c = [(-e, -e * dg + w), (-e, -e * dg - w), (e, e * dg - w), (e, e * dg + w)]
            P = [o + (Vector((sg * (h - 0.06), q[0], q[1] + h)) if ax == "x" else Vector((q[0], sg * (h - 0.06), q[1] + h))) for q in c]
            flip = (sg > 0) == (ax == "x")
            add(name, "TimberL", P, [(0, 1, 2), (0, 2, 3)] if flip else [(0, 2, 1), (0, 3, 2)])
    return o
crate("Crate", 1.8)
o = crate("CrateOre", 1.9, lid=False)
for (x, y, z, r) in ((0, 0, 1.75, 0.95), (-0.4, 0.35, 1.9, 0.6), (0.45, -0.3, 1.95, 0.62), (0.35, 0.45, 1.8, 0.5), (-0.45, -0.4, 1.8, 0.55), (0, 0, 2.15, 0.5)):
    rock("CrateOre", GOLD, o + Vector((x, y, z)), (r, r, r * 0.8), n=8, flat=False, jit=0.3)
o = prop("OrePile")
for (x, y, r) in ((0, 0, 0.7), (0.45, 0.2, 0.45), (-0.4, 0.25, 0.5), (0.1, -0.4, 0.42), (-0.3, -0.3, 0.32)): rock("OrePile", GOLD, o + Vector((x, y, 0)), (r, r, r * 0.75), n=8)

o = prop("Barrel")
prof = ((0, 0.5), (0.5, 0.63), (1.0, 0.67), (1.5, 0.63), (2.0, 0.5))
hull("Barrel", WOOD, [o + Vector((math.cos(2 * math.pi * k / 8) * r, math.sin(2 * math.pi * k / 8) * r, z)) for z, r in prof for k in range(8)])
for z in (0.5, 1.5): hull("Barrel", ("Iron", "Iron", "Iron"), [o + Vector((math.cos(2 * math.pi * k / 8) * 0.69, math.sin(2 * math.pi * k / 8) * 0.69, z + dz)) for dz in (-0.11, 0.11) for k in range(8)])

# ---------------------------------------------------------------- floor planks, rubble, pool
def planks(name, n, bw, length, gap=0.06):
    o = prop(name); tones = ("TimberL", "Timber", "TimberD", "Timber", "TimberL", "TimberD")
    for k in range(n):
        x = (k - (n - 1) / 2) * (bw + gap); ln = length * R.uniform(0.86, 1.0); off = R.uniform(-0.25, 0.25); yaw = R.uniform(-0.03, 0.03)
        c = [(-bw / 2, -ln / 2), (bw / 2, -ln / 2), (bw / 2, ln / 2), (-bw / 2, ln / 2)]
        P = [o + Vector((x + q[0] + q[1] * yaw, q[1] + off, 0.13)) for q in c]; B = [q - Vector((0, 0, 0.13)) for q in P]
        t = tones[k % len(tones)]
        add(name, t, P, [(0, 1, 2), (0, 2, 3)])                                              # top
        for i in range(4):                                                                   # the four edges, a tone darker
            j = (i + 1) % 4; add(name, "TimberD", [P[i], P[j], B[j], B[i]], [(0, 2, 1), (0, 3, 2)])
        for e in (-1, 1):                                                                    # iron fasteners
            f = o + Vector((x, off + e * (ln / 2 - 0.35), 0.135)); s = 0.07
            add(name, "Iron", [f + Vector((-s, -s, 0)), f + Vector((s, -s, 0)), f + Vector((s, s, 0)), f + Vector((-s, s, 0))], [(0, 1, 2), (0, 2, 3)])
planks("PlanksA", 4, 0.6, 6.2); planks("PlanksB", 5, 0.56, 2.6)

o = prop("RubbleA")
for (x, y, sx, sy, sz) in ((0, 0, 1.7, 1.4, 0.85), (1.0, 0.5, 1.1, 0.9, 0.55), (-0.95, -0.3, 1.0, 1.1, 0.6), (0.3, -0.75, 0.8, 0.7, 0.4), (1.5, -0.5, 0.6, 0.5, 0.3), (-1.4, 0.6, 0.55, 0.6, 0.28), (-0.2, 0.95, 0.5, 0.45, 0.25)):
    rock("RubbleA", ROCK, o + Vector((x, y, 0)), (sx, sy, sz), n=9)
o = prop("RubbleB")
for (x, y, sx, sy, sz) in ((0, 0, 1.1, 0.9, 0.5), (0.7, 0.35, 0.7, 0.6, 0.35), (-0.6, -0.35, 0.6, 0.6, 0.3)): rock("RubbleB", ROCK, o + Vector((x, y, 0)), (sx, sy, sz), n=8)

o = prop("Pool")                                                 # 7.4 x 4.4: flat water in a ring of rocks (no dig, no transparency)
shape = [(-3.6, -0.4), (-2.6, -1.9), (-0.6, -2.2), (1.6, -1.8), (3.5, -0.9), (3.2, 1.0), (1.2, 2.0), (-1.4, 1.8), (-3.2, 1.0)]
poly("Pool", "Basin", [o + Vector((x, y, 0.05)) for x, y in shape])
poly("Pool", "Water", [o + Vector((x * 0.86, y * 0.84, 0.09)) for x, y in shape])
for (x, y, a, ln) in ((-1.6, -0.5, 0.2, 0.9), (0.4, 0.6, -0.3, 1.0), (1.7, -0.6, 0.5, 0.7), (-0.4, -1.1, 0.1, 0.6), (-2.0, 0.6, -0.2, 0.6), (2.2, 0.4, 0.3, 0.55)):
    d = Vector((math.cos(a), math.sin(a), 0)); nrm = Vector((-d.y, d.x, 0)); c = o + Vector((x, y, 0.12))
    add("Pool", "WaterL", [c - d * ln / 2, c + nrm * 0.14, c + d * ln / 2, c - nrm * 0.14], [(0, 2, 1), (0, 3, 2)])
for k, (x, y) in enumerate(shape):
    rock("Pool", ROCK, o + Vector((x * 1.04, y * 1.06, 0)), (1.7 + R.uniform(-0.3, 0.4), 1.2 + R.uniform(-0.2, 0.3), 0.55 + R.uniform(0, 0.45)), n=9)
for (x, y, ln) in ((-2.9, 1.3, 1.1), (2.9, -1.4, 0.9), (0.4, 2.2, 0.8)): crystal("Pool", CYAN, o + Vector((x, y, 0.2)), (R.uniform(-0.3, 0.3), R.uniform(-0.3, 0.3), 1), 0.25, ln, 5, 0.35)

# ---------------------------------------------------------------- round 2: wall rib, track ballast, floor slabs
o = prop("Rib")                                                  # a rock rib up the wall, floor to ceiling: 5 wide at the roots, 3.4 at the waist
def halfring(z, r, d, n=6, jit=0.14):                            # points round the room-side half of a ring at height z (the wall is y 0)
    return [o + Vector((math.cos(math.pi * k / (n - 1)) * r * (1 + R.uniform(-jit, jit)), -math.sin(math.pi * k / (n - 1)) * d * (1 + R.uniform(-jit, jit)), z)) for k in range(n)] + [o + Vector((-r, 0.5, z)), o + Vector((r, 0.5, z))]
hull("Rib", ROCK, halfring(0, 3.0, 3.2) + halfring(2.4, 2.3, 2.5) + halfring(5.2, 1.9, 2.0))
hull("Rib", ROCK, halfring(4.8, 1.95, 2.05) + halfring(8.6, 1.7, 1.7) + halfring(11.6, 2.0, 2.1))
hull("Rib", ROCK, halfring(11.2, 2.0, 2.1) + halfring(14.0, 2.6, 2.7) + halfring(17.0, 3.4, 3.4))
rock("Rib", ROCK, o + Vector((2.6, -1.9, 0)), (2.8, 2.6, 1.7), n=9); rock("Rib", ROCK, o + Vector((-2.7, -1.4, 0)), (3.2, 2.8, 2.3), n=10)

def flat_slab(name, tones, shape, h, inset):
    o = prop(name); top = [o + Vector((x * (1 - inset), y * (1 - inset), h)) for x, y in shape]; base = [o + Vector((x, y, 0.02)) for x, y in shape]
    add(name, tones[0], top, [(0, k, k + 1) for k in range(1, len(top) - 1)])
    for k in range(len(shape)):                                  # the sloped edge, two tones
        j = (k + 1) % len(shape); add(name, tones[1 + k % 2], [base[k], base[j], top[j], top[k]], [(0, 1, 2), (0, 2, 3)])
# ballast: a gravel bed the rails sit in (10 long along Y, 6.4 wide, lower than the sleepers' tops)
flat_slab("Ballast", ("Gravel", "GravelL", "Gravel"), [(-3.2, -5.1), (-2.6, -5.3), (2.9, -5.1), (3.3, -1.6), (3.0, 1.9), (3.3, 5.1), (-2.8, 5.3), (-3.3, 2.4), (-3.0, -1.2)], 0.1, 0.06)
flat_slab("SlabA", ("SlabM", "SlabL", "SlabD"), [(-6.8, -2.0), (-4.2, -5.2), (1.5, -5.6), (6.4, -3.4), (7.0, 1.6), (3.6, 5.3), (-2.6, 5.5), (-6.2, 3.2)], 0.3, 0.05)
flat_slab("SlabB", ("SlabM", "SlabL", "SlabD"), [(-4.4, -1.6), (-2.2, -3.9), (2.6, -3.6), (4.5, -0.6), (3.4, 3.4), (-1.0, 4.0), (-3.9, 2.4)], 0.26, 0.06)

# markers (import yaw + origin), as in kits 1-3
spike("KitRef", ("Ref",) * 3, Vector((0, -30, 0)), 0.21, 0.3, 4); spike("KitRefX", ("Ref",) * 3, Vector((100, -30, 0)), 0.21, 0.3, 4)

# ---------------------------------------------------------------- to Blender objects, checks, render, export
for ob in list(bpy.data.objects): bpy.data.objects.remove(ob, do_unlink=True)
sc = bpy.context.scene; mats = {}; tris = {}
for (p, tone), (V, F) in G.items():
    name = f"{p}_{tone}" if not p.startswith("KitRef") else p
    me = bpy.data.meshes.new(name); me.from_pydata(V, [], F); me.validate()
    for pl in me.polygons: pl.use_smooth = False
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob)
    if tone not in mats:
        m = bpy.data.materials.new("K4_" + tone); m.use_nodes = True; h = PAL[tone]
        rgba = tuple((int(h[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5)) + (1,)
        next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED").inputs["Base Color"].default_value = rgba; m.diffuse_color = rgba; mats[tone] = m
    me.materials.append(mats[tone])
    if not p.startswith("KitRef"): tris[p] = tris.get(p, 0) + len(me.polygons)
total = sum(tris.values())
for p in PROPS: print(f"{p:10s} {tris[p]:5d} tris")
print("TOTAL", total, "objects", len(G))
assert total < 7500 and max(tris.values()) < 1500, "kit over budget"          # self-check: phone budget for the unique meshes
assert all(len(V) for V, F in G.values())
json.dump({"step": STEP, "props": PROPS, "tris": tris, "palette": PAL}, open(os.path.join(HERE, "GemKit4.json"), "w"), indent=1)

os.makedirs(os.path.join(HERE, "gate"), exist_ok=True)
cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
sc.render.engine = "BLENDER_WORKBENCH"; sh = sc.display.shading; sh.light = "FLAT"; sh.color_type = "MATERIAL"
sc.world = sc.world or bpy.data.worlds.new("W"); sc.display.shading.background_type = "VIEWPORT"; sc.display.shading.background_color = (1, 0, 1)
sc.render.film_transparent = False; sc.view_settings.view_transform = "Standard"
cam.data.type = "ORTHO"; sc.render.resolution_x = sc.render.resolution_y = 420
for i, p in enumerate(PROPS):
    vs = [Vector(v) for (q, t), (V, F) in G.items() if q == p for v in V]
    lo = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs))); hi = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
    c = (lo + hi) / 2; d = Vector((0.55, -1, 0.45)).normalized()
    cam.location = c + d * 80; cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler(); cam.data.ortho_scale = (hi - lo).length * 1.05
    sc.render.filepath = os.path.join(HERE, "gate", f"k4_{i:02d}_{p}.png"); bpy.ops.render.render(write_still=True)
bpy.data.objects.remove(cam, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, "GemKit4.glb"), export_format="GLB", export_yup=True, export_apply=True)
print("glb", os.path.getsize(os.path.join(HERE, "GemKit4.glb")))
