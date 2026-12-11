# NORTH STAR GAUNTLETS VFX v3 mock (10 Dec 2026, worker ns-gauntlets; founder: "like blade ball skins", same style and
# colour theme as north-star's aura + serpent redo). Layered low-poly MESH VFX on the v2 gauntlet, rendered in 4 states.
# Run: blender -b ../v2/mesh/gauntlet_v2_R.blend --python build_vfx_mock.py
# Gauntlet axes (v2 blend): knuckles = -Z (punch direction), back of hand / star = +X, thumb side = +Y, cuff = +Z.
# Every VFX piece is a named mesh (NSGV_*) so it can become a MeshPart: Neon in game, emission here.
import bpy, bmesh, math, os, random
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'gate'); os.makedirs(OUT, exist_ok=True)
random.seed(7)

GOLD = (1.0, 0.788, 0.302)      # #FFC94D Polaris gold main (north-star spec)
ICE = (0.812, 0.937, 1.0)       # #CFEFFF ice
WHITE = (1.0, 1.0, 1.0)
RED = (0.878, 0.149, 0.227)     # #E0263A candy red
BG = (0.012, 0.018, 0.05)       # night navy, like the game's evening sky

sc = bpy.context.scene
for ob in list(bpy.data.objects):
    if ob.name == 'NSG_Ref': bpy.data.objects.remove(ob)
try: sc.render.engine = 'BLENDER_EEVEE'
except TypeError: pass
sc.eevee.use_bloom = True; sc.eevee.bloom_intensity = 0.09; sc.eevee.bloom_threshold = 1.0; sc.eevee.bloom_radius = 4.5
sc.render.resolution_x = 760; sc.render.resolution_y = 760; sc.render.film_transparent = False
sc.view_settings.view_transform = 'Standard'
world = bpy.data.worlds.new('W'); sc.world = world; world.use_nodes = True
bgn = next(n for n in world.node_tree.nodes if n.type == 'BACKGROUND'); bgn.inputs[0].default_value = (*BG, 1); bgn.inputs[1].default_value = 1.0
for name, rot, e in (('Key', (math.radians(55), 0, math.radians(35)), 3.2), ('Fill', (math.radians(65), 0, math.radians(-150)), 1.0)):
    l = bpy.data.lights.new(name, 'SUN'); l.energy = e; o = bpy.data.objects.new(name, l); sc.collection.objects.link(o); o.rotation_euler = rot

cd = bpy.data.cameras.new('Cam'); cd.lens = 50; cam = bpy.data.objects.new('Cam', cd); sc.collection.objects.link(cam); sc.camera = cam
TARGET = Vector((0.15, 0.0, 0.05))
TARGET = Vector((0.2, 0.0, -0.25))
cam.location = TARGET + Vector((0.55, 1.0, -0.38)).normalized() * 6.4
_f = (TARGET - cam.location).normalized(); _up = (Vector((1, 0, 0)) - _f * Vector((1, 0, 0)).dot(_f)).normalized()
cam.rotation_euler = Matrix((_f.cross(_up), _up, -_f)).transposed().to_euler()
CAMDIR = (TARGET - cam.location).normalized()

_mats = {}
def mat(color, strength, alpha=1.0, vcol=False):
    key = (color, round(strength, 2), round(alpha, 2), vcol)
    if key in _mats: return _mats[key]
    m = bpy.data.materials.new('vfx%d' % len(_mats)); m.use_nodes = True
    nt = m.node_tree; nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial'); em = nt.nodes.new('ShaderNodeEmission'); tr = nt.nodes.new('ShaderNodeBsdfTransparent')
    mix = nt.nodes.new('ShaderNodeMixShader')
    em.inputs[0].default_value = (*color, 1); em.inputs[1].default_value = strength * 0.45
    if vcol: # per-vertex alpha in the "a" colour attribute (trail fade, wisp taper)
        at = nt.nodes.new('ShaderNodeVertexColor'); at.layer_name = 'a'
        mul = nt.nodes.new('ShaderNodeMath'); mul.operation = 'MULTIPLY'; mul.inputs[1].default_value = alpha
        nt.links.new(at.outputs[0], mul.inputs[0]); nt.links.new(mul.outputs[0], mix.inputs[0])
    else:
        mix.inputs[0].default_value = alpha
    nt.links.new(tr.outputs[0], mix.inputs[1]); nt.links.new(em.outputs[0], mix.inputs[2]); nt.links.new(mix.outputs[0], out.inputs[0])
    m.blend_method = 'BLEND'; m.shadow_method = 'NONE'; m.use_backface_culling = False
    _mats[key] = m
    return m

COLL = bpy.data.collections.new('VFX'); sc.collection.children.link(COLL)
def obj(name, bm, m):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    o = bpy.data.objects.new(name, me); COLL.objects.link(o); o.data.materials.append(m)
    return o

def tris_of(o): return sum(len(p.vertices) - 2 for p in o.data.polygons)

# ---------- pieces ----------
def gem(name, centre, r, m):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=r)
    bmesh.ops.translate(bm, verts=bm.verts, vec=centre); return obj(name, bm, m)

def star4(name, centre, normal, up, long, short, m, thick=0.0, inner=0.22):
    """flat sharp 4-point star (N/S long, E/W short), optional thickness = a faceted bevel ridge"""
    n = normal.normalized(); u = (up - n * up.dot(n)).normalized(); rgt = u.cross(n)
    bm = bmesh.new(); ring = []
    for k in range(8):
        a = k * math.pi / 4
        rr = (long if k in (0, 4) else short if k in (2, 6) else max(long, short) * inner)
        ring.append(bm.verts.new(centre + (u * math.cos(a) + rgt * math.sin(a)) * rr))
    top = bm.verts.new(centre + n * thick); bot = bm.verts.new(centre - n * thick)
    for k in range(8):
        a, b = ring[k], ring[(k + 1) % 8]
        bm.faces.new((top, a, b)); bm.faces.new((bot, b, a))
    return obj(name, bm, m)

def ring(name, centre, normal, r_in, r_out, m, segs=28, ticks=8):
    n = normal.normalized(); u = n.orthogonal().normalized(); v = n.cross(u)
    bm = bmesh.new(); inner = []; outer = []
    for k in range(segs):
        a = 2 * math.pi * k / segs; d = u * math.cos(a) + v * math.sin(a)
        inner.append(bm.verts.new(centre + d * r_in)); outer.append(bm.verts.new(centre + d * r_out))
    for k in range(segs):
        bm.faces.new((inner[k], inner[(k + 1) % segs], outer[(k + 1) % segs], outer[k]))
    w = (r_out - r_in)
    for k in range(ticks): # compass-bezel notches pointing out (matches north-star's Polaris rings)
        a = 2 * math.pi * k / ticks; d = u * math.cos(a) + v * math.sin(a); t = d.cross(n)
        p0 = centre + d * r_out; L = w * (2.6 if k % 2 == 0 else 1.5)
        bm.faces.new((bm.verts.new(p0 - t * w * 0.6), bm.verts.new(p0 + t * w * 0.6), bm.verts.new(p0 + d * L)))
    return obj(name, bm, m)

def ribbon(name, pts, widths, normals, alphas, m):
    """strip through pts; width across (normal x tangent); vertex alpha in 'a'"""
    bm = bmesh.new(); ca = bm.loops.layers.color.new('a'); L = []; R = []
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        side = normals[i].cross(t).normalized() * widths[i] * 0.5
        L.append(bm.verts.new(p - side)); R.append(bm.verts.new(p + side))
    for i in range(len(pts) - 1):
        f = bm.faces.new((L[i], L[i + 1], R[i + 1], R[i]))
        for lp in f.loops:
            idx = i if lp.vert in (L[i], R[i]) else i + 1
            a = alphas[idx]; lp[ca] = (a, a, a, 1)
    return obj(name, bm, m)

def knuckle_bar(name, m, r=0.04):
    # a thin faceted energy seam across the knuckle row (6-sided tube, sharp tapered ends)
    a, b = Vector((0.43, 0.40, -0.53)), Vector((0.43, -0.40, -0.53))
    bm = bmesh.new(); rings = []; N = 9
    ax = (b - a).normalized(); u = Vector((1, 0, 0)); v = ax.cross(u)
    for i in range(N):
        f = i / (N - 1); c = a.lerp(b, f); rr = r * (0.15 + 0.85 * math.sin(math.pi * f) ** 0.5)
        c = c + Vector((0.035 * math.sin(math.pi * f), 0, -0.03 * math.sin(math.pi * f)))
        rings.append([bm.verts.new(c + (u * math.cos(2 * math.pi * k / 6) + v * math.sin(2 * math.pi * k / 6)) * rr) for k in range(6)])
    for i in range(N - 1):
        for k in range(6):
            bm.faces.new((rings[i][k], rings[i][(k + 1) % 6], rings[i + 1][(k + 1) % 6], rings[i + 1][k]))
    return obj(name, bm, m)

def wisp(name, phase, color, strength, z0=0.35, z1=1.32, r0=0.66, r1=0.58, turns=1.15, w=0.085, alpha=1.0):
    pts, ws, ns, al = [], [], [], []
    N = 40
    for i in range(N):
        f = i / (N - 1); a = phase + 2 * math.pi * turns * f
        r = r0 + (r1 - r0) * f + 0.04 * math.sin(6 * f)
        p = Vector((math.cos(a) * r, math.sin(a) * r, z0 + (z1 - z0) * f))
        pts.append(p); ns.append(Vector((math.cos(a), math.sin(a), 0)))
        ws.append(w * math.sin(math.pi * f) ** 0.7); al.append(min(1, 3 * f) * min(1, 3 * (1 - f)))
    return ribbon(name, pts, ws, ns, al, mat(color, strength, alpha, True))

def trail(name, color, strength, width, length, alpha, bend=0.9):
    # the slash trail left behind the fist (Blade Ball sword-swing look): starts at the fist, sweeps back (+Z, the way the
    # fist came from) and curves, tapering to a sharp tail
    pts, ws, ns, al = [], [], [], []
    N = 30
    for i in range(N):
        f = i / (N - 1)
        p = Vector((0.1 + bend * f * f, 0.0, -0.25 + length * f))
        pts.append(p); ns.append(Vector((0, 1, 0)).lerp(Vector((1, 0, 0)), 0.25).normalized())
        ws.append(width * (1 - f) ** 0.8); al.append((1 - f) ** 1.3)
    return ribbon(name, pts, ws, ns, al, mat(color, strength, alpha, True))

def dust(n, spread, centre, base, colors, strength):
    out = []
    for i in range(n):
        d = Vector((random.uniform(-1, 1), random.uniform(-1, 1), random.uniform(-1, 1)))
        if d.length < 1e-3: continue
        p = centre + d.normalized() * random.uniform(0.35, 1.0) * spread
        s = base * random.uniform(0.6, 1.4)
        c = random.choice(colors)
        out.append(star4('NSGV_Dust%02d' % i, p, -CAMDIR, Vector((0, 0, 1)).lerp(Vector((random.uniform(-1, 1), 0, 0)), 0.3), s, s, mat(c, strength), inner=0.15))
    return out

def shards(n, centre, normal, length, m, w=0.07):
    # crit: long sharp faceted blades radiating in the punch plane (diamond cross-section, 2 tris per side)
    nn = normal.normalized(); u = nn.orthogonal().normalized(); v = nn.cross(u); res = []
    for k in range(n):
        a = 2 * math.pi * k / n + 0.2; d = u * math.cos(a) + v * math.sin(a); s = d.cross(nn)
        L = length * (1.0 if k % 2 == 0 else 0.62)
        p0 = centre + d * 0.55; tip = centre + d * (0.55 + L)
        bm = bmesh.new()
        A = bm.verts.new(p0); T = bm.verts.new(tip)
        mid = p0.lerp(tip, 0.28)
        S1 = bm.verts.new(mid + s * w); S2 = bm.verts.new(mid - s * w); U1 = bm.verts.new(mid + nn * w * 0.6); U2 = bm.verts.new(mid - nn * w * 0.6)
        for x, y in ((S1, U1), (U1, S2), (S2, U2), (U2, S1)):
            bm.faces.new((A, x, y)); bm.faces.new((T, y, x))
        res.append(obj('NSGV_Shard%d' % k, bm, m))
    return res

# ---------- states ----------
STAR_C = Vector((0.66, 0.0, 0.10))     # back-of-hand star centre (ruby), core sits proud of it
KNUCK = Vector((0.2, 0.0, -0.82))      # in front of the knuckles: where the hit lands
PUNCH = Vector((0, 0, -1))

def build(state):
    for o in list(COLL.objects): bpy.data.objects.remove(o)
    lift = state in ('lifting', 'rep', 'unleash', 'crit')
    hot = {'idle': 1.0, 'lifting': 1.8, 'rep': 2.6, 'unleash': 3.2, 'crit': 4.0}[state]
    pieces = []
    # 1) energy core: ice-white gem on the star + gold 4-point halo behind it + the knuckle seam
    pieces.append(gem('NSGV_Core', STAR_C + Vector((0.05, 0, 0)), 0.12, mat(WHITE, 3.4 * hot)))
    pieces.append(star4('NSGV_CoreHalo', STAR_C, Vector((1, 0, 0)), Vector((0, 0, -1)), 0.48 + 0.08 * lift, 0.30 + 0.05 * lift, mat(GOLD, 1.6 * hot, 0.95), thick=0.03))
    pieces.append(knuckle_bar('NSGV_KnuckleSeam', mat(WHITE, 2.0 * hot)))
    # 2) wrist wisps: 2 counter-phase ribbons (idle: faint and slow; lifting: bright, wider)
    pieces.append(wisp('NSGV_WispA', 0.0, ICE, 2.2 * hot, w=0.05, alpha=0.7 if not lift else 0.95))
    if lift: pieces.append(wisp('NSGV_WispB', math.pi, GOLD, 1.8 * hot, w=0.045, alpha=0.9, turns=1.0, r0=0.62, r1=0.54))
    if lift:
        # 3) fist trail: gold outer + ice inner (in game: 2 Trails on the fist attachments, FaceCamera, Lifetime 0.18)
        # study: ONE trail, gold -> white -> transparent, 0.25 studs wide
        pieces.append(trail('NSGV_Trail', GOLD, 2.4, 0.25, 2.6, 0.95))
        pieces.append(trail('NSGV_TrailCore', WHITE, 2.6, 0.12, 1.6, 0.9))
        # 4) sparkle dust (thin lens stars)
        pieces += dust(7 if state == 'lifting' else 5, 1.0, Vector((0.2, 0, -0.1)), 0.075, (GOLD, WHITE, ICE), 4.0)
    if state == 'unleash':
        # study burst: flash + horizontal lens streak, gold ring to 2.2x, sparks out, lingering dust
        pieces.append(star4('NSGV_Flash', KNUCK, -CAMDIR, Vector((0, 1, 0.3)), 0.85, 0.6, mat(WHITE, 9.0), inner=0.15))
        pieces.append(star4('NSGV_Streak', KNUCK, -CAMDIR, Vector((0, 1, 0)), 0.07, 1.1, mat(WHITE, 7.0), inner=0.04))
        pieces.append(ring('NSGV_Shock2', KNUCK + Vector((0, 0, -0.1)), PUNCH.lerp(-CAMDIR, 0.55), 1.48, 1.54, mat(GOLD, 3.6, 0.9), segs=32, ticks=16))
        pieces += dust(12, 1.6, KNUCK, 0.085, (GOLD, WHITE, ICE), 5.0)
    if state in ('rep', 'crit'):
        big = state == 'crit'
        # 5) hit burst: flash (4-point, faces the camera) -> shockwave ring (with bezel ticks) -> lingering dust
        pieces.append(star4('NSGV_Flash', KNUCK, -CAMDIR, Vector((0, 1, 0.3)), 1.05 if big else 0.7, 0.75 if big else 0.5, mat(WHITE, 9.0), thick=0.0, inner=0.15))
        pieces.append(ring('NSGV_Shock', KNUCK + Vector((0, 0, -0.05)), PUNCH.lerp(-CAMDIR, 0.55), 0.92 if big else 0.72, 1.0 if big else 0.78, mat(ICE, 4.0, 0.9)))
        if big: pieces.append(star4('NSGV_Streak', KNUCK, -CAMDIR, Vector((0, 1, 0)), 0.08, 1.4, mat(WHITE, 7.0), inner=0.04))
        pieces += dust(12 if big else 8, 1.7 if big else 1.3, KNUCK, 0.085, (GOLD, ICE, RED) if big else (GOLD, ICE), 5.0)
        if big:
            # crit: candy-red blades + a second gold ring + a gold flash behind = the aura's unleash colours
            pieces.append(ring('NSGV_Shock2', KNUCK + Vector((0, 0, -0.15)), PUNCH.lerp(-CAMDIR, 0.45), 1.68, 1.75, mat(GOLD, 3.5, 0.85), segs=32, ticks=16))
            pieces += shards(8, KNUCK, PUNCH.lerp(-CAMDIR, 0.5), 1.35, mat(RED, 1.7))
            pieces.append(star4('NSGV_FlashGold', KNUCK + CAMDIR * 0.05, -CAMDIR, Vector((0.7, 0.7, 0)), 1.25, 1.25, mat(GOLD, 2.2, 0.4), inner=0.12))
    return sum(tris_of(p) for p in pieces), [p.name for p in pieces]

import json
report = {}
for st in ('idle', 'lifting', 'rep', 'unleash', 'crit'):
    tris, names = build(st)
    report[st] = {'vfx_tris': tris, 'pieces': len(names)}
    sc.render.filepath = os.path.join(OUT, 'state_%s.png' % st)
    bpy.ops.render.render(write_still=True)
json.dump(report, open(os.path.join(OUT, 'mock_report.json'), 'w'), indent=1)
print('MOCK_OK', report)
