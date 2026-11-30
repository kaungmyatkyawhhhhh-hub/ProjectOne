# GYM ARC Gem Mine room (30 Nov 2026): a tileable low-poly "faceted rock" colour map for the cave's Terrain
# (ChatGPT build spec: broad flat polygon patches, wall light / mid / dark, no realistic texture).
# Run: python make_facet_rock.py -> facet_rock.png (1024, tiles on both axes) + facet_rock_dark.png (ceiling)
import os, numpy as np
from scipy.spatial import Delaunay
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
S, N = 1024, 5                      # N x N jittered points per tile -> facets about 1/5 of a tile wide
rng = np.random.default_rng(12)
pts = np.array([[(i + rng.uniform(0.15, 0.85)) / N, (j + rng.uniform(0.15, 0.85)) / N] for i in range(N) for j in range(N)])
# the same points in the 8 neighbour tiles, so the triangulation wraps
tiled = np.concatenate([pts + [dx, dy] for dx in (-1, 0, 1) for dy in (-1, 0, 1)])
tri = Delaunay(tiled)

def hexrgb(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], float)
def build(tones, weights, name):
    img = Image.new("RGB", (S * 3, S * 3)); d = ImageDraw.Draw(img); r = np.random.default_rng(5)
    for simplex in tri.simplices:
        # a facet's colour comes from its original (un-shifted) point ids, so copies in neighbour tiles match
        key = tuple(sorted(int(i) % len(pts) for i in simplex)); kr = np.random.default_rng(hash(key) % (2 ** 32))
        c = hexrgb(tones[kr.choice(len(tones), p=weights)]) * kr.uniform(0.94, 1.06)
        d.polygon([tuple((tiled[i] + 1) * S) for i in simplex], fill=tuple(int(max(0, min(255, v))) for v in c))
    out = img.crop((S, S, 2 * S, 2 * S)); out.save(os.path.join(HERE, name))
    a = np.asarray(out).astype(int)                      # self-check: the tile wraps (edge rows match the far side closely)
    assert np.abs(a[0] - a[-1]).mean() < 40 and np.abs(a[:, 0] - a[:, -1]).mean() < 40, "tile does not wrap"
    print(name, out.size, "mean", a.mean(axis=(0, 1)).round())

build(["#382E53", "#51466F", "#211A38", "#453A63"], [0.45, 0.22, 0.13, 0.20], "facet_rock.png")
build(["#29213F", "#45345F", "#171326", "#332A4E"], [0.50, 0.18, 0.12, 0.20], "facet_rock_dark.png")
# the floor: calmer (the wall map's darkest facets read as holes underfoot), light patches on the floor's dark
build(["#3A304E", "#453A5E", "#59496F", "#342B48"], [0.50, 0.25, 0.15, 0.10], "facet_floor.png")
