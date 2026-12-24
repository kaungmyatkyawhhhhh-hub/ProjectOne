"""interior_textures.py (2026-12-24): the three surfaces of the Myanmar Plaza and Melia Yangon interiors that the library
lacked, drawn from the 2025-2026 clips (vault "City Legends/2026-12-24 Myanmar Plaza and Melia interiors.md"):
  granite  polished grey speckled granite, 0.9 m tiles, thin dark joints (mall floors and columns; the amber band along
           the shopfronts is the same map under an amber part colour)
  marble   white marble slabs with soft diagonal grey veins (Melia walls; its cream floor = a cream part colour)
  oak      smooth book-matched oak veneer, vertical grain, 1.2 m leaves of slightly different tone (Melia walls, gallery;
           the mall's void edges and escalator sides)
Procedural, seeded, tileable, near-neutral (the part colour sets the shade). Colour + roughness maps, no normal map: all
three are polished flat. Roughness stays at 0.4+ because indoors Roblox mirrors only the blue sky.
    python interior_textures.py  -> imports/interior_2026/<set>_{color,rough}.png + preview.jpg"""
import os

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "..", "imports", "interior_2026")
N = 1024


def blur(a, sx, sy=None):
    """Wrap-around gaussian blur."""
    sy = sx if sy is None else sy
    fx, fy = np.fft.fftfreq(N), np.fft.fftfreq(N)
    k = np.exp(-2 * np.pi ** 2 * ((fx[None, :] * sx) ** 2 + (fy[:, None] * sy) ** 2))
    return np.real(np.fft.ifft2(np.fft.fft2(a) * k))


def noise(rng, sx, sy=None):
    a = blur(rng.standard_normal((N, N)), sx, sy)
    return (a - a.mean()) / a.std()


def save(name, col, rough):
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray((np.clip(col, 0, 1) * 255).round().astype(np.uint8)).save(os.path.join(OUT, name + "_color.png"))
    r = (np.clip(rough, 0, 1) * 255).round().astype(np.uint8)
    Image.fromarray(r).save(os.path.join(OUT, name + "_rough.png"))
    print(name, "mean colour", (col.reshape(-1, 3).mean(0) * 255).round(0))


def granite():
    """8 studs a tile: 3 x 3 slabs, 128 px a stud; crystals 2-6 px (5-15 mm): white, grey, black."""
    rng = np.random.default_rng(11)
    a, b, c = noise(rng, 1.3), noise(rng, 2.1), noise(rng, 1.0)
    v = np.full((N, N), 0.60)
    v = np.where(a > 0.35, 0.74, v)
    v = np.where(a > 1.15, 0.90, v)
    v = np.where(b < -0.75, 0.42, v)
    v = np.where(b < -1.35, 0.22, v)
    v = np.where(c > 1.9, 0.30, v)
    v = 0.60 + 0.36 * (blur(v, 0.8) - 0.60) + 0.012 * noise(rng, 40)   # calm: full contrast read as terrazzo in the game
    y, x = np.mgrid[0:N, 0:N]
    step = N / 3
    tone = rng.uniform(-0.03, 0.03, (3, 3))
    v = v + tone[(y / step).astype(int) % 3, (x / step).astype(int) % 3]
    d = np.minimum(np.minimum(x % step, step - x % step), np.minimum(y % step, step - y % step))
    j = d < 1.4
    v = np.where(j, 0.46, v)
    col = np.stack([v * 1.005, v, v * 0.975], -1)
    save("granite", col, np.where(j, 0.75, 0.42 + 0.02 * noise(rng, 3)))


def marble():
    """12 studs a tile: slabs 2.4 wide x 4 high, 85 px a stud; each slab its own cut of the veins."""
    rng = np.random.default_rng(23)
    y, x = np.mgrid[0:N, 0:N]
    nx, ny = 5, 3
    sx, sy = N / nx, N / ny
    ix, iy = (x / sx).astype(int) % nx, (y / sy).astype(int) % ny
    tone = rng.uniform(-0.015, 0.015, (ny, nx))[iy, ix]
    # streaks along one diagonal: noise stretched along x, read through a whole-number shear so it still tiles; every
    # slab reads its own part of the picture (a shift per slab), as cut slabs do
    ox, oy = rng.integers(0, N, (ny, nx))[iy, ix], rng.integers(0, N, (ny, nx))[iy, ix]
    X, Y = (x + ox) % N, (y + oy) % N
    warp = 26 * noise(rng, 70) + 7 * noise(rng, 24) + 2.0 * noise(rng, 7)

    def streak(a):
        return a[(Y + X + warp[Y, X].astype(int)) % N, X]
    ridge = lambda a, w: np.exp(-(np.abs(a) / w) ** 1.2)              # a thin line where the noise crosses zero
    big, small, soft = noise(rng, 200, 34), noise(rng, 130, 13), noise(rng, 90, 26)
    m1 = np.clip(0.35 + 0.55 * noise(rng, 60), 0, 1)
    m2 = np.clip(0.30 + 0.55 * noise(rng, 45), 0, 1)
    V = 0.25 * m1[Y, X] * ridge(streak(big), 0.07)
    V += 0.14 * m2[Y, X] * ridge(streak(small), 0.08)
    V += 0.07 * m1[Y, X] * np.clip(streak(soft) - 0.4, 0, 1.5)         # soft grey clouds along the veins
    v = 0.955 - V + tone + 0.005 * noise(rng, 4)
    d = np.minimum(np.minimum(x % sx, sx - x % sx), np.minimum(y % sy, sy - y % sy))
    j = d < 1.0
    v = np.where(j, v - 0.16, v)
    grey = np.clip((0.955 - v) / 0.3, 0, 1)
    col = np.stack([v, v - 0.004 * grey, v - 0.006 - 0.012 * grey], -1)
    save("marble", col, np.where(j, 0.7, 0.40 + 0.0 * v))


def oak():
    """10.8 studs a tile: three 3.6-stud veneer leaves (book-matched), grain along V."""
    rng = np.random.default_rng(37)
    y, x = np.mgrid[0:N, 0:N]
    n = 3
    step = N / n
    k = (x / step).astype(int) % n
    lx = x % step
    lx = np.where(k % 2 == 1, step - 1 - lx, lx)                       # book-matched: every second leaf mirrored
    gx = (lx + k * 7).astype(int) % N
    fine, mid, wide = noise(rng, 0.9, 55), noise(rng, 3.0, 120), noise(rng, 14, 200)
    pores = noise(rng, 0.7, 14)
    pick = lambda a: a[y, gx]
    v = 0.86 + 0.030 * pick(fine) + 0.035 * pick(mid) + 0.028 * pick(wide)
    v -= 0.05 * np.clip(pick(pores) - 1.5, 0, 1)
    v += np.array([0.045, -0.055, 0.0])[k]
    j = np.minimum(lx, step - 1 - lx) < 0.9
    v = np.where(j, v - 0.22, v)
    t = np.clip((v - 0.86) * 0.5, -0.08, 0.08)
    col = np.stack([v, v + t * 0.35, v + t * 0.8], -1)
    save("oak", col, np.where(j, 0.8, 0.52 - 0.05 * pick(mid) * 0.3))


if __name__ == "__main__":
    granite(), marble(), oak()
    W = Image.new("RGB", (1536 + 0, 1024))
    tint = {"granite": (178, 174, 166), "marble": (246, 244, 240), "oak": (188, 138, 82)}
    for i, (nm, c) in enumerate(tint.items()):
        im = Image.open(os.path.join(OUT, nm + "_color.png")).convert("RGB")
        a = (np.asarray(im).astype(float) * np.array(c) / 255).astype(np.uint8)
        im = Image.fromarray(a)
        W.paste(im.crop((0, 0, 512, 512)), (512 * i, 0))
        two = Image.new("RGB", (2048, 2048))
        for q in range(4):
            two.paste(im, (1024 * (q % 2), 1024 * (q // 2)))
        W.paste(two.resize((512, 512), Image.LANCZOS), (512 * i, 512))
    W.save(os.path.join(HERE, "..", "..", "..", "build", "materials", "interior_2026_preview.jpg"), quality=88)
