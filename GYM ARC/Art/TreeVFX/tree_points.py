"""Tree VFX: the exact bulb / bauble / star positions of the Winter Yard tree, recomputed from
../XmasTree/build_tree.py (same maths, no Blender). Blender units = studs, origin = trunk centre on the ground,
Z up. Writes tree_points.json (Blender coords) for the TreeFX client."""
import json, math, os
HERE = os.path.dirname(os.path.abspath(__file__))
GROUND = 559; S = 30.68 / (GROUND - 11); Z = lambda y: (GROUND - y) * S
TIERS = [(118, 40, 166, 72), (169, 54, 250, 103), (253, 86, 339, 139), (341, 107, 439, 181), (441, 155, 500, 190)]
SEG = 10
tips = []
for t, (yt, rt, yb, rb) in enumerate(TIERS):
    rot = (t % 2) * math.pi / SEG
    if t: yt, rt = yt - 16, rt * 0.86
    zt, zb = Z(yt), Z(yb)
    for i in range(SEG):
        if i % 2: continue
        a = rot + 2 * math.pi * i / SEG
        f = 0.78
        rr, zz = (rt + (rb - rt) * f) * S, zt + (zb - zt) * f
        tips.append((rr * math.cos(a), rr * math.sin(a), zz, t))
kinds = ["Red", "Gold", "Silver"]
baubles = []
for k, (x, y, z, t) in enumerate(tips):
    n = math.hypot(x, y); dx, dy = x / n, y / n
    baubles.append({"p": [x - dx * 0.15, y - dy * 0.15, z], "kind": kinds[k % 3], "out": [dx, dy, 0]})
z0, z1 = Z(140), Z(490)
def surf_r(z):
    y = GROUND - z / S
    for (yt, rt, yb, rb) in TIERS:
        if yt <= y <= yb: return (rt + (rb - rt) * (y - yt) / (yb - yt)) * S + 0.15
    return 60 * S
N = 48; path = []
for i in range(N + 1):
    f = i / N; z = z0 + (z1 - z0) * f; a = f * 4 * 2 * math.pi; r = surf_r(z)
    path.append((r * math.cos(a), r * math.sin(a), z))
bulbs, acc, last = [], 0.0, None
for p in path:
    if last is not None: acc += math.dist(p, last)
    last = p
    if acc >= 2.4:
        acc = 0.0
        n = math.hypot(p[0], p[1])
        bulbs.append([p[0] + p[0] / n * 0.12, p[1] + p[1] / n * 0.12, p[2]])
star = [0, 0, Z(69)]
cx = sum(b[0] for b in bulbs) / len(bulbs); cy = sum(b[1] for b in bulbs) / len(bulbs); cz = sum(b[2] for b in bulbs) / len(bulbs)
print("bulbs", len(bulbs), "centroid", round(cx, 3), round(cy, 3), round(cz, 3))
print("baubles", len(baubles), "star", star)
json.dump({"bulbs": bulbs, "baubles": baubles, "star": star, "topR": TIERS[0][1] * S}, open(os.path.join(HERE, "tree_points.json"), "w"))
