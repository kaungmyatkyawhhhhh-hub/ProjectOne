# The serpent on a player-sized dummy: DragonAura's own shoulder drape and coil, ported. blender -b mesh/leviathan_baked.blend --python pose_test.py -- SCALE out.jpg
import bpy, math, json, sys, os
from mathutils import Vector, Matrix
OLD = '--old' in sys.argv
a = sys.argv[sys.argv.index('--') + 1:]; SCL = float(a[0]); I = json.load(open('build_info.json')); arcs = {p['name']: p['arc'] for p in I['pieces']}; arcs['Head'] = 0
if OLD:
    J = json.load(open('../NorthStarDragon/build_info_v5.json')); arcs = {p['name']: -p.get('y', 0) for p in J['pieces']}; I = dict(diam=J['diam'], len=11.7); bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.gltf(filepath=os.path.abspath('../NorthStarDragon/mesh/NorthStarDragon_v5b.glb'))
S = bpy.context.scene
br_ = lambda v: Vector((v[0], -v[2], v[1]))
BW = float(a[2]) if len(a) > 2 and a[2][0] != '-' else 1.0  # body width / depth factor: 1 = new player, 1.9 = biggest
shX, shY, zf, zb = 1.3 * .8 * BW, 0.8, -.7 * (1 + (BW - 1) * .8), .7 * (1 + (BW - 1) * .8); hb = .62; br = .5 * I['diam'] * SCL + .12; zn = max(zb * .7, hb) + br + .1
CB = 0 if OLD else 1; hx = max(shX * 1.38, .6 + br * 1.1 + .30)  # clear of the player's face
ctrl = ([(hx, shY + br + .50, zf - .65), (hx, shY + br + .12, zf - .38), (hx * .93, shY + br * .85, zf * .6)] if CB else [(shX * 1.12, shY + br * .55, zf * .3)]) + [(shX, shY + br * .8, zb * .35), (shX * .55, shY + br * .9, zn), (0, shY + br * .45, zn + .15), (-shX * .6, shY + br * .85, zn), (-shX * .95, shY + br * .9, zf * .25), (-shX, shY - .7, zf - br * .8), (-shX * 1.02, shY - 1.9, zf - br)]
def cat(P):
    out = []; n = len(P); P = [Vector(p) for p in P]
    for k in range(n - 1):
        p0, p1, p2, p3 = P[max(k - 1, 0)], P[k], P[k + 1], P[min(k + 2, n - 1)]
        for i in range(12): t = i / 12; out.append(.5 * ((2 * p1) + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3))
    return [br_(p) for p in out + [P[-1]]]
R = 1.5 + 1.6 + .6 * SCL; LOW, SPAN = -.6, 3.0; ang = max(I['len'] * SCL / R, .8); k = 2 * math.pi / ang * 1.6
coil = [br_((math.cos(th) * R, LOW + SPAN * (.6 + .44 * (.75 * math.sin(th * k) + .25 * math.sin(th * .6 + .7))), math.sin(th) * R)) for th in (-.5 - i * .02 for i in range(400))]
def samp(pts, back):
    d = 0
    for i in range(1, len(pts)):
        l = (pts[i] - pts[i - 1]).length
        if d + l >= back: return pts[i - 1].lerp(pts[i], (back - d) / l), (pts[i - 1] - pts[i]).normalized()
        d += l
    u = (pts[-2] - pts[-1]).normalized(); return pts[-1] - u * (back - d), u
src = [o for o in S.objects if o.type == 'MESH']; print('SRC', [(o.name, tuple(round(v, 2) for v in o.matrix_world.translation), tuple(round(v,1) for v in o.dimensions)) for o in src][:3]); cen = br_((0, shY - .8, 0)); dummy = []
def boxm(n, c, s, col):
    c = tuple(c)
    bpy.ops.mesh.primitive_cube_add(size=1, location=c); o = bpy.context.object; o.scale = s; o.name = n; m = bpy.data.materials.get(n[:3]) or bpy.data.materials.new(n[:3]); m.use_nodes = True; next(x for x in m.node_tree.nodes if x.type == 'BSDF_PRINCIPLED').inputs['Base Color'].default_value = (*col, 1); o.data.materials.append(m); b = o.modifiers.new('b', 'BEVEL'); b.width = .12; b.segments = 3; o.modifiers['b'].width = .12
def scene(ox, path, drape):
    O = Vector((ox, 0, 0)); sk, sh, pa = (.62, .40, .27), (.10, .10, .12), (.16, .17, .20)
    boxm('shi' + str(ox), O + Vector((0, 0, 0)), (2.6 * BW, 1.4 * (1 + (BW - 1) * .8), 1.6), sh); boxm('pan' + str(ox), O + Vector((0, 0, -1.0)), (2.0, 1.1, .5), pa); boxm('ski' + str(ox), O + Vector((0, 0, 1.42)), (1.2, 1.2, 1.2), sk)
    for s in (-1, 1): boxm('ski%s%d' % (ox, s), O + Vector((s * (1.3 * BW + .45 * BW ** .5), 0, -.25)), (.95 * BW ** .6, .95 * BW ** .6, 2.1), sk); boxm('pan%s%d' % (ox, s), O + Vector((s * .52, 0, -2.2)), (1.0, 1.05, 2.0), pa)
    for o in src:
        own = o.name.replace('_Glow', '').replace('_Edge', ''); pos, d = samp(path, arcs[own] * SCL); out = pos - cen if drape else Vector((pos.x, pos.y, 0))
        if drape and not OLD: k = min(max(1 - arcs[own] * SCL / 2.4, 0), 1) ** .5; out = out.normalized() * (1 - k) + Vector((0, -1, .35)) * k  # raised neck: belly forward
        up = (out - d * out.dot(d)).normalized(); Z = Vector((0, 0, 1))
        if own == 'Head':
            if drape and not OLD: d = (Matrix.Rotation(-.22, 3, 'Z') @ Vector((0, 1, -.12))).normalized(); up = Z
            elif drape: d = (Matrix.Rotation(-.45, 3, 'Z') @ (d - Z * .2)).normalized(); up = up * .3 + Z * .7
            else: up = up * .4 + Z * .6
            up = (up - d * up.dot(d)).normalized()
        M = Matrix((d.cross(up), d, up)).transposed().to_4x4(); c = o.copy(); S.collection.objects.link(c); c.matrix_world = Matrix.Translation(O + pos) @ M @ Matrix.Scale(SCL, 4) @ Matrix.Translation((0, arcs[own], 0)) @ (o.matrix_world if OLD else Matrix.Identity(4))
scene(0, cat(ctrl), True); scene(11, coil, False)
for o in src: bpy.data.objects.remove(o)
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath('mesh/pose_old.blend' if OLD else 'mesh/pose_test.blend'))
