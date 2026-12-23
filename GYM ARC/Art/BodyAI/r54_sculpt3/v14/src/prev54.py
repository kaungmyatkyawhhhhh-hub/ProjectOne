# grey preview of the dense sculpt, assembled: blender -b -P prev54.py -- out.png "yaw[:elev[:x,z,width]];..."
import bpy, sys, os, math, numpy as np; from mathutils import Vector, Matrix
H = os.path.dirname(os.path.abspath(__file__)); a = sys.argv[sys.argv.index('--') + 1:]; sys.path.insert(0, H); import rig30, json
D = np.load(f'{H}/dense.npz'); BL = json.load(open(f'{H}/blocks.json'))['25']; U = 5.3; bpy.ops.wm.read_factory_settings(use_empty=True); G = 25; J = {k: v[1] for k, v in rig30.J.items()}
R = bpy.data.objects.new('r', None); bpy.context.collection.objects.link(R)
def add(n, V, F, sm=True):
    me = bpy.data.meshes.new(n); V = np.asarray(V, np.float32); F = np.asarray(F, np.int32); me.vertices.add(len(V)); me.vertices.foreach_set('co', V.ravel()); me.loops.add(F.size); me.loops.foreach_set('vertex_index', F.ravel()); me.polygons.add(len(F)); me.polygons.foreach_set('loop_start', np.arange(0, F.size, F.shape[1])); me.update(); me.validate()
    me.polygons.foreach_set('use_smooth', [sm] * len(F)); o = bpy.data.objects.new(n, me); bpy.context.collection.objects.link(o); o.parent = R; return o
def smooth(sec, M=40):
    P = [sec[0]] + sec + [sec[-1]]; S = []
    for i in range(1, len(P) - 2):
        for t in (0, .33, .67): S.append([.5 * (2 * P[i][k] + (P[i + 1][k] - P[i - 1][k]) * t + (2 * P[i - 1][k] - 5 * P[i][k] + 4 * P[i + 1][k] - P[i + 2][k]) * t * t + (3 * P[i][k] - P[i - 1][k] - 3 * P[i + 1][k] + P[i + 2][k]) * t ** 3) for k in range(6)])
    S.append(sec[-1]); V = []
    for z, cx, cf, rx, rf, p in S:
        for i in range(M): t = 2 * math.pi * i / M; c, s = math.cos(t), math.sin(t); r = (abs(c) ** p + abs(s) ** p) ** (-1 / p); V.append((cx + c * r * rx, -(cf + s * r * rf), z))
    return V, [(j * M + i, j * M + (i + 1) % M, (j + 1) * M + (i + 1) % M, (j + 1) * M + i) for j in range(len(S) - 1) for i in range(M)]
for n in ('UpperTorso', 'UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg'):
    v, f = D[n + '_v'] / U, D[n + '_f']; 
    for g in ((1,) if n == 'UpperTorso' else (1, -1)): add(n, np.c_[g * v[:, 0], -v[:, 2], v[:, 1]], f if g > 0 else f[:, ::-1])
add('Hips', *smooth(BL['Hips'])); hw, hh = BL['Head']; add('Head', *smooth([[y_ - .075, *r_] for y_, *r_ in [[.985, 0, .0, hw * .55, hw * .55, 3.5], [1.0, 0, 0, hw * .85, hw * .85, 4], [1.03, 0, 0, hw, hw, 4], [1.0 + hh - .03, 0, 0, hw, hw, 4], [1.0 + hh, 0, 0, hw * .85, hw * .85, 4]]]))
for g in (1, -1):
    for n, k, j in (('Hand', rig30.hs(G) / 4.264, 'wr'), ('Foot', rig30.fs(G) / 4.264, 'ank')):
        VV, FF = rig30.standin('Right' + n); s, q = rig30.STOCK[n]; e = BL['UpperArm'][-1] if n == 'Hand' else BL['LowerLeg'][-1]; add(n, [(g * (e[1] + (x * s[0] - q[0]) * k), -(e[2] + (-z * s[2] + q[2]) * k), J[j] + (y * s[1] - q[1]) * k) for x, y, z in VV], [w for w in FF if len(w) == 4])
sc = bpy.context.scene; cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; cam.data.type = 'ORTHO'; sc.render.engine = 'BLENDER_WORKBENCH'; S = sc.display.shading; S.light = 'STUDIO'; S.color_type = 'SINGLE'; S.single_color = (.66, .66, .66); S.background_type = 'VIEWPORT'; S.background_color = (.93, .93, .93); S.show_backface_culling = False; sc.view_settings.view_transform = 'Standard'; sc.display.render_aa = '8'; sc.render.resolution_x = sc.render.resolution_y = 900
for i, w in enumerate(a[1].split(';')):
    p = w.split(':'); R.rotation_euler = (0, 0, math.radians(float(p[0]))); e = math.radians(float(p[1]) if len(p) > 1 else 0); x, z, wd = [float(q) for q in p[2].split(',')] if len(p) > 2 else (0, .64, 1.45); d = Vector((0, math.cos(e), -math.sin(e))); cam.data.ortho_scale = wd; cam.location = Vector((x, 0, z)) - d * 6; cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler(); sc.render.filepath = f'{a[0]}_{i}.png'; bpy.ops.render.render(write_still=True)
