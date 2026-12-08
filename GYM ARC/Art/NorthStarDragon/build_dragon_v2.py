# NORTH STAR serpent dragon, Blender build (8 Dec 2026, worker north-star-pack).
# Sheet: sheet/turnaround.png (ChatGPT; Gemini image service was down). 1 unit = 100 sheet px.
# Pieces (one object each, separate MeshParts in Roblox): Head, Seg01..Seg12 (Seg01 = behind the head), Tail,
# + Neon glow pieces Head_Glow (whisker star tips) and Tail_Glow (tail star) that ride with their owner.
# Axes: spine along +Y (head forward = +Y, glTF -Z = Roblox LookVector), back/gems = +Z (Roblox +Y).
# Low-poly faceted (owner rule for creatures/props): 8-sided rings, staggered, flat shaded, one palette texture.
# Measured from the side view (gem centres = segment centres, from the head): x 1185 1093 990 873 770 669 568 470 378
# 293 213 149 px; body diameters (gem cap removed) ~1.0 .. 0.34; tail star tip at x 13; nose at x 1511.
import bpy, bmesh, math, os, json, random
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__)) if '__file__' in globals() else r'D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\NorthStarDragon'
random.seed(7)

# ---------- palette texture (one image, every face UV'd to a swatch) ----------
PAL = {
    # v2 PEPPERMINT (owner 8 Dec: "the north star serpent should have the pepermint color"): candy white + bold candy
    # red, mint only as tiny accents, gold only on the horn tips + the forehead star
    'white': (0.975, 0.965, 0.95), 'white2': (0.90, 0.89, 0.88), 'gold': (0.95, 0.74, 0.20), 'gold2': (0.80, 0.56, 0.10),
    'red': (0.86, 0.06, 0.12), 'red2': (0.68, 0.03, 0.08), 'emerald': (0.30, 0.90, 0.64), 'ruby': (0.80, 0.05, 0.16),
    'eye': (0.40, 1.00, 0.75), 'glow': (0.75, 1.0, 0.88), 'dark': (0.30, 0.05, 0.08),
}
NAMES = list(PAL)
SW = 8  # px per swatch


def palette_image():
    w = SW * len(NAMES)
    img = bpy.data.images.get('NSD_Palette2') or bpy.data.images.new('NSD_Palette2', w, SW)
    px = []
    for _y in range(SW):
        for n in NAMES:
            c = PAL[n]
            for _x in range(SW):
                px += [c[0], c[1], c[2], 1.0]
    img.pixels = px
    img.filepath_raw = os.path.join(HERE, 'mesh', 'nsd_palette_v2.png')
    img.file_format = 'PNG'
    os.makedirs(os.path.join(HERE, 'mesh'), exist_ok=True)
    img.save()
    return img


def uv_of(name):
    i = NAMES.index(name)
    return ((i + 0.5) / len(NAMES), 0.5)


def material(img):
    m = bpy.data.materials.get('NSD_Mat2') or bpy.data.materials.new('NSD_Mat2')
    m.use_nodes = True
    nt = m.node_tree
    bsdf = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    tex = next((n for n in nt.nodes if n.type == 'TEX_IMAGE'), None) or nt.nodes.new('ShaderNodeTexImage')
    tex.image = img
    tex.interpolation = 'Closest'
    nt.links.new(tex.outputs[0], bsdf.inputs[0])
    return m


class Mesh:
    """collects faces with a colour name each"""
    def __init__(self):
        self.v, self.f = [], []

    def add_v(self, p):
        self.v.append(Vector(p))
        return len(self.v) - 1

    def face(self, idx, col):
        self.f.append((list(idx), col))

    def merge(self, other, mat=Matrix()):
        o = len(self.v)
        self.v += [mat @ p for p in other.v]
        self.f += [([i + o for i in idx], c) for idx, c in other.f]

    def build(self, name, mat_, coll):
        me = bpy.data.meshes.new(name)
        bm = bmesh.new()
        vs = [bm.verts.new(p) for p in self.v]
        uvl = bm.loops.layers.uv.new('UVMap')
        for idx, col in self.f:
            try:
                f = bm.faces.new([vs[i] for i in idx])
            except ValueError:
                continue
            for lp in f.loops:
                lp[uvl].uv = uv_of(col)
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        bm.to_mesh(me)
        bm.free()
        for p in me.polygons:
            p.use_smooth = False
        me.materials.append(mat_)
        ob = bpy.data.objects.new(name, me)
        coll.objects.link(ob)
        return ob


def jitter(p, amt):
    return p + Vector((random.uniform(-amt, amt), random.uniform(-amt, amt), random.uniform(-amt, amt)))


def ring(c, r, sides, phase, rz=None, jit=0.0):
    rz = rz if rz is not None else r
    out = []
    for k in range(sides):
        a = phase + 2 * math.pi * k / sides
        out.append(jitter(Vector((math.cos(a) * r, 0, math.sin(a) * rz)) + c, jit * r))
    return out


def tube(m, rings, colfn, cap0=None, cap1=None):
    """rings: list of vertex lists (same count, alternate rings staggered). colfn(ring_i, k, centre) -> colour"""
    ids = [[m.add_v(p) for p in rg] for rg in rings]
    n = len(rings[0])
    for i in range(len(ids) - 1):
        a, b = ids[i], ids[i + 1]
        for k in range(n):
            k2 = (k + 1) % n
            cen = (m.v[a[k]] + m.v[a[k2]] + m.v[b[k]] + m.v[b[k2]]) / 4
            col = colfn(i, k, cen)
            # staggered rings: split each quad so the facets read as triangles
            if i % 2 == 0:
                m.face([a[k], a[k2], b[k]], col)
                m.face([a[k2], b[k2], b[k]], col)
            else:
                m.face([a[k], b[k2], b[k]], col)
                m.face([a[k], a[k2], b[k2]], col)
    if cap0:
        m.face(list(reversed(ids[0])), cap0)
    if cap1:
        m.face(ids[-1], cap1)
    return ids


def spike(m, base, s, length, rake=0.12):
    """sharp dorsal spike (sheet v2: an upright faceted cone, white with a red tip): 6 sides, a red band on its top third"""
    n = 6
    r = s * 0.5
    b = [m.add_v(base + Vector((math.cos(2 * math.pi * k / n) * r * 0.85, math.sin(2 * math.pi * k / n) * r, -0.06))) for k in range(n)]
    mid = [m.add_v(base + Vector((math.cos(2 * math.pi * k / n + 0.52) * r * 0.36, math.sin(2 * math.pi * k / n + 0.52) * r * 0.42 - length * rake * 0.6, length * 0.6))) for k in range(n)]
    tip = m.add_v(base + Vector((0, -length * rake, length)))
    for k in range(n):
        k2 = (k + 1) % n
        m.face([b[k], b[k2], mid[k]], 'white' if k % 2 else 'white2')
        m.face([b[k2], mid[k2], mid[k]], 'white2' if k % 2 else 'white')
        m.face([mid[k], mid[k2], tip], 'red' if k % 2 else 'red2')


def mint_gem(m, c, s, out):
    """small mint diamond (bipyramid) set into the joint, pointing out along 'out'"""
    up = Vector((0, 0, 1)) if abs(out.z) < 0.9 else Vector((1, 0, 0))
    u = out.cross(up).normalized()
    v = out.cross(u).normalized()
    rg = [m.add_v(c + (u * math.cos(a) * 0.55 + v * math.sin(a)) * s) for a in (0, 1.571, 3.142, 4.712)]
    tip = m.add_v(c + out * s * 0.7)
    for k in range(4):
        m.face([rg[k], rg[(k + 1) % 4], tip], 'emerald')


def gem(m, base, s):
    """gold plinth + emerald bipyramid on top of a segment (base = point on the back)"""
    pl = [base + Vector((math.cos(a) * s * 0.95, math.sin(a) * s * 0.95, 0)) for a in (0.785, 2.356, 3.927, 5.498)]
    pt = [base + Vector((math.cos(a) * s * 0.8, math.sin(a) * s * 0.8, s * 0.32)) for a in (0.785, 2.356, 3.927, 5.498)]
    a = [m.add_v(p - Vector((0, 0, s * 0.3))) for p in pl]
    b = [m.add_v(p) for p in pt]
    for k in range(4):
        k2 = (k + 1) % 4
        m.face([a[k], a[k2], b[k2], b[k]], 'gold')
    mid = [m.add_v(base + Vector((math.cos(t) * s * 0.7, math.sin(t) * s * 0.7, s * 0.5))) for t in (0, 1.571, 3.142, 4.712)]
    top = m.add_v(base + Vector((0, 0, s * 0.85)))
    for k in range(4):
        k2 = (k + 1) % 4
        m.face([mid[k], mid[k2], top], 'emerald')
    m.face(list(reversed(b)), 'gold')
    # the lower half of the gem sits inside the plinth: no faces there


# ---------- body segments ----------
# from the head: length (units) and diameter (units), measured + smoothed
# segment centres = the sheet's gem centres (px), neck at x 1231; joints at the midpoints between centres
GEM_PX = [1185, 1093, 990, 873, 770, 669, 568, 470, 378, 293, 213, 149]
NECK_PX = 1231
_J = [NECK_PX] + [(GEM_PX[i] + GEM_PX[i + 1]) / 2 for i in range(11)] + [GEM_PX[11] - (GEM_PX[10] - GEM_PX[11]) / 2]
SEG_LEN = [(_J[i] - _J[i + 1]) / 100 for i in range(12)]
SEG_Y = [(GEM_PX[i] - NECK_PX) / 100 for i in range(12)]
# the sheet's spine sags a little toward the tail (centre row 298 px at the neck -> 314 px at Seg12)
SEG_Z = [-0.01 * k * 1.3 for k in range(12)]
HEAD_K = (1511 - NECK_PX) / 310  # head profile below was measured from x 1200; squeeze it to start at the neck
SEG_D = [1.19, 1.22, 1.17, 1.19, 1.10, 1.09, 1.02, 1.00, 0.85, 0.72, 0.58, 0.45]  # side view, ends taper to 0.9
WIDE = 1.15  # top view says fatter than the side (sheet views disagree): split the difference
STRIPED = [True] * 12  # v2: every segment is a peppermint stick


SPIKE_PX = [1185, 1090, 986, 883, 780, 679, 579, 479, 386, 298, 220, 153]  # v2 sheet spike tips (x px), Seg01..Seg12


def segment(i):
    L, D = SEG_LEN[i] * 1.05, SEG_D[i]
    Dn = SEG_D[i + 1] if i + 1 < 12 else D * 0.8
    r0, r1 = D / 2, (D + Dn) / 4  # front radius, back radius (taper)
    m = Mesh()
    ys = [L / 2 - L * k / 6 for k in range(7)]
    def rad(y):
        f = (L / 2 - y) / L  # 0 front .. 1 back: barrel bulge, taper toward the back
        base = r0 + (r1 - r0) * f
        return base * (0.92 + 0.14 * math.sin(math.pi * f))
    rings = [[Vector((p.x * WIDE, p.y, p.z)) for p in ring(Vector((0, y, 0)), rad(y), 8, (k % 2) * math.pi / 8 + math.pi / 8, jit=0.035)] for k, y in enumerate(ys)]
    def col(ri, k, cen):
        if not STRIPED[i]:
            return 'white' if (k + ri) % 3 else 'white2'
        # candy-cane: two diagonal bands that step one facet round per ring (whole facet runs, paper-craft look)
        return 'red' if ((k + ri + 2 * i) % 4) < 2 else 'white'  # v2: two bold helix bands (peppermint stick)
    tube(m, rings, col, cap0='white2', cap1='white2')  # v2: no joint rims (sheet v2 has none; saves ~900 tris)
    # spike tip where the v2 sheet draws it (SPIKE_PX, measured), sheet px -> units: (px - 15) / 99.7 - 12.16
    ln = 0.42 * max(D, 0.5)
    ty = (SPIKE_PX[i] - 15) / 99.7 - 12.16 - SEG_Y[i]
    spike(m, Vector((0, ty + ln * 0.12, (r0 + r1) / 2 * 0.95)), 0.55 * max(D, 0.55), ln)
    for sx in (-1, 1):
        mint_gem(m, Vector((sx * r0 * WIDE * 0.98, L / 2 - 0.06, 0)), 0.16 * max(D, 0.6), Vector((sx, 0, 0)))
    return m, L


# ---------- tail ----------
def tail():
    m = Mesh()
    r0 = SEG_D[-1] / 2 * 0.8
    ys = [0.35, 0.1, -0.15, -0.35]
    rs = [r0, r0 * 0.7, r0 * 0.4, r0 * 0.12]
    rings = [ring(Vector((0, y, 0)), r, 6, (k % 2) * math.pi / 6, jit=0.04) for k, (y, r) in enumerate(zip(ys, rs))]
    tube(m, rings, lambda ri, k, c: 'red' if (k + ri) % 3 == 0 else 'white', cap0='white', cap1='white')
    rr = [ring(Vector((0, 0.37, 0)), r0 * 1.02, 6, 0), ring(Vector((0, 0.25, 0)), r0 * 1.08, 6, math.pi / 6)]
    tube(m, rr, lambda ri, k, c: 'red')
    # sharp gold 4-point star blade at the tip (thin, long points)
    star4(m, Vector((0, -0.12, 0)), 0.57, 'gold', 0.06, inner=0.30)
    return m, 0.7


def star4(m, c, size, col, thick=0.08, axis='x', inner=0.22):
    """4-point star, flat-ish double pyramid, facing +-X (seen in side view)"""
    pts = []
    for k in range(8):
        a = k * math.pi / 4
        rr = size if k % 2 == 0 else size * inner
        pts.append(Vector((0, math.cos(a) * rr, math.sin(a) * rr)))
    if axis == 'z':
        pts = [Vector((p.y, p.z, 0)) for p in pts]
    ids = [m.add_v(c + p) for p in pts]
    n = Vector((thick, 0, 0)) if axis == 'x' else Vector((0, 0, thick))
    f, b = m.add_v(c + n), m.add_v(c - n)
    for k in range(8):
        k2 = (k + 1) % 8
        m.face([ids[k], ids[k2], f], col)
        m.face([ids[k2], ids[k], b], col)


def tail_glow():
    m = Mesh()
    star4(m, Vector((0, 0, 0)), 0.28, 'glow', 0.03)
    return m


# ---------- head (neck joint at y=0, snout to +y) ----------
# side profile (sheet px -> units from the neck x=1200, centre line y=300): (y_along, top, bottom, half_width)
# measured from the sheet's white skull (x 1240..1511 px; along = (x - 1231)/100, z = (300 - y)/100); y is divided by
# HEAD_K because the head mesh is squeezed by HEAD_K at the end of head()
_HP = [(0.00, 0.55, -0.45, 0.55), (0.90, 0.95, -0.05, 0.58), (1.30, 1.08, 0.00, 0.56), (1.70, 0.80, 0.00, 0.50),
       (2.10, 0.72, -0.02, 0.42), (2.50, 0.55, -0.06, 0.30), (2.70, 0.45, -0.04, 0.24), (2.80, 0.30, 0.05, 0.15)]
HEAD_PROF = [(a / ((1511 - 1231) / 310), t, bo, hw) for a, t, bo, hw in _HP]


def head():
    m = Mesh()
    rings = []
    for k, (y, top, bot, hw) in enumerate(HEAD_PROF):
        cz, rz = (top + bot) / 2, (top - bot) / 2
        rg = []
        for j in range(8):
            a = (k % 2) * math.pi / 8 + 2 * math.pi * j / 8
            x = math.cos(a) * hw
            z = cz + math.sin(a) * rz
            # flatten the top into a brow plane and the underside into a jaw line (faceted dragon skull)
            if math.sin(a) > 0.6: z = cz + rz * (0.92 + 0.08 * math.sin(a))
            rg.append(jitter(Vector((x, y, z)), 0.02))
        rings.append(rg)
    def col(ri, k, cen):
        return 'white' if cen.z > -0.02 or ri < 2 else 'white2'
    tube(m, rings, col, cap0='white', cap1='white')
    # lower jaw: wedge under the snout
    jaw = [Vector((x, y, z)) for (x, y, z) in [(-0.36, 1.50, -0.02), (0.36, 1.50, -0.02), (0.20, 3.00, 0.00), (-0.20, 3.00, 0.00),
                                             (-0.28, 1.60, -0.14), (0.28, 1.60, -0.14), (0.14, 2.85, -0.12), (-0.14, 2.85, -0.12)]]
    j = [m.add_v(p) for p in jaw]
    for q, c in [((0, 1, 2, 3), 'dark'), ((4, 7, 6, 5), 'white2'), ((0, 4, 5, 1), 'white'), ((1, 5, 6, 2), 'white'),
                 ((2, 6, 7, 3), 'white'), ((3, 7, 4, 0), 'white')]:
        m.face([j[i] for i in q], c)
    # nostril ridge + nose tip
    nt = m.add_v(Vector((0, 3.22, 0.18)))
    last = list(range(len(m.v) - 9 - 8, len(m.v) - 9))  # not used for topology; tip cap made by cap1
    # eyes: emerald wedges set in the side of the skull at the brow
    for s in (-1, 1):
        e = [m.add_v(Vector((s * 0.50, 1.72, 0.55))), m.add_v(Vector((s * 0.43, 2.22, 0.42))), m.add_v(Vector((s * 0.46, 1.88, 0.30))),
             m.add_v(Vector((s * 0.58, 1.95, 0.45)))]
        m.face([e[0], e[3], e[1]] if s > 0 else [e[0], e[1], e[3]], 'eye')
        m.face([e[1], e[3], e[2]] if s > 0 else [e[1], e[2], e[3]], 'eye')
        m.face([e[2], e[3], e[0]] if s > 0 else [e[2], e[0], e[3]], 'eye')
    # horns + mane: traced from the sheet's side view (mane_trace.json), added after the squeeze (see fan())
    # forehead: a PEPPERMINT SWIRL DISC (6 curved red wedges on white, faceted 24-gon), tilted to face forward-up,
    # with a small gold star + ruby on it
    c = Vector((0, 1.86, 1.02))
    nrm = Vector((0, 0.78, 0.62))
    ex, ey = Vector((1, 0, 0)), Vector((0, -0.62, 0.78))
    DR, NS = 0.50, 36
    def P(rad, ang, lift):
        return c + nrm * lift + (ex * math.cos(ang) + ey * math.sin(ang)) * rad
    RAD = [1.0, 0.72, 0.46, 0.22]      # 4 rings, each turned a little further: the wedges curl like the candy's swirl
    TW = [0.0, 0.30, 0.66, 1.10]
    LIFT = [0.0, 0.025, 0.045, 0.06]
    rings = [[m.add_v(P(DR * RAD[q], 2 * math.pi * k / NS + TW[q], LIFT[q])) for k in range(NS)] for q in range(4)]
    cen = m.add_v(c + nrm * 0.07)
    back = m.add_v(c - nrm * 0.10)
    def wcol(k):
        return 'red' if (k // 3) % 2 == 0 else 'white'   # 12 sectors: 6 red wedges
    for q in range(3):
        A, B = rings[q], rings[q + 1]
        for k in range(NS):
            k2 = (k + 1) % NS
            m.face([A[k], A[k2], B[k2], B[k]], wcol(k))
    for k in range(NS):
        k2 = (k + 1) % NS
        m.face([rings[3][k], rings[3][k2], cen], wcol(k))
        m.face([rings[0][k2], rings[0][k], back], 'white2')
    c = c + nrm * 0.07
    pts = []
    for k in range(10):
        a = math.pi / 2 + k * math.pi / 5
        rr = 0.26 if k % 2 == 0 else 0.11
        # tilted back ~50 deg so it lies on the brow facing forward-up (sheet side view shows the star's face)
        pts.append(c + Vector((math.cos(a) * rr, -math.sin(a) * rr * 0.62, math.sin(a) * rr * 0.78)))
    ids = [m.add_v(p) for p in pts]
    nrm = Vector((0, 0.78, 0.62))
    front = m.add_v(c + nrm * 0.10)
    back = m.add_v(c - nrm * 0.04)
    for k in range(10):
        k2 = (k + 1) % 10
        m.face([ids[k], ids[k2], front], 'gold' if k % 2 else 'gold2')
        m.face([ids[k2], ids[k], back], 'gold2')
    rb = [m.add_v(c + nrm * 0.09 + Vector((math.cos(a) * 0.07, -math.sin(a) * 0.07 * 0.62, math.sin(a) * 0.07 * 0.78))) for a in (0, 1.571, 3.142, 4.712)]
    rt = m.add_v(c + nrm * 0.18)
    for k in range(4):
        m.face([rb[k], rb[(k + 1) % 4], rt], 'ruby')
    # whiskers: thin 4-sided gold tubes from the snout sides, curling down and back
    tips = []
    for s in (-1, 1):
        P = {-1: [(1.97, -0.02), (1.60, -0.28), (1.38, -0.62), (1.28, -0.93)], 1: [(2.40, -0.05), (2.30, -0.30), (2.16, -0.55), (2.02, -0.80)]}[s]
        path = [Vector((s * (0.22 + 0.08 * t), y / HEAD_K, z)) for t, (y, z) in enumerate(P)]
        prev = None
        for t, p in enumerate(path):
            d = (path[min(t + 1, 3)] - path[max(t - 1, 0)]).normalized()
            u = d.cross(Vector((1, 0, 0))).normalized()
            w = d.cross(u).normalized()
            r = 0.05 * (1 - 0.25 * t)
            cur = [m.add_v(p + (u * math.cos(k * 1.571) + w * math.sin(k * 1.571)) * r) for k in range(4)]
            if prev:
                for k in range(4):
                    m.face([prev[k], prev[(k + 1) % 4], cur[(k + 1) % 4], cur[k]], ('white', 'red', 'emerald')[t - 1])
            prev = cur
        # sharp point past the last ring
        d = (path[3] - path[2]).normalized()
        pt = m.add_v(path[3] + d * 0.22)
        for k in range(4):
            m.face([prev[k], prev[(k + 1) % 4], pt], 'emerald')
        tips.append(path[-1] + d * 0.22)
    # fangs: two sharp white fangs hanging from the upper jaw near the snout
    for s in (-1, 1):
        base = [Vector((s * 0.26, 2.55, 0.02)), Vector((s * 0.16, 2.62, 0.02)), Vector((s * 0.22, 2.48, 0.02))]
        b = [m.add_v(Vector((v.x, v.y / HEAD_K, v.z))) for v in base]
        tp = m.add_v(Vector((s * 0.21, 2.56 / HEAD_K, -0.30)))
        for k in range(3):
            m.face([b[k], b[(k + 1) % 3], tp], 'white')
    for v in m.v:
        v.y *= HEAD_K
    fan(m)
    return m, [Vector((t.x, t.y * HEAD_K, t.z)) for t in tips]


def fan(m):
    """gold horn + mane fan, one faceted plate per side, traced from the side view and splayed outward like a frill"""
    from mathutils import geometry
    tr = json.load(open(os.path.join(HERE, 'mane_trace.json')))
    poly = max(tr, key=len)
    for s in (-1, 1):
        def X(y, z, inner):
            x = 0.40 + 0.30 * max(0.0, z - 0.35) + 0.10 * max(0.0, 0.6 - y) + random.uniform(-0.04, 0.04)
            return s * (x - (0.09 if inner else 0.0))
        Z = lambda z: z + 0.45 * max(0.0, z - 0.8)
        outer = [m.add_v(Vector((X(y, z, False), y, Z(z)))) for y, z in poly]
        inner = [m.add_v(Vector((X(y, z, True), y, Z(z)))) for y, z in poly]
        tris = geometry.tessellate_polygon([[Vector((y, z, 0)) for y, z in poly]])
        for n, (i, j, k) in enumerate(tris):
            cy = (poly[i][0] + poly[j][0] + poly[k][0]) / 3
            cz = (poly[i][1] + poly[j][1] + poly[k][1]) / 3
            c = 'gold' if cz > 1.3 else ('white' if cz > 1.0 else ('red' if int((cy * 0.7 + cz + 2) / 0.3) % 2 == 0 else 'white'))  # horns white, gold tips; mane striped
            m.face([outer[i], outer[j], outer[k]] if s > 0 else [outer[k], outer[j], outer[i]], c)
            m.face([inner[k], inner[j], inner[i]] if s > 0 else [inner[i], inner[j], inner[k]], 'white2')
        N = len(poly)
        for i in range(N):
            j = (i + 1) % N
            ez = (poly[i][1] + poly[j][1]) / 2
            m.face([outer[i], outer[j], inner[j], inner[i]], 'gold2' if ez > 1.3 else ('white2' if ez > 1.0 else 'red2'))


def head_glow(tips):
    m = Mesh()
    for t in tips:
        star4(m, t, 0.14, 'glow', 0.02)
    return m


def run():
    scn = bpy.data.scenes.get('NorthStarDragon') or bpy.data.scenes.new('NorthStarDragon')
    if bpy.context.window: bpy.context.window.scene = scn
    coll = scn.collection
    for ob in list(coll.objects):
        bpy.data.objects.remove(ob, do_unlink=True)
    img = palette_image()
    mat = material(img)
    info = {'pieces': []}
    # laid out straight along -Y from the neck (y=0): head forward, segments behind
    hm, tips = head()
    h = hm.build('Head', mat, coll)
    hg = head_glow(tips).build('Head_Glow', mat, coll)
    info['pieces'].append({'name': 'Head', 'len': 0.0})
    for i in range(12):
        sm, L = segment(i)
        ob = sm.build('Seg%02d' % (i + 1), mat, coll)
        ob.location = (0, SEG_Y[i], SEG_Z[i])
        info['pieces'].append({'name': ob.name, 'len': round(SEG_LEN[i], 4), 'y': round(SEG_Y[i], 4)})
    yb = (_J[12] - NECK_PX) / 100
    tm, L = tail()
    t = tm.build('Tail', mat, coll)
    t.location = (0, yb - 0.33, SEG_Z[-1] - 0.01)
    tg = tail_glow().build('Tail_Glow', mat, coll)
    tg.location = (0, (62 - NECK_PX) / 100, SEG_Z[-1] + 0.02)
    info['pieces'].append({'name': 'Tail', 'len': 0.7, 'y': round(yb - 0.33, 4)})
    y = (13 - NECK_PX) / 100 + 1.25
    tris = sum(len(o.data.polygons) for o in coll.objects)
    info['tris'] = tris
    info['length_units'] = round(-(y - 0.35 - 1.25) + 3.22, 3)
    with open(os.path.join(HERE, 'build_info_v2.json'), 'w') as f:
        json.dump(info, f, indent=1)
    print('tris', tris, 'objects', len(coll.objects), 'length', info['length_units'])
    return info


if __name__ == '__main__' or True:
    run()
