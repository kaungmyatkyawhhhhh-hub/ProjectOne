"""sky_real.py: a day sky that car paint can mirror (27 Dec 2026).
Why: three blind judges named "the paint reflects nothing with an edge" as the first giveaway of every picture. Test of the
same day: Roblox mirrors the sky picture sharply (checker pattern readable on the bonnet), our sky was just a smooth ramp.
Here: cumulus clouds with crisp lit edges (a ray walk through a cloud layer), and on the horizon dark trees and sunlit
blocks up to 9 degrees high. Looked at directly the game's haze hides the lowest part; paint mirrors it at full strength.
  python tools/sky/sky_real.py [day|evening|night] [cover]  -> imports/sync/sky/<name>_{Ft,Bk,Rt,Lf,Up,Dn}.png + <name>_sheet.png
  (day = "real"; evening: low sun in the west, warm there and dusky blue opposite; night: lit windows and lamps on black)
Directions measured in a Play (27 Dec): Ft = -Z, Bk = +Z, SkyboxLf = +X, SkyboxRt = -X; the top picture's right edge
joins Ft and its upper edge +X."""
import os, sys
import numpy as np
from PIL import Image
from scipy.ndimage import map_coordinates, gaussian_filter

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'imports', 'sync', 'sky')
N = int(os.environ.get('SKY_N', 1024))  # (SKY_N=256: a quick look)
KIND = sys.argv[1] if len(sys.argv) > 1 else 'day'
NAME = {'day': 'real'}.get(KIND, KIND)
COVER = float(sys.argv[2]) if len(sys.argv) > 2 else {'day': .33, 'evening': .44, 'night': .40}[KIND]
SUN = np.array({'day': [-.35, .80, .48], 'evening': [-.962, .247, .113], 'night': [-.35, .80, .48]}[KIND]); SUN /= np.linalg.norm(SUN)  # evening: Lighting:GetSunDirection() at 17.04
rng = np.random.default_rng(27)

def ramp(el, stops):
    x = [s[0] for s in stops]
    return np.stack([np.interp(el, x, [s[1][c] for s in stops]) for c in range(3)], -1)
# (28 Dec, owner: "it must look identical to real life") the day of nine photos of Yangon streets: a pale, soft blue that is nearly white
# over the roofs, few thin clouds. Was (158,192,226) at 10 degrees down to (42,82,150) overhead under big cumulus: a postcard
SKY = [(-90, (40, 41, 43)), (-30, (50, 51, 52)), (-6, (58, 61, 61)), (-1.2, (74, 80, 76)), (0, (222, 227, 228)), (4, (212, 224, 234)),
       (10, (194, 215, 238)), (20, (178, 203, 230)), (35, (166, 191, 222)), (55, (148, 176, 212)), (90, (130, 158, 200))]  # (31 Dec: paler overhead, car paint mirrored a strong blue: build/carlook31/STUDY.md)
       # (bluer than the photos: the game's day grade takes a sixth of the colour out)

DARK = [(-90, (26, 25, 26)), (-30, (32, 31, 31)), (-6, (38, 36, 35)), (-1.2, (52, 46, 42))]
WARM = DARK + [(0, (255, 214, 156)), (4, (255, 212, 158)), (10, (244, 206, 168)), (20, (206, 192, 184)), (35, (146, 162, 186)), (55, (98, 128, 172)), (90, (66, 98, 150))]
COOL = DARK + [(0, (204, 186, 184)), (4, (196, 182, 188)), (10, (172, 172, 190)), (20, (134, 150, 184)), (35, (100, 126, 172)), (55, (78, 108, 160)), (90, (66, 98, 150))]
BLACK = [(-90, (10, 10, 11)), (-6, (15, 14, 14)), (-1.2, (24, 20, 17)), (0, (104, 86, 70)), (6, (80, 69, 61)), (18, (42, 40, 42)), (45, (16, 17, 22)), (90, (7, 9, 15))] # (28 Dec: the glow of the city over the horizon, twice as strong; Roblox shows a night picture much darker)
def sky(el, d):
    if KIND == 'day': return ramp(el, SKY)
    if KIND == 'night': return ramp(el, BLACK)
    c = (d[..., 0] * SUN[0] + d[..., 2] * SUN[2]) / np.maximum(np.hypot(d[..., 0], d[..., 2]) * np.hypot(SUN[0], SUN[2]), 1e-6)
    k = np.clip((c + .35) / 1.35, 0, 1)[..., None] ** 1.6            # 1 = towards the sun
    glow = np.exp(-np.degrees(np.arccos(np.clip((d * SUN).sum(-1), -1, 1))) / 13)[..., None] * np.clip(el + 1, 0, 1)[..., None]
    return np.minimum(ramp(el, COOL) * (1 - k) + ramp(el, WARM) * k + glow * np.array([70, 48, 14.]), 255)

def dirs(face):
    a = (np.arange(N) + .5) / N * 2 - 1
    U, V = np.meshgrid(a, -a); one = np.ones_like(U)
    d = {'Ft': (U, V, -one), 'Bk': (-U, V, one), 'Lf': (one, V, U), 'Rt': (-one, V, -U), 'Up': (V, one, -U), 'Dn': (U, -one, -V)}[face]
    L = np.sqrt(d[0] ** 2 + d[1] ** 2 + d[2] ** 2)
    return np.stack([c / L for c in d], -1)

# tiling 3D noise, a few sizes laid over each other
def noise3(n, s):
    f = rng.standard_normal((n, n, n)).astype('f4'); f = gaussian_filter(f, s, mode='wrap'); return (f - f.mean()) / f.std()
BASE = noise3(96, 3.0)
def fbm(p, k):
    out = 0; amp = 1.; tot = 0
    for o in range(k):
        q = p * (2.03 ** o) + 17.3 * o
        out = out + amp * map_coordinates(BASE, [q[..., 0], q[..., 1], q[..., 2]], order=1, mode='grid-wrap'); tot += amp * amp; amp *= .5
    return out / np.sqrt(tot)
LO, HI = 1.0, 1.85
def density(p, k):
    h = (p[..., 1] - LO) / (HI - LO)
    shape = np.clip(h / .10, 0, 1) * np.clip((1 - h) / .75, 0, 1) ** .7      # flat foot, round head
    big = fbm(p * np.array([8.2, 0, 8.2]) + np.array([3, 40, 9]), 2)           # where clouds stand
    n = fbm(p * np.array([23., 25., 23.]), k)
    return np.clip((big * .75 + n * .42 + (COVER - .5) * 4 - .62) * shape, 0, 1)

SOFT = 8
def clouds(d, walk=0):
    H, W = d.shape[:2]; col = np.zeros((H, W, 3)); T = np.ones((H, W))
    up = d[..., 1]; use = up > np.sin(np.radians(5.5)); D = d[use]; trans = np.ones(len(D)); light = np.zeros(len(D))
    steps = 14 if KIND == 'night' else 34; t0 = LO / D[:, 1]; t1 = HI / D[:, 1]; dt = (t1 - t0) / steps
    jit = (rng.random(len(D)) + walk) / SOFT
    for i in range(steps):
        live = trans > .02
        if not live.any(): break
        p = D[live] * (t0[live] + (i + jit[live]) * dt[live])[:, None]
        a = density(p, 4)
        hit = a > .004; lum = np.zeros(len(a))
        if hit.any():
            q = p[hit]; s = density(q + SUN * .05, 3) + density(q + SUN * .12, 2) * 1.6 + density(q + SUN * .24, 2) * 2
            hh = (q[:, 1] - LO) / (HI - LO)
            lum[hit] = (.88 + .08 * hh + .10 * np.exp(-s * 2.4)) if KIND == 'day' else (.60 + .20 * hh + .42 * np.exp(-s * 2.4))  # (thin clouds have no dark foot)
        k = 1 - np.exp(-a * np.minimum(dt[live], .12) * 95)
        light[live] += trans[live] * k * lum; trans[live] *= 1 - k
    T[use] = trans; c = np.zeros((H, W)); c[use] = light
    return c, T

def blocks(seed, step, lo, hi, p):
    r = np.random.default_rng(seed); h = np.zeros(16384); s = np.zeros(16384); i = 0
    while i < 16384:
        w = int(r.uniform(.4, 1) * step / 360 * 16384); on = r.random() < p
        h[i:i + w] = r.uniform(lo, hi) if on else 0
        side = int(w * r.uniform(.25, .75)); s[i:i + side] = 1; i += w
    return h, s

def face(name):
    d = dirs(name); el = np.degrees(np.arcsin(np.clip(d[..., 1], -1, 1))); az = (np.degrees(np.arctan2(d[..., 0], -d[..., 2])) + 360) % 360
    im = sky(el, d)
    c, T = (np.mean(x, 0) for x in zip(*[clouds(d, j) for j in range(SOFT)]))   # (28 Dec: one walk with a random start left speckled cloud edges)
    if KIND == 'day': T = 1 - (1 - T) * .6; c = c * .6       # thin: the blue shines through
    haze = np.clip((el - 9) / 34, 0, 1) if KIND == 'day' else np.clip((el - 5) / 16, 0, 1) ** .8                    # low clouds sink into the haze
    if KIND == 'day': white = np.stack([c * 252, c * 252 + 2, c * 250 + 8], -1)
    elif KIND == 'night': white = np.stack([c * 34, c * 30, c * 30], -1) * (1 + 1.1 * np.clip(1 - el / 40, 0, 1))[..., None]
    else:                                                        # shade dusky blue-grey, the side to the sun warm
        a = 1 - T; lit = np.clip((c / np.maximum(a, 1e-3) - .60) / .42, 0, 1)[..., None]
        white = a[..., None] * (np.array([148, 142, 158.]) * (1 - lit) + np.array([255, 224, 184.]) * lit)
    cl = im * T[..., None] + white
    im = im * (1 - haze[..., None]) + cl * haze[..., None]
    head = (az / 360 * 16384).astype(int) % 16384
    px = N / 90.
    def over(h, colour, k):
        nonlocal im
        m = np.clip((h[head] - el) * px * .8, 0, 1) * np.clip((el + 1.2) * px * .5, 0, 1) * k
        im = im * (1 - m[..., None]) + colour * m[..., None]
    far, near, leaf = {'day': (((212, 217, 220), (182, 192, 202)), ((212, 213, 209), (160, 171, 180)), (112, 126, 118)),  # (28 Dec: far away = pale; was sharp dark boxes)
        'evening': (((214, 176, 148), (120, 112, 124)), ((222, 176, 140), (92, 86, 94)), (40, 40, 36)),
        'night': (((21, 20, 21), (17, 17, 19)), ((25, 23, 22), (17, 16, 17)), (8, 9, 8))}[KIND]
    for seed, step, lo, hi, p, (sun, shade), k in ((3, 4.4, 3, 6.6, .42, far, .85), (8, 3.6, 1.8, 4.4, .7, near, .95)):
        h, s = blocks(seed, step, lo, hi, p); h = h * (.5 if KIND == 'day' else 1); rows = .90 + .10 * (((h[head] - el) % .34) > .13) * 1. ; cols = .95 + .05 * ((head % 26) > 9); over(h, np.where(s[head][..., None] > 0, np.array(sun, float), np.array(shade, float)) * (rows * cols)[..., None], k)
        if KIND == 'night':                                      # windows with a light on: one in four, white, warm or yellow
            fl = np.floor((h[head] - el) / .34).astype(int); w = head // 13; key = (w * 7349 + fl * 9151 + seed * 131) % 9973
            on = (key % 100 < 24) & (((h[head] - el) % .34) > .13) & ((head % 13) > 3) & (el > .5) & (h[head] - el > .2)
            tone = np.array([(255, 236, 196), (255, 206, 132), (226, 236, 255), (255, 190, 96)], float)[(key // 100) % 4] * (.45 + .55 * ((key // 7) % 10) / 9)[..., None]
            m = (on * k)[..., None]; im = im * (1 - m) + tone * m
    x = np.arange(16384) / 16384 * 2 * np.pi; r = np.random.default_rng(4); t = np.zeros(16384)
    for f, a in ((23, .5), (61, .45), (140, .3), (333, .2), (700, .12)): t += a * np.sin(x * f + r.uniform(0, 6))
    trees = 1.9 + .9 * np.sin(x * 7 + 1) + t
    if KIND == 'day': trees = 1.15 + (trees - 1.9) * .22
    over(np.clip(trees, .7, 9), np.array(leaf, float), 1)
    if KIND == 'night':                                          # street lamps: small and very bright, so paint gets its streaks
        r = np.random.default_rng(11)
        for i in range(64):
            a0 = (i * 5.625 + r.uniform(-1.6, 1.6)) % 360; e0 = r.uniform(1.4, 3.6) if i % 3 else r.uniform(3.6, 5.6); big = .16 + .03 * e0
            q = np.exp(-(((az - a0 + 180) % 360 - 180) ** 2 + (el - e0) ** 2) / big ** 2); g = np.exp(-(((az - a0 + 180) % 360 - 180) ** 2 + (el - e0) ** 2) / (big * 5) ** 2) * .16
            im = im + (np.clip(q * 1.6, 0, 1) + g)[..., None] * np.array([255, 244, 224.] if i % 4 else [255, 196, 120.])
    return im

def picture(name):
    d = dirs(name)
    return street(face(name), np.degrees(np.arcsin(np.clip(d[..., 1], -1, 1))), (np.degrees(np.arctan2(d[..., 0], -d[..., 2])) + 360) % 360)

def street(im, el, az):
    """Under the horizon (nobody looks at it, paint mirrors it): a dark strip of hedge and parked cars, a bright kerb, sunlit road
    with lane lines, darker under the car. Four judges in a row: "the doors mirror no road and no horizon" (27 Dec)."""
    if KIND == 'night': return im
    day = KIND == 'day'; a = np.radians(az)
    low = -8.2 + 1.5 * np.sin(a * 5 + 2) + .8 * np.sin(a * 17) + .5 * np.sin(a * 41 + 1)                 # lower edge of the hedge
    road = ramp(el, [(-90, (40, 40, 41)), (-62, (52, 52, 52)), (-38, (92, 91, 89)), (-11, (122, 120, 115))] if day else [(-90, (32, 30, 31)), (-62, (40, 37, 37)), (-38, (70, 63, 60)), (-11, (98, 86, 78))])
    band = np.array((34, 40, 33.) if day else (32, 29, 27.)) * (.8 + .4 * (np.sin(a * 29) * np.sin(a * 11 + 1) * .5 + .5))[..., None]
    def mix(x, y, m): m = np.clip(m, 0, 1)[..., None]; return x * (1 - m) + y * m
    out = mix(road, band, (el - low) * 2.2)
    kerb = np.array((206, 203, 194.) if day else (188, 160, 134.)); white = np.array((226, 225, 218.) if day else (196, 170, 146.))
    out = mix(out, kerb, 1.4 - np.abs(el + 11.2) * 2.4)
    out = mix(out, white, (1.5 - np.abs(el + 18.5) * 2.2) * ((az % 24) < 13))
    out = mix(out, white, 1.7 - np.abs(el + 33) * 1.6)
    return mix(im, out, (-.6 - el) * 2.5)

def make(f):
    im = picture(f)
    if KIND == 'night': im = 255 * (1 - np.exp(-im * 2.9 / 255 * (1 + im / 255)))   # (28 Dec: Roblox shows a night sky about 5 times darker than its picture: ours came out plain black)
    im = im + rng.uniform(-.5, .5, (N, N, 1)); im = Image.fromarray(np.clip(np.round(im), 0, 255).astype('uint8')); im.save(os.path.join(OUT, '%s_%s.png' % (NAME, f))); return f, im.resize((400, 400), Image.LANCZOS)

if __name__ == '__main__':
    from multiprocessing import Pool
    os.makedirs(OUT, exist_ok=True)
    with Pool(6) as pool: sheet = dict(pool.map(make, ('Ft', 'Rt', 'Bk', 'Lf', 'Up', 'Dn'), 1))
    s = Image.new('RGB', (1600, 800)); [s.paste(sheet[f], (i * 400, 400)) for i, f in enumerate(('Ft', 'Lf', 'Bk', 'Rt'))]; s.paste(sheet['Up'], (0, 0)); s.paste(sheet['Dn'], (400, 0)); s.save(os.path.join(OUT, NAME + '_sheet.png'))
