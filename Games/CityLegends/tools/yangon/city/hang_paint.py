"""hang_paint.py (28 Dec 2026): painting helpers for the hung-things sheet (hang_atlas.py). Everything is drawn here, no photo used."""
import numpy as np, cv2
N = 2048
col = np.zeros((N, N, 4), 'f4'); hgt = np.zeros((N, N), 'f4'); rgh = np.full((N, N), .85, 'f4')   # colour 0-255 + alpha 0-1, height in pixels
REG = {}
def rng(s): return np.random.default_rng(s)
def noise(h, w, sx, sy, seed):
    """soft noise, mean 0, spread 1, runs on over all four edges; sx, sy = size of a blob in pixels"""
    f = np.fft.rfft2(rng(seed).standard_normal((h, w))); fy = np.fft.fftfreq(h)[:, None]; fx = np.fft.rfftfreq(w)[None]
    n = np.fft.irfft2(f * np.exp(-((fx * sx) ** 2 + (fy * sy) ** 2) * 9), s=(h, w)); return ((n - n.mean()) / (n.std() + 1e-9)).astype('f4')
def step(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def mix(a, b, t): t = np.asarray(t, 'f4')[..., None]; return a * (1 - t) + np.asarray(b, 'f4') * t
def flat(h, w, c): return np.ones((h, w, 3), 'f4') * np.asarray(c, 'f4')
def put(name, x, y, c, a=None, h=None, r=.85):
    H, W = c.shape[:2]; assert x + W <= N and y + H <= N, name
    for n, (X, Y, w, q) in REG.items(): assert x >= X + w or X >= x + W or y >= Y + q or Y >= y + H, (name, n)
    col[y:y + H, x:x + W, :3] = np.clip(c, 0, 255); col[y:y + H, x:x + W, 3] = 1 if a is None else a
    if h is not None: hgt[y:y + H, x:x + W] = h
    rgh[y:y + H, x:x + W] = r; REG[name] = (x, y, W, H)
def grime(c, seed, k=.25):
    """uneven tone, dirt specks and streaks on any painted thing"""
    h, w = c.shape[:2]
    return c * (1 + k * .35 * noise(h, w, 60, 60, seed) + k * .25 * noise(h, w, 6, 6, seed + 1) + k * .15 * noise(h, w, 1.5, 1.5, seed + 2))[..., None]
def streaks(h, w, seed, thin=5, long=160):
    return noise(h, w, thin, long, seed)

def tin(h, w, base, rust, seed, waves=32, sheets=4, dirt=.5):
    """corrugated sheet, 3 m = w pixels at 1024; row 0 = at the wall, last row = the open edge. Runs on left to right."""
    y, x = np.mgrid[0:h, 0:w].astype('f4'); v = y / h; ph = x / w * waves * 2 * np.pi
    wob = noise(h, w, 200, 90, seed + 9) * .12; wave = np.cos(ph + wob)
    c = flat(h, w, base)
    s = (x / w * sheets + .004 * np.sin(v * 9)).astype(int) % sheets; tone = rng(seed).uniform(.86, 1.1, sheets).astype('f4')
    c *= tone[s][..., None]
    chalk = step(noise(h, w, 70, 45, seed + 1) + .5 * streaks(h, w, seed + 2, 12), .1, 1.8) * .55       # faded, chalky patches
    c = mix(c, np.array(base) * .45 + np.array([112, 114, 112]), chalk)
    amp = .15 * np.clip(.75 + .4 * noise(1, w, 45, 1, seed + 12), .25, 1.1) * (.45 if rust > 1 else 1)              # some waves flatter: old sheets are bent (and no even stripes)
    c *= (.86 + amp * wave)[..., None]                                                                 # soft shade in the valleys
    dz = step(-wave, .2, 1) * step(noise(h, w, 24, 60, seed + 3), -.9, 1.2) * dirt; c = mix(c, (62, 60, 54), dz * .75)      # black dirt lies in the valleys
    st = step(streaks(h, w, seed + 4, 5, 120), .7, 2.1) * step(v, .05, .5); c = mix(c, (74, 72, 66), st * .5 * dirt)
    edge = step(v, .55, 1.02) * .9 + step(.12 - v, 0, .1) * .5
    lap = np.minimum(np.abs((x / w * sheets + .5) % 1 - .5) * w / sheets, 40)                                                   # distance to a sheet's edge
    r = noise(h, w, 26, 34, seed + 5) * .75 + noise(h, w, 5, 9, seed + 6) * .45 + edge * 1.1 + np.exp(-lap / 9) * .7 + rust * 2.6 - 2.45
    for row in (.1, .5, .86):                                                                         # screws on every second crest, each with a rust tear
        for k in range(0, waves, 2):
            cx, cy = (k + .02) * w / waves, row * h + rng(seed + k).uniform(-2, 2); d = np.abs((x - cx + w / 2) % w - w / 2)
            r += 1.9 * np.exp(-(d / 2.6) ** 2) * np.where(y > cy, np.exp(-(y - cy) / (12 + 26 * rng(k + 7).random())), np.exp(-((y - cy) / 2.5) ** 2))
    m = step(r, .0, .9); deep = step(r, .6, 2.0)
    rc = mix(flat(h, w, (146, 92, 58)), (88, 50, 34), deep) * (1 + .13 * noise(h, w, 3, 4, seed + 8))[..., None] * (.88 + amp * wave)[..., None]
    c = c * (1 - m[..., None] * .9) + rc * m[..., None] * .9
    c *= (1 - .45 * np.exp(-np.abs(lap - 2) / 1.6))[..., None]                                          # the shadow under a sheet's edge
    c *= (1 - .3 * step(.14 - v, 0, .14))[..., None]
    cut = h - 5 - 3.5 * (1 - wave) - np.maximum(0, noise(1, w, 14, 1, seed + 11)[0] - 1.1) * 9           # wavy open edge, some nibbles
    return c, (y < cut).astype('f4'), wave * 5 + np.where(lap < 6, 1.5, 0) - m * .5
