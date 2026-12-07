"""GYM ARC body re-UV, step 2 (8 Dec 2026): proper CYLINDRICAL unwrap per limb region.

The old template UVs are a stretched box layout (4 flat panels per limb joined by long thin triangles = smears and
stripes). For each limb region: U = angle around the limb axis (Y, part space), V = height along it, one seam on the
INNER side (facing the body), the same formula for the live mesh and every growth-stage mesh so the texture lines up.

  live meshes (MuscleData, one UV per vertex): vertices of triangles that cross the seam are DUPLICATED (every
      per-vertex chunk copied: base, max, nbase, nmax, vein, uv) and the copy gets U + 1 period; tris re-pointed.
  stage meshes (OBJ, UV per face corner): corners of seam-crossing faces just get U + 1 period.

Island in its atlas rect: period P = 0.94 of the rect width starting at the left edge; the copies spill up to ~+3%
(texture must be periodic in U with that period). V: top of the limb (elbow / knee side, highest Y) = rect top.
Output: out/cyl/<region>/... (live chunks json, stage OBJ), uv stats.
"""
import os, json, glob, math
import numpy as np
import remap

HERE = remap.HERE
OUTC = os.path.join(HERE, "out", "cyl")
# Stage meshes (LimbStages / BodyStages OBJ) sit rotated 180 deg about Y relative to the live MuscleData meshes
# (shape fit, 8 Dec: forearm 0.03 rotated vs 0.14 as-is; torso front normals face +Z). UVs are computed on the turned copy.
STAGE_TURN = np.array([-1.0, 1.0, -1.0])
PERIOD = 0.94          # fraction of the island rect width used by one full turn
# per region: atlas rect (u0, v0, u1, v1) and which live meshes / stage file globs belong to it
CYL = {
    "forearm": dict(rect=(0.01, 0.51, 0.99, 0.99), live=["RightLowerArm__Forearms", "LeftLowerArm__Forearms"],
                    stages=["LimbStages__*LowerArm__Forearms__*.obj"]),
    "calf":    dict(rect=(0.01, 0.58, 0.99, 0.99), live=["RightLowerLeg__Calves", "LeftLowerLeg__Calves"],
                    stages=["LimbStages__*LowerLeg__Calves__*.obj"]),
}

def frame(P):
    """canonical frame of one mesh: centre of its XZ bbox, Y range."""
    lo, hi = P.min(0), P.max(0)
    return (lo + hi) / 2, lo[1], hi[1]

def cyl_coords(P, left, c, y0, y1):
    """angle u in [0,1) starting at the inner side, height v in [0,1] (0 = top)."""
    x = P[:, 0] - c[0]; z = P[:, 2] - c[2]
    if left: x = -x                                  # mirror: left limb = right limb mirrored in X
    # inner side of a RIGHT limb faces -X (towards the body). Seam there; u grows towards front (-Z) first.
    ang = np.arctan2(-z, -x)                         # 0 at -X (inner), +pi/2 at front (-Z)
    u = (ang / (2 * math.pi)) % 1.0
    v = (y1 - P[:, 1]) / (y1 - y0)
    return u, v

def to_rect(u, v, rect):
    u0, v0, u1, v1 = rect
    return u0 + u * PERIOD * (u1 - u0), v0 + v * (v1 - v0)

def fix_seam_faces(Ucorner):
    """Ucorner: (F,3) u per face corner in [0,1). Faces spanning > 0.5 cross the seam: lift their small u by +1."""
    span = Ucorner.max(1) - Ucorner.min(1)
    cross = span > 0.5
    U = Ucorner.copy()
    U[cross] = np.where(U[cross] < 0.5, U[cross] + 1.0, U[cross])
    return U, cross

def do_live(name, region, rect, idx):
    m = [x for x in idx["meshes"] if x["name"] == name][0]
    nv = m["verts"]
    data = {k: remap.md_floats(name, k, n) for k, n in m["chunks"].items()}
    P = data["base"].reshape(-1, 3)
    T = data["tris"].astype(int).reshape(-1, 3)
    left = name.lower().startswith("left")
    c, y0, y1 = frame(P)
    u, v = cyl_coords(P, left, c, y0, y1)
    Uc, cross = fix_seam_faces(u[T])
    # duplicate every vertex that needs u+1 in some crossing face
    dup = {}
    T2 = T.copy()
    for fi in np.nonzero(cross)[0]:
        for k in range(3):
            if Uc[fi, k] >= 1.0:
                vi = T[fi, k]
                if vi not in dup: dup[vi] = nv + len(dup)
                T2[fi, k] = dup[vi]
    order = sorted(dup, key=lambda a: dup[a])
    newu = np.concatenate([u, u[order] + 1.0]); newv = np.concatenate([v, v[order]])
    out = {}
    for k, arr in data.items():
        if k == "tris":
            out[k] = T2.reshape(-1).astype(float)
        elif k == "uv":
            uu, vv = to_rect(newu, newv, rect)
            out[k] = np.stack([uu, vv], 1).reshape(-1)
        else:
            stride = len(arr) // nv
            if stride * nv != len(arr): raise ValueError(f"{name}.{k}: not per-vertex ({len(arr)} vs {nv})")
            a = arr.reshape(nv, stride)
            out[k] = np.concatenate([a, a[order]], 0).reshape(-1)
    return out, nv, nv + len(dup), int(cross.sum()), (left, c.tolist(), y0, y1)

def do_stage(path, rect):
    V, T, F, head = remap.read_obj(path)
    name = os.path.basename(path)
    left = "left" in name.lower()
    Vt = V * STAGE_TURN
    c, y0, y1 = frame(Vt)
    u, v = cyl_coords(Vt, left, c, y0, y1)
    fv = np.array([[cr[0] - 1 for cr in f] for f in F])
    Uc, cross = fix_seam_faces(u[fv])
    uu, vv = to_rect(Uc, v[fv], rect)
    NT = np.stack([uu.reshape(-1), vv.reshape(-1)], 1)
    F2 = [[(fv[i, k] + 1, 3 * i + k + 1) for k in range(3)] for i in range(len(fv))]
    return V, NT, F2, head, int(cross.sum())

def fmt_chunks(arr, is_int=False):
    if is_int: s = ",".join(str(int(x)) for x in arr)
    else: s = ",".join(("%.4f" % x).rstrip("0").rstrip(".") if abs(x) >= 0.00005 else "0" for x in arr)
    out, i = [], 0
    while i < len(s):
        j = min(i + 89990, len(s))
        if j < len(s): j = s.rfind(",", i, j) + 1
        out.append(s[i:j].strip(",")); i = j
    return out

def main(regions):
    idx = json.load(open(os.path.join(remap.EXP, "MD__Index.json")))
    for reg in regions:
        cfg = CYL[reg]; od = os.path.join(OUTC, reg); os.makedirs(od, exist_ok=True)
        rep = []
        live_out = {}
        for name in cfg["live"]:
            out, nv0, nv1, ncross, fr = do_live(name, reg, cfg["rect"], idx)
            live_out[name] = {"verts": nv1, "chunks": {k: fmt_chunks(a, k == "tris") for k, a in out.items()}}
            rep.append(f"live {name}: verts {nv0} -> {nv1} (+{nv1 - nv0} seam copies), seam faces {ncross}, frame {fr}")
        json.dump(live_out, open(os.path.join(od, "live_chunks.json"), "w"))
        for g in cfg["stages"]:
            for p in sorted(glob.glob(os.path.join(remap.EXP, g))):
                V, NT, F2, head, ncross = do_stage(p, cfg["rect"])
                remap.write_obj(os.path.join(od, os.path.basename(p)), V, NT, F2, head + [f"# cylUV {reg}"])
                rep.append(f"stage {os.path.basename(p)}: seam faces {ncross}")
        open(os.path.join(od, "report.txt"), "w").write("\n".join(rep))
        print("\n".join(rep))

if __name__ == "__main__":
    import sys
    main(sys.argv[1:] or ["forearm"])
