"""GYM ARC body re-UV, multi-piece regions (8 Dec 2026): thigh group, upper arm (and later torso).
Same cylindrical unwrap as cyl_unwrap.py, plus:
  - a region can have several live pieces that share ONE frame (thigh = Quads + Hamstrings + Glutes + *_Shorts),
  - stage meshes (recentred mesh space) are first moved/scaled onto the bbox of named live pieces,
  - the vertex splitter copies every chunk kind: per-vertex (stride 1-3), sparse "blend" ("Name:i,w,...|Name:..."),
    sparse idx_/nidx_ index lists with their disp_/ndisp_ rows (3 floats per listed index).
"""
import os, json, glob, math, re
import numpy as np
import remap, cyl_unwrap as cu

RS_SIDES = ("Right", "Left")
REG2 = {
    "thigh": dict(
        rect=(0.01, 0.01, 0.99, 0.56),       # shorts + thigh share one cylinder (atlas L, top part)
        pieces=["UpperLeg__Quads", "UpperLeg__Hamstrings", "UpperLeg__Glutes",
                "UpperLeg__Quads_Shorts", "UpperLeg__Glutes_Shorts", "UpperLeg__Hamstrings_Shorts"],
        stages={"BodyStages__BS_{S}Leg_Skin_*.obj": ["UpperLeg__Quads", "UpperLeg__Hamstrings", "UpperLeg__Glutes"],
                "BodyStages__BS_{S}Leg_Shorts_*.obj": ["UpperLeg__Quads_Shorts", "UpperLeg__Glutes_Shorts"]}),
    "upperarm": dict(
        rect=(0.01, 0.01, 0.99, 0.49),
        pieces=["UpperArm__Unified"],
        stages={"BodyStages__BS_{S}Arm_Arm_*.obj": ["UpperArm__Unified"]}),
}

def raw_chunks(name, kind, n):
    return [json.load(open(os.path.join(remap.EXP, f"MD__{name}__{kind}{i}.json"))) for i in range(1, n + 1)]

def kind_of(k):
    base = re.sub(r"\d+$", "", k)
    return base

def load_live(name, idx):
    m = [x for x in idx["meshes"] if x["name"] == name][0]
    raw = {k: ",".join(c.strip(",") for c in raw_chunks(name, k, n)) if k != "blend" else "".join(raw_chunks(name, k, n))
           for k, n in m["chunks"].items()}
    return m, raw

def floats(s): return np.array([float(x) for x in s.split(",") if x != ""])

def split_live(name, idx, frame_c, y0, y1, rect, left):
    m, raw = load_live(name, idx)
    nv = m["verts"]
    P = floats(raw["base"]).reshape(-1, 3)
    T = floats(raw["tris"]).astype(int).reshape(-1, 3)
    u, v = cu.cyl_coords(P, left, frame_c, y0, y1)
    Uc, cross = cu.fix_seam_faces(u[T])
    dup = {}; T2 = T.copy()
    for fi in np.nonzero(cross)[0]:
        for k in range(3):
            if Uc[fi, k] >= 1.0:
                vi = T[fi, k]
                if vi not in dup: dup[vi] = nv + len(dup)
                T2[fi, k] = dup[vi]
    order = sorted(dup, key=lambda a: dup[a])
    newu = np.concatenate([u, u[order] + 1.0]); newv = np.concatenate([v, v[order]])
    out = {}
    for k, s in raw.items():
        if k == "tris":
            out[k] = cu.fmt_chunks(T2.reshape(-1), True)
        elif k == "uv":
            uu, vv = cu.to_rect(newu, newv, rect)
            out[k] = cu.fmt_chunks(np.stack([uu, vv], 1).reshape(-1))
        elif k == "blend":
            parts = []
            for seg in s.split("|"):
                if not seg: continue
                nm, rest = seg.split(":", 1)
                vals = [x for x in rest.split(",") if x != ""]
                pairs = list(zip(vals[0::2], vals[1::2]))
                w = {int(i): x for i, x in pairs}
                extra = [(dup[i], w[i]) for i in order if i in w]
                allp = pairs + [(str(a), b) for a, b in extra]
                parts.append(nm + ":" + ",".join(f"{a},{b}" for a, b in allp))
            out[k] = ["|".join(parts)]       # one chunk (string); re-chunked at write time if long
        elif kind_of(k).startswith(("idx_", "nidx_")):
            continue                          # handled with its disp below
        elif kind_of(k).startswith(("disp_", "ndisp_")):
            ik = ("idx_" if k.startswith("disp_") else "nidx_") + k.split("_", 1)[1]
            ids = floats(raw[ik]).astype(int); D = floats(s).reshape(-1, 3)
            pos = {i: j for j, i in enumerate(ids)}
            add = [i for i in order if i in pos]
            ids2 = np.concatenate([ids, np.array([dup[i] for i in add], int)])
            D2 = np.concatenate([D, D[[pos[i] for i in add]]]) if add else D
            out[ik] = cu.fmt_chunks(ids2, True); out[k] = cu.fmt_chunks(D2.reshape(-1))
        else:
            a = floats(s)
            stride = len(a) // nv
            if stride * nv != len(a): raise ValueError(f"{name}.{k}: {len(a)} not per-vertex of {nv}")
            a = a.reshape(nv, stride)
            out[k] = cu.fmt_chunks(np.concatenate([a, a[order]], 0).reshape(-1))
    return out, nv, nv + len(dup), int(cross.sum())

def main(regions):
    idx = json.load(open(os.path.join(remap.EXP, "MD__Index.json")))
    for reg in regions:
        cfg = REG2[reg]; od = os.path.join(cu.OUTC, reg); os.makedirs(od, exist_ok=True)
        rep, live_out = [], {}
        for S in RS_SIDES:
            left = S == "Left"
            names = [S + p for p in cfg["pieces"] if any(x["name"] == S + p for x in idx["meshes"])]
            Ps = {n: floats(load_live(n, idx)[1]["base"]).reshape(-1, 3) for n in names}
            allP = np.concatenate(list(Ps.values()))
            c, y0, y1 = cu.frame(allP)
            for n in names:
                out, a, b, nc = split_live(n, idx, c, y0, y1, cfg["rect"], left)
                live_out[n] = {"verts": b, "chunks": out}
                rep.append(f"live {n}: verts {a} -> {b} (+{b - a}), seam faces {nc}")
            # stage meshes: move/scale onto the bbox of their live pieces, then the shared frame
            for pat, target in cfg["stages"].items():
                tP = np.concatenate([Ps[S + t] for t in target if S + t in Ps])
                tlo, thi = tP.min(0), tP.max(0)
                for p in sorted(glob.glob(os.path.join(remap.EXP, pat.format(S=S)))):
                    V, Tt, F, head = remap.read_obj(p)
                    Vt = V * cu.STAGE_TURN
                    lo, hi = Vt.min(0), Vt.max(0)
                    Va = tlo + (Vt - lo) / (hi - lo) * (thi - tlo)       # aligned copy (only for the UVs)
                    u, v = cu.cyl_coords(Va, left, c, y0, y1)
                    fv = np.array([[cr[0] - 1 for cr in f] for f in F])
                    Uc, cross = cu.fix_seam_faces(u[fv])
                    uu, vv = cu.to_rect(Uc, v[fv], cfg["rect"])
                    NT = np.stack([uu.reshape(-1), vv.reshape(-1)], 1)
                    F2 = [[(fv[i, k] + 1, 3 * i + k + 1) for k in range(3)] for i in range(len(fv))]
                    remap.write_obj(os.path.join(od, os.path.basename(p)), V, NT, F2, head + [f"# cylUV {reg}"])
                    rep.append(f"stage {os.path.basename(p)}: seam faces {int(cross.sum())}")
        json.dump(live_out, open(os.path.join(od, "live_chunks.json"), "w"))
        open(os.path.join(od, "report.txt"), "w").write("\n".join(rep))
        print("\n".join(rep))

if __name__ == "__main__":
    import sys
    main(sys.argv[1:] or ["thigh"])
