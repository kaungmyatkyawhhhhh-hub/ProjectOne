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
UTMAX = float(os.environ.get('UTMAX', 1))  # (17 Dec: .608 and .52 tried for the waist skin; no effect, off)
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
    # (17 Dec, owner: "the skin is showing" between the tank top and the shorts) our waist faces snapped to the stock torsos'
    # WAIST caps (UpperTorso bottom, LowerTorso top): template squares no shirt / pants paints, so skin showed in teeth.
    # Those two caps are never picked: the waist faces take the front / side / back panels (the clothes) instead.
    fn = sm.face_normals; ok = np.ones(len(SF), bool)
    for i in np.unique(isl):
        ny = fn[isl == i][:, 1].mean()
        if (name == 'UpperTorso' and ny < -.9) or (name == 'LowerTorso' and ny > .9): ok[isl == i] = False
    # (17 Dec, owner: black bits of the shorts in the knee crease) the stock UpperLeg's bottom-end faces sit inside a side island:
    # face-level exclusion of every joint-end face (normal straight down / up) so the knee faces take the leg's side panels
    if 'UpperLeg' in name or 'UpperArm' in name or name == 'UpperTorso': ok &= fn[:, 1] > -.9
    if 'LowerLeg' in name or 'LowerArm' in name or name == 'LowerTorso': ok &= fn[:, 1] < .9
    # (17 Dec, debug template on the display figure) the band of skin above the shorts = LowerTorso faces on its BOTTOM (crotch)
    # square, which the shorts leave empty: the LowerTorso never takes either end square
    if name == 'LowerTorso': ok &= np.abs(fn[:, 1]) < .9
    okidx = np.where(ok)[0]
    _, _, fid2 = trimesh.proximity.closest_point(trimesh.Trimesh(SV, SF[okidx], process=False), Vn[F].mean(1))
    fid = okidx[fid2]
    # (17 Dec, owner: black bits of the shorts in the knee crease) the shorts paint a black band over the TOP rows of the leg
    # area (stock UpperLeg v < ~.41); the back-of-leg island (1) runs sideways, so knee faces there landed in the band.
    # Knee zone = bottom 18% of our UpperLeg: main island (0) only, and v kept in its bare bottom rows (>= .42)
    knee = np.zeros(len(F), bool)
    if 'UpperLeg' in name:
        cy = Vn[F].mean(1)[:, 1]; knee = cy < slo[1] + .18 * (shi[1] - slo[1])
        ok0 = np.where(ok & (isl == 0))[0]
        _, _, f3 = trimesh.proximity.closest_point(trimesh.Trimesh(SV, SF[ok0], process=False), Vn[F[knee]].mean(1))
        fid[knee] = ok0[f3]
    kneev = set(F[knee].ravel().tolist())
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
        # (17 Dec, skin at the waist) faces past the stock box clamp onto the template's UpperTorso/LowerTorso border row,
        # which a tank top leaves bare: keep the torso UVs a few pixels inside their band (template v: UT .273-.626, LT .626-.741)
        if name == 'UpperTorso': uv[:, 1] = np.minimum(uv[:, 1], UTMAX)
        if kneev and i == 0:
            kv = np.array([v in kneev for v in vids]); uv[kv, 1] = np.maximum(uv[kv, 1], .42)
        for vid, u in zip(vids, uv):
            cache[(vid, i)] = len(out_v); out_v.append(V[vid]); out_uv.append(u)
        for fsi in fs: out_f.append([cache[(v, i)] for v in F[fsi]])
    with open(os.path.join(D, name + '_tpl.obj'), 'w') as o:
        for v in out_v: o.write('v %.5f %.5f %.5f\n' % tuple(v))
        for u in out_uv: o.write('vt %.5f %.5f\n' % (u[0], 1 - u[1]))
        for t in out_f: o.write('f %d/%d %d/%d %d/%d\n' % (t[0] + 1, t[0] + 1, t[1] + 1, t[1] + 1, t[2] + 1, t[2] + 1))
    print(name, 'islands', len(np.unique(fi)), 'verts', len(V), '->', len(out_v))
