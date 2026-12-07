"""GYM ARC body re-UV, torso (8 Dec 2026).
The live torso (MuscleData UpperTorso__Unified) is patched at load (MuscleMeshes): applyCapPatch (re-meshed top lid,
+1456 verts, its tris replace the last 300) then applyUVPatch (__uvfix: uv for EVERY vertex + "faces" = triangles that
keep their own three corners, which MuscleRig's SEAM_UV collapse rule leaves alone). So the torso needs NO vertex split:
we write a new __uvfix with
  U = angle around Y, seam at the back centre (the torso is drawn as Front z<0 / Back / Top pieces anyway),
  V = surface (geodesic) distance from the bottom rim, so the shoulder tops / traps unroll instead of squashing,
  faces = every seam-crossing triangle (its small-u corners +1 turn) + every triangle wider than SEAM_UV (0.035).
Stage meshes (BodyStages BS_Torso_Front/Back) take per-corner UVs from the nearest live vertex (after bbox alignment
onto the live front / back half).
Output: out/cyl/torso/uvfix.json, mesh.npz (for the maps), LIVE__Torso.obj / LIVE__Torso_flex.obj, stage OBJs.
"""
import os, json, glob, re
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra
from scipy.spatial import cKDTree
import remap, cyl_unwrap as cu, cyl2

NAME = "UpperTorso__Unified"
RECT = (0.01, 0.01, 0.99, 0.80)          # atlas T: torso (waist goes to 0.82-0.99)
SEAM_UV = 0.035
OD = os.path.join(cu.OUTC, "torso")

def cap_json(k): return json.load(open(os.path.join(remap.EXP, f"MD__{NAME}__{k}.json")))

def load():
    idx = json.load(open(os.path.join(remap.EXP, "MD__Index.json")))
    m, raw = cyl2.load_live(NAME, idx)
    f = cyl2.floats
    P = f(raw["base"]).reshape(-1, 3); T = f(raw["tris"]).astype(int).reshape(-1, 3)
    nv = len(P)
    mus = [k[4:] for k in raw if k.startswith("idx_")]
    disp = {}
    for mu in mus:
        disp[mu] = (f(raw["idx_" + mu]).astype(int), f(raw["disp_" + mu]).reshape(-1, 3))
    cap = cap_json("cap"); c2 = cap_json("cap_2")
    add = cap["addVerts"]; ids = np.array(cap["ids"], int)
    P = np.vstack([P, np.zeros((add, 3))])
    P[ids] = np.array(cap["base"]).reshape(-1, 3)
    T = np.vstack([T[:cap["triStart"]], np.array(cap["tris"], int).reshape(-1, 3)])
    isCap = np.zeros(len(P), bool); isCap[ids] = True
    D = np.zeros_like(P)
    G = np.zeros(len(P))
    for mu, (ix, dv) in disp.items():
        keep = ~isCap[ix]; np.add.at(D, ix[keep], dv[keep])
        Dm = np.zeros_like(P); np.add.at(Dm, ix[keep], dv[keep])
        lst = np.array(c2.get("muscles." + mu) or [], float)
        if len(lst): lst = lst.reshape(-1, 4); np.add.at(D, lst[:, 0].astype(int), lst[:, 1:]); np.add.at(Dm, lst[:, 0].astype(int), lst[:, 1:])
        gm = np.linalg.norm(Dm, axis=1); G = np.maximum(G, np.clip(gm / (np.percentile(gm[gm > 0], 95) + 1e-9), 0, 1))
    return P, T, D, nv + add, G

def geodesic_v(P, T):
    # weld by position first (stage meshes are split at every UV / normal seam: unwelded islands broke the distance)
    key = np.round(P / 1e-4).astype(np.int64)
    _, inv = np.unique(key, axis=0, return_inverse=True); inv = inv.reshape(-1)
    Q = np.zeros((inv.max() + 1, 3)); Q[inv] = P
    return _geo(Q, inv[T])[inv]

def _geo(P, T):
    e = np.vstack([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]])
    w = np.linalg.norm(P[e[:, 0]] - P[e[:, 1]], axis=1) + 1e-6
    n = len(P); G = coo_matrix((np.r_[w, w], (np.r_[e[:, 0], e[:, 1]], np.r_[e[:, 1], e[:, 0]])), shape=(n, n)).tocsr()
    y = P[:, 1]; src = np.where(y < y.min() + 0.02 * np.ptp(y))[0]
    d = dijkstra(G, indices=src, min_only=True)
    d[~np.isfinite(d)] = d[np.isfinite(d)].max()
    return 1 - d / d.max()                                  # V: top (neck) = 0 ... bottom rim = 1

def u_ellipse(Q, c, a, b):
    """U = arc length round an ellipse (the torso is wide and flat: a plain angle bunched texels at the chest centre)."""
    t = np.arctan2((Q[:, 0] - c[0]) / a, -(Q[:, 2] - c[2]) / b)
    tt = np.linspace(-np.pi, np.pi, 4097); ds = np.hypot(a * np.cos(tt), b * np.sin(tt))
    s = np.concatenate([[0], np.cumsum((ds[1:] + ds[:-1]) / 2 * np.diff(tt))])
    return np.interp(t, tt, s / s[-1])

def main():
    os.makedirs(OD, exist_ok=True)
    P, T, D, nv, G = load()
    c = np.array([P[:, 0].mean() * 0 + (P[:, 0].min() + P[:, 0].max()) / 2, 0, (P[:, 2].min() + P[:, 2].max()) / 2])
    EA, EB = np.ptp(P[:, 0]) / 2, np.ptp(P[:, 2]) / 2
    u = u_ellipse(P, c, EA, EB)                               # 0.5 = front centre (-Z), seam at the back centre
    v = geodesic_v(P, T)
    Uc, cross = cu.fix_seam_faces(u[T])
    uu, vv = cu.to_rect(Uc, v[T], RECT)
    pu, pv = cu.to_rect(u, v, RECT)
    span = np.maximum(uu.max(1) - uu.min(1), vv.max(1) - vv.min(1))
    own = cross | (span > SEAM_UV)
    faces = []
    for i in np.where(own)[0]:
        faces += [int(i)] + [round(float(x), 5) for k in range(3) for x in (uu[i, k], vv[i, k])]
    uv = [round(float(x), 5) for p in zip(pu, pv) for x in p]
    json.dump({"verts": int(nv), "triCount": int(len(T)), "uv": uv, "faces": faces}, open(os.path.join(OD, "uvfix.json"), "w"))
    np.savez(os.path.join(OD, "mesh.npz"), P=P, T=T, D=D, U=np.stack([pu, pv], 1), UC=np.stack([uu, vv], -1), own=own, G=G)
    for nm, Q in (("LIVE__Torso", P), ("LIVE__Torso_flex", P + D)):
        with open(os.path.join(OD, nm + ".obj"), "w") as f:
            for p in Q: f.write("v %.4f %.4f %.4f\n" % tuple(p))
            for a, b in np.stack([uu, vv], -1).reshape(-1, 2): f.write("vt %.5f %.5f\n" % (a, 1 - b))
            for i, t in enumerate(T + 1): f.write("f %d/%d %d/%d %d/%d\n" % (t[0], 3 * i + 1, t[1], 3 * i + 2, t[2], 3 * i + 3))
    rep = [f"live {NAME}: verts {nv} (after cap), tris {len(T)}, seam faces {int(cross.sum())}, own-corner faces {int(own.sum())}"]
    # stage meshes: nearest live vertex of the matching half
    GS = {"g000": 0.0, "g020": 0.2, "g040": 0.4, "g060": 0.6, "g080": 0.8, "g100": 1.0, "gmon": 1.3}
    for p in sorted(glob.glob(os.path.join(remap.EXP, "BodyStages__BS_Torso_*.obj"))):
        half = "Front" if "_Front_" in p else "Back"
        g = GS[re.search(r"_(g\w+)\.obj$", p).group(1)]
        Q = P + D * g                                         # the live torso grown like this stage
        sel = np.where(P[:, 2] < c[2])[0] if half == "Front" else np.where(P[:, 2] >= c[2])[0]
        kd = cKDTree(Q[sel]); tlo, thi = Q[sel].min(0), Q[sel].max(0)
        V, Tt, F, head = remap.read_obj(p)
        Vt = V * cu.STAGE_TURN
        lo, hi = Vt.min(0), Vt.max(0)
        Va = tlo + (Vt - lo) / (hi - lo) * (thi - tlo)
        fv = np.array([[cr[0] - 1 for cr in f] for f in F])
        dist, j = kd.query(Va, k=4); w = 1 / (dist + 1e-4); w /= w.sum(1, keepdims=True)
        nb = sel[j]
        # U: average the neighbours' U on the circle (they may straddle the back seam); V: plain average
        ang = (u[nb] * 2 * np.pi); us = (np.arctan2((np.sin(ang) * w).sum(1), (np.cos(ang) * w).sum(1)) / (2 * np.pi)) % 1.0
        vs = (v[nb] * w).sum(1)
        Uc2, cr2 = cu.fix_seam_faces(us[fv])
        a, b = cu.to_rect(Uc2, vs[fv], RECT)
        NT = np.stack([a.reshape(-1), b.reshape(-1)], 1)
        F2 = [[(fv[i, k] + 1, 3 * i + k + 1) for k in range(3)] for i in range(len(fv))]
        remap.write_obj(os.path.join(OD, os.path.basename(p)), V, NT, F2, head + ["# torso UV (nearest live)"])
        rep.append(f"stage {os.path.basename(p)}: seam faces {int(cr2.sum())}")
    open(os.path.join(OD, "report.txt"), "w").write("\n".join(rep)); print("\n".join(rep))

if __name__ == "__main__":
    main()
