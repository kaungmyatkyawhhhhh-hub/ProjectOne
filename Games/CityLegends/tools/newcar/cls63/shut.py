"""Doors shut: does light come through a gap?  blender -b --factory-startup -P shut.py -- <car.npz>
The whole car (doors file + the parts it leaves alone); level and sloping rays against the side every 1.5 mm along the shut lines; a ray that reaches 25 cm deep went through."""
import sys, numpy as np
from mathutils.bvhtree import BVHTree
from mathutils import Vector
Z = np.load(sys.argv[sys.argv.index("--") + 1]); game = {k[5:-2] for k in Z.files if k.startswith("game/") and k.endswith("/p")}; have = {g.split("__")[-1] for g in game}
T = [Z["game/" + g + "/p"] for g in game] + [Z[k] for k in Z.files if k.startswith("src/") and k.endswith("/p") and k[4:-2].split(":")[0] not in have]; T = np.concatenate(T).astype(float); bv = BVHTree.FromPolygons(T.reshape(-1, 3).tolist(), np.arange(len(T) * 3).reshape(-1, 3).tolist(), all_triangles=True); print("SHUT tris", len(T))
for s in (1, -1):
    bad = {}; n = 0
    for y in np.concatenate([np.arange(-.88, -.76, .0015), np.arange(.24, .40, .0015), np.arange(1.0, 1.46, .003)]):
        for z in np.arange(.27, .985, .02):
            if np.hypot(y - 1.437, z - .331) < .43: continue                  # the wheel arch is open
            for dy, dz in ((0, 0), (.5, 0), (-.5, 0), (0, -.35)):
                d = Vector((-s, dy, dz)).normalized(); o = Vector((s * .92, y, z)) - d * .6; h = bv.ray_cast(o, d); n += 1
                if h[0] is None or abs(h[0].x) < .67 or h[0].x * s < 0: k = (round(y, 2), round(z, 1)); bad[k] = bad.get(k, 0) + 1
    for y in np.arange(-.80, 1.40, .02):
        for z in np.arange(.27, .36, .0015):
            if np.hypot(y - 1.437, z - .331) < .43: continue
            for dz in (0, .3, -.3):
                d = Vector((-s, 0, dz)).normalized(); o = Vector((s * .90, y, z)) - d * .6; h = bv.ray_cast(o, d); n += 1
                if h[0] is None or abs(h[0].x) < .67 or h[0].x * s < 0: k = (round(y, 1), round(z, 2)); bad[k] = bad.get(k, 0) + 1
    print("SHUT", "left" if s > 0 else "right", "rays", n, "through", sum(bad.values()), sorted(bad.items(), key=lambda q: -q[1])[:12])
