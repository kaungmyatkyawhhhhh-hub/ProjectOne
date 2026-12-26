"""sky_faces.py: our own sky pictures for Yangon, day and night (26 Dec 2026).
Why: car paint mirrors only the sky picture. The old day sky was the same bright blue under the horizon as above it, so doors
mirrored sky from below and looked like clay. Here the ground half is dark, with a far city line on the horizon; at night the
city's lights stand low on the horizon, so dark paint has something to mirror.
  python tools/sky/sky_faces.py      -> imports/sync/sky/{day_side,day_up,ground,night_side,night_up}.png
One side picture is used for all four sides (it joins itself left to right). Heights are real angles (cube projection)."""
import os
import numpy as np
from PIL import Image, ImageFilter

OUT = os.path.join(os.path.dirname(__file__), '..', '..', 'imports', 'sync', 'sky')
N = 1024

def ramp(el, stops):
    x = [s[0] for s in stops]
    return np.stack([np.interp(el, x, [s[1][c] for s in stops]) for c in range(3)], -1)

# degrees over the horizon -> colour. The ground fades in from -3.5 (from a tower the map's far edge sits above that)
DAY = [(-90, (44, 45, 47)), (-40, (52, 54, 55)), (-11, (70, 74, 74)), (-3.5, (176, 190, 196)), (0, (212, 224, 231)), (4, (196, 216, 232)),
       (10, (164, 198, 230)), (20, (122, 169, 221)), (35, (84, 137, 205)), (55, (58, 107, 181)), (90, (46, 88, 158))]
# (26 Dec, night at the start) at night Roblox shows a sky picture very dark (212, 224, 231 comes out as about 40, 42, 48),
# so the old night picture (29, 33, 31 at the horizon) was plain black. This one shows as a real city night: near black
# overhead, a dark grey low down, so towers and trees have an outline (clips 0797-0801) and dark paint has something to mirror.
NIGHT = [(-90, (40, 40, 44)), (-8, (70, 70, 72)), (0, (206, 200, 190)), (4, (192, 189, 185)), (12, (164, 165, 170)), (30, (120, 125, 138)), (60, (84, 90, 106)), (90, (72, 78, 94))]

def grid(kind):
    a = (np.arange(N) + 0.5) / N * 2 - 1
    x, y = np.meshgrid(a, -a)
    if kind == 'side':
        return np.degrees(np.arctan2(y, np.sqrt(x * x + 1))), np.degrees(np.arctan(x))
    return np.degrees(np.arctan2(1, np.sqrt(x * x + y * y))), None

def smooth(el, stops):
    # the ramp's corners rounded: the mean over a few degrees
    return sum(ramp(np.clip(el + d, -90, 90), stops) * w for d, w in ((-2.4, .15), (-1.2, .2), (0, .3), (1.2, .2), (2.4, .15)))

def skyline(rng, step, lo, hi, p):
    """height in degrees for every heading of one side (90 degrees), flat-topped blocks; the ends meet"""
    h = np.zeros(4096); i = 0
    while i < 4096:
        w = int(rng.uniform(.5, 1) * step / 90 * 4096)
        h[i:i + w] = rng.uniform(lo, hi) if rng.random() < p else lo * .6
        i += w
    h[-40:] = h[:40] = lo * .6
    return h

def side_day():
    el, az = grid('side'); rng = np.random.default_rng(12)
    im = smooth(el, DAY)
    head = np.clip((az + 45) / 90 * 4096, 0, 4095).astype(int)
    def over(h, col, k):
        nonlocal im
        m = np.clip((h[head] - el) * 9, 0, 1) * np.clip((el + 3.4) / 2.2, 0, 1) * k
        im = im * (1 - m[..., None]) + np.array(col) * m[..., None]
    over(skyline(rng, 3.2, .7, 3.4, .55), (168, 184, 197), .75)   # far towers in the haze
    over(skyline(rng, 1.7, .5, 1.7, .8), (142, 158, 168), .8)     # nearer blocks
    trees = .55 + .3 * np.abs(np.sin(np.arange(4096) * np.pi / 4096 * 37)) * (.6 + .4 * np.sin(np.arange(4096) * np.pi / 4096 * 11) ** 2)
    over(trees, (104, 122, 118), .85)
    return im

def side_night():
    el, az = grid('side'); rng = np.random.default_rng(5)
    im = smooth(el, NIGHT)
    lights = np.zeros((N, N, 3))
    a = (np.arange(N) + 0.5) / N * 2 - 1
    for _ in range(620):
        hd = rng.uniform(-45, 45); e = abs(rng.normal(0, .9)) + .15
        if e > 2.8: continue # (higher ones hung in the air over the trees)
        x = np.tan(np.radians(hd)); y = np.tan(np.radians(e)) * np.sqrt(x * x + 1)
        px, py = int((x + 1) / 2 * N), int((1 - y) / 2 * N)
        col = np.array([(255, 246, 232), (255, 226, 178), (232, 240, 255), (255, 196, 128)][rng.choice(4, p=[.45, .25, .2, .1])], float)
        s = rng.choice([1, 1, 2, 2, 3])
        lights[py:py + s, min(px, N - 1):px + s] = col * rng.uniform(.55, 1)
    L = Image.fromarray(np.clip(lights, 0, 255).astype('uint8'))
    # (26 Dec) only soft patches of light, no points: from the hill and the flyovers the points hung over the real city as a
    # band of pink dots. Paint still has a light horizon to mirror. The night Atmosphere and the grading take green out near
    # the horizon (green at 0.69 of red), so the picture is greener than it should look
    f = np.asarray(L, float) / 255
    def soft(r):  # a blur that joins left to right (the four sides are one picture)
        k = np.exp(-2 * (np.pi * r) ** 2 * (np.fft.fftfreq(N)[:, None] ** 2 + np.fft.rfftfreq(N)[None] ** 2))
        return np.stack([np.fft.irfft2(np.fft.rfft2(f[..., c]) * k, (N, N)) for c in range(3)], -1)
    glow = soft(34) * 255 * 3.4 + soft(90) * 255 * 5
    return im + glow * np.array([.78, 1, .74])

def save(name, im, dither=True):
    if dither:
        im = im + np.random.default_rng(1).uniform(-.5, .5, im.shape)
    Image.fromarray(np.clip(np.round(im), 0, 255).astype('uint8')).save(os.path.join(OUT, name + '.png'))

os.makedirs(OUT, exist_ok=True)
up, _ = grid('up')
save('day_side', side_day()); save('day_up', smooth(up, DAY)); save('ground', smooth(-up, DAY))
save('night_side', side_night()); save('night_up', smooth(up, NIGHT))
