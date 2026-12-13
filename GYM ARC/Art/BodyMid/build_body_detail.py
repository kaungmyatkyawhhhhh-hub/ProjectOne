# GYM ARC body v9: anatomy detail as a BAKED NORMAL MAP on the light v8 mesh (owner, 14 Dec: Silver's Gym muscles are
# smooth with tons of detail, "even the tiniest muscles ... almost every muscle fibre", like the Codex muscle meshes).
# The game mesh stays ~4K tris (big forms, smooth fields from build_body_morph.py). A dense HIGH copy gets every small
# muscle (delt heads, biceps/triceps heads, brachialis, forearm strips, pec heads, serratus fingers, obliques, abs,
# back: traps/rhomboids/infraspinatus/teres/lats/erectors, quads incl. the teardrop, hamstrings, calves, tibialis), the
# grooves between them and fibre striations, and is baked to a tangent-space normal map per part (Roblox
# SurfaceAppearance.NormalMap). Run: blender --background --python build_body_detail.py -- <out_dir> [g=1.0] [res=512]
import bpy, bmesh, math, sys, os
from mathutils import Vector, Matrix

HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'build_body_morph.py'), encoding='utf-8').read()
exec(src[:src.index('for o in list(bpy.data.objects)')])  # rb, BLOCKY, fields, CUTS, build(), mat() ...
argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
OUT = argv[0] if argv else HERE
G = float(argv[1]) if len(argv) > 1 else 1.0
RES = int(argv[2]) if len(argv) > 2 else 512

def detail(kind, sx):
    """(centre, radii, amp, fibre dir or None) in Roblox part-local; negative amp = groove between muscles"""
    D = []
    if kind == 'UpperTorso':
        for s in (-1, 1):
            D += [((s * .42, .55, -.5), (.40, .16, .25), .05, (s, .3, 0)),    # pec, clavicular head
                  ((s * .42, .25, -.5), (.42, .20, .25), .06, (s, -.2, 0)),   # pec, sternal head
                  ((s * .35, .75, .40), (.35, .15, .30), .05, (s, -.4, 0)),   # upper traps
                  ((s * .22, .30, .5), (.15, .18, .20), .03, (s, -.5, 0)),    # rhomboid
                  ((s * .55, .35, .5), (.22, .18, .20), .04, (s, -.3, 0)),    # infraspinatus
                  ((s * .72, .18, .45), (.15, .10, .20), .035, (s, .2, 0)),   # teres major
                  ((s * .60, -.25, .5), (.30, .35, .25), .045, (s * .5, 1, 0)),  # lower lat
                  ((s * .13, -.45, .5), (.08, .42, .20), .05, (0, 1, 0)),     # erector column
                  ((s * .78, -.55, -.25), (.17, .25, .30), .04, (s * .3, -1, 0))]  # external oblique
            for y in (.05, -.13, -.31):
                D.append(((s * .85, y, -.30), (.10, .06, .20), .035, (-s, -1, 0)))  # serratus fingers
            for y in (-.10, -.38, -.64):
                D.append(((s * .17, y, -.5), (.14, .11, .25), .045, None))        # abs
        D += [((0, .35, -.5), (.05, .40, .30), -.05, None),   # sternum groove
              ((0, -.40, -.5), (.035, .50, .30), -.03, None),  # linea alba
              ((0, .45, .5), (.35, .25, .25), .04, (1, 0, 0)),  # mid traps
              ((0, -.20, .5), (.04, .70, .30), -.04, None)]    # spine groove
    elif kind == 'UpperArm':
        D += [((sx * .15, .45, -.45), (.30, .25, .25), .05, (0, 1, 0)),     # front delt
              ((sx * .50, .42, 0), (.20, .30, .35), .06, (0, 1, 0)),        # side delt
              ((sx * .15, .45, .45), (.30, .25, .25), .045, (0, 1, 0)),     # rear delt
              ((sx * .12, -.05, -.5), (.18, .35, .20), .05, (0, 1, 0)),     # biceps long head
              ((-sx * .15, -.05, -.5), (.17, .33, .20), .045, (0, 1, 0)),   # biceps short head
              ((-sx * .15, .05, .5), (.18, .40, .20), .05, (0, 1, 0)),      # triceps long head
              ((sx * .25, .10, .5), (.18, .30, .20), .05, (0, 1, 0)),       # triceps lateral head
              ((0, -.35, .5), (.25, .15, .20), -.03, None),                 # triceps tendon flat
              ((sx * .50, -.25, -.10), (.12, .20, .20), .04, (0, 1, 0)),    # brachialis
              ((sx * .50, -.05, .08), (.30, .40, .04), -.03, None)]         # biceps / triceps groove
    elif kind == 'LowerArm':
        D += [((sx * .35, .25, -.35), (.18, .30, .20), .05, (0, 1, 0)),     # brachioradialis
              ((sx * .50, .05, .10), (.12, .45, .12), .04, (0, 1, 0)),      # extensor carpi radialis
              ((sx * .35, 0, .45), (.15, .45, .15), .04, (0, 1, 0)),        # extensor digitorum
              ((-sx * .25, .15, -.5), (.20, .35, .18), .04, (0, 1, 0)),     # flexor group
              ((-sx * .45, .10, .10), (.12, .40, .20), .035, (0, 1, 0))]    # flexor carpi ulnaris
    elif kind == 'UpperLeg':
        D += [((sx * .45, -.05, -.10), (.17, .45, .35), .05, (0, 1, 0)),    # vastus lateralis
              ((0, .05, -.5), (.17, .45, .20), .05, (0, 1, 0)),             # rectus femoris
              ((-sx * .28, -.45, -.45), (.18, .18, .20), .06, (0, 1, 0)),   # vastus medialis (teardrop)
              ((-sx * .15, .10, -.5), (.05, .55, .20), -.03, None),         # sartorius line
              ((-sx * .50, .25, 0), (.15, .35, .30), .035, (0, 1, 0)),      # adductors
              ((sx * .20, 0, .5), (.16, .45, .20), .045, (0, 1, 0)),        # biceps femoris
              ((-sx * .20, 0, .5), (.16, .45, .20), .045, (0, 1, 0)),       # semitendinosus
              ((0, 0, .5), (.04, .45, .20), -.03, None)]                    # hamstring split
    elif kind == 'LowerLeg':
        D += [((sx * .22, .25, .5), (.18, .28, .20), .05, (0, 1, 0)),       # gastrocnemius lateral
              ((-sx * .22, .22, .5), (.20, .30, .20), .055, (0, 1, 0)),     # gastrocnemius medial
              ((0, -.15, .5), (.35, .20, .20), .03, (0, 1, 0)),             # soleus
              ((sx * .20, .15, -.5), (.14, .40, .15), .035, (0, 1, 0)),     # tibialis anterior
              ((0, .10, -.5), (.04, .45, .20), -.025, None)]                # shin line
    elif kind == 'LowerTorso':
        for s in (-1, 1): D.append(((s * .55, -.05, .5), (.30, .25, .20), .04, (s, -.5, 0)))  # glute fibres
    return D

FIBRE_AMP, FIBRE_WAVE = 0.0045, 0.045
HIGH_CUTS = {'UpperTorso': 44, 'LowerTorso': 24, 'UpperArm': 30, 'LowerArm': 28, 'UpperLeg': 30, 'LowerLeg': 28}

def build_high(name, g):
    """same as build() with a dense grid plus the detail fields and fibres"""
    kind = part_kind(name); (w, h, d), _ = BLOCKY[name]; sx = 1 if name.startswith('Right') else -1
    hx, hy, hz = w / 2, h / 2, d / 2
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts: v.co = Vector((v.co.x * w, v.co.y * d, v.co.z * h))
    bmesh.ops.subdivide_edges(bm, edges=bm.edges[:], cuts=HIGH_CUTS[kind], use_grid_fill=True)
    F = fields(kind, sx); Dt = detail(kind, sx); hold_top = HOLD_TOP.get(kind, True)
    for v in bm.verts:
        x, y, z = v.co.x, v.co.z, -v.co.y
        n = Vector((0, 0, 0))
        if abs(x) > hx - 0.05: n.x += math.copysign(1, x)
        if abs(z) > hz - 0.05: n.z += math.copysign(1, z)
        if abs(y) > hy - 0.05: n.y += math.copysign(1, y) * 0.5
        if n.length < 1e-6: continue
        n.normalize(); p = Vector((x, y, z))
        disp = sum(AMP * A * math.exp(-(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 + ((z - cz) / rz) ** 2))
                   for (cx, cy, cz), (rx, ry, rz), A in F)
        for (cx, cy, cz), (rx, ry, rz), A, fd in Dt:
            q = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 + ((z - cz) / rz) ** 2
            wgt = math.exp(-q ** 1.6)  # flatter top, crisper edge = readable separations
            disp += A * wgt
            if fd and wgt > 0.25:
                f = Vector(fd).normalized(); perp = f.cross(n)
                if perp.length > 1e-4:
                    disp += FIBRE_AMP * (wgt - 0.25) / 0.75 * math.sin(2 * math.pi * perp.normalized().dot(p) / FIBRE_WAVE)
        fb = smooth01((y + hy) / 0.14); ft = 1.0 if not hold_top else smooth01((hy - y) / 0.14)
        disp *= g * fb * ft
        if abs(y) > hy - 0.01:
            n = Vector((n.x, 0, n.z)); n = n.normalized() if n.length > 1e-6 else n
        v.co += Vector((n.x, -n.z, n.y)) * disp
    me = bpy.data.meshes.new(name + '_high'); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name + '_high', me); bpy.context.scene.collection.objects.link(ob)
    for pl in me.polygons: pl.use_smooth = True
    return ob

for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene
sc.render.engine = 'CYCLES'; sc.cycles.samples = 1; sc.cycles.device = 'CPU'
lows = {}
for name in BLOCKY:
    kind = part_kind(name)
    low = build(name, G); lows[name] = low
    bpy.context.view_layer.objects.active = low
    bpy.ops.object.select_all(action='DESELECT'); low.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(66), island_margin=0.02)
    bpy.ops.object.mode_set(mode='OBJECT')
    if kind not in HIGH_CUTS: continue
    high = build_high(name, G)
    img = bpy.data.images.new(f'{name}_N', RES, RES); img.colorspace_settings.name = 'Non-Color'
    # per-object material copies with the bake target image active
    for i, slot in enumerate(low.material_slots):
        m = slot.material.copy(); m.name = f'{name}_{slot.material.name}'; low.material_slots[i].material = m
        nt = m.node_tree; tex = nt.nodes.new('ShaderNodeTexImage'); tex.image = img; nt.nodes.active = tex
    bpy.ops.object.select_all(action='DESELECT'); high.select_set(True); low.select_set(True)
    bpy.context.view_layer.objects.active = low
    bpy.ops.object.bake(type='NORMAL', use_selected_to_active=True, cage_extrusion=0.16, max_ray_distance=0.4,
                        normal_space='TANGENT', margin=4)
    img.filepath_raw = os.path.join(OUT, f'normal_{name}.png'); img.file_format = 'PNG'; img.save()
    # wire the map into the display material
    for slot in low.material_slots:
        nt = slot.material.node_tree; b = next(x for x in nt.nodes if x.type == 'BSDF_PRINCIPLED')
        tex = next(x for x in nt.nodes if x.type == 'TEX_IMAGE'); nm = nt.nodes.new('ShaderNodeNormalMap')
        nt.links.new(tex.outputs['Color'], nm.inputs['Color']); nt.links.new(nm.outputs['Normal'], b.inputs['Normal'])
    bpy.data.objects.remove(high, do_unlink=True)
    print('baked', name)

for name, o in lows.items(): o.matrix_world = Matrix.Translation(rb(*BLOCKY[name][1]))
print('TRIS', sum(len(o.data.polygons) for o in lows.values()))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'body_detail_v9.blend'))

# render front-3/4 and back-3/4 of the Mid with the baked detail (EEVEE)
try: sc.render.engine = 'BLENDER_EEVEE_NEXT'
except TypeError:
    try: sc.render.engine = 'BLENDER_EEVEE'
    except TypeError: pass
sc.render.resolution_x, sc.render.resolution_y = 1024, 1024
wd = bpy.data.worlds.new('W'); sc.world = wd; wd.use_nodes = True
bg = next(n for n in wd.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (0.3, 0.29, 0.28, 1); bg.inputs[1].default_value = 0.5
sc.view_settings.view_transform = 'Standard'
for e, rot in ((3.0, (55, 0, 50)), (0.9, (60, 0, -140)), (0.7, (100, 0, 180))):
    ld = bpy.data.lights.new('L', 'SUN'); ld.energy = e; lo = bpy.data.objects.new('L', ld)
    lo.rotation_euler = [math.radians(a) for a in rot]; sc.collection.objects.link(lo)
cd = bpy.data.cameras.new('C'); cd.type = 'ORTHO'; cd.ortho_scale = 6.2
cam = bpy.data.objects.new('C', cd); sc.collection.objects.link(cam); sc.camera = cam
for tag, pos, rot in (('front34', (14, 14, 3.0), (80, 0, 135)), ('back34', (-14, -14, 3.0), (80, 0, -45))):
    cam.location = pos; cam.rotation_euler = [math.radians(a) for a in rot]
    sc.render.filepath = os.path.join(OUT, f'detail_{tag}.png'); bpy.ops.render.render(write_still=True)
print('DONE')
