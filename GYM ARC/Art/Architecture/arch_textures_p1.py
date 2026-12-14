"""GYM ARC architecture textures batch 2 (15 Dec 2026): ChatGPT T32-T84 that are not already covered by an
existing GA_ set. Same method as arch_textures.py (procedural, seeded, tileable 1024 px, near-neutral colour).

  powder_coat     GA_PowderCoat     Metal     4  fine powder-coat grain, satin       (T25 T67 T68 T69 T73 T75 T81)
  ceiling_matte   GA_CeilingMatte   Concrete  8  sprayed matte acoustic finish       (T66)
  galvanized      GA_Galvanized     Metal     3  galvanized spangle                  (T35 T70)
  fan_grille      GA_FanGrille      Metal     1  circular perforated grille          (T34 T71)
  tread_plate     GA_TreadPlate     Metal     1  diamond anti-slip plate             (T38 T52)
  antislip_rubber GA_AntiSlipRubber Rubber    2  coin-dot rubber walkway             (T36)
  groove_rubber   GA_GrooveRubber   Rubber    2  linear scraper grooves              (T45)
  woven_mat       GA_WovenMat       Fabric    2  fine woven entrance carpet          (T51)
  composite_panel GA_CompositePanel Metal     4  satin panel, vertical joint every 4 (T58 T64)
  terry           GA_Terry          Fabric  0.5  terry towel loops                   (T80)
  bench_timber    GA_BenchTimber    Wood      6  weathered outdoor slats             (T42)

    python arch_textures_p1.py [outdir] [only...]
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


def groove(coord, period_px, width_px):
    d = np.abs(((coord + period_px / 2) % period_px) - period_px / 2)
    return np.clip(1 - (d - width_px / 2) / 1.2, 0, 1)


def cells(period):
    """distance to the nearest cell centre on a square grid of `period` px"""
    dx = ((XX + period / 2) % period) - period / 2
    dy = ((YY + period / 2) % period) - period / 2
    return dx, dy


def write(name, col, h, nstr, rough, metal=None):
    col = np.clip(col, 0, 1)
    save(f'{name}_color.png', np.dstack([col, col, col]), 'RGB')
    save(f'{name}_normal.png', normal_map(h, nstr), 'RGB')
    save(f'{name}_roughness.png', np.clip(rough, 0, 1) * np.ones((N, N)), 'L')
    if metal is not None:
        save(f'{name}_metalness.png', np.clip(metal, 0, 1) * np.ones((N, N)), 'L')
    print(name, 'mean colour %.3f' % col.mean())


def powder_coat():
    rng = np.random.default_rng(2501)
    grain = noise(rng, 1.3)
    v = 0.80 + 0.008 * noise(rng, 80) + 0.006 * grain
    write('powder_coat', v, 0.35 * grain + 0.1 * noise(rng, 4), 0.6, 0.65 + 0.03 * grain, 0.25)


def ceiling_matte():
    rng = np.random.default_rng(6601)
    spray = noise(rng, 1.6)
    v = 0.78 + 0.012 * noise(rng, 70) + 0.012 * spray
    write('ceiling_matte', v, 0.5 * spray + 0.1 * noise(rng, 6), 0.8, 0.90 + 0.03 * spray)


def galvanized():
    # spangle: big crystalline flakes, 3 studs = 1024 px -> flakes ~ 0.3-0.6 stud
    rng = np.random.default_rng(3501)
    pts = rng.uniform(0, N, (90, 2))
    tones = rng.uniform(-1, 1, 90)
    best = np.full((N, N), 1e9); idx = np.zeros((N, N), int)
    for i, (px, py) in enumerate(pts):
        dx = np.abs(XX - px); dx = np.minimum(dx, N - dx)
        dy = np.abs(YY - py); dy = np.minimum(dy, N - dy)
        d = dx * dx + dy * dy
        m = d < best; best[m] = d[m]; idx[m] = i
    t = tones[idx]
    feather = noise(rng, 1.0, 6) * 0.5
    v = 0.80 + 0.035 * t + 0.01 * feather
    write('galvanized', v, 0.15 * t + 0.2 * feather, 0.6, 0.55 + 0.08 * t, 0.75)


def fan_grille():
    dx, dy = cells(N / 8)
    d = np.sqrt(dx ** 2 + dy ** 2)
    hole = np.clip((44 - d) / 2, 0, 1)
    v = 0.78 - 0.65 * hole
    write('fan_grille', v, -1.6 * hole, 2.5, 0.55 + 0.3 * hole, 0.65 * (1 - hole))


def tread_plate():
    # diamond plate: raised lozenges alternating +-45 deg on an 8 x 8 grid per stud
    p = N / 8
    row = (YY // p) % 2
    dx, dy = cells(p)
    ang = np.where(row == 0, np.pi / 4, -np.pi / 4)
    u = dx * np.cos(ang) + dy * np.sin(ang)
    w = -dx * np.sin(ang) + dy * np.cos(ang)
    lz = np.clip(1 - (np.abs(u) / 44) ** 2 - (np.abs(w) / 9) ** 2, 0, 1)
    rng = np.random.default_rng(3801)
    v = 0.78 + 0.05 * lz + 0.01 * noise(rng, 2)
    write('tread_plate', v, 2.0 * np.sqrt(lz), 1.8, 0.65 - 0.2 * lz, 0.7)


def antislip_rubber():
    dx, dy = cells(N / 10)  # 2 studs -> 5 dots per stud
    d = np.sqrt(dx ** 2 + dy ** 2)
    dot = np.clip((22 - d) / 2, 0, 1)
    rng = np.random.default_rng(3601)
    v = 0.74 + 0.04 * dot + 0.015 * noise(rng, 2) + 0.01 * noise(rng, 50)
    write('antislip_rubber', v, 1.4 * dot + 0.1 * noise(rng, 1.5), 1.6, 0.90 - 0.05 * dot)


def groove_rubber():
    g = groove(YY, N / 16, 20)  # 8 grooves per stud
    rng = np.random.default_rng(4501)
    v = 0.76 - 0.20 * g + 0.012 * noise(rng, 2)
    write('groove_rubber', v, -1.3 * g + 0.08 * noise(rng, 1.5), 1.8, 0.95)


def woven_mat():
    rng = np.random.default_rng(5101)
    p = 16
    wx = np.sin(XX * 2 * np.pi / p) * np.sign(np.sin(YY * np.pi / p))
    fib = noise(rng, 0.7, 3)
    v = 0.74 + 0.05 * wx + 0.02 * fib + 0.01 * noise(rng, 60)
    write('woven_mat', v, 0.6 * wx + 0.3 * fib, 1.2, 0.98)


def composite_panel():
    rng = np.random.default_rng(5801)
    j = groove(XX, N / 1, 5)  # one vertical joint per 4-stud tile
    v = 0.80 + 0.006 * noise(rng, 90) + 0.004 * noise(rng, 1.5) - 0.3 * j
    write('composite_panel', v, -1.4 * j + 0.04 * noise(rng, 1.5), 1.8, 0.62 + 0.25 * j, 0.10)


def terry():
    rng = np.random.default_rng(8001)
    loops = noise(rng, 1.8)
    loops = np.sign(loops) * np.abs(loops) ** 0.6
    v = 0.80 + 0.05 * loops + 0.015 * noise(rng, 40)
    write('terry', v, 0.8 * loops, 1.5, 0.95)


def bench_timber():
    rng = np.random.default_rng(4201)
    p = N / 6  # slat every stud across a 6-stud tile
    gap = groove(YY, p, 7)
    warp = 8 * noise(rng, 50, 8)
    grain = np.sin((YY + warp) / 2.5 + 2 * noise(rng, 120, 6))
    v = 0.72 + 0.035 * grain + 0.02 * noise(rng, 8, 1.5) + 0.02 * noise(rng, 60) - 0.45 * gap
    write('bench_timber', v, 0.15 * grain - 1.5 * gap, 1.3, 0.75 + 0.05 * grain)


FNS = (powder_coat, ceiling_matte, galvanized, fan_grille, tread_plate, antislip_rubber, groove_rubber,
       woven_mat, composite_panel, terry, bench_timber)
for f in FNS:
    if not only or f.__name__ in only:
        f()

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
sheet = Image.new('RGB', (512 * 6, 1024))
for i, t in enumerate(tiles):
    sheet.paste(t, (512 * (i % 6), 512 * (i // 6)))
sheet.save(os.path.join(os.path.dirname(out), 'preview_sheet_p1.jpg'), quality=85)
