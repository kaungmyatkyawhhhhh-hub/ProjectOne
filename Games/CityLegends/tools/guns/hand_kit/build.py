"""blender -b --factory-startup --python tools/guns/hand_kit/build.py [-- noview]   -> HandKit.glb, HandKit.info.json, pictures
The pieces of the robberies' hand games, from our own renders (sheet_hand_kit.png): they stand in the world, on the real door, cart and
glass (owner, 26 Dec: "i dont think all robberies should be in 2d"). Roblox space, studs, front = +Z (towards who looks at it).
One texture (hand_kit_tex.png) for all; what has no picture there takes the white cell and its colours sit in the corners.
  Ring Wheel Lamp   the vault's lock (1 unit = 1 stud here, made bigger in the game)      Pane   the cut-out glass
  Note1 Note2 Dye   the ATM's notes and the red pack         Bundle, Heap (18 of them)    the money on the cart, Cart
  Cctv CctvEye CctvArm      Cutter (its tip at 0,0,0, up = +Y)      Gem"""
import sys, os, json, math, random, struct
D = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [D, os.path.join(D, '..', '..', 'crime_kit')]
from kitlib import *
import kitlib
TEX = 1024.
WHITE = (1000 / TEX, 1000 / TEX)
PI2 = 2 * math.pi


class Piece(Mesh):
    """Mesh with a picture: self.uv(p, n) gives the place in the sheet (p, n before the turn), None = the white cell. A triangle's three
    places are kept in its tag, bake() carries that along."""
    def __init__(self, name): super().__init__(name); self.uv = None
    def face(self, pts, col, nrm=None, cols=None):
        k = len(self.T); L = [V(p) for p in pts]; super().face(pts, col, nrm, cols); new = self.T[k:]
        inv = self.M.inverted(); r = inv.to_3x3()
        for i in range(k, len(self.T)):
            P, N, C, _ = self.T[i]; g = (r @ (P[1] - P[0]).cross(P[2] - P[0])).normalized()
            t = tuple((self.uv(inv @ p, g) if self.uv else None) or WHITE for p in P); self.T[i] = (P, N, C, t)
    def at(self, x=0, y=0, z=0, turn=0, axis='Y', s=1): self.M = Matrix.Translation((x, y, z)) @ Matrix.Rotation(turn, 4, axis) @ Matrix.Scale(s, 4)


def cell(x, y, w, h, u, v): pad = 2; return ((x + pad + max(0, min(1, u)) * (w - 2 * pad)) / TEX, (y + pad + max(0, min(1, v)) * (h - 2 * pad)) / TEX)
FULL = (255, 255, 255)
ring_uv = lambda p, n: cell(0, 0, 512, 512, .5 + p.x / 3.0, .5 - p.y / 3.0)
wheel_uv = lambda p, n: cell(512, 0, 512, 512, .5 + p.x / 2.0, .5 - p.y / 2.0)
STEEL, INK, CREAM, BRASS, SHELL = (118, 124, 133), (34, 36, 41), (232, 222, 200), (214, 162, 74), (206, 210, 214)
Z = (0, 0, 1)


def ring():
    m = Piece('Ring'); m.uv = ring_uv
    m.lathe((0, 0, 0), [(1.45, -.12), (1.45, .12), (1.39, .22), (1.07, .22), (1.0, .13), (1.0, .02)], 36, [mul(FULL, .7), FULL, FULL, mul(FULL, .9), mul(FULL, .5)], axis=Z, sharp=35)
    m.lathe((0, 0, 0), [(1.0, .02), (0, .02)], 36, mul(FULL, .75), axis=Z)
    a, b, c = (-.13, 1.4), (.13, 1.4), (0, 1.03); t = [(*q, .33 if i < 2 else .28) for i, q in enumerate((a, b, c))]; f = [(*q, .2) for q in (a, b, c)]     # the pointer
    m.solid([t, [t[0], t[1], f[1], f[0]], [t[1], t[2], f[2], f[1]], [t[2], t[0], f[0], f[2]]], (0, 1.28, .25), [FULL, FULL, mul(FULL, .8), mul(FULL, .8)])
    return m
def ball(m, c, r, n, k, col, half=False):
    pr = [(r * math.sin(math.pi * i / k), -r * math.cos(math.pi * i / k)) for i in range(k + 1)]
    if half: pr = [(r * math.cos(math.pi / 2 * i / k), r * math.sin(math.pi / 2 * i / k)) for i in range(k + 1)]
    m.lathe(c, [(max(0, a) if a > 1e-4 else 0, b) for a, b in pr], n, col, axis=Z, sharp=60)
def wheel():
    m = Piece('Wheel'); m.uv = wheel_uv
    m.lathe((0, 0, 0), [(.955, .05), (.955, .28), (.925, .33), (.6, .33), (.57, .28), (.19, .28)], 40, [mul(FULL, .75), FULL, FULL, mul(FULL, .85), mul(FULL, .9)], axis=Z, sharp=35)
    m.lathe((0, 0, 0), [(.2, .28), (.2, .5), (.165, .58), (.09, .62), (0, .625)], 14, [mul(FULL, .8), FULL, FULL, FULL], axis=Z, sharp=60)
    m.ring((0, 0, .54), Z, .44, .05, 30, 6, FULL)
    for i in range(3):
        a = math.radians(90 + i * 120); c, s = math.cos(a), math.sin(a); m.cyl((.15 * c, .15 * s, .52), (.42 * c, .42 * s, .54), .042, 6, FULL); ball(m, (.5 * c, .5 * s, .56), .095, 10, 6, FULL)
    return m
def lamp():
    m = Piece('Lamp'); m.lathe((0, 0, 0), [(.12, 0), (.12, .05), (.095, .07)], 14, [(70, 72, 78), (96, 98, 104)], axis=Z); ball(m, (0, 0, .06), .09, 14, 4, FULL, half=True); return m
def note(name, bend):
    W, H = 2.28, 1.0; m = Piece(name); nx, ny = 9, 2; P = lambda i, j: ((i / nx - .5) * W, (j / ny - .5) * H, bend(i / nx - .5, j / ny - .5)); m.uv = lambda p, n: cell(0, 520, 640, 280, p.x / W + .5, .5 - p.y / H)
    def nrm(i, j):
        e = .02; u, v = i / nx - .5, j / ny - .5; a = V((W * e, 0, bend(u + e, v) - bend(u, v))); b = V((0, H * e, bend(u, v + e) - bend(u, v))); return a.cross(b).normalized()
    sh = lambda i, j: mul(FULL, max(.7, min(1, .82 + .45 * nrm(i, j).x + .25 * nrm(i, j).y + .1)))       # the bend's own light and shade
    for i in range(nx):
        for j in range(ny):
            q = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]; m.face([P(*k) for k in q], FULL, [nrm(*k) for k in q], [sh(*k) for k in q]); q = q[::-1]; m.face([V(P(*k)) - nrm(*k) * .012 for k in q], FULL, [-nrm(*k) for k in q], [mul(sh(*k), .86) for k in q])
    return m
L, W, H = 2.28, 1.0, .5
def brick(m, tint=FULL, band=CREAM, low=.62, bottom=True):
    """A bundle lying flat, its middle at 0: notes on top, paper edges round it, a band. low = how dark its foot is."""
    def uv(p, n):
        if abs(n.y) > .5: return cell(0, 520, 640, 280, p.x / L + .5, .5 + p.z / W)
        return cell(660, 520, 320, 160, (p.x if abs(n.z) > abs(n.x) else p.z) / L + .5, .5 - p.y / H)
    m.uv = uv; b = .035; x, y, z = L / 2, H / 2, W / 2; hi, lo = tint, mul(tint, low)
    top = [(-x + b, y, z - b), (x - b, y, z - b), (x - b, y, -z + b), (-x + b, y, -z + b)]; ru = [(-x, y - b, z), (x, y - b, z), (x, y - b, -z), (-x, y - b, -z)]; rd = [(p[0], -y, p[2]) for p in ru]
    w = .2                                                                   # (nothing under the band: two faces close together flicker)
    for s0, s1 in ((-x, -w), (w, x)):
        t0, t1 = max(s0, -x + b), min(s1, x - b); c = mul(hi, .96); d = mul(hi, .92)
        m.face([(t0, y, z - b), (t1, y, z - b), (t1, y, -z + b), (t0, y, -z + b)], hi)
        for g in (1, -1):
            q = [(s0, y - b, g * z), (s1, y - b, g * z), (t1, y, g * (z - b)), (t0, y, g * (z - b))]; r = [(s0, -y, g * z), (s1, -y, g * z), (s1, y - b, g * z), (s0, y - b, g * z)]
            m.face(q if g > 0 else q[::-1], c); m.face(r if g > 0 else r[::-1], hi, None, [lo, lo, d, d] if g > 0 else [d, d, lo, lo])
    for g in (1, -1):
        q = [(g * x, y - b, z), (g * x, y - b, -z), (g * (x - b), y, -z + b), (g * (x - b), y, z - b)]; r = [(g * x, -y, z), (g * x, -y, -z), (g * x, y - b, -z), (g * x, y - b, z)]
        m.face(q if g > 0 else q[::-1], mul(hi, .96)); m.face(r if g > 0 else r[::-1], hi, None, [lo, lo, d, d] if g > 0 else [d, d, lo, lo])
    if bottom: m.face(rd[::-1], lo)
    m.uv = None; e = .03; ty, tz = y + e, z + e; F = [((ty, tz), (ty, -tz), 1.), ((-y, tz), (ty, tz), .9), ((ty, -tz), (-y, -tz), .9)]        # the band: top and two sides, a thin edge
    for (y0, z0), (y1, z1), k in F: m.solid([[(-w, y0, z0), (w, y0, z0), (w, y1, z1), (-w, y1, z1)]], (0, 0, 0), [mul(band, k)])
    for s in (-1, 1):
        for a, b_, k in (((ty, tz), (ty, -tz), .8), ((-y, tz), (ty, tz), .7), ((ty, -tz), (-y, -tz), .7)):
            q = [(s * w, *a), (s * w, *b_), (s * w, *(V(b_) * (1 - e / max(abs(b_[0]), abs(b_[1]))))), (s * w, *(V(a) * (1 - e / max(abs(a[0]), abs(a[1])))))]; g = (V(q[1]) - V(q[0])).cross(V(q[2]) - V(q[0])); m.face(q if g.x * s > 0 else q[::-1], mul(band, k))
def bundle(): m = Piece('Bundle'); brick(m); return m
def dye():
    m = Piece('Dye'); brick(m, tint=(255, 104, 92), band=(150, 20, 16)); m.uv = None
    m.plank((-.32, .25, -.27), (.32, .47, .27), 0, '+y', INK, ch=.05); m.M = Matrix.Translation((0, .46, 0)) @ Matrix.Rotation(-math.pi / 2, 4, 'X'); m.lathe((0, 0, 0), [(.12, 0), (.1, .06), (.055, .1), (0, .115)], 12, (255, 58, 44), axis=Z, sharp=70); m.M = Matrix.Identity(4); return m
S = .66       # how big a bundle lies on the cart
def heap_places():
    random.seed(5); out = []
    for layer, (nz, zs) in enumerate(((3, (.78, 0, -.78)), (2, (.4, -.38)), (1, (.02,)))):
        for z in zs:
            for i in (-1, 0, 1): out.append((i * 1.58 + random.uniform(-.03, .03), (layer + .5) * H * S + .022 * layer, z + random.uniform(-.02, .02), random.uniform(-.09, .09)))
    return out
def heap():
    m = Piece('Heap')
    for i, (x, y, z, a) in enumerate(heap_places()): m.at(x, y, z, a, s=S); brick(m, low=.45 if i < 9 else .55, bottom=False, tint=mul(FULL, .86 if i < 9 else .95 if i < 15 else 1))
    m.M = Matrix.Identity(4); return m
def cart():       # its deck is at y = 0 (the heap stands there), its wheels at -3.2
    m = Piece('Cart'); P, K, B = (128, 134, 143), (50, 54, 61), (30, 31, 35)
    m.box((-2.5, -.16, -1.5), (2.5, 0, 1.5), K)
    for lo, hi in (((-2.62, -.24, 1.5), (2.62, .22, 1.62)), ((-2.62, -.24, -1.62), (2.62, .22, -1.5)), ((-2.62, -.24, -1.5), (-2.5, .22, 1.5)), ((2.5, -.24, -1.5), (2.62, .22, 1.5))): m.box(lo, hi, P)
    m.box((-2.44, -2.5, -1.44), (2.44, -2.36, 1.44), K)
    for x in (-2.44, 2.44):
        for z in (-1.44, 1.44):
            m.cyl((x, -2.72, z), (x, -.24, z), .09, 8, P, cuts=[.15, .85]); m.cyl((x - .09, -2.96, z), (x + .09, -2.96, z), .24, 12, B, caps='-+'); m.box((x - .14, -2.8, z - .1), (x + .14, -2.66, z + .1), P)
    for z in (-1.2, 1.2): m.cyl((2.62, .05, z), (3.15, .75, z), .07, 6, P)
    m.cyl((3.15, .75, -1.35), (3.15, .75, 1.35), .1, 8, (196, 52, 40), caps='-+'); return m
def cctv():
    m = Piece('Cctv'); c = lambda p, z0, z1, col, caps='-+': m.prism(p, 2, z0, z1, col, caps)
    box8 = lambda w, h, b: [(-w + b, -h), (w - b, -h), (w, -h + b), (w, h - b), (w - b, h), (-w + b, h), (-w, h - b), (-w, -h + b)]
    c(box8(.44, .35, .1), -1.0, .7, SHELL, '-'); c(box8(.44, .35, .1), .7, .74, INK, '+'); c([(-.54, .36), (.54, .36), (.54, .43), (-.54, .43)], -1.0, .98, mul(SHELL, 1.08))
    m.lathe((0, 0, .74), [(.3, 0), (.3, .12), (.24, .12), (.2, .04)], 16, [INK, STEEL, INK], axis=Z); return m
def eye(): m = Piece('CctvEye'); m.lathe((0, 0, .75), [(.215, 0), (.19, .07), (.11, .12), (0, .14)], 16, [mul(FULL, .55), mul(FULL, .8), FULL], axis=Z, sharp=70); return m
def arm(): m = Piece('CctvArm'); m.cyl((0, .43, -.25), (0, 7, -.25), .08, 8, STEEL, cuts=[.03]); m.cyl((0, .43, -.25), (0, .52, -.25), .2, 10, mul(SHELL, .9), caps='+'); return m
def cutter():     # a glazier's pen, tip at 0
    m = Piece('Cutter'); up = (0, 1, 0); m.lathe((0, 0, 0), [(0, 0), (.035, .03), (.06, .22), (.11, .34)], 10, [(228, 234, 240), STEEL, STEEL], axis=up); m.lathe((0, 0, 0), [(.11, .34), (.15, .38), (.16, .62), (.13, .66)], 10, [BRASS, BRASS, mul(BRASS, .8)], axis=up)
    m.lathe((0, 0, 0), [(.13, .66), (.19, .74), (.2, .95), (.175, .99), (.2, 1.03), (.2, 1.24), (.175, 1.28), (.2, 1.32), (.2, 1.5), (.16, 1.62)], 10, [INK, INK, (20, 21, 24), INK, INK, (20, 21, 24), INK, INK, INK], axis=up); m.lathe((0, 0, 0), [(.16, 1.62), (.17, 1.86), (.12, 2.0), (0, 2.04)], 10, [BRASS, BRASS, mul(BRASS, 1.1)], axis=up); return m
def gem():
    import bmesh; bm = bmesh.new(); R = lambda n, r, y, o=0: [bm.verts.new((r * math.cos(PI2 * (i + o) / n), y, r * math.sin(PI2 * (i + o) / n))) for i in range(n)]
    R(8, .56, .36); R(8, .8, .24, .5); R(16, 1, .03); R(16, 1, -.03); R(8, .5, -.5, .5); R(1, 0, -.86); bmesh.ops.convex_hull(bm, input=bm.verts); bmesh.ops.dissolve_limit(bm, angle_limit=.03, verts=bm.verts, edges=bm.edges)
    m = Piece('Gem'); random.seed(11); q = [90, 118, 146, 175, 205, 235, 255]
    for f in bm.faces: n = f.normal; k = 214 if n.y > .9 else random.choice(q); m.face([v.co for v in f.verts], (k, k, k))
    bm.free(); return m
def pane(): m = Piece('Pane'); m.lathe((0, 0, 0), [(0, -.03), (.97, -.03), (1, -.01), (1, .01), (.97, .03), (0, .03)], 26, [(205, 226, 232), FULL, FULL, FULL, (225, 240, 245)], axis=Z); return m


ALL = [ring, wheel, lamp, pane, lambda: note('Note1', lambda u, v: .2 * math.sin(u * 4.4 + .5) + .36 * v * u), lambda: note('Note2', lambda u, v: .7 * (u + .12) ** 2 - .14 * math.sin(u * 7) + .4 * v * u - .1), dye, bundle, heap, cart, cctv, eye, arm, cutter, gem]
SHADE = {'Cart', 'Cctv', 'Dye', 'Wheel', 'CctvArm', 'Cutter'}


def write(path, parts):
    """kitlib.write_glb with the picture and its places."""
    parts = list(parts)
    for n, x in (('KitRef', 0), ('KitRefX', 100)): m = Piece(n); m.box((x - .5, -30.5, -.5), (x + .5, -29.5, .5), (90, 90, 90)); parts.append(m)
    buf = bytearray(); views = []; accs = []; meshes = []; nodes = []; info = {}
    def put(data, target=None):
        while len(buf) % 4: buf.append(0)
        views.append({k: v for k, v in dict(buffer=0, byteOffset=len(buf), byteLength=len(data), target=target).items() if v is not None}); buf.extend(data); return len(views) - 1
    def acc(data, ct, n, ty, target, **k): accs.append(dict(bufferView=put(data, target), componentType=ct, count=n, type=ty, **k)); return len(accs) - 1
    for m in parts:
        A = [p for t in m.T for p in t[0]]; lo = [min(p[k] for p in A) for k in range(3)]; hi = [max(p[k] for p in A) for k in range(3)]; c = [(a + b) / 2 for a, b in zip(lo, hi)]; idx = {}; R = []; I = []
        for P, N, C, U in m.T:
            for p, n, q, u in zip(P, N, C, U):
                e = (tuple(round(p[k] - c[k], 5) for k in range(3)), tuple(round(x, 4) for x in n), tuple(int(round(x)) for x in q), tuple(round(x, 5) for x in u))
                if e not in idx: idx[e] = len(R); R.append(e)
                I.append(idx[e])
        f = lambda i, w: b''.join(struct.pack('<%df' % w, *r[i]) for r in R); n = len(R)
        at = dict(POSITION=acc(f(0, 3), 5126, n, 'VEC3', 34962, min=[min(r[0][k] for r in R) for k in range(3)], max=[max(r[0][k] for r in R) for k in range(3)]), NORMAL=acc(f(1, 3), 5126, n, 'VEC3', 34962), TEXCOORD_0=acc(f(3, 2), 5126, n, 'VEC2', 34962), COLOR_0=acc(b''.join(struct.pack('<4B', *r[2], 255) for r in R), 5121, n, 'VEC4', 34962, normalized=True))
        meshes.append(dict(name=m.name, primitives=[dict(attributes=at, indices=acc(struct.pack('<%dH' % len(I), *I), 5123, len(I), 'SCALAR', 34963), material=0)])); nodes.append(dict(name=m.name, mesh=len(meshes) - 1, translation=c))
        info[m.name] = dict(centre=[round(x, 4) for x in c], size=[round(b - a, 4) for a, b in zip(lo, hi)], tris=len(m.T))
    png = put(open(os.path.join(D, 'hand_kit_tex.png'), 'rb').read())
    g = dict(asset=dict(version='2.0', generator='hand_kit'), scene=0, scenes=[dict(nodes=list(range(len(nodes))))], nodes=nodes, meshes=meshes, images=[dict(bufferView=png, mimeType='image/png')], samplers=[{}], textures=[dict(source=0, sampler=0)],
             materials=[dict(name='kit', pbrMetallicRoughness=dict(baseColorTexture=dict(index=0), metallicFactor=0, roughnessFactor=.6))], accessors=accs, bufferViews=views, buffers=[dict(byteLength=len(buf))])
    js = json.dumps(g, separators=(',', ':')).encode(); js += b' ' * (-len(js) % 4); buf += b'\0' * (-len(buf) % 4)
    with open(path, 'wb') as o: o.write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(buf)) + struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(buf), b'BIN\0') + bytes(buf))
    return info


def look(parts):
    """All pieces side by side, back faces hidden like in Roblox: front, back, side, threequarter."""
    import bpy
    from mathutils import Euler
    sc = bpy.context.scene; [bpy.data.objects.remove(o) for o in list(bpy.data.objects)]; B = lambda p: V((p[0], -p[2], p[1])); lin = lambda x: ((x / 255 + .055) / 1.055) ** 2.4
    mt = bpy.data.materials.new('k'); mt.use_nodes = True; mt.use_backface_culling = True; nt = mt.node_tree; b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); i = nt.nodes.new('ShaderNodeTexImage'); i.image = bpy.data.images.load(os.path.join(D, 'hand_kit_tex.png')); q = nt.nodes.new('ShaderNodeVertexColor'); q.layer_name = 'Col'; x = nt.nodes.new('ShaderNodeMixRGB'); x.blend_type = 'MULTIPLY'; x.inputs[0].default_value = 1
    nt.links.new(i.outputs[0], x.inputs[1]); nt.links.new(q.outputs[0], x.inputs[2]); nt.links.new(x.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .5
    BIG = dict(Ring=1, Wheel=1.3, Lamp=8, Pane=1, Note1=1.2, Note2=1.2, Dye=1.2, Bundle=1.2, Heap=.62, Cart=.5, Cctv=1.4, CctvEye=5, CctvArm=.42, Cutter=1.4, Gem=1.4); objs = []
    for k, m in enumerate(parts):
        me = bpy.data.meshes.new(m.name); v = [B(p) for t in m.T for p in t[0]]; c = sum(v, V((0, 0, 0))) / len(v); lo = [min(p[j] for p in v) for j in range(3)]; hi = [max(p[j] for p in v) for j in range(3)]; c = V([(a + b_) / 2 for a, b_ in zip(lo, hi)]); me.from_pydata([p - c for p in v], [], [(j, j + 1, j + 2) for j in range(0, len(v), 3)])
        a = me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER'); uv = me.uv_layers.new(name='u'); j = 0; N = []
        for P, Nn, C, U in m.T:
            for n, cc, u in zip(Nn, C, U): a.data[j].color = (*[lin(z) for z in cc], 1); uv.data[j].uv = (u[0], 1 - u[1]); N.append(B(n)); j += 1
        me.use_auto_smooth = True; me.normals_split_custom_set(N); [setattr(p, 'use_smooth', True) for p in me.polygons]; me.materials.append(mt); o = bpy.data.objects.new(m.name, me); sc.collection.objects.link(o); o.scale = [BIG[m.name]] * 3; o.location = ((k % 5 - 2) * 3.6, 0, (1 - k // 5) * 3.5); objs.append(o)
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.5, .53, .58, 1); bg.inputs[1].default_value = .8
    l = bpy.data.lights.new('s', 'SUN'); l.energy = 2.2; lo_ = bpy.data.objects.new('s', l); sc.collection.objects.link(lo_); lo_.rotation_euler = (math.radians(50), 0, math.radians(-30)); cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co; cam.type = 'ORTHO'; cam.ortho_scale = 18.4; co.location = (0, -30, 0); co.rotation_euler = (math.pi / 2, 0, 0)
    sc.render.engine = 'BLENDER_EEVEE'; sc.view_settings.view_transform = 'Standard'; sc.render.resolution_x, sc.render.resolution_y = 1500, 880
    for n, e in dict(front=(0, 0, 0), back=(0, 0, 180), side=(0, 0, 90), threequarter=(28, 0, -35)).items():
        for o in objs: o.rotation_euler = (Euler([math.radians(z) for z in (e[0], 0, 0)]).to_matrix() @ Euler((0, 0, math.radians(e[2]))).to_matrix()).to_euler()
        sc.render.filepath = os.path.join(D, 'HandKit_%s.png' % n); bpy.ops.render.render(write_still=True)


P = [f() for f in ALL]
for m in P:
    if m.name in SHADE: bake([m], [m], max(.35, .12 * max((max(p[k] for t in m.T for p in t[0]) - min(p[k] for t in m.T for p in t[0])) for k in range(3))), k=.8)
info = write(os.path.join(D, 'HandKit.glb'), P); info['heap'] = [[round(x, 4) for x in q] for q in heap_places()]; info['bundle_scale'] = S; json.dump(info, open(os.path.join(D, 'HandKit.info.json'), 'w'), indent=1)
for m in P:
    bad = flicker([m]); print('PART %-8s %5d tris  size %s  centre %s  flicker %d  open %d' % (m.name, info[m.name]['tris'], info[m.name]['size'], info[m.name]['centre'], sum(v[0] for v in bad.values()), sum(open_edges(m).values()))); [print('    ', k[4:], v[1]) for k, v in list(bad.items())[:3]]
print('TOTAL', sum(info[m.name]['tris'] for m in P))
if 'noview' not in sys.argv: look(P)
