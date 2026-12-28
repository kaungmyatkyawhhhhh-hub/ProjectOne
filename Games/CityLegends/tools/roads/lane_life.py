"""What years of use leave on a downtown lane (28 Dec 2026): one see-through picture over the small concrete streets (RMeshRC).
    python tools/roads/lane_life.py      -> imports/sync/roads/lane_life.png
Three blind judges named the lane first: "one even speckled surface; a real one has patches, cracks, oil, tyre-dark lanes".
Studied: build/study28/downtown (dash and walking films): a darker oily run where cars pass, oil spots where they park, repair
patches of other concrete with sawn edges, wandering cracks, brown dirt along the kerb. No joints or panels (owner).
The street meshes' own coordinates: U along the lane, 64 studs a picture; V across, 32 studs, 0 = the middle. 2048 x 1024.
Into the place: tools/roads/LaneLife.luau"""
import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from road_wear import noise, smooth
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, '..', '..', 'imports', 'sync', 'roads', 'lane_life.png'))
W, H, P = 2048, 1024, 32                      # pixels, pixels a stud
rng = np.random.default_rng(28)
v = ((np.arange(H) + H / 2) % H - H / 2)[:, None] / P   # studs from the middle, row 0 = middle
n = lambda a, b, o=3: noise((H, W), (a * P, b * P), rng, o)
col = np.zeros((H, W, 3)); al = np.zeros((H, W))


def lay(c, a):
    global col, al
    a = np.clip(a, 0, 1); t = a + al * (1 - a)
    col = np.where(t[..., None] > 1e-4, (np.asarray(c, float) * a[..., None] + col * (al * (1 - a))[..., None]) / np.maximum(t, 1e-4)[..., None], col)
    al = t


def tiled(draw_on):                            # drawn on 3 x 3 copies so it runs on at every edge
    big = Image.new('L', (W * 3, H * 3)); d = ImageDraw.Draw(big)
    draw_on(d, [(W * i, H * j) for i in range(3) for j in range(3)])
    b = np.asarray(big).reshape(3, H, 3, W).max(axis=(0, 2)); return b / 255.0


# the run the cars take: broad, uneven, never one stripe
wander = noise((1, W), (1, 22 * P), rng, 2) * 0.5
lay((38, 36, 33), 0.34 * np.exp(-((v - wander) / 3.6) ** 2) * (0.72 + 0.28 * n(1.6, 9)))
# dirt that gathers toward the kerbs
lay((74, 62, 47), 0.42 * smooth(4.6, 8.8, np.abs(v) + 0.55 * n(3, 6)) * (0.75 + 0.25 * n(1, 3)))
# repair patches: (middle u, v, long, wide, turn, colour, strength), sawn edges a little crooked
for u0, v0, lg, wd, tn, c, s in ((9, 2.6, 7.4, 3.4, .03, (62, 60, 57), .72), (27, -4.1, 4.6, 3.0, -.06, (178, 172, 160), .38), (45, .6, 3.2, 9.6, .05, (70, 68, 64), .6),
                                 (56, -3.4, 9.5, 2.3, .02, (96, 93, 87), .5), (35, 5.0, 3.0, 2.6, .1, (52, 50, 48), .72)):
    r = np.random.default_rng(int(u0 * 10))
    edge = []
    for (ax, ay), (bx, by) in zip([(-1, -1), (1, -1), (1, 1), (-1, 1)], [(1, -1), (1, 1), (-1, 1), (-1, -1)]):
        for t in np.linspace(0, 1, 9)[:-1]:
            x = (ax + (bx - ax) * t) * lg / 2 + r.normal(0, .025); y = (ay + (by - ay) * t) * wd / 2 + r.normal(0, .025)
            edge.append((u0 + x * np.cos(tn) - y * np.sin(tn), v0 + x * np.sin(tn) + y * np.cos(tn)))
    m = tiled(lambda d, o: [d.polygon([(ox + a * P, oy + b * P) for a, b in edge], fill=255) for ox, oy in o])
    line = tiled(lambda d, o: [d.line([(ox + a * P, oy + b * P) for a, b in edge + edge[:1]], fill=255, width=9) for ox, oy in o])
    line = np.asarray(Image.fromarray((line * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3))) / 255.0
    lay(c, m * s * (0.86 + 0.14 * n(.35, .4)))
    lay((40, 38, 35), line * .42 * (0.75 + 0.25 * n(1.5, 1.5)))
# cracks
def crack(u0, v0, ang, steps, w):
    r = np.random.default_rng(int(u0 * 31 + 7)); pts = [(u0, v0)]
    for _ in range(steps * 2):
        ang += r.normal(0, .12); g = ang + r.normal(0, .55)
        pts.append((pts[-1][0] + .21 * np.cos(g), pts[-1][1] + .21 * np.sin(g)))
    return tiled(lambda d, o: [d.line([(ox + a * P, oy + b * P) for a, b in pts], fill=255, width=w, joint='curve') for ox, oy in o])
for a in ((2, -1.2, .1, 46, 3), (19, 3.6, -.2, 40, 3), (31, -1, 1.2, 14, 3), (40, -5.5, .3, 34, 4), (50, 4.2, 2.6, 26, 3), (60, 1.4, -1.4, 13, 3), (14, -5, -.9, 12, 2)):
    c = crack(*a); soft = np.asarray(Image.fromarray((c * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(7))) / 255.0
    lay((40, 37, 33), soft * .55); lay((24, 22, 20), c * .72)
# oil where cars stand, and drips down the middle
r = np.random.default_rng(5)
spots = [(r.uniform(0, 64), (r.choice([-1, 1]) * r.normal(6.4, 1.1)) if r.random() < .7 else r.normal(0, 1.5), min(r.lognormal(-1.75, .85), 1.5), r.uniform(.12, .6)) for _ in range(120)]
o = np.zeros((H // 2, W // 2)); uu = (np.arange(W // 2)[None] + .5) * 2 / P; vv = v[::2]
warp = .3 * noise((H // 2, W // 2), (.5 * P / 2, .5 * P / 2), rng, 4)
for a, b, s, k in spots:
    du = (uu - a + 32) % 64 - 32; dv = (vv - b + 16) % 32 - 16
    o = np.maximum(o, k * (1 - smooth(.25, 1.3, np.sqrt((du / (s * 1.4)) ** 2 + (dv / s) ** 2) + warp)))
o = np.asarray(Image.fromarray((o * 255).astype(np.uint8)).resize((W, H), Image.BILINEAR)) / 255.0
lay((30, 27, 25), o)
# short tyre scrubs where cars pull in and out
def scrub(d, off):
    q = np.random.default_rng(9)
    for _ in range(7):
        a, b, g = q.uniform(0, 64), q.choice([-1, 1]) * q.uniform(2.5, 5.5), q.normal(0, .16)
        for s in (0, 4.6):
            p = [(a + t, b + s * .0 + g * t + .02 * t * t + (.0 if s == 0 else 1.65)) for t in np.linspace(0, q.uniform(4, 8), 12)]
            for ox, oy in off: d.line([(ox + x * P, oy + y * P) for x, y in p], fill=255, width=15)
s = np.asarray(Image.fromarray((tiled(scrub) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(3))) / 255.0
lay((30, 28, 27), s * .22 * smooth(-1, 1, n(.4, 2.5)))
al *= 0.94
al = np.clip(al + (rng.random(al.shape) - .5) / 255 * (al > .003), 0, 1)
im = np.dstack([np.clip(col, 0, 255), al * 255]).round().astype(np.uint8)
im[al < .002, :3] = (60, 56, 50)
Image.fromarray(im, 'RGBA').save(OUT, compress_level=6)
base = np.full((H, W, 3), (158, 155, 149.0)); lin = lambda x: (x / 255) ** 2.2
show = (lin(base) * (1 - al[..., None]) + lin(im[..., :3].astype(float)) * al[..., None]) ** (1 / 2.2) * 255
Image.fromarray(np.roll(show, H // 2, 0).astype(np.uint8)).resize((1600, 800)).save(os.path.join(os.environ.get('S', HERE), 'lane_life_look.jpg'))
print('mean alpha', al.mean().round(3), 'seams', np.abs(al[0] - al[-1]).mean().round(4), np.abs(al[:, 0] - al[:, -1]).mean().round(4), os.path.getsize(OUT) // 1024, 'KB')
