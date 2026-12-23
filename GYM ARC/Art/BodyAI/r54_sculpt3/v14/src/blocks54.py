# r54 step 1 (coordinator's brief, section 5): plain grey blocks that fix how thick every part is, before any muscle.
# blender -b -P blocks54.py -- <out dir> <stage> <job,job..>   jobs: f34 = the six views, sil = black outlines, close = close-ups, pose = Mammoth's pose + camera
# Units: share of sole-to-neck (H = 1). One section = height, centre x, centre front, half width, half depth, squareness.
import bpy, sys, os, math, json
from mathutils import Vector, Matrix
H = os.path.dirname(os.path.abspath(__file__)); a = sys.argv[sys.argv.index('--') + 1:]; OUT, G, JOBS = a[0], int(a[1]), a[2].split(',')
sys.path.insert(0, H); import rig30
v = lambda k: rig30.J[k][0] + (rig30.J[k][1] - rig30.J[k][0]) * G / 25
BL = json.load(open(f'{H}/blocks.json'))[str(G)]
hs, fs = rig30.hs(G) / 4.264, rig30.fs(G) / 4.264; JT = {k: v(k) for k in ('hip', 'knee', 'ank', 'wa', 'sh', 'el', 'wr')}
bpy.ops.wm.read_factory_settings(use_empty=True); M = 32
def loft(name, secs, flip):
    V, F = [], []
    S = []      # smooth in-between rings (Catmull-Rom), so the outline curves
    P = [secs[0]] + secs + [secs[-1]]
    for i in range(1, len(P) - 2):
        for t in (0, .25, .5, .75): S.append([.5 * (2 * P[i][k] + (P[i + 1][k] - P[i - 1][k]) * t + (2 * P[i - 1][k] - 5 * P[i][k] + 4 * P[i + 1][k] - P[i + 2][k]) * t * t + (3 * P[i][k] - P[i - 1][k] - 3 * P[i + 1][k] + P[i + 2][k]) * t ** 3) for k in range(6)])
    S.append(secs[-1])
    for z, cx, cf, rx, rf, p in S:
        for i in range(M): t = 2 * math.pi * i / M; c, s = math.cos(t), math.sin(t); r = (abs(c) ** p + abs(s) ** p) ** (-1 / p); V.append((flip * (cx + c * r * rx), -(cf + s * r * rf), z))
    n = len(S); F = [(j * M + i, j * M + (i + 1) % M, (j + 1) * M + (i + 1) % M, (j + 1) * M + i) for j in range(n - 1) for i in range(M)] + [tuple(range(M)), tuple(range((n - 1) * M, n * M))]
    return mesh(name, V, F)
def mesh(name, V, F):
    me = bpy.data.meshes.new(name); me.from_pydata(V, [], F); me.update(); import bmesh; b = bmesh.new(); b.from_mesh(me); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.to_mesh(me); b.free()
    for w in me.polygons: w.use_smooth = len(w.vertices) == 4
    o = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(o); return o
O = {}
O['Torso'] = loft('Torso', BL['Torso'], 1); O['Hips'] = loft('Hips', BL['Hips'], 1)
hw, hh = BL['Head']; O['Head'] = loft('Head', [[.985, 0, .0, hw * .55, hw * .55, 3.5], [1.0, 0, 0, hw * .85, hw * .85, 4], [1.03, 0, 0, hw, hw, 4], [1.0 + hh - .03, 0, 0, hw, hw, 4], [1.0 + hh, 0, 0, hw * .85, hw * .85, 4]], 1)
piv = {}
for sd, g in (('R', 1), ('L', -1)):
    for n in ('UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg'): O[sd + n] = loft(sd + n, BL[n], g)
    for n, k, j, m in (('Hand', hs, 'Wrist', 'wr'), ('Foot', fs, 'Ankle', 'ank')):
        VV, FF = rig30.standin('Right' + n); s, q = rig30.STOCK[n]; e = BL['UpperArm'][-1] if n == 'Hand' else BL['LowerLeg'][-1]; c = (e[1], e[2])      # the joint itself
        O[sd + n] = mesh(sd + n, [(g * (c[0] + (x * s[0] - q[0]) * k), -(c[1] + (-z * s[2] + q[2]) * k), JT[m] + (y * s[1] - q[1]) * k) for x, y, z in VV], FF)
    ua, ul = BL['UpperArm'], BL['UpperLeg']; piv[sd] = dict(sh=Vector((g * (ua[0][1] - .03), -ua[0][2], JT['sh'])), el=Vector((g * ua[-1][1], -ua[-1][2], JT['el'])), hip=Vector((g * ul[0][1], 0, JT['hip'])), knee=Vector((g * ul[-1][1], -ul[-1][2], JT['knee'])))
json.dump({k: dict(w=max(q.co.x for q in o.data.vertices) - min(q.co.x for q in o.data.vertices), dep=max(q.co.y for q in o.data.vertices) - min(q.co.y for q in o.data.vertices)) for k, o in O.items() if k[0] != 'L' or k[:2] in ('Lo',)}, open(f'{OUT}/measured_{G}.json', 'w'), indent=1)
R = bpy.data.objects.new('root', None); bpy.context.collection.objects.link(R)
for o in O.values(): o.parent = R
sc = bpy.context.scene; cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); sc.collection.objects.link(cam); sc.camera = cam; sc.render.engine = 'BLENDER_WORKBENCH'; D = sc.display.shading; D.light = 'STUDIO'; D.color_type = 'SINGLE'; D.single_color = (.62, .62, .62); D.background_type = 'VIEWPORT'; D.background_color = (.93, .93, .93); D.show_cavity = False; sc.view_settings.view_transform = 'Standard'; sc.display.render_aa = '8'
def shot(name, yaw, w, at, res=(1100, 1100), elev=0, persp=None):
    R.rotation_euler = (0, 0, math.radians(yaw)); e = math.radians(elev); at = Vector(at)
    if persp: cam.data.type = 'PERSP'; cam.data.sensor_fit = 'VERTICAL'; cam.data.angle = math.radians(persp[0]); cam.location = Vector(persp[1]); d = at - cam.location
    else: cam.data.type = 'ORTHO'; cam.data.ortho_scale = w; d = Vector((0, math.cos(e), -math.sin(e))); cam.location = at - d * 6
    cam.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler(); sc.render.resolution_x, sc.render.resolution_y = res; sc.render.filepath = f'{OUT}/{name}.png'; bpy.ops.render.render(write_still=True)
VIEWS = (('front', 0, 0), ('34', 28, 0), ('side', 90, 0), ('back34', 150, 0), ('back', 180, 0), ('above', 20, 55))
if 'six' in JOBS:
    for n, y, e in VIEWS: shot(f's{G}_{n}', y, 1.55, (0, 0, .64), elev=e)
if 'sil' in JOBS:
    D.light = 'FLAT'; D.single_color = (0, 0, 0)
    for n, y in (('front', 0), ('side', 90), ('back', 180)): shot(f's{G}_{n}_black', y, 1.55, (0, 0, .64))
    D.light = 'STUDIO'; D.single_color = (.62, .62, .62)
if 'close' in JOBS:
    P = BL; ax = P['UpperArm'][2][1]; lx = P['UpperLeg'][1][1]
    for n, y, x, z, w in (('shoulder_front', 20, ax, .86, .46), ('shoulder_back', 200, ax, .86, .46), ('elbow', 30, P['LowerArm'][0][1], JT['el'], .36), ('wrist_hand', 30, P['LowerArm'][-1][1], JT['wr'] - .04, .36), ('knee', 25, lx, JT['knee'], .40), ('ankle_foot', 25, lx, JT['ank'] + .05, .38)):
        c = Matrix.Rotation(math.radians(y), 3, 'Z') @ Vector((-x, 0, z)); shot(f's{G}_close_{n}', y, w, c)      # the body's right side
if 'pose' in JOBS:      # arms out and bent, one leg forward, camera close at chest height: how Mammoth stands in the 273.0 s and 276.0 s frames
    def turn(sd, names, p, m):
        for n in names: o = O[sd + n]; o.matrix_basis = Matrix.Translation(p) @ m @ Matrix.Translation(-p) @ o.matrix_basis
    for sd, g in (('R', 1), ('L', -1)):
        turn(sd, ('LowerArm', 'Hand'), piv[sd]['el'], Matrix.Rotation(math.radians(g * 12), 4, 'Z') @ Matrix.Rotation(math.radians(-42), 4, 'X')); turn(sd, ('UpperArm', 'LowerArm', 'Hand'), piv[sd]['sh'], Matrix.Rotation(math.radians(-g * 20), 4, 'Y') @ Matrix.Rotation(math.radians(-8), 4, 'X'))
    turn('R', ('UpperLeg', 'LowerLeg', 'Foot'), piv['R']['hip'], Matrix.Rotation(math.radians(-32), 4, 'X')); turn('R', ('LowerLeg', 'Foot'), Matrix.Translation(piv['R']['hip']) @ Matrix.Rotation(math.radians(-32), 4, 'X') @ Matrix.Translation(-piv['R']['hip']) @ piv['R']['knee'], Matrix.Rotation(math.radians(50), 4, 'X'))
    shot(f's{G}_pose_mammoth273', 0, 0, (0, -.19, .80), (1111, 1000), persp=(70, (0, -1.12, 1.02))); shot(f's{G}_pose_mammoth276', 0, 0, (0, -.19, .70), (885, 1000), persp=(70, (0, -1.42, 1.22)))
if 'meas' in JOBS:      # after 'pose': screen width of each part as a share of the chest's screen width, at both Mammoth cameras
    from bpy_extras.object_utils import world_to_camera_view as wv
    def scr(o, zr=None):
        P = [o.matrix_world @ q.co for q in o.data.vertices]; P = [p for p in P if zr is None or zr[0] < p.z < zr[1]]; x = [wv(sc, cam, p).x * sc.render.resolution_x for p in P]; return min(x), max(x)
    R.rotation_euler = (0, 0, 0)
    for nm, res, loc, at in (('273', (1111, 1000), (0, -1.12, 1.02), (0, -.19, .80)), ('276', (885, 1000), (0, -1.42, 1.22), (0, -.19, .70))):
        cam.data.type = 'PERSP'; cam.data.sensor_fit = 'VERTICAL'; cam.data.angle = math.radians(70); cam.location = loc; cam.rotation_euler = (Vector(at) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler(); sc.render.resolution_x, sc.render.resolution_y = res; bpy.context.view_layer.update()
        w = lambda e: e[1] - e[0]; c = w(scr(O['Torso'], (.85, .97))); th = [scr(O[s + 'UpperLeg']) for s in 'RL']; ar = [scr(O[s + 'UpperArm']) for s in 'RL']
        print('MEAS', G, nm, 'waist %.2f' % (w(scr(O['Torso'], (.62, .72))) / c), 'forearm %.2f' % (w(scr(O['LLowerArm'])) / c), 'upper arm %.2f' % (w(ar[0]) / c), 'both thighs %.2f' % ((max(t[1] for t in th) - min(t[0] for t in th)) / c), 'shoulder span %.2f' % ((max(t[1] for t in ar) - min(t[0] for t in ar)) / c))
