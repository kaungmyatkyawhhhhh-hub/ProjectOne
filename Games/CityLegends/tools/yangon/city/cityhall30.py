"""cityhall30.py (31 Dec 2026, owner: "famous buildings should get exact identical looks as real life"): Yangon City Hall from
the photos in build/famous30/cityhall/real (NOTES.md there has the counts and heights).

    python ch30_tex.py; python cityhall30.py    -> imports/sync/landmarks/ch30/new.glb + build/famous30/cityhall/place.json

A ring round the courtyard: 5 + 5 lattice bays to the park, a concave corner to Sule with 3, west 9, east 10 (length), plain back.
Frame and tools: ch30_kit.py; walls: ch30_walls.py; towers and roofs: ch30_top.py. World studs, 3 a metre."""
import json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from ch30_kit import *
from ch30_walls import *
from ch30_top import *
from glb import write_glb, check_glb
ROOT = os.path.join(HERE, "..", "..", ".."); OUT = os.path.join(ROOT, "imports/sync/landmarks/ch30")

FOOT = [(.5, -6), ("ORN", "plinth"), (.5, 2.8), ("WAL", None), (0, 3.3)]
PETAL = [(0, 13.8), ("WAL", None), (.45, 13.95), ("ORN", "petal"), (.45, 16.95), ("WAL", None), (.95, 17.1), ("WAL", None), (.95, 17.55), ("WAL", None), (0, 17.75)]
SLAB = [(0, 45.2), ("WAL", None), (.7, 45.4), ("WAL", None), (.7, 46.3), ("WAL", None), (3.3, 46.8), ("ORN", "slab"), (3.3, 48.6), ("CRS", None), (0, 49.2)]
FRIEZE = [(0, 55.6), ("WAL", None), (.55, 55.7), ("ORN", "mould"), (.55, 57.4), ("WAL", None), (.2, 57.45), ("ORN", "frieze"), (.2, 61.5), ("WAL", None), (.65, 61.6), ("WAL", None), (.65, 62.1), ("CRS", None), (-1.4, 62.15), ("WAL", None), (-1.4, 59.5)]
CROWN = FRIEZE[:-4] + [("WAL", None), (.65, 62.1), ("ORN", "crown"), (.65, 65.0), ("CRS", None), (-.6, 65.05), ("WAL", None), (-.6, 60)]


def lift(prof, dy): return [(p[0], p[1] + dy) if not isinstance(p[0], str) else p for p in prof]


def arc(a, b, sag, W):
    """points on a curve from a to b that bows into the building, at the shares W of its length"""
    a, b = np.array(a, float), np.array(b, float); u = (b - a) / np.linalg.norm(b - a); n = np.array([-u[1], u[0]]); L = np.linalg.norm(b - a); t, out = 0, []
    for w in [0] + list(W): t += w / sum(W); out.append(tuple(a + u * L * t - n * sag * 4 * t * (1 - t)))
    return out


def wing(a, b, n):
    e = Edge(a, b); w = e.L / n; loggia(e, [(i + .5) * w for i in range(n)], w)
    for i in range(n): bay(e, i * w, (i + 1) * w)
    for i in range(n + 1):
        for s in (-1.25, 1.25):
            x = i * w + s
            if .5 < x < e.L - .5: bracket(e, x)
        if i < n:
            x = (i + .5) * w; tri("CRS", e.P(x - 1.7, 3.1, 48.62), e.P(x + 1.7, 3.1, 48.62), e.P(x, 3.0, 49.9), e.N); tri("CRS", e.P(x - 1.7, 3.0, 48.62), e.P(x + 1.7, 3.0, 48.62), e.P(x, 2.9, 49.9), -e.N)
    sweep([a, b], SLAB)


def corner_end(p, q, off):
    """the narrow ends of the Sule face"""
    e = Edge(p, q); c = e.L / 2 + off; ground(e, 0, e.L, (c - 1.7, c + 1.7, 3.8, 11.0), False)
    e.face("WAL", 0, c - 2.6, 0, 17.6, 45.3); e.face("WAL", c + 2.6, e.L, 0, 17.6, 45.3); h = stack(e, c, 2.6, 0, False); top_window(e, 0, e.L, h)
    for x in (2.2, e.L - 2.2): bracket(e, x)


# ---------------------------------------------------------------- outside walls, in walking order: west, Sule corner, front, east, back
A, B = (-195.7, -67.2), (-144.6, -21.7); ARC = arc(A, B, 1.7, [13.2, 14.2, 14.2, 14.2, 13.2])
WEST = [(-198.6, -236), (-201.2, -233.2), (-201.2, -216.8), (-198.6, -214), (-198.6, -89), (-201.2, -86.2), (-201.2, -70.2), (-199.2, -66.8)]
LEFT = WEST + ARC + [(-144.9, -18.0), (-141.2, -15.5), (-124.2, -15.5), (-121.4, -18.1), (-49.5, -18.1)]
RIGHT = [(49.5, -18.1), (121.6, -18.1), (124.4, -15.5), (138.3, -15.5), (141.5, -17.5), (159.2, -35.2), (161.2, -38.4), (161.2, -56.4), (158.6, -59.2), (158.6, -197), (161.2, -199.8), (161.2, -215.2), (158.6, -218)]
BACK = [(158.6, -218), (158.6, -255), (-198.6, -255), (-198.6, -236)]
for path in (LEFT, RIGHT):
    for prof in (FOOT, PETAL, FRIEZE): sweep(path, prof, caps=(prof is FRIEZE, prof is FRIEZE))
PIERS = {(-201.2, -233.2), (-201.2, -86.2), (-141.2, -15.5), (124.4, -15.5), (161.2, -38.4), (161.2, -199.8)}
WINGS = {(-198.6, -214): 9, (-121.4, -18.1): 5, (49.5, -18.1): 5, (158.6, -59.2): 10}
for path in (LEFT, RIGHT):
    for p, q in zip(path, path[1:]):
        if p in PIERS: pier(Edge(p, q))
        elif p in WINGS: wing(p, q, WINGS[p])
        elif p in ARC and q in ARC: (corner_end(p, q, .8) if p == ARC[0] else corner_end(p, q, -.8) if q == ARC[-1] else wing(p, q, 1))
        elif p == (141.5, -17.5): wing(p, q, 1)
        else: blank(Edge(p, q))
M_ = ARC[:]; sweep(ARC[:2], SLAB); sweep(ARC[-2:], SLAB)
sweep(BACK, FOOT, caps=(0, 0)); sweep(BACK, PETAL, caps=(0, 0))
sweep(BACK, SLAB[:-2] + [("CRS", None), (.3, 49.0), ("WAL", None), (.3, 51.6), ("CRS", None), (-1.0, 51.65), ("WAL", None), (-1.0, 47.3)], caps=(1, 1))
for (p, q), n in zip(zip(BACK, BACK[1:]), (2, 20, 1)): back(Edge(p, q), n)
import ch30_mid                                    # the middle block, porch, roofs, courtyard

# ---------------------------------------------------------------- write
def bake():
    """soft shadow into the corner colours; pictures of rooms, lit rooms and the rail stay as they are"""
    import subprocess
    W = os.path.join(ROOT, "build/famous30/cityhall/work"); K = [k for k in sorted(M) if k not in ("LIT", "LTH", "RLG")]
    np.savez(W + "/ao.npz", T=np.concatenate([np.array(M[k].P, float).reshape(-1, 3, 3) - (O[0], Y0, O[1]) for k in K]))
    subprocess.run(["C:/Program Files/Blender Foundation/Blender 3.6/blender.exe", "-b", "-P", HERE + "/ch30_ao.py", "--", W + "/ao.npz", W + "/ao.npy"], capture_output=True, check=True)
    A = np.load(W + "/ao.npy").reshape(-1); i = 0
    for k in K:
        m = M[k]; low = .75 if k == "WIN" else .6
        for j in range(len(m.C)): m.C[j] = (int(255 * (low + (1 - low) * min(1, A[i] * 1.12)) * (m.C[j][0] / 255) ** .5),) * 3; i += 1


bake()
named, place = [], {"origin": [O[0], Y0, O[1]], "yaw_deg": math.degrees(A0), "new": []}
def halves(k, m):
    """a mesh over 17,000 triangles goes in two pieces: west and east of the middle"""
    if m.tris < 17000: return [(k, m)]
    out = [(k, type(m)()), (k + "E", type(m)())]
    for i in range(0, len(m.T), 3): q = out[int(sum(m.P[i + j][0] for j in range(3)) / 3 > O[0])][1]; q.tri(*m.P[i:i + 3], *m.U[i:i + 3], (255, 255, 255)); q.C[-3:] = m.C[i:i + 3]
    return out


for k, m in [p for k_, m_ in sorted(M.items()) for p in halves(k_, m_)]:
    lo, hi = m.box(); n = "CH30_" + k; named.append((n, m)); place["new"].append(dict(n=n, k=k, c=[(a + b) / 2 for a, b in zip(lo, hi)], s=[b - a for a, b in zip(lo, hi)], t=m.tris))
info = write_glb(os.path.join(OUT, "new.glb"), named, "cityhall30.py"); place["boxes"] = [[*world(((a + b) / 2, (y0 + y1) / 2, (c + d) / 2)), b - a, y1 - y0, d - c] for a, b, y0, y1, c, d in ch30_mid.SOLID]
json.dump(place, open(os.path.join(ROOT, "build/famous30/cityhall/place.json"), "w"), indent=1)
print({p["k"]: p["t"] for p in place["new"]}, "all", sum(p["t"] for p in place["new"])); print("read back:", check_glb(os.path.join(OUT, "new.glb"), info))
