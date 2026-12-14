"""GYM ARC architecture textures (15 Dec 2026), to ChatGPT's T21+ spec
(`GYM ARC/Progress/2026-12-15 ChatGPT ceilings + textures T21+ spec (raw).md`). Method: skill roblox-custom-textures.
Tileable 1024 px colour + normal + roughness (+ metalness), procedural numpy, seeded. Colour maps near-neutral
(the Part colour sets the shade; apply sets Part.Color = target / map mean).

  arch_concrete  GA_ArchConcrete   Concrete 12  6x4 panels, 0.035 joints, fine pores       (T21 T22 T56 T57)
  standing_seam  GA_StandingSeam   Metal     8  vertical seams every 2 studs, satin metal  (T23 T64)
  charcoal_stone GA_CharcoalStone  Slate     8  honed slabs 4x4, 0.04 joints, faint veins  (T24 T04)
  roof_membrane  GA_RoofMembrane   Slate    12  6-stud strips, 0.045 seams, laps every 12  (T31)
  dark_brick     GA_DarkBrick      Brick   7.2  running bond 1.8x0.65, mortar 0.055        (T06 T60)
  acoustic_perf  GA_AcousticPerf   Metal   1.2  0.04 holes at 0.12 pitch                    (T09 T61)
  walnut         GA_Walnut         Wood      4  vertical walnut grain, boards 1 stud        (T03)

    python arch_textures.py [outdir] [only...]
"""
import os, sys
import numpy as np
from PIL import Image

N = 1024
out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), 'maps')
only = sys.argv[2:]
os.makedirs(out, exist_ok=True)
KF = np.fft.fftfreq(N)
YY, XX = np.mgrid[0:N, 0:N].astype(float)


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


def gray(v):
    return np.dstack([v, v, v])


def groove(coord, period_px, width_px):
    """0..1 mask of soft-edged lines every period_px along coord (wrap-safe), 1 at the line"""
    d = np.abs(((coord + period_px / 2) % period_px) - period_px / 2)
    return np.clip(1 - (d - width_px / 2) / 1.2, 0, 1)


def write(name, col, h, nstr, rough, metal=None):
    save(f'{name}_color.png', gray(col), 'RGB')
    save(f'{name}_normal.png', normal_map(h, nstr), 'RGB')
    save(f'{name}_roughness.png', rough, 'L')
    if metal is not None:
        save(f'{name}_metalness.png', metal, 'L')
    print(name, 'mean colour %.3f' % col.mean())


def arch_concrete():
    # 12 studs = 1024 px (85 px/stud); panels 6 x 4 -> 2 across, 3 high; joints 0.035 stud ~ 3 px
    rng = np.random.default_rng(2101)
    ppx = N / 12
    panel = (XX // (6 * ppx)) + 7 * (YY // (4 * ppx))
    tone = np.zeros((N, N))
    for k in np.unique(panel):
        tone[panel == k] = rng.normal(0, 0.015)
    j = np.maximum(groove(XX, 6 * ppx, 3), groove(YY, 4 * ppx, 3))
    pores = (rng.random((N, N)) < 0.004).astype(float)
    pores = np.clip(blur(pores, 0.7) * 6, 0, 1)
    v = 0.74 + tone + 0.010 * noise(rng, 40) + 0.012 * noise(rng, 3) - 0.18 * j - 0.10 * pores
    h = -1.0 * j - 0.6 * pores + 0.05 * noise(rng, 2)
    r = 0.85 + 0.04 * noise(rng, 30) + 0.06 * j
    write('arch_concrete', v, h, 2.0, r)


def standing_seam():
    # 8 studs = 1024 (128 px/stud); seam every 2 studs (256 px), seam 0.06 ~ 8 px raised
    rng = np.random.default_rng(2301)
    s = groove(XX, 256, 8)
    edge = groove(XX + 5, 256, 2) * 0.5
    v = 0.78 + 0.01 * noise(rng, 80, 300) + 0.004 * noise(rng, 1.5, 20) + 0.05 * s
    h = 1.5 * s + 0.05 * noise(rng, 1.2, 30) - edge
    r = 0.55 + 0.04 * noise(rng, 2, 60) - 0.05 * s
    write('standing_seam', v, h, 1.6, r, np.full((N, N), 0.65))


def charcoal_stone():
    # 8 studs; slabs 4x4 (512 px), joints 0.04 ~ 5 px; faint veins, honed
    rng = np.random.default_rng(2401)
    slab = (XX // 512) + 3 * (YY // 512)
    tone = np.zeros((N, N))
    for k in np.unique(slab):
        tone[slab == k] = rng.normal(0, 0.02)
    j = np.maximum(groove(XX, 512, 5), groove(YY, 512, 5))
    vein = np.abs(noise(rng, 18) + 0.6 * noise(rng, 6))
    vein = np.clip(1 - vein / 0.10, 0, 1)
    v = 0.70 + tone + 0.012 * noise(rng, 60) + 0.015 * noise(rng, 2) + 0.07 * vein - 0.25 * j
    h = -1.2 * j + 0.03 * noise(rng, 1.5)
    r = 0.60 + 0.03 * noise(rng, 40) + 0.2 * j
    write('charcoal_stone', v, h, 2.0, r)


def roof_membrane():
    # 12 studs; strips 6 wide along X (seams every 512 px across X), laps every 12 (once per tile along Y)
    rng = np.random.default_rng(3101)
    s = groove(XX, 512, 4)
    lap = groove(YY, N, 4)
    v = 0.76 + 0.03 * noise(rng, 90) + 0.012 * noise(rng, 3) - 0.10 * s - 0.06 * lap
    weather = np.clip(noise(rng, 120), 0, None) * 0.02
    v = v - weather
    h = 0.9 * s + 0.6 * lap + 0.08 * noise(rng, 2)
    r = np.clip(0.95 + 0.02 * noise(rng, 20), 0, 1)
    write('roof_membrane', v, h, 1.4, r)


def dark_brick():
    # 7.2 studs = 1024; 4 bricks across (1.8 = 256 px), 11 rows (0.6545 = 93.1 px); mortar 0.055 ~ 8 px
    rng = np.random.default_rng(2601)
    rh = N / 11
    row = (YY // rh)
    xs = XX + (row % 2) * 128
    col = (xs // 256) % 4
    bid = col + 4 * row
    tone = np.zeros((N, N))
    for k in np.unique(bid):
        tone[bid == k] = rng.normal(0, 0.05)
    m = np.maximum(groove(xs, 256, 8), groove(YY, rh, 8))
    v = 0.66 + tone + 0.03 * noise(rng, 4) + 0.02 * noise(rng, 30) - 0.35 * m
    chips = np.clip(blur((rng.random((N, N)) < 0.002).astype(float), 1.2) * 8, 0, 1)
    v = v - 0.12 * chips
    h = -1.6 * m - 0.5 * chips + 0.12 * noise(rng, 2)
    r = np.clip(0.90 + 0.03 * noise(rng, 10), 0, 1)
    write('dark_brick', v, h, 2.2, r)


def acoustic_perf():
    # 1.2 studs; 10 x 10 holes (pitch 102.4 px), hole dia 0.04 stud = 34 px
    p = N / 10
    dx = ((XX + p / 2) % p) - p / 2
    dy = ((YY + p / 2) % p) - p / 2
    d = np.sqrt(dx ** 2 + dy ** 2)
    hole = np.clip((17 - d) / 1.5, 0, 1)
    rng = np.random.default_rng(6101)
    v = 0.78 + 0.006 * noise(rng, 2) - 0.6 * hole
    h = -1.5 * hole
    r = 0.75 + 0.2 * hole
    write('acoustic_perf', v, h, 3.0, r, 0.35 * (1 - hole))


def walnut():
    # 4 studs; vertical boards 1 stud (256 px), grain along Y
    rng = np.random.default_rng(301)
    board = XX // 256
    tone = np.zeros((N, N))
    for k in range(4):
        tone[board == k] = rng.normal(0, 0.04)
    warp = 14 * noise(rng, 60, 200)
    grain = np.sin((XX + warp) / 3.2 + 2 * noise(rng, 8, 120))
    fine = noise(rng, 0.8, 25)
    j = groove(XX, 256, 3)
    v = 0.62 + tone + 0.05 * grain + 0.03 * fine + 0.04 * noise(rng, 30, 150) - 0.25 * j
    h = 0.15 * grain + 0.1 * fine - 1.0 * j
    r = 0.55 + 0.05 * grain + 0.2 * j
    write('walnut', v, h, 1.2, r)


FNS = (arch_concrete, standing_seam, charcoal_stone, roof_membrane, dark_brick, acoustic_perf, walnut)
for f in FNS:
    if not only or f.__name__ in only:
        f()

# preview sheet: each set 2x2 tiled at 256 px
tiles = []
for f in FNS:
    p = os.path.join(out, f'{f.__name__}_color.png')
    if os.path.exists(p):
        im = Image.open(p).resize((256, 256))
        t = Image.new('RGB', (512, 512))
        for a in (0, 256):
            for b in (0, 256):
                t.paste(im, (a, b))
        tiles.append(t)
sheet = Image.new('RGB', (512 * len(tiles), 512))
for i, t in enumerate(tiles):
    sheet.paste(t, (512 * i, 0))
sheet.save(os.path.join(os.path.dirname(out), 'preview_sheet.jpg'), quality=85)
