"""GYM ARC body re-UV, waist (8 Dec 2026): MuscleData SnatchedLowerTorso (117 verts, "snatched" kind: one UV per
vertex, drawn as-is, no seam rule) + BodyStages BS_Waist_Waist_*. U = arc length round an ellipse (seam at the back
centre, as the torso), V = height (top = 0). Live: seam-crossing vertices are duplicated (verts / start / normals / uv
copied, tris re-pointed). Atlas T, rect below the torso.
Output: out/cyl/waist/SnatchedLowerTorso.json (same keys as the export), stage OBJs, LIVE__Waist.obj.
"""
import os, json, glob
import numpy as np
import remap, cyl_unwrap as cu
from torso import u_ellipse

RECT = (0.01, 0.82, 0.99, 0.99)
OD = os.path.join(cu.OUTC, "waist")

def uv_of(Q, c, a, b, y0, y1):
    return u_ellipse(Q, c, a, b), (y1 - Q[:, 1]) / (y1 - y0)

def main():
    os.makedirs(OD, exist_ok=True)
    d = json.load(open(os.path.join(remap.EXP, "MD__SnatchedLowerTorso.json")))
    V = np.array(d["verts"]).reshape(-1, 3); S = np.array(d["start"]).reshape(-1, 3); Nn = np.array(d["normals"]).reshape(-1, 3)
    T = np.array(d["tris"], int).reshape(-1, 3)
    Q = S                                                    # 'start' = the shape the mesh is built at
    c = (Q.min(0) + Q.max(0)) / 2; a, b = np.ptp(Q[:, 0]) / 2, np.ptp(Q[:, 2]) / 2; y0, y1 = Q[:, 1].min(), Q[:, 1].max()
    u, v = uv_of(Q, c, a, b, y0, y1)
    Uc, cross = cu.fix_seam_faces(u[T])
    # duplicate the vertices that need +1 in a crossing face
    need = {}
    for i in np.where(cross)[0]:
        for k in range(3):
            if Uc[i, k] >= 1.0: need.setdefault(int(T[i, k]), None)
    n0 = len(V)
    for j, vi in enumerate(sorted(need)): need[vi] = n0 + j
    dup = np.array(sorted(need), int)
    V2, S2, N2 = np.vstack([V, V[dup]]), np.vstack([S, S[dup]]), np.vstack([Nn, Nn[dup]])
    u2 = np.r_[u, u[dup] + 1.0]; v2 = np.r_[v, v[dup]]
    T2 = T.copy()
    for i in np.where(cross)[0]:
        for k in range(3):
            if Uc[i, k] >= 1.0: T2[i, k] = need[int(T[i, k])]
    pu, pv = cu.to_rect(u2, v2, RECT)
    r = lambda x: [round(float(t), 4) for t in np.asarray(x).reshape(-1)]
    out = {"verts": r(V2), "start": r(S2), "normals": r(N2), "uv": r(np.stack([pu, pv], 1)), "tris": [int(t) for t in T2.reshape(-1)]}
    json.dump(out, open(os.path.join(OD, "SnatchedLowerTorso.json"), "w"))
    with open(os.path.join(OD, "LIVE__Waist.obj"), "w") as f:
        for p in S2: f.write("v %.4f %.4f %.4f\n" % tuple(p))
        for x, y in zip(pu, pv): f.write("vt %.5f %.5f\n" % (x, 1 - y))
        for t in T2 + 1: f.write("f %d/%d %d/%d %d/%d\n" % (t[0], t[0], t[1], t[1], t[2], t[2]))
    rep = [f"live SnatchedLowerTorso: verts {n0} -> {len(V2)} (+{len(dup)}), seam faces {int(cross.sum())}"]
    for p in sorted(glob.glob(os.path.join(remap.EXP, "BodyStages__BS_Waist_Waist_*.obj"))):
        W, Tt, F, head = remap.read_obj(p)
        Wt = W * cu.STAGE_TURN
        lo, hi = Wt.min(0), Wt.max(0)
        Wa = Q.min(0) + (Wt - lo) / (hi - lo) * (Q.max(0) - Q.min(0))
        us, vs = uv_of(Wa, c, a, b, y0, y1)
        fv = np.array([[cr[0] - 1 for cr in f] for f in F])
        Uc2, cr2 = cu.fix_seam_faces(us[fv])
        x, y = cu.to_rect(Uc2, vs[fv], RECT)
        NT = np.stack([x.reshape(-1), y.reshape(-1)], 1)
        F2 = [[(fv[i, k] + 1, 3 * i + k + 1) for k in range(3)] for i in range(len(fv))]
        remap.write_obj(os.path.join(OD, os.path.basename(p)), W, NT, F2, head + ["# waist UV"])
        rep.append(f"stage {os.path.basename(p)}: seam faces {int(cr2.sum())}")
    open(os.path.join(OD, "report.txt"), "w").write("\n".join(rep)); print("\n".join(rep))

if __name__ == "__main__":
    main()
