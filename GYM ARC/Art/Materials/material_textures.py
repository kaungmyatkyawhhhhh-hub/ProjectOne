"""GYM ARC real materials for every gym (7 Dec 2026). Owner: "for metal, it should be reflective, glossy and for things
like this ... study about them in real life and try to match the materials in game exactly".
Study: `GYM ARC/2026-12-07 GYM ARC - Real materials study (every gym).md`. Method: skill roblox-custom-textures.

Tileable 1024 px colour + normal + roughness (+ metalness for metals), procedural numpy, seeded = rebuildable.
Colour maps near-neutral (Part colour sets the shade; apply sets Part.Color = old colour / map mean).

  painted_steel  GA_PaintedSteel     Metal     4  semi-gloss enamel, faint orange peel, rare scuffs, metalness 0
  brushed_metal  GA_BrushedMetal     Metal     2  brushed grain along U, streaky gloss, metalness 1
  cast_concrete  GA_CastConcrete     Concrete 16  cloudy pour blotches, sharp bug holes, matte
  vinyl          GA_Vinyl            Leather   2  pebbled upholstery grain, satin
  plaster        GA_EggshellPlaster  Plaster  16  roller stipple + laps, eggshell
  canvas         GA_Canvas           Fabric    4  plain weave + soft creases, matte

    python material_textures.py [outdir] [only...]
"""
import os, sys, json
import numpy as np
from PIL import Image

N = 1024
out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), 'maps')
os.makedirs(out, exist_ok=True)
KF = np.fft.fftfreq(N)


def blur(a, sigma, sy=None):
    sy = sigma if sy is None else sy
    g = np.exp(-2 * np.pi ** 2 * ((sy * KF[:, None]) ** 2 + (sigma * KF[None, :]) ** 2))
    return np.real(np.fft.ifft2(np.fft.fft2(a) * g))


def noise(rng, sigma, sy=None):
    g = blur(rng.standard_normal((N, N)), sigma, sy)
    return (g - g.mean()) / g.std()


def normal_map(h, strength):
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5 * strength
    dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5 * strength
    n = np.dstack([-dx, dy, np.ones_like(h)])
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    return ((n * 0.5 + 0.5) * 255).astype(np.uint8)


def save(name, a, mode):
    if a.dtype != np.uint8:
        a = (np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8)
    Image.fromarray(a, mode).save(os.path.join(out, name))


def gray(v, tint=(1, 1, 1)):
    return np.dstack([v * tint[0], v * tint[1], v * tint[2]])


def scuffs(rng, count, length, width):
    """thin short straight rub marks (wrap-around), returns 0..1 mask"""
    m = np.zeros((N, N))
    for _ in range(count):
        x, y = rng.uniform(0, N, 2)
        a = rng.uniform(0, np.pi)
        L = rng.uniform(0.4, 1) * length
        t = np.linspace(0, L, int(L * 2) + 2)
        xs = (x + np.cos(a) * t).astype(int) % N
        ys = (y + np.sin(a) * t).astype(int) % N
        m[ys, xs] = rng.uniform(0.5, 1)
    if width > 0:
        m = blur(m, width)
        m = m / (m.max() + 1e-9)
    return np.clip(m, 0, 1)


def painted_steel():
    """semi-gloss enamel on steel (4 studs a tile = 256 px/stud): smooth, faint orange peel (~2 mm = ~2 px), rare
    tiny scuffs that are a little duller. Colour almost flat (paint is uniform); the gloss is the point."""
    rng = np.random.default_rng(701)
    peel = noise(rng, 2.2)
    v = 0.80 + 0.006 * noise(rng, 60) + 0.004 * peel
    sc = scuffs(rng, 70, 40, 0.6)
    v = v + 0.03 * sc
    h = 0.35 * peel + 0.8 * sc
    rough = 0.24 + 0.025 * noise(rng, 40) + 0.012 * peel + 0.22 * sc
    metal = np.zeros((N, N))
    return gray(v), normal_map(h, 1.0), rough, metal, 'painted_steel'


def brushed_metal():
    """brushed / satin bare metal (2 studs a tile): fine grain lines along U (x), streaky roughness, metalness 1"""
    rng = np.random.default_rng(702)
    lines = blur(rng.standard_normal((N, N)), 60, 0.6)  # long along x, thin along y
    lines = (lines - lines.mean()) / lines.std()
    fine = blur(rng.standard_normal((N, N)), 14, 0.5)
    fine = (fine - fine.mean()) / fine.std()
    streak = blur(rng.standard_normal((N, N)), 200, 6)
    streak = (streak - streak.mean()) / streak.std()
    v = 0.84 + 0.035 * lines + 0.02 * fine + 0.015 * streak
    h = 0.6 * lines + 0.4 * fine
    rough = 0.26 + 0.05 * lines + 0.04 * streak + 0.02 * fine
    metal = np.ones((N, N))
    return gray(v), normal_map(h, 0.9), rough, metal, 'brushed_metal'


def cast_concrete():
    """cast concrete wall / ceiling (16 studs a tile = 64 px/stud): soft cloudy pour blotches (low contrast, 2-6 studs),
    fine sand grain, sharp dark bug holes 1-3 px, matte. No unique features (no single crack / stain)."""
    rng = np.random.default_rng(703)
    cloud = 0.6 * noise(rng, 90) + 0.4 * noise(rng, 30)
    sand = noise(rng, 0.8)
    v = 0.74 + 0.035 * cloud + 0.018 * sand
    # bug holes: thresholded small noise -> hard tiny pits
    pits = noise(rng, 1.1)
    holes = pits > 3.1
    v = np.where(holes, v * 0.55, v)
    h = 0.4 * sand - 2.5 * holes.astype(float) + 0.3 * blur(cloud, 3)
    rough = 0.9 + 0.03 * sand + 0.05 * holes
    return gray(v, (1.0, 0.995, 0.985)), normal_map(blur(h, 0.5), 2.0), rough, None, 'cast_concrete'


def vinyl():
    """upholstery vinyl (2 studs a tile = 512 px/stud): fine pebbled grain (cells ~6-8 px), gentle relief, satin sheen.
    v2 (7 Dec): v1 (cells ~12 px, normal 1.6, dark valleys) read as coarse tar paper on a bench at the phone camera."""
    rng = np.random.default_rng(704)
    a = noise(rng, 2.0)
    b = noise(rng, 2.0)
    cell = np.abs(a) + 0.6 * np.abs(b)
    valley = np.clip(1 - cell / 0.3, 0, 1) ** 2
    dome = blur(cell, 1.0)
    v = 0.80 + 0.01 * noise(rng, 80) - 0.025 * valley
    h = dome - 0.8 * valley
    rough = 0.40 + 0.08 * valley + 0.02 * noise(rng, 60)
    return gray(v), normal_map(h, 0.45), rough, None, 'vinyl'


def plaster():
    """eggshell painted plaster / drywall (16 studs a tile): very faint roller stipple, soft vertical roller laps"""
    rng = np.random.default_rng(705)
    stip = noise(rng, 1.0)
    laps = noise(rng, 30, 140)  # vertical bands (long along rows = y)
    v = 0.86 + 0.008 * stip + 0.012 * laps + 0.01 * noise(rng, 120)
    h = 0.5 * stip
    rough = 0.66 + 0.03 * stip - 0.02 * laps
    return gray(v), normal_map(blur(h, 0.6), 1.2), rough, None, 'plaster'


def canvas():
    """plain-weave canvas (4 studs a tile = 256 px/stud): weave ~1 thread per 4 px, soft creases, matte"""
    rng = np.random.default_rng(706)
    y, x = np.mgrid[0:N, 0:N]
    p = 4.0  # 256 threads across = 1024/4, tileable
    wx = np.sin(2 * np.pi * x / p)
    wy = np.sin(2 * np.pi * y / p)
    over = np.sign(np.sin(np.pi * x / p) * np.sin(np.pi * y / p))
    weave = 0.5 * (np.abs(wx) + np.abs(wy)) * 0.5 + 0.25 * over
    slub = noise(rng, 2, 30) * 0.5 + noise(rng, 30, 2) * 0.5  # thicker threads along rows / cols
    crease = noise(rng, 80, 25)
    v = 0.82 + 0.03 * weave + 0.02 * slub + 0.025 * crease
    h = weave + 0.3 * slub + 4 * blur(crease, 2)
    rough = 0.9 + 0.04 * weave
    return gray(v, (1.0, 0.99, 0.97)), normal_map(blur(h, 0.4), 0.9), rough, None, 'canvas'


FNS = (painted_steel, brushed_metal, cast_concrete, vinyl, plaster, canvas)

if __name__ == '__main__':
    means = {}
    only = sys.argv[2:] if len(sys.argv) > 2 else None
    for fn in FNS:
        if only and fn.__name__ not in only:
            continue
        rgb, nrm, rough, metal, name = fn()
        rgb = np.clip(rgb, 0, 1)
        save(name + '_color.png', rgb, 'RGB')
        save(name + '_normal.png', nrm, 'RGB')
        save(name + '_roughness.png', np.clip(rough, 0, 1), 'L')
        if metal is not None:
            save(name + '_metalness.png', np.clip(metal, 0, 1), 'L')
        means[name] = [round(float(rgb[..., i].mean()), 4) for i in range(3)]
        print(name, 'mean', means[name], 'rough', round(float(rough.mean()), 3))
    mp = os.path.join(out, 'means.json')
    old = json.load(open(mp)) if os.path.exists(mp) else {}
    old.update(means)
    with open(mp, 'w') as f:
        json.dump(old, f, indent=1)
