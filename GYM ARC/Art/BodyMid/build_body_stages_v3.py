# GYM ARC body key stages v3 (14 Dec). Spec: sheets/chatgpt_body_recipe2.txt. Targets: sheets/gymarc_body_{front,back}_v1.png.
# Master = recipe "Stage 5 Huge" built exactly from the recipe tables in H units (head width = 1, X+ = character's left,
# Y- = front, Z up). Every muscle is its own ring-lofted cage (16 verts x 6-10 rings, asymmetric profile: broad belly,
# tapered attachments, convex outside, flatter inside) + Catmull-Clark level 2. Abs = superellipsoid blocks on an ab wall.
# Pec = one shield (upper+mid chest merged). Delt heads / quad heads / calf heads / serratus = local voxel remesh + smooth
# per group (shallow inner grooves). Parts (torso+legs, each arm) = union by fine voxel remesh 0.012 H, then decimate:
# creases come from interpenetration of the recipe's overlaps and stay crisp. Our stage k (1..5) = recipe stage k+1,
# derived from the master with the recipe's section 8 multipliers per muscle group x size[muscle] (uneven training).
# Stage 0 = exact R15 Blocky. Final scale: 1 H = 1.159 studs (Blocky head width). Head, hands, feet = rounded boxes.
# Run: blender --background --python build_body_stages_v3.py -- <out_dir> [stages e.g. 012345] ['{"Biceps":1.3}']
import bpy, bmesh, math, os, sys, json
from mathutils import Matrix, Vector
ARGS = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
OUT = ARGS[0] if ARGS else os.path.dirname(os.path.abspath(__file__))
ONLY = [int(c) for c in ARGS[1]] if len(ARGS) > 1 else list(range(6))
MUSCLES = ['UpperChest', 'MidChest', 'FrontDelts', 'SideDelts', 'RearDelts', 'Traps', 'Lats', 'Rhomboids', 'LowerBack',
           'Biceps', 'Triceps', 'Forearms', 'Abs', 'Obliques', 'Glutes', 'Quads', 'Hamstrings', 'Calves']
size = {m: 1.0 for m in MUSCLES}
if len(ARGS) > 2: size.update(json.loads(ARGS[2]))
S = 1.159                      # studs per H
TRIS = 14300                   # whole stage budget (< 15k)
VOX = 0.012                    # final union voxel (H)
ARMX = 0.92                    # arm x pulled in so the lats fill the gap under the arms (sheet)
# recipe section 8, columns = recipe stages 2..6 = our stages 1..5
MULT = {'Chest': [.36, .53, .75, 1, 1.35], 'Delts': [.30, .48, .73, 1, 1.40], 'Traps': [.20, .38, .65, 1, 1.50],
        'Lats': [.25, .45, .72, 1, 1.40], 'Biceps': [.35, .52, .76, 1, 1.35], 'Triceps': [.32, .50, .75, 1, 1.35],
        'Forearms': [.40, .58, .80, 1, 1.25], 'Abs': [.50, .70, .87, 1, 1.15], 'Obliques': [.40, .60, .80, 1, 1.12],
        'Quads': [.40, .58, .80, 1, 1.30], 'Hamstrings': [.38, .57, .80, 1, 1.30], 'Calves': [.42, .62, .82, 1, 1.25]}
HK = [4.96, 5.84, 6.78, 7.90, 9.35]; WK = [3.06, 3.73, 4.78, 5.85, 7.88]

def P(ts, ws, ds, cx=None, cy=None, zs=None):
    n = len(ts); z = [0] * n
    return list(zip(ts, ws, ds, cx or z, cy or z, zs or z))

SP = []
def mus(n, g, part, dims, c, tilt, rings=None, pa=1, o=(0, -1, 0), sg=None, sk=None, mirror=True, kind='loft', **kw):
    SP.append(dict(n=n, g=g, part=part, dims=dims, c=c, tilt=tilt, rings=rings, pa=pa, o=o, sg=sg, sk=sk or [n],
                   mirror=mirror, kind=kind, kw=kw))

T8 = [0, .1, .25, .45, .65, .82, .94, 1]
# ---------------- core (internal support, recipe core table) ----------------
mus('Neck', 'Traps', 'torso', (.65, .70, .95), (0, .02, 6.85), 0, P([0, .3, .7, 1], [1, .95, .95, .9], [1, .95, .95, .9]), pa=None, mirror=False, sk=['Traps'], n4=(2.3,) * 4)
mus('RibCage', 'Lats', 'torso', (2.80, 1.50, 2.35), (0, 0, 5.65), 0,
    P([0, .12, .3, .5, .7, .88, 1], [.62, .74, .87, .96, 1, .95, .72], [.62, .76, .9, .98, 1, .95, .72]), pa=None, mirror=False, sk=['Lats'], n4=(2.4,) * 4)
mus('Waist', 'Obliques', 'torso', (1.80, 1.15, 1.55), (0, 0, 4.40), 0,
    P([0, .2, .5, .8, 1], [.95, 1, .97, .95, .9], [.95, 1, .97, .97, .9]), pa=None, mirror=False, sk=['Obliques'], n4=(2.4,) * 4)
mus('Pelvis', 'Hamstrings', 'torso', (2.35, 1.50, .95), (0, 0, 3.65), 0,
    P([0, .2, .5, .8, 1], [.8, .95, 1, .97, .85], [.8, .95, 1, .97, .85]), pa=None, mirror=False, sk=['Glutes'], n4=(2.6,) * 4)
mus('ThighCore', 'Quads', 'torso', (.90, .95, 1.90), (.82, 0, 2.65), 3, P([0, .3, .7, 1], [.8, 1, 1, .9], [.8, 1, 1, .9]), pa=None, sk=['Quads'])
mus('ShinCore', 'Calves', 'torso', (.65, .70, 1.35), (.80, 0, 1.00), 0, P([0, .3, .7, 1], [.9, 1, 1, .9], [.9, 1, 1, .9]), pa=None, sk=['Calves'])
mus('UpperArmCore', 'Biceps', 'arm', (.80, .80, 1.60), (2.05, 0, 5.15), -6, P([0, .3, .7, 1], [.9, 1, 1, .9], [.9, 1, 1, .9]), pa=None, sk=['Biceps', 'Triceps'])
mus('ForearmCore', 'Forearms', 'arm', (.65, .70, 1.25), (2.20, 0, 3.95), -5, P([0, .3, .7, 1], [.9, 1, 1, .9], [.9, 1, 1, .9]), pa=None, sk=['Forearms'])
# ---------------- chest + shoulders ----------------
# pec: ONE rounded shield covering upper chest (1.55/1.15/.85 @ .80/-.70/6.40) + mid chest (1.65/1.40/1.40 @ .82/-.75/5.98)
mus('Pec', 'Chest', 'torso', (1.70, 1.40, 1.58), (.83, -.74, 6.04), 0,
    P(T8, [.42, .76, .94, 1, 1, .97, .88, .62], [.28, .70, .93, 1, .96, .86, .70, .40],
      cx=[-.06, -.05, -.02, 0, .03, .08, .14, .18], cy=[.18, .06, 0, 0, .04, .10, .18, .26],
      zs=[.10, .09, .05, .02, .02, .04, .06, .06]),
    pa=1, o=(0, -1, 0), sk=['UpperChest', 'MidChest'], yb=.6, n4=(2.2, 3.2, 3.5, 4.0))
DELT = P(T8, [.18, .48, .78, .96, 1, .95, .78, .38], [.20, .50, .80, .97, 1, .94, .72, .32], cx=[-.06, -.05, -.02, 0, 0, -.04, -.10, -.16])
mus('SideDelt', 'Delts', 'arm', (1.40, 1.45, 1.40), (1.96, 0, 6.12), 0, DELT, pa=0, o=(1, 0, .15), sg='delt', sk=['SideDelts'], xi=.85, n4=(2.1, 2.8, 2.1, 2.8))
mus('FrontDelt', 'Delts', 'arm', (1.05, 1.10, 1.20), (1.86, -.42, 6.08), -15, DELT, pa=1, o=(.4, -1, 0), sg='delt', sk=['FrontDelts'], xi=.85, yb=.85, n4=(2.1, 2.8, 2.3, 2.8))
mus('RearDelt', 'Delts', 'arm', (1.10, 1.15, 1.20), (1.89, .48, 6.08), -15, DELT, pa=1, o=(.4, 1, 0), sg='delt', sk=['RearDelts'], xi=.85, yf=.85, n4=(2.3, 2.8, 2.1, 2.8))
# traps: lofted along the slope from the delt (t=0) up to the neck (t=1); local x = thickness (up-out), tilt -70
mus('Trap', 'Traps', 'torso', (.80, 1.35, 1.75), (.92, .22, 6.70), -70,
    P(T8, [.25, .55, .85, 1, 1, .96, .82, .55], [.35, .60, .85, 1, 1, .95, .85, .62], cx=[-.25, -.15, -.04, 0, 0, -.04, -.12, -.25]),
    pa=0, o=(.34, 0, .94), sk=['Traps'], xo=.8, xi=1.15, yf=.8, n4=(2.2, 2.6, 2.2, 2.6))
# lower/mid trap: the back diamond from the neck down to mid-back (back sheet), flat plate over the rib cage
mus('TrapLower', 'Traps', 'torso', (.70, .45, 1.75), (.28, .58, 5.75), -12,
    P([0, .15, .4, .65, .85, 1], [.15, .5, .9, 1, .85, .55], [.3, .6, .9, 1, .9, .6]), pa=1, o=(0, 1, 0), sk=['Traps'], yf=.6, n4=(2.6, 3.0, 2.6, 3.0))
# ---------------- back ----------------
mus('Lat', 'Lats', 'torso', (1.65, 1.00, 2.10), (1.12, .45, 5.30), 23,
    P(T8, [.18, .30, .47, .67, .87, 1, .92, .58], [.30, .45, .62, .80, .95, 1, .86, .52]),
    pa=0, o=(1, .3, 0), sk=['Lats'], yf=.75, yb=.7, xi=.9, bend=-.5, n4=(2.2, 3.5, 3.0, 3.4))
mus('Rhomboid', 'Lats', 'torso', (.85, .40, 1.30), (.52, .72, 5.95), 20,
    P([0, .2, .45, .65, .85, 1], [.2, .65, 1, .95, .6, .2], [.3, .7, 1, 1, .7, .3]), pa=1, o=(0, 1, 0), sk=['Rhomboids'], yf=.6)
mus('LowerBack', 'Lats', 'torso', (.55, .50, 1.65), (.38, .60, 4.60), 5,
    P([0, .15, .4, .65, .88, 1], [.4, .8, 1, 1, .85, .5], [.4, .8, 1, 1, .85, .5]), pa=1, o=(0, 1, 0), sk=['LowerBack'], yf=.7)
# ---------------- arms ----------------
mus('Biceps', 'Biceps', 'arm', (1.25, 1.45, 1.45), (1.87, -.35, 4.85), -8,
    P(T8, [.30, .62, .88, 1, .97, .82, .60, .35], [.25, .55, .85, 1, .98, .80, .55, .30], cy=[.15, .08, 0, -.02, 0, .05, .15, .25]),
    pa=1, o=(0, -1, 0), yb=.8, n4=(2.0, 2.6, 2.4, 3.0))
mus('Triceps', 'Triceps', 'arm', (1.20, 1.35, 1.60), (2.05, .38, 5.00), -8,
    P(T8, [.30, .60, .85, .97, 1, .90, .65, .35], [.30, .58, .84, .97, 1, .88, .62, .32], cy=[-.1, -.05, 0, 0, 0, -.03, -.08, -.15]),
    pa=1, o=(0, 1, 0), yf=.85, n4=(2.2, 2.8, 2.0, 2.8))
# forearm: recipe cross-section table, wrist (t=0) -> elbow (t=1)
mus('Forearm', 'Forearms', 'arm', (1.48, 1.40, 1.65), (2.18, -.02, 4.00), -5,
    P([0, .2, .45, .65, .85, 1], [w / 1.48 for w in (.86, 1.08, 1.38, 1.48, 1.32, .94)], [d / 1.40 for d in (.78, .95, 1.25, 1.40, 1.24, .95)]),
    pa=0, o=(1, 0, 0), sk=['Forearms'], xo=1.03, xi=.97, n4=(2.1, 2.4, 2.1, 2.4))
# ---------------- abs / obliques / serratus ----------------
mus('AbWall', 'Abs', 'torso', (1.55, .90, 1.70), (0, -.40, 4.65), 0,
    P([0, .15, .5, .85, 1], [.85, 1, 1, 1, .85], [.8, .95, 1, .95, .8]), pa=1, o=(0, -1, 0), mirror=False, sk=['Abs'], yb=1, n4=(3, 3, 2.4, 2.4))
for nm, d, c, t in (('AbUpper', (.73, .60, .50), (.38, -.72, 5.13), 8), ('AbMid', (.72, .60, .48), (.37, -.73, 4.68), 0),
                    ('AbLower', (.65, .55, .45), (.34, -.69, 4.24), -5)):
    mus(nm, 'Abs', 'torso', d, c, t, pa=1, o=(0, -1, 0), sk=['Abs'], kind='sell')
mus('Oblique', 'Obliques', 'torso', (.60, .75, 1.40), (.85, -.33, 4.48), 23,
    P([0, .15, .35, .55, .75, .9, 1], [.45, .75, .95, 1, .9, .7, .4], [.45, .75, .95, 1, .9, .7, .4]), pa=0, o=(1, -.3, 0), sk=['Obliques'], xi=.8, yb=.8)
for i, c in enumerate(((1.17, -.43, 5.43), (1.08, -.48, 5.13), (.99, -.48, 4.83))):
    mus(f'Serratus{i}', 'Obliques', 'torso', (.48, .55, .35), c, 30, P([0, .2, .5, .8, 1], [.35, .8, 1, .8, .35], [.35, .8, 1, .8, .35]),
        pa=0, o=(1, -.4, 0), sg='serr', sk=['Obliques'])
# ---------------- legs ----------------
mus('Glute', 'Hamstrings', 'torso', (1.25, 1.20, 1.00), (.68, .53, 3.40), 0,
    P([0, .12, .3, .55, .78, .92, 1], [.4, .75, .95, 1, .95, .75, .4], [.35, .7, .92, 1, .95, .7, .35]), pa=1, o=(0, 1, 0), sk=['Glutes'], yf=.7, n4=(2.4, 2.4, 2.6, 3.0))
mus('QuadCentral', 'Quads', 'torso', (.95, 1.30, 1.85), (.70, -.35, 2.68), 5,
    P(T8, [.35, .55, .75, .92, 1, .95, .80, .45], [.30, .50, .72, .92, 1, .97, .85, .50]), pa=1, o=(0, -1, 0), sg='quad', sk=['Quads'], yb=.7, xi=1.15)
mus('QuadOuter', 'Quads', 'torso', (.95, 1.20, 1.80), (1.12, -.15, 2.75), 12,
    P(T8, [.30, .58, .85, 1, .98, .88, .70, .40], [.30, .55, .80, .97, 1, .90, .72, .40]), pa=0, o=(1, 0, 0), sg='quad', sk=['Quads'], xo=1.22, xi=.8)
mus('QuadInner', 'Quads', 'torso', (.75, .85, .85), (.48, -.30, 2.05), -10,
    P([0, .2, .4, .6, .85, 1], [.35, .78, 1, .95, .7, .3], [.35, .78, 1, .95, .7, .3]), pa=0, o=(-.3, -1, 0), sg='quad', sk=['Quads'])
mus('Hamstring', 'Hamstrings', 'torso', (1.15, 1.10, 1.80), (.85, .37, 2.65), 3,
    P(T8, [.35, .60, .85, 1, 1, .92, .75, .45], [.35, .60, .85, 1, 1, .92, .75, .45]), pa=1, o=(0, 1, 0), sk=['Hamstrings'], yf=.7)
mus('Knee', 'Quads', 'torso', (.62, .50, .55), (.80, -.20, 1.68), 0,
    P([0, .2, .5, .8, 1], [.5, .9, 1, .9, .5], [.5, .9, 1, .9, .5]), pa=None, sk=['Quads'], n4=(2.4,) * 4)
CALF = [.45, .55, .74, 1.0, 1.10, .94, .72, .42]
mus('CalfOuter', 'Calves', 'torso', (.85, 1.00, 1.35), (1.03, .12, 1.13), 5, P([0, .12, .28, .5, .7, .86, .95, 1], CALF, [.45, .55, .72, .95, 1, .9, .7, .4]),
    pa=0, o=(1, .5, 0), sg='calf', sk=['Calves'], yf=.75)
mus('CalfInner', 'Calves', 'torso', (.85, 1.05, 1.40), (.57, .15, 1.15), -5, P([0, .12, .28, .45, .65, .84, .95, 1], CALF, [.45, .58, .78, 1, 1, .88, .68, .4]),
    pa=1, o=(-.3, 1, 0), sg='calf', sk=['Calves'], yf=.75)

# ---------------- primitives ----------------
def loft_geo(rings, W, D, L, xo=1, xi=1, yf=1, yb=1, n4=(2, 2, 2, 2), bend=0, nseg=16, cap=.035):
    bm = bmesh.new(); RR = []
    for t, w, d, cx, cy, zs in rings:
        ring = []
        for j in range(nseg):
            a = 2 * math.pi * (j + .5) / nseg; c, s = math.cos(a), math.sin(a)
            e = 2 / n4[(0 if c >= 0 else 1) + (0 if s < 0 else 2)]
            x = W / 2 * w * (xo if c >= 0 else xi) * math.copysign(abs(c) ** e, c)
            y = D / 2 * d * (yf if s < 0 else yb) * math.copysign(abs(s) ** e, s)
            xn = x / (W / 2); y += bend * D / 2 * max(xn, 0) ** 2
            ring.append(bm.verts.new((x + cx * W / 2, y + cy * D / 2, (t - .5) * L + zs * L * xn)))
        RR.append(ring)
    for i in range(len(RR) - 1):
        for j in range(nseg): bm.faces.new((RR[i][j], RR[i][(j + 1) % nseg], RR[i + 1][(j + 1) % nseg], RR[i + 1][j]))
    for ring, (t, w, d, cx, cy, zs), sg in ((RR[0], rings[0], -1), (RR[-1], rings[-1], 1)):
        cen = sum((v.co for v in ring), Vector()) / nseg
        p = bm.verts.new((cen.x, cen.y, cen.z + sg * cap * L))
        for j in range(nseg): bm.faces.new((ring[j], ring[(j + 1) % nseg], p))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return bm

def sell_geo(W, D, L, e1=.62, e2=.62, yb=.55, nu=14, nv=24):
    """superellipsoid block (exponent < 1 = squarer); front (-y) domed, back flatter"""
    C = lambda w, e: math.copysign(abs(math.cos(w)) ** e, math.cos(w)); Sn = lambda w, e: math.copysign(abs(math.sin(w)) ** e, math.sin(w))
    bm = bmesh.new(); RR = []
    for i in range(1, nu):
        u = -math.pi / 2 + math.pi * i / nu; ring = []
        for j in range(nv):
            v = 2 * math.pi * (j + .5) / nv; y = D / 2 * C(u, e1) * Sn(v, e2)
            ring.append(bm.verts.new((W / 2 * C(u, e1) * C(v, e2), y * (yb if y > 0 else 1), L / 2 * Sn(u, e1))))
        RR.append(ring)
    for i in range(len(RR) - 1):
        for j in range(nv): bm.faces.new((RR[i][j], RR[i][(j + 1) % nv], RR[i + 1][(j + 1) % nv], RR[i + 1][j]))
    for ring, z in ((RR[0], -L / 2), (RR[-1], L / 2)):
        p = bm.verts.new((0, 0, z))
        for j in range(nv): bm.faces.new((ring[j], ring[(j + 1) % nv], p))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces); return bm

def bm_to_vf(bm, lv):
    me = bpy.data.meshes.new('c'); bm.to_mesh(me); bm.free()
    if lv:
        o = bpy.data.objects.new('c', me); bpy.context.scene.collection.objects.link(o)
        m = o.modifiers.new('s', 'SUBSURF'); m.levels = lv; m.render_levels = lv
        dg = bpy.context.evaluated_depsgraph_get(); me2 = bpy.data.meshes.new_from_object(o.evaluated_get(dg), depsgraph=dg)
        bpy.data.objects.remove(o); bpy.data.meshes.remove(me); me = me2
    V = [v.co.copy() for v in me.vertices]; F = [tuple(p.vertices) for p in me.polygons]; bpy.data.meshes.remove(me); return V, F

def mk_obj(name, V, F):
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in V], [], F); me.update()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o); return o

def apply_mods(o, mods):
    for t, kw in mods:
        m = o.modifiers.new(t, t)
        for k, v in kw.items(): setattr(m, k, v)
    dg = bpy.context.evaluated_depsgraph_get(); me = bpy.data.meshes.new_from_object(o.evaluated_get(dg), depsgraph=dg)
    o.modifiers.clear(); old = o.data; o.data = me; bpy.data.meshes.remove(old)

def ntris(o): return sum(len(p.vertices) - 2 for p in o.data.polygons)

# ---------------- materials ----------------
def lin(h):
    c = int(h, 16) / 255; return ((c + .055) / 1.055) ** 2.4 if c > .04045 else c / 12.92
def mat(name, hx, rough, spec):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    b.inputs['Base Color'].default_value = (lin(hx[0:2]), lin(hx[2:4]), lin(hx[4:6]), 1)
    b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = 0
    for k, v in (('Specular IOR Level', spec), ('IOR', 1.45), ('Subsurface Weight', 0.0), ('Coat Weight', 0), ('Sheen Weight', 0)):
        if k in b.inputs: b.inputs[k].default_value = v
    m.diffuse_color = (lin(hx[0:2]), lin(hx[2:4]), lin(hx[4:6]), 1); return m
SKIN = mat('Clay', 'E5B08D', .72, .25); SHORTS = mat('Shorts', '494744', .82, .20)

def box(name, c, s, bev, coll):
    bpy.ops.mesh.primitive_cube_add(location=c); o = bpy.context.object; o.name = name; o.scale = (s[0] / 2, s[1] / 2, s[2] / 2)
    bpy.ops.object.transform_apply(scale=True)
    m = o.modifiers.new('b', 'BEVEL'); m.width = bev; m.segments = 3
    bpy.ops.object.modifier_apply(modifier='b'); bpy.ops.object.shade_smooth(); o.data.materials.append(SKIN)
    for cl in o.users_collection: cl.objects.unlink(o)
    coll.objects.link(o); return o

# ---------------- stage derivation (recipe section 8) ----------------
def stage_specs(k, sh):
    i = k - 1; sv = (HK[i] - 1.02) / 6.88; out = []
    for sp in SP:
        m = MULT[sp['g']][i] * sum(size.get(n, 1) for n in sp['sk']) / len(sp['sk'])
        W, D, L = sp['dims']; c = Vector(sp['c'])
        if sp['pa'] is None:
            q = .55 + .45 * m; W *= q; D *= q; L *= sv
        else:
            p, q = .25 + .75 * m, .6 + .4 * m; dims = [W, D]; o = Vector(sp['o']).normalized()
            c = c - o * dims[sp['pa']] / 2 * (1 - p); dims[sp['pa']] *= p; dims[1 - sp['pa']] *= q; W, D = dims
            L *= sv * (.9 + .1 * m)
        c = Vector((c.x * sh * (ARMX if sp['part'] == 'arm' else 1), c.y * sh, c.z * sv))   # arms hug the lats
        out.append(dict(sp, W=W * sh, D=D * sh, L=L, cc=c))
    return out, sv

def hand_pos(specs, hf):
    fa = next(s for s in specs if s['n'] == 'Forearm'); a = math.radians(fa['tilt'])
    bx = fa['cc'].x - math.sin(a) * fa['L'] / 2; bz = fa['cc'].z - math.cos(a) * fa['L'] / 2
    return bx, bz + .12 * hf

def half_width(specs, hf):
    w = 0
    for s in specs:
        a = math.radians(s['tilt']); w = max(w, abs(s['cc'].x) + abs(math.sin(a)) * s['L'] / 2 + abs(math.cos(a)) * s['W'] / 2 * s['kw'].get('xo', 1))
    return max(w, hand_pos(specs, hf)[0] + .45 * hf)

def build_stage(k, coll):
    i = k - 1; sh = WK[i] / 5.85
    for _ in range(4):
        specs, sv = stage_specs(k, sh); hf = sv ** .5
        sh *= (WK[i] / 2) / half_width(specs, hf)
    specs, sv = stage_specs(k, sh); hf = sv ** .5
    groups = {}                       # (part, side, sg) -> [V, F]
    for sp in specs:
        if sp['kind'] == 'sell': V, F = bm_to_vf(sell_geo(sp['W'], sp['D'], sp['L']), 0)
        else: V, F = bm_to_vf(loft_geo(sp['rings'], sp['W'], sp['D'], sp['L'], **sp['kw']), 2)
        M = Matrix.Translation(sp['cc']) @ Matrix.Rotation(math.radians(sp['tilt']), 4, 'Y')
        sides = (1, -1) if sp['mirror'] else (1,)
        for sd in sides:
            Vw = [M @ v for v in V]
            Fw = F
            if sd < 0: Vw = [Vector((-v.x, v.y, v.z)) for v in Vw]; Fw = [f[::-1] for f in F]
            part = sp['part'] if sp['part'] == 'torso' else ('ArmL' if sd > 0 else 'ArmR')
            key = (part, sd if sp['sg'] else 0, sp['sg'])
            g = groups.setdefault(key, [[], []]); off = len(g[0]); g[0] += Vw; g[1] += [tuple(x + off for x in f) for f in Fw]
    # local blend per muscle group: voxel remesh + smooth -> shallow internal grooves only
    SMOOTH = {'delt': 12, 'quad': 6, 'calf': 8, 'serr': 5}
    parts = {}
    for (part, sd, sg), (V, F) in groups.items():
        if sg:
            o = mk_obj('g', V, F); apply_mods(o, [('REMESH', dict(mode='VOXEL', voxel_size=.014 * max(sh, .6))), ('SMOOTH', dict(factor=.6, iterations=SMOOTH[sg]))])
            V = [v.co.copy() for v in o.data.vertices]; F = [tuple(p.vertices) for p in o.data.polygons]; bpy.data.objects.remove(o)
        pv = parts.setdefault(part, [[], []]); off = len(pv[0]); pv[0] += V; pv[1] += [tuple(x + off for x in f) for f in F]
    # boxes (studs): Blocky head, square hands, square feet
    hx, hz = hand_pos(specs, hf); headz = 6.90 * sv + .51
    boxes = [box(f'S{k}_Head', (0, 0, headz * S), (1.159, 1.161, 1.182), .28, coll)]
    legx = max(.78 * sh, .55); fw = min(1.10 * hf, 2 * legx - .12)
    for sd, nm in ((1, 'L'), (-1, 'R')):
        boxes.append(box(f'S{k}_Hand_{nm}', (sd * hx * S, 0, hz * S), (.90 * hf * S, .80 * hf * S, .65 * hf * S), .07 * S * hf, coll))
        boxes.append(box(f'S{k}_Foot_{nm}', (sd * legx * S, -.13 * sh * S, .225 * hf * S), (fw * S, 1.05 * hf * S, .45 * hf * S), .06 * S * hf, coll))
    btris = sum(ntris(b) for b in boxes); budget = TRIS - btris - 450
    share = {'torso': .64, 'ArmL': .18, 'ArmR': .18}; objs = []
    for part, (V, F) in parts.items():
        o = mk_obj(f'S{k}_{part}', V, F)
        apply_mods(o, [('REMESH', dict(mode='VOXEL', voxel_size=VOX * max(sh, .6))), ('SMOOTH', dict(factor=.5, iterations=2))])
        apply_mods(o, [('DECIMATE', dict(ratio=min(1, share[part] * budget / ntris(o))))])
        o.data.transform(Matrix.Scale(S, 4))
        for p in o.data.polygons: p.use_smooth = True
        o.data.materials.append(SKIN)
        for cl in o.users_collection: cl.objects.unlink(o)
        coll.objects.link(o); objs.append(o)
        if part == 'torso':
            o.data.materials.append(SHORTS)
            shorts(o, 3.98 * sv * S, 3.20 * sv * S, 2.92 * sv * S, 1.62 * sh * S, .25 * sh * S)
    return objs + boxes, sv, sh

def shorts(body, sT, sB, zbk, xo, yback):
    zs = sT - sB; zb = lambda x, y: zbk if y > yback else sB + zs * .72 * min(1.0, x / xo)
    bm = bmesh.new(); bm.from_mesh(body.data)
    reg = lambda f: abs(f.calc_center_median().x) < xo + .3 and zbk - .4 < f.calc_center_median().z < sT + .4
    cuts = [((0, 0, sT), (0, 0, 1), None), ((0, 0, zbk), (0, 0, 1), lambda c: c.y > yback)]
    for sg in (1, -1):
        cuts.append(((0, 0, sB), (-zs * .72, 0, sg * xo), (lambda sg: lambda c: c.y <= yback and c.x * sg > 0)(sg)))
    for co, no, sel in cuts:
        g = [f for f in bm.faces if reg(f) and (sel is None or sel(f.calc_center_median()))]
        ge = list({e for f in g for e in f.edges}) + list({v for f in g for v in f.verts}) + g
        bmesh.ops.bisect_plane(bm, geom=ge, plane_co=co, plane_no=no)
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
    for f in bm.faces:
        c = f.calc_center_median(); x = abs(c.x)
        f.material_index = 1 if (x < xo and zb(x, c.y) < c.z < sT) else 0
    bm.to_mesh(body.data); bm.free()

def build_blocky(coll):
    objs = []
    for n, (w, h, d), z, x in (('Head', (1.159, 1.182, 1.161), 4.65, 0), ('UT', (1.943, 1.698, 1.004), 3.21, 0),
                               ('LT', (1.991, .401, 1.004), 2.2, 0), ('ArmL', (1.0, 2.36, 1.0), 2.88, 1.5),
                               ('ArmR', (1.0, 2.36, 1.0), 2.88, -1.5), ('LegL', (.993, 2.69, .973), 1.35, .5),
                               ('LegR', (.993, 2.69, .973), 1.35, -.5)):
        o = box(f'S0_{n}', (x, 0, z), (w, d, h), .04 if n != 'Head' else .28, coll)
        if n == 'LT': o.data.materials[0] = SHORTS
        objs.append(o)
    return objs

# ---------------- scene ----------------
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene; colls = {}; log = []; HS = {0: 5.24}
for k in ONLY:
    coll = bpy.data.collections.new(f'Stage{k}'); sc.collection.children.link(coll); colls[k] = coll
    if k == 0: objs = build_blocky(coll)
    else: objs, sv, sh = build_stage(k, coll); HS[k] = HK[k - 1] * S
    t = sum(ntris(o) for o in objs); log.append(f'stage {k}: {t} tris'); print(f'STAGE {k} tris={t}', flush=True)

sc.render.engine = 'CYCLES'; sc.cycles.samples = 128; sc.cycles.use_denoising = True
try:
    pr = bpy.context.preferences.addons['cycles'].preferences
    for dt in ('OPTIX', 'CUDA', 'HIP', 'ONEAPI'):
        try:
            pr.compute_device_type = dt; pr.get_devices()
            if any(d.type == dt for d in pr.devices):
                for d in pr.devices: d.use = True
                sc.cycles.device = 'GPU'; print('GPU', dt); break
        except Exception: pass
except Exception as e: print('no gpu', e)
sc.view_settings.view_transform = 'AgX'
for lk in ('AgX - Medium Low Contrast', 'Medium Low Contrast'):
    try: sc.view_settings.look = lk; break
    except TypeError: pass
sc.view_settings.exposure = -0.8; sc.view_settings.gamma = 1
wd = bpy.data.worlds.new('W'); sc.world = wd; wd.use_nodes = True
bg = next(n for n in wd.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.5, .5, .5, 1); bg.inputs[1].default_value = .35
sc.render.film_transparent = True
RIG = [('Key', (-6, -8, 11), (7, 7), 1800), ('Fill', (6, -7, 8), (7, 7), 1200), ('Top', (0, 4, 12), (6, 6), 800), ('Soft', (0, -9, 4.5), (6, 4), 450)]
LIGHTS = []
for n, p, sz, pw in RIG:
    ld = bpy.data.lights.new(n, 'AREA'); ld.shape = 'RECTANGLE'; lo = bpy.data.objects.new(n, ld); sc.collection.objects.link(lo); LIGHTS.append((lo, p, sz, pw))
cd = bpy.data.cameras.new('C'); cd.type = 'ORTHO'; cd.clip_end = 400
cam = bpy.data.objects.new('C', cd); sc.collection.objects.link(cam); sc.camera = cam

def render(k, ang, path, res, oscale, zc):
    for kk, c in colls.items(): c.hide_render = kk != k
    s = HS[k] / 7.9; R = Matrix.Rotation(math.radians(ang), 4, 'Z'); aim = Vector((0, 0, 4.5 * s))
    for lo, p, sz, pw in LIGHTS:
        lo.location = R @ (Vector(p) * s); lo.rotation_euler = (aim - lo.location).to_track_quat('-Z', 'Y').to_euler()
        lo.data.size, lo.data.size_y = sz[0] * s, sz[1] * s; lo.data.energy = pw * s * s
    cam.location = R @ Vector((0, -40, zc)); cam.rotation_euler = (math.radians(90), 0, math.radians(ang))
    cd.ortho_scale = oscale; sc.render.resolution_x = sc.render.resolution_y = res
    sc.render.filepath = os.path.join(OUT, path); bpy.ops.render.render(write_still=True)

PX = 40.8
for k in ONLY:   # lineup tiles: 520 px at the sheet's 40.8 px/stud, ground at row 500
    render(k, 0, f'v3_front_s{k}.png', 520, 520 / PX, (500 - 260) / PX)
if 5 in ONLY:    # close-up: 640 px, same framing (50.2 px/stud), ground at row 610
    for nm, a in (('front', 0), ('three4', 35), ('back', 180)):
        render(5, a, f'v3_s5_{nm}.png', 640, 520 / PX, (610 - 320) / (640 / (520 / PX)))
if len(ONLY) == 6:
    for k, c in colls.items(): c.hide_render = False
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'body_stages_v3.blend'))
    open(os.path.join(OUT, 'body_stages_v3_tris.txt'), 'w').write('\n'.join(log) + '\n')
print('DONE')
