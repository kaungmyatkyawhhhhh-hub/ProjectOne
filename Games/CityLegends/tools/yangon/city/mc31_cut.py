"""mc31_cut.py: takes the old outside out of Myanmar Centre's merged meshes (as they are in the game after every patch of 17 Nov to 24 Dec)
-> imports/sync/landmarks/mc31/cut.glb (what is left of each touched mesh), build/swarm31/plaza_melia/cut.json (which old part = which new mesh, or gone)
and work/rest.npz (everything that stays, for the test pictures)."""
import json, os, struct, sys
import numpy as np, shapely
from shapely.geometry import Polygon
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import glb, mc31_spec as S
MC = os.path.join(S.ROOT, "imports", "sync", "landmarks"); MY = os.path.join(S.ROOT, "build", "swarm31", "plaza_melia")
PATCH = ("mc1_basement", "mc1_corner", "mc1_lift", "mc1_escalators", "mc1_int26_1", "mc1_int26_2", "mc1_int26_3", "mc1_int26_4", "mc1_int26_5", "mc1_front26_patch")
GONE = set("SPA SPB GLA GLB GLM GLP NWA NWC NWH NWY CRN SOL SIL RDL WLT STR ORG PBD BLU HGL".split())     # outside only: whole part out


def read(f):
    b = open(f, "rb").read(); n = struct.unpack("<I", b[12:16])[0]; J = json.loads(b[20:20 + n]); B = b[28 + n:]; o = {}
    def acc(i):
        a = J["accessors"][i]; v = J["bufferViews"][a["bufferView"]]; k = dict(SCALAR=1, VEC2=2, VEC3=3, VEC4=4)[a["type"]]; dt = {5126: "f4", 5125: "u4", 5123: "u2", 5121: "u1"}[a["componentType"]]
        return np.frombuffer(B, dt, k * a["count"], v.get("byteOffset", 0) + a.get("byteOffset", 0)).reshape(-1, k)
    for nd in J["nodes"]:
        if "mesh" not in nd: continue
        q = []
        for p in J["meshes"][nd["mesh"]]["primitives"]:
            a = p["attributes"]; I = acc(p["indices"])[:, 0].reshape(-1, 3); P = acc(a["POSITION"]) + np.array(nd.get("translation", [0, 0, 0])); g = lambda k, d: acc(a[k])[I].astype(float) if k in a else np.tile(np.array(d, float), (len(I), 3, 1))
            q.append((P[I], g("TEXCOORD_0", (0, 0)), g("NORMAL", (0, 1, 0)), g("COLOR_0", (255, 255, 255, 255))))
        P, U, N, C = [np.concatenate([r[i] for r in q]) for i in range(4)]; v = [int(t.replace("n", "-")) / 100 for t in nd["name"].split("_")[2:8]]; f_ = np.array([-1, 1, -1.])
        o[nd["name"]] = dict(P=P * f_ + v[:3], U=U, N=N * f_, C=C, centre=v[:3], size=v[3:])
    return o


def now():
    key = lambda n: (n.split("_")[0], n.split("_")[1].lstrip("mc1gsp")); base = {}
    for f in ("mc1", "mc1_2"): base.update(read(os.path.join(MC, "mc1", f + ".glb")))
    for f in PATCH:
        for n, m in read(os.path.join(MC, "mc1", f + ".glb")).items():
            for b in [b for b in base if key(b) == key(n)]: base.pop(b)
            base[n] = m
    return base


U_ = shapely.union(Polygon(S.POD), Polygon(S.HOT)); IN = U_.buffer(-1.4); HZ = Polygon(S.HOT).buffer(8); PZ = Polygon(S.POD).buffer(4)
NAME = [""]
def go(k, P):
    """which triangles of a kept mesh go"""
    c = P.mean(1); x, y, z = c.T; lo = P[:, :, 1].min(1); i = shapely.contains_xy(IN, x, z); h = shapely.contains_xy(HZ, x, z) & ~shapely.contains_xy(Polygon(S.POD), x, z)
    dome = ((x - 34813.7) / 54) ** 2 + ((z - 27333.4) / 60) ** 2 < 1
    if k == "GLD": return np.ones(len(c), bool) if "mcsg" in NAME[0] or y.mean() < 57 else np.zeros(len(c), bool)
    if k in ("KTL", "KTW", "DRV"): return np.zeros(len(c), bool)
    a = ~i & (y > 57); a |= (y > 119) & ~dome; a |= h & (y > 88) & (k != "CEL"); a |= dome & (y > 140)
    if k == "ROF": a |= y > 88
    if k == "GRN": a |= y > 57
    if k == "DRK" and "gs" not in NAME[0]: a |= ~i                      # posts of the old hotel canopy, they stood in the drive
    if k in ("FAS", "SOF"): a |= ~i
    return a


if __name__ == "__main__":
    B = now(); parts, info, rest = [], [], {}; before = after = 0
    for n, m in sorted(B.items()):
        k = n.split("_")[0]; NAME[0] = n; d = np.ones(len(m["P"]), bool) if k in GONE else go(k, m["P"]); before += len(d); after += (~d).sum(); rest[n.split("_")[0] + "_" + n.split("_")[1]] = m["P"][~d].astype(np.float32)
        if not d.any(): continue
        e = dict(k=k, s=m["size"], c=m["centre"], out=int(d.sum()), left=int((~d).sum()))
        if (~d).any():
            g = glb.Mesh(); P, U, N, C = [m[q][~d].reshape(-1, m[q].shape[2]) for q in "PUNC"]; g.P = [tuple(p) for p in P.tolist()]; g.U = [tuple(p) for p in U.tolist()]; g.N = [tuple(p) for p in N.tolist()]; g.C = [tuple(int(t) for t in p[:3]) for p in C.tolist()]; g.T = list(range(len(P)))
            e["n"] = "CUT_%s_%d" % (k, len(parts)); lo, hi = P.min(0), P.max(0); e["nc"] = ((lo + hi) / 2).round(3).tolist(); e["ns"] = (hi - lo).round(3).tolist(); parts.append((e["n"], g))
        info.append(e); print(k, n.split("_")[1], "out", e["out"], "left", e["left"])
    glb.write_glb(os.path.join(MC, "mc31", "cut.glb"), parts); json.dump(info, open(os.path.join(MY, "cut.json"), "w"), indent=0); np.savez_compressed(os.path.join(MY, "work", "rest.npz"), **rest)
    print("old triangles", before, "stay", int(after), "| cut meshes", len(parts), "gone whole", sum("n" not in e for e in info))
