"""glass_film.py (27 Dec 2026): the picture on the inside of a windscreen, for the driver's view (src/client/GlassFilm.lua).
Three blind judges, twice: "there seems to be no glass at all: no reflection of the dash, no dust, no smears". A real screen
shows the lit dash top mirrored in it (soft shapes, strongest low down), dust grains, the arcs where the wipers turn.
White with an alpha: 1024 x 512, the lower edge = the foot of the screen. (_a, _b: weaker, tried first.)   python tools/cars/glass_film.py"""
import numpy as np, os
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter
W, H = 1024, 512
y, x = np.mgrid[0:H, 0:W]; u = x / W; v = y / H                                   # v 0 = top, 1 = foot
def shapes():
    """the dash as the glass mirrors it (upside down): long front edge, hood over the dials, two vents, a seam"""
    im = Image.new('L', (W, H), 0); d = ImageDraw.Draw(im)
    d.polygon([(0, 512), (0, 330), (170, 300), (512, 292), (860, 300), (1024, 335), (1024, 512)], fill=120)   # the dash top
    d.polygon([(150, 512), (185, 372), (250, 345), (360, 345), (425, 372), (455, 512)], fill=165)             # the hood
    for a in (560, 640): d.rounded_rectangle((a, 372, a + 62, 398), 8, fill=60)                                # vents: dark slots
    d.line([(470, 340), (1024, 352)], fill=190, width=4)                                                       # the seam catches light
    return gaussian_filter(np.asarray(im, float) / 255, 5)
def film(k, seed=27):
    r = np.random.default_rng(seed)
    blot = gaussian_filter(r.standard_normal((H, W)), (34, 90)); blot /= blot.std()
    veil = .012 + .07 * np.clip((v - .25) / .75, 0, 1) ** 1.3 + .10 * shapes() * np.clip((v - .45) / .45, .25, 1)
    veil *= 1 + .18 * blot
    d1 = np.hypot((u - .20) * 2, v - 1.12); d2 = np.hypot((u - .66) * 2, v - 1.12); a = np.zeros((H, W))
    for d in (d1, d2):                                                             # smears where the wipers turn, faint tracks
        a += np.exp(-((d - .93) / .007) ** 2) * .045 + np.where((d < .93) & (d > .25), .006 * (np.sin(d * 420 + 3 * blot) > .5), 0)
    a = gaussian_filter(a, .8) * np.clip(.65 + .35 * blot, 0, 1.3)
    clean = np.minimum(d1, d2) < .93
    dust = np.zeros((H, W))
    for n, s, g in ((1500, .55, 1.3), (260, .9, 3.2), (45, 1.5, 7)):                # fine, medium, a few big grains
        q = np.zeros((H, W)); px, py = r.integers(0, W, n), r.integers(0, H, n)
        q[py, px] = r.uniform(.35, 1, n) * np.where(clean[py, px], .4, 1); dust += gaussian_filter(q, (s * 3.2, s)) * g * 3.2  # (the screen lies flat: grains drawn tall look round)
    A = k * (veil + a + dust * .13) * np.clip(np.minimum(u, 1 - u) / .09, 0, 1) * np.clip(v / .06, 0, 1)
    A = np.clip(np.clip(A, 0, .55) + r.uniform(-.5, .5, A.shape) / 255, 0, 1)
    return np.stack([np.full((H, W), c, 'u1') for c in (238, 240, 240)] + [np.round(A * 255).astype('u1')], -1)
o = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'imports', 'sync', 'cabin'))
for n, k in (('c', 1.6),):
    f = film(k); Image.fromarray(f, 'RGBA').save(os.path.join(o, f'glass_film_{n}.png')); print(n, f[..., 3].max() / 255, f[..., 3].mean() / 255)
