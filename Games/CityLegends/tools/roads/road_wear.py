"""The wear on the asphalt main roads (27 Dec 2026): our own drawings, seeded, colour + alpha, no photo copied.
    python tools/roads/road_wear.py      -> imports/sync/roads/{road_lane,road_patch,road_crack,lane_wear_v2}.png

Measured on real Yangon main roads (Kabar Aye, Pyay, Sule Pagoda Road; numbers and links in the vault note "2026-12-27 Road
wear - study and build"): a lane has ONE broad darker band, a little over half the lane wide, 15 to 28 % darker on the
picture than the strips beside the lane lines; the two wheel paths and the drip line only show inside it from close by.
Roblox mixes see-through layers in LINEAR light: alpha a over the road shows as (1 - a) ^ (1 / 2.2). So 20 % darker needs
alpha 0.39; the first lane_wear.png (0.18) came out 8 % darker, which nobody saw.
The colour is nearly black everywhere: then a layer only takes light away and is right in sun, in shadow and at night.

Beam pictures: the picture's HEIGHT runs along the Beam (as streak.png), so 256 wide x 1024 high.
  road_lane   client/RoadWear: 10 studs across, 64 along, runs on into itself
  road_patch  a repair patch / a new strip / a cut across: straight sawn edges with a broken bitumen line, the filling a little uneven
  road_crack  one wandering crack, sealed with bitumen in places, 4 studs across, 36 along
lane_wear_v2  the same band for the wear meshes that already lie on the roads (RMeshW, tools/road_surface/lane_wear.py): same
  five columns, same ends, only the picture is new."""
import os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, '..', '..', 'imports', 'sync', 'roads'))
BLACK = np.array([20, 19, 18.0])          # a touch warm; the same under alpha 0 (no light rims)


def noise(shape, size, rng, octaves=3):
    """soft noise, mean 0, spread 1, that joins at all four edges; size = pixels of its biggest blobs (down, across)"""
    H, W = shape
    ky, kx = np.fft.fftfreq(H)[:, None], np.fft.fftfreq(W)[None]
    out = np.zeros(shape)
    for o in range(octaves):
        s = np.exp(-0.5 * ((ky * size[0] / 2 ** o * 2) ** 2 + (kx * size[1] / 2 ** o * 2) ** 2))
        s[0, 0] = 0                                        # (mean 0, or a blob wider than the picture pushes all of it aside)
        n = np.real(np.fft.ifft2(np.fft.fft2(rng.standard_normal(shape)) * s))
        out += n / max(n.std(), 1e-9) * 0.55 ** o
    return out / out.std()


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def save(name, alpha, rng, rgb=BLACK):
    a = np.clip(alpha, 0, 1) * 255
    a = np.floor(np.clip(a + rng.random(a.shape) * (a > 0.4), 0, 255))   # (a random last step hides bands in the soft parts)
    col = np.broadcast_to(np.asarray(rgb, float), a.shape + (3,))
    os.makedirs(OUT, exist_ok=True)
    p = os.path.join(OUT, name + '.png')
    Image.fromarray(np.dstack([col, a]).round().astype(np.uint8), 'RGBA').save(p, optimize=True)
    seam = np.abs(alpha[0] - alpha[-1]).mean()
    print('%-13s %4d x %4d  mean alpha %.3f  top %.2f  seam %.4f (row to row %.4f)  %d KB'
          % (name, a.shape[1], a.shape[0], alpha.mean(), np.percentile(alpha, 99.5), seam, np.abs(np.diff(alpha, axis=0)).mean(), os.path.getsize(p) // 1024))


def band(H, x, studs, rng, half, drops=True):
    """one lane's wear: H rows = studs along, x = studs from the lane's middle; half = where it has faded to nothing"""
    PY, PX = H / studs, 1 / (x[1] - x[0])
    W = len(x)
    n = lambda along, across, o=3: noise((H, W), (along * PY, across * PX), rng, o)
    line = lambda along, o=2: noise((H, 1), (along * PY, 1), rng, o)
    bell = lambda d, s: np.exp(-0.5 * (d / s) ** 2)
    X = np.abs(x + 0.10 * line(12))                                           # the whole band wanders a little
    body = 0.355 * (1 - smooth(1.0, half, X + 0.42 * n(10, 1.8))) * (1 + 0.17 * n(16, 3) + 0.10 * n(3, 0.9))
    tracks = sum(0.085 * bell(x - c - 0.10 * line(10), 0.52 * (1 + 0.14 * line(9))) * np.clip(1 + 0.30 * n(10, 1), 0, None) for c in (-2.1, 2.1))
    mid = 0.2 * line(12, 3)
    drip = 0.115 * bell(x - mid, 0.36) * np.clip(0.75 + 0.5 * n(6, 3) + 0.3 * n(0.8, 0.4, 2), 0, None)
    a = 1 - (1 - body) * (1 - tracks) * (1 - drip)
    if drops:                                                                 # single oil drops beside the line, a few bigger
        yy = np.arange(H)[:, None]
        for _ in range(int(studs * 5)):
            cy, cx = rng.uniform(0, H), rng.normal(0, 0.42)
            r = rng.uniform(0.05, 0.13) if rng.random() < 0.86 else rng.uniform(0.14, 0.3)
            dy = (yy - cy + H / 2) % H - H / 2
            d = np.hypot(dy / PY / rng.uniform(1, 2), x - cx - mid[int(cy)]) / r
            a = 1 - (1 - a) * (1 - rng.uniform(0.08, 0.26) * np.clip(1.4 - d, 0, 1))
    a *= 1 + 0.05 * rng.standard_normal((H, W))                               # the stones' own grain
    edge = 1 - smooth(half - 0.75, half, np.abs(x)[None])
    return np.clip(a * edge, 0, 0.60)


def lane():
    rng = np.random.default_rng(2712)
    x = ((np.arange(256) + 0.5) / 256 - 0.5) * 10
    save('road_lane', band(1024, x, 64, rng, 4.4), rng)


def patch():
    """drawn for a patch 7 wide and 12 long; the same picture is pulled to 100 x 6 (a new strip) and 40 x 2 (a cut)"""
    rng = np.random.default_rng(41)
    H, W = 1024, 256
    y, x = (np.arange(H)[:, None] + 0.5) / H, (np.arange(W)[None] + 0.5) / W
    # the saw goes straight; the edge itself is crumbly by less than a pixel or two
    ex = np.minimum(x, 1 - x) * W - 7 - 0.5 * noise((H, 1), (40, 1), rng, 3)
    ey = np.minimum(y, 1 - y) * H - 8 - 0.7 * noise((1, W), (1, 24), rng, 3)
    d = np.minimum(ex, ey)
    inside = smooth(-1, 1, d)
    fill = 0.31 * (1 + 0.20 * noise((H, W), (300, 90), rng, 3) + 0.10 * noise((H, W), (26, 10), rng, 2)) + 0.028 * rng.standard_normal((H, W))
    # rolled in the middle, a little paler where it wore: the edges stay darker
    fill *= 0.90 + 0.22 * np.exp(-np.clip(np.minimum(ex, ey * 0.5), 0, None) / 18)
    run = smooth(-0.7, 0.5, noise((H, W), (150, 150), rng, 3))                # the bitumen line is broken
    wide = 3.0 + 1.0 * noise((H, W), (70, 70), rng, 2)
    seal = np.exp(-0.5 * ((d - 1.5) / np.clip(wide, 1.5, 5)) ** 2) * (0.25 + 0.75 * run) * 0.52
    save('road_patch', np.clip(1 - (1 - np.clip(fill, 0, 1) * inside) * (1 - seal * smooth(-4, 0, d)), 0, 0.72), rng)


def crack():
    rng = np.random.default_rng(77)
    H, W, PX, PY = 1024, 256, 256 / 4, 1024 / 36
    y, x = np.mgrid[0:H, 0:W].astype(float)
    a = np.zeros((H, W))

    def walk(n, step, turn, back):
        """a crack does not wave: straight bits with sudden small turns"""
        v, p, out = 0.0, 0.0, []
        k = 0
        while len(out) < n:
            k = rng.integers(3, 16)
            v = v * 0.35 + rng.normal(0, turn) - back * p
            for _ in range(k):
                p += v + rng.normal(0, step)
                out.append(p)
        return np.array(out[:n])

    def draw(rows, cx, width, dark, soft=0.55):
        """rows of the picture, middle (px) and half width (px) for each"""
        nonlocal a
        d = np.abs(x[rows] - cx[:, None])
        line = dark[:, None] * (1 - smooth(width[:, None] - soft, width[:, None] + soft + 0.6, d))
        a[rows] = 1 - (1 - a[rows]) * (1 - line)

    rows = np.arange(H)
    ends = smooth(0, 90, rows + 0.5) * smooth(0, 120, H - rows - 0.5)
    main = W / 2 + walk(H, 0.35, 0.62, 0.012)
    main = W / 2 + np.clip(main - main.mean(), -78, 78)
    draw(rows, main, 1.5 + 0.7 * noise((H, 1), (40, 1), rng, 2)[:, 0].clip(-1.2, 1.6), 0.62 * ends)
    # bitumen poured over two stretches of it: broad, uneven, quite dark; it does not follow every little corner
    calm = np.exp(-0.5 * (np.arange(-60, 61) / 16.0) ** 2)
    calm = np.convolve(np.pad(main, 60, 'edge'), calm / calm.sum(), 'valid')
    for lo, hi in ((150, 480), (640, 860)):
        r = np.arange(lo, hi)
        k = smooth(lo, lo + 24, r) * smooth(-hi, -hi + 24, -r)
        w = (6.0 + 1.6 * noise((H, 1), (34, 1), rng, 3)[r, 0]) * (0.45 + 0.55 * k)
        draw(r, calm[r], np.clip(w, 2, 11), 0.56 * k, 1.6)
    # side cracks
    for at, n, s in ((210, 150, 0.55), (430, 190, -0.42), (560, 120, 0.7), (800, 130, -0.6)):
        r = np.arange(at, at + n)
        c = main[at] + np.cumsum(np.full(n, s)) + walk(n, 0.4, 0.5, 0.01)
        draw(r, c, np.linspace(1.4, 0.7, n), np.linspace(0.55, 0.12, n))
    # crumbs and a faint dark halo of dirt along it
    halo = np.exp(-0.5 * ((x - main[:, None]) / 15) ** 2) * ends[:, None] * 0.12 * np.clip(1 + 0.6 * noise((H, W), (60, 20), rng, 3), 0, None)
    a = 1 - (1 - a) * (1 - halo)
    a *= smooth(0, 10, np.minimum(x, W - 1 - x))
    save('road_crack', np.clip(a * (1 + 0.10 * rng.standard_normal((H, W))), 0, 0.85), rng)


def mesh_picture():
    """for RMeshW: 5 columns in U (normal, heavy, normal -> heavy, normal -> nothing, heavy -> nothing), 24 studs in V, each
    strip 7.5 studs wide on 2..98 % of its column; all changes happen between V 0.17 and 0.83, as lane_wear.py cuts them"""
    rng = np.random.default_rng(2713)
    S, w = 1024, 1024 // 5
    x = (((np.arange(w) + 0.5) / w - 0.02) / 0.96 - 0.5) * 7.5
    N = band(S, x, 24, rng, 3.65, drops=True)
    # nothing much darker than the rest: it would come back every 24 studs
    row = N.mean(1)
    k = np.exp(-0.5 * ((np.arange(S) - S / 2) / 60) ** 2)
    near = np.real(np.fft.ifft(np.fft.fft(row) * np.fft.fft(np.fft.ifftshift(k / k.sum()))))
    N *= (row.mean() / near)[:, None]
    H = np.clip(1 - (1 - N) ** 1.45, 0, 0.66)
    v = (np.arange(S) + 0.5) / S
    f = smooth(0.17, 0.83, v)[:, None]
    A = np.zeros((S, S))
    for i, c in enumerate((N, H, N * (1 - f) + H * f, N * (1 - f), H * (1 - f))):
        A[:, i * S // 5:i * S // 5 + w] = c
    print('lane_wear_v2, its normal column joins to %.4f' % np.abs(N[0] - N[-1]).mean())
    save('lane_wear_v2', A, rng)


if __name__ == '__main__':
    lane()
    patch()
    crack()
    mesh_picture()
    # one sheet to look at: the pictures over our asphalt's grey
    s = Image.new('RGB', (1180, 1044), (110, 112, 118))
    at = 10
    for f in ('road_lane', 'road_patch', 'road_crack'):
        i = Image.open(os.path.join(OUT, f + '.png'))
        s.paste(i, (at, 10), i)
        at += 270
    i = Image.open(os.path.join(OUT, 'lane_wear_v2.png')).crop((0, 0, 340, 1024))
    s.paste(i, (at, 10), i)
    d = os.path.join(HERE, '..', '..', 'build', 'road_wear')
    os.makedirs(d, exist_ok=True)
    s.save(os.path.join(d, 'sheet.jpg'), quality=88)
