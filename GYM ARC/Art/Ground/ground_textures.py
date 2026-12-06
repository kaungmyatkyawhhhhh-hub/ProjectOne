"""GYM ARC starter gym ground maps (6-7 Dec 2026, owner: "for starter gym's ground, we should make our own texture
like how we did for city legend's roads, concrete, pavements"). Study: `GYM ARC/2026-12-06 GYM ARC - Starter gym ground study.md`.

Same method as City Legends (`Games/CityLegends/tools/road_surface/road_textures.py`): tileable 1024 px colour + normal +
roughness, all procedural (numpy + PIL), seeded = rebuildable. Colour maps are near-neutral: the Part colour sets the shade
(apply script sets Part.Color = old colour / map mean, so the average brightness stays).

Sets (MaterialVariant name, base material, StudsPerTile -> px a stud):
  rubber_tile   GA_GymRubberTile  Rubber      16  -> 64   v3: 4x4 dark rubber tiles of 4 studs, thin seams, ~4% faint fleck
  floor_tile    GA_GymFloorTile   Rubber      32  -> 32   7 Dec owner reference: charcoal 4-stud tiles, mottled, satin, no fleck (replaces rubber_tile on the floor)
  turf          GA_StretchTurf    Rubber       4  -> 256  green stretch-area turf, short blades (Part colour = green)
  rubber_crumb  GA_RubberCrumb    Rubber       8  -> 128  platform side tiles / mats: dense crumb granules, no fleck
  oak_platform  GA_PlatformOak    WoodPlanks   6  -> 170  lacquered oak boards along V, staggered end joints, chalk dust
  pavers        GA_FrontPavers    Pavement    16  -> 64   concrete block pavers 2x1 studs, running bond, sand joints
  sidewalk      GA_Sidewalk       Concrete    12  -> 85   broom-finished concrete, pores, soft stains, few hairlines
  asphalt       GA_StreetAsphalt  Asphalt     16  -> 64   City Legends v4 stones (hard 1-3 px aggregate)

    python ground_textures.py <outdir>
"""
import os, sys, json
import numpy as np
from PIL import Image

N = 1024
out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), 'maps')
os.makedirs(out, exist_ok=True)
KF = np.fft.fftfreq(N)


def blur(a, sigma, sy=None):
    """wrap-around gaussian (FFT, tileable); sy = different sigma along rows (V)"""
    sy = sigma if sy is None else sy
    g = np.exp(-2 * np.pi ** 2 * ((sy * KF[:, None]) ** 2 + (sigma * KF[None, :]) ** 2))
    return np.real(np.fft.ifft2(np.fft.fft2(a) * g))


def noise(rng, sigma, sy=None):
    g = blur(rng.standard_normal((N, N)), sigma, sy)
    return (g - g.mean()) / g.std()


def norm01(a):
    return (a - a.min()) / (a.max() - a.min())


def normal_map(h, strength):
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5 * strength
    dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5 * strength
    n = np.dstack([-dx, dy, np.ones_like(h)])  # OpenGL (+Y up), as Roblox reads it
    n /= np.linalg.norm(n, axis=2, keepdims=True)
    return ((n * 0.5 + 0.5) * 255).astype(np.uint8)


def save(name, a, mode):
    if a.dtype != np.uint8:
        a = (np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8)
    Image.fromarray(a, mode).save(os.path.join(out, name))


def blob_kernels(rng, sizes, count_each=6):
    """hard-edged irregular chip shapes (bool arrays) of a few radii"""
    ks = []
    for r in sizes:
        R = int(np.ceil(r + 1))
        yy, xx = np.mgrid[-R:R + 1, -R:R + 1].astype(float)
        for _ in range(count_each):
            ang = rng.uniform(0, np.pi)
            ax, ay = r * rng.uniform(0.8, 1.3), r * rng.uniform(0.55, 1.0)
            u = xx * np.cos(ang) + yy * np.sin(ang)
            v = -xx * np.sin(ang) + yy * np.cos(ang)
            # wobbly ellipse = chip, not a disc
            th = np.arctan2(v, u)
            wob = 1 + 0.22 * np.sin(3 * th + rng.uniform(0, 6.3)) + 0.12 * np.sin(5 * th + rng.uniform(0, 6.3))
            ks.append((u / ax) ** 2 + (v / ay) ** 2 <= wob ** 2)
    return ks


def stamp(layer, ids, rng, kernels, count, values, idmark=None):
    """stamp `count` chips (random kernel) at random spots; wraps (tileable). values: array of per-chip value."""
    ys, xs = rng.integers(0, N, count), rng.integers(0, N, count)
    kid = rng.integers(0, len(kernels), count)
    for k_i, k in enumerate(kernels):
        sel = np.nonzero(kid == k_i)[0]
        if len(sel) == 0:
            continue
        ky, kx = np.nonzero(k)
        R = k.shape[0] // 2
        for j in sel:
            yy = (ys[j] + ky - R) % N
            xx = (xs[j] + kx - R) % N
            layer[yy, xx] = values[j]
            if idmark is not None:
                ids[yy, xx] = idmark
    return layer


def rubber_tile():
    """v3 (7 Dec, owner: "looks more like white dust scattered across the floor"): the detail comes from the TILE
    structure, not speckle. 16 studs a tile (64 px a stud) = 4 x 4 rubber tiles of 4 studs (about 1 m), thin dark seams
    (aligned to the shell's 8-stud seam strips: the texture starts at the part corner), each tile its own slight tone,
    soft wear, and ~13% dark-grey fleck only a little lighter than the rubber (owner: "the white dust should be darker")."""
    rng = np.random.default_rng(611)
    T = 256  # px a tile
    y, x = np.mgrid[0:N, 0:N]
    tid = (y // T) * 4 + (x // T)
    tone = rng.uniform(0.95, 1.05, 16)[tid]
    g = noise(rng, 0.8)
    big = noise(rng, 90) * 0.6 + noise(rng, 30) * 0.4
    big = big / big.std()
    v = 0.22 * tone + 0.010 * g + 0.010 * big
    is_fleck = np.zeros((N, N), bool)
    fl = np.zeros((N, N))
    # owner 7 Dec: "i think the white dust should be darker" -> keep the amount (~13%), no white chips,
    # dark grey only a little lighter than the rubber (0.30-0.38 on a 0.22 base)
    ks = blob_kernels(rng, [1.0, 1.4, 1.9], 8)
    c1 = 30000
    fl = stamp(fl, is_fleck, rng, ks, c1, rng.uniform(0.30, 0.38, c1), True)
    v = np.where(is_fleck, fl, v)
    print('rubber_tile fleck cover %.3f' % is_fleck.mean())
    # seams: 3 px dark line centred on every tile edge (wraps), slightly darker band beside it (bevelled edge)
    ex = np.minimum(x % T, T - (x % T))
    ey = np.minimum(y % T, T - (y % T))
    e = np.minimum(ex, ey).astype(float)
    seam = e < 1.5
    bevel = np.clip((e - 1.5) / 3.0, 0, 1)
    v = np.where(seam, 0.09, v * (0.9 + 0.1 * bevel))
    rgb = np.dstack([v, v, v * 1.01])
    h = np.where(seam, 0.0, 0.5 + 0.5 * np.sqrt(bevel)) + 0.05 * norm01(blur(rng.standard_normal((N, N)), 0.9)) + 0.03 * is_fleck
    rough = np.where(seam, 0.97, 0.86 - 0.03 * np.clip(big, -2, 2) / 2 + 0.02 * (tone - 1) * 10)
    return rgb, normal_map(blur(h, 0.5), 2.0), np.clip(rough, 0, 1), 'rubber_tile'


def floor_tile():
    """GA_GymFloorTile (7 Dec, owner reference `refs/2026-12-07 owner floor reference.webp`: "this floor would be nice
    for starter gym"). Big dark charcoal tiles (~1.2 m = 4 studs against the treadmills), each tile its own tone with soft
    mottled cloudiness (sealed concrete / stone-look), thin crisp dark seams, NO fleck, satin finish (roughness ~0.45-0.55
    per tile) so the lights smear in it, slight wear smudges. 32 studs a tile = 8 x 8 tiles of 128 px (32 px a stud: no fine detail to blur), so 64 tile tones before it repeats."""
    rng = np.random.default_rng(621)
    T = 128
    y, x = np.mgrid[0:N, 0:N]
    tid = (y // T) * 8 + (x // T)
    tone = rng.uniform(0.82, 1.18, 64)[tid]
    rtile = rng.uniform(0.44, 0.56, 64)[tid]
    # mottling: several soft scales, different per tile (offset field per tile)
    m1, m2, m3 = noise(rng, 20), noise(rng, 7), noise(rng, 2.5)
    shift = rng.uniform(0.6, 1.4, 64)[tid]
    mott = (0.6 * m1 + 0.3 * m2 + 0.1 * m3) * shift
    smudge = np.clip(noise(rng, 30) - 0.6, 0, None) ** 1.5 * 0.5  # soft wear smudges (no hard edges), lighter + rougher
    v = 0.50 * tone * (1 + 0.075 * mott) + 0.035 * smudge
    ex = np.minimum(x % T, T - (x % T))
    ey = np.minimum(y % T, T - (y % T))
    e = np.minimum(ex, ey).astype(float)
    seam = e < 1.0
    bevel = np.clip((e - 1.0) / 1.5, 0, 1)
    v = np.where(seam, 0.16, v * (0.88 + 0.12 * bevel))
    rgb = np.dstack([v, v, v * 1.015])
    h = np.where(seam, 0.0, 0.6 + 0.4 * np.sqrt(bevel)) + 0.015 * m2
    rough = np.where(seam, 0.9, rtile + 0.06 * mott * 0.3 + 0.10 * np.clip(smudge, 0, 1))
    return rgb, normal_map(blur(h, 0.5), 2.0), np.clip(rough, 0, 1), 'floor_tile'


def turf():
    """7 Dec: the green stretching mat = sled/stretch TURF, not crumb rubber (owner: the grass blended into the floor).
    Short blades, mostly upright-ish strokes; colour map near-neutral light, Part colour sets the turf green.
    4 studs a tile (256 px a stud): the mat is 12 x 16 studs."""
    rng = np.random.default_rng(612)
    v = 0.66 + 0.03 * noise(rng, 1.0)
    h = np.zeros((N, N))
    n = 70000
    ys, xs = rng.integers(0, N, n), rng.integers(0, N, n)
    L = rng.integers(4, 10, n)
    ang = rng.normal(np.pi / 2, 0.35, n)
    tn = rng.uniform(0.70, 0.86, n)
    for k in range(10):
        m = L > k
        yy = (ys[m] - (np.sin(ang[m]) * k)).astype(int) % N
        xx = (xs[m] + (np.cos(ang[m]) * k)).astype(int) % N
        v[yy, xx] = tn[m] * (0.85 + 0.15 * k / 10)
        h[yy, xx] = 0.4 + 0.6 * k / 10
    big = noise(rng, 70)
    v = v * (1 + 0.03 * big)
    rgb = np.dstack([v, v, v])
    rough = 0.8 - 0.1 * h
    return rgb, normal_map(blur(h, 0.6), 2.5), np.clip(rough, 0, 1), 'turf'


def rubber_crumb():
    rng = np.random.default_rng(602)
    gap = 0.11 + 0.01 * noise(rng, 1)
    v = gap.copy()
    ids = np.zeros((N, N), bool)
    ks = blob_kernels(rng, [1.6, 2.2, 2.8, 3.4], 8)
    c = 90000  # dense: granules cover most of the face, dark gaps between
    v = stamp(v, ids, rng, ks, c, rng.uniform(0.17, 0.33, c), True)
    big = noise(rng, 120)
    v = v * (1 + 0.04 * big)
    print('rubber_crumb cover %.3f' % ids.mean())
    rgb = np.dstack([v, v, v * 1.01])
    h = blur(ids.astype(float) * (0.7 + 0.3 * norm01(v)), 0.9)
    rough = np.where(ids, 0.84, 0.95) - 0.03 * norm01(big)
    return rgb, normal_map(h, 3.0), rough, 'rubber_crumb'


def oak_platform():
    """boards run along V (rows); 8 boards across the tile (0.75 studs each at 6 studs a tile)"""
    rng = np.random.default_rng(603)
    W = N // 8
    x = np.arange(N)
    board = x // W
    v_img = np.zeros((N, N))
    col = np.zeros((N, N, 3))
    seam = np.zeros((N, N))
    # grain: thin sharp dark lines along V, wavy (warped sine per board), plus faint pores and soft figure
    rows = np.arange(N)
    warp = noise(rng, 6, 90) * 9 + noise(rng, 2, 25) * 2
    figure = noise(rng, 5, 160)
    pores = (noise(rng, 0.6, 5) > 2.0).astype(float)
    for b in range(8):
        cols = (board == b)
        # end joints: board pieces 2.5-6 studs long (430-1020 px), staggered
        y0 = rng.integers(0, N)
        cuts = [y0]
        while True:
            L = int(rng.uniform(430, 1020))
            if cuts[-1] + L >= y0 + N - 300:
                break
            cuts.append(cuts[-1] + L)
        rows = np.arange(N)
        piece = np.searchsorted(np.array(cuts), (rows - y0) % N + y0, side='right')
        ptone = rng.uniform(0.86, 1.08, len(cuts) + 2)
        pwarm = rng.uniform(0.0, 0.04, len(cuts) + 2)
        freq = rng.uniform(0.09, 0.16)  # grain lines every 6-11 px
        ph = rng.uniform(0, 6.3)
        t = ptone[piece][:, None]
        w = pwarm[piece][:, None]
        sl = np.s_[:, cols]
        xx = x[cols][None, :].astype(float)
        lines = np.sin((xx + warp[sl]) * freq * 2 * np.pi / 1.0 + ph)
        lines = np.clip((lines - 0.72) / 0.28, 0, 1)  # thin hard lines
        base = 0.76 * t - 0.10 * lines + 0.035 * figure[sl] - 0.08 * pores[sl]
        col[:, cols, 0] = base * (1.0 + w)
        col[:, cols, 1] = base * (0.985)
        col[:, cols, 2] = base * (0.965 - w)
        for cy in cuts:
            for d in (-1, 0, 1):
                seam[(cy + d) % N, cols] = np.maximum(seam[(cy + d) % N, cols], 1 - abs(d) * 0.5)
    for b in range(8):
        for d in (-1, 0, 1):
            seam[:, (b * W + d) % N] = np.maximum(seam[:, (b * W + d) % N], 1 - abs(d) * 0.45)
    # chalk: soft white smudges + a few hand prints of dust (stylised, light)
    chalk = np.clip(noise(rng, 26) - 1.4, 0, None)
    chalk = chalk / chalk.max() * 0.35 * np.clip(0.6 + 0.4 * noise(rng, 2), 0, 1.2)
    col = col * (1 - seam[..., None] * 0.55)
    col = col + chalk[..., None] * (0.95 - col)
    h = 0.6 * (1 - seam) + 0.04 * figure * 0 - 0.08 * pores
    rough = 0.42 + 0.04 * norm01(figure) + 0.35 * chalk / 0.35 + 0.3 * seam
    return col, normal_map(blur(h, 0.5), 2.0), np.clip(rough, 0, 1), 'oak_platform'


def pavers():
    """concrete block pavers 2 x 1 studs in running bond; 16 studs a tile -> 64 px a stud; 8 x 16 pavers a tile"""
    rng = np.random.default_rng(604)
    PW, PH = 128, 64
    y, x = np.mgrid[0:N, 0:N]
    row = y // PH
    xs = (x + (row % 2) * (PW // 2)) % N
    colm = xs // PW
    pid = row * 16 + colm
    lx, ly = xs % PW, y % PH
    edge = np.minimum(np.minimum(lx, PW - 1 - lx), np.minimum(ly, PH - 1 - ly)).astype(float)
    tone = rng.uniform(0.9, 1.07, 16 * 16)[pid]
    warm = rng.uniform(-0.025, 0.025, 16 * 16)[pid]
    g = noise(rng, 0.7)
    pores = (noise(rng, 0.6) > 2.3).astype(float)
    big = noise(rng, 110)
    stain = np.clip(noise(rng, 18) - 2.0, 0, None)
    v = 0.78 * tone + 0.025 * g - 0.10 * pores + 0.025 * big - 0.06 * stain
    bevel = np.clip(edge / 4.0, 0, 1)
    joint = edge < 1.5
    v = np.where(joint, 0.42 + 0.03 * g, v * (0.86 + 0.14 * bevel))
    rgb = np.dstack([v * (1 + warm), v, v * (1 - warm)])
    h = np.where(joint, 0.0, 0.25 + 0.55 * np.sqrt(bevel)) + 0.03 * g - 0.06 * pores
    rough = np.where(joint, 0.97, 0.86 + 0.03 * g - 0.04 * stain)
    return rgb, normal_map(blur(h, 0.5), 2.5), np.clip(rough, 0, 1), 'pavers'


def sidewalk():
    rng = np.random.default_rng(605)
    broom = noise(rng, 0.6, 9)  # fine brushed lines along V
    g = noise(rng, 0.8)
    pores = (noise(rng, 0.7) > 2.5).astype(float)
    big = noise(rng, 150) * 0.7 + noise(rng, 45) * 0.3
    big /= big.std()
    stain = np.clip(noise(rng, 22) - 2.1, 0, None)
    # hairline cracks: random walks, few
    crack = np.zeros((N, N))
    for _ in range(0):
        py, px, ang = rng.uniform(0, N), rng.uniform(0, N), rng.uniform(0, 6.3)
        for _ in range(int(rng.uniform(150, 380))):
            ang += rng.normal(0, 0.22)
            py, px = py + np.sin(ang), px + np.cos(ang)
            crack[int(py) % N, int(px) % N] = 1
    crack = np.clip(blur(crack, 0.5) * 3, 0, 1)
    v = 0.80 + 0.018 * broom + 0.02 * g - 0.09 * pores + 0.03 * big - 0.05 * stain - 0.35 * crack
    rgb = np.dstack([v * 1.008, v, v * 0.99])
    h = 0.4 + 0.05 * broom + 0.03 * g - 0.12 * pores - 0.3 * crack
    rough = 0.9 + 0.03 * broom - 0.05 * stain
    return rgb, normal_map(blur(h, 0.5), 3.0), np.clip(rough, 0, 1), 'sidewalk'


def asphalt():
    """City Legends v4 recipe: many hard-edged 1-3 px stones each with its own grey, a few pale chips, dark sandy binder"""
    rng = np.random.default_rng(606)
    binder = 0.30 + 0.03 * noise(rng, 0.7)
    v = binder.copy()
    ids = np.zeros((N, N), bool)
    ks = blob_kernels(rng, [0.9, 1.3, 1.8], 8)
    c = 60000
    st = rng.uniform(0.36, 0.62, c)
    pale = rng.random(c) < 0.03
    st[pale] = rng.uniform(0.78, 0.92, pale.sum())
    v = stamp(v, ids, rng, ks, c, st, True)
    big = noise(rng, 130)
    v = v * (1 + 0.035 * big)
    rgb = np.dstack([v, v, v * 1.01])
    h = blur(ids.astype(float), 0.7)
    rough = np.where(ids, 0.55 + 0.1 * rng.random((N, N)), 0.93)
    return rgb, normal_map(h, 3.0), np.clip(rough, 0, 1), 'asphalt'


if __name__ == '__main__':
    means = {}
    only = sys.argv[2:] if len(sys.argv) > 2 else None
    for fn in (rubber_tile, rubber_crumb, oak_platform, pavers, sidewalk, asphalt, turf, floor_tile):
        if only and fn.__name__ not in only:
            continue
        rgb, nrm, rough, name = fn()
        rgb = np.clip(rgb, 0, 1)
        save(name + '_color.png', rgb, 'RGB')
        save(name + '_normal.png', nrm, 'RGB')
        save(name + '_roughness.png', np.clip(rough, 0, 1), 'L')
        means[name] = [round(float(rgb[..., i].mean()), 4) for i in range(3)]
        print(name, 'mean', means[name])
    mp = os.path.join(out, 'means.json')
    old = json.load(open(mp)) if os.path.exists(mp) else {}
    old.update(means)
    with open(mp, 'w') as f:
        json.dump(old, f, indent=1)
