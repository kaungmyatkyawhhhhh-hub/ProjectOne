# GYM ARC Gem Mine room (30 Nov 2026): tileable low-poly "faceted rock" colour maps for the cave's Terrain
# (MaterialVariants on Cobblestone = walls, Sandstone = floor, Salt = ceiling; none of the three is used anywhere else).
# Round 2 (ChatGPT + Gemini: "purple soup", "geometric carpet"): grey-violet slate, bigger and calmer facets; the floor is
# whole polygons (Voronoi cells), not alternating triangles.
# Run: python make_facet_rock.py -> facet_wall.png, facet_floor.png, facet_ceil.png (1024, each tiles on both axes)
import os, numpy as np
from scipy.spatial import Delaunay, cKDTree
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
S = 1024
def hexrgb(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], float)
def points(n, seed):
    r = np.random.default_rng(seed)
    return np.array([[(i + r.uniform(0.15, 0.85)) / n, (j + r.uniform(0.15, 0.85)) / n] for i in range(n) for j in range(n)])
def check(name, out):
    a = np.asarray(out).astype(int)                      # self-check: the tile wraps (edge rows match the far side closely)
    assert np.abs(a[0] - a[-1]).mean() < 40 and np.abs(a[:, 0] - a[:, -1]).mean() < 40, "tile does not wrap"
    out.save(os.path.join(HERE, name)); print(name, out.size, "mean", a.mean(axis=(0, 1)).round())

def triangles(name, n, seed, tones, weights):
    pts = points(n, seed); tiled = np.concatenate([pts + [dx, dy] for dx in (-1, 0, 1) for dy in (-1, 0, 1)])
    img = Image.new("RGB", (S * 3, S * 3)); d = ImageDraw.Draw(img)
    for simplex in Delaunay(tiled).simplices:
        key = tuple(sorted(int(i) % len(pts) for i in simplex)); kr = np.random.default_rng(hash(key) % (2 ** 32))   # same colour in every tile copy
        c = hexrgb(tones[kr.choice(len(tones), p=weights)]) * kr.uniform(0.98, 1.02)
        d.polygon([tuple((tiled[i] + 1) * S) for i in simplex], fill=tuple(int(max(0, min(255, v))) for v in c))
    check(name, img.crop((S, S, 2 * S, 2 * S)))

def cells(name, n, seed, tones, weights):
    pts = points(n, seed); tiled = np.concatenate([pts + [dx, dy] for dx in (-1, 0, 1) for dy in (-1, 0, 1)])
    yy, xx = np.mgrid[0:S, 0:S]; q = np.stack([xx.ravel() / S, yy.ravel() / S], 1)
    idx = cKDTree(tiled).query(q)[1] % len(pts)          # the nearest point = a whole polygon per point
    r = np.random.default_rng(seed + 1)
    cols = np.array([hexrgb(tones[r.choice(len(tones), p=weights)]) * r.uniform(0.97, 1.03) for _ in pts])
    check(name, Image.fromarray(np.clip(cols[idx].reshape(S, S, 3), 0, 255).astype(np.uint8)))

# Round 5 (owner: "it look like u just slap on a layer of texture on it"): neutral stone, faint facets about 10 studs wide,
# 1.3x between the lightest and the darkest tone at most. The triangle pattern must not be what you notice.
triangles("facet_wall.png", 3, 12, ["#45424A", "#4D4A53", "#3B3940"], [0.55, 0.25, 0.20])
cells("facet_floor.png", 4, 21, ["#3E3C43", "#45434B", "#38363D"], [0.70, 0.15, 0.15])
triangles("facet_ceil.png", 3, 5, ["#302E35", "#38363E", "#29272E"], [0.60, 0.20, 0.20])
