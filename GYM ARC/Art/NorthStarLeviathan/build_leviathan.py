# POLARIS LEVIATHAN (23 Dec 2026, lifting): new North Star serpent. Skill: vault roblox-3d-model-from-sheet.
# Shapes: sheet/leviathan_turnaround_gemini.jpg (landmarks.json), sheet/leviathan_parts_gemini.jpg; head = mesh/head_clean.blend (build_head.py).
# Same piece names and frame as the old serpent, so Shared.VFX.DragonAura flies it unchanged: nose +Y, back +Z, neck at the origin.
# On purpose against the sheet: body 1.4x longer and 0.95x as thick, so it can coil round a player.
# Run: blender -b --python build_leviathan.py
import bpy, bmesh, math, json, os, sys
from mathutils import Vector, Matrix
HERE = os.path.dirname(os.path.abspath(__file__)); os.chdir(HERE)
bpy.ops.wm.read_factory_settings(use_empty=True); SC = bpy.context.scene
PX = 72.0; LONG = 1.4; THICK = 0.95; X0 = 1010  # sheet px per unit, neck column
LM = json.load(open('landmarks.json')); NSEG = 16
# ---- measured body line: top of the scales, bottom of the belly (side view), half width (top view)
side = {x: (t, b) for x, mn, t, n2, b in LM['side']}
xs = [1000, 936, 884, 832, 780, 728, 676, 624, 572, 494, 416, 338, 260, 208, 150]
top = [178, 184, 194, 206, 216, 222, 224, 227, 229, 233, 241, 248, 256, 261, 266]
bot = [304, 321, 356, 378, 380, 375, 361, 344, 335, 325, 316, 307, 300, 296, 288]
# top view: nose left at 40, neck at ~222; widths there run over a shorter body: map by share of the length
wx = [222, 260, 310, 362, 414, 466, 518, 570, 622, 674, 726, 778, 815]; ww = [60, 62, 66, 70, 69, 58, 52, 41, 35, 31, 23, 17, 12]
def lerp(xq, X, Y):
    if (xq - X[0]) * (X[-1] - X[0]) <= 0: return Y[0]
    for i in range(len(X) - 1):
        a, b = X[i], X[i + 1]
        if min(a, b) <= xq <= max(a, b):
            t = (xq - a) / (b - a); t = t * t * (3 - 2 * t) * .35 + t * .65; return Y[i] + (Y[i + 1] - Y[i]) * t
    return Y[-1]
LEN = (X0 - 165) / PX * LONG
def sect(s):  # s = units behind the neck -> half width, half height, centre z
    k = min(max(s / LEN, 0), 1); x = X0 - k * (X0 - 165)
    t, b = lerp(x, xs, top), lerp(x, xs, bot); w = lerp(222 + k * 593, wx, ww)
    hh = (b - t) / 2 / PX * THICK; hw = w / PX * THICK * 1.0
    return hw, hh, 0.0
def ring(s, n, grow=1.0, dz=0.0):  # vertex 0 = belly middle; slightly square flanks, flatter belly
    hw, hh, cz = sect(s); out = []
    for i in range(n):
        a = 2 * math.pi * i / n; c, q = -math.cos(a), math.sin(a); p = 2 / 2.25
        out.append(Vector((math.copysign(abs(q) ** p, q) * hw * grow, -s, cz + dz + math.copysign(abs(c) ** p, c) * hh * grow)))
    return out
MATS = {}
def mat(name, col, rough=.5, metal=0.0, img=None, height=None):
    m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; bs = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED')
    bs.inputs['Base Color'].default_value = (*[((c / 255 + .055) / 1.055) ** 2.4 if c > 10 else c / 3295 for c in col], 1); bs.inputs['Roughness'].default_value = rough; bs.inputs['Metallic'].default_value = metal
    if img:
        uv = nt.nodes.new('ShaderNodeUVMap'); uv.uv_map = 'paint'
        t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(HERE + '/' + img); nt.links.new(uv.outputs[0], t.inputs[0]); nt.links.new(t.outputs[0], bs.inputs['Base Color'])
        h = nt.nodes.new('ShaderNodeTexImage'); h.image = bpy.data.images.load(HERE + '/' + height); h.image.colorspace_settings.name = 'Non-Color'; nt.links.new(uv.outputs[0], h.inputs[0])
        bp = nt.nodes.new('ShaderNodeBump'); bp.inputs['Strength'].default_value = .9; bp.inputs['Distance'].default_value = .09; nt.links.new(h.outputs[0], bp.inputs['Height']); nt.links.new(bp.outputs[0], bs.inputs['Normal'])
    MATS[name] = m; return m
mat('skin', (30, 46, 98), img='mesh/paint_body.png', height='mesh/paint_height.png'); mat('gold', (214, 164, 78)); mat('goldlite', (244, 204, 124)); mat('golddeep', (150, 100, 42)); mat('gem', (206, 30, 40)); mat('gemlite', (246, 92, 92)); mat('gemdeep', (128, 12, 26)); mat('ribbon', (186, 22, 34)); mat('snow', (238, 245, 252)); mat('wire', (150, 100, 42))
class B:  # one piece being built
    def __init__(s, name): s.name, s.bm, s.uv = name, bmesh.new(), None; s.uv = s.bm.loops.layers.uv.new('paint'); s.slots = []
    def slot(s, m):
        if m not in s.slots: s.slots.append(m)
        return s.slots.index(m)
    def face(s, vs, m, smooth=True, uvs=None):
        try: f = s.bm.faces.new(vs)
        except ValueError: return None
        f.material_index = s.slot(m); f.smooth = smooth
        if uvs:
            for l, q in zip(f.loops, uvs): l[s.uv].uv = q
        return f
    def shell(s, vs, fs, m, smooth=False):  # closed shell; m = one name or one per face
        v = [s.bm.verts.new(q) for q in vs]; made = [s.face([v[i] for i in f], m if isinstance(m, str) else m[k], smooth) for k, f in enumerate(fs)]
        bmesh.ops.recalc_face_normals(s.bm, faces=[f for f in made if f]); return made
    def done(s):
        me = bpy.data.meshes.new(s.name); bmesh.ops.triangulate(s.bm, faces=[f for f in s.bm.faces if len(f.verts) > 4]); s.bm.to_mesh(me); s.bm.free(); o = bpy.data.objects.new(s.name, me); SC.collection.objects.link(o)
        for m in s.slots: me.materials.append(MATS[m])
        if s.name != 'Tail_Glow': me.set_sharp_from_angle(angle=math.radians(38))
        return o
M = 24; SL = LEN / NSEG
def segment(b, i):
    s0, s1 = i * SL, (i + 1) * SL
    rb = min(sect(s0)[1], SL * .85)  # a ball end: the joint stays closed however far it bends
    st = [(s0 - rb * .94, .34, 1), (s0 - rb * .77, .64, 1), (s0 - rb * .47, .875, 1), (s0 - .02, .992, 1), (s0 + SL * .35, 1, 1), (s0 + SL * .75, 1.004, 1), (s1 + .05, 1.03, 1)]
    if not i: st = [(-.55, .72, 1), (-.25, .93, 1)] + st[3:]
    rows = [[b.bm.verts.new(q) for q in ring(s, M, g)] for s, g, _ in st]; fs = []
    for r in range(len(rows) - 1):
        for k in range(M):
            q = (k + 1) % M; va, vb = 1 - st[r][0] / LEN, 1 - st[r + 1][0] / LEN
            fs.append(b.face([rows[r][k], rows[r][q], rows[r + 1][q], rows[r + 1][k]], 'skin', True, [(k / M, va), ((k + 1) / M, va), ((k + 1) / M, vb), (k / M, vb)]))
    for row, s in ((rows[0], st[0][0]), (rows[-1], st[-1][0])):  # closed ends, sunk
        c = b.bm.verts.new((0, -s + (.03 if s == st[0][0] else .10), 0)); v = 1 - s / LEN
        for k in range(M): fs.append(b.face([c, row[k], row[(k + 1) % M]], 'skin', True, [(.5, v), (.4, v), (.6, v)]))
    bmesh.ops.recalc_face_normals(b.bm, faces=fs)
def fin(b, s, length, height, sweep=.55):  # broad swept blade: convex front, concave back, raised centre ridge, all on one low crest (sheet)
    hw, hh, _ = sect(s); z0 = hh - .12; N = 8; vs, fs, ms = [], [], []; H = height + .12; L = length
    for n in range(N):
        t = n / N; f = L * .52 - L * (sweep + .30) * t ** 1.35; bk = f - L * 1.04 * (1 - t) ** 1.9 - L * .16 * (1 - t); wd = f - bk
        th = min(.13, .10 * L) * (1 - t) ** .7 + .012; mid = bk + wd * .58
        vs += [Vector((0, f - s, z0 + H * t)), Vector((th, mid - s, z0 + H * t)), Vector((0, bk - s, z0 + H * t)), Vector((-th, mid - s, z0 + H * t))]
    vs.append(Vector((0, L * .52 - L * (sweep + .30) - s, z0 + H))); tip = len(vs) - 1
    for n in range(N - 1):
        for e in range(4): fs.append([n * 4 + e, n * 4 + (e + 1) % 4, n * 4 + 4 + (e + 1) % 4, n * 4 + 4 + e]); ms.append('snow' if n >= 4 or (n == 3 and e in (1, 2)) else 'goldlite' if e in (0, 3) else 'gold')
    for e in range(4): fs.append([(N - 1) * 4 + e, (N - 1) * 4 + (e + 1) % 4, tip]); ms.append('snow')
    fs.append([3, 2, 1, 0]); ms.append('golddeep'); b.shell(vs, fs, ms, True)
def gem(b, c, n, r, d, seg=8):  # faceted gem: girdle, crown, table; axis n
    n = n.normalized(); u = Vector((0, 1, 0)); w = n.cross(u); P = lambda rr, a, h: c + (u * math.cos(a) + w * math.sin(a)) * rr + n * h
    vs = [P(r, math.pi * 2 * i / seg, 0) for i in range(seg)] + [P(r * .60, math.pi * 2 * (i + .5) / seg, d) for i in range(seg)] + [P(r * .9, math.pi * 2 * i / seg, -d * .6) for i in range(seg)]
    fs, ms = [list(range(seg, 2 * seg)), list(range(3 * seg - 1, 2 * seg - 1, -1))], ['gemlite', 'gemdeep']
    for i in range(seg):
        j = (i + 1) % seg; fs += [[i, j, seg + i], [seg + i, j, seg + j], [i, 2 * seg + i, 2 * seg + j, j]]; ms += [('gem', 'gemlite', 'gemdeep')[i % 3], ('gemlite', 'gem')[i % 2], 'gemdeep']
    b.shell(vs, fs, ms)
def bezel(b, c, n, r, w, d, seg=20):  # gold ring round a gem
    n = n.normalized(); u = Vector((0, 1, 0)); t = n.cross(u); vs, fs, ms = [], [], []
    prof = [(r - .02, -d), (r - .02, d * .5), (r + w * .3, d), (r + w * .8, d * .8), (r + w, d * .2), (r + w, -d)]; K = len(prof)
    for i in range(seg):
        a = 2 * math.pi * i / seg; vs += [c + (u * math.cos(a) + t * math.sin(a)) * rr + n * h for rr, h in prof]
    for i in range(seg):
        for k in range(K): fs.append([i * K + k, i * K + (k + 1) % K, ((i + 1) % seg) * K + (k + 1) % K, ((i + 1) % seg) * K + k]); ms.append(('golddeep', 'goldlite', 'goldlite', 'gold', 'gold', 'golddeep')[k])
    b.shell(vs, fs, ms, True)
def collar(b, s, w, gr):  # gold band with raised lips, gem in a bezel on each flank
    prof = [(-w, 1.0), (-w, 1.10), (-w * .68, 1.12), (-w * .6, 1.075), (w * .6, 1.075), (w * .68, 1.12), (w, 1.10), (w, 1.0)]; K = len(prof); vs, fs, ms = [], [], []
    rows = [ring(s + o, M, g) for o, g in prof]
    for k in range(M): vs += [rows[p][k] for p in range(K)]
    for k in range(M):
        for p in range(K - 1): fs.append([k * K + p, k * K + p + 1, ((k + 1) % M) * K + p + 1, ((k + 1) % M) * K + p]); ms.append(('gold', 'goldlite', 'ribbon', 'ribbon', 'ribbon', 'goldlite', 'gold')[p])
        fs.append([k * K + K - 1, k * K, ((k + 1) % M) * K, ((k + 1) % M) * K + K - 1]); ms.append('golddeep')
    b.shell(vs, fs, ms, True); hw, hh, _ = sect(s)
    for sd in (-1, 1):
        n = Vector((sd, 0, 0)); c = Vector((sd * hw * 1.05, -s, .0)); bezel(b, c, n, gr, gr * .34, gr * .36); gem(b, c + n * gr * .10, n, gr, gr * .42)
def star(b, c, R, gemr):  # the north star: 4 long + 4 short rays, bevelled both sides, in the YZ plane
    vs, fs, ms = [], [], []; rad = lambda r, a, x=0: c + Vector((x, math.cos(a) * r, math.sin(a) * r)); th = .30 * R / 1.15
    for k in range(8):
        a = math.pi / 4 * k; L = R * (1 if k % 2 == 0 else .56); o = len(vs)
        w = math.pi / 8; q = R * .235
        vs += [rad(L, a), rad(q, a + w), rad(q, a - w), rad(0, 0, th), rad(0, 0, -th)]
        fs += [[o, o + 1, o + 3], [o + 2, o, o + 3], [o + 1, o, o + 4], [o, o + 2, o + 4], [o + 1, o + 4, o + 3], [o + 4, o + 2, o + 3]]; ms += ['goldlite', 'gold', 'goldlite', 'gold', 'golddeep', 'golddeep']
    for k in range(8): b.shell(vs[k * 5:k * 5 + 5], [[0, 1, 3], [2, 0, 3], [1, 0, 4], [0, 2, 4], [1, 4, 3], [4, 2, 3]], ms[k * 6:k * 6 + 6])
    for sd in (-1, 1):
        n = Vector((sd, 0, 0)); bezel(b, c + n * th * .42, n, gemr, gemr * .3, th * .42, 16)
def skin(s, a, g):  # a point on the body: a = 0 belly .. 1 back, on the +x side
    hw, hh, _ = sect(s); t = a * math.pi; c, q = -math.cos(t), math.sin(t); p = 2 / 2.25; return Vector((abs(q) ** p * hw * g, -s, math.copysign(abs(c) ** p, c) * hh * g))
def ruff(b, s, r, seed, n=22, k=5, wide=1.0):  # a roll of white fur round the body
    hw, hh, _ = sect(max(s, .02)); vs, fs = [], []
    for i in range(n):
        a = 2 * math.pi * i / n
        for j in range(k):
            q = 2 * math.pi * j / k; f = .88 + .34 * abs(math.sin(a * 7 + q * 1.2 + seed)) ** 1.5 + .12 * math.sin(a * 17 - q * 2 + seed); g = 1.0 + (r * f * math.cos(q)) / hh
            p = ring(max(s, .02), n, g)[i]; vs.append(Vector((p.x, -s - r * wide * f * math.sin(q), p.z)))
    for i in range(n):
        for j in range(k): fs.append([i * k + j, ((i + 1) % n) * k + j, ((i + 1) % n) * k + (j + 1) % k, i * k + (j + 1) % k])
    b.shell(vs, fs, 'snow', True)
def lights(b, gl, i):  # a string of lights: one swag of gold wire a side, a bulb at its lowest point
    s0, s1 = i * SL, (i + 1) * SL; r = .035 if i < 10 else .026; hh = sect((s0 + s1) / 2)[1]; R = max(.13, hh * .26)
    for sd in (-1, 1):
        P = [skin(s0 + (s1 - s0) * t, .74 - .22 * math.sin(math.pi * t), 1.035) for t in (0, .2, .4, .6, .8, 1)]; P = [Vector((q.x * sd, q.y, q.z)) for q in P]; vs, fs = [], []
        for q in P:
            o = Vector((q.x, 0, q.z)).normalized(); w = Vector((0, 1, 0)).cross(o); vs += [q + o * r, q + w * r - o * r, q - w * r - o * r]
        for k in range(5): fs += [[k * 3 + e, k * 3 + (e + 1) % 3, k * 3 + 3 + (e + 1) % 3, k * 3 + 3 + e] for e in range(3)]
        b.shell(vs, fs + [[2, 1, 0], [15, 16, 17]], 'wire', True)
        c = (P[2] + P[3]) / 2; o = Vector((c.x, 0, c.z)).normalized(); c = c + o * R * .55; vs = [c + Vector((0, 0, R * 1.0))]
        for z, rr in ((.55, .75), (-.1, 1.0), (-.8, .72)): vs += [c + Vector((math.cos(math.pi / 4 * j) * R * rr, math.sin(math.pi / 4 * j) * R * rr, R * z)) for j in range(8)]
        vs.append(c + Vector((0, 0, -R * 1.25))); fs = [[0, 1 + j, 1 + (j + 1) % 8] for j in range(8)] + [[25, 17 + (j + 1) % 8, 17 + j] for j in range(8)]
        for k in range(2): fs += [[1 + k * 8 + j, 9 + k * 8 + j, 9 + k * 8 + (j + 1) % 8, 1 + k * 8 + (j + 1) % 8] for j in range(8)]
        gl.shell(vs, fs, 'gem', True)
objs = []; info = dict(pieces=[], len=LEN)
# fins: height over base, from the sheet (px above the scales), biggest at the third segment
FH = [.66, .84, 1.05, 1.35, 1.15, 1.0, .88, .78, .68, .59, .50, .42, .35, .29, .23, .17]; COL = {3: .33, 7: .25, 11: .165}
for i in range(NSEG):
    b = B('Seg%02d' % (i + 1)); segment(b, i); mid = (i + .5) * SL; fin(b, mid + SL * (.0 if i not in COL else .02), SL * 1.18, FH[i])
    if i in COL: collar(b, mid, SL * .22, COL[i] * 1.1); ruff(b, mid - SL * .27, .085 * (sect(mid)[1] + .3), i); ruff(b, mid + SL * .27, .085 * (sect(mid)[1] + .3), i + 9)
    elif i == 0: ruff(b, .42, .27, 3, 32, 8, 1.35)  # Santa's fur collar right behind the head
    else: gl = B('Seg%02d_Glow' % (i + 1)); lights(b, gl, i); gl.done()
    objs.append((b.done(), mid))
b = B('Tail'); s0 = LEN  # a short stub into the star
st = [(LEN - .28, .8), (LEN + .02, 1.0), (LEN + .55, .85)]; rows = [[b.bm.verts.new(q) for q in ring(s, 12, g)] for s, g in st]; fs = []
for r in range(2):
    for k in range(12): fs.append(b.face([rows[r][k], rows[r][(k + 1) % 12], rows[r + 1][(k + 1) % 12], rows[r + 1][k]], 'skin', True, [((k + e) / 12, .02 - .008 * (r + d)) for e, d in ((0, 0), (1, 0), (1, 1), (0, 1))]))
for row, y in ((rows[0], -LEN + .24), (rows[-1], -LEN - .60)):
    c = b.bm.verts.new((0, y, 0))
    for k in range(12): fs.append(b.face([c, row[k], row[(k + 1) % 12]], 'skin', True, [(.5, .01)] * 3))
bmesh.ops.recalc_face_normals(b.bm, faces=fs); SCN = Vector((0, -LEN - 1.15, 0)); collar(b, LEN + .12, .24, .11); star(b, SCN, 1.45, .40); objs.append((b.done(), LEN + .2))
b = B('Tail_Glow')
for sd in (-1, 1): gem(b, SCN + Vector((sd * .25, 0, 0)), Vector((sd, 0, 0)), .395, .15)
tg = b.done()
if os.path.exists('mesh/head_clean.blend') and '--nohead' not in sys.argv:
    with bpy.data.libraries.load(HERE + '/mesh/head_clean.blend') as (a, c): c.objects = [n for n in a.objects if n in ('Head', 'Head_Glow')]
    for o in c.objects: SC.collection.objects.link(o)
tri = lambda o: sum(len(p.vertices) - 2 for p in o.data.polygons)
info['pieces'] = [dict(name=o.name, arc=round(a, 4), tris=tri(o)) for o, a in objs]; info['tris'] = sum(tri(o) for o in SC.objects if o.type == 'MESH'); info['diam'] = round(2 * max(sect(s * .1)[1] for s in range(int(LEN * 10))), 4); info['diam_w'] = round(2 * max(sect(s * .1)[0] for s in range(int(LEN * 10))), 4)
json.dump(info, open('build_info.json', 'w'), indent=1); print('LEVIATHAN', info['tris'], 'tris, len', round(LEN, 2), 'diam', info['diam'], info['diam_w'], [(p['name'], p['tris']) for p in info['pieces']])
bpy.ops.wm.save_as_mainfile(filepath=HERE + '/mesh/leviathan_src.blend')
