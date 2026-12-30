"""bg30_halls.py: the four walkable halls of the old market stay, but without the old thin tower and a little shorter, so the real front fits.

    python bg30_halls.py   -> imports/sync/landmarks/bg30/halls.glb (only the meshes that held a piece of the tower) + place.json "halls", "squeeze"
Bogyoke30.luau does the shortening itself: z' = Z0 + (z - Z0) * squeeze for every old part. Run bogyoke30.py first."""
import json, math, os, re, sys
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.join(HERE, "../../.."); sys.path[:0] = [HERE, os.path.join(ROOT, "tools")]
from gltf_io import read_glb, accessor
from glb import Mesh, write_glb, check_glb
O, A, LIMIT = (34982.5, 43388.4), math.radians(2.334), -56.0      # nothing of the halls comes nearer to the road than this (the range ends at -41.6, the tower at -52)
j, b = read_glb(ROOT + "/imports/sync/landmarks/bogyoke_market.glb"); OUT = ROOT + "/imports/sync/landmarks/bg30/halls.glb"
named, halls, north, south, whole = [], [], 1e9, [], []
for m in j["meshes"]:
    p = m["primitives"][0]; n = m["name"]; g = lambda k: np.array(accessor(j, b, p["attributes"][k]), float); c = np.array([int(x) for x in re.findall(r"_(-?\d+)", n)[-6:]], float)[:3] / 100
    P = g("POSITION") * (-1, 1, -1) + c; I = np.array(accessor(j, b, p["indices"])).reshape(-1, 3); T = P[I]; lo, hi = T.min(1), T.max(1)
    t = (lo[:, 0] > 34958.8) & (hi[:, 0] < 34989.5) & (lo[:, 2] > 43380); R = T[~t].reshape(-1, 3); key = n.split("_")[0]; row = dict(k=key, c=c.tolist(), t=len(I), tower=int(t.sum()))
    if len(R): north = min(north, R[:, 2].min()); south.append(R)
    if t.all(): row["gone"] = True
    elif t.any():
        N, U = g("NORMAL") * (-1, 1, -1), g("TEXCOORD_0"); C = g("COLOR_0")[:, :3] if "COLOR_0" in p["attributes"] else np.ones((len(P), 3)); C = C * 255 if C.max() <= 1.001 else C / (257 if C.max() > 256 else 1); o = Mesh()
        for f in I[~t]: o.tri(*[tuple(P[x]) for x in f], *[tuple(U[x]) for x in f], tuple(C[f[0]]), [tuple(N[x]) for x in f]); o.C[-3:] = [tuple(int(min(255, round(q))) for q in C[x]) for x in f]
        row["n"] = "BGH30_%s%d" % (key, len(named)); q = o.box(); row["nc"] = [(x + y) / 2 for x, y in zip(*q)]; row["ns"] = [y - x for x, y in zip(*q)]; named.append((row["n"], o))
    halls.append(row); print(n[:44], "tris", len(I), "tower", int(t.sum()), "y %.0f..%.0f" % (T[t][..., 1].min(), T[t][..., 1].max()) if t.any() else "")
S = np.concatenate(south); s = 1.0
while True:
    z = north + (S[:, 2] - north) * s; v = -(S[:, 0] - O[0]) * math.sin(A) + (z - O[1]) * math.cos(A)
    if v.max() <= LIMIT: break
    s -= .002
pl = json.load(open(ROOT + "/build/famous30/bogyoke/place.json")); pl.update(halls=halls, squeeze=round(s, 3), z0=round(float(north), 2)); json.dump(pl, open(ROOT + "/build/famous30/bogyoke/place.json", "w"), indent=1)
info = write_glb(OUT, named, "bg30_halls.py"); print("squeeze", round(s, 3), "north", round(float(north), 2), "new meshes", len(named), "read back", check_glb(OUT, info))
