"""grime_maps.py (28 Dec 2026, blind test: "blurry pale road", "clean cloned walls"): three tileable surfaces of our own.

  YgnWallMildew      front walls (28 studs a tile): fine drips, a little grainy mould, few flaked spots
  YgnWallMildewSide  side walls: the same, more of it (owner: like Yangon but a clean version, not too clean)
  YgnLaneConcrete    small streets (26 studs a tile, Organic pattern): sharp sand and stones, dark patches, oil, hairline cracks

Nothing is drawn with a brush: every shape is filtered noise, so nothing blurry and no bars. No panels, no joints (owner).
    python tools/yangon/city/grime_maps.py   -> imports/sync/grime/<name>_{c,n,r}.png + build/shops/grime.jpg
"""
import os
import numpy as np
from PIL import Image

N = 1024
OUT = "imports/sync/grime"
os.makedirs(OUT, exist_ok=True)
fy = np.fft.fftfreq(N)[:, None] * N
fx = np.fft.rfftfreq(N)[None, :] * N


def noise(seed, lo, hi, slope=1.0, ax=1.0, ay=1.0):
    """tileable noise with details between lo and hi waves a tile; ax, ay > 1 = stretched along that axis; mean 0, sd 1"""
    f = np.sqrt((fx * ax) ** 2 + (fy * ay) ** 2) + 1e-6
    a = f ** -slope * (1 - np.exp(-((f / lo) ** 4))) * np.exp(-((f / hi) ** 4))
    a[0, 0] = 0
    z = np.fft.irfft2(np.fft.rfft2(np.random.default_rng(seed).standard_normal((N, N))) * a, s=(N, N))
    return (z - z.mean()) / z.std()


def step(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def mix(c, col, a):
    return c + (np.array(col, float) / 255 - c) * a[..., None]


def cracks(seed, lo, hi, w, where):
    z = noise(seed, lo, hi, 1.3)
    gy, gx = np.gradient(z)
    return np.clip(1 - np.abs(z) / (np.hypot(gx, gy) * w + 1e-6), 0, 1) * where


def save(name, c, h, r, k):
    c = np.clip(c, 0, 1)
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * k
    dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * k
    n = np.dstack([-dx, dy, np.ones_like(h)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    for s, a in (("c", c), ("n", n * 0.5 + 0.5), ("r", np.clip(r, 0, 1))):
        Image.fromarray((a * 255 + 0.5).astype("uint8")).save(f"{OUT}/{name}_{s}.png")
    print(name, "mean", (c.mean((0, 1)) * 255).round())


def wall(name, seed, much):
    grain = noise(seed, 90, 480, 0.2)
    trowel = noise(seed + 1, 8, 120, 1.0)
    tone = noise(seed + 2, 1, 6, 1.0)
    c = np.ones((N, N, 3)) * np.array([232, 226, 214]) / 255
    c *= (1 + 0.035 * tone + 0.022 * trowel + 0.028 * grain)[..., None]
    # where it stays wet: big soft zones; in them thousands of thin drips, broken up by the plaster's own grain
    wet = step(noise(seed + 3, 1, 7, 1.2, ax=1.6, ay=0.7), 0.9 - much, 2.3 - much)
    drip = noise(seed + 4, 14, 420, 0.55, ax=1.0, ay=22.0)
    thin = step(drip + 0.35 * grain, 0.25, 1.9)
    wide = step(noise(seed + 5, 5, 40, 0.7, ax=1.0, ay=9.0) + 0.2 * grain, 0.5, 2.2)
    c = mix(c, (128, 121, 106), wet * (0.62 * thin + 0.4 * wide))
    mould = step(noise(seed + 6, 10, 400, 0.9, ax=1.0, ay=3.0) + 1.1 * wet, 1.75, 2.9)
    c = mix(c, (72, 72, 64), 0.72 * mould * (0.35 + 0.65 * wet))
    # flaked paint: hard edges, bare grey plaster behind, a thin shadow at the upper edge
    f = noise(seed + 7, 5, 200, 1.5) + 0.8 * noise(seed + 8, 1, 4, 1.0)
    cut = 3.05 - 0.45 * much
    flake = step(f, cut, cut + 0.03)
    edge = np.clip(np.roll(flake, -2, 0) - flake, 0, 1)
    c = mix(c, (176, 169, 156), 0.85 * flake)
    c = mix(c, (96, 90, 80), 0.6 * edge)
    cr = cracks(seed + 9, 2, 60, 0.9, step(noise(seed + 10, 1, 5, 1.0), 0.8, 1.5))
    c = mix(c, (92, 86, 76), 0.55 * cr)
    h = 0.5 * grain + 0.7 * trowel - 5 * flake - 2.5 * cr
    save(name, c, h, 0.86 + 0.04 * grain * 0.5 + 0.06 * mould - 0.03 * flake, 0.07)


def lane(name, seed):
    fine = noise(seed, 200, 512, 0.0)
    sand = noise(seed + 1, 60, 300, 0.3)
    c = np.ones((N, N, 3)) * np.array([150, 146, 137]) / 255
    c *= (1 + 0.05 * noise(seed + 2, 1, 8, 1.0) + 0.05 * noise(seed + 3, 8, 60, 0.8) + 0.075 * fine + 0.05 * sand)[..., None]
    st = noise(seed + 4, 110, 330, 0.0)  # stones worn bare: hard edged, light and dark
    c = mix(c, (186, 181, 170), 0.55 * step(st, 1.75, 2.0))
    c = mix(c, (92, 90, 86), 0.6 * step(-st, 1.75, 2.0))
    dirt = step(noise(seed + 5, 2, 90, 1.2) + 0.25 * fine, 0.7, 2.2)
    c = mix(c, (98, 92, 82), 0.42 * dirt)
    oil = step(noise(seed + 6, 4, 60, 1.6) + 0.3 * fine, 2.1, 3.4)
    c = mix(c, (52, 50, 48), 0.6 * oil)
    # repairs: sharp-edged darker tar patches, their own grain
    p = noise(seed + 7, 2, 40, 2.2)
    patch = step(p, 1.62, 1.66)
    rim = step(p, 1.55, 1.62) - patch
    c = mix(c, (92, 91, 89), 0.26 * patch)
    c = mix(c, (66, 64, 61), 0.12 * rim)
    cr = cracks(seed + 8, 2, 110, 0.8, step(noise(seed + 9, 1, 5, 1.0), 0.5, 1.1))
    c = mix(c, (54, 51, 47), 0.45 * cr)
    h = 0.8 * fine + 0.8 * sand + 1.2 * step(np.abs(st), 1.7, 2.0) + 1.0 * patch - 4 * cr
    save(name, c, h, 0.9 + 0.03 * fine - 0.22 * oil - 0.05 * patch, 0.06)  # (0.2 looked like cloth in low sun)


wall("YgnWallMildew", 11, 0.35)
wall("YgnWallMildewSide", 47, 0.85)
lane("YgnLaneConcrete", 83)
s = Image.new("RGB", (2100, 700))
for i, k in enumerate(("YgnWallMildew", "YgnWallMildewSide", "YgnLaneConcrete")):
    s.paste(Image.open(f"{OUT}/{k}_c.png").resize((700, 700)), (i * 700, 0))
s.save("build/shops/grime.jpg", quality=90)
