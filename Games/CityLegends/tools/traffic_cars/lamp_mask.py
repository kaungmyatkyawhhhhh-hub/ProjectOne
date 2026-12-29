"""The night light of our four traffic cars (29 Dec 2026): which pixels of traffic_atlas.png shine, from the same numbers
build.py draws the lenses with. -> imports/sync/traffic_lamps/traffic_night.png (512, white = lit). One picture for all four:
no parts, no extra draws (client/TrafficLamps puts it on). Also prints where each lens sits on the car, studs from the box middle."""
import json
import numpy as np
import trimesh
from PIL import Image
R = json.load(open('build/traffic_cars/atlas.json'))
W = 1024
m = np.zeros((W, W))
Y, X = np.mgrid[0:W, 0:W]
HEAD = {'head_probox': (44, 43, 38, 34), 'head_hiace': (36, 54, 29, 36), 'head_carry': (46, 88, 38, 40), 'head_bus': (40, 43, 30, 31)}  # the low beam's bowl
TAIL = {'tail_probox': [(.02, .39), (.70, .98)], 'tail_hiace': [(.02, .45)], 'tail_bus': [(.02, .35)]}
for n, (cx, cy, rx, ry) in HEAD.items():
    x0, y0 = R[n][0] * W, R[n][1] * W
    r = np.hypot((X + .5 - x0 - cx) / rx, (Y + .5 - y0 - cy) / ry)
    m = np.maximum(m, np.where(r < 1, .30 + .70 * np.exp(-(r / .45) ** 2), 0) * np.clip((1 - r) / .08, 0, 1))
for n, cells in TAIL.items():
    x0, y0, x1, y1 = [v * W for v in R[n]]
    for a, b in cells:
        u, v = (X + .5 - x0) / (x1 - x0), (Y + .5 - y0) / (y1 - y0)
        ed = np.minimum(np.minimum(u - .04, .96 - u) * (x1 - x0), np.minimum(v - a, b - v) * (y1 - y0))
        q = np.hypot((u - .5) / .5, (v - (a + b) / 2) / ((b - a) / 2))
        m = np.maximum(m, np.clip(ed / 3, 0, 1) * (.32 + .30 * np.exp(-(q / .55) ** 2)))
x0, y0, x1, y1 = [v * W for v in R['tail_carry']]  # (turned a quarter: red is the left half)
ed = np.minimum(np.minimum(X + .5 - x0 - 3, x0 + .48 * (x1 - x0) - X), np.minimum(Y + .5 - y0 - 3, y1 - 3 - Y))
m = np.maximum(m, np.clip(ed / 3, 0, 1) * .5)
im = Image.fromarray((m * 255).astype('uint8')).resize((512, 512), Image.LANCZOS)
im.convert('RGB').save('imports/sync/traffic_lamps/traffic_night.png')
for n, k in (('A_probox', 'probox'), ('C_hiace', 'hiace'), ('D_ybs', 'bus'), ('H_carry', 'carry')):
    s = trimesh.load(f'imports/sync/traffic_cars/Traffic_{n}.glb')
    b = s.bounds; mid = b.mean(0); size = b[1] - b[0]
    print(n, 'box', (size * 3).round(2))
    for part in ('head_', 'tail_'):
        q = R[part + k]; pts = []
        cx = (q[0] + HEAD['head_' + k][0] / W, 1 - q[1] - HEAD['head_' + k][1] / W) if part == 'head_' else None
        for node in s.graph.nodes_geometry:
            T, gn = s.graph[node]; g = s.geometry[gn]
            uv = getattr(g.visual, 'uv', None)
            if uv is None: continue
            P = trimesh.transform_points(g.vertices, T)
            tri, tu = P[g.faces], uv[g.faces]; c = tu.mean(1)
            for vv in (c[:, 1], 1 - c[:, 1]):
                ok = (c[:, 0] > q[0]) & (c[:, 0] < q[2]) & (vv > q[1]) & (vv < q[3])
                if ok.sum() and ok.sum() < 200:
                    p = (tri[ok] - mid) * 3
                    for sd in (-1, 1):
                        z = p[np.sign(p.mean(1)[:, 0]) == sd]
                        if len(z): print('  ', part, node, len(z), 'x %.2f..%.2f y %.2f..%.2f z %.2f..%.2f' % (z[..., 0].min(), z[..., 0].max(), z[..., 1].min(), z[..., 1].max(), z[..., 2].min(), z[..., 2].max()))
                    break
