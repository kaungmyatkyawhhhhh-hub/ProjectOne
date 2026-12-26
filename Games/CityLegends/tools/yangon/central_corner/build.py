"""Runs inside Blender, started by make.py: builds version a or b, renders it from the photo's camera, writes the .glb and four plain views."""
import bpy, sys, os, math, json, random, re, functools
print = functools.partial(print, flush=True)
from mathutils import Matrix, Vector
from mathutils.geometry import tessellate_polygon
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make import *
VER = sys.argv[sys.argv.index('--') + 1]; ARGS = sys.argv[sys.argv.index('--') + 2:]; REAL = VER == 'a'
UV = json.load(open(f'{PIC}/uv_{VER}.json')); BASE = f'{OUT}/central_corner_{VER}'
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
lin = lambda c: tuple((v / 255 / 12.92 if v <= 10.3 else ((v / 255 + .055) / 1.055) ** 2.4) for v in c)
SC = bpy.context.scene; rnd = random.Random(5)

# ---------------------------------------------------------------- materials
def img(p, data): i = bpy.data.images.load(p); i.colorspace_settings.name = 'Non-Color' if data else 'sRGB'; return i
def node(m, t, **k):
    n = m.node_tree.nodes.new(t)
    for a, v in k.items(): setattr(n, a, v)
    return n
def new(name): m = bpy.data.materials.new(name); m.use_nodes = True; m.node_tree.nodes.clear(); m.use_backface_culling = True; return m
def out(m, sh): m.node_tree.links.new(node(m, 'ShaderNodeOutputMaterial').inputs[0], sh)
def sheet_mat():      # what Roblox does: colour x corner shade x (light + mask x strength)
    m = new('sheet'); L = m.node_tree.links.new; c = node(m, 'ShaderNodeTexImage', image=img(BASE + '_color.png', 0)); g = node(m, 'ShaderNodeTexImage', image=img(BASE + '_glow.png', 1))
    v = node(m, 'ShaderNodeVertexColor', layer_name='Col'); x = node(m, 'ShaderNodeMixRGB', blend_type='MULTIPLY'); x.inputs[0].default_value = 1; L(c.outputs[0], x.inputs[1]); L(v.outputs[0], x.inputs[2])
    d = node(m, 'ShaderNodeBsdfDiffuse'); L(x.outputs[0], d.inputs[0]); e = node(m, 'ShaderNodeEmission'); L(x.outputs[0], e.inputs[0])
    k = node(m, 'ShaderNodeMath', operation='MULTIPLY'); k.inputs[1].default_value = GLOW; L(g.outputs[0], k.inputs[0]); L(k.outputs[0], e.inputs[1])
    if REAL:
        n = node(m, 'ShaderNodeTexImage', image=img(BASE + '_normal.png', 1)); nm = node(m, 'ShaderNodeNormalMap'); L(n.outputs[0], nm.inputs[1]); L(nm.outputs[0], d.inputs[2])
    a = node(m, 'ShaderNodeAddShader'); L(d.outputs[0], a.inputs[0]); L(e.outputs[0], a.inputs[1]); out(m, a.outputs[0]); return m
def neon(name, rgb, s=1.): m = new(name); e = node(m, 'ShaderNodeEmission'); e.inputs[0].default_value = (*lin(rgb), 1); e.inputs[1].default_value = s; out(m, e.outputs[0]); return m
def glass_mat():
    m = new('glass'); L = m.node_tree.links.new; t = node(m, 'ShaderNodeBsdfTransparent'); t.inputs[0].default_value = (.9, .9, .92, 1); g = node(m, 'ShaderNodeBsdfGlossy'); g.inputs[1].default_value = .1; g.inputs[0].default_value = (.5, .5, .5, 1)
    x = node(m, 'ShaderNodeMixShader'); x.inputs[0].default_value = .1; L(t.outputs[0], x.inputs[1]); L(g.outputs[0], x.inputs[2]); out(m, x.outputs[0]); m.blend_method = 'BLEND'; m.shadow_method = 'NONE'; return m

# ---------------------------------------------------------------- mesh collector
class M:
    def __init__(s, name, mat): s.n, s.m, s.v, s.f, s.u, s.c = name, mat, [], [], [], []; ALL.append(s)
    def poly(s, ps, uv, sh=1.):
        i = len(s.v); s.v += [tuple(p) for p in ps]; s.f.append(tuple(range(i, i + len(ps)))); s.u += uv; s.c += (list(sh) if hasattr(sh, '__len__') else [sh] * len(ps))
    def make(s):
        me = bpy.data.meshes.new(s.n); me.from_pydata(s.v, [], s.f); me.uv_layers.new(name='UVMap'); me.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER'); ul, ca = me.uv_layers['UVMap'], me.color_attributes['Col']   # fetched after both exist: adding one moves the other
        for i, l in enumerate(me.loops): ul.data[i].uv = s.u[l.vertex_index]; k = s.c[l.vertex_index]; ca.data[i].color = (k, k, k, 1)
        me.materials.append(s.m); o = bpy.data.objects.new(s.n, me); SC.collection.objects.link(o); return o
ALL = []
def T(n, x, z):       # place on the sheet: x, z in the piece's own studs
    r = UV[n]; a = (x - r['x'][0]) / (r['x'][1] - r['x'][0]); b = (z - r['z'][0]) / (r['z'][1] - r['z'][0]); a = min(max(a, 0), 1); b = min(max(b, 0), 1); u0, v0, u1, v1 = r['r']
    return (u0 + b * (u1 - u0), v1 - a * (v1 - v0)) if r['turn'] else (u0 + a * (u1 - u0), v0 + b * (v1 - v0))
def size(n): r = UV[n]; return r['x'][1] - r['x'][0], r['z'][1] - r['z'][0]
def steps(s0, s1, n=7):
    q = [s0, s1]
    for a in (S_ARC, S_F): q += [a + ARC * i / n for i in range(n + 1) if s0 < a + ARC * i / n < s1]
    return sorted(set(q))
def at(o, s): return o(s) if callable(o) else o
def wall(m, n, s0, s1, z0, z1, o=0., sh=1., t0=None, t1=None):       # painted wall along the path
    q = steps(s0, s1)
    for a, b in zip(q, q[1:]):
        A, B = P(a, o), P(b, o); w0, w1 = t0 if t0 is not None else z0, t1 if t1 is not None else z1
        m.poly([(*B, z0), (*A, z0), (*A, z1), (*B, z1)], [T(n, -b, w0), T(n, -a, w0), T(n, -a, w1), T(n, -b, w1)], sh)
def bar(m, n, s0, s1, o0, o1, z0, z1, faces='ftb', ends='', sh=(1., .9, .7), nt=None):   # box swept along the path; f front, t top, b bottom
    s0, s1 = s0 + .06 * ('r' in ends), s1 - .06 * ('l' in ends)      # an end never touches the wall beside it
    w, h = size(n); nt = nt or n; wt, ht = size(nt); q = steps(s0, s1); r = []
    for a, b in zip(q, q[1:]): k = max(1, math.ceil((b - a) / min(w, wt) - 1e-6)); r += [(a + (b - a) * i / k, a + (b - a) * (i + 1) / k) for i in range(k)]
    x = 0.
    for a, b in r:
        L = b - a; x = 0. if x + L > min(w, wt) + 1e-6 else x; A0_, B0_, A1_, B1_ = P(a, at(o0, a)), P(b, at(o0, b)), P(a, at(o1, a)), P(b, at(o1, b)); u = (x, x + L); x += L; hz = min(h, z1 - z0) if n != 'cove' and n != 'fascia' else h; d = min(ht, at(o1, a) - at(o0, a))
        if 'f' in faces: m.poly([(*B1_, z0), (*A1_, z0), (*A1_, z1), (*B1_, z1)], [T(n, u[0], 0), T(n, u[1], 0), T(n, u[1], hz), T(n, u[0], hz)], sh[0])
        if 't' in faces: m.poly([(*B1_, z1), (*A1_, z1), (*A0_, z1), (*B0_, z1)], [T(nt, u[0], d), T(nt, u[1], d), T(nt, u[1], 0), T(nt, u[0], 0)], sh[1])
        if 'b' in faces: m.poly([(*B0_, z0), (*A0_, z0), (*A1_, z0), (*B1_, z0)], [T(nt, u[0], 0), T(nt, u[1], 0), T(nt, u[1], d), T(nt, u[0], d)], sh[2])
        if 'i' in faces: m.poly([(*A0_, z0), (*B0_, z0), (*B0_, z1), (*A0_, z1)], [T(n, u[0], 0), T(n, u[1], 0), T(n, u[1], hz), T(n, u[0], hz)], sh[0])
    for e, a in (('l', s1), ('r', s0)):
        if e in ends:
            A, B = P(a, at(o0, a)), P(a, at(o1, a)); p = [(*A, z0), (*B, z0), (*B, z1), (*A, z1)]; u = [T(n, 0, 0), T(n, min(w, 1), 0), T(n, min(w, 1), h), T(n, 0, h)]
            m.poly(p if e == 'l' else p[::-1], u if e == 'l' else u[::-1], sh[0])
def post(m, n, s, d, o0, o1, z0, z1, sh=(1., 1.), top=False, glow=None):       # upright on the wall: front and both sides
    w, h = size(n); A, B, C_, D = P(s + d, o0), P(s + d, o1), P(s - d, o1), P(s - d, o0)
    for k, (p, q) in enumerate(((A, B), (B, C_), (C_, D))):
        L = min(w, math.dist(p, q)); m.poly([(*p, z0), (*q, z0), (*q, z1), (*p, z1)], [T(n, 0, 0), T(n, L, 0), T(n, L, h), T(n, 0, h)], sh[0] if k == 1 else sh[1])
def box(m, n, x0, x1, y0, y1, z0, z1, faces='nwset', sh=(1, 1, 1, 1, 1, 1), uz=None, fit=False, names={}):   # n = north side (-x), w = street (-y), s = +x, e = +y, t, b
    F = dict(n=[(x0, y1), (x0, y0)], w=[(x0, y0), (x1, y0)], s=[(x1, y0), (x1, y1)], e=[(x1, y1), (x0, y1)])
    for i, k in enumerate('nwse'):
        if k in faces:
            t = names.get(k, n); w, h = size(t); u0, u1 = uz or (0, min(h, z1 - z0)); (a, b) = F[k]; L = w if fit else min(w, math.dist(a, b)); m.poly([(*a, z0), (*b, z0), (*b, z1), (*a, z1)], [T(t, 0, u0), T(t, L, u0), T(t, L, u1), T(t, 0, u1)], sh[i])
    t = names.get('t', n); w, h = size(t); a, b = min(w, x1 - x0), min(h, y1 - y0); u = [T(t, 0, 0), T(t, a, 0), T(t, a, b), T(t, 0, b)]
    if 't' in faces: m.poly([(x0, y0, z1), (x1, y0, z1), (x1, y1, z1), (x0, y1, z1)], u, sh[4])
    if 'b' in faces: m.poly([(x0, y1, z0), (x1, y1, z0), (x1, y0, z0), (x0, y0, z0)], u, sh[5])
def pic(m, n, x0, x1, y, z0, z1, sh=1.): m.poly([(x0, y, z0), (x1, y, z0), (x1, y, z1), (x0, y, z1)], [T(n, x0, z0), T(n, x1, z0), T(n, x1, z1), T(n, x0, z1)], sh)   # street side, painted in place
def floor(m, n, x0, x1, y0, y1, z, sh=1.):
    w, h = size(n); i, j = max(1, math.ceil((x1 - x0) / w - .01)), max(1, math.ceil((y1 - y0) / h - .01)); a, b = (x1 - x0) / i, (y1 - y0) / j
    for p in range(i):
        for q in range(j): X, Y = x0 + p * a, y0 + q * b; m.poly([(X, Y, z), (X + a, Y, z), (X + a, Y + b, z), (X, Y + b, z)], [T(n, 0, 0), T(n, min(a, w), 0), T(n, min(a, w), min(b, h)), T(n, 0, min(b, h))], sh)
def skirt(m, n, x0, x1, y, z0, z1, sh=1.):
    w, h = size(n); i = math.ceil((x1 - x0) / w - .01); a = (x1 - x0) / i
    for p in range(i): X = x0 + p * a; m.poly([(X, y, z0), (X + a, y, z0), (X + a, y, z1), (X, y, z1)], [T(n, 0, 0), T(n, a, 0), T(n, a, min(h, z1 - z0)), T(n, 0, min(h, z1 - z0))], sh)
def letters(m, g, h, place, depth=.16):       # solid letters; place(x, z, out) -> point
    for rings in g:
        loops = [[(x * h, z * h) for x, z in r] for r in rings]; flat = [p for r in loops for p in r]
        for t in tessellate_polygon([[Vector((x, z, 0)) for x, z in r] for r in loops]):
            a, b, c = (flat[i] for i in t); ccw = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]) > 0; m.poly([place(*p, depth) for p in ((a, b, c) if ccw else (a, c, b))], [(0, 0)] * 3)
        for k, r in enumerate(loops):
            ar = sum(r[i - 1][0] * r[i][1] - r[i][0] * r[i - 1][1] for i in range(len(r))); r = r if (ar > 0) == (k == 0) else r[::-1]
            for i in range(len(r)): a, b = r[i - 1], r[i]; m.poly([place(*a, 0), place(*b, 0), place(*b, depth), place(*a, depth)], [(0, 0)] * 4)
def disc(m, x, y, z, r, n=8): m.poly([(x + r * math.cos(-t * 2 * math.pi / n), y + r * math.sin(-t * 2 * math.pi / n), z) for t in range(n)], [(0, 0)] * n)   # faces down

sheet = sheet_mat(); warm = neon('neon_warm', (255, 250, 186), 1.05); white = neon('neon_white', (250, 253, 255), 1.05); red = neon('neon_red', (238, 30, 48), 1.)
S = M('corner_shell', sheet); N = M('corner_strips', warm); Wt = M('corner_white', white); G = M('corner_green', sheet)
NEAR, FAR = (SR, S_P0), (S_P1, S_END)

# ---------------------------------------------------------------- both versions: the pieces that make the outline
bar(S, 'metal', *NEAR, -2.4 if REAL else .02, .75, 25.82, 26.28, 'ftb', 'lr'); bar(S, 'metal', *NEAR, -2.4 if REAL else .02, .8, Z['led0'], 15.98, 'ftb', 'lr')
bar(S, 'metal', *FAR, .02, .75, FZ['mid1'] + .02, FZ['up0'] - .02, 'ftb', 'lr'); bar(S, 'metal', *FAR, -.6, .8, FZ['led0'], FZ['mid0'] - .02, 'ftb', 'lr')
bar(S, 'metal', SR, S_END, -1., .9, Z['up1'], Z['top'], 'ftbi', 'lr')
roof = [P(s, -.65) for s in steps(SR, S_END)]; roof = roof + [(-A0, P(S_END)[1]), (SR * -1, P(S_END)[1])]; S.poly([(*p, 33.7) for p in roof[::-1]], [T('metal', .5 + (p[0] % 4) * .5, .5) for p in roof[::-1]], .8)
w, h = size('pier')                                                  # the stone pier, one stud proud, seen from its side too
A, B, C_, D = P(S_P1, -2.5), P(S_P1, .35), P(S_P0, .35), P(S_P0, -2.5)
for (p, q, u0, u1, sh) in ((A, B, -S_P1, -S_P1 + 2.5, .7), (B, C_, -S_P1, -S_P0, 1.), (C_, D, -S_P1 + 1.2, -S_P1 + 3.2, .62)):
    for z0, z1 in ((-2.4, 12.4), (12.4, 35.)): m0, m1 = max(z0, 0), min(z1, 34.3); S.poly([(*p, z0), (*q, z0), (*q, z1), (*p, z1)], [T('pier', u0, m0), T('pier', u1, m0), T('pier', u1, m1), T('pier', u0, m1)], sh)
S.poly([(*A, 35.), (*B, 35.), (*C_, 35.), (*D, 35.)], [T('stone', 0, 0), T('stone', 1, 0), T('stone', 1, 4), T('stone', 0, 4)], .8)
CE = 55.6                                                            # canopy over the bank, round the corner
bar(S, 'fascia', SR, CE, .05, 4.1, Z['can0'], Z['can1'], 'ft', 'lr', (1., .8, 1.), 'metal')
S_L = 33.2                                                           # here the light line leaves the canopy's edge for the wall
for n, a, b in ((('sofs', SR, S_L), ('sofn', S_L, CE)) if REAL else (('soffit', SR, CE),)): bar(S, n, a, b, .05, 4.1, Z['can0'], Z['can1'], 'b', '', (1., 1., 1.))
co = lambda s: .75 + 2.6 * min(1, max(0, (37.8 - s) / 12.6))         # the warm light line: at the canopy's edge along the street, at the wall on the north side
for a, b, up in (((SR, S_N, 0.), (S_N + .06, 53.5, .04)) if REAL else ((SR, 53.5, 0.),)): bar(S, 'cove', a, b, lambda s: co(s) - .64, co, 12.1 + up, 12.36 + up, 'fbi', 'lr', (1., 1., 1.)); bar(S, 'cove', a, b, lambda s: co(s) - .64, lambda s: co(s) - .3, 11.82 + 2 * up, 11.98 + 2 * up, 'fbi', 'lr', (1., 1., 1.) if up == 0 else (.7, .7, .7))
s = 3.
while s < 55: x, y = P(s, (co(s) + 4.1) / 2 + .1); disc(Wt, x, y, 12.39, .32 if REAL else .24); s += 6.1
# the dark block: overhanging upper wall, terracotta side, piers, underside with light
Y1 = 31.
if not REAL: pic(S, 'dark', DX0, DXM, 0, DZ0, DT0); pic(S, 'dark', DXM, DX1, 0, DZ0, DT1)
box(S, 'brick', DX0, DXM, 0, 3.6, DZ0, DT0, 'n', (1.,) * 6, (12.4, 28.4)); 
box(S, 'metal', DXM, DX1, 0, Y1, DT0, DT1, 'n', (1.1,) * 6); S.poly([(DX1, 0, DZ0), (DX1, Y1, DZ0), (DX1, Y1, DT1), (DX1, 0, DT1)], [T('dark', a, z) for a, z in ((DX0, DZ0), (DX0 + .7, DZ0), (DX0 + .7, DT0), (DX0, DT0))], .9); box(S, 'metal', DX0, DX1, 0, Y1, DZ0, DT0, 'e'); box(S, 'metal', DXM, DX1, 0, Y1, DT0 + .05, DT1, 'e')
box(S, 'metal', DX0, DXM, 0, Y1, DZ0, DT0, 't', (.8,) * 6); box(S, 'metal', DXM, DX1, 0, Y1, DZ0, DT1, 't', (.8,) * 6)
for a, b in ((DX0, PIL[1][0]), (PIL[1][0], PIL[2][0]), (PIL[2][0], DX1)):
    k = math.ceil((b - a) / 12.6)
    for i in range(k): u, v = a + (b - a) * i / k, a + (b - a) * (i + 1) / k; S.poly([(u, 4., DZ0), (v, 4., DZ0), (v, 0, DZ0), (u, 0, DZ0)], [T('soffit', 0, 0), T('soffit', v - u, 0), T('soffit', v - u, 4), T('soffit', 0, 4)], 1.)
for (a, b), (c, d) in zip(PIL, PIL[1:]):
    yy = 3.36 if REAL else 3.56; S.poly([(b, yy, 12.4), (c, yy, 12.4), (c, yy, 12.74), (b, yy, 12.74)], [T('lit', 0, 1.), T('lit', 5, 1.), T('lit', 5, 1.4), T('lit', 0, 1.4)], 1.)
    for i in range(6):
        u, v = b + (c - b) * i / 6, b + (c - b) * (i + 1) / 6
        for y, z0, z1 in ((2.5, 12.18, 12.42), (2.85, 11.92, 12.08)): S.poly([(u, y, z0), (v, y, z0), (v, y, z1), (u, y, z1)], [T('cove', 0, 0), T('cove', 4, 0), T('cove', 4, 1), T('cove', 0, 1)], 1.); S.poly([(u, 3.3, z0), (v, 3.3, z0), (v, y, z0), (u, y, z0)], [T('cove', 0, .7), T('cove', 4, .7), T('cove', 4, 1), T('cove', 0, 1)], .8)
    for i in range(4): disc(Wt, b + (c - b) * (i + .5) / 4, 1.3, 12.69, .24)
for a, b in PIL: box(S, 'brick', a, b, 1.5, 5., -2.4, 12.7, 'nws', tuple((.33 if a < 1 else 1.) * v for v in (.98, 1.02, .9, 1, 1, 1)), (0, 12.4), True)
for i, x in enumerate((27.35, 53.85)): box(S, f'bl{i+1}', x - .1, x + .1, -1., 1.35, 9.95, 11.45, 'ns', uz=(0, 1.6), fit=True); box(S, 'metal', x - .1, x + .1, -1., 1.35, 9.95, 11.45, 'wetb'); box(S, 'metal', x - .05, x + .05, .1, .2, 11.5, 12.7, 'nwse')
# pylons, wayfinding post
for x in PYL:
    y = -5.65 if x < 50 else -5.85; box(S, 'metal', x - .6, x + .6, y - .6, y + .6, -1.8, 2.1, 'nwset'); box(S, 'fairy', x - .65, x + .65, y - .65, y + .65, 2.15, 12.25, 'nwset', uz=(0, 10.), fit=True); box(S, 'metal', x - .55, x + .55, y - .55, y + .55, 12.3, 13.5, 'nwsetb')
    box(S, 'metal', x + .6, x + 1.6, y - .5, y + .1, 13., 13.5, 'nwsetb'); disc(Wt, x + 1.1, y - .2, 12.94, .36); Wt.poly([(x + .62, y - .56, 13.03), (x + 1.58, y - .56, 13.03), (x + 1.58, y - .56, 13.47), (x + .62, y - .56, 13.47)], [(0, 0)] * 4)
box(S, 'totem', -35.3, -33.6, -8., -6., -1.8, 10.6, 'nwse', (1.02, .95, .8, .8, 1, 1), (0, 12.4), True, dict(w='post', s='post', e='post')); box(S, 'stone', -35.3, -33.6, -8., -6., -1.8, 10.6, 't')
# terrace, steps, railing
TN = 1.65; XS0, XS1 = -46., -38.
floor(S, 'stone', -33.2, DX1, -6.7, 0., 0., 1.05); floor(S, 'stone', -33.2, DX1, 0., 4.9, 0., .85); skirt(S, 'stone', -33.2, DX1, -6.7, -2.4, 0, .7); box(S, 'stone', -33.2, -25., -6.7, 3.15, -2.4, 0, 'n', (.55,) * 6)
floor(S, 'stone', XS0, -31.5, 7., 58., TN, .8); box(S, 'stone', XS0, -33.2, 0., 58., -2.4, TN, 'n', (.3,) * 6, (0, 4.)) if 0 else S.poly([(XS0, 58., -2.4), (XS0, 7., -2.4), (XS0, 7., TN), (XS0, 58., TN)], [T('stone', 0, 0), T('stone', 7, 0), T('stone', 7, 4), T('stone', 0, 4)], .3)
box(S, 'stone', -35.65, -31.5, 3.2, 6.95, -2.4, TN, 'wst', (.8, .95, .7, 1, .8, 1)); box(S, 'plinth', XS1, -35.7, 1.9, 6.95, -2.4, TN, 'nwst', (.85, 1., .8, 1, .9, 1), (0., 4.))
for i in range(1, 6):                                                # five thin lit treads, then a landing
    y = 7. - (i - 1); z = TN - .4 * i; y1 = y - 1. if i < 5 else 0.
    for k in range(2 if i < 5 else 3):
        X = XS0 + 4 * k; S.poly([(X, y, z), (X + 4, y, z), (X + 4, y, z + .4), (X, y, z + .4)], [T('tread', 0, 0), T('tread', 4, 0), T('tread', 4, 1), T('tread', 0, 1)], 1.); S.poly([(X, y1, z), (X + 4, y1, z), (X + 4, y, z), (X, y, z)], [T('tread', 0, .02), T('tread', 4, .02), T('tread', 4, .5), T('tread', 0, .5)] if i < 5 else [T('tread', 0, .9), T('tread', 4, .9), T('tread', 4, .75), T('tread', 0, .75)], 1.)
    S.poly([(XS0, y, -2.4), (XS0, y1, -2.4), (XS0, y1, z), (XS0, y, z)], [T('stone', 0, 0), T('stone', y - y1, 0), T('stone', y - y1, z + 2.4), T('stone', 0, z + 2.4)], .3)
skirt(S, 'stone', XS0, XS1 + 4, 0., -2.4, TN - 2., .25)
if REAL: box(S, 'stone', -25., DX1, -6.7, 0., -2.4, 0, 's', (.6,) * 6); box(S, 'stone', XS0, -31.5, 7., 58., -2.4, TN, 'e', (.6,) * 6)      # the open ends of both terraces
bar(S, 'fascia', S_P1, S_F + 4, .05, 3.4, 16.2, 17.2, 'ft', 'lr', (1., .8, 1.), 'metal'); bar(S, 'lit', S_P1, S_F + 4, .05, 3.4, 16.2, 17.2, 'b', '', (1., 1., 1.))
def rail(x0, x1, y, up=0.):
    for z, t, w in ((2.62 + up, .085, .15), (1.75 + up, .035, .035), (.9 + up, .035, .035)): box(S, 'metal', x0, x1, y - w, y + w, z - t, z + t, 'nwse' + 'tb', (.55,) * 4 + (.8, .4))
    n = max(1, round((x1 - x0) / 4.4))
    for i in range(n + 1): x = x0 + .16 + (x1 - x0 - .32) * i / n; box(S, 'metal', x - .1, x + .1, y - .09, y + .09, -.05 + up, 2.6 + up, 'nwse', (.55,) * 6)
rail(-31.6, -18.2, -6.1); rail(4., 26., -6.1); rail(31., 55., -6.1); rail(-45.8, -34.4, -.4)
# hedge: a clipped row with an uneven skin
for x0, x1 in ((-40.6, -5.), (-4.9, 57.)):
    n = round((x1 - x0) / 1.35); prof = [(-9.65, -1.3), (-9.8, -.1), (-9.55, .95), (-8.5, 1.22), (-7.5, .98), (-7.35, -1.3)]; R = []
    for i in range(n + 1): R.append([(x0 + (x1 - x0) * i / n + rnd.uniform(-.1, .1) * (0 < i < n), y + rnd.uniform(-.13, .13), z + (rnd.uniform(-.12, .12) if z > -1 else 0)) for y, z in prof])
    hv = [0, 1.5, 3., 3.3, 2.9, .2]; pp = lambda i: 9 * abs((i * 1.35 / 9) % 2 - 1)
    for i in range(n):
        for j in range(5): S0, S1 = R[i], R[i + 1]; a = [S0[j], S1[j], S1[j + 1], S0[j + 1]]; u0, u1 = pp(i), pp(i + 1); G.poly(a, [T('hedge', u0, hv[j]), T('hedge', u1, hv[j]), T('hedge', u1, hv[j + 1]), T('hedge', u0, hv[j + 1])], ((.14, .14, .27, .27), (.27, .27, .42, .42), (.42, .42, 1., 1.), (1., 1., .7, .7), (.3, .3, .15, .15))[j])
    for r, s in ((R[0], 1), (R[-1], -1)): q = r if s == 1 else r[::-1]; G.poly(q, [T('hedge', 1 + p[1] + 10.3, p[2] + 1.9) for p in q], .28)
YB = P(S_END)[1]; S.poly([(-A0, YB, 0), (-A0, YB - .45, 0), (-A0, YB - .45, 19.3), (-A0, YB, 19.3)], [T('metal', 0, 0), T('metal', .4, 0), T('metal', .4, 2), T('metal', 0, 2)], .6)                                                      # plain back and south side of the bank, so that no view looks into it
box(S, 'metal', -A0, DX0, 3.5, YB, 0, 33.7, 'e', (.6,) * 6); box(S, 'metal', -A0, DX0 - .12, 3.55, YB, DT0 - .4, 33.7, 's', (.8,) * 6); box(S, 'metal', -A0, DX0 - .12, Y1 - .1, YB, 0, DT0 - .4, 's', (.6,) * 6)
box(S, 'metal', DX0, 55.05, 3.95, Y1, 0, DZ0, 's', (.7,) * 6); box(S, 'metal', 55.05, DX1, 4., Y1, DZ0, DT0, 'b', (.6,) * 6); box(S, 'metal', DX0, 55.05, 4., Y1 - .06, 0, DZ0, 'e', (.6,) * 6)
m = P(S_P0, -2.5), P(S_P1, -2.5); S.poly([(*m[0], 33.6), (*m[1], 33.6), (*m[1], 35.), (*m[0], 35.)], [T('stone', a, b) for a, b in ((0, 0), (4, 0), (4, 1.4), (0, 1.4))], .7)

# ---------------------------------------------------------------- strips on their bronze fins
def strips(l, z0, z1, only=lambda s: True):
    for s in l:
        if not only(s): continue
        if not REAL: post(S, 'bronze', s, .13, .05, .62, z0 + .05, z1 - .05, (1., 1.05)); post(N, 'cove', s, .17, .68, .84, z0 + .1, z1 - .1); continue
        a, b = z0 + .05, z1 - .05; w = .42 if 27 < s < 34 else .15; A, B, C_, D = P(s + w, .05), P(s + .15, .7), P(s - .15, .7), P(s - .15, .05)       # the fin carries the strip's light on its sides (on the curve one side slants), the core is thin
        for p, q, u, v, n in ((A, B, 0, .66, 'fin'), (B, C_, .7, 1., 'fin'), (C_, D, 1., 0, 'finb') if s > 34 else (C_, D, .66, 0, 'fin')): S.poly([(*p, a), (*q, a), (*q, b), (*p, b)], [T(n, u, 0), T(n, v, 0), T(n, v, 1), T(n, u, 1)], 1.)
        post(N, 'cove', s, .1, .76, .86, z0 + .1, z1 - .1)
only = (lambda s: True) if REAL else (lambda s: s > S_ARC + 2)
for l, z0, z1 in ((UP, 26.32, 33.58), (LO, 16.02, 25.78), (FUP, FZ['up0'] + .02, 33.58), (FLO, FZ['mid0'] + .02, FZ['mid1'] - .02)): strips(l, z0, z1, only)

def recess(n, s0, s1, z0, z1, o0, o1, sides=(1., 1.)):              # a room behind the front: back wall, two sides, floor, ceiling
    w, h = size(n); q = steps(s0, s1); V = lambda s, z: T(n, (s1 - s) / (s1 - s0) * w, (z - z0) / (z1 - z0) * h)
    for a, b in zip(q, q[1:]):
        A, B, A1, B1 = P(a, o1), P(b, o1), P(a, o0), P(b, o0); S.poly([(*B, z0), (*A, z0), (*A, z1), (*B, z1)], [V(b, z0), V(a, z0), V(a, z1), V(b, z1)], 1.)
        S.poly([(*B1, z0), (*A1, z0), (*A, z0), (*B, z0)], [T('stone', 0, 0), T('stone', b - a, 0), T('stone', b - a, 2), T('stone', 0, 2)], 1.); S.poly([(*B, z1), (*A, z1), (*A1, z1), (*B1, z1)], [T('lit', 0, 1.6), T('lit', 1, 1.6), T('lit', 1, 0), T('lit', 0, 0)], .5)
    for s, k, x0, x1 in ((s0, 0, w, w - .8), (s1, 1, 0, .8)): p = [(*P(s, o1), z0), (*P(s, o0), z0), (*P(s, o0), z1), (*P(s, o1), z1)]; u = [T(n, x0, 0), T(n, x1, 0), T(n, x1, h), T(n, x0, h)]; S.poly(p[::-1] if k else p, u[::-1] if k else u, sides[k])
def ground():
    zb = Z['band0']; W_ = lambda a, b, z0, z1: wall(S, 'gnd', a, b, z0, z1, -.6)
    W_(SR, 6.05, 0, zb); W_(6.05, 11.05, 7.5, zb); W_(11.05, 36.35, 0, zb); W_(36.35, 45.85, 0, .9); W_(36.35, 45.85, 7.5, zb); W_(45.85, 48.6, 0, zb)
    recess('roomd', 6.05, 11.05, .07, 7.5, -.6, -3.2, (.8, .9)); recess('roomw', 36.35, 45.85, .9, 7.5, -.6, -1.5, (.8, 1.25))
    for s in (6.2, 8.42, 8.72, 10.9): post(S, 'frame', s, .1, -.5, -.3, .42, 7.44, (.72, .55))                    # two door leaves: stiles, the dark stripe, a push bar
    for a, b in ((6.32, 8.3), (8.84, 10.78)): S.poly([(*P(b, -.4), 3.4), (*P(a, -.4), 3.4), (*P(a, -.4), 4.1), (*P(b, -.4), 4.1)], [T('dband', 0, 0), T('dband', 2.1, 0), T('dband', 2.1, .7), T('dband', 0, .7)], 1.); bar(S, 'frame', a, b, -.5, -.3, 1.1, 1.3, 'ftb', '', (.8, .9, .5)); bar(S, 'frame', a, b, -.5, -.3, 6.9, 7.1, 'ftb', '', (.8, .9, .5))
    for a, b in ((13.03, 17.22), (17.48, 21.47)): wall(S, 'gnd', a, b, .12, 7.44, -.44)                          # lit poster boxes, proud of the blinds
    for a, b, k in ((36.35, 40.4, 1.), (40.6, 45.85, 1.)): bar(S, 'frame', a, b, -.55, -.42, 4.85, 5., 'ftb', '', (.75, .9, .5))
    post(S, 'frame', 40.5, .1, -.55, -.42, .95, 7.44, (.8, .6))

if REAL:    # ======================================================== a: rooms, panels and signs with real depth
    LT = json.load(open(f'{PIC}/letters.json')); Gl = M('corner_glass', glass_mat()); Rd = M('corner_red', red)
    wall(S, 'up', *NEAR, 26.28, Z['up1'], -.95, 1.12, Z['up0']); wall(S, 'mid', *NEAR, 15.98, 25.82, -2.2, 1., Z['mid0']); wall(S, 'mid', *NEAR, 24.05, 25.82, -.55, 1.08)
    S.poly([(DX0 - .2, 3.52, 15.9), (DX0 - .2, 3.52, 33.55), (DX0 - .2, 6.2, 33.55), (DX0 - .2, 6.2, 15.9)], [T('metal', 0, 0), T('metal', 0, 2), T('metal', 2.6, 2), T('metal', 2.6, 0)], .7)
    wall(S, 'sp', SR, S_P0, Z['can1'], Z['led0'], 0.); ground(); wall(S, 'gnd', 48.6, S_P0, 0, Z['band0'], 0.); p = [(*P(48.6, -.6), 0), (*P(48.6, 0), 0), (*P(48.6, 0), 8.6), (*P(48.6, -.6), 8.6)]; S.poly(p[::-1], [T('gnd', -47.6 + i, z) for i, z in ((0, 0), (.6, 0), (.6, 8.6), (0, 8.6))][::-1], .6); bar(S, 'frame', *NEAR, -.62, .02, 11.82, 12.4, 'fb', '', (.85, .9, .8))
    for a, b, o in ((.6, 48.2, .36), (48.45, 51.15, .42)):          # the sign as a box
        z0, z1 = (Z['band0'], Z['band1']) if a < 1 else (7.1, 11.75); wall(S, 'band', a, b, z0, z1, o); bar(S, 'metal', a, b, -.62 if a < 1 else -.02, o, z0, z1, 'tb', '', (.5, .6, .5))
        for s, k in ((a, 0), (b, 1)): p = [(*P(s, -.62 if a < 1 else -.02), z0), (*P(s, o), z0), (*P(s, o), z1), (*P(s, -.62 if a < 1 else -.02), z1)]; u = [T('band', -29. + i, 9. + j) for i, j in ((0, 0), (.5, 0), (.5, 2), (0, 2))]; S.poly(p if k else p[::-1], u if k else u[::-1], .5)
    for l, z0, z1 in ((UP, 26.4, 33.5), (LO, 16.1, 25.7)):          # the strips once more, as far behind the glass as they stand in front of it: a reflection that moves with you
        for s in l:
            if s != LO[2]: k = .28 if s == LO[3] else .75 if s == LO[4] else .62; post(S, 'ghost', s, .08, -.84, -.74, z0, z1, (k, k * .72))
    for s in (42.82, 39.82): post(S, 'ghost', s, .3, -.84, -.74, 16.3, 25.3, (1., .7))
    for s in (3.9, 8.5, 12.87, 17.1, 21.5, 25.6, 28.4, 32.8, 36.3, 44.4, 48.4): post(S, 'frame', s, .1, -.42, -.06, 16., 25.8, (.46, .38))
    bar(S, 'frame', *NEAR, -.42, -.14, 23.98, 24.16, 'ftb', '', (.76, .7, .55)); bar(S, 'frame', *NEAR, -.36, -.12, 16., 16.4, 'ft', '', (.48, .54, .4))
    for s in (-.7, 4.3, 5.9, 11.2, 12.9, 17.35, 21.6, 25.9, 30.4, 32.9, 36.2, 46.): post(S, 'frame', s, .13, -.55, -.12, 0., 8.56, (1., .72))
    bar(S, 'frame', SR, 48.5, -.55, -.06, 7.45, 7.68, 'fb'); bar(S, 'frame', SR, 48.5, -.55, -.02, 0.02, .4, 'ft', '', (.6, .7, .6))
    for l, z0, z1 in (('fup', FZ['up0'] - .02, Z['up1']), ('fmid', FZ['mid0'] - .02, FZ['mid1'] + .02)): wall(S, l, *FAR, z0, z1, 0., 1., max(z0, UV[l]['z'][0]))
    wall(S, 'flow', *FAR, 0, FZ['led0'], -.4)
    wall(Gl, 'metal', *NEAR, 26.3, Z['up1'], 0.); wall(Gl, 'metal', *NEAR, 16.42, 25.8, .0)
    # dark block: wall round two real window holes, slats across them
    xs = [DX0, WIN[0][0], WIN[0][1], DXM, WIN[1][0], WIN[1][1], DX1]
    for i, (a, b) in enumerate(zip(xs, xs[1:])):
        top = DT0 if i < 3 else DT1
        if i in (1, 4): S.poly([(a, 0, DZ0 + .06), (b, 0, DZ0 + .06), (b, 1.1, DZ0 + .06), (a, 1.1, DZ0 + .06)], [T('metal', 0, 0), T('metal', 5, 0), T('metal', 5, 1), T('metal', 0, 1)], .8); t = 24.3 if i == 1 else 25.; pic(S, 'dark', a, b, 0, t, top); pic(S, 'dark', a, b, 1.1, DZ0, t); S.poly([(a, 1.1, t), (b, 1.1, t), (b, 0, t), (a, 0, t)], [T('metal', 0, 0), T('metal', 5, 0), T('metal', 5, 1), T('metal', 0, 1)], .5); S.poly([(a, 0, DZ0), (a, 1.1, DZ0), (a, 1.1, t), (a, 0, t)], [T('dark', a - 1, DZ0), T('dark', a - 2, DZ0), T('dark', a - 2, t), T('dark', a - 1, t)], .6); S.poly([(b, 0, DZ0), (b, 1.1, DZ0), (b, 1.1, t), (b, 0, t)][::-1], [T('dark', b + 1, DZ0), T('dark', b + 2, DZ0), T('dark', b + 2, t), T('dark', b + 1, t)][::-1], .8)
        else: pic(S, 'dark', a, b, 0, DZ0, top)
    for a, b in WIN:
        for z in SLAT: box(S, 'slat', a + .06, b - .06, -.22, .42, z - .13, z + .13, 'nswtb', (1., 1., 1., 1., .8, .55), names=dict(t='slat'))
        c = (a + b) / 2; box(S, 'metal', c - .1, c + .1, .5, .9, DZ0, 24.2, 'nws', (1.1,) * 6)
    # shop fronts: name board in front, glass set back
    for (a, b), (c, d) in zip(PIL, PIL[1:]):
        pic(S, 'shops', b, c, 3.3, 7.8, 12.45); pic(S, 'shops', b, c, 4.9, 0, 7.8, 1.08); S.poly([(b, 4.9, 7.8), (c, 4.9, 7.8), (c, 3.3, 7.8), (b, 3.3, 7.8)], [T('metal', 0, 0), T('metal', 5, 0), T('metal', 5, 1.6), T('metal', 0, 1.6)], .8)
        for i in range(8): x = b + .16 + (c - b - .32) * i / 7; box(S, 'metal', x - .09, x + .09, 4.05, 4.3, 0, 7.75, 'nws', (1.4,) * 6)
        box(S, 'metal', b, c, 4.0, 4.35, .02, .45, 'wt', (1.1,) * 6)
    # letters
    zm = (Z['band0'] + Z['band1']) / 2 + .1; hl = 5. * 775 / 1795
    for s in (7.1, 35.7): letters(Wt, LT['logo'][0], hl, lambda x, z, d, s=s: (*P(s - x, .43 + d), zm + z))
    flat = lambda x0, z0: (lambda x, z, d: (x0 + x, 3.22 - d, z0 + z))
    letters(Rd, LT['T'][0], 2.1, flat(NX1[0], 10.1)); g, r = LT['EMPO']; letters(Wt, [[[(x * NX1[3] / r / 2.15, z) for x, z in q] for q in c] for c in g], 2.15, flat(NX1[2], 10.1)); g, r = LT['sub']; letters(Wt, [[[(x * 11.2 / r / .72, z) for x, z in q] for q in c] for c in g], .72, flat(17.2, 8.42), .1)
    g, r = LT['n2']; letters(Wt, [[[(x * 11. / r / 1.95, z) for x, z in q] for q in c] for c in g], 1.95, flat(42.2, 9.85))
else:       # ======================================================== b: one drawn picture on flat walls
    wall(S, 'near', *NEAR, 0, Z['top'] - .72, 0.); wall(S, 'far', *FAR, 0, Z['top'] - .72, 0.); pic(S, 'shops', DX0, 55., 3.5, 0, 12.45)
    wall(S, 'near', .6, 48.2, Z['band0'], Z['band1'], .06); wall(S, 'near', 48.45, 51.15, 7.1, 11.75, .1)

OBJ = [m.make() for m in ALL if m.f]
tri = sum(len(p.vertices) - 2 for o in OBJ for p in o.data.polygons); print('>> version', VER, 'triangles', tri, 'meshes', len(OBJ), {o.name: sum(len(p.vertices) - 2 for p in o.data.polygons) for o in OBJ})

# ================================================================ surroundings for the comparison only (same for both, not exported)
def plain(name, rgb): m = neon(name, rgb); m.use_backface_culling = False; return m
def lines_mat():       # tower wall: floor lines only
    m = new('tower'); L = m.node_tree.links.new; g = node(m, 'ShaderNodeNewGeometry'); s = node(m, 'ShaderNodeSeparateXYZ'); L(g.outputs[0], s.inputs[0]); d = node(m, 'ShaderNodeMath', operation='FRACT'); k = node(m, 'ShaderNodeMath', operation='DIVIDE'); k.inputs[1].default_value = 9.9; L(s.outputs[2], k.inputs[0]); L(k.outputs[0], d.inputs[0])
    c = node(m, 'ShaderNodeMath', operation='LESS_THAN'); c.inputs[1].default_value = .16; L(d.outputs[0], c.inputs[0]); x = node(m, 'ShaderNodeMixRGB'); x.inputs[1].default_value = (*lin((21, 17, 20)), 1); x.inputs[2].default_value = (*lin((38, 31, 33)), 1); L(c.outputs[0], x.inputs[0]); e = node(m, 'ShaderNodeEmission'); L(x.outputs[0], e.inputs[0]); out(m, e.outputs[0]); return m
def road_mat():
    m = new('road'); L = m.node_tree.links.new; g = node(m, 'ShaderNodeNewGeometry'); s = node(m, 'ShaderNodeSeparateXYZ'); L(g.outputs[0], s.inputs[0]); r = node(m, 'ShaderNodeMapRange'); r.inputs[1].default_value = -74; r.inputs[2].default_value = -30; L(s.outputs[1], r.inputs[0])
    x = node(m, 'ShaderNodeMixRGB'); x.inputs[1].default_value = (*lin((118, 100, 80)), 1); x.inputs[2].default_value = (*lin((140, 137, 134)), 1); L(r.outputs[0], x.inputs[0]); n = node(m, 'ShaderNodeTexNoise'); n.inputs['Scale'].default_value = 1.7; L(g.outputs[0], n.inputs[0]); q = node(m, 'ShaderNodeMapRange'); q.inputs[3].default_value = .8; q.inputs[4].default_value = 1.2; L(n.outputs[0], q.inputs[0])
    e = node(m, 'ShaderNodeEmission'); L(x.outputs[0], e.inputs[0]); f = node(m, 'ShaderNodeMapRange'); f.inputs[1].default_value = -26; f.inputs[2].default_value = 14; f.inputs[3].default_value = 1; f.inputs[4].default_value = .16; L(s.outputs[1], f.inputs[0]); mu = node(m, 'ShaderNodeMath', operation='MULTIPLY'); L(q.outputs[0], mu.inputs[0]); L(f.outputs[0], mu.inputs[1]); L(mu.outputs[0], e.inputs[1]); out(m, e.outputs[0]); return m
CTX = []
def ctx(name, v, f, m): me = bpy.data.meshes.new(name); me.from_pydata(v, [], f); me.materials.append(m); m.use_backface_culling = False; o = bpy.data.objects.new(name, me); SC.collection.objects.link(o); CTX.append(o); return o
def quad(n, x0, x1, y0, y1, z, m): ctx(n, [(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)], [(0, 1, 2, 3)], m)
def cube(n, x0, x1, y0, y1, z0, z1, m): ctx(n, [(x, y, z) for z in (z0, z1) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))], [(0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7), (4, 5, 6, 7)], m)
if '--no-render' not in ARGS:
    tower = lines_mat(); txt = open(f'{GAME}/tools/yangon/TheCentralData.luau').read(); O = (34999.5, 25096.9); ex, ey = (-.139, .990), (.990, .139)
    for i, lv, pts in re.findall(r'id = (\d+), levels = (\d+), pts = \{ (.*?) \} \}', txt):
        q = [tuple(map(float, a.split(','))) for a in re.findall(r'\{ ([\d., ]+) \}', pts + ' }')]; q = [((x - O[0]) * ex[0] + (z - O[1]) * ex[1] + 1.4, (x - O[0]) * ey[0] + (z - O[1]) * ey[1]) for x, z in q]; n = len(q); H = 284 if lv == '39' else 264
        if i in ('1538365709', '1538365710', '1538365712'): continue      # hidden or not to be seen in the photo
        ctx('tower' + i, [(*p, -2) for p in q] + [(*p, H) for p in q], [(k, (k + 1) % n, n + (k + 1) % n, n + k) for k in range(n)] + [tuple(range(n, 2 * n))], tower)
    cube('slab', 175, 330, 118, 150, -2, 300, tower)          # the third slab at the right edge of the photo
    quad('road', -400, 400, -400, 400, -2.42, road_mat()); pave = plain('pave', (82, 79, 77)); W_ = plain('line', (214, 206, 188)); kr, kw = plain('kr', (124, 34, 40)), plain('kw', (188, 180, 170))
    K = [(-41.8, -12.), (-41.6, -13.7), (-40.4, -17.6), (-38.9, -20.1), (-37.6, -21.5), (-35., -23.5), (-32., -24.4), (-25.8, -24.6)] + [(-25.8 + 6.2 * i, -24.6) for i in range(1, 27)]
    ctx('pavement', [(-40.8, -10., -1.3), (200, -10., -1.3), (200, 60, -1.3), (-40.8, 60, -1.3)], [(0, 1, 2, 3)], pave)
    for i, (a, b) in enumerate(zip(K, K[1:])):
        d = Vector((b[0] - a[0], b[1] - a[1])).normalized(); nn = (d.y * .5, -d.x * .5); a1, b1 = (a[0] - nn[0], a[1] - nn[1]), (b[0] - nn[0], b[1] - nn[1]); q = lambda p: (max(p[0], -40.8), -10., -1.3)
        ctx('kerb', [(*a, -2.42), (*b, -2.42), (*b, -1.55), (*a, -1.55), (*a1, -1.55), (*b1, -1.55)], [(0, 1, 2, 3), (3, 2, 5, 4)], kr if (i < 2 or i in (4, 5) or (i > 6 and i % 2)) else kw); ctx('slope', [(*a1, -1.57), (*b1, -1.57), q(b1), q(a1)], [(0, 1, 2, 3)], pave)
    drive = plain('drive', (96, 84, 92)); ctx('drive', [(-90, -14, -2.4), (-41.8, -14, -2.4), (-40.9, 0, -.85), (-90, 0, -.85), (-40.9, 60, -.85), (-90, 60, -.85)], [(0, 1, 2, 3), (3, 2, 4, 5)], drive)
    for y, x0, L, g in ((-38.4, -53.5, 12, 11), (-48., -60.1, 13.7, 14), (-63.2, -54.3, 14, 14)):
        for i in range(8): X = x0 + i * (L + g); quad('dash', X, X + L, y - .22, y + .22, -2.36, W_)
    cube('next', DX1 + .1, 140, .6, 30, 12.75, 30, plain('nx', (70, 62, 62))); cube('next2', DX1 + .1, 140, 3.6, 30, -2, 12.7, plain('nx2', (88, 76, 66)))
    # two soft lamps, as in the game: warm under the bank's canopy, cool before the shops
    for n, c, e, loc in (('warm', (1, .74, .46), 420, (-16., -4.5, 9.5)), ('cool', (.62, .72, 1), 260, (28., -4., 8.5))): l = bpy.data.lights.new(n, 'POINT'); l.energy = e; l.color = c; l.shadow_soft_size = 2.; l.use_custom_distance = True; l.cutoff_distance = 40; o = bpy.data.objects.new(n, l); o.location = loc; SC.collection.objects.link(o); CTX.append(o)
    wd = bpy.data.worlds.new('w'); SC.world = wd; wd.use_nodes = True; nt = wd.node_tree; bg = next(n for n in nt.nodes if n.type == 'BACKGROUND'); wo = next(n for n in nt.nodes if n.type == 'OUTPUT_WORLD'); lp = nt.nodes.new('ShaderNodeLightPath'); b2 = nt.nodes.new('ShaderNodeBackground'); mx = nt.nodes.new('ShaderNodeMixShader')
    bg.inputs[0].default_value = (AMB, AMB, AMB, 1); b2.inputs[0].default_value = (*lin((10, 9, 17)), 1); nt.links.new(lp.outputs[0], mx.inputs[0]); nt.links.new(bg.outputs[0], mx.inputs[1]); nt.links.new(b2.outputs[0], mx.inputs[2]); nt.links.new(mx.outputs[0], wo.inputs[0])
    SC.render.engine = 'BLENDER_EEVEE'; ev = SC.eevee; ev.taa_render_samples = 64; ev.use_bloom = True; ev.bloom_threshold = .9; ev.bloom_intensity = .035; ev.bloom_radius = 5.; ev.use_gtao = False; ev.use_ssr = False; ev.shadow_cube_size = '1024'; ev.use_soft_shadows = True
    SC.view_settings.view_transform = 'Standard'; SC.view_settings.look = 'None'
    cd = bpy.data.cameras.new('c'); cam = bpy.data.objects.new('c', cd); SC.collection.objects.link(cam); SC.camera = cam; cd.sensor_fit = 'VERTICAL'; cd.sensor_height = 24; cd.lens = 24 * CAM['f'] / CAM['h']; cd.clip_end = 3000; cd.clip_start = .5
    cy, sy, cp, sp = math.cos(CAM['yaw']), math.sin(CAM['yaw']), math.cos(CAM['pitch']), math.sin(CAM['pitch']); fw = Vector((sy * cp, cy * cp, sp)); r = Vector((cy, -sy, 0)); u = r.cross(fw); c, s = math.cos(CAM['roll']), math.sin(CAM['roll']); r, u = c * r + s * u, -s * r + c * u
    def aim(r, u, f, p): cam.matrix_world = Matrix(((r.x, u.x, -f.x, p[0]), (r.y, u.y, -f.y, p[1]), (r.z, u.z, -f.z, p[2]), (0, 0, 0, 1)))
    def shoot(path, w, h, q=93): SC.render.resolution_x, SC.render.resolution_y, SC.render.resolution_percentage = w, h, 100; SC.render.image_settings.file_format = 'JPEG'; SC.render.image_settings.quality = q; SC.render.filepath = path; bpy.ops.render.render(write_still=True)
    aim(r, u, fw, CAM['pos']); shoot(f'{PIC}/{VER}.jpg', 720, 960); print('>> rendered', f'{PIC}/{VER}.jpg')
    def look(p, t, lens=30): f = (Vector(t) - Vector(p)).normalized(); r = f.cross(Vector((0, 0, 1))).normalized(); cd.lens = lens; aim(r, r.cross(f), f, p)
    if '--close' in ARGS:       # a player on the pavement, and from the side
        look((-30, -22, 3.5), (-22, 3, 11), 20); shoot(f'{PIC}/{VER}_near.jpg', 960, 720); look((-62, -6, 4), (-30, 12, 15), 17); shoot(f'{PIC}/{VER}_side.jpg', 960, 720); look((22, -22, 4), (30, 3, 12), 19); shoot(f'{PIC}/{VER}_shops.jpg', 960, 720)
    if '--views' in ARGS:       # four plain views in even light, next to the .glb
        for o in CTX: o.hide_render = True
        bg.inputs[0].default_value = (.75, .75, .78, 1); b2.inputs[0].default_value = (.35, .4, .48, 1); ev.use_bloom = False; sheet.node_tree.nodes[[n.type for n in sheet.node_tree.nodes].index('MATH')].inputs[1].default_value = .5
        for n, p, t, l in (('front', (10, -150, 20), (10, 0, 14), 33), ('back', (10, 210, 40), (10, 0, 14), 33), ('side', (-170, 26, 20), (0, 26, 14), 33), ('threequarter', (-85, -85, 40), (0, 8, 11), 30)): look(p, t, l); shoot(f'{BASE}_{n}.jpg', 960, 540, 85)
# ================================================================ export
for o in CTX: bpy.data.objects.remove(o)
ex = bpy.data.materials.new('central_corner_sheet'); ex.use_nodes = True; nt = ex.node_tree; bs = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(BASE + '_color.png', check_existing=True); nt.links.new(t.outputs[0], bs.inputs['Base Color']); bs.inputs['Roughness'].default_value = .6; ex.use_backface_culling = True
if REAL: t = nt.nodes.new('ShaderNodeTexImage'); t.image = bpy.data.images.load(BASE + '_normal.png', check_existing=True); t.image.colorspace_settings.name = 'Non-Color'; nm = nt.nodes.new('ShaderNodeNormalMap'); nt.links.new(t.outputs[0], nm.inputs[1]); nt.links.new(nm.outputs[0], bs.inputs['Normal'])
def ne(n, rgb, a=1.): m = bpy.data.materials.new(n); m.use_nodes = True; b = next(x for x in m.node_tree.nodes if x.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = (*lin(rgb), 1); m.use_backface_culling = True; b.inputs['Emission'].default_value = (*lin(rgb), 1) if a == 1 else (0, 0, 0, 1); b.inputs['Alpha'].default_value = a; m.blend_method = 'OPAQUE' if a == 1 else 'BLEND'; return m
SW = dict(sheet=ex, neon_warm=ne('Neon_warm', (255, 250, 186)), neon_white=ne('Neon_white', (250, 253, 255)), neon_red=ne('Neon_red', (238, 30, 48)), glass=ne('Glass_clear', (20, 22, 26), .15))
bpy.ops.object.select_all(action='DESELECT')
for o in OBJ: o.data.materials[0] = SW[o.data.materials[0].name]; o.select_set(True)
bpy.ops.export_scene.gltf(filepath=BASE + '.glb', use_selection=True, export_format='GLB', export_apply=True, export_colors=True, export_image_format='AUTO')
print('>> exported', BASE + '.glb', round(os.path.getsize(BASE + '.glb') / 1e6, 2), 'MB')
