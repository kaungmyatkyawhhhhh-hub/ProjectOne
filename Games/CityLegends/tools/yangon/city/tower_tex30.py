"""tower_tex30.py (31 Dec 2026): the pictures of tower_kit30.py, painted by code. All colours are parameters (measure them
in the building's photos). windows(): the room atlas by day, the same rooms lit and their glow mask; wall(): stained grey wall."""
import numpy as np
from PIL import Image, ImageFilter
N = 1024


def noise(R, w, h, cells, wrap=True):
    a = np.zeros((h, w))
    for cx, cy in cells:
        b = np.tile(R.rand(cy, cx), (3, 3)) if wrap else R.rand(cy, cx)
        im = np.asarray(Image.fromarray((b * 255).astype("uint8")).resize((w * 3, h * 3) if wrap else (w, h), Image.BICUBIC), float) / 255 - .5
        a += im[h:2 * h, w:2 * w] if wrap else im
    return a / len(cells)


def save(a, path): Image.fromarray(np.clip(a, 0, 255).astype("uint8")).save(path)


def normal(h, k):
    dx, dy = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * k, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * k
    v = np.dstack([-dx, dy, np.ones_like(h)]); return (v / np.linalg.norm(v, axis=2)[..., None] + 1) * 127.5


def room(R, i, frame, glass, wall, solid):
    """one room 256 x 128: (day, lit, glow). The lower third is behind the rail. solid = share of plain wall beside the doors"""
    H, W = 128, 256; y, x = np.mgrid[0:H, 0:W]
    day = np.ones((H, W, 3)) * np.array(wall, float); lit = day * .9; glow = np.zeros((H, W))
    a = int(W * (solid if i % 2 else 0)); b = W - int(W * (0 if i % 2 else solid)); top = 16
    inside = (x >= a) & (x < b) & (y > top)
    g = np.array(glass, float); grad = 1 - (y - top) / (H - top)
    refl = np.clip(.45 + .5 * grad + .12 * np.sin(x / 19 + i) + .08 * np.sin(x / 7 + 2 * i), 0, 1.2)
    day[inside] = (g * (.42 + .6 * refl[..., None]))[inside]
    lit[inside] = (np.array([150, 140, 122.]) * (.75 + .5 * grad[..., None]))[inside]; glow[inside] = (.45 + .4 * grad)[inside]
    n = 4; p = (b - a) / n; kind = i % 6; phase = R.rand() * 6
    fold = .90 + .055 * np.sin(x / R.uniform(3.2, 4.6) + 1.6 * np.sin(x / 17 + phase)) + .045 * np.sin(x / 9.7 + phase)      # soft and uneven: sharp folds read as a bar code
    span = {0: [(0, .22)], 1: [(0, .15), (.85, 1)], 2: [(.55, 1)], 3: [], 4: [(0, 1)], 5: [(.0, .45)]}[kind]
    for s, e in span:                                                     # curtains
        w = inside & (x >= a + s * (b - a)) & (x < a + e * (b - a)); c = np.array([176, 178, 168.]) * R.uniform(.7, 1.0)
        day[w] = (day * .45 + .55 * c * fold[..., None] * .8)[w]; lit[w] = (np.array([226, 214, 190.]) * fold[..., None])[w]; glow[w] = (.8 * fold)[w]
    if kind in (0, 3, 5):                                                 # a lamp or a cupboard inside, so no room is a flat square
        cx, cy = a + R.uniform(.35, .8) * (b - a), R.uniform(34, 52); r2 = ((x - cx) / 34) ** 2 + ((y - cy) / 24) ** 2
        glow[inside] = np.clip(glow * .62 + .55 * np.exp(-r2), 0, 1)[inside]
        u0 = a + R.uniform(.1, .6) * (b - a); w = inside & (x > u0) & (x < u0 + 34) & (y > 58); lit[w] *= .45; glow[w] *= .4
    fr = np.zeros((H, W), bool)
    for k in range(n + 1): fr |= inside & (abs(x - (a + k * p)) < (3.4 if k in (0, n) else 2.2))
    fr |= inside & (y < top + 4)
    day[fr] = frame; lit[fr] = np.array(frame) * .8; glow[fr] = 0
    sh = np.clip(1 - (y - 0) / 46, 0, 1)[..., None]                        # the shade of the balcony above
    day *= 1 - .58 * sh; lit *= 1 - .3 * sh; day[y < 3] *= .6
    return day, lit, glow


def windows(out, frame=(92, 100, 108), glass=(104, 128, 128), wall=(118, 124, 136), solid=.16, rail=(130, 151, 150), seed=3):
    R = np.random.RandomState(seed); D, L, E = np.zeros((N, N, 3)), np.zeros((N, N, 3)), np.zeros((N, N))
    for i in range(24):
        r, c = i // 4, i % 4; d, l, g = room(R, i + i // 4, frame, glass, wall, solid)
        s = np.s_[r * 128:r * 128 + 128, c * 256:c * 256 + 256]; D[s], L[s], E[s] = d, l, g
    y, x = np.mgrid[0:64, 0:N]
    for k in range(2):                                                     # glass rails: 40 studs = 1024
        a = np.array(rail, float) * (1.0 + .10 * np.sin(x / 41 + k * 2) + .06 * np.sin(x / 17))[..., None] * (1.08 - .30 * y / 64)[..., None]
        ghost = (x % 64 < 5); a[ghost] = a[ghost] * .72 + 12               # the door frames seen through the glass
        a += (R.rand(N // 128)[(x // 128)] * 22 - 11)[..., None]
        post = (x % 128 < 3); a[post] = (150, 156, 160); a[y < 5] = (178, 184, 186); a[y > 60] = (120, 124, 128)
        D[768 + 64 * k:832 + 64 * k] = a
    a = np.array([34, 38, 45.]) * (1.25 - .5 * y / 64)[..., None] * (1 + .5 * (R.rand(24)[x * 24 // N] > .8))[..., None]; D[896:960] = a
    a = np.array([104, 109, 118.]) * np.where(y % 8 < 3, .55, 1)[..., None]; a[x % 256 < 4] = (70, 74, 80); D[960:1024] = a
    L[:768] *= .74; L[768:] = D[768:]; D += R.normal(0, 1.5, D.shape)
    save(D, out + "win.png"); save(L, out + "lit.png"); save(np.dstack([E * 255] * 3), out + "lit_e.png")
    rough = np.full((N, N), 120.); rough[768:896] = 60
    rough[:768] = np.where(D[:768].mean(2) < 105, 50, 120); save(np.dstack([rough] * 3), out + "win_r.png")


def wall(out, base=(143, 147, 158), joints=6, streak=1.0, seed=5, line=.86):
    """painted grey concrete, 62 studs across: a hairline joint on every floor, rain streaks under it, soft clouds. Repeats"""
    R = np.random.RandomState(seed); y, x = np.mgrid[0:N, 0:N]
    a = 1 + .10 * noise(R, N, N, ((3, 3), (7, 5))) + .05 * noise(R, N, N, ((90, 90), (200, 200)))
    s = noise(R, N, N, ((150, 3), (70, 2), (260, 4))); f = (y / N * joints) % 1
    a += streak * (np.clip(s, -1, 0) * .17 * (1 - .6 * f) + np.clip(s, 0, 1) * .05)
    j = np.minimum(f, 1 - f) * N / joints < 1.6; a[j] *= line; v = np.minimum(x % 512, 512 - x % 512) < 1.2; a[v] *= .92
    save(np.array(base, float) * a[..., None] + R.normal(0, 1.4, (N, N, 1)), out + "wall.png")
    h = np.where(j | v, 0., 1.); h = np.asarray(Image.fromarray((h * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(1)), float) / 255
    save(normal(h * 1.2 * (1 - line) / .14 + .5 * noise(R, N, N, ((200, 200), (90, 90))), 1.2), out + "wall_n.png")
