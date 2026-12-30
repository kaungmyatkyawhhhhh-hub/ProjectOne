"""bogyoke30.py (31 Dec 2026): the 146 m front range of Bogyoke Aung San Market on Bogyoke Road, from build/famous30/bogyoke/real.

    python bg30_tex.py; python bogyoke30.py [quick]; python bg30_halls.py   -> imports/sync/landmarks/bg30/{new,halls}.glb + build/famous30/bogyoke/place.json

Heights count from the floor (y 0); tools/yangon/Bogyoke30.luau measures the ground and adds it. 3 studs a metre."""
import json, os, subprocess, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from bg30_tower import *
from glb import write_glb, check_glb
ROOT = os.path.join(HERE, "..", "..", ".."); OUT = os.path.join(ROOT, "imports/sync/landmarks/bg30"); B = os.path.join(ROOT, "build/famous30/bogyoke"); os.makedirs(OUT, exist_ok=True)
A_, D_, G_ = ("A", 16.4), ("D", 11.1), ("G", 16.3); HALF = [A_, D_, A_, D_, G_, D_, A_, D_, A_]; END = 220.0; W = END - 8

for s in (1, -1):
    x0, x1 = (28.0, 154.3) if s > 0 else (-154.3, -28.0); run(F, x0, HALF); g = x0 + 55.0
    for a, b in ((x0, g), (g + 16.3, x1)): roofs([(a, 0), (b, 0)])
    # the corner: one arch to the front, then round the end of the range
    a, b = (201.0, END) if s > 0 else (-END, -201.0); low(F, a, b, "A"); up(F, a, b, "A"); post(F, s * 218.9)
    e = Edge((END, 0), (END, -40)) if s > 0 else Edge((-END, -40), (-END, 0)); x = 0
    for k, w in (("A", 14.5), ("D", 11.0), ("A", 14.5)): low(e, x, x + w, k); up(e, x, x + w, k, None, 8 if s > 0 and x == 0 else 0, 8 if s < 0 and x > 20 else 0); x += w; x < 39 and post(e, x)
    roofs([(201.0, 0), (END, 0), (END, -40.1)] if s > 0 else [(-END, -40.1), (-END, 0), (-201.0, 0)])
    upper(F, *sorted((s * 22.6, s * W)), 14); upper(Edge((W + 8, -8), (W + 8, -40)) if s > 0 else Edge((-W - 8, -40), (-W - 8, -8)), 0, 32, 2)
    main_roof(*sorted((s * 20.0, s * (W + 3))), s); back(*(((END, -40), (22.6, -40)) if s > 0 else ((-22.6, -40), (-END, -40))), 12); flank(s); block(s)
    q = Edge((0, -39.9), (100, -39.9)); q.face("WAL", *sorted((s * 212, s * 219.9)), 0, V0, 28.3, None, SHADE)     # closes the walk at the back corner
gate(); tower(); M['WAL'].extend(M.pop('CRM', Mesh()))                   # the kit closes cornice ends in its own mesh


def split(m, L):
    """halve every edge longer than L, the same way on both sides, so the soft shadow has corners to sit on"""
    o, st = Mesh(), [[(m.P[i], m.N[i], m.U[i], m.C[i]) for i in m.T[j:j + 3]] for j in range(0, len(m.T), 3)]; mid = lambda a, b: tuple(tuple((p + q) / 2 for p, q in zip(x, y)) for x, y in zip(a, b))
    while st:
        t = st.pop(); d = [round(math.dist(t[i][0], t[(i + 1) % 3][0]), 3) for i in range(3)]; i = d.index(max(d))
        if d[i] > L: a, b, c = t[i], t[(i + 1) % 3], t[(i + 2) % 3]; h = mid(a, b); st += [[a, h, c], [h, b, c]]; continue
        o.tri(*[v[0] for v in t], *[v[2] for v in t], t[0][3], [v[1] for v in t])
    return o


def bake():
    """soft shadow into the corner colours (ch30_ao.py)"""
    Ks = [k for k in sorted(M) if k not in ("LIT", "RAL")]; w = B + "/work"; np.savez(w + "/ao.npz", T=np.concatenate([np.array(M[k].P, float).reshape(-1, 3, 3) - (K.O[0], 0, K.O[1]) for k in Ks]))
    subprocess.run(["C:/Program Files/Blender Foundation/Blender 3.6/blender.exe", "-b", "-P", HERE + "/ch30_ao.py", "--", w + "/ao.npz", w + "/ao.npy"], capture_output=True, check=True); A = np.load(w + "/ao.npy").reshape(-1); i = 0
    for k in Ks:
        m, lo = M[k], .85 if k == "ART" else .74
        for j in range(len(m.C)): f = 1 if m.P[j][1] > 71 else lo + (1 - lo) * min(1, A[i] * 1.12); m.C[j] = tuple(int(c * f) for c in m.C[j]); i += 1


M["WAL"] = split(M["WAL"], 11)
if "quick" not in sys.argv: bake()
w = M.pop("WAL"); M["WAL1"], M["WAL2"] = Mesh(), Mesh()       # two halves, west and east, so each stays under 18,000 triangles
for i in range(0, len(w.T), 3):
    j = w.T[i:i + 3]; P = [w.P[x] for x in j]; u = sum(p[0] - K.O[0] for p in P) / 3 * math.cos(K.A0) + sum(p[2] - K.O[1] for p in P) / 3 * math.sin(K.A0); M["WAL1" if u < 0 else "WAL2"].tri(*P, *[w.U[x] for x in j], w.C[j[0]], [w.N[x] for x in j])
    M["WAL1" if u < 0 else "WAL2"].C[-3:] = [w.C[x] for x in j]
named, place = [], {"origin": [K.O[0], 0, K.O[1]], "yaw_deg": math.degrees(K.A0), "new": []}
for k, m in sorted(M.items()): lo, hi = m.box(); named.append(("BG30_" + k, m)); place["new"].append(dict(n="BG30_" + k, k=k, c=[(p + q) / 2 for p, q in zip(lo, hi)], s=[q - p for p, q in zip(lo, hi)], t=m.tris))
SOLID = [(28, END, BOT, 40, -40, -3.4), (-END, -28, BOT, 40, -40, -3.4), (10, 28, BOT, 58, -48, 0), (-28, -10, BOT, 58, -48, 0), (-10, 10, 15.5, 70, -48, 0)] + [(s * 177.65 - 23.4, s * 177.65 + 23.4, BOT, 40, -3.4, .6) for s in (-1, 1)]
x = [28.0]
for k, w in HALF: x.append(x[-1] + w)
for s in (-1, 1):                                            # the wall between the openings, open arches
    p = 28.0
    for i, (k, w) in enumerate(HALF): c, h = (x[i] + x[i + 1]) / 2, dict(A=4.5, D=1.95, G=4.8)[k]; SOLID.append((*sorted((s * p, s * (c - h))), BOT, 9.9, -3.4, .1)); p = c + h
    SOLID += [(*sorted((s * p, s * 154.3)), BOT, 9.9, -3.4, .1), (*sorted((s * 28, s * 154.3)), 9.9, 18.2, -3.4, .1), (*sorted((s * 201, s * END)), BOT, 18.2, -3.4, .1)]
place["boxes"] = [[*world(((a + b) / 2, (y0 + y1) / 2, (c + d) / 2)), b - a, y1 - y0, d - c] for a, b, y0, y1, c, d in SOLID]
info = write_glb(os.path.join(OUT, "new.glb"), named, "bogyoke30.py"); json.dump(place, open(B + "/place.json", "w"), indent=1)
print({p["k"]: p["t"] for p in place["new"]}, "all", sum(p["t"] for p in place["new"]), "boxes", len(place["boxes"])); print("read back:", check_glb(os.path.join(OUT, "new.glb"), info))
