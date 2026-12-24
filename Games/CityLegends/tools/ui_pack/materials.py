"""materials.py: the windows' materials (owner, 24 Dec 2026: "the studgui pack has studs as a texture, but for our windows we
dont have any textures"): real car and road surfaces instead of studs. Each picture is a tileable relief: white where the
light catches an edge, black where it falls away, see-through between, so one picture lies over any colour.
  python tools/ui_pack/materials.py   -> imports/ui_pack/ui_mat_<name>.png (256 x 256, tileable)"""
import os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, '..', '..', 'imports', 'ui_pack')
N, S = 256, 4  # the picture, times finer while drawing


def grid(n=N * S):
    a = (np.arange(n) + 0.5) / n
    return np.meshgrid(a, a)


def blur(h, r):
    """a soft edge that wraps round (r in fine px)"""
    f = np.fft.fftfreq(h.shape[0])[:, None] ** 2 + np.fft.fftfreq(h.shape[1])[None, :] ** 2
    return np.real(np.fft.ifft2(np.fft.fft2(h) * np.exp(-2 * np.pi ** 2 * r * r * f)))


def relief(h, k, light=(-0.7, -0.7)):
    """the light from the top left on a height map -> -1 .. 1"""
    gx = np.roll(h, -1, 1) - np.roll(h, 1, 1)
    gy = np.roll(h, -1, 0) - np.roll(h, 1, 0)
    return np.clip((gx * light[0] + gy * light[1]) * -k, -1, 1)


def save(name, v, white, black):
    v = v.reshape(N, S, N, S).mean((1, 3))
    a = np.where(v > 0, v * white, -v * black)
    im = np.zeros((N, N, 4), np.uint8)
    im[..., :3] = np.where(v > 0, 255, 0)[..., None]
    im[..., 3] = np.clip(a * 255, 0, 255)
    Image.fromarray(im).save(os.path.join(OUT, f'ui_mat_{name}.png'))


def carbon():
    """2 x 2 twill weave, 8 threads across the picture's side times 2"""
    x, y = grid()
    n = 16
    i, j = np.floor(x * n), np.floor(y * n)
    u, v = x * n - i, y * n - j
    over = ((i + j) % 4) < 2  # the thread that lies on top: upright or lying
    across = np.where(over, u, v)
    along = np.where(over, v, u)
    k = np.where(over, (j + i) % 4, (i + j) % 4 - 2)  # which half of the float
    along = (along + (k % 2)) / 2
    bulge = np.sqrt(np.clip(1 - (2 * across - 1) ** 2, 0, 1)) * (0.55 + 0.45 * np.sin(np.pi * along))
    fibre = 0.5 + 0.5 * np.sin(across * 2 * np.pi * 5)
    tone = np.where(over, 0.30, -0.32) + (bulge - 0.62) * np.where(over, 0.9, 0.75) + (fibre - 0.5) * 0.10
    save('carbon', np.clip(tone, -1, 1), 0.20, 0.50)


def tread():
    """garage tread plate: raised bars, every second one the other way round"""
    x, y = grid()
    n = 4
    h = np.zeros_like(x)
    for i in range(-1, n + 1):
        for j in range(-1, n + 1):
            cx, cy = (i + 0.5) / n, (j + 0.5) / n
            a = np.pi / 4 if (i + j) % 2 == 0 else -np.pi / 4
            dx, dy = x - cx, y - cy
            u, w = (dx * np.cos(a) + dy * np.sin(a)) * n, (-dx * np.sin(a) + dy * np.cos(a)) * n
            # a pointed lens: long, narrow
            half = 0.115 * np.clip(1 - (u / 0.46) ** 2, 0, 1)
            h = np.maximum(h, np.where(np.abs(u) < 0.46, np.clip((half - np.abs(w)) / 0.035, 0, 1), 0))
    r = relief(blur(h, 3.0), 9)
    rng = np.random.default_rng(3)
    grain = blur(rng.standard_normal(x.shape), 2.2)
    grain /= np.abs(grain).max()
    save('tread', np.clip(r + h * 0.10 + grain * 0.10, -1, 1), 0.34, 0.62)


def asphalt():
    """the game's own road: small sharp stones"""
    rng = np.random.default_rng(7)
    n = N * S
    p = rng.random((2600, 2)) * n
    from scipy.spatial import cKDTree
    q = np.concatenate([p + [dx * n, dy * n] for dx in (-1, 0, 1) for dy in (-1, 0, 1)])
    yy, xx = np.mgrid[0:n:2, 0:n:2]
    d, idx = cKDTree(q).query(np.stack([yy.ravel(), xx.ravel()], 1), k=2)
    edge = (d[:, 1] - d[:, 0]).reshape(yy.shape)
    tall = rng.random(2600)[idx[:, 0] % 2600].reshape(yy.shape)
    h = np.clip(edge / 7, 0, 1) * (0.35 + 0.65 * tall)
    h = np.kron(h, np.ones((2, 2)))
    r = relief(blur(h, 1.6), 3.2)
    save('asphalt', np.clip(r + (np.kron(tall, np.ones((2, 2))) - 0.5) * 0.35 * np.clip(h * 2, 0, 1), -1, 1), 0.26, 0.55)


def steel():
    """brushed steel: long fine scratches"""
    rng = np.random.default_rng(11)
    n = N * S
    a = np.zeros((n, n))
    for run, k in ((900, 1.0), (260, 0.7), (60, 0.35)):
        w = rng.standard_normal((n, n))
        f = np.exp(-2 * np.pi ** 2 * run * run * np.fft.fftfreq(n)[None, :] ** 2)
        g = np.real(np.fft.ifft(np.fft.fft(w, axis=1) * f, axis=1))
        a += k * g / g.std()
    a = blur(a, 1.0)
    save('steel', np.clip(a / (3.2 * a.std()), -1, 1), 0.26, 0.50)


if __name__ == '__main__':
    for f in (carbon, tread, asphalt, steel):
        f()
        print(f.__name__)
