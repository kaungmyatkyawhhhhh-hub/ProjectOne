"""Runs in Blender 3.6, after make.py:  blender.exe -b --factory-startup -P build.py -- [glb] [views] [day] [night] [close]
glb = build, check, export balloon.glb | views = front/back/side/threequarter next to the .glb | day = 60, 300, 800 studs | night = 60, 450 studs.
Renders go to build/swarm27/balloon (Cycles on the processor, so Studio keeps the graphics card). Take build/swarm/heavy.lock before a render."""
import bpy, bmesh, sys, os, math, random
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from make import *
ARGS = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else ['glb']; SC = bpy.context.scene; pi2 = 2 * math.pi
for o in list(bpy.data.objects): bpy.data.objects.remove(o)

class M:                                                                 # faces with a place on the sheet, a tone and (balloon only) true cloth normals
    def __init__(s, name): s.n, s.v, s.f, s.u, s.k, s.no, s.part = name, [], [], [], [], [], []
    def add(s, vs): i = len(s.v); s.v += [Vector(map(float, p)) for p in vs]; return i
    def face(s, idx, uv, part, k=1., no=None): s.f.append(tuple(idx)); s.u.append(uv); s.k.append(k); s.no.append(no); s.part.append(part)
    def grid(s, rows, uvf, part, k=1., close=False, flip=False):         # rows of points -> quads; uvf(row, col)
        i0 = s.add([p for r in rows for p in r]); n = len(rows[0]); m = n if close else n - 1
        for a in range(len(rows) - 1):
            for b in range(m):
                c = (b + 1) % n; q = [(a, b, b), (a, c, b + 1), (a + 1, c, b + 1), (a + 1, b, b)]; q = q[::-1] if flip else q
                s.face([i0 + y * n + x for y, x, _ in q], [uvf(y, w) for y, _, w in q], part, k)
        return i0, n

# ================================================================ mesh 1: balloon, skirt, ribbons
A = M('Balloon'); PER, ROWS = 4, 14                                      # points per gore, bands bottom to top
S_ = [0.] + [.045 + (1 - .09) * (i / (ROWS - 2)) for i in range(ROWS - 1)] + [1.]
TONE = [1., .965, .985, .95, 1., .975]                                   # the panels are not all equally faded
def pt(s, g, p): r, z = gore(np.float64(s), np.float64(p)); t = math.radians(30 * g) + p * math.pi / GORES; return Vector((float(r) * math.cos(t), float(r) * math.sin(t), float(z)))
def nrm(s, g, p):                                                        # true normal of the cloth; at a seam each side keeps most of its own
    s = min(max(s, .004), .996); q = p * .93; e, h = 1e-3, 1e-2; du = pt(s, g, q + h) - pt(s, g, q - h); dv = pt(min(s + e, .999), g, q) - pt(max(s - e, .001), g, q); return du.cross(dv).normalized()
P_ = [-1 + 2 * j / PER for j in range(PER + 1)]
HALF = P_[::2]; COLS = [HALF] + [P_] * (ROWS - 3) + [HALF]               # the first and last ring need only half the points
RING = [A.add([pt(s, g, p) for g in range(GORES) for p in q[:-1]]) for s, q in zip(S_[1:-1], COLS)]; lo, hi = A.add([(0, 0, float(ring(0.)[1]))]), A.add([(0, 0, ZTOP)])
for g in range(GORES):
    nm = 'red' if g % 2 else 'cream'; N_ = lambda s, p: nrm(s, g, p) if 0 < s < 1 else Vector((0, 0, 1 if s else -1))
    def at_(r, j): q = COLS[r]; m = len(q) - 1; return (RING[r] + (g * m + j) % (GORES * m), S_[r + 1], q[j])      # point j of ring r in this gore
    def put(*c): A.face([x[0] for x in c], [T(nm, (x[2] + 1) / 2, x[1]) for x in c], 'balloon', TONE[g % 6], [N_(x[1], x[2]) for x in c])
    for j in range(len(HALF) - 1): m = (HALF[j] + HALF[j + 1]) / 2; put((lo, 0., m), at_(0, j + 1), at_(0, j)); put(at_(ROWS - 2, j), at_(ROWS - 2, j + 1), (hi, 1., m))
    for r in range(ROWS - 2):
        x, y = len(COLS[r]) - 1, len(COLS[r + 1]) - 1
        if x == y: [put(at_(r, j), at_(r, j + 1), at_(r + 1, j + 1), at_(r + 1, j)) for j in range(x)]
        else:
            for j in range(min(x, y)):
                if x < y: put(at_(r, j), at_(r + 1, 2 * j + 1), at_(r + 1, 2 * j)); put(at_(r, j), at_(r, j + 1), at_(r + 1, 2 * j + 1)); put(at_(r, j + 1), at_(r + 1, 2 * j + 2), at_(r + 1, 2 * j + 1))
                else: put(at_(r, 2 * j), at_(r, 2 * j + 1), at_(r + 1, j)); put(at_(r, 2 * j + 1), at_(r + 1, j + 1), at_(r + 1, j)); put(at_(r, 2 * j + 1), at_(r, 2 * j + 2), at_(r + 1, j + 1))
# the skirt: 6 soft waves, a wedge in section, its upper edge hidden inside the balloon
W = 24; wave = lambda j, a: 1 + a * math.cos(pi2 * j / 4)
c = lambda r, z, a, dz=0.: [(r * wave(j, a) * math.cos(pi2 * (j - 1) / W), r * wave(j, a) * math.sin(pi2 * (j - 1) / W), z + dz * math.cos(pi2 * j / 4)) for j in range(W)]
A.grid([c(SK_R1 - .1, ZHEM, .05, -.12), c(SK_R1, ZHEM, .05, -.12), c(SK_R0, SK_Z, .0), c(SK_R1 - .1, ZHEM, .05, -.12)], lambda y, x: T('skirt', (x % 6) / 6 if x % 6 or not x else 1., (.04, 0., 1., .1)[y]), 'skirt', close=True)
# two ribbons that twist opposite ways, so from every side at least one shows broad
def ribbon(k):
    rows = []; SEG = 7
    def sec(t):                                                          # the six points across the ribbon at t (0 pole .. 1 end)
        an = k * math.radians(58 * t ** 1.2); x = RIB_X + .55 * math.sin(2.6 * t); y = .75 * math.sin(3.6 * t) * t; ca, sa = math.cos(an), math.sin(an); w = RIB_W / 2; e = .07; dip = .16 * math.sin(math.pi * t * 2.2)
        return [(k * (x + a * ca - b * sa), k * (y + a * sa + b * ca), ZBAR - RIB_L * t) for a, b in ((-w, -e), (0, -e - dip), (w, -e), (w, e), (0, e - dip), (-w, e))]
    for i in range(SEG + 1): rows.append(sec(i / SEG))
    cut = sec(1 - 1.3 / RIB_L); rows[-1][1], rows[-1][4] = cut[1], cut[4]     # the swallow tail
    m = 'ribA' if k < 0 else 'ribB'; U = (0, .5, 1, 1, .5, 0)
    def uv(y, x):
        t = y / SEG; b = 1 - t + (1.3 / RIB_L if y == SEG and x % 6 in (1, 4) else 0); return T(m, U[x % 6], b)
    n = 6; i0 = A.add([p for r in rows for p in r]); tri = lambda *c: A.face([i0 + a * n + b % n for a, b in c], [uv(a, b) for a, b in c], 'ribbon')
    for a in range(SEG):                                                 # both skins are cut along the same diagonal, or a twisted ribbon pokes through itself
        for b in range(n):
            p, q, r, s = (a, b), (a + 1, b), (a + 1, b + 1), (a, b + 1)
            if b in (0, 3): tri(p, q, r); tri(p, r, s)
            else: tri(p, q, s); tri(q, r, s)
    for r, fl in ((0, False), (SEG, True)):                              # closed ends
        for q in ((0, 1, 4, 5), (1, 2, 3, 4)): q = q[::-1] if fl else q; A.face([i0 + r * n + x for x in q], [uv(r, x) for x in q], 'ribbon')
ribbon(-1); ribbon(1)

# ================================================================ mesh 2: rope, knot, lines, pole, sandbag
B = M('Tether')
def tube(a, b, r, sides, nm, part, cuts=1, k=1., turn=0.):
    a, b = Vector(a), Vector(b); d = (b - a).normalized(); x = d.cross(Vector((0, 0, 1)) if abs(d.z) < .9 else Vector((1, 0, 0))).normalized(); y = d.cross(x)
    if nm == 'pole': uv = lambda q, j: T(nm, q % 2 if q < 2 else 1, j / sides)
    else: uv = lambda q, j: T(nm, j / sides, q % 2)
    n = sides; ring_ = lambda p: [p + (x * math.cos(pi2 * j / n + turn) + y * math.sin(pi2 * j / n + turn)) * r for j in range(n)]
    ids = [B.add(ring_(a + (b - a) * i / cuts)) for i in range(cuts + 1)]
    for i in range(cuts):
        for j in range(n): c = (j + 1) % n; B.face([ids[i] + j, ids[i] + c, ids[i + 1] + c, ids[i + 1] + j], [uv(0, j), uv(0, j + 1), uv(1, j + 1), uv(1, j)], part, k)
    m = T(nm, .5, .5); B.face([ids[0] + j for j in range(n)][::-1], [m] * n, part, k); B.face([ids[-1] + j for j in range(n)], [m] * n, part, k)
tube((0, 0, 1.75), (0, 0, 49.4), .175, 6, 'rope', 'rope', 3)
rp, zp = (float(v) for v in gore(np.float64(SP), np.float64(0.))); nz = nrm(SP, 0, 0.)
for t in range(6):
    an = math.radians(30 + 60 * t); d = Vector((math.cos(an), math.sin(an), 0)); p = d * (rp + nz.x * -.05) + Vector((0, 0, zp + nz.z * -.05)); tube(p, d * .12 + Vector((0, 0, ZG + .15)), .085, 3, 'line', 'line')
def lathe(pr, sides, nm, part, uvf, lump=lambda j, z: 1., k=1.):         # closed by a point at both ends
    i0 = B.add([(r * lump(j, z) * math.cos(pi2 * j / sides), r * lump(j, z) * math.sin(pi2 * j / sides), z) for r, z in pr[1:-1] for j in range(sides)]); a, b = B.add([(0, 0, pr[0][1])]), B.add([(0, 0, pr[-1][1])]); m = len(pr) - 2
    for j in range(sides):
        c = (j + 1) % sides; B.face([a, i0 + c, i0 + j], [uvf(0, j + .5), uvf(1, j + 1), uvf(1, j)], part, k); B.face([i0 + (m - 1) * sides + j, i0 + (m - 1) * sides + c, b], [uvf(m, j), uvf(m, j + 1), uvf(m + 1, j + .5)], part, k)
        for i in range(m - 1): B.face([i0 + i * sides + j, i0 + i * sides + c, i0 + (i + 1) * sides + c, i0 + (i + 1) * sides + j], [uvf(i + 1, j), uvf(i + 1, j + 1), uvf(i + 2, j + 1), uvf(i + 2, j)], part, k)
lathe([(0, ZG - .95), (.36, ZG - .7), (.44, ZG - .25), (.34, ZG + .25), (0, ZG + .5)], 6, 'line', 'knot', lambda i, j: T('line', j / 6, .4 + .03 * i))
tube((-4.2, 0, ZBAR), (4.2, 0, ZBAR), .16, 5, 'pole', 'pole')
prof = [(0, -.2), (1.22, -.2), (1.47, .22), (1.46, .78), (1.12, 1.26), (.36, 1.56), (.5, 1.93), (0, 1.8)]; bv = [0, .02, .2, .42, .62, .80, .96, .9]
lathe(prof, 12, 'bag', 'bag', lambda i, j: T('bag', j / 12, bv[i]), lambda j, z: 1 + (.035 * math.cos(pi2 * j / 6 + .6) + .025 * math.cos(pi2 * j / 3 + 1.9)) * (0 < z < 1.5) + .16 * math.cos(math.pi * j) * (z > 1.9))

# ================================================================ normals, baked soft shadow (rays), Blender meshes
MESH = [A, B]; tv, tf = [], []
for m in MESH: o = len(tv); tv += m.v; tf += [tuple(i + o for i in f) for f in m.f]
bv_ = BVHTree.FromPolygons(tv, tf); rnd = random.Random(3); DIR = []
while len(DIR) < 56:
    d = Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), rnd.uniform(-1, 1)))
    if .1 < d.length < 1: DIR.append(d.normalized())
def shade(p, n, reach):
    occ = tot = 0.
    for d in DIR:
        c_ = d.dot(n)
        if c_ < .08: continue
        tot += c_; h = bv_.ray_cast(p + n * .06, d, reach)
        if h[0]: occ += c_ * (1 - h[3] / reach)
        elif d.z < 0 and p.z / -d.z < reach: occ += c_ * (1 - max(p.z, 0) / -d.z / reach)      # the ground under the bag
    return occ / tot
OBJ = []
for m in MESH:
    fn = []
    for f in m.f: q = [m.v[i] for i in f]; v = Vector(); [v.__iadd__((q[i] - q[0]).cross(q[i + 1] - q[0])) for i in range(1, len(q) - 1)]; fn.append(v)
    at = {}
    for i, f in enumerate(m.f): [at.setdefault(v, []).append(i) for v in f]
    ln, lc, cache = [], [], {}
    for i, f in enumerate(m.f):
        for j, v in enumerate(f):
            if m.no[i]: nn = m.no[i][j]
            else: nn = sum((fn[k] for k in at[v] if fn[k].length > 0 and fn[k].angle(fn[i]) < math.radians(66 if m.part[i] in ('bag', 'skirt', 'rope', 'line') else 40)), Vector()).normalized()
            ln.append(nn); key = (v, tuple(round(x, 1) for x in nn))
            if key not in cache: cache[key] = 1 - .5 * shade(m.v[v], nn, dict(balloon=3.5, bag=1.6, skirt=4., ribbon=3.).get(m.part[i], 1.5))
            lc.append(cache[key] * m.k[i])
    me = bpy.data.meshes.new(m.n); me.from_pydata(m.v, [], m.f); me.uv_layers.new(name='UVMap'); me.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER'); u, ca = me.uv_layers['UVMap'].data, me.color_attributes['Col'].data; U = [x for f in m.u for x in f]
    for i in range(len(U)): u[i].uv = U[i]; ca[i].color = (lc[i],) * 3 + (1,)
    for p in me.polygons: p.use_smooth = True
    me.use_auto_smooth = True; me.normals_split_custom_set(ln); ob = bpy.data.objects.new(m.n, me); SC.collection.objects.link(ob); OBJ.append(ob)
    lo_, hi_ = [min(v[i] for v in m.v) for i in range(3)], [max(v[i] for v in m.v) for i in range(3)]; parts = {}
    for f, p in zip(m.f, m.part): parts[p] = parts.get(p, 0) + len(f) - 2
    print(f'>> {m.n}: {sum(parts.values())} triangles {parts}; game size X {hi_[0]-lo_[0]:.3f} Y {hi_[2]-lo_[2]:.3f} Z {hi_[1]-lo_[1]:.3f}; centre X {(hi_[0]+lo_[0])/2:.3f} Y {(hi_[2]+lo_[2])/2:.3f} Z {-(hi_[1]+lo_[1])/2:.3f}; shade {min(lc):.2f}-{max(lc):.2f}')
print('>> total', sum(len(f) - 2 for m in MESH for f in m.f), 'triangles')

# ================================================================ export and check the exported file
def tex(m, p, data): n = m.node_tree.nodes.new('ShaderNodeTexImage'); n.image = bpy.data.images.load(f'{OUT}/{p}', check_existing=True); n.image.colorspace_settings.name = 'Non-Color' if data else 'sRGB'; return n
def bsdf(m): return next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
def satin(name, glow=0.):                                                # colour x corner shade x (light + mask x strength), as Roblox does it
    m = bpy.data.materials.new(name); m.use_nodes = True; m.use_backface_culling = True; L = m.node_tree.links.new; b = bsdf(m); b.inputs['Roughness'].default_value = .55; c = tex(m, 'balloon_color.png', 0); n = tex(m, 'balloon_normal.png', 1); nm = m.node_tree.nodes.new('ShaderNodeNormalMap'); L(n.outputs[0], nm.inputs[1]); L(nm.outputs[0], b.inputs['Normal'])
    if glow is None: L(c.outputs[0], b.inputs['Base Color']); return m
    v = m.node_tree.nodes.new('ShaderNodeVertexColor'); v.layer_name = 'Col'; x = m.node_tree.nodes.new('ShaderNodeMixRGB'); x.blend_type = 'MULTIPLY'; x.inputs[0].default_value = 1; L(c.outputs[0], x.inputs[1]); L(v.outputs[0], x.inputs[2]); L(x.outputs[0], b.inputs['Base Color'])
    if glow: g = tex(m, 'balloon_glow.png', 1); y = m.node_tree.nodes.new('ShaderNodeMixRGB'); y.blend_type = 'MULTIPLY'; y.inputs[0].default_value = 1; L(x.outputs[0], y.inputs[1]); y.inputs[2].default_value = (1, .82, .60, 1); L(y.outputs[0], b.inputs['Emission']); k = m.node_tree.nodes.new('ShaderNodeMath'); k.operation = 'MULTIPLY'; k.inputs[1].default_value = glow; L(g.outputs[0], k.inputs[0]); L(k.outputs[0], b.inputs['Emission Strength'])
    return m
def use(m):
    for o in OBJ: o.data.materials.clear(); o.data.materials.append(m)
def check(path):                                                         # reads the .glb back: closed, right way out, no flips, no two skins lying on each other
    before = set(bpy.data.objects); bpy.ops.import_scene.gltf(filepath=path); new = [o for o in bpy.data.objects if o not in before]; isl = []; bad = []
    for o in new:
        if o.type != 'MESH': continue
        bm = bmesh.new(); bm.from_mesh(o.data); bm.transform(o.matrix_world); bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4); seen = set()
        for f in bm.faces:
            if f in seen: continue
            st, q = [f], []; seen.add(f)
            while st: a = st.pop(); q.append(a); [(seen.add(h), st.append(h)) for e in a.edges for h in e.link_faces if h not in seen]
            vol = sum(a.calc_center_median().dot(a.normal) * a.calc_area() for a in q) / 3; ed = {e for a in q for e in a.edges}; op = sum(len(e.link_faces) != 2 for e in ed); fl = sum(1 for e in ed if len(e.link_faces) == 2 and len({l.vert for a in e.link_faces for l in a.loops if l.edge == e}) == 1)
            if vol <= 0 or op or fl: bad.append((o.name, len(q), round(vol, 3), op, fl))
            isl.append((o.name, [(p.copy(), a.normal.copy()) for a in q for p in [a.calc_center_median()] + [v.co.lerp(a.calc_center_median(), .3) for v in a.verts]], BVHTree.FromPolygons([v.co.copy() for v in bm.verts], [[v.index for v in a.verts] for a in q])))
        bm.verts.index_update(); bm.free()
    near = {}
    for i, (_, pts, _) in enumerate(isl):
        for j, (_, _, t) in enumerate(isl):
            if i != j:
                for p, nn in pts:
                    h = t.find_nearest(p, .05)
                    if h[0] and h[1].dot(nn) > .85: near[(i, j)] = near.get((i, j), 0) + 1
    print('>> exported file:', len(isl), 'closed pieces; FLAGGED', bad, '; skins closer than 0.05 facing the same way:', near)
    for o in new: bpy.data.objects.remove(o)
if 'glb' in ARGS:
    use(satin('balloon_sheet', None)); bpy.ops.object.select_all(action='DESELECT'); [o.select_set(True) for o in OBJ]
    bpy.ops.export_scene.gltf(filepath=f'{OUT}/balloon.glb', use_selection=True, export_format='GLB', export_colors=True, export_normals=True, export_yup=True); print('>> wrote', os.path.getsize(f'{OUT}/balloon.glb') // 1024, 'KB'); check(f'{OUT}/balloon.glb')

# ================================================================ pictures
def lin(c): return tuple((v / 255 / 12.92 if v <= 10.3 else ((v / 255 + .055) / 1.055) ** 2.4) for v in c)
def flat(name, rgb): m = bpy.data.materials.new(name); m.use_nodes = True; b = bsdf(m); b.inputs['Base Color'].default_value = (*lin(rgb), 1); b.inputs['Roughness'].default_value = .9; b.inputs['Specular'].default_value = .1; return m
def cube(x0, x1, y0, y1, z0, z1, m): me = bpy.data.meshes.new('c'); me.from_pydata([(x, y, z) for z in (z0, z1) for x, y in ((x0, y0), (x1, y0), (x1, y1), (x0, y1))], [], [(3, 2, 1, 0), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7), (4, 5, 6, 7)]); me.materials.append(m); o = bpy.data.objects.new('ctx', me); SC.collection.objects.link(o); return o
def world(lo, hi, amb):                                                  # sky from the horizon up; amb = what it lights with
    w = bpy.data.worlds.new('w'); SC.world = w; w.use_nodes = True; nt = w.node_tree; L = nt.links.new; bg = next(n for n in nt.nodes if n.type == 'BACKGROUND'); g = nt.nodes.new('ShaderNodeNewGeometry'); s = nt.nodes.new('ShaderNodeSeparateXYZ'); r = nt.nodes.new('ShaderNodeValToRGB'); mu = nt.nodes.new('ShaderNodeMath'); mu.operation = 'MULTIPLY'; mu.inputs[1].default_value = -1
    L(g.outputs['Incoming'], s.inputs[0]); L(s.outputs[2], mu.inputs[0]); L(mu.outputs[0], r.inputs[0]); r.color_ramp.elements[0].color = (*lin(lo), 1); r.color_ramp.elements[1].color = (*lin(hi), 1); r.color_ramp.elements[1].position = .7; L(r.outputs[0], bg.inputs[0]); bg.inputs[1].default_value = amb
def sun(e, az, el, c=(1, .95, .86)): l = bpy.data.lights.new('sun', 'SUN'); l.energy = e; l.angle = .02; l.color = c; o = bpy.data.objects.new('sun', l); SC.collection.objects.link(o); d = Vector((math.cos(az) * math.cos(el), math.sin(az) * math.cos(el), math.sin(el))); o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler(); return o
cd = bpy.data.cameras.new('c'); cam = bpy.data.objects.new('c', cd); SC.collection.objects.link(cam); SC.camera = cam; cd.clip_end = 6000; cd.sensor_fit = 'VERTICAL'
def shoot(path, p, t, fov=70, w=1354, h=810, spp=24, box=None):
    p, t = Vector(p), Vector(t); cam.location = p; cam.rotation_euler = (t - p).to_track_quat('-Z', 'Y').to_euler(); cd.type = 'PERSP'; cd.angle = math.radians(fov); r = SC.render; r.engine = 'CYCLES'; SC.cycles.device = 'CPU'; SC.cycles.samples = spp; SC.cycles.use_denoising = False; SC.cycles.max_bounces = 3; r.threads_mode = 'FIXED'; r.threads = 8
    r.resolution_x, r.resolution_y, r.resolution_percentage = w, h, 100; r.image_settings.file_format = 'PNG' if path.endswith('png') else 'JPEG'; r.image_settings.quality = 92; r.filepath = path; SC.view_settings.view_transform = 'Standard'; bpy.ops.render.render(write_still=True); print('>> picture', path, flush=True)
AZ = math.radians(-112); eye = lambda d, z=5.: (d * math.cos(AZ), d * math.sin(AZ), z)
if 'views' in ARGS:
    use(satin('v')); world((205, 208, 212), (225, 228, 232), .8); sun(2.4, math.radians(-60), math.radians(48)); t = (0, 0, 38.2)
    for n, a in (('front', -90), ('back', 90), ('side', 0), ('threequarter', -40)): a = math.radians(a); shoot(f'{OUT}/prev_{n}.jpg', (150 * math.cos(a), 150 * math.sin(a), 44 if n != 'threequarter' else 70), t, 32, 620, 900, 24)
if any(a in ARGS for a in ('day', 'night', 'close')):                    # a plain street for size: a villa under it, houses and trees behind
    g, wl, rf, tr = flat('ground', (96, 104, 82)), flat('wall', (206, 198, 184)), flat('roof', (120, 84, 72)), flat('tree', (58, 84, 48)); cube(-3000, 3000, -3000, 3000, -.6, -.21, g); cube(-26, 14, 16, 44, 0, 21, wl); cube(-28, 16, 14, 46, 21, 23, rf); r_ = random.Random(8)
    for i in range(70):
        x, y = r_.uniform(-700, 700), r_.uniform(70, 900); h = r_.choice((14, 22, 24, 34, 40)); m = r_.choice((wl, wl, tr, tr, rf)); w = r_.uniform(14, 34); cube(x, x + w, y, y + w, 0, h, m)
    dirs = [('60', 60, 41), ('300', 300, 40), ('800', 800, 60), ('450', 450, 50)]
    if 'day' in ARGS:
        use(satin('d')); world((206, 220, 232), (104, 152, 210), .85); s = sun(2.7, math.radians(-150), math.radians(50))
        for n, d, tz in dirs[:3]:
            if 'only' not in ARGS or n in ARGS: shoot(f'{PIC}/day_{n}.png', eye(d), (0, 0, tz), 70, spp=24 if d < 200 else 48)
        if 'close' in ARGS: shoot(f'{PIC}/day_ribbons.png', eye(26, 24), (0, 0, 34), 44, 700, 700, 48); shoot(f'{PIC}/day_bag.png', eye(9, 4.5), (0, 0, 1.2), 40, 700, 700, 48); shoot(f'{PIC}/day_close.png', eye(34, 30), (0, 0, 57), 52, 1000, 1000, 48)
        bpy.data.objects.remove(s)
    if 'night' in ARGS:
        use(satin('n', 1.15)); world((20, 22, 34), (7, 9, 18), .9)
        for i in range(5): l = bpy.data.lights.new('l', 'POINT'); l.energy = 5000; l.color = (1, .72, .42); l.shadow_soft_size = .5; o = bpy.data.objects.new('l', l); o.location = (-70 + 35 * i, -8, 20); SC.collection.objects.link(o)
        for n, d, tz in (dirs[0], dirs[3]): shoot(f'{PIC}/night_{n}.png', eye(d), (0, 0, tz), 70, spp=32 if d < 200 else 64)
