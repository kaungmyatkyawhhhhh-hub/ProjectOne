"""GYM ARC body re-UV (skin-textures plan B, 8 Dec 2026).

All body meshes (live MuscleData meshes + LimbStages + BodyStages) use ONE old template UV layout in which the
regions overlap (forearm, calf, upper arm, thigh, shorts all share the same band of the map). We do not unwrap again:
each region's old template rectangle is moved (affine) into its own rectangle of a full 1024 map, in 3 atlases:
  A = arms   (upper arm, forearm)      worn by UpperArm / LowerArm parts
  L = legs   (shorts, thigh, calf)     worn by UpperLeg / LowerLeg parts
  T = torso  (torso, waist)            worn by UpperTorso / LowerTorso parts
Left side = exact mirror of right in the template (u_R = 1 - u_L + 0.0068, measured), so it maps into the SAME island
(mirrored texels, symmetric veins). Hands / feet / head keep the old maps (Roblox meshes, old UVs).

Because the map is affine per region, the same formula fits every mesh of that region (live + all growth stages):
vertex order, faces and positions never change; only UVs do.
Roblox UV convention here: V grows DOWN the image (OBJ files store 1 - V).
"""
import json, os, re, glob
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
EXP = os.path.join(HERE, "export")
OUT = os.path.join(HERE, "out")
MIRROR_C = 0.0068

# old template rectangle of each region (RIGHT side, padded union over all meshes) -> new rect in its atlas
# (u0, v0, u1, v1) in Roblox UV
REGIONS = {
    #  name      atlas  old rect (right side)            new rect
    "upperarm": ("A", (0.036, 0.633, 0.473, 0.740), (0.01, 0.01, 0.99, 0.49)),
    "forearm":  ("A", (0.038, 0.734, 0.482, 0.833), (0.01, 0.51, 0.99, 0.99)),
    "shorts":   ("L", (0.038, 0.634, 0.474, 0.6812), (0.01, 0.01, 0.99, 0.22)),
    "thigh":    ("L", (0.038, 0.6812, 0.473, 0.751), (0.01, 0.24, 0.99, 0.56)),
    "calf":     ("L", (0.038, 0.746, 0.472, 0.845), (0.01, 0.58, 0.99, 0.99)),
    "torso":    ("T", (0.295, 0.072, 0.951, 0.3125), (0.01, 0.01, 0.99, 0.80)),
    "waist":    ("T", (0.295, 0.3125, 0.951, 0.363), (0.01, 0.82, 0.99, 0.99)),
}

def region_of(name):
    n = name.lower()
    if "upperarm" in n or re.search(r"bs_(left|right)arm_arm", n): return "upperarm"
    if "forearm" in n: return "forearm"
    if "calves" in n: return "calf"
    if "waist" in n or "snatchedlowertorso" in n: return "waist"
    if "torso" in n: return "torso"
    if "shorts" in n: return "shorts"
    if "quads" in n or "hamstrings" in n or "glutes" in n or re.search(r"bs_(left|right)leg_skin", n): return "thigh"
    return None

def is_left(name):
    n = name.lower()
    return "left" in n

def remap_uv(uv, name, region=None):
    """uv: (N,2) Roblox UVs of one mesh -> new UVs (N,2)."""
    region = region or region_of(name)
    atlas, (a0, b0, a1, b1), (c0, d0, c1, d1) = REGIONS[region]
    u = uv[:, 0].copy(); v = uv[:, 1].copy()
    if region not in ("torso", "waist") and is_left(name):
        u = 1 - u + MIRROR_C
    nu = c0 + (u - a0) / (a1 - a0) * (c1 - c0)
    nv = d0 + (v - b0) / (b1 - b0) * (d1 - d0)
    out = np.stack([nu, nv], 1)
    bad = (out < 0).any(1) | (out > 1).any(1)
    return out, atlas, int(bad.sum())

# ---------- stage meshes (OBJ from Studio) ----------
def read_obj(path):
    V, T, F, head = [], [], [], []
    for l in open(path):
        if l.startswith("v "): V.append([float(x) for x in l.split()[1:4]])
        elif l.startswith("vt"): a = l.split(); T.append([float(a[1]), 1 - float(a[2])])
        elif l.startswith("f "): F.append([tuple(int(x) for x in c.split("/")) for c in l.split()[1:]])
        elif l.startswith("#"): head.append(l.rstrip("\n"))
    return np.array(V), np.array(T), F, head

def write_obj(path, V, T, F, head, mtl=None):
    with open(path, "w") as fh:
        for h in head: fh.write(h + "\n")
        for p in V: fh.write("v %.6f %.6f %.6f\n" % tuple(p))
        for t in T: fh.write("vt %.6f %.6f\n" % (t[0], 1 - t[1]))
        for f in F: fh.write("f " + " ".join("%d/%d" % c if len(c) > 1 else "%d" % c[0] for c in f) + "\n")

# ---------- live meshes (MuscleData uv chunks: "u,v,u,v,..." 4 decimals, ~90000-char chunks) ----------
def md_chunks(name, kind, n):
    return [json.load(open(os.path.join(EXP, f"MD__{name}__{kind}{i}.json"))) for i in range(1, n + 1)]

def md_floats(name, kind, n):
    s = ",".join(c.strip(",") for c in md_chunks(name, kind, n))
    return np.array([float(x) for x in s.split(",") if x != ""])

def chunk_csv(vals, size=89990):
    s = ",".join(("%.4f" % x).rstrip("0").rstrip(".") if x != 0 else "0" for x in vals)
    out, i = [], 0
    while i < len(s):
        j = min(i + size, len(s))
        if j < len(s):
            j = s.rfind(",", i, j) + 1   # cut after a comma so no number is split
        out.append(s[i:j]); i = j
    return out

def main(only=None):
    os.makedirs(os.path.join(OUT, "stages"), exist_ok=True)
    os.makedirs(os.path.join(OUT, "live"), exist_ok=True)
    report = []
    for f in sorted(glob.glob(os.path.join(EXP, "*.obj"))):
        name = os.path.basename(f)
        reg = region_of(name)
        if reg is None or (only and reg not in only): continue
        V, T, F, head = read_obj(f)
        NT, atlas, bad = remap_uv(T, name, reg)
        write_obj(os.path.join(OUT, "stages", name), V, NT, F, head + ["# reUV region %s atlas %s" % (reg, atlas)])
        report.append(f"stage {name}: {reg}/{atlas} out-of-range {bad}")
    idx = json.load(open(os.path.join(EXP, "MD__Index.json")))
    live = {}
    for m in idx["meshes"]:
        reg = region_of(m["name"])
        if reg is None or (only and reg not in only): continue
        n = m["chunks"]["uv"]
        uv = md_floats(m["name"], "uv", n).reshape(-1, 2)
        NT, atlas, bad = remap_uv(uv, m["name"], reg)
        chunks = chunk_csv(NT.reshape(-1))
        live[m["name"]] = {"region": reg, "atlas": atlas, "old_chunks": n, "chunks": chunks}
        report.append(f"live {m['name']}: {reg}/{atlas} verts {len(uv)} out-of-range {bad} chunks {n}->{len(chunks)}")
    json.dump(live, open(os.path.join(OUT, "live", "live_uv.json"), "w"))
    open(os.path.join(OUT, "report.txt"), "w").write("\n".join(report))
    print("\n".join(report))

if __name__ == "__main__":
    import sys
    main(set(sys.argv[1:]) or None)
