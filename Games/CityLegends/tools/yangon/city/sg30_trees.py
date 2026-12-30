"""sg30_trees.py: where trees go on the hill beside the south stair -> "trees" in build/famous30/shwedagon/place.json. Positions only: the game clones its own tree (ot1).
Keeps clear of the stair, forecourt, houses, roads and pavements, the trees that stand already, and the view of the stupa from Shwedagon Pagoda Road."""
import json, math, os, random, re
import numpy as np
from matplotlib.path import Path
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..")); B = ROOT + "/build/famous30/shwedagon/"
O = np.array([33314.9, 38058.8]); D = np.array([.2656, .9641]); D /= np.linalg.norm(D); E = np.array([D[1], -D[0]]); KIT = 55.0      # the kit tree is 55 studs wide at scale 1
z = np.load(ROOT + "/build/city_1to1/terrain_P7_state.npz"); H, og = z["H"], z["origin"]; ground = lambda p: float(H[tuple(np.round((p - og) / 4).astype(int))])
near = lambda q: np.hypot(*(np.array(q).mean(0) - O)) < 1100
houses = [np.array(p["poly"], float) for p in json.load(open(ROOT + "/build/city_1to1/buildings_P7/plots.json")) if near(p["poly"])]
road = Path(np.array(json.load(open(B + "work/roads_free.json")), float)); A = math.radians(17)
old = [(33065.66 + 3 * (e * math.cos(A) - n * math.sin(A)), 37182.89 - 3 * (e * math.sin(A) + n * math.cos(A))) for e, n in (map(float, m.split()[:2]) for m in re.findall(r"I\|HillTree\|([^\n]+)", open(ROOT + "/build/landmarks/shwedagon/ShwData.luau", encoding="utf8").read()))]
STUPA = np.array([33065.66, 37182.89]); EYES = [np.array(p) for p in ((33385., 38200.), (33432., 38350.), (33480., 38500.))]


def edge(p, q): d = np.roll(q, -1, 0) - q; t = np.clip(((p - q) * d).sum(1) / ((d * d).sum(1) + 1e-9), 0, 1); return np.hypot(*(q + d * t[:, None] - p).T).min()


def tall(p, y, h):
    """highest a tree may be here: from the road the gold stupa shows above it"""
    m = h
    for e in EYES:
        v = STUPA - e; L = np.hypot(*v); s = (p - e) @ v / L; off = abs((p - e) @ np.array([v[1], -v[0]]) / L)
        if 0 < s < L and off < 130 * s / L + 30: m = min(m, 108 + (200 - 108) * s / L - y)      # sight line to the foot of the bell
    return m


def main():
    R = random.Random(30); out = []; want = [(-46, 46, -150, 6, 46), (-95, 80, -190, 0, 40)]
    for e0, e1, d0, d1, n in want:
        got = 0
        for _ in range(9000):
            e, d = R.uniform(e0, e1), R.uniform(d0, d1); s = R.uniform(.72, 1.12); w = KIT * s; r = w / 6            # crown half width in metres
            if abs(e) < 10.2 + r * .62 or (abs(e) < 13 + r and d > -14) or (11 < e < 25 and d > -7 - r * .5): continue
            p = O + 3 * (E * e + D * d); y = ground(p); h = w * R.uniform(1.0, 1.25)
            if road.contains_point(p, radius=0) or edge(p, road.vertices) < w * .36: continue
            if any(Path(q).contains_point(p) or edge(p, q) < w * .34 for q in houses): continue
            if any(math.dist(p, q) < w * .40 for q in old) or any(math.dist(p, (t["x"], t["z"])) < (w + t["crown"]) * .30 for t in out): continue
            m = tall(p, y, h)
            if m < h * .55 or m < 30: continue
            if m < h: s *= m / h; w *= m / h; h = m
            out.append(dict(x=round(float(p[0]), 1), y=round(y - .4, 1), z=round(float(p[1]), 1), scale=round(s, 2), crown=round(w, 1), height=round(h, 1), yaw=R.randrange(360), row=1 if n == 46 else 2)); got += 1
            if got >= n: break
    f = B + "place.json"; j = json.load(open(f)); j["trees"] = out; json.dump(j, open(f, "w"), indent=1); print(len(out), "trees; near row", sum(t["row"] == 1 for t in out))


if __name__ == "__main__": main()
