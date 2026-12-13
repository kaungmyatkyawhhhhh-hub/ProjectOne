# GYM ARC: the whole 25 Growth Spurt body ladder in one lineup (owner, 14 Dec: "that looks like early-mid ... our game is
# 25 growth spurts long so we cant lack on anything").
# Each part = build_high() from build_body_detail.py (the approved smooth look: Blocky box + muscle fields + small-muscle
# detail + fibres), with two growth channels:
#   * gf (muscle definition) climbs fast early and saturates ~1.8 (past that, more bulge = blobs/saucers),
#   * k (cross-section scale, width AND depth) keeps climbing to GS25: that is what makes the late stages giants.
#     Torso: shoulders widen more than the waist (V-taper, owner 27 Nov). Head stays Blocky size.
# Run: blender --background --python lineup_25.py -- <out_dir>     (env ONLY=<gs> renders one stage)
import bpy, bmesh, math, sys, os
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'build_body_detail.py'), encoding='utf-8').read()
exec(src[:src.rindex('for o in list(bpy.data.objects)')])
OUT = HERE

STAGES = [0, 2, 5, 8, 11, 14, 17, 20, 23, 25]
if os.environ.get('ONLY'): STAGES = [int(os.environ['ONLY'])]
def gf_of(gs): return 1.8 * (1 - math.exp(-gs / 7))
# per-GS cross-section growth (x = width, z = depth); torso x is the shoulder value, waist end uses TAPER
KS = {'UpperTorso': (.040, .050), 'LowerTorso': (.022, .045), 'UpperArm': (.052, .052), 'LowerArm': (.048, .048),
      'UpperLeg': (.045, .045), 'LowerLeg': (.040, .040), 'Hand': (.03, .03), 'Foot': (.03, .03)}
TAPER = 0.55  # torso bottom grows 55% as much as the shoulders

def stage_part(name, gs):
    kind = part_kind(name); gf = gf_of(gs)
    if kind in HIGH_CUTS:
        ob = build_high(name, gf)
    else:
        ob = build(name, 0.0)
        for p in ob.data.polygons: p.use_smooth = True
    if kind in KS:
        kx, kz = KS[kind]; h = BLOCKY[name][0][1]
        for v in ob.data.vertices:
            t = (v.co.z + h / 2) / h
            f = (TAPER + (1 - TAPER) * smooth01((t - 0.05) / 0.8)) if kind == 'UpperTorso' else 1.0
            v.co.x *= 1 + kx * gs * f; v.co.y *= 1 + kz * gs * (0.75 + 0.25 * f)
    return ob

for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene
skin = mat('Skin'); shorts = mat('Shorts')
X = 0.0
CENTERS = []
def bbx(o):
    xs = [v.co.x for v in o.data.vertices]; return min(xs), max(xs)
for gs in STAGES:
    parts = {}
    for name in BLOCKY:
        ob = stage_part(name, gs); kind = part_kind(name)
        ob.data.materials.clear(); ob.data.materials.append(shorts if kind == 'LowerTorso' else skin)
        if kind == 'UpperLeg':
            ob.data.materials.append(shorts); hy = BLOCKY[name][0][1] / 2
            for p in ob.data.polygons:
                if p.center.z > hy - 0.45: p.material_index = 1
        parts[name] = ob
    t0, t1 = bbx(parts['UpperTorso'])
    for side, s in (('Right', 1), ('Left', -1)):
        a0, a1 = bbx(parts[side + 'UpperArm'])
        arm_x = t1 + (a1 - a0) / 2 - 0.06 - 0.012 * gs   # delts tuck slightly into the torso as they grow
        l0, l1 = bbx(parts[side + 'UpperLeg'])
        leg_x = max(0.5, (l1 - l0) / 2 + 0.01)
        for k in ('UpperArm', 'LowerArm', 'Hand'):
            _, (px, py, pz) = BLOCKY[side + k]; parts[side + k].location = rb(s * arm_x, py, pz) + Vector((X, 0, 0))
        for k in ('UpperLeg', 'LowerLeg', 'Foot'):
            _, (px, py, pz) = BLOCKY[side + k]; parts[side + k].location = rb(s * leg_x, py, pz) + Vector((X, 0, 0))
    for k in ('Head', 'UpperTorso', 'LowerTorso'):
        _, (px, py, pz) = BLOCKY[k]; parts[k].location = rb(px, py, pz) + Vector((X, 0, 0))
    a0, a1 = bbx(parts['RightUpperArm']); span = 2 * (t1 + (a1 - a0) - 0.06 - 0.012 * gs)
    cu = bpy.data.curves.new(f'L{gs}', 'FONT'); cu.body = f'GS{gs}'; cu.size = 0.6; cu.align_x = 'CENTER'
    lo = bpy.data.objects.new(f'L{gs}', cu); lo.location = (X, 0, -3.6); lo.rotation_euler = (math.radians(90), 0, math.radians(180))
    lo.data.materials.append(shorts); sc.collection.objects.link(lo)
    print(f'GS{gs} gf={gf_of(gs):.2f} span={span:.2f} studs = {span / 1.159:.2f} head widths')
    CENTERS.append((gs, X, span)); X -= 20.0

try: sc.render.engine = 'BLENDER_EEVEE_NEXT'
except TypeError:
    try: sc.render.engine = 'BLENDER_EEVEE'
    except TypeError: pass
sc.render.resolution_x, sc.render.resolution_y = 3200, 900
wd = bpy.data.worlds.new('W'); sc.world = wd; wd.use_nodes = True
bg = next(n for n in wd.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (0.25, 0.24, 0.23, 1); bg.inputs[1].default_value = 0.5
sc.view_settings.view_transform = 'Standard'
for e, rot in ((3.0, (55, 0, 160)), (0.9, (60, 0, 20)), (0.6, (100, 0, 0))):
    ld = bpy.data.lights.new('L', 'SUN'); ld.energy = e; lo = bpy.data.objects.new('L', ld)
    lo.rotation_euler = [math.radians(a) for a in rot]; sc.collection.objects.link(lo)
cd = bpy.data.cameras.new('C'); cd.type = 'ORTHO'
cam = bpy.data.objects.new('C', cd); sc.collection.objects.link(cam); sc.camera = cam
sc.render.resolution_x, sc.render.resolution_y = 700, 820
TILE = max(9.0, max(sp for _, _, sp in CENTERS) + 1.2); cd.ortho_scale = TILE
for o in bpy.data.objects:
    if o.type == 'FONT': o.hide_render = True
tiles = []
for gs, cx, sp in CENTERS:
    for tag, yaw in (('front', 180), ('three4', 145), ('back', 0)):
        r = math.radians(yaw); D = 40
        cam.location = (cx + D * math.sin(r), -D * math.cos(r), -0.9)
        cam.rotation_euler = (math.radians(90), 0, r)
        fp = os.path.join(os.environ.get('TMPD', OUT), f'tile_{gs:02d}_{tag}.png'); sc.render.filepath = fp
        bpy.ops.render.render(write_still=True); tiles.append(fp)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'lineup25.blend'))
print('DONE')
