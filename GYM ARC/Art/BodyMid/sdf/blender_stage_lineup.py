# Run inside Blender (exec): BASE, STAGES must be set. Loads sdf/stages/gsXX_{body,briefs}.obj + colour + pieces json
# into collection "Stages" side by side (x step), with head/hands/feet made from SDF_head/hand/foot scaled to json.
import bpy, numpy as np, os, json
from mathutils import Vector
D = os.path.join(BASE, 'sdf', 'stages')
sc = bpy.data.scenes['GYMARC_Body']
col = bpy.data.collections.get('Stages') or bpy.data.collections.new('Stages')
if col.name not in sc.collection.children: sc.collection.children.link(col)
for o in list(col.objects): bpy.data.objects.remove(o)


def load(path, name, dx):
    V, Fc = [], []
    for ln in open(path):
        if ln[0] == 'v': V.append(tuple(map(float, ln.split()[1:])))
        elif ln[0] == 'f': Fc.append(tuple(int(t) - 1 for t in ln.split()[1:]))
    me = bpy.data.meshes.new(name); me.from_pydata(V, [], Fc); me.update(); me.shade_smooth()
    ob = bpy.data.objects.new(name, me); col.objects.link(ob); ob.location.x = dx
    return ob


def piece(src, name, centre, size, dx, mirror=False):
    s = bpy.data.objects[src]; co = np.array([s.matrix_world @ v.co for v in s.data.vertices])
    lo, hi = co.min(0), co.max(0); k = np.array(size) / (hi - lo)
    nv = (co - (lo + hi) / 2) * k + np.array(centre)
    if mirror: nv[:, 0] *= -1
    me = bpy.data.meshes.new(name)
    faces = [tuple(p.vertices) for p in s.data.polygons]
    if mirror: faces = [f[::-1] for f in faces]
    me.from_pydata(nv.tolist(), [], faces); me.update(); me.shade_smooth()
    ob = bpy.data.objects.new(name, me); col.objects.link(ob); ob.location.x = dx
    ob.data.materials.append(bpy.data.materials['GA_Skin'])
    return ob


x = 0.0
for gs in STAGES:
    tag = f'gs{gs:02d}'; info = json.load(open(os.path.join(D, tag + '.json')))
    b = load(os.path.join(D, tag + '_body.obj'), tag + '_body', x)
    c = np.load(os.path.join(D, tag + '_color.npy'))
    at = b.data.color_attributes.new('Paint', 'FLOAT_COLOR', 'POINT')
    at.data.foreach_set('color', np.hstack([c, np.ones((len(c), 1), np.float32)]).ravel())
    b.data.materials.append(bpy.data.materials['GA_SkinPaint'])
    br = load(os.path.join(D, tag + '_briefs.obj'), tag + '_briefs', x); br.data.materials.append(bpy.data.materials['GA_Shorts'])
    P = info['pieces']
    piece('SDF_head', tag + '_head', *P['head'], x)
    for m, side in ((False, 'L'), (True, 'R')):
        piece('SDF_hand_L', f'{tag}_hand{side}', *P['hand'], x, m)
        piece('SDF_foot_L', f'{tag}_foot{side}', *P['foot'], x, m)
    x += 2 * P['hand'][0][0] + P['hand'][1][0] + 1.0
print('lineup width', x)
