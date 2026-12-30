"""chfront30: iron.png, 1024 x 1024: bars (see-through), white wall, brown band, rubble foot, navy iron, pier face, gate panel
rows: 0-264 bars, 12 patterns wide, 96 px = 1 stud | 288-400 white wall | 408-464 brown | 472-528 rubble | 536-600 iron | 608-1024: x 0-208 pier, x 232-1000 gate panel (608-728), rest white"""
import numpy as np, cv2, sys
from chfront30_texkit import SS, noise, fine, flat, shrink, bleed, save
W, NAVY = 1024, (30, 31, 50)


def bars(H=264):
    """one pattern is 3 bars; the outer two part at the top into a wide and a narrow pointed arch; a spade round the foot of the middle bar"""
    a = np.zeros((H * SS, W * SS, 4), np.float32); a[..., :3] = NAVY; P = W / 12; q = lambda z: np.round(np.asarray(z) * SS * 8).astype(np.int32)
    def line(pts, w, k=1.0): cv2.polylines(a, [q(pts)], False, (*(np.array(NAVY) * k), 255.), int(round(w * SS)), cv2.LINE_8, 3)
    def curve(p0, p1, p2, w): s = np.linspace(0, 1, 12)[:, None]; line((1 - s) ** 2 * np.array(p0, float) + 2 * s * (1 - s) * np.array(p1, float) + s * s * np.array(p2, float), w)
    for i in range(-1, 14):
        x = (i + .5) * P; line([(x, 0), (x, H)], 7.5)
        for s in (-1, 1):
            b = x + s * .385 * P; line([(b, 52), (b, H)], 7.5); curve((b, 56), (b - s * 2, 22), (x, 5), 6); curve((b, 56), (b + s * 1, 26), (x + s * .5 * P, 5), 6)
            curve((x, H - 86), (x + s * 4, H - 74), (x + s * 17, H - 66), 5.5); curve((x + s * 17, H - 66), (x + s * 34, H - 46), (x + s * 8, H - 33), 5.5)
        cv2.ellipse(a, tuple(int(v * SS) for v in (x, 8)), (5 * SS, 7 * SS), 0, 0, 360, (*NAVY, 255.), -1)
        for s in (-1, 1): line([(x + s * .385 * P - 2.2, 60), (x + s * .385 * P - 2.2, H)], 1.6, 1.7)
        line([(x - 2.2, 14), (x - 2.2, H)], 1.6, 1.7)     # a thin lit edge makes the flat bar look round
    return bleed(shrink(a), NAVY)


def white(h, w, seed, top=0., low=0.):
    n = fine(h, w, seed, (3, 6), 5); b = noise(h, w, (2, 5), seed + 9); y = np.linspace(0, 1, h)[:, None]; c = flat(h, w, (221, 220, 215)) * (.93 + .10 * n)[..., None]
    drip = np.clip(fine(1, w, seed + 3, (1, 40), 3) * 2 - 1.05, 0, 1) * np.exp(-y * 4); d = np.clip(top * drip * 2.2 + low * np.clip(y * 3 - 2, 0, 1) * (.4 + b) + .10 * (b - .5), 0, .6)
    return c * (1 - d[..., None] * np.array([.62, .66, .74]))


def rubble(h, w):
    r = np.random.default_rng(8); c = flat(h * 2, w * 2, (88, 72, 56))
    for _ in range(1500):
        x, y = r.uniform(0, w * 2), r.uniform(0, h * 2); s = r.uniform(5, 13); q = r.uniform(.62, 1.06); an = r.uniform(0, 180); ax = (int(s), int(s * r.uniform(.5, .9))); col = np.array([206, 192, 166.]) * q
        for dx in (0, -w * 2, w * 2): cv2.ellipse(c, (int(x + dx), int(y + 2)), ax, an, 0, 360, tuple(col * .55), -1); cv2.ellipse(c, (int(x + dx), int(y)), ax, an, 0, 360, tuple(col), -1)
    return cv2.resize(c, (w, h), interpolation=cv2.INTER_AREA)


def picture(path):
    a = np.zeros((1024, 1024, 4), np.float32); a[..., 3] = 255; a[600:, :, :3] = white(424, W, 60)
    a[0:264] = bars(); a[264:276, :, :3] = NAVY; a[264:276, :, 3] = a[263:264, :, 3]                       # the bars run on below the edge: no clear line when shrunk
    a[276:404, :, :3] = white(128, W, 11, .45, .2)
    n = fine(64, W, 71, (3, 9), 5)[..., None]; a[404:468, :, :3] = flat(64, W, (112, 76, 58)) * (.72 + .52 * n)
    a[468:532, :, :3] = rubble(64, W); m = fine(72, W, 81, (4, 20), 4)[..., None]; a[532:604, :, :3] = flat(72, W, NAVY) * (.80 + .5 * m)
    a[604:1024, 0:216, :3] = white(420, 216, 91, .3, .12)
    r = np.random.default_rng(4); g = flat(136, 784, (42, 44, 66)) * (.74 + .5 * fine(136, 784, 95, (4, 10), 4))[..., None]; y = np.linspace(0, 1, 136)[:, None, None]; g = g * (1 - .3 * np.clip(y * 3 - 2, 0, 1)) + np.array([74, 62, 52]) * .35 * np.clip(y * 3 - 2, 0, 1)
    for _ in range(70): cv2.circle(g, (int(r.uniform(0, 784)), int(r.uniform(6, 130))), int(r.integers(1, 3)), tuple(np.array([128, 126, 134.]) * r.uniform(.6, 1)), -1)   # chipped paint
    a[600:736, 224:1008, :3] = g; save(path, a)


if __name__ == '__main__': picture(sys.argv[1])
