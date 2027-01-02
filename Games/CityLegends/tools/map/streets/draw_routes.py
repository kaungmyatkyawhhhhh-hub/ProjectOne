"""draw_routes.py: pictures of routes of the last test (routes.json): grey = built streets, blue = yesterday's line, green = the new one, orange = its
small streets, red = against the traffic.   python draw_routes.py [numbers]   without numbers: six that differ most in different ways"""
import json, math, os, sys
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt, numpy as np
from matplotlib.collections import LineCollection
HERE = os.path.dirname(os.path.abspath(__file__)); G = json.load(open(HERE + "/graph.json"))["pieces"]; R = json.load(open(HERE + "/routes.json"))
main = [np.array(g["p"])[:, [0, 2]] for g in G if g["kind"] == "main"]; small = [np.array(g["p"])[:, [0, 2]] for g in G if g["kind"] in ("small", "mouth")]
def gain(r, n="new"): return (r["t0"] - r[n]["t"]) if r["old"] and r.get(n) else -1
both = [(i, r) for i, r in enumerate(R) if r["old"] and r.get("new")]
def inner(r): return any(a > 5 and b < len(r["new"]["p"]) - 5 for a, b in r["new"]["small"])
pick = [int(x) for x in sys.argv[1:]]
if not pick:
    new = [x for x in both if x[1]["what"] == "new"]; cut = sorted([x for x in new if inner(x[1])], key=lambda x: -gain(x[1])); fire = sorted([x for x in both if x[1].get("fire") and x[1]["fire"]["against"]], key=lambda x: x[1]["fire"]["t"] - x[1]["new"]["t"])
    pick = [cut[0][0], cut[len(cut) // 3][0], cut[-1][0], max([x for x in new if not inner(x[1]) and x[1]["new"]["small"]], key=lambda x: gain(x[1]))[0], fire[0][0], fire[1][0]]
for k, i in enumerate(pick):
    r = R[i]; n = "fire" if r.get("fire") and r["fire"]["against"] else "new"; o, w = np.array(r["old"]["p"]), np.array(r[n]["p"]); al = np.vstack([o, w, [r["pair"][:3]], [r["pair"][5:8]]])
    lo, hi = al[:, [0, 2]].min(0) - 250, al[:, [0, 2]].max(0) + 250; size = (hi - lo) / max(hi - lo) * 13; fig, ax = plt.subplots(figsize=np.maximum(size, 5)); wide = max(hi - lo)
    ax.add_collection(LineCollection(small, colors="#c9c9c9", lw=min(1.2, 4000 / wide))); ax.add_collection(LineCollection(main, colors="#8a8a8a", lw=1.3))
    ax.plot(o[:, 0], o[:, 2], color="#2f6fe0", lw=6, alpha=.45, solid_capstyle="round"); ax.plot(w[:, 0], w[:, 2], color="#12a150", lw=2.6)
    for key, c in (("small", "#ff8a00"), ("against", "#e01b1b")):
        for a, b in r[n][key]: ax.plot(w[a - 1:b, 0], w[a - 1:b, 2], color=c, lw=3.4)
    ax.plot(*[[r["pair"][0]], [r["pair"][2]]], "ko", ms=8); ax.plot(*[[r["pair"][5]], [r["pair"][7]]], "k*", ms=15); ax.set_xlim(lo[0], hi[0]); ax.set_ylim(hi[1], lo[1]); ax.set_aspect("equal"); ax.axis("off")
    ax.set_title(f"way {i} ({r['what']}): yesterday {r['t0']:.0f} s, now {r[n]['t']:.0f} s" + (f" (not against the traffic: {r['new']['t']:.0f} s)" if n == "fire" else "") + "\nblue = yesterday, green = now, orange = small streets, red = against the traffic; dot = start, star = goal", fontsize=10)
    fig.tight_layout(); fig.savefig(f"{HERE}/route_{k + 1}.png", dpi=80); plt.close(fig); print(k + 1, i, r["what"], round(r["t0"]), round(r["new"]["t"]), n, round(r[n]["t"]), r[n]["small"], r[n]["against"])
