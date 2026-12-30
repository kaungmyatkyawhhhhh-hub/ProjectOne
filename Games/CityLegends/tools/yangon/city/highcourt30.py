"""highcourt30.py (31 Dec 2026, owner: "famous buildings should get exact identical looks as real life"): Yangon's old High Court from the
photos in build/famous30/highcourt/real (NOTES.md there: counts, heights, colours).

    python hc30_tex.py; python highcourt30.py [quick]   -> imports/sync/landmarks/hc30/new.glb + build/famous30/highcourt/place.json

A ring of three storeys round a courtyard. West (park): the clock tower; east (Pansodan): gabled middle and striped porch.
hc30_kit.py tools, hc30_walls.py bays, hc30_tower.py tower, hc30_mid.py east middle, roofs, courtyard. 3 studs a metre."""
import json, os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from hc30_kit import *
from hc30_walls import flank
from hc30_corner import section, side, cupola
import hc30_tower, hc30_mid
from glb import write_glb, check_glb
ROOT = os.path.join(HERE, "..", "..", ".."); OUT = os.path.join(ROOT, "imports/sync/landmarks/hc30"); W = os.path.join(ROOT, "build/famous30/highcourt/work"); os.makedirs(OUT, exist_ok=True)

# plan (OpenStreetMap o2409553, turned frame); the corner sections stand 2 studs in front of the flanks
WF, EF, NF, SF = -144.4, 116.5, -115.0, 123.0; WS, ES, NS, SS = WF - 2, EF + 2, -127.4, 131.3
flank((WF, TC_ := hc30_tower.TC + 22), (WF, 68.6), 5, 2); flank((WF, -67.2), (WF, hc30_tower.TC - 22), 4, 1)          # west: 5 bays south of the tower, 4 north
section((WS, NS), (WS, -67.2), True); section((WS, 68.6), (WS, SS), False)
flank((EF, -19.2), (EF, -68.8), 5, 2); flank((EF, 74.9), (EF, 22.2), 5, 2)                                              # east: 5 + 5 round the middle
section((ES, SS), (ES, 74.9), True); section((ES, -68.8), (ES, NS), False)
section((WS, SS), (-76.4, SS), True, True); section((50.1, SS), (ES, SS), False, True); side((-76.4, SF), (50.1, SF), 12)
section((ES, NS), (50.0, NS), True, True); section((-77.0, NS), (WS, NS), False, True); side((50.0, NF), (-77.0, NF), 12)
for u in (WS + 7.1, ES - 7.1):
    for v in (NS + 7.1, SS - 7.1): cupola((u, v))
hc30_tower.west(); hc30_mid.east(); hc30_mid.roofs(); hc30_mid.yard()


def bake():
    """soft shadow into the corner colours (ch30_ao.py, the City Hall method); pictures of windows get less of it"""
    Ks = [k for k in sorted(M) if k != "LIT"]; np.savez(W + "/ao.npz", T=np.concatenate([np.array(M[k].P, float).reshape(-1, 3, 3) - (O[0], Y0 - 2.4, O[1]) for k in Ks]))
    subprocess.run(["C:/Program Files/Blender Foundation/Blender 3.6/blender.exe", "-b", "-P", HERE + "/ch30_ao.py", "--", W + "/ao.npz", W + "/ao.npy"], capture_output=True, check=True); A = np.load(W + "/ao.npy").reshape(-1); i = 0
    for k in Ks:
        m, low = M[k], .88 if k == "WIN" else .74
        for j in range(len(m.C)): f = low + (1 - low) * min(1, A[i] * 1.12); m.C[j] = tuple(int(c * f) for c in m.C[j]); i += 1


if "quick" not in sys.argv: bake()


def parts(k, m):
    """at most 17,000 triangles a mesh: split into north and south (or more slices)"""
    n = -(-m.tris // 15000)
    if n < 2: return [(k, m)]
    Z = [sum(m.P[i + j][2] for j in range(3)) / 3 for i in range(0, len(m.T), 3)]; cut = np.quantile(Z, [j / n for j in range(1, n)]); out = [(k + "ABCDEF"[j], Mesh()) for j in range(n)]
    for t, i in enumerate(range(0, len(m.T), 3)): q = out[int(np.searchsorted(cut, Z[t]))][1]; q.tri(*m.P[i:i + 3], *m.U[i:i + 3], W_); q.C[-3:] = m.C[i:i + 3]
    return out


named, place = [], {"origin": [O[0], Y0, O[1]], "yaw_deg": math.degrees(A0), "new": []}
for k, m in [p for k_, m_ in sorted(M.items()) for p in parts(k_, m_)]:
    lo, hi = m.box(); n = "HC30_" + k; named.append((n, m)); place["new"].append(dict(n=n, k=k, c=[(a + b) / 2 for a, b in zip(lo, hi)], s=[b - a for a, b in zip(lo, hi)], t=m.tris))
place["boxes"] = [[*world(((a + b) / 2, (y0 + y1) / 2, (c + d) / 2)), b - a, y1 - y0, d - c] for a, b, y0, y1, c, d in hc30_mid.SOLID]
info = write_glb(os.path.join(OUT, "new.glb"), named, "highcourt30.py"); json.dump(place, open(os.path.join(ROOT, "build/famous30/highcourt/place.json"), "w"), indent=1)
print({p["k"]: p["t"] for p in place["new"]}, "all", sum(p["t"] for p in place["new"])); print("read back:", check_glb(os.path.join(OUT, "new.glb"), info))
