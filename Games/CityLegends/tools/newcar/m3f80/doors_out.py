"""blender -b -P doors_out.py -- [check] : swings the four doors (0..65 degrees) against the body, then writes imports/new_cars/bnw_m3_f80_doors.fbx + .json in the form of tools/doors.py"""
import bpy, sys, os, json, math, numpy as np
from mathutils import Vector, Matrix, Quaternion
from mathutils.bvhtree import BVHTree
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE+'/../../..'); sys.path.insert(0, HERE); Z = np.load(ROOT+'/build/new4/bnw_m3_f80/car_parts.npz'); H = json.load(open(ROOT+'/build/new4/bnw_m3_f80/hinges.json')); MAT = json.load(open(HERE+'/mats.json'))
K = sorted({k[:-2] for k in Z.files}); TAG = {1: 'L', 2: 'R', 3: 'L2', 4: 'R2'}
def tree(P): v = P.reshape(-1, 3); return BVHTree.FromPolygons([tuple(q) for q in v.astype(float)], [(3*i, 3*i+1, 3*i+2) for i in range(len(P))], epsilon=0.0)
def tris(sel, skip=()): 
    o = [(k, Z[k+'/p'][Z[k+'/d'] == sel]) for k in K if not any(s in k for s in skip)]; return np.concatenate([p for k, p in o]).astype(float), sum([[k]*len(p) for k, p in o], [])
def mat(t, deg): h, a = Vector(H[t]['hinge']), Vector(H[t]['axis']).normalized(); return np.array(Matrix.Translation(h)@Quaternion(a, math.radians(deg)).to_matrix().to_4x4()@Matrix.Translation(-h))
G = {i: tris(i) for i in range(5)}; swing = []; shut = {i: tree(G[i][0]) for i in G}
for i, t in TAG.items():
    for deg in (0, 2, 5, 10, 20, 30, 45, 55, 60, 65):
        M = mat(t, deg); P = G[i][0]@M[:3, :3].T+M[:3, 3]; T = tree(P); hits = {}
        for j in G:
            if j == i: continue
            for a, b in T.overlap(shut[j]): q = (G[i][1][a], G[j][1][b], TAG.get(j, 'body')); hits.setdefault(q, []).append(P[a].mean(0))
        n = sum(len(v) for v in hits.values()); swing.append([t, deg, n]); print('SWING', t, deg, n, [(k, len(v), np.mean(v, 0).round(2).tolist()) for k, v in sorted(hits.items(), key=lambda x: -len(x[1]))[:4]])
if 'check' in sys.argv: sys.exit()
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene; R = {'doors': {}, 'parts': {}, 'swing': swing}
def mesh(name, k, sel):
    P, N, A = (Z[k+'/'+c][sel] for c in 'pna'); v, ix = np.unique(np.round(P.reshape(-1, 3).astype(float), 5), axis=0, return_inverse=True); f = ix.reshape(-1, 3); g = (f[:, 0] != f[:, 1])&(f[:, 1] != f[:, 2])&(f[:, 0] != f[:, 2]); _, i1 = np.unique(np.sort(f, 1), axis=0, return_index=True); o = np.zeros(len(f), bool); o[i1] = True; g &= o; f, N, A = f[g], N[g], A[g]
    me = bpy.data.meshes.new(name); me.from_pydata(v.tolist(), [], f.tolist()); me.polygons.foreach_set('use_smooth', [True]*len(f)); c = me.color_attributes.new('Shade', 'BYTE_COLOR', 'CORNER'); q = np.repeat(A.reshape(-1, 1), 4, 1); q[:, 3] = 1; c.data.foreach_set('color', q.reshape(-1)); me.use_auto_smooth = True; me.normals_split_custom_set(N.reshape(-1, 3).tolist())
    mt = bpy.data.materials.get(k) or bpy.data.materials.new(k); mt.diffuse_color = [(x/255)**2.2 for x in next(x for w, x in MAT.items() if k.startswith(w))[:3]]+[1]; me.materials.append(mt); sc.collection.objects.link(bpy.data.objects.new(name, me)); w = P.reshape(-1, 3); return [w.min(0).tolist(), w.max(0).tolist()], len(f)
for i, t in TAG.items(): R['doors'][t] = {**H[t], 'open': 65 if '2' in t else 55, 'parts': {}}
for k in K:
    d = Z[k+'/d']; 
    if not (d > 0).any(): continue
    w = Z[k+'/p'].reshape(-1, 3); before = [w.min(0).tolist(), w.max(0).tolist()]; R['parts'][k] = {'before': before, 'after': None, 'faces': 0}
    if (d == 0).any(): b, n = mesh(k, k, d == 0); R['parts'][k] = {'before': before, 'after': b, 'faces': n}
    for i, t in TAG.items():
        if (d == i).any(): m = 'D%s__%s' % (t, k); b, n = mesh(m, k, d == i); R['doors'][t]['parts'][m] = {'part': k, 'after': b, 'faces': n}
out = ROOT+'/imports/new_cars/bnw_m3_f80_doors.fbx'; os.makedirs(os.path.dirname(out), exist_ok=True); kw = dict(filepath=out, use_selection=False, object_types={'MESH'}, axis_forward='-Z', axis_up='Y', mesh_smooth_type='FACE', path_mode='STRIP')
bpy.ops.export_scene.fbx(**kw); bpy.ops.wm.read_factory_settings(use_empty=True); bpy.ops.import_scene.fbx(filepath=out, axis_forward='-Z', axis_up='Y'); bpy.ops.export_scene.fbx(**kw); json.dump(R, open(out+'.json', 'w'), indent=0); print('DOORS wrote', out, len(bpy.data.objects))
