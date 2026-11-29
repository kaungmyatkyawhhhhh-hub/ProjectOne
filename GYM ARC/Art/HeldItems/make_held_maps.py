# GYM ARC held-item PBR tiles (29 Nov). 512px tileable maps; UVs are 1 unit = 1 stud and items are ~0.9 stud,
# so one tile covers the item: detail must be fine. Colour maps are near-white; SurfaceAppearance.Color tints them.
import numpy as np
from PIL import Image
import os
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "maps")
N = 512
rng = np.random.default_rng(7)

def tile_noise(scale, octaves=4):
    acc = np.zeros((N, N)); amp = 1.0; tot = 0
    for o in range(octaves):
        k = scale * 2 ** o
        g = rng.standard_normal((k, k))
        f = np.fft.fft2(g)  # periodic upsample = tileable
        big = np.zeros((N, N), complex)
        h = k // 2
        big[:h, :h] = f[:h, :h]; big[:h, -h:] = f[:h, -h:]; big[-h:, :h] = f[-h:, :h]; big[-h:, -h:] = f[-h:, -h:]
        acc += amp * np.real(np.fft.ifft2(big)); tot += amp; amp *= 0.5
    acc /= tot
    return (acc - acc.min()) / (acc.max() - acc.min())

def brushed(strength):
    # streaks along U (horizontal), periodic
    rows = rng.standard_normal(N)
    base = np.tile(rows[:, None], (1, N)) + rng.standard_normal((N, N)) * 0.35
    # blur horizontally (wrap)
    f = np.fft.fft(base, axis=1); w = np.exp(-(np.fft.fftfreq(N) * 40) ** 2); base = np.real(np.fft.ifft(f * w, axis=1))
    base = (base - base.min()) / (base.max() - base.min())
    return 0.5 + (base - 0.5) * strength

def normal_from_height(h, s):
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * s
    dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * s
    n = np.dstack([-dx, -dy, np.ones_like(h)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
    return ((n * 0.5 + 0.5) * 255).astype(np.uint8)

def save(name, arr):
    Image.fromarray(arr).save(os.path.join(OUT, name))

def gray(a): return (np.clip(a, 0, 1) * 255).astype(np.uint8)

sets = {
    # name: (colour variation, brushed?, roughness base, rough var, metal, normal strength)
    "metal":   (0.10, True, 0.34, 0.16, 1.0, 3.0),
    "gold":    (0.06, True, 0.22, 0.10, 1.0, 2.0),
    "plastic": (0.04, False, 0.42, 0.10, 0.0, 1.2),
}
# v2 (29 Nov, Play check): coarse noise read as blocky blotches on ~1 stud items, so only fine detail is kept;
# the colour is flat and roughness varies by a few percent. The look comes from the PBR response, not a pattern.
for name, (cv, br, rb, rv, met, ns) in sets.items():
    grain = tile_noise(128, 2)
    h = brushed(1.0) if br else tile_noise(128, 2)
    cv, rv, ns = cv * 0.15, rv * 0.25, ns * 0.35
    col = 0.92 + (h - 0.5) * cv + (grain - 0.5) * cv * 0.5
    save(f"held_{name}_color.png", np.dstack([gray(col)] * 3))
    save(f"held_{name}_rough.png", gray(rb + (grain - 0.5) * rv + (h - 0.5) * rv * 0.5))
    save(f"held_{name}_metal.png", gray(np.full((N, N), met)))
    save(f"held_{name}_normal.png", normal_from_height(h * 0.6 + grain * 0.4, ns))
print(sorted(os.listdir(OUT)))
# self-check: tileable (wrap seam close to interior difference)
im = np.asarray(Image.open(os.path.join(OUT, "held_metal_rough.png")), float)
assert abs(im[:, 0] - im[:, -1]).mean() < abs(im[:, 0] - im[:, N // 2]).mean() + 5
