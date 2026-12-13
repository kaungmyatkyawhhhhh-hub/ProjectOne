# GYM ARC body key stages from the ChatGPT sheets (sheets/gymarc_body_{front,side,back}_v1.png), 14 Dec.
# Stage k = sheet figure k+1 = GS 0,5,10,15,20,25. GS0 = exact R15 Blocky. Stages 1-5: every muscle is its own
# ellipsoid volume overlapping its neighbours (Silver's Gym clay look: deep creases), union by voxel remesh, decimated
# to ~12k tris, smooth shaded. Blocky head / square hands / square feet kept. Studs, Blender axes: x right, +y front, z up.
# Run: blender --background --python build_body_stages.py -- <out_dir>
import bpy, bmesh, math, os, sys
from mathutils import Vector
OUT = sys.argv[sys.argv.index('--') + 1] if '--' in sys.argv else os.path.dirname(os.path.abspath(__file__))
TARGET_TRIS = 12000
# per stage (measured from the sheets, head width = 1.159 studs; 0 = Blocky)
P = {  #      Hs    lat   waist  chestD armR  foreR  thighR calfR  deltR  trapH
    1: dict(Hs=1.08, L=.66, W=.46, D=.78, A=.27, F=.24, T=.30, C=.24, De=.36, Tr=.10),
    2: dict(Hs=1.15, L=.80, W=.52, D=.98, A=.34, F=.29, T=.37, C=.29, De=.45, Tr=.16),
    3: dict(Hs=1.22, L=.98, W=.60, D=1.18, A=.42, F=.35, T=.45, C=.34, De=.56, Tr=.24),
    4: dict(Hs=1.29, L=1.16, W=.70, D=1.38, A=.52, F=.42, T=.54, C=.40, De=.68, Tr=.33),
    5: dict(Hs=1.36, L=1.38, W=.82, D=1.62, A=.63, F=.50, T=.64, C=.47, De=.82, Tr=.44),
}
# Blocky heights above the floor (studs): ankle .31, knee 1.15, hip 2.0, waist 2.36, shoulder 4.06, head 4.06-5.24
def mat(name, rgb):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = (*rgb, 1)
    b.inputs['Roughness'].default_value = 0.6; return m
SKIN = mat('Skin', (0.80, 0.55, 0.40)); SHORTS = mat('Shorts', (0.09, 0.09, 0.09))

def ell(parts, c, r, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=14, location=c, rotation=rot)
    o = bpy.context.object; o.scale = r; parts.append(o)

def box(name, c, s, bev=0.06):
    bpy.ops.mesh.primitive_cube_add(location=c); o = bpy.context.object; o.name = name; o.scale = (s[0] / 2, s[1] / 2, s[2] / 2)
    bpy.ops.object.transform_apply(scale=True)
    m = o.modifiers.new('b', 'BEVEL'); m.width = bev; m.segments = 3
    bpy.ops.object.modifier_apply(modifier='b'); bpy.ops.object.shade_smooth(); o.data.materials.append(SKIN); return o

def stage(k, X):
    objs = []
    if k == 0:  # exact R15 Blocky (Studio sizes), floor at z=0
        for n, (w, h, d), z, x in (('Head', (1.159, 1.182, 1.161), 4.65, 0), ('UT', (1.943, 1.698, 1.004), 3.21, 0),
                                   ('LT', (1.991, .401, 1.004), 2.2, 0), ('Arm', (1.0, 2.36, 1.0), 2.88, 1.5),
                                   ('ArmL', (1.0, 2.36, 1.0), 2.88, -1.5), ('Leg', (.993, 2.69, .973), 1.35, .5),
                                   ('LegL', (.993, 2.69, .973), 1.35, -.5)):
            o = box(n, (X + x, 0, z), (w, d, h), 0.04 if n != 'Head' else 0.28)
            if n == 'LT': o.data.materials[0] = SHORTS
            objs.append(o)
        return objs, 0
    p = {a: (b * 1.45 if a not in ('Hs',) else b) for a, b in P[k].items()}; Hs = p['Hs']; L, W, D, A, F, T, C, De, Tr = (p[x] for x in ('L', 'W', 'D', 'A', 'F', 'T', 'C', 'De', 'Tr'))
    z = lambda h: h * Hs  # Blocky height -> stage height
    sh = z(4.06); wa = z(2.36); hip = z(2.0); kn = z(1.15); an = 0.31
    m = []
    for s in (-1, 1):
        # torso: pec, lat, serratus/oblique, trap, upper back, abs column, glute
        ell(m, (s * L * .45, D * .22, sh - .5 * Hs), (L * .6, D * .36, .48 * Hs), (0, 0, s * .15))   # pec
        ell(m, (s * L * .62, -D * .05, sh - .95 * Hs), (L * .42, D * .42, .75 * Hs))                    # lat (V-taper)
        ell(m, (s * W * .78, D * .05, wa + .05), (W * .38, D * .33, .45 * Hs))                          # oblique
        ell(m, (s * L * .28, -D * .08, sh - .05), (L * .34, D * .30, .22 + Tr), (0, s * .5, 0))      # trap
        ell(m, (s * L * .40, -D * .30, sh - .45 * Hs), (L * .42, D * .25, .55 * Hs))                    # upper back / rear
        ell(m, (s * W * .55, -D * .18, hip + .15), (W * .62, D * .36, .38 * Hs))                        # glute
        for i in range(3):                                                                               # abs 3 rows
            ell(m, (s * W * .26, D * .30, wa + .55 * Hs - i * .30 * Hs), (W * .26, D * .12, .15 * Hs))
        # arm hanging straight down, slightly away from the body
        ax = s * (L + A * .55)
        ell(m, (ax * .95, 0, sh - .2), (De * .78, De * .8, De * .85))                                         # delt cap
        ell(m, (ax, D * .08, sh - .75 * Hs), (A * .85, A, .55 * Hs))                                     # biceps
        ell(m, (ax + s * A * .15, -A * .35, sh - .7 * Hs), (A * .9, A * .9, .6 * Hs))                    # triceps
        el = sh - 1.2 * Hs
        ell(m, (ax + s * F * .1, F * .1, el - .38 * Hs), (F * .95, F * .95, .5 * Hs))                    # forearm
        ell(m, (ax, 0, el - .8 * Hs), (F * .7, F * .7, .25 * Hs))                                        # wrist
        # leg
        T *= 1.35; C *= 1.3; lx = s * (W * .5 + T * .55)
        ell(m, (lx + s * T * .25, T * .15, (hip + kn) / 2 + .1), (T * .85, T * .9, (hip - kn) * .55))    # quad sweep
        ell(m, (lx - s * T * .25, T * .25, kn + .25 * Hs), (T * .55, T * .5, .3 * Hs))                   # teardrop
        ell(m, (lx, -T * .3, (hip + kn) / 2), (T * .8, T * .7, (hip - kn) * .55))                        # hamstring
        ell(m, (lx, -C * .25, (kn + an) / 2 + .15), (C, C * 1.05, (kn - an) * .45))                     # calf
        ell(m, (lx, C * .1, (kn + an) / 2), (C * .65, C * .65, (kn - an) * .55))                         # shin
    ell(m, (0, D * .05, sh - .9 * Hs), (L * .75, D * .45, .9 * Hs))                                      # rib cage core
    ell(m, (0, 0, wa), (W * 1.1, D * .45, .55 * Hs))                                                     # waist core
    ell(m, (0, 0, sh + .05), (.34 + Tr * .4, .32 + Tr * .3, .3))                                         # neck
    # union: join, voxel remesh (keeps creases), light smooth, decimate
    bpy.ops.object.select_all(action='DESELECT')
    for o in m: o.select_set(True)
    bpy.context.view_layer.objects.active = m[0]; bpy.ops.object.join(); body = bpy.context.object
    body.name = f'Body_S{k}'; bpy.ops.object.transform_apply(scale=True, rotation=True)
    r = body.modifiers.new('r', 'REMESH'); r.mode = 'VOXEL'; r.voxel_size = 0.035 * Hs
    sm = body.modifiers.new('s', 'CORRECTIVE_SMOOTH'); sm.iterations = 4; sm.factor = 0.5
    for mod in ('r', 's'): bpy.ops.object.modifier_apply(modifier=mod)
    nt = sum(len(pl.vertices) - 2 for pl in body.data.polygons)
    d = body.modifiers.new('d', 'DECIMATE'); d.ratio = min(1.0, (TARGET_TRIS - 300) / nt)
    bpy.ops.object.modifier_apply(modifier='d'); bpy.ops.object.shade_smooth()
    body.data.materials.append(SKIN); body.data.materials.append(SHORTS)
    for pl in body.data.polygons:  # shorts band from below the waist to mid-glute/thigh top
        if hip - .45 * Hs < pl.center.z < wa - .05: pl.material_index = 1
    body.location.x = X; objs.append(body)
    # Blocky head, square hands, square feet (scaled with the stage like the sheet)
    hs = 1 + (Hs - 1) * 1.2
    objs.append(box('Head', (X, 0, sh + .1 + .59 * hs), (1.159 * hs, 1.161 * hs, 1.182 * hs), .28 * hs))
    for s in (-1, 1):
        objs.append(box('Hand', (X + s * (L + A * .55), 0, sh - 2.05 * Hs), (.8 * hs, .8 * hs, .62 * hs), .08))
        objs.append(box('Foot', (X + s * (W * .5 + T * 1.35 * .55), .05, .16), (1.01 * hs, 1.0 * hs, .31)))
    tris = sum(len(pl.vertices) - 2 for o in objs for pl in o.data.polygons)
    return objs, tris

for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene; X = 0; centers = []
for k in range(6):
    objs, tris = stage(k, -X); centers.append(X); print(f'STAGE {k} tris={tris}'); X += 3.4 + 2.0 * k
try: sc.render.engine = 'BLENDER_EEVEE_NEXT'
except TypeError: sc.render.engine = 'BLENDER_EEVEE'
sc.view_settings.view_transform = 'Standard'
wd = bpy.data.worlds.new('W'); sc.world = wd; wd.use_nodes = True
bg = next(n for n in wd.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (0.5, 0.5, 0.5, 1); bg.inputs[1].default_value = 0.6
sc.render.film_transparent = True
for e, rot in ((3.2, (50, 0, 160)), (1.2, (60, 0, -120)), (0.9, (70, 0, 20))):
    ld = bpy.data.lights.new('L', 'SUN'); ld.energy = e; lo = bpy.data.objects.new('L', ld); lo.rotation_euler = [math.radians(a) for a in rot]; sc.collection.objects.link(lo)
cd = bpy.data.cameras.new('C'); cd.type = 'ORTHO'; cd.ortho_scale = X * 0.82
cam = bpy.data.objects.new('C', cd); sc.collection.objects.link(cam); sc.camera = cam
sc.render.resolution_x, sc.render.resolution_y = 1536, 1024; mid = -(X - 3.4) / 2
for tag, loc, rz in (('front', (mid, 60, 4.2), 180), ('back', (mid, -60, 4.2), 0), ('side', (mid + 80, 0, 4.2), 90)):
    cam.location = loc; cam.rotation_euler = (math.radians(90), 0, math.radians(rz))
    sc.render.filepath = os.path.join(OUT, f'stages_{tag}.png'); bpy.ops.render.render(write_still=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'body_stages_v1.blend'))
print('DONE')
