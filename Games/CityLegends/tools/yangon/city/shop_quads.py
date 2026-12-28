"""shop_quads.py (28 Dec 2026): the 8 open-shop pictures as 8 one-quad meshes (SHO_shop1..8), each its own cell of one 4 x 2 atlas.
-> imports/sync/shops/shop_quads.glb. Placed as templates in ReplicatedStorage.YgnKit.Templates (attributes S, C), used by YangonKitData."""
import json, struct, os
import numpy as np
buf = b''; views = []; acc = []; meshes = []; nodes = []
def add(a, ctype, typ, target):
    global buf
    while len(buf) % 4: buf += b'\0'
    views.append(dict(buffer=0, byteOffset=len(buf), byteLength=a.nbytes, target=target)); buf += a.tobytes()
    d = dict(bufferView=len(views) - 1, componentType=ctype, count=len(a) if typ != 'SCALAR' else a.size, type=typ)
    if typ == 'VEC3': d['min'] = a.min(0).tolist(); d['max'] = a.max(0).tolist()
    acc.append(d); return len(acc) - 1
for i in range(8):
    c, r = i % 4, i // 4; e = .004
    u0, u1, v0, v1 = c / 4 + e, (c + 1) / 4 - e, r / 2 + e, (r + 1) / 2 - e
    # (the import turns a glb half round, so it is made facing -Z, x mirrored)
    P = np.array([(1.5, -1.5, 0), (-1.5, -1.5, 0), (-1.5, 1.5, 0), (1.5, 1.5, 0)], 'f4')
    N = np.array([(0, 0, -1)] * 4, 'f4'); T = np.array([(u0, v1), (u1, v1), (u1, v0), (u0, v0)], 'f4'); I = np.array([0, 1, 2, 0, 2, 3], 'u2')
    meshes.append(dict(name='SHO_shop%d' % (i + 1), primitives=[dict(attributes=dict(POSITION=add(P, 5126, 'VEC3', 34962), NORMAL=add(N, 5126, 'VEC3', 34962), TEXCOORD_0=add(T, 5126, 'VEC2', 34962)), indices=add(I, 5123, 'SCALAR', 34963), material=0)]))
    nodes.append(dict(mesh=i, name='SHO_shop%d' % (i + 1), translation=[i * 5, 0, 0]))
while len(buf) % 4: buf += b'\0'
j = json.dumps(dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=list(range(8)))], nodes=nodes, meshes=meshes, materials=[dict(name='shop', pbrMetallicRoughness=dict(metallicFactor=0, roughnessFactor=.9))], accessors=acc, bufferViews=views, buffers=[dict(byteLength=len(buf))])).encode()
j += b' ' * (-len(j) % 4)
out = 'imports/sync/shops/shop_quads.glb'
open(out, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(j) + len(buf)) + struct.pack('<I4s', len(j), b'JSON') + j + struct.pack('<I4s', len(buf), b'BIN\0') + buf)
print(os.path.abspath(out))
