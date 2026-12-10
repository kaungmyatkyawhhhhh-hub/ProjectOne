# POLARIS COMPASS VFX (North Star VFX v2, 10 Dec 2026, worker north-star), skill roblox-3d-model-from-sheet.
# From sheet/polaris_sheet_gemini_v1.jpg (parts, FRONT/SIDE views) + sheet/polaris_assembled_gemini_v1.jpg (assembly,
# timing) + sheet/build_spec.json; silhouettes measured by analyse_sheet.py (gate/sheet_measure.json, gate/mask_*.png).
# Where the sheet and Gemini's numbers disagree the SHEET wins (it is what the founder approved):
#   star diagonals 0.80 of the long rays (spec said 0.45), symmetric star; star depth = sheet side 0.183 x height;
#   ring bands 0.75..0.95 of the radius (spec 0.18 studs was a thin wire); RING_B has 12 red notches (spec said 8).
# Run: "C:/Program Files/Blender Foundation/Blender 3.6/blender.exe" -b --python build_polaris.py
# Frame: built FACE-ON in Blender's XZ plane, Blender -Y = the FRONT (the side the camera sees: behind the player, the
# star faces away from the back). Roblox: Blender X = X, Blender Z = Y. SIGIL is built flat (XY plane, +Z up).
# Units = studs at the spec size (STAR 4.2 tall); NorthStarFX scales the whole set to the body.
# Every piece is a closed solid; one object per colour/material region (= one MeshPart each), all at the glb origin.
# Low-poly faceted (owner rule for VFX/props): big flat facets, flat shaded, no textures, no SurfaceAppearance.
import bpy, bmesh, math, json, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'mesh')
os.makedirs(OUT, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

COL = {'light': '#FFF3C4', 'main': '#FFC94D', 'deep': '#8A5A12', 'ice': '#CFEFFF', 'white': '#FFFFFF', 'red': '#E0263A'}


def mat(name, hexc, emit=0.0):
    m = bpy.data.materials.get(name)
    if m:
        return m
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    c = tuple((int(hexc[i:i + 2], 16) / 255) ** 2.2 for i in (1, 3, 5))
    bsdf.inputs['Base Color'].default_value = (*c, 1)
    bsdf.inputs['Roughness'].default_value = 0.5
    if emit:
        bsdf.inputs['Emission'].default_value = (*c, 1)
        bsdf.inputs['Emission Strength'].default_value = emit
    return m


def make(name, verts, faces, colour, emit=0.0):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], [], faces)
    bm = bmesh.new()
    bm.from_mesh(me)
    # (no remove_doubles: the shells of one object must stay apart; each shell's indices are exact)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    for p in me.polygons:
        p.use_smooth = False
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    ob.data.materials.append(mat(name + '_M', COL[colour], emit))
    ob['colour'] = COL[colour]
    ob['neon'] = emit > 0
    return ob


def merge_solids(name, solids, colour, emit=0.0):
    """solids: list of (verts, faces); one object of several closed shells"""
    V, F = [], []
    for vs, fs in solids:
        o = len(V)
        V += vs
        F += [[i + o for i in f] for f in fs]
    return make(name, V, F, colour, emit)


def P(x, z, y=0.0):  # face-on point: x right, z up, y depth (-y = front)
    return Vector((x, y, z))


# ---------------- STAR: 8-point compass star, every ray split down its ridge into a light and a main half ----------
H = 4.2
R = H / 2
L_LONG, L_DIAG = 1.0 * R, 0.80 * R  # sheet: diagonals 0.80 of the long rays
RI = 0.43 * R  # valley radius (sheet fill 0.297 -> 0.431)
D = 0.183 * H  # depth front-to-back at the hub (sheet side view)
cF, cB = P(0, 0, -D / 2), P(0, 0, D / 2)
light, main = [], []
for k in range(8):
    a = math.radians(90 - 45 * k)  # k=0 north, clockwise seen from the front
    L = L_LONG if k % 2 == 0 else L_DIAG
    tip = P(L * math.cos(a), L * math.sin(a))
    for side, bucket in ((-1, light), (1, main)):  # the half counter-clockwise of the ridge = light (sun from top-left)
        av = a - side * math.radians(22.5)
        v = P(RI * math.cos(av), RI * math.sin(av))
        # closed tetra: front facet, back facet, two inner walls (shared with the neighbour, hidden inside the star)
        bucket.append(([cF, cB, tip, v], [[0, 2, 3], [1, 3, 2], [0, 1, 2], [0, 3, 1]]))
make_star_light = merge_solids('NSC_StarLight', light, 'light')
make_star_main = merge_solids('NSC_StarMain', main, 'main')

# ---------------- CORE: octagonal gem (pointy top like the sheet), ice body + white Neon table ----------------
CR = 0.5
gird = [P(CR * math.sin(math.radians(45 * i)), CR * math.cos(math.radians(45 * i))) for i in range(8)]
TR, TY, BY = 0.30, -0.30, 0.30  # table radius, table depth (front), back point
table = [P(TR * math.sin(math.radians(45 * i)), TR * math.cos(math.radians(45 * i)), TY) for i in range(8)]
v = gird + table + [P(0, 0, BY)]
f = []
for i in range(8):
    j = (i + 1) % 8
    f.append([i, j, 8 + j, 8 + i])  # crown facet
    f.append([j, i, 16])  # pavilion to the back point
f.append([8 + i for i in range(8)][::-1])  # table face (covered by the Neon cap)
make('NSC_Core', v, f, 'ice')
cap_t = 0.05
c0 = [P(p.x * 0.98, p.z * 0.98, TY + 0.001) for p in table]
c1 = [P(p.x * 0.98, p.z * 0.98, TY - cap_t) for p in table]
fc = [[i for i in range(8)], [8 + i for i in range(8)][::-1]] + [[i, (i + 1) % 8, 8 + (i + 1) % 8, 8 + i] for i in range(8)]
make('NSC_CoreGlow', c0 + c1, fc, 'white', emit=2.0)


# ---------------- RINGS: 16-segment faceted bands (hexagonal section), notches as their own solids ----------------
def band(R_out, inner_k, outer_k, depth, seg, a0=0.0, a1=2 * math.pi, closed=True):
    ri, ro = R_out * inner_k, R_out * outer_k
    rm = (ri + ro) / 2
    prof = [(ri, -depth * 0.25), (rm, -depth / 2), (ro, -depth * 0.25), (ro, depth * 0.25), (rm, depth / 2), (ri, depth * 0.25)]
    n = seg if closed else seg + 1
    V = []
    for s in range(n):
        a = a0 + (a1 - a0) * s / seg
        for r, y in prof:
            V.append(P(r * math.sin(a), r * math.cos(a), y))
    F = []
    for s in range(seg if closed else seg):
        t = (s + 1) % n
        for q in range(6):
            q2 = (q + 1) % 6
            F.append([s * 6 + q, s * 6 + q2, t * 6 + q2, t * 6 + q])
    if not closed:
        F.append([q for q in range(6)][::-1])
        F.append([seg * 6 + q for q in range(6)])
    return V, F


def pyramid(a, r_base, r_tip, w, depth):  # a notch pointing outward at angle a (from north, clockwise)
    ux, uz = math.sin(a), math.cos(a)
    tx, tz = math.cos(a), -math.sin(a)  # tangent
    b = [P(r_base * ux + s * w * tx, r_base * uz + s * w * tz, d * depth) for s, d in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
    tip = P(r_tip * ux, r_tip * uz)
    return b + [tip], [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4], [3, 2, 1, 0]]


RA = 5.5 / 2
DA = 0.35
make('NSC_RingA', *band(RA, 0.75, 0.94, DA, 16), 'main')
# bezel studs: a point out (to the full 5.5) and a small one in, at every 45 deg (sheet: studs both sides of the band)
merge_solids('NSC_RingANotch', [pyramid(math.radians(45 * i), RA * 0.90, RA * 1.0, 0.13, DA * 0.42) for i in range(8)]
             + [pyramid(math.radians(45 * i), RA * 0.79, RA * 0.67, 0.14, DA * 0.4) for i in range(8)], 'light')

RB = 4.6 / 2
DB = 0.22  # (founder 10 Dec, Studio hold) thinner: band 0.80-0.95, depth 0.32 -> 0.22, so its red notches stop crossing the star
make('NSC_RingB', *band(RB, 0.80, 0.95, DB, 16), 'main')
blocks = []
for i in range(12):  # candy-red bands wrapped round the ring (sheet: 12)
    a = math.radians(30 * i)
    w = math.radians(5)
    blocks.append(band(RB * 1.0, 0.785, 0.965, DB * 1.18, 2, a - w, a + w, closed=False))
merge_solids('NSC_RingBNotch', blocks, 'red')

# ---------------- SHARD: kite blade (sheet: widest at 78% down), gold body + white Neon core poking out front --------
SH, SW, SD = 1.2, 0.468 * 1.2, 0.233 * 1.2
yw = SH / 2 - 0.78 * SH  # height of the widest row (from the centre)


def kite(k, dk, dy=0.0):
    return [P(0, SH / 2 * k), P(-SW / 2 * k, yw * k), P(0, -SH / 2 * k), P(SW / 2 * k, yw * k), P(0, yw * k, -SD / 2 * dk + dy), P(0, yw * k, SD / 2 * dk + dy)], \
        [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4], [1, 0, 5], [2, 1, 5], [3, 2, 5], [0, 3, 5]]


make('NSC_Shard', *kite(1.0, 1.0), 'main')
make('NSC_ShardCore', *kite(0.62, 1.08), 'white', emit=2.0)  # pokes just past the gold faces (sheet side 0.233)

# ---------------- SIGIL: flat floor compass ring (XY plane, +Z up), 8 inward ticks, a Neon N at north ----------------
SR, ST = 3.0, 0.08


def flat(R_out, ik, ok, seg, t):
    ri, ro = R_out * ik, R_out * ok
    V = []
    for s in range(seg):
        a = 2 * math.pi * s / seg
        for r, z in ((ri, 0), (ro, 0), (ro, t), (ri, t)):
            V.append(Vector((r * math.sin(a), r * math.cos(a), z)))
    F = []
    for s in range(seg):
        u = (s + 1) % seg
        for q in range(4):
            q2 = (q + 1) % 4
            F.append([s * 4 + q, u * 4 + q, u * 4 + q2, s * 4 + q2])
    return V, F


ring = flat(SR, 0.77, 0.98, 24, ST)
ticks = []
for i in range(8):
    if i == 0:
        continue  # north carries the N
    a = math.radians(45 * i)
    ux, uy, tx, ty = math.sin(a), math.cos(a), math.cos(a), -math.sin(a)
    r0, r1, w = (SR * 0.80, SR * 0.60, 0.24) if i % 2 == 0 else (SR * 0.80, SR * 0.69, 0.19)  # cardinals long, diagonals short (sheet)
    base = [Vector((r0 * ux + s * w * tx, r0 * uy + s * w * ty, z)) for z in (0, ST * 1.4) for s in (-1, 1)]
    tip = [Vector((r1 * ux, r1 * uy, z)) for z in (0, ST * 1.4)]
    V = base + tip  # 0,1 bottom base; 2,3 top base; 4 tip bottom; 5 tip top
    ticks.append((V, [[0, 1, 4], [3, 2, 5], [0, 2, 3, 1], [1, 3, 5, 4], [4, 5, 2, 0]]))
merge_solids('NSC_Sigil', [ring] + ticks, 'main')


def box(cx, cy, w, h, ang, t0, t1):  # a stroke of the N, centred, rotated in the plane
    ca, sa = math.cos(ang), math.sin(ang)
    pts = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)]
    V = [Vector((cx + x * ca - y * sa, cy + x * sa + y * ca, z)) for z in (t0, t1) for x, y in pts]
    return V, [[3, 2, 1, 0], [4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]


NY, NH, NW, SWd = 2.05, 0.66, 0.74, 0.16  # (sheet: the N stands just inside the band)
diag = math.atan2(NH - SWd, NW - SWd)
merge_solids('NSC_SigilN', [box(-NW / 2 + SWd / 2, NY, SWd, NH, 0, 0, ST * 1.8), box(NW / 2 - SWd / 2, NY, SWd, NH, 0, 0, ST * 1.8),
                            box(0, NY, math.hypot(NH, NW - SWd), SWd, -diag, 0, ST * 1.8)], 'white', emit=2.0)

# ---------------- report + export ----------------
rep = {}
tot = 0
for ob in scene.objects:
    me = ob.data
    bm = bmesh.new()
    bm.from_mesh(me)
    open_e = sum(1 for e in bm.edges if not e.is_manifold)
    vol = bm.calc_volume(signed=True)
    bm.free()
    tris = len(me.polygons)
    tot += tris
    xs = [v.co for v in me.vertices]
    size = [round(max(c[i] for c in xs) - min(c[i] for c in xs), 3) for i in range(3)]
    rep[ob.name] = {'tris': tris, 'open_edges': open_e, 'signed_volume': round(vol, 4), 'size_xyz': size,
                    'colour': ob['colour'], 'neon': bool(ob['neon'])}
rep['_total_tris'] = tot
json.dump(rep, open(os.path.join(HERE, 'gate', 'build_report.json'), 'w'), indent=1)
print(json.dumps(rep, indent=1))
# silhouettes for the gate: every tri projected to the sheet's view (front = XZ, sigil = top XY)
proj = {}
for ob in scene.objects:
    me = ob.data
    top = ob.name.startswith('NSC_Sigil')
    proj[ob.name] = [[[v.co.x, v.co.y] if top else [v.co.x, v.co.z] for v in (me.vertices[i] for i in p.vertices)] for p in me.polygons]
    proj[ob.name + '|side'] = [[[v.co.y, v.co.z] for v in (me.vertices[i] for i in p.vertices)] for p in me.polygons]
json.dump(proj, open(os.path.join(HERE, 'gate', 'proj.json'), 'w'))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'polaris.blend'))
for ob in scene.objects:
    ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, 'PolarisCompass.glb'), use_selection=True, export_apply=True)
