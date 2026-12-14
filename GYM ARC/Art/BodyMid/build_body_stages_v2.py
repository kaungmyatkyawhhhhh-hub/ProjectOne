# GYM ARC body key stages v2 (14 Dec). Targets: sheets/gymarc_body_{front,back}_v1.png (figure k+1 = stage k),
# muscle shapes from sheets/gymarc_body_exploded_v1.png. Stage 0 = exact R15 Blocky boxes.
# Stages 1-5: a neutral core body (rib cage, waist, pelvis, neck, limb cores) + 18 named muscles per side, each built
# from 1-4 rotated ellipsoids and scaled by its own size[muscle] factor (players train muscles unevenly).
# Union exactly like v1: join, voxel remesh 0.035*Hs, corrective smooth, decimate to ~12k tris, smooth shading.
# Blocky head, square hands, square feet stay separate boxes; dark grey shorts band = material 2.
# Studs, Blender axes: x right, +y front, z up, floor z=0. All stage numbers below were measured on the front sheet at
# 40.8 px/stud (Blocky figure height 5.24 studs = 214 px), so the render overlays the sheet 1:1.
# Run: blender --background --python build_body_stages_v2.py -- <out_dir> ['{"Biceps":1.3,"Calves":0.8}']
import bpy, bmesh, math, os, sys, json
from mathutils import Matrix, Euler
ARGS = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
OUT = ARGS[0] if ARGS else os.path.dirname(os.path.abspath(__file__))
TARGET_TRIS = 12000
MUSCLES = ['UpperChest', 'MidChest', 'FrontDelts', 'SideDelts', 'RearDelts', 'Traps', 'Lats', 'Rhomboids', 'LowerBack',
           'Biceps', 'Triceps', 'Forearms', 'Abs', 'Obliques', 'Glutes', 'Quads', 'Hamstrings', 'Calves']
size = {m: 1.0 for m in MUSCLES}          # per-muscle growth factor, 1 = the sheet look for that stage
if len(ARGS) > 1: size.update(json.loads(ARGS[1]))

# per stage, studs (sheet front, 40.8 px/stud):
# H total, sh head bottom/neck, armX arm axis, aW upper-arm width, fW forearm width, hb hand bottom, hW hand width,
# latW lat width, waW waist width, sT/sB shorts top/bottom, thT both thighs at the sweep, kn knee, knW knee width,
# cfZ calf belly height, cfW calf width, footW foot width, D chest depth, hs head scale vs Blocky, tz trap top vs neck
ST = {
    1: dict(H=6.20, sh=5.27, armX=1.50, aW=.95, fW=.86, hb=2.30, hW=.62, latW=2.1, waW=1.52, sT=2.99, sB=2.45,
            thT=2.03, kn=1.50, knW=.83, cfZ=1.05, cfW=1.00, footW=.80, D=1.10, hs=1.00, tz=-.15),
    2: dict(H=7.30, sh=6.30, armX=1.82, aW=1.17, fW=1.12, hb=2.80, hW=.76, latW=2.6, waW=1.88, sT=3.58, sB=2.92,
            thT=2.52, kn=1.90, knW=1.05, cfZ=1.15, cfW=1.20, footW=.96, D=1.35, hs=1.00, tz=.10),
    3: dict(H=8.48, sh=7.40, armX=2.22, aW=1.57, fW=1.48, hb=3.30, hW=.95, latW=3.3, waW=2.28, sT=4.12, sB=3.31,
            thT=3.28, kn=2.00, knW=1.30, cfZ=1.45, cfW=1.54, footW=1.16, D=1.70, hs=1.00, tz=.20),
    4: dict(H=9.88, sh=8.75, armX=2.68, aW=1.97, fW=1.82, hb=3.80, hW=1.15, latW=4.0, waW=2.75, sT=4.75, sB=3.75,
            thT=4.09, kn=2.30, knW=1.67, cfZ=1.70, cfW=1.94, footW=1.45, D=2.10, hs=1.10, tz=.30),
    5: dict(H=11.69, sh=10.30, armX=3.60, aW=2.67, fW=1.98, hb=3.80, hW=1.40, latW=5.2, waW=3.90, sT=5.55, sB=3.95,
            thT=5.74, kn=2.70, knW=2.40, cfZ=1.95, cfW=2.75, footW=2.00, D=2.70, hs=1.25, tz=.45),
}
PX = 40.8                                         # sheet px per stud
FRONT_CX = [90, 264, 454, 688, 970, 1321]         # figure centres on the front sheet (px), ground row 735
GROUND = 735

def mat(name, rgb):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = (*rgb, 1)
    b.inputs['Roughness'].default_value = 0.6; return m
SKIN = mat('Skin', (0.80, 0.55, 0.40)); SHORTS = mat('Shorts', (0.09, 0.09, 0.09))

def derive(p):
    p = dict(p); sh, hb = p['sh'], p['hb']
    p['hH'] = .62 * p['hW']; p['ht'] = hb + p['hH']                 # hand box height, hand top (wrist)
    p['sj'] = sh - .16 * (sh - hb)                                  # shoulder joint
    p['el'] = p['ht'] + .40 * (p['sj'] - p['ht'])                   # elbow
    p['pecB'] = sh - .27 * (sh - hb)                                # bottom of the pecs ~ armpit
    p['waZ'] = p['sT'] + .35 * (p['pecB'] - p['sT'])                # narrowest waist
    p['legX'] = p['thT'] / 4; p['thW'] = p['thT'] / 2
    p['hip'] = p['sT'] - .10 * (p['sT'] - p['sB'])
    p['fh'] = .42 + .2 * (p['footW'] - .8); p['an'] = p['fh']        # foot box height = ankle
    p['dR'] = .5 * p['aW']; p['chW'] = .95 * p['latW']
    return p

def muscle_defs(p, s):
    """name -> [(centre, radii, euler, outward dir)], side s = +1 right / -1 left. Shapes follow the exploded sheet."""
    sh, pecB, waZ, sT, sB, hip, kn, an = (p[k] for k in ('sh', 'pecB', 'waZ', 'sT', 'sB', 'hip', 'kn', 'an'))
    D, latW, chW, waW, X, aW, fW, dR, sj, el, ht = (p[k] for k in ('D', 'latW', 'chW', 'waW', 'armX', 'aW', 'fW', 'dR', 'sj', 'el', 'ht'))
    L, thW, cfW, cfZ, hs = p['legX'], p['thW'], p['cfW'], p['cfZ'], p['hs']
    cz = sh - pecB; ua = sj - el; fa = el - ht; hk = hip - kn; ka = kn - an
    ti = .22 * aW; Xu = X - ti / 2; ra = -s * math.atan2(ti, ua); Xs = X - ti   # upper-arm lean
    # trap: a tent from the neck side down to the delt (exploded sheet), long axis along that slope
    x0, z0, x1, z1 = .35 * hs, sh + p['tz'], Xs - .60 * dR, sj + .40 * dR
    tl = math.hypot(x1 - x0, z1 - z0); ta = math.atan2(x1 - x0, z1 - z0)
    rows = 4; rh = (pecB - .25 * cz - sT - .08) / rows
    d = {
        'UpperChest': [((s * chW * .25, D * .33, sh - .30 * cz), (chW * .24, D * .21, cz * .34), (0, s * .25, s * .1), (s * .2, 1, .3))],
        'MidChest':   [((s * chW * .26, D * .35, sh - .70 * cz), (chW * .25, D * .22, cz * .40), (0, -s * .15, 0), (s * .2, 1, -.2))],
        'FrontDelts': [((s * (Xs - dR * .35), dR * .45, sj - dR * .12), (dR * .55, dR * .52, dR * .88), (0, s * .15, 0), (s * .3, 1, 0))],
        'SideDelts':  [((s * (Xs - dR * .08), 0, sj - dR * .12), (dR * .80, dR * .85, dR * .88), (0, -s * .1, 0), (s, 0, .2))],
        'RearDelts':  [((s * (Xs - dR * .35), -dR * .45, sj - dR * .12), (dR * .55, dR * .50, dR * .85), (0, s * .15, 0), (s * .3, -1, 0))],
        'Traps':      [((s * (x0 + x1) / 2 * .95, -D * .14, (z0 + z1) / 2 - .08 * cz), (.34 * cz + .10, D * .30, tl * .52), (0, s * ta, 0), (s * .4, -.3, 1)),
                       ((s * latW * .08, -D * .31, sh - .55 * cz), (latW * .11, D * .08, cz * .70), (0, 0, 0), (0, -1, 0))],
        'Lats':       [((s * latW * .29, -D * .14, (pecB + .60 * cz + waZ - .1) / 2), (latW * .24, D * .30, (pecB + .60 * cz - waZ + .1) * .55), (0, s * .38, 0), (s, -.4, 0))],
        'Rhomboids':  [((s * latW * .12, -D * .34, sh - .50 * cz), (latW * .11, D * .08, cz * .45), (0, 0, 0), (0, -1, 0))],
        'LowerBack':  [((s * waW * .15, -D * .30, waZ), (waW * .13, D * .13, (pecB - sT) * .42), (0, 0, 0), (0, -1, 0))],
        'Abs':        [((s * waW * .15, D * .28, pecB - .25 * cz - rh * (i + .5)), (waW * .14, D * .07, rh * .52), (0, 0, 0), (0, 1, 0)) for i in range(rows)],
        'Obliques':   [((s * waW * .31, D * .08, waZ - .05), (waW * .19, D * .28, (pecB - sT) * .40), (0, -s * .12, 0), (s, .3, 0))],
        'Glutes':     [((s * waW * .24, -D * .26, (sT + sB) / 2 + .05 * (sT - sB)), (waW * .30, D * .30, (sT - sB) * .70 + .1), (0, 0, 0), (0, -1, 0))],
        'Biceps':     [((s * Xu, aW * .14, (sj + el) / 2 - .10 * ua), (aW * .44, aW * .40, ua * .65), (0, ra, 0), (0, 1, 0))],
        'Triceps':    [((s * (Xu + aW * .02), -aW * .12, (sj + el) / 2 - .05 * ua), (aW * .45, aW * .42, ua * .65), (0, ra, 0), (s * .3, -1, 0))],
        'Forearms':   [((s * (X + aW * .03), aW * .04, el - fa * .25), (aW * .47, aW * .42, fa * .55), (0, 0, 0), (s * .5, .5, 0)),
                       ((s * X, 0, ht + fa * .30), (fW * .42, fW * .38, fa * .42), (0, 0, 0), (0, 1, 0))],
        'Quads':      [((s * (L + thW * .14), thW * .06, kn + hk * .45), (thW * .40, thW * .42, hk * .52), (0, -s * .12, 0), (s, .3, 0)),   # outer sweep
                       ((s * (L - thW * .14), thW * .20, kn + hk * .22), (thW * .25, thW * .24, hk * .28), (0, 0, 0), (-s * .3, 1, 0)),   # teardrop
                       ((s * L, thW * .22, kn + hk * .58), (thW * .26, thW * .24, hk * .50), (0, 0, 0), (0, 1, 0))],                  # rectus
        'Hamstrings': [((s * L, -thW * .18, kn + hk * .50), (thW * .36, thW * .32, hk * .50), (0, 0, 0), (0, -1, 0))],
        'Calves':     [((s * (L + cfW * .17), -cfW * .10, an + ka * .55), (cfW * .31, cfW * .38, ka * .50), (0, 0, 0), (s, -.5, 0)),
                       ((s * (L - cfW * .17), -cfW * .10, an + ka * .58), (cfW * .31, cfW * .38, ka * .48), (0, 0, 0), (-s, -.5, 0))],
    }
    return d

def core_defs(p):
    sh, pecB, waZ, sT, sB, hip, kn, an = (p[k] for k in ('sh', 'pecB', 'waZ', 'sT', 'sB', 'hip', 'kn', 'an'))
    D, latW, waW, X, aW, fW, dR, sj, el, ht = (p[k] for k in ('D', 'latW', 'waW', 'armX', 'aW', 'fW', 'dR', 'sj', 'el', 'ht'))
    L, thW, cfW, knW, hs = p['legX'], p['thW'], p['cfW'], p['knW'], p['hs']
    cz = sh - pecB; ka = kn - an; ti = .22 * aW
    c = [((0, -D * .02, pecB + .30 * cz), (latW * .40, D * .38, cz * .62), (0, 0, 0)),             # rib cage
         ((0, 0, waZ), (waW * .42, D * .33, (pecB - sT) * .50), (0, 0, 0)),                # waist
         ((0, -D * .03, (sT + sB) / 2 + .05), (waW * .48, D * .38, (sT - sB) * .80), (0, 0, 0)),  # pelvis
         ((0, -D * .05, sh + .05), (hs * .38, hs * .36, .25 * hs + .1), (0, 0, 0))]         # neck
    for s in (-1, 1):
        c += [((s * (X - ti) * .85, 0, sj), (dR * .6, dR * .6, dR * .6), (0, 0, 0)),                     # shoulder joint
              ((s * (X - ti / 2), 0, (sj + el) / 2), (aW * .30, aW * .30, (sj - el) * .55), (0, -s * math.atan2(ti, sj - el), 0)),     # upper-arm core
              ((s * X, 0, el), (aW * .45, aW * .42, aW * .50), (0, 0, 0)),                         # elbow
              ((s * X, 0, (el + ht) / 2), (fW * .30, fW * .30, (el - ht) * .56), (0, 0, 0)),     # forearm core
              ((s * L, 0, (hip + kn) / 2), (thW * .32, thW * .32, (hip - kn) * .60), (0, 0, 0)),  # thigh core
              ((s * L, thW * .02, kn), (knW * .50, knW * .48, knW * .45), (0, 0, 0)),               # knee
              ((s * L, 0, (kn + an) / 2), (cfW * .35, cfW * .32, ka * .58), (0, 0, 0)),            # shin core
              ((s * L, 0, an + .1 * ka), (cfW * .22, cfW * .22, ka * .22), (0, 0, 0))]             # ankle
    return c

def ell_mesh(name, pieces, coll):
    bm = bmesh.new()
    for c, r, rot in pieces:
        M = Matrix.Translation(c) @ Euler(rot).to_matrix().to_4x4() @ Matrix.Diagonal((*r, 1))
        bmesh.ops.create_uvsphere(bm, u_segments=24, v_segments=14, radius=1.0, matrix=M)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    o = bpy.data.objects.new(name, me); coll.objects.link(o); return o

def grow(c, r, dvec, f):
    """scale an ellipsoid by f and push it outward along dvec so growth bulges away from the core"""
    n = math.sqrt(sum(v * v for v in dvec)) or 1; dv = [v / n for v in dvec]
    rd = math.sqrt(sum((ri * di) ** 2 for ri, di in zip(r, dv)))
    return tuple(ci + di * rd * (f - 1) * .6 for ci, di in zip(c, dv)), tuple(ri * f for ri in r)

def box(name, c, s, bev=0.06):
    bpy.ops.mesh.primitive_cube_add(location=c); o = bpy.context.object; o.name = name; o.scale = (s[0] / 2, s[1] / 2, s[2] / 2)
    bpy.ops.object.transform_apply(scale=True)
    m = o.modifiers.new('b', 'BEVEL'); m.width = bev; m.segments = 3
    bpy.ops.object.modifier_apply(modifier='b'); bpy.ops.object.shade_smooth(); o.data.materials.append(SKIN); return o

def stage(k, root, sz):
    objs = []
    if k == 0:  # exact R15 Blocky (Studio sizes), floor at z=0
        for n, (w, h, d), z, x in (('Head', (1.159, 1.182, 1.161), 4.65, 0), ('UT', (1.943, 1.698, 1.004), 3.21, 0),
                                   ('LT', (1.991, .401, 1.004), 2.2, 0), ('Arm', (1.0, 2.36, 1.0), 2.88, 1.5),
                                   ('ArmL', (1.0, 2.36, 1.0), 2.88, -1.5), ('Leg', (.993, 2.69, .973), 1.35, .5),
                                   ('LegL', (.993, 2.69, .973), 1.35, -.5)):
            o = box(f'S0_{n}', (x, 0, z), (w, d, h), 0.04 if n != 'Head' else 0.28)
            if n == 'LT': o.data.materials[0] = SHORTS
            objs.append(o)
    else:
        p = derive(ST[k]); Hs = p['H'] / 5.24
        mc = bpy.data.collections.new(f'Muscles_S{k}'); bpy.context.scene.collection.children.link(mc)
        mc.hide_render = True; mc.hide_viewport = True                     # named source volumes, kept in the .blend
        parts = [ell_mesh(f'S{k}_Core', core_defs(p), mc)]
        for s, side in ((1, 'R'), (-1, 'L')):
            for name, pcs in muscle_defs(p, s).items():
                f = sz.get(name, 1.0)
                parts.append(ell_mesh(f'S{k}_{name}_{side}', [(*grow(c, r, dv, f), rot) for c, r, rot, dv in pcs], mc))
        # union exactly like v1: join copies, voxel remesh, corrective smooth, decimate, smooth shading
        bpy.ops.object.select_all(action='DESELECT'); cps = []
        for o in parts:
            cp = o.copy(); cp.data = o.data.copy(); bpy.context.scene.collection.objects.link(cp); cp.select_set(True); cps.append(cp)
        bpy.context.view_layer.objects.active = cps[0]; bpy.ops.object.join(); body = bpy.context.object; body.name = f'Body_S{k}'
        r = body.modifiers.new('r', 'REMESH'); r.mode = 'VOXEL'; r.voxel_size = 0.035 * Hs
        sm = body.modifiers.new('s', 'CORRECTIVE_SMOOTH'); sm.iterations = 4; sm.factor = 0.5
        for mod in ('r', 's'): bpy.ops.object.modifier_apply(modifier=mod)
        # boxes first so the body gets the rest of the 12k budget
        hs = p['hs']; boxes = [box(f'S{k}_Head', (0, 0, p['sh'] + .05 + .591 * hs), (1.159 * hs, 1.161 * hs, 1.182 * hs), .28 * hs)]
        for s, side in ((1, 'R'), (-1, 'L')):
            boxes.append(box(f'S{k}_Hand_{side}', (s * p['armX'], 0, p['hb'] + p['hH'] / 2), (p['hW'], p['hW'], p['hH']), .08 * p['hW'] / .8))
            boxes.append(box(f'S{k}_Foot_{side}', (s * p['legX'], .08 * p['footW'], p['fh'] / 2), (p['footW'], 1.05 * p['footW'], p['fh']), .06))
        btris = sum(len(pl.vertices) - 2 for o in boxes for pl in o.data.polygons)
        bpy.ops.object.select_all(action='DESELECT'); bpy.context.view_layer.objects.active = body; body.select_set(True)
        nt = sum(len(pl.vertices) - 2 for pl in body.data.polygons)
        d = body.modifiers.new('d', 'DECIMATE'); d.ratio = min(1.0, (TARGET_TRIS - btris - 400) / nt)   # ~400 tris go to the shorts cuts
        bpy.ops.object.modifier_apply(modifier='d'); bpy.ops.object.shade_smooth()
        body.data.materials.append(SKIN); body.data.materials.append(SHORTS)
        sT, sB, waW, D = p['sT'], p['sB'], p['waW'], p['D']; xo = waW * .62; zs = sT - sB; zbk = sB - .25 * zs - .05
        zb = lambda x, y: zbk if y < -.1 * D else sB + zs * .72 * min(1.0, x / xo)   # back: flat under the glutes
        bm = bmesh.new(); bm.from_mesh(body.data)
        reg = lambda f: abs(f.calc_center_median().x) < xo + .3 and sB - .4 < f.calc_center_median().z < sT + .4
        cuts = [((0, 0, sT), (0, 0, 1), None), ((0, 0, zbk), (0, 0, 1), lambda c: c.y < -.1 * D)]
        for sg in (1, -1):  # slanted leg openings, front half only
            cuts.append(((0, 0, sB), (-zs * .72, 0, sg * xo), (lambda sg: lambda c: c.y >= -.1 * D and c.x * sg > 0)(sg)))
        for co, no, sel in cuts:
            g = [f for f in bm.faces if reg(f) and (sel is None or sel(f.calc_center_median()))]
            ge = list({e for f in g for e in f.edges}) + list({v for f in g for v in f.verts}) + g
            bmesh.ops.bisect_plane(bm, geom=ge, plane_co=co, plane_no=no)
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
        for f in bm.faces:
            c = f.calc_center_median(); x = abs(c.x)
            f.material_index = 1 if (x < xo and zb(x, c.y) < c.z < sT) else 0
        bm.to_mesh(body.data); bm.free()
        objs = [body] + boxes
    for o in objs: o.parent = root
    return objs, sum(len(pl.vertices) - 2 for o in objs for pl in o.data.polygons)

for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene; roots = []; log = []
for k in range(6):
    root = bpy.data.objects.new(f'Stage{k}', None); sc.collection.objects.link(root); roots.append(root)
    objs, tris = stage(k, root, size); log.append(f'stage {k}: {tris} tris'); print(f'STAGE {k} tris={tris}')
try: sc.render.engine = 'BLENDER_EEVEE_NEXT'
except TypeError: sc.render.engine = 'BLENDER_EEVEE'
sc.view_settings.view_transform = 'Standard'
wd = bpy.data.worlds.new('W'); sc.world = wd; wd.use_nodes = True
bg = next(n for n in wd.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (0.5, 0.5, 0.5, 1); bg.inputs[1].default_value = 0.6
sc.render.film_transparent = True
for e, rot in ((3.2, (50, 0, 160)), (1.2, (60, 0, -120)), (0.9, (70, 0, 20))):
    ld = bpy.data.lights.new('L', 'SUN'); ld.energy = e; lo = bpy.data.objects.new('L', ld); lo.rotation_euler = [math.radians(a) for a in rot]; sc.collection.objects.link(lo)
ld = bpy.data.lights.new('Back', 'SUN'); ld.energy = 2.4; rim = bpy.data.objects.new('Back', ld)
rim.rotation_euler = [math.radians(a) for a in (50, 0, -20)]; sc.collection.objects.link(rim)
cd = bpy.data.cameras.new('C'); cd.type = 'ORTHO'; cd.ortho_scale = 1536 / PX; cd.clip_end = 300
cam = bpy.data.objects.new('C', cd); sc.collection.objects.link(cam); sc.camera = cam
sc.render.resolution_x, sc.render.resolution_y = 1536, 1024; zc = (GROUND - 512) / PX
# front/back: stages at the sheet's figure centres (render overlays the front sheet 1:1); side: spread along y
for tag, loc, rz in (('front', (0, 60, zc), 180), ('back', (0, -60, zc), 0), ('side', (120, 0, zc), 90)):
    for k, rt in enumerate(roots):
        off = (FRONT_CX[k] - 768) / PX
        rt.location = (0, off, 0) if tag == 'side' else (-off, 0, 0)
    rim.hide_render = tag != 'back'
    cam.location = loc; cam.rotation_euler = (math.radians(90), 0, math.radians(rz))
    sc.render.filepath = os.path.join(OUT, f'stages_v2_{tag}.png'); bpy.ops.render.render(write_still=True)
for k, rt in enumerate(roots): rt.location = (-(FRONT_CX[k] - 768) / PX, 0, 0)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'body_stages_v2.blend'))
open(os.path.join(OUT, 'body_stages_v2_tris.txt'), 'w').write('\n'.join(log) + '\n')
print('DONE')
