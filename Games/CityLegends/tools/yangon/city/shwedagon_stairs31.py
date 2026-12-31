"""shwedagon_stairs31.py (31 Dec 2026): Shwedagon's EAST, NORTH and WEST gates and covered stairs.
    python shwedagon_stairs31.py [E N W] [fast]     -> imports/sync/landmarks/ss31/new.glb + build/swarm31/shwedagon/place.json     (fast = without baked shadow)
Where they stand: ss31_geo.py; stairs: ss31_body.py; gates: ss31_east.py, ss31_north.py, ss31_west.py; shared: ss31_yard.py. Pictures: those of the south gate, nothing new."""
import json, os, subprocess, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import holy_lion30, ss31_body  # noqa: E402
from glb import Mesh, write_glb, check_glb  # noqa: E402
from ss31_geo import Place, Tint  # noqa: E402
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..")); B = ROOT + "/build/swarm31/shwedagon/"; GLB = ROOT + "/imports/sync/landmarks/ss31/new.glb"


def gate(k): return __import__(dict(E="ss31_east", N="ss31_north", W="ss31_west")[k])


def build(k):
    p = Place(k); p.start = p.runs[0][0]; g = gate(k); K = Tint(); K.joinC = k == "W"; g.build(K, p); ss31_body.build(K, p)
    if hasattr(g, "ridge"): g.ridge(K, p)
    return p, K.M, g.LIONS


def lion(p, e, d, y, s): m = Mesh(); holy_lion30.put(m, p.f.turned(0, e, d, y), s); return m


def shade(p, M, L):
    """soft shadow in the corners, worked out once in Blender; the ground stands in as the lowest street level"""
    names = list(M); O = np.array(p.O); low = -7.5; T = np.concatenate([np.array(M[n].P).reshape(-1, 3, 3) for n in names]); A = np.concatenate([T] + [np.array(m.P).reshape(-1, 3, 3) for m in L]) - O; w = B + "work/"
    np.savez(w + "ao_in.npz", T=A - [0, low, 0]); r = subprocess.run([holy_lion30.BL, "-b", "-P", os.path.join(os.path.dirname(os.path.abspath(__file__)), "ch30_ao.py"), "--", w + "ao_in.npz", w + "ao.npy"], capture_output=True, text=True)
    if r.returncode or "Error" in r.stderr: raise SystemExit(r.stderr[-900:])
    a = np.load(w + "ao.npy").reshape(-1); i = 0; os.remove(w + "ao_in.npz"); os.remove(w + "ao.npy")
    for n in names:
        q = len(M[n].P); lo = dict(E=.66, N=.62, W=.85)[p.k]; v = lo + (1 - lo) * np.clip(a[i:i + q] * 1.12, 0, 1); i += q
        if n[-1] not in "GC": M[n].C = [tuple(int(t * x) for t in c[:3]) + tuple(c[3:]) for x, c in zip(v, M[n].C)]


if __name__ == "__main__":
    ks = [k for k in "ENW" if k in sys.argv[1:]] or list("ENW"); parts, lions, boxes = [], [], {}; first = None; tot = {}
    for k in ks:
        p, M, L = build(k); M = {n: M[n] for n in sorted(M)}; LM = [lion(p, *q) for q in L]
        if "fast" not in sys.argv: shade(p, M, LM)
        parts += [("SS31_%s_%s" % (k, n), m) for n, m in M.items()]; tot[k] = sum(m.tris for m in M.values())
        for m, q in zip(LM, L): lo, hi = map(np.array, m.box()); lions.append(dict(side=k, c=((lo + hi) / 2).round(3).tolist(), scale=q[3], out=p.out.round(5).tolist(), tris=m.tris)); first = first or m
    # one lion mesh for all six: written looking along +z at scale 1, middle at its own centre
    from holy_kit30 import Frame
    m = Mesh(); holy_lion30.put(m, Frame((0, 0, 0), (0, 1))); parts.append(("SS31_LION", m)); os.makedirs(os.path.dirname(GLB), exist_ok=True); info = write_glb(GLB, parts, "shwedagon_stairs31.py"); check_glb(GLB, info)
    base = np.array(info["SS31_LION"]["centre"])
    for l, q in zip(lions, [(k, *x) for k in ks for x in gate(k).LIONS]):
        f = Place(q[0]).f; l["c"] = (f.P(q[1], q[2], q[3]) + (f.E * base[0] + f.D * base[2] + np.array([0, base[1], 0])) * q[4]).round(3).tolist()
    new = [dict(n=n, c=[round(v, 3) for v in i["centre"]], s=[round(v, 3) for v in i["size"]], tris=i["tris"]) for n, i in info.items()]
    for q in new: print(q["n"], q["tris"], [round(v) for v in q["s"]])
    n = sum(tot.values()) + sum(l["tris"] for l in lions); print("per side", tot, "placed triangles", n, "placed meshes", len(new) - 1 + len(lions))
    P = B + "place.json"; d = json.load(open(P)) if os.path.exists(P) else {}
    d.update(new=new, lions=lions, triangles_placed=n, sides={k: dict(origin=list(Place(k).O), out=Place(k).out.round(6).tolist()) for k in ks}); json.dump(d, open(P, "w"), indent=1)
