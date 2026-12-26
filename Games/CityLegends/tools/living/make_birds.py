"""make_birds.py (26 Dec 2026): Yangon's house crow (body + ONE wing for both sides) and one dry street leaf.

  blender -b --factory-startup -P tools/living/make_birds.py -- [--render <dir>]    writes imports/sync/crow_body.glb,
      crow_wing.glb, street_leaf.glb, prints sizes and pivots, and (with --render) test pictures of the written files
  python tools/living/make_birds.py sheet <dir>                                      the contact sheet from those pictures

Shape: traced from two photos of crows in Yangon (Inya Lake, 2010: oiseaux.net, Yann Cambon) and one flying house crow
(Commons, Dhrangadrha); looked at only, not kept. Yangon's bird is the dark race: slate neck, no pale collar.
Axes in Studio: beak / leading edge = -Z, up = +Y, right = +X. 3 studs = 1 m. The files are written half turned about Y
(x and z negated), because Roblox's .glb import turns them back (see tools/yangon/city/glb.py).
Origin of the crow = the middle between its shoulders. Origin of the wing = the shoulder joint.
The wing is the same above and below (flat middle plane), so the left wing = the right wing turned half round Z:
  right = body * CFrame.new( SX, 0, 0) * CFrame.Angles(0, 0,  a)          a = wing angle, + is up
  left  = body * CFrame.new(-SX, 0, 0) * CFrame.Angles(0, 0, math.pi - a)
Colours are corner colours (screen values, as Roblox reads them), soft shadows baked in; no picture, no see-through part."""
import json, math, os, sys
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
OUT = os.environ.get("BIRDS_OUT") or os.path.join(ROOT, "imports", "sync")   # (another folder for tests)
CM = 0.03                      # studs per cm
PITCH = float(os.environ.get("BIRDS_PITCH", 30))                     # body angle when it sits (nose up)
HEAD_UP = float(os.environ.get("BIRDS_HEAD", 18))                   # the head is lifted this much against the photo, so one body does for sitting and flying
SHOULDER = (2.0, -0.3, 2.7)    # forward, up, right in cm, in the traced frame
FOLD = dict(sx=.68, sz=.42, pos=(1.0, -2.0, 4.15), back=(-.115, .125, 1.0), roll=70)  # wing when it sits: size factors, joint, axis, tilt
WING_ANGLES = (55, 20, -12, -38)

# ---------------------------------------------------------------- the crow, traced (photo pixels -> cm in the body's own frame)
def px(x, y, a=math.radians(36), s=40 / 505):
    dx, dy = (x - 668) * s, (y - 425) * s
    return (-math.cos(a) * dx - math.sin(a) * dy, math.sin(a) * dx - math.cos(a) * dy)
def turn(p, deg, c):
    a = math.radians(deg); x, y = p[0] - c[0], p[1] - c[1]
    return (c[0] + x * math.cos(a) - y * math.sin(a), c[1] + x * math.sin(a) + y * math.cos(a))
NAPE = px(594, 366)
def head(x, y, k=1.0): return turn(px(x, y), HEAD_UP * k, NAPE)

# sunlit feathers measured in the Yangon photos: neck 67 82 106, wing 62 80 134, long feathers 80 83 108, breast 47 57 76, bill 22 24 31
FACE, HEADC, NECK, SLATE = (30, 31, 37), (40, 44, 54), (106, 112, 126), (76, 82, 95)
BACK, BELLY, TAIL, BILL, LEG = (58, 64, 82), (56, 60, 71), (50, 53, 65), (28, 29, 33), (50, 49, 52)
def mix(a, b, t): return tuple(x + (y - x) * t for x, y in zip(a, b))

class Geo:
    """Corners in cm: (forward, up, right). Faces keep their own colour per corner."""
    def __init__(self): self.V, self.F, self.C = [], [], []
    def v(self, p, c): self.V.append(tuple(p)); self.C.append(tuple(c)); return len(self.V) - 1
    def f(self, *i): self.F.append(tuple(i))
    def loft(self, rings, cap0=True, cap1=True):
        n = len(rings[0])
        for a, b in zip(rings, rings[1:]):
            for i in range(n):
                j = (i + 1) % n
                if i % 2: self.f(a[i], a[j], b[j]); self.f(a[i], b[j], b[i])
                else: self.f(a[i], a[j], b[i]); self.f(a[j], b[j], b[i])
        if cap0: [self.f(rings[0][0], rings[0][i + 1], rings[0][i]) for i in range(1, n - 1)]
        if cap1: [self.f(rings[-1][0], rings[-1][i], rings[-1][i + 1]) for i in range(1, n - 1)]

def plate(outline, inner, G, colour, up=0.0):
    """A closed flat lens: outline (forward, side, half thickness or nothing), inner points (.., half thickness); the same above and below."""
    import mathutils
    from mathutils.geometry import delaunay_2d_cdt
    n = len(outline); pts = [mathutils.Vector(p[:2]) for p in outline + inner]
    vs, _, fs, ov, _, _ = delaunay_2d_cdt(pts, [], [list(range(n))], 1, 1e-6)
    assert len(vs) == len(pts), "the outline crosses itself"
    back = [o[0] for o in ov]; th = [p[2] if len(p) > 2 else 0 for p in outline + inner]
    top = [G.v((p[0], up + t, p[1]), colour(p)) for p, t in zip(outline + inner, th)]
    bot = [G.v((p[0], up - t, p[1]), colour(p)) if t else top[i] for i, (p, t) in enumerate(zip(outline + inner, th))]
    for a, b, c in fs:
        a, b, c = back[a], back[b], back[c]
        G.f(top[a], top[b], top[c]); G.f(bot[a], bot[c], bot[b])
    for i in range(n):   # the small wall where an outline point has thickness
        j = (i + 1) % n
        if th[i]: G.f(top[i], bot[i], top[j])
        if th[j]: G.f(bot[i], bot[j], top[j])

def crow_body():
    G = Geo()
    # rings: top point, bottom point, half width, colour of the top, the side, the bottom
    R = [(head(558, 321), head(560, 365), 1.40, FACE, FACE, FACE),
         (head(580, 314), head(567, 376), 2.10, HEADC, HEADC, FACE),
         (head(607, 327, .55), head(574, 397, .55), 2.45, mix(HEADC, NECK, .75), NECK, mix(HEADC, SLATE, .6)),
         (px(640, 374), px(586, 428), 2.95, NECK, NECK, SLATE),
         (px(672, 401), px(606, 466), 3.55, mix(BACK, NECK, .25), BACK, SLATE),
         (px(706, 425), px(638, 503), 3.75, BACK, BACK, SLATE),
         (px(750, 454), px(690, 526), 3.45, BACK, BELLY, BELLY),
         (px(792, 486), px(752, 542), 2.65, BACK, TAIL, BELLY),
         ((-15.0, 1.35), (-15.6, -.55), 1.60, TAIL, TAIL, BELLY)]
    rings = []
    for T, B, w, ct, cs, cb in R:
        c = ((T[0] + B[0]) / 2, (T[1] + B[1]) / 2); h = ((T[0] - B[0]) / 2, (T[1] - B[1]) / 2); ring = []
        for k in range(8):
            a = math.pi / 2 - k * math.pi / 4; s, q = math.sin(a), math.cos(a)
            col = mix(cs, ct, s) if s > 0 else mix(cs, cb, -s)
            ring.append(G.v((c[0] + h[0] * s, c[1] + h[1] * s, w * q), col))
        rings.append(ring)
    G.loft(rings)
    # bill: a deep, arched wedge, its root inside the face
    def bring(x, top, bot, w):
        m = (top + bot) / 2
        return [G.v((*head(x, top), 0), BILL), G.v((*head(x, m), w), BILL), G.v((*head(x, bot), 0), BILL), G.v((*head(x, m), -w), BILL)]
    a, b = bring(566, 327, 361, 1.05), bring(531, 331.5, 356.5, .72); G.loft([a, b][::-1], cap0=False)
    t = G.v((*head(506, 354), 0), mix(BILL, (70, 72, 80), .3)); [G.f(t, b[(i + 1) % 4], b[i]) for i in range(4)]
    # eyes: a small dark bead with a light corner on top
    for s in (1, -1):
        e = [G.v((*head(x, y), s * w), c) for x, y, w, c in ((579, 333, 1.86, (112, 114, 122)), (586, 341, 1.94, (16, 16, 20)), (579, 349, 1.94, (16, 16, 20)), (572, 341, 1.80, (16, 16, 20)))]
        o = G.v((*head(579, 341), s * 2.2), (24, 22, 24)); i = G.v((*head(579, 341), s * 1.2), FACE)
        for k in range(4):
            q = (k + 1) % 4
            G.f(*((o, e[k], e[q]) if s > 0 else (o, e[q], e[k])))
        G.f(*((e[0], e[2], e[1]) if s > 0 else (e[0], e[1], e[2]))); G.f(*((e[0], e[3], e[2]) if s > 0 else (e[0], e[2], e[3])))
    # tail: a flat fan with a round end
    top = px(826, 520)[1]
    out = [(-12.5, -1.5), (-22.6, -2.9), (-24.6, -1.9), (-25.1, 0), (-24.6, 1.9), (-22.6, 2.9), (-12.5, 1.5)]
    plate(out, [(-14.0, 0, .75), (-22.0, 0, .32)], G, lambda p: mix(BACK, TAIL, min(1, (-12.5 - p[0]) / 9)), up=.45)
    # legs, upright when the body sits at PITCH
    def world(f, u, a=-math.radians(PITCH)): return (f * math.cos(a) - u * math.sin(a), f * math.sin(a) + u * math.cos(a))
    hip = px(692, 512)
    for s in (1, -1):
        def ring3(at, r, side, c): return [G.v((at[0] + r * math.cos(k * 2.0944), at[1] + r * .3 * math.cos(k * 2.0944), s * side + r * math.sin(k * 2.0944)), c) for k in range(3)]
        def pt(f, u): d = world(f, u); return (hip[0] + d[0], hip[1] + d[1])
        G.loft([ring3(pt(0, 0), 1.5, 1.8, BELLY), ring3(pt(-.7, -3.4), .55, 1.9, LEG), ring3(pt(.4, -6.2), .32, 1.9, LEG)])
        toe = [G.v((*pt(f, -6.6), s * 1.9 + r), LEG) for f, r in ((3.2, 0), (.7, .8), (-1.3, 0), (.7, -.8))]; ank = G.v((*pt(.4, -5.6), s * 1.9), LEG)
        for k in range(4): G.f(ank, toe[(k + 1) % 4], toe[k])
        G.f(toe[0], toe[1], toe[2]); G.f(toe[0], toe[2], toe[3])
    G.foot = world(.7, -6.6); G.foot = (hip[0] + G.foot[0], hip[1] + G.foot[1])
    return G

def crow_wing():
    G = Geo(); cov, fea, tip = (61, 67, 87), (52, 55, 67), (46, 48, 58)
    # (forward, along the wing): root, bend of the wing, four finger feathers, the straight rear edge
    out = [(1.9, -1.6), (4.6, 12.5), (3.9, 21.5), (5.6, 30.0), (2.3, 24.6, .16), (3.0, 34.6), (0, 25.6, .2), (-.8, 36.0), (-2.7, 25.0, .16), (-4.9, 33.6), (-8.0, 23.5), (-10.7, 11.0), (-8.8, .2)]
    inner = [(.6, .5, 1.05), (1.6, 13.0, .75)]
    def colour(p):
        c = mix(cov, fea, min(1, max(0, (2.0 - p[0]) / 7)))
        return mix(c, tip, min(1, max(0, (p[1] - 18) / 14)))
    plate(out[::-1], inner, G, colour)
    return G

def leaf():
    """Two thin wedges that share the middle rib: 8 triangles, closed, folded, one tip curled up. 0.70 studs long."""
    G = Geo(); L = .70 / CM
    dry, rib, edge = (156, 112, 72), (108, 74, 47), (124, 86, 54)
    for s, u0, u1, w0, w1 in ((1, 2.7, 3.4, 4.7, 3.7), (-1, 1.9, 2.3, 5.1, 4.4)):   # the two halves are not alike: a dry leaf
        B, T = G.v((-L / 2, .5, 0), rib), G.v((L / 2, 3.4, .8), edge)
        a, b = G.v((-L * .23, u0, s * w0), dry), G.v((L * .13, u1, s * w1), mix(dry, edge, .5))
        for q in ((B, a, b), (B, b, T), (B, T, a), (a, T, b)): G.f(*q)
    return G

# ---------------------------------------------------------------- to Studio space, shading, file
def solid(G, origin, scale):
    """-> list of closed islands in Studio studs, every face turned outward."""
    import mathutils
    V = [mathutils.Vector(((r - origin[2]) * scale, (u - origin[1]) * scale, -(f - origin[0]) * scale)) for f, u, r in G.V]
    par = list(range(len(V)))
    def root(i):
        while par[i] != i: par[i] = par[par[i]]; i = par[i]
        return i
    for f in G.F: par[root(f[1])] = root(f[0]); par[root(f[2])] = root(f[0])
    isl = {}
    for f in G.F: isl.setdefault(root(f[0]), []).append(f)
    F = []
    for fs in isl.values():
        use = {}
        for f in fs:
            for k in range(3): e = (f[k], f[(k + 1) % 3]); use[e] = use.get(e, 0) + 1
        # one winding inside the island (walk over shared edges), then outward by volume
        todo, done, by = [0], {0: tuple(fs[0])}, {}
        for i, f in enumerate(fs):
            for k in range(3): by.setdefault(frozenset((f[k], f[(k + 1) % 3])), []).append(i)
        while todo:
            i = todo.pop(); f = done[i]
            for k in range(3):
                a, b = f[k], f[(k + 1) % 3]
                for j in by[frozenset((a, b))]:
                    if j in done or len(by[frozenset((a, b))]) != 2: continue
                    g = fs[j]; same = any((g[q], g[(q + 1) % 3]) == (a, b) for q in range(3))
                    done[j] = (g[0], g[2], g[1]) if same else g; todo.append(j)
        if len(done) < len(fs): done = {i: f for i, f in enumerate(fs)}
        out = list(done.values()); c = sum((V[i] for f in out for i in f), mathutils.Vector()) / (3 * len(out))
        vol = sum((V[a] - c).dot((V[b] - c).cross(V[d] - c)) for a, b, d in out) / 6
        F += [(a, d, b) for a, b, d in out] if vol < 0 else out
    return V, F

def shade(V, F, C, crease=48, reach=.09, dark=.42):
    """Per corner: soft normal (up to the crease angle) and a colour with soft baked shadow (short rays)."""
    import mathutils
    from mathutils.bvhtree import BVHTree
    tree = BVHTree.FromPolygons(V, F); N = [(V[b] - V[a]).cross(V[c] - V[a]) for a, b, c in F]
    at = {}
    for i, f in enumerate(F):
        for v in f: at.setdefault(v, []).append(i)
    g = math.pi * (3 - math.sqrt(5)); dirs = [mathutils.Vector((math.cos(g * i) * math.sqrt(1 - z * z), math.sin(g * i) * math.sqrt(1 - z * z), z)) for i in range(96) for z in [1 - (2 * i + 1) / 96]]
    lim = math.cos(math.radians(crease)); out = []
    for i, f in enumerate(F):
        for v in f:
            n = sum((N[j] for j in at[v] if N[j].normalized().dot(N[i].normalized()) > lim), mathutils.Vector()).normalized()
            p = V[v].lerp(sum((V[k] for k in f), mathutils.Vector()) / 3, .12) + N[i].normalized() * .002
            hit = tot = 0
            for d in dirs:
                w = d.dot(n)
                if w <= .05: continue
                tot += w; r = tree.ray_cast(p, d, reach)
                if r[0] is not None: hit += w * (1 - r[3] / reach * .5)
            k = 1 - min(dark, hit / tot * .8)
            out.append((v, n, tuple(c * k for c in C[v])))
    return out

def write(name, G, origin, scale, **kw):
    sys.path.insert(0, os.path.join(ROOT, "tools", "yangon", "city"))
    from glb import Mesh, write_glb
    V, F = solid(G, origin, scale); m = Mesh()
    for v, n, c in shade(V, F, G.C, **kw):
        m.P.append(tuple(V[v])); m.N.append(tuple(n)); m.U.append((0, 0)); m.C.append(tuple(int(round(max(0, min(255, x)))) for x in c)); m.T.append(len(m.T))
    # the file's own origin is kept (glb.py would move it to the middle): shift by a wrapper box
    info = write_glb(os.path.join(OUT, name + ".glb"), [(name, m)], "make_birds.py")[name]
    keep_origin(os.path.join(OUT, name + ".glb"), info["centre"])
    lo, hi = m.box(); ed = {}
    for f in F:
        for k in range(3): e = (f[k], f[(k + 1) % 3]); ed[e] = ed.get(e, 0) + 1
    print("%s: %d triangles, size %.3f x %.3f x %.3f studs, box middle %.4f %.4f %.4f from its origin, open edges %d" % (
        name, len(F), *info["size"], *info["centre"], sum(1 for (a, b), n in ed.items() if ed.get((b, a), 0) != n)))
    return dict(tris=len(F), size=info["size"], centre=info["centre"])

def keep_origin(path, c):
    """Put the node where the box middle belongs, so the file's origin = the shoulder (Studio's importer may use it as pivot)."""
    import struct
    b = open(path, "rb").read(); n, = struct.unpack_from("<I", b, 12); j = json.loads(b[20:20 + n]); rest = b[20 + n:]
    j["nodes"][0]["translation"] = [-c[0], c[1], -c[2]]; j["materials"][0]["name"] = os.path.basename(path)[:-4]
    s = json.dumps(j, separators=(",", ":")).encode(); s += b" " * (-len(s) % 4)
    open(path, "wb").write(struct.pack("<4sII", b"glTF", 2, 20 + len(s) + len(rest)) + struct.pack("<I4s", len(s), b"JSON") + s + rest)

def build():
    B = crow_body(); f = [p[0] for p in B.V]; k = 40 / (max(f) - min(f)); s = CM * k
    I = dict(crow_body=write("crow_body", B, (SHOULDER[0], SHOULDER[1], 0), s), crow_wing=write("crow_wing", crow_wing(), (0, 0, 0), CM, reach=.03),
             street_leaf=write("street_leaf", leaf(), (0, 0, 0), CM, crease=20, reach=.12))
    I["SX"] = SHOULDER[2] * s; I["foot"] = [0, (B.foot[1] - SHOULDER[1]) * s, -(B.foot[0] - SHOULDER[0]) * s]
    print("shoulder joints at X = +-%.4f; feet touch at (0, %.4f, %.4f) from the origin; crow = %d triangles with two wings" % (
        I["SX"], I["foot"][1], I["foot"][2], I["crow_body"]["tris"] + 2 * I["crow_wing"]["tris"]))
    # what the game code needs, in Studio axes (MeshPart.CFrame is the middle of the box, so every part needs its box middle)
    from mathutils import Matrix, Vector
    t = math.radians(PITCH); fy, fz = I["foot"][1], I["foot"][2]
    print("sits: origin = seat * CFrame.new(0, %.4f, %.4f) * CFrame.Angles(math.rad(%g), 0, 0)" % (-(fy * math.cos(t) - fz * math.sin(t)), -(fy * math.sin(t) + fz * math.cos(t)), PITCH))
    for side, sg in (("right", 1), ("left", -1)):
        j = fold(sg); c = Vector([a * b for a, b in zip(I["crow_wing"]["centre"], (FOLD["sx"], 1, FOLD["sz"]))]); m = j @ c; x, y = j.col[0], j.col[1]
        print("folded %s wing: Size x (%.2f, 1, %.2f); CFrame = origin * CFrame.fromMatrix(Vector3.new(%.4f, %.4f, %.4f), Vector3.new(%.4f, %.4f, %.4f), Vector3.new(%.4f, %.4f, %.4f))" % (side, FOLD["sx"], FOLD["sz"], *m, *x[:3], *y[:3]))
    return I

def fold(s):
    """The joint of a folded wing (s = 1 right, -1 left): X runs to the tail, -Z points down and out."""
    from mathutils import Matrix, Vector
    a = math.radians(FOLD["roll"]); q = FOLD["back"]; f, u, r = (v * CM for v in FOLD["pos"])
    x = Vector((s * q[0], q[1], q[2])).normalized(); z = Vector((-s * math.cos(a), math.sin(a), 0)); z = (z - x * z.dot(x)).normalized(); y = z.cross(x)
    return Matrix.Translation((s * r, u, -f)) @ Matrix((x, y, z)).transposed().to_4x4()

# ---------------------------------------------------------------- pictures, from the files that were written
def pictures(I, d):
    import bpy, mathutils, numpy as np
    from mathutils import Matrix, Vector
    sys.path.insert(0, os.path.join(ROOT, "tools")); from gltf_io import read_glb, accessor
    os.makedirs(d, exist_ok=True); sc = bpy.context.scene
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    lin = lambda c: tuple((x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4) for x in [v / 255 for v in c])
    S2B = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))   # Studio -> Blender
    def material(name, colour=None, glow=None, check=False):
        m = bpy.data.materials.new(name); m.use_nodes = True; nt = m.node_tree; b = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED"); o = next(n for n in nt.nodes if n.type == "OUTPUT_MATERIAL")
        b.inputs["Roughness"].default_value = .55; b.inputs["Specular"].default_value = .35
        if glow: b.inputs["Emission"].default_value = (*lin(glow), 1); b.inputs["Emission Strength"].default_value = 1.6
        if colour: b.inputs["Base Color"].default_value = (*lin(colour), 1); return m
        a = nt.nodes.new("ShaderNodeVertexColor"); a.layer_name = "Col"; nt.links.new(a.outputs["Color"], b.inputs["Base Color"])
        g = nt.nodes.new("ShaderNodeNewGeometry"); x = nt.nodes.new("ShaderNodeMixShader"); t = nt.nodes.new("ShaderNodeEmission" if check else "ShaderNodeBsdfTransparent")
        if check: t.inputs[0].default_value = (1, 0, 1, 1)
        nt.links.new(g.outputs["Backfacing"], x.inputs[0]); nt.links.new(b.outputs[0], x.inputs[1]); nt.links.new(t.outputs[0], x.inputs[2]); nt.links.new(x.outputs[0], o.inputs[0]); return m
    skin, check = material("skin"), material("check", check=True)
    def load(name):
        j, b = read_glb(os.path.join(OUT, name + ".glb")); p = j["meshes"][0]["primitives"][0]; A = p["attributes"]; t = j["nodes"][0]["translation"]
        P = [(-(x + t[0]), y + t[1], -(z + t[2])) for x, y, z in accessor(j, b, A["POSITION"])]; N = [(-x, y, -z) for x, y, z in accessor(j, b, A["NORMAL"])]
        C = accessor(j, b, A["COLOR_0"]); T = accessor(j, b, p["indices"]); me = bpy.data.meshes.new(name)
        me.from_pydata(P, [], [T[i:i + 3] for i in range(0, len(T), 3)]); a = me.color_attributes.new("Col", "FLOAT_COLOR", "CORNER")
        for i, l in enumerate(me.loops): a.data[i].color = (*lin(C[l.vertex_index][:3]), 1)
        me.use_auto_smooth = True; me.normals_split_custom_set([N[l.vertex_index] for l in me.loops]); me.materials.append(skin); return me
    M = {n: load(n) for n in ("crow_body", "crow_wing", "street_leaf")}; made = []
    def put(me, mat, m=None):
        o = bpy.data.objects.new("o", me); sc.collection.objects.link(o); o.matrix_world = S2B @ mat; made.append(o)
        if m: o.material_slots[0].link = "OBJECT"; o.material_slots[0].material = m
        return o
    rot = lambda ax, deg: Matrix.Rotation(math.radians(deg), 4, ax); mv = lambda *p: Matrix.Translation(p)
    def crow(at, pose, m=None):
        put(M["crow_body"], at, m)
        for s in (1, -1):
            if pose == "sit":
                w = fold(s) @ Matrix.Diagonal((FOLD["sx"], 1, FOLD["sz"], 1))
            else: w = mv(s * I["SX"], 0, 0) @ rot("Z", pose if s > 0 else 180 - pose)
            put(M["crow_wing"], at @ w, m)
    def tube(pts, r, m, n=10):
        cu = bpy.data.curves.new("t", "CURVE"); cu.dimensions = "3D"; cu.bevel_depth = r; cu.bevel_resolution = 3; sp = cu.splines.new("POLY"); sp.points.add(len(pts) - 1)
        for p, q in zip(sp.points, pts): p.co = (*(S2B @ Vector(q)), 1)
        o = bpy.data.objects.new("t", cu); sc.collection.objects.link(o); cu.materials.append(m); made.append(o)
    def slab(c, size, m):
        me = bpy.data.meshes.new("s"); x, y, z = (v / 2 for v in size); me.from_pydata([(a * x, b * y, e * z) for a in (-1, 1) for b in (-1, 1) for e in (-1, 1)], [], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]); me.materials.append(m); put(me, mv(*c))
    # light: day, and the game's night (sky 10,10,12; a 170-grey lamp pole shows as about 130: measured in our picture of 26 Dec)
    w = bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True; nt = w.node_tree; bg = next(n for n in nt.nodes if n.type == "BACKGROUND"); wo = next(n for n in nt.nodes if n.type == "OUTPUT_WORLD")
    sky = nt.nodes.new("ShaderNodeBackground"); lp = nt.nodes.new("ShaderNodeLightPath"); mx = nt.nodes.new("ShaderNodeMixShader")
    nt.links.new(lp.outputs["Is Camera Ray"], mx.inputs[0]); nt.links.new(bg.outputs[0], mx.inputs[1]); nt.links.new(sky.outputs[0], mx.inputs[2]); nt.links.new(mx.outputs[0], wo.inputs[0])
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN")); sc.collection.objects.link(sun); sun.rotation_euler = (math.radians(38), math.radians(18), math.radians(25)); sun.data.angle = .05
    def light(kind):
        day = kind != "night"; sky.inputs[0].default_value = (*lin(dict(day=(150, 186, 226), night=(10, 10, 12), grey=(176, 180, 186), road=(150, 186, 226))[kind]), 1)
        bg.inputs[0].default_value = (.80, .90, 1, 1) if day else (.85, .9, 1, 1); bg.inputs[1].default_value = .62 if day else .34; sun.data.energy = 2.6 if day else .55
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); sc.camera = cam; r = sc.render; r.engine = "CYCLES"; sc.cycles.samples = 48; sc.cycles.use_denoising = False
    sc.view_settings.view_transform = "Standard"; r.image_settings.file_format = "PNG"; cam.data.clip_end = 500; r.film_transparent = False
    def shoot(name, eye, look, size, ortho=0, fov=70, crop=None, flat=False):
        e, l = S2B @ Vector(eye), S2B @ Vector(look); cam.location = e; q = (l - e); cam.rotation_euler = q.to_track_quat("-Z", "Y").to_euler()
        if abs(q.normalized().z) > .999: cam.rotation_euler = (0 if q.z < 0 else math.pi, 0, 0)
        cam.data.type = "ORTHO" if ortho else "PERSP"; r.resolution_x, r.resolution_y = size
        if ortho: cam.data.ortho_scale = ortho
        else: cam.data.sensor_fit = "VERTICAL"; cam.data.angle = math.radians(fov)
        r.use_border = r.use_crop_to_border = bool(crop)
        if crop: r.border_min_x, r.border_max_x = .5 - crop[0] / size[0] / 2, .5 + crop[0] / size[0] / 2; r.border_min_y, r.border_max_y = .5 - crop[1] / size[1] / 2, .5 + crop[1] / size[1] / 2
        r.filepath = os.path.join(d, name + ".png"); bpy.ops.render.render(write_still=True)
    def clear():
        while made: bpy.data.objects.remove(made.pop())
    sitting = mv(0, 0, 0) @ rot("X", PITCH); one = Matrix.Identity(4); steel = material("steel", (170, 174, 178)); kerb = material("kerb", (150, 148, 142)); road = material("road", (92, 92, 94)); lampm = material("lamp", (240, 244, 255), glow=(240, 246, 255))
    foot = sitting @ Vector(I["foot"])
    ONLY = [a for a in os.environ.get("SHOTS", "").split(",") if a]
    want = lambda k: not ONLY or k in ONLY
    if want("views"):
        for tag, at, pose in (("sit", sitting, "sit"), ("fly", one, 12)):
            crow(at, pose); light("grey"); z = 1.35 if tag == "sit" else 2.6; c = (0, -.03, .22) if tag == "sit" else (0, .1, .2); wh = (720, 540)
            for v, e in dict(side=(9, 0, 0), front=(0, 0, -9), back=(0, 0, 9), top=(0, 9, 0), below=(0, -9, 0), threequarter=(5, 2.4, -7), back34=(5, 3, 7)).items(): shoot("%s_%s" % (tag, v), [a + b for a, b in zip(c, e)], c, wh, ortho=z)
            clear()
        crow(sitting, "sit", check); shoot("check_sit", (5, 2, -7), (0, 0, .2), (480, 360), ortho=1.4); shoot("check_sit2", (-5, -3, 6), (0, 0, .2), (480, 360), ortho=1.4); clear()
        crow(one, 20, check); shoot("check_fly", (4, 5, -6), (0, 0, .2), (480, 360), ortho=2.6); shoot("check_fly2", (-4, -6, 5), (0, 0, .2), (480, 360), ortho=2.6); clear()
    if want("trace"):
        crow(rot("X", PITCH), "sit"); light("grey"); shoot("trace_side", (9, 0, .1), (0, 0, .1), (1000, 800), ortho=1.6); clear()
    if want("wings"):
        for a in WING_ANGLES:
            crow(rot("X", 6), a); light("day"); shoot("wing_%+d" % a, (3.2, 1.3, -6), (0, .1, .15), (560, 420), ortho=2.5); shoot("wingf_%+d" % a, (0, .3, -8), (0, .05, 0), (560, 420), ortho=2.5); clear()
    if want("phone"):
        for sky_ in ("day", "night"):
            # a lamp arm 28 studs up with two crows on it, one in the air beside it; the camera is 40 studs away, near the road
            arm = lambda t: (-3.2 + 6.4 * t, 0, 0); tube([(3.2, -28, 0), (3.2, -1.2, 0), (3.0, -.5, 0), (2.5, -.1, 0), (1.8, 0, 0), (-2.8, 0, 0)], .11, steel); slab((-3.3, -.05, 0), (1.3, .22, .6), steel); slab((-3.4, -.18, 0), (.9, .06, .45), lampm)
            crow(mv(.9, .11 - foot[1], 0) @ rot("Y", 90) @ mv(0, 0, -foot[2]) @ rot("X", PITCH), "sit"); crow(mv(-1.0, .11 - foot[1], 0) @ rot("Y", -60) @ mv(0, 0, -foot[2]) @ rot("X", PITCH), "sit")
            crow(mv(-1.6, 3.0, 0) @ rot("Y", 65) @ rot("X", 14), 34); crow(mv(2.6, 3.6, 0) @ rot("Y", 100) @ rot("X", 10), -20)
            light(sky_); el = math.radians(38); at = (0, 1.4, 0); shoot("phone_lamp_" + sky_, (0, 1.4 - 40 * math.sin(el), -40 * math.cos(el)), at, (1334, 750), crop=(336, 190)); clear()
            # on the kerb, the camera 40 studs away at head height
            slab((0, -.25, 0), (60, .5, 3), kerb); slab((0, -.9, -20), (90, .6, 60), road)
            for x, ya in ((-1.9, 80), (.2, 150), (2.0, -70)): crow(mv(x, -foot[1], 0) @ rot("Y", ya) @ mv(0, 0, -foot[2]) @ rot("X", PITCH), "sit")
            light(sky_); shoot("phone_kerb_" + sky_, (0, 7, -39.4), (0, .6, 0), (1334, 750), crop=(336, 190)); clear()
    if want("close"):
        tube([(3.2, 0, 0), (-3.2, 0, 0)], .11, steel); crow(mv(0, .11 - foot[1], 0) @ rot("Y", 60) @ mv(0, 0, -foot[2]) @ rot("X", PITCH), "sit")
        for s_ in ("day", "night"): light(s_); shoot("close_" + s_, (1.1, .1, -3), (0, .45, 0), (640, 480), fov=34)
        clear()
    if want("leaf"):
        L = M["street_leaf"]; h = I["street_leaf"]["size"][1] / 2; low = I["street_leaf"]["centre"][1] - h
        put(L, one); light("grey")
        for v, e in dict(side=(5, 0, 0), front=(0, 0, -5), back=(0, 0, 5), top=(0, 5, 0), threequarter=(3, 2.6, -3.5)).items(): shoot("leaf_" + v, [a + b for a, b in zip((0, .06, 0), e)], (0, .06, 0), (480, 360), ortho=.85)
        clear(); put(L, one, check); shoot("check_leaf", (2, 3, -3), (0, .06, 0), (360, 270), ortho=.85); shoot("check_leaf2", (-2, -3, 3), (0, .06, 0), (360, 270), ortho=.85); clear()
        import random; rnd = random.Random(5)
        for s_ in ("day", "night"):
            slab((0, -.25, 0), (60, .5, 3), kerb); slab((0, -.9, -20), (90, .6, 60), road)
            for i in range(11):
                x, y, z = rnd.uniform(-6, 6), (0 if i < 7 else rnd.uniform(.6, 2.4)) - low, rnd.uniform(-1.2, .9)
                put(L, mv(x, y, z) @ (rot("Y", rnd.uniform(0, 360)) if i < 7 else mathutils.Euler([rnd.uniform(0, 6) for _ in range(3)]).to_matrix().to_4x4()))
            light(s_); shoot("leaf_street_" + s_, (0, 6, -21), (0, .8, 0), (1334, 750), crop=(400, 225)); clear()

def sheet(d):
    from PIL import Image, ImageDraw, ImageFont
    I = json.load(open(os.path.join(d, "info.json"))); W = 1760; S = Image.new("RGB", (W, 1690), (24, 26, 30)); D = ImageDraw.Draw(S)
    F = lambda n, b=False: ImageFont.truetype("C:/Windows/Fonts/arial%s.ttf" % ("bd" if b else ""), n)
    def row(y, title, items, h):
        D.text((20, y), title, font=F(24, True), fill=(240, 240, 240)); x = 20; y += 36
        for name, text, box, zoom in items:
            i = Image.open(os.path.join(d, name + ".png")).convert("RGB")
            if box: i = i.crop([int(v * k) for v, k in zip(box, (i.width, i.height, i.width, i.height))])
            i = i.resize((round(i.width * h / i.height), h), 0 if zoom else 1); S.paste(i, (x, y)); D.text((x + 8, y + h - 26), text, font=F(17), fill=(255, 255, 255), stroke_width=2, stroke_fill=(0, 0, 0)); x += i.width + 12
    b, w, l = I["crow_body"], I["crow_wing"], I["street_leaf"]
    row(14, "House crow, Yangon's dark race: %d triangles (body %d + 2 x wing %d), 40 cm = %.2f studs, wings %.2f studs across" % (b["tris"] + 2 * w["tris"], b["tris"], w["tris"], b["size"][2], 2 * (I["SX"] + w["centre"][0] + w["size"][0] / 2)),
        [("sit_side", "side", None, 0), ("sit_front", "front", (.2, 0, .8, 1), 0), ("sit_top", "top", (.25, 0, .75, 1), 0), ("sit_threequarter", "three-quarter", (.05, 0, .95, 1), 0), ("close_night", "close, night", (.2, .2, .8, .8), 0)], 300)
    row(364, "Flying: the same body, the same wing mesh on both sides", [("wing_%+d" % a, "wing %+d degrees" % a, None, 0) for a in WING_ANGLES], 312)
    row(726, "As big as on a phone, enlarged 2.6 times: 40 studs away, field of view 70, picture 1334 x 750", [("phone_lamp_day", "lamp arm, day", (.1, .2, .9, .95), 1), ("phone_lamp_night", "lamp arm, night (sky 10,10,12 as in our game)", (.1, .2, .9, .95), 1)], 370)
    row(1146, "", [], 0); row(1146, "On the kerb, 40 studs", [("phone_kerb_day", "day", (.3, .35, .7, .75), 1), ("phone_kerb_night", "night", (.3, .35, .7, .75), 1)], 190)
    x0 = 20; row(1386, "Dry leaf: %d triangles, %.2f studs, folded and solid. Right: 21 studs away, phone size x 1.6" % (l["tris"], l["size"][2]), [("leaf_top", "top", None, 0), ("leaf_side", "side", None, 0), ("leaf_threequarter", "three-quarter", None, 0), ("leaf_street_day", "kerb, day", (.0, .2, .62, .9), 1), ("leaf_street_night", "kerb, night", (.53, .2, .98, .9), 1)], 250)
    for i, t in enumerate(("Origin of the body = the middle between the shoulders; joints %.3f studs left and right of it." % I["SX"], "Beak and leading edge = -Z, up = +Y, right = +X (in Studio).", "Left wing = the right wing turned half round Z.", "Sitting: body %g degrees up, wings made shorter and laid back." % PITCH, "Pictures: Blender, from the written files. Not checked in Studio.")):
        D.text((960, 1186 + i * 34), t, font=F(19), fill=(215, 218, 224))
    out = os.path.join(ROOT, "..", "..", "City Legends", "2026-12-26 Living map - crow and leaf.jpg"); S.save(out, quality=90); print(os.path.abspath(out), S.size)

def main_blender():
    a = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    I = build()
    if "--render" in a:
        d = a[a.index("--render") + 1]; os.makedirs(d, exist_ok=True); json.dump(I, open(os.path.join(d, "info.json"), "w")); pictures(I, d)

if __name__ == "__main__":
    try: import bpy
    except ImportError: bpy = None
    if bpy: main_blender()
    elif sys.argv[1:2] == ["sheet"]: sheet(sys.argv[2])
    else: print(__doc__)
