# python reuv.py STAGEDIR : each <Part>_lo.obj gets the stock R15 Blocky part's classic-clothing UVs (r15stock/<Part>.mesh, v2.00)
# -> <Part>_tpl.obj. Our part is fitted into the stock part's box, every face takes the UV island of the stock face nearest its
# centre, and its corners are projected onto that island only (no faces stretched across a seam).
import sys, os, struct, numpy as np, trimesh
from scipy.sparse.csgraph import connected_components
from scipy.sparse import coo_matrix
R = os.path.dirname(os.path.abspath(__file__))
def read_mesh(p):
    b = open(p, 'rb').read(); i = b.index(b'\n') + 1
    hs, vs, fs, nv, nf = struct.unpack_from('<HBBII', b, i); i += hs
    V = np.zeros((nv, 3)); UV = np.zeros((nv, 2))
    for k in range(nv):
        x = struct.unpack_from('<9f', b, i); V[k] = x[0:3]; UV[k] = x[6:8]; i += vs
    F = np.array(struct.unpack_from('<%dI' % (nf * 3), b, i)).reshape(nf, 3)
    return V, UV, F
def islands(F, UV):
    # faces sharing an edge whose UVs match on both corners = same island
    key = {}
    rows, cols = [], []
    for f, tri in enumerate(F):
        for a, b in ((0, 1), (1, 2), (2, 0)):
            va, vb = tri[a], tri[b]
            k = tuple(sorted([(round(UV[va][0], 4), round(UV[va][1], 4)), (round(UV[vb][0], 4), round(UV[vb][1], 4))]))
            if k in key: rows.append(f); cols.append(key[k])
            else: key[k] = f
    n = len(F); g = coo_matrix((np.ones(len(rows)), (rows, cols)), shape=(n, n))
    return connected_components(g, directed=False)[1]
def bary(p, a, b, c):
    v0, v1, v2 = b - a, c - a, p - a
    d00, d01, d11, d20, d21 = (v0 * v0).sum(-1), (v0 * v1).sum(-1), (v1 * v1).sum(-1), (v2 * v0).sum(-1), (v2 * v1).sum(-1)
    den = d00 * d11 - d01 * d01; v = (d11 * d20 - d01 * d21) / den; w = (d00 * d21 - d01 * d20) / den
    return np.stack([1 - v - w, v, w], -1)
D = sys.argv[1]
SPLITS = 2
MINLEN = float(os.environ.get('MINLEN', .25))
for f in sorted(os.listdir(D)):
    if not f.endswith('_lo.obj'): continue
    name = f[:-7]; sp = os.path.join(R, 'r15stock', name + '.mesh')
    if not os.path.exists(sp): continue
    SV, SUV, SF = read_mesh(sp); isl = islands(SF, SUV)
    sm = trimesh.Trimesh(SV, SF, process=False)
    m = trimesh.load(os.path.join(D, f), process=False)
    V, F = m.vertices.copy(), m.faces
    lo, hi = V.min(0), V.max(0); slo, shi = SV.min(0), SV.max(0)
    Vn = (V - (lo + hi) / 2) / (hi - lo) * (shi - slo) + (slo + shi) / 2   # our part inside the stock part's box
    # (17 Dec, owner: "the clothes look buggy": saw-tooth hems) each face takes ONE stock panel, so a panel border ran along
    # our long decimated triangles and the shirt/shorts edge zig-zagged. Faces whose corners fall on different panels are
    # split in 4 (twice): the border then follows small triangles and reads straight. Midpoints are shared between faces.
    for _ in range(SPLITS):
        _, _, vf = trimesh.proximity.closest_point(sm, Vn); vi = isl[vf]
        mixed = (vi[F[:, 0]] != vi[F[:, 1]]) | (vi[F[:, 1]] != vi[F[:, 2]])
        Va = np.asarray(V); L = np.max([np.linalg.norm(Va[F[:, a]] - Va[F[:, b]], axis=1) for a, b in ((0, 1), (1, 2), (2, 0))], 0)
        mixed &= L > MINLEN   # (tri budget) short border faces leave teeth too small to see
        if not mixed.any(): break
        V, Vn = list(V), list(Vn); mid = {}
        def m(a, b):
            k = (min(a, b), max(a, b))
            if k not in mid: mid[k] = len(V); V.append((V[a] + V[b]) / 2); Vn.append((Vn[a] + Vn[b]) / 2)
            return mid[k]
        NF = []
        for t, mx in zip(F, mixed):
            a, b, c = t
            if not mx: NF.append(t); continue
            ab, bc, ca = m(a, b), m(b, c), m(c, a)
            NF += [[a, ab, ca], [ab, b, bc], [ca, bc, c], [ab, bc, ca]]
        V, Vn, F = np.array(V), np.array(Vn), np.array(NF)
    _, _, fid = trimesh.proximity.closest_point(sm, Vn[F].mean(1))
    fi = isl[fid]
    out_v, out_uv, out_f, cache = [], [], [], {}
    sub = {i: trimesh.Trimesh(SV, SF[isl == i], process=False) for i in np.unique(fi)}
    subidx = {i: np.where(isl == i)[0] for i in np.unique(fi)}
    for i in np.unique(fi):
        fs = np.where(fi == i)[0]; vids = np.unique(F[fs])
        cp, _, tid = trimesh.proximity.closest_point(sub[i], Vn[vids])
        tri = SF[subidx[i][tid]]
        w = bary(cp, SV[tri[:, 0]], SV[tri[:, 1]], SV[tri[:, 2]])
        uv = (w[:, :, None] * SUV[tri]).sum(1)
        for vid, u in zip(vids, uv):
            cache[(vid, i)] = len(out_v); out_v.append(V[vid]); out_uv.append(u)
        for fsi in fs: out_f.append([cache[(v, i)] for v in F[fsi]])
    with open(os.path.join(D, name + '_tpl.obj'), 'w') as o:
        for v in out_v: o.write('v %.5f %.5f %.5f\n' % tuple(v))
        for u in out_uv: o.write('vt %.5f %.5f\n' % (u[0], 1 - u[1]))
        for t in out_f: o.write('f %d/%d %d/%d %d/%d\n' % (t[0] + 1, t[0] + 1, t[1] + 1, t[1] + 1, t[2] + 1, t[2] + 1))
    print(name, 'islands', len(np.unique(fi)), 'verts', len(V), '->', len(out_v))
