"""blender -b --factory-startup --python verify.py -- <gun>: the .glb at rest and with its pieces moved: rays from 26 sides count places where the inside of a
face shows (Roblox draws one side) and faces that lie on each other (flicker, closer than .004 studs, same direction). Also <gun>_moved.png."""
import sys, os, json, math
D = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, D); R = os.path.abspath(os.path.join(D, '..', '..', '..'))
import bpy, shots
from mathutils import Vector as V, Matrix
from mathutils.bvhtree import BVHTree
name = sys.argv[-1]; OUT = os.path.join(R, 'build', 'guns28', name); parts = json.load(open(os.path.join(OUT, 'points.json')))['parts']
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
def rays(G, n=170):
    P, F, W = [], [], []
    for o in G:
        b = len(P); P += [o.matrix_world @ v.co for v in o.data.vertices]
        for p in o.data.polygons: F.append(tuple(b + i for i in p.vertices)); W.append(o.name)
    t = BVHTree.FromPolygons(P, F); lo, hi = shots.box(G); c = (lo + hi) / 2; r = (hi - lo).length / 2; inside, flick, hits = {}, {}, 0
    for x, y, z in ((x, y, z) for x in (-1, 0, 1) for y in (-1, 0, 1) for z in (-1, 0, 1) if x or y or z):
        d = V((x + .013, y + .021, z + .017)).normalized(); u = d.orthogonal().normalized(); w = d.cross(u)
        for i in range(n):
            for j in range(n):
                p, nr, k, _ = t.ray_cast(c + d * r * 3 + u * r * (2 * i / n - 1) + w * r * (2 * j / n - 1), -d)
                if p is None: continue
                hits += 1; at = tuple(round(q, 2) for q in p)
                if nr.dot(d) < -.02: inside.setdefault(W[k], []).append(at); continue
                if nr.dot(d) > .5:
                    q, m, h, l = t.ray_cast(p - d * 1e-5, -d)
                    if q is not None and l < .004 and m.dot(nr) > .995 and h != k: flick.setdefault((W[k], W[h]), []).append(at)
    show = lambda S: {k: (len(v), v[::max(1, len(v) // 4)][:4]) for k, v in S.items()}; print('RAYS', hits, 'inside', show(inside), 'flicker', show(flick))
bpy.ops.import_scene.gltf(filepath=os.path.join(OUT, name + '.glb')); G = [o for o in bpy.data.objects if o.type == 'MESH']; print('REST'); rays(G)
for o in G:
    v = parts.get(o.name, {})
    if 'travel' in v: o.location.y -= v['travel']      # to the back
    elif 'Mag' in o.name: o.location.z -= .55
    elif 'turn_deg' in v: p = V((v['pivot'][0], -v['pivot'][2], v['pivot'][1])); X = Matrix.Translation(p) @ Matrix.Rotation(math.radians(-v['turn_deg']), 4, 'X') @ Matrix.Translation(-p); o.matrix_world = X @ o.matrix_world
bpy.context.view_layer.update(); print('MOVED'); rays(G); shots.gpu(bpy.context.scene, 48); shots.sides(G, OUT, name + '_moved', ('side', 'threequarter')); print('JOBDONE')
