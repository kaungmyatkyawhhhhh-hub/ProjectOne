# NORTH STAR GAUNTLETS VFX v3: the real pieces (founder-approved mock, 10 Dec 2026, worker ns-gauntlets).
# Run per side:  blender -b ../v2/mesh/gauntlet_v2_<R|L>.blend --python build_vfx_pieces.py -- <R|L>
# Writes mesh/NSGauntletFX_<side>.glb + gate/pieces_<side>.json (sizes, tris, shard Offset) + a check render.
# What is in the glb (GauntletFX_v3.luau reads these names):
#  * anchors (made invisible by the install): NSG_Ref (the gauntlet origin), NSG_Shell + NSG_Cuff as BOXES with the real
#    pieces' bounding boxes (same Size + centre once imported, 12 tris each), so the runtime maps the live fit (k, L, c);
#  * attached, in the gauntlet's own frame: NSGV_Core, NSGV_CoreHalo, NSGV_KnuckleSeam, NSGV_WispA, NSGV_WispB;
#  * world pieces (placed by code, centred, flat in the Roblox XY plane = Blender XZ, radial +Y = Blender +Z):
#    NSGV_Flash, NSGV_Shock, NSGV_Shock2, NSGV_Shard (Offset attribute = its centre's distance out), NSGV_Dust.
# Every flat piece is double-sided (MeshParts cull back faces). Colours are set in Studio by name (all Neon).
import bpy, bmesh, math, os, sys, json
from mathutils import Vector

SIDE = sys.argv[sys.argv.index('--') + 1] if '--' in sys.argv else 'R'
HERE = os.path.dirname(os.path.abspath(__file__))
os.makedirs(os.path.join(HERE, 'mesh'), exist_ok=True); os.makedirs(os.path.join(HERE, 'gate'), exist_ok=True)

# ---- style knobs (to match north-star's Blade Ball study; founder 10 Dec) ----
P = json.load(open(os.path.join(HERE, 'style.json'))) if os.path.exists(os.path.join(HERE, 'style.json')) else {}
WISP_TURNS = P.get('wisp_turns', 1.15)
WISP_W = P.get('wisp_width', 0.06) # (study: thin)
HALO_LONG, HALO_SHORT = P.get('halo_long', 0.52), P.get('halo_short', 0.33)
RING_D = P.get('ring_diameter', 1.4)     # the rep ring's template outer diameter (code: 0.6 -> 1.1 of it)
RING_W = P.get('ring_width', 0.07)
SHARD_LEN = P.get('shard_len', 1.35)

def bbox(ob):
    ps = [ob.matrix_world @ Vector(c) for c in ob.bound_box]
    lo = Vector((min(p.x for p in ps), min(p.y for p in ps), min(p.z for p in ps)))
    hi = Vector((max(p.x for p in ps), max(p.y for p in ps), max(p.z for p in ps)))
    return lo, hi

O = bpy.data.objects
star_lo, star_hi = bbox(O['NSG_Star']); STAR = (star_lo + star_hi) / 2
shell_lo, shell_hi = bbox(O['NSG_Shell']); SHELLC = (shell_lo + shell_hi) / 2
cuff_lo, cuff_hi = bbox(O['NSG_Cuff'])
KN = [(lambda lh: (lh[0] + lh[1]) / 2)(bbox(O['NSG_Knuckle%d' % k])) for k in range(1, 5)]
REF = O['NSG_Ref'].matrix_world.translation.copy()
OUTX = Vector((1 if STAR.x >= SHELLC.x else -1, 0, 0)) # back of hand
HAND = 1 if SIDE == 'R' else -1

NEW = []
def obj(name, bm, double=False):
    # (check_backfaces 10 Dec) flat pieces become thin CLOSED shells: a back copy 0.02 behind (the check's minimum
    # thickness) with opposite winding + rim walls on the open edges, so no open edges and no zero-thick MeshPart;
    # every closed piece is then turned outward by its signed volume
    if double:
        bm.normal_update()
        rims = []
        for e in bm.edges:
            if e.is_boundary:
                f = e.link_faces[0]
                l = next(l for l in f.loops if l.edge == e)
                rims.append((l.vert, l.link_loop_next.vert))
        copy = {}
        def cp(v):
            if v not in copy: copy[v] = bm.verts.new(v.co - v.normal * 0.02)
            return copy[v]
        for f in list(bm.faces):
            bm.faces.new([cp(v) for v in reversed(f.verts)])
        for v1, v2 in rims:
            bm.faces.new((v2, v1, cp(v1), cp(v2)))
    bm.normal_update()
    if not any(e.is_boundary for e in bm.edges):
        vol = sum(f.calc_center_median().dot(f.normal) * f.calc_area() for f in bm.faces)
        if vol < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = False
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); NEW.append(o); return o

def box_anchor(name, lo, hi):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co = Vector((v.co.x * (hi.x - lo.x), v.co.y * (hi.y - lo.y), v.co.z * (hi.z - lo.z))) + (lo + hi) / 2
    return obj(name, bm)

def star4(name, centre, n, up, long, short, thick=0.0, inner=0.2, double=False):
    n = n.normalized(); u = (up - n * up.dot(n)).normalized(); rg = u.cross(n)
    bm = bmesh.new(); ring = []
    for k in range(8):
        a = k * math.pi / 4; rr = long if k in (0, 4) else short if k in (2, 6) else max(long, short) * inner
        ring.append(bm.verts.new(centre + (u * math.cos(a) + rg * math.sin(a)) * rr))
    top = bm.verts.new(centre + n * thick); bot = bm.verts.new(centre - n * thick)
    for k in range(8):
        a, b = ring[k], ring[(k + 1) % 8]
        bm.faces.new((top, a, b))
        if thick > 0: bm.faces.new((bot, b, a))
    return obj(name, bm, double=(thick == 0 or double))

def ring(name, r_out, w, ticks, segs=28):
    # flat in Blender XZ (normal = Blender Y = Roblox -Z), compass-bezel ticks out
    r_in = r_out - w; bm = bmesh.new(); I = []; Oo = []
    for k in range(segs):
        a = 2 * math.pi * k / segs; d = Vector((math.cos(a), 0, math.sin(a)))
        I.append(bm.verts.new(d * r_in)); Oo.append(bm.verts.new(d * r_out))
    for k in range(segs): bm.faces.new((I[k], I[(k + 1) % segs], Oo[(k + 1) % segs], Oo[k]))
    for k in range(ticks):
        a = 2 * math.pi * k / ticks; d = Vector((math.cos(a), 0, math.sin(a))); t = Vector((-d.z, 0, d.x))
        L = w * (2.6 if k % 2 == 0 else 1.5)
        bm.faces.new((bm.verts.new(d * r_out - t * w * 0.6), bm.verts.new(d * r_out + t * w * 0.6), bm.verts.new(d * (r_out + L))))
    return obj(name, bm, double=True)

def shard(name, base, length, w):
    # one crit blade along Blender +Z (Roblox +Y) from z = base to base + length, diamond cross-section (closed)
    bm = bmesh.new(); A = bm.verts.new((0, 0, base)); T = bm.verts.new((0, 0, base + length)); m = base + length * 0.28
    S1, S2 = bm.verts.new((w, 0, m)), bm.verts.new((-w, 0, m)); U1, U2 = bm.verts.new((0, w * 0.6, m)), bm.verts.new((0, -w * 0.6, m))
    for x, y in ((S1, U1), (U1, S2), (S2, U2), (U2, S1)):
        bm.faces.new((A, x, y)); bm.faces.new((T, y, x))
    return obj(name, bm)

def knuckle_seam(name, r=0.04):
    a = KN[0] + Vector((0.03 * OUTX.x, 0, -0.06)); b = KN[3] + Vector((0.03 * OUTX.x, 0, -0.06))
    bm = bmesh.new(); N = 9; ax = (b - a).normalized(); u = OUTX.copy(); v = ax.cross(u); rings = []
    for i in range(N):
        f = i / (N - 1); c = a.lerp(b, f) + Vector((0.035 * OUTX.x * math.sin(math.pi * f), 0, -0.03 * math.sin(math.pi * f)))
        rr = r * (0.15 + 0.85 * math.sin(math.pi * f) ** 0.5)
        rings.append([bm.verts.new(c + (u * math.cos(2 * math.pi * k / 6) + v * math.sin(2 * math.pi * k / 6)) * rr) for k in range(6)])
    for i in range(N - 1):
        for k in range(6): bm.faces.new((rings[i][k], rings[i][(k + 1) % 6], rings[i + 1][(k + 1) % 6], rings[i + 1][k]))
    bm.faces.new(list(reversed(rings[0]))); bm.faces.new(rings[-1])
    return obj(name, bm)

def wisp(name, phase, turns, w, z0, z1, r0, r1):
    bm = bmesh.new(); L = []; R = []; N = 40
    for i in range(N):
        f = i / (N - 1); a = phase + HAND * 2 * math.pi * turns * f
        r = r0 + (r1 - r0) * f + 0.04 * math.sin(6 * f)
        p = Vector((math.cos(a) * r, math.sin(a) * r, z0 + (z1 - z0) * f))
        t = Vector((-math.sin(a) * HAND, math.cos(a) * HAND, 0)) * (2 * math.pi * turns * r) + Vector((0, 0, z1 - z0))
        nrm = Vector((math.cos(a), math.sin(a), 0)); side = nrm.cross(t.normalized()).normalized() * (w * math.sin(math.pi * f) ** 0.7 * 0.5 + 1e-4)
        L.append(bm.verts.new(p - side)); R.append(bm.verts.new(p + side))
    for i in range(N - 1): bm.faces.new((L[i], L[i + 1], R[i + 1], R[i]))
    return obj(name, bm, double=True)

# ---- anchors ----
box_anchor('NSG_ShellBox', shell_lo, shell_hi); box_anchor('NSG_CuffBox', cuff_lo, cuff_hi)
# ---- attached ----
core_c = STAR + OUTX * ((star_hi.x - star_lo.x) / 2 + 0.03)
bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=1, radius=0.12); bmesh.ops.translate(bm, verts=bm.verts, vec=core_c); obj('NSGV_Core', bm)
star4('NSGV_CoreHalo', STAR + OUTX * ((star_hi.x - star_lo.x) / 2 - 0.005), OUTX, Vector((0, 0, -1)), HALO_LONG, HALO_SHORT, thick=0.03)
knuckle_seam('NSGV_KnuckleSeam')
cz0, cz1 = cuff_lo.z - 0.55, cuff_hi.z + 0.05; cr = (cuff_hi.x - cuff_lo.x) / 2
wisp('NSGV_WispA', 0.0, WISP_TURNS, WISP_W, cz0, cz1, cr * 1.38, cr * 1.22)
wisp('NSGV_WispB', math.pi, WISP_TURNS * 0.87, WISP_W * 0.9, cz0 + 0.05, cz1, cr * 1.3, cr * 1.14)
# ---- world pieces (far from the gauntlet; position does not matter, size does) ----
off = Vector((6, 0, 0))
# (study: sparkles / flashes are 4-point LENS stars, thin waist ~0.15, never round dots)
f = star4('NSGV_Flash', off, Vector((0, -1, 0)), Vector((0, 0, 1)), 0.7, 0.5, inner=0.15)
# the horizontal lens streak of the unleash / crit flash (Roblox X = screen horizontal when it faces the camera)
star4('NSGV_Streak', off * 6, Vector((0, -1, 0)), Vector((0, 0, 1)), 0.05, 0.85, inner=0.04)
ring('NSGV_Shock', RING_D / 2, RING_W, 8).location = off * 2
ring('NSGV_Shock2', RING_D / 2, RING_W * 0.8, 16).location = off * 3
SHARD_BASE = 0.55
shard('NSGV_Shard', SHARD_BASE, SHARD_LEN, 0.07).location = off * 4
star4('NSGV_Dust', off * 5, Vector((0, -1, 0)), Vector((0, 0, 1)), 0.1, 0.1, inner=0.15)

# keep only: NSG_Ref + the anchors + the NSGV pieces
for ob in list(O):
    if ob.type == 'MESH' and ob.name != 'NSG_Ref' and ob not in NEW: O.remove(ob)
for ob in list(O):
    if ob.type != 'MESH': O.remove(ob)
O['NSG_ShellBox'].name = 'NSG_Shell'; O['NSG_CuffBox'].name = 'NSG_Cuff'

# the shard's MeshPart centre sits (base + len/2) out along Roblox +Y at template size: the code's Offset
info = {'side': SIDE, 'ref': list(REF), 'shard_offset': SHARD_BASE + SHARD_LEN / 2, 'pieces': {}}
for ob in O:
    if ob.type != 'MESH': continue
    lo, hi = bbox(ob)
    info['pieces'][ob.name] = {'tris': sum(len(p.vertices) - 2 for p in ob.data.polygons), 'size_blender': [round(x, 3) for x in (hi - lo)]}
info['tris_vfx'] = sum(v['tris'] for k, v in info['pieces'].items() if k.startswith('NSGV'))
json.dump(info, open(os.path.join(HERE, 'gate', 'pieces_%s.json' % SIDE), 'w'), indent=1)
bpy.ops.export_scene.gltf(filepath=os.path.join(HERE, 'mesh', 'NSGauntletFX_%s.glb' % SIDE), export_format='GLB', export_yup=True, export_apply=True)
print('PIECES_OK', SIDE, info['tris_vfx'])
