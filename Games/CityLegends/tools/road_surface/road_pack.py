"""Welded .glb files for road meshes (24 Dec 2026), used by road_surface_split.py and for road_clean.py's cells.

    python road_pack.py <work dir>      <work dir>/npz/*.npz (road_clean.py) -> <work dir>/glb/rclean_<n>.glb
One mesh per (cell, kind), at most MAX_TRIS triangles, named glb.code style (KIND_<cell>s<k>_<box>), files of about 4 MB
(10 MB uploads hung Studio's Assistant). Corners that share place, direction, UV and colour are one vertex: about a third
of the memory of the old meshes, where no triangle shared a corner.
"""
import json, os, struct, sys
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from scipy.spatial import cKDTree

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', 'yangon', 'city'))
from glb import code

SNAP = 0.03
MAX_TRIS = 17000
FILE_BYTES = 4_600_000
FILE_MESHES = 100


def weld(T, C=None, U=None, snap=True):
    """(n, 3, 3) triangles, colours 0-255, UVs -> positions, normals, uvs, colours, indices"""
    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    L = np.linalg.norm(n, axis=1)
    ok = L > 1e-7
    T, n = T[ok], n[ok] / L[ok][:, None]
    P = T.reshape(-1, 3)
    NN = np.repeat(n, 3, 0)
    ax = np.argmax(np.abs(NN), 1)
    box = np.stack([np.where(ax == 0, P[:, 2], P[:, 0]), np.where(ax == 1, P[:, 2], P[:, 1])], 1)   # 1 UV = 1 stud
    uv = box if U is None else U[ok].reshape(-1, 2)
    col = np.full((len(P), 3), 255.0) if C is None else np.asarray(C)[ok].reshape(-1, 3)
    # corners within SNAP of each other become one place (the old slabs' corners miss each other by about 0.01)
    if snap:   # (road_tjoin.py's corners are shared already)
        Q, inv = np.unique(np.round(P * 1000).astype(np.int64), axis=0, return_inverse=True)
        inv = inv.reshape(-1)
        pr = cKDTree(Q / 1000.0).query_pairs(SNAP, output_type='ndarray')
        lab = connected_components(coo_matrix((np.ones(len(pr)), (pr[:, 0], pr[:, 1])), shape=(len(Q), len(Q))), directed=False)[1]
        place = lab[inv]
        cnt = np.bincount(place)
        M = np.stack([np.bincount(place, P[:, k]) / cnt for k in range(3)], 1)[place]
        far = np.abs(M - P).max(1) > 2 * SNAP   # a long chain of close corners: those stay where they are
        M[far] = P[far]
    else:
        M = P.copy()
    key = np.concatenate([np.round(M * 1000), np.round(NN * 4), np.round(uv * (2 if U is None else 40)), np.round(col)], 1).astype(np.int64)
    _, first, inv = np.unique(key, axis=0, return_index=True, return_inverse=True)
    inv = inv.reshape(-1)
    s = np.zeros((len(first), 3))
    np.add.at(s, inv, NN * np.repeat(L[ok], 3)[:, None])
    s /= np.maximum(np.linalg.norm(s, axis=1), 1e-9)[:, None]
    I = inv.reshape(-1, 3)
    good = (I[:, 0] != I[:, 1]) & (I[:, 1] != I[:, 2]) & (I[:, 0] != I[:, 2])
    I = I[good]
    used, I2 = np.unique(I, return_inverse=True)
    first, s = first[used], s[used]
    return M[first], s, uv[first], np.clip(np.round(col[first]), 0, 255).astype(np.uint8), I2.reshape(-1, 3)


def write_glb(path, meshes):
    """meshes: [(name, centre, weld(...))] ; same layout as glb.write_glb (x and z negated, box-centred)"""
    buf, views, accs, ms, nodes = bytearray(), [], [], [], []

    def add(a, target):
        while len(buf) % 4:
            buf.append(0)
        views.append(dict(buffer=0, byteOffset=len(buf), byteLength=a.nbytes, target=target))
        buf.extend(a.tobytes())
        return len(views) - 1
    f = np.array([-1.0, 1.0, -1.0])
    for name, c, (P, NN, uv, col, I) in meshes:
        P = ((P - c) * f).astype('<f4')
        b = len(accs)
        accs.append(dict(bufferView=add(P, 34962), componentType=5126, count=len(P), type='VEC3', min=P.min(0).tolist(), max=P.max(0).tolist()))
        accs.append(dict(bufferView=add((NN * f).astype('<f4'), 34962), componentType=5126, count=len(P), type='VEC3'))
        accs.append(dict(bufferView=add(uv.astype('<f4'), 34962), componentType=5126, count=len(P), type='VEC2'))
        accs.append(dict(bufferView=add(np.concatenate([col, np.full((len(P), 1), 255, np.uint8)], 1), 34962), componentType=5121,
                         normalized=True, count=len(P), type='VEC4'))
        big = len(P) >= 65535
        accs.append(dict(bufferView=add(I.reshape(-1).astype('<u4' if big else '<u2'), 34963), componentType=5125 if big else 5123,
                         count=I.size, type='SCALAR'))
        ms.append(dict(name=name, primitives=[dict(attributes=dict(POSITION=b, NORMAL=b + 1, TEXCOORD_0=b + 2, COLOR_0=b + 3), indices=b + 4, material=0)]))
        nodes.append(dict(name=name, mesh=len(ms) - 1))
    nodes.append(dict(name='YangonRoads', children=list(range(len(nodes)))))
    j = dict(asset=dict(version='2.0', generator='road_pack.py'), scene=0, scenes=[dict(nodes=[len(nodes) - 1])], nodes=nodes, meshes=ms,
             materials=[dict(name='road', pbrMetallicRoughness=dict(baseColorFactor=[1, 1, 1, 1], metallicFactor=0, roughnessFactor=0.9))],
             accessors=accs, bufferViews=views, buffers=[dict(byteLength=len(buf) + (-len(buf)) % 4)])
    js = json.dumps(j, separators=(',', ':')).encode()
    js += b' ' * (-len(js) % 4)
    buf += b'\0' * (-len(buf) % 4)
    with open(path, 'wb') as o:
        o.write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(buf)) + struct.pack('<I4s', len(js), b'JSON') + js +
                struct.pack('<I4s', len(buf), b'BIN\0') + bytes(buf))


def write(work, stem, cells, snap=True):
    """cells: {(kind, cell): [(triangles, colours or None, uvs or None)]}"""
    d = os.path.join(work, 'glb')
    os.makedirs(d, exist_ok=True)
    named, tris, verts = [], 0, 0
    for (kind, cell), parts in sorted(cells.items(), key=lambda kv: (kv[0][1], kv[0][0])):
        T = np.concatenate([t for t, _, _ in parts])
        if not len(T):
            continue
        C = None if all(c is None for _, c, _ in parts) else np.concatenate([np.full((len(t), 3, 3), 255.0) if c is None else c for t, c, _ in parts])
        U = None if all(u is None for _, _, u in parts) else np.concatenate([u for _, _, u in parts])
        for k in range(0, len(T), MAX_TRIS):
            w = weld(T[k:k + MAX_TRIS], None if C is None else C[k:k + MAX_TRIS], None if U is None else U[k:k + MAX_TRIS], snap)
            if not len(w[4]):   # only slivers narrower than SNAP
                continue
            lo, hi = w[0].min(0), w[0].max(0)
            assert (hi - lo).max() <= 2048, (kind, cell, hi - lo)
            named.append((code(kind, '%ss%d' % (cell, k // MAX_TRIS), tuple((lo + hi) / 2), tuple(np.maximum(hi - lo, 0.05))), (lo + hi) / 2, w))
            tris += len(w[4])
            verts += len(w[0])
    files, cur, size = [], [], 0
    for m in named:
        b = len(m[2][0]) * 36 + m[2][4].size * (4 if len(m[2][0]) >= 65535 else 2)
        if cur and (size + b > FILE_BYTES or len(cur) >= FILE_MESHES):
            files.append(cur)
            cur, size = [], 0
        cur.append(m)
        size += b
    if cur:
        files.append(cur)
    for i, f in enumerate(files):
        write_glb(os.path.join(d, '%s_%d.glb' % (stem, i + 1)), f)
    print(stem, 'meshes', len(named), 'files', len(files), 'triangles', tris, 'vertices', verts)
    json.dump([[m[0] for m in f] for f in files], open(os.path.join(work, stem + '_files.json'), 'w'))


if __name__ == '__main__':
    work = sys.argv[1]
    cells = {}
    for f in sorted(os.listdir(os.path.join(work, 'npz'))):
        z = np.load(os.path.join(work, 'npz', f))
        for k in z.files:
            if len(z[k]):
                cells[(k, f[:-4])] = [(z[k], None, None)]
    write(work, 'rclean', cells)
