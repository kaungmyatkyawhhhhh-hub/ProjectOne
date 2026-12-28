"""flame_picture.py (28 Dec 2026): our own exhaust flame, 16 frames in one 1024 picture (Roblox flipbook 4 x 4), made by code.
Every frame: the pipe is in the MIDDLE of its square and the fire goes up from there, so a particle on the pipe needs no offset.
  python tools/exhaust/flame_picture.py   -> imports/sync/flame28/flame.png + build/exhaust/flame_look.png"""
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates
N, G = 256, 4
rng = np.random.default_rng(28)
def noise(sig):
    n = gaussian_filter(rng.standard_normal((1024, 512)), sig, mode="wrap"); return n / n.std()
A, B, C = noise(26), noise(11), noise(4.5)
pick = lambda n, u, v: map_coordinates(n, [(v % 1) * 1024, (u % 1) * 512], order=1, mode="wrap")
ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
RAMP = np.array([[0, 70, 8, 2], [.18, 190, 40, 6], [.4, 255, 112, 18], [.65, 255, 184, 66], [.85, 255, 232, 160], [1, 255, 250, 235]], float)
sheet = np.zeros((N * G, N * G, 4), np.uint8)
yy, xx = np.mgrid[0:N, 0:N]
for f in range(G * G):
    t = (f + .5) / (G * G)
    v = (N / 2 - yy - .5) / (N * .46)          # 0 at the pipe, 1 at the top
    u = (xx + .5 - N / 2) / (N * .5)
    long = (.25 + .75 * ss(0, .22, t)) * (1 - .15 * ss(.6, 1, t))
    lift = .55 * ss(.5, 1, t)                  # late: it lets go of the pipe
    w = np.clip(v / long, 1e-4, 1)
    flow = v * .14 - t * .3
    sway = (.045 * pick(A, u * .2, flow) + .035 * pick(B, u * .3 + .3, flow * 1.4) + (.008) * pick(C, u * .25, flow * 2)) * (.25 + 1.6 * w)
    wide = (.06 + .26 * np.sqrt(w) * (1 - w) ** .55) * (1 - .25 * t)
    r = np.abs(u + sway) / wide
    d = np.exp(-1.6 * r ** 2.4) * ss(1.02, .72, v / long) * ss(-.02, .03, v) * ss(lift - .12, lift + .1, v + .02 * pick(B, u, flow))
    torn = pick(B, u * .22 + .1, flow * 1.5) * .5 + pick(C, u * .25, flow * 1.7) * .35
    d *= ss(-1.9 + 2.5 * t * (.35 + w), .2 + 1.4 * t * (.35 + w), torn + 1.0 - .7 * w)
    d = np.clip(gaussian_filter(d, 1.3), 0, 1)
    heat = np.clip(d ** .8 * (1.12 - .62 * w) * (1.05 - .55 * t) + .06 * torn * d, 0, 1)
    rgb = np.stack([np.interp(heat, RAMP[:, 0], RAMP[:, c]) for c in (1, 2, 3)], -1)
    blue = (ss(.3, .03, w) * .8 * (1 - t) * ss(.15, .6, d))[..., None]
    rgb = rgb * (1 - blue) + np.array([110, 165, 255.]) * blue
    a = np.clip(d * 1.25, 0, 1) * (1 - .55 * ss(.65, 1, t))
    edge = np.minimum.reduce([xx, yy, N - 1 - xx, N - 1 - yy]); a = a * ss(1, 8, edge)
    j, i = divmod(f, G); sheet[j * N:(j + 1) * N, i * N:(i + 1) * N] = np.dstack([rgb, a * 255]).round().astype(np.uint8)
Image.fromarray(sheet).save("imports/sync/flame28/flame.png")
k = sheet[..., 3:] / 255.; night = np.array([18, 20, 30.])
Image.fromarray((night * (1 - k) + sheet[..., :3] * k).astype(np.uint8)).save("build/exhaust/flame_look.png")
# the same shapes without the colour: the nitro flame tints it blue
white = sheet.copy(); white[..., :3] = sheet[..., :3].max(-1, keepdims=True)
Image.fromarray(white).save("imports/sync/flame28/flame_white.png")
# the same fire seen from BEHIND the car: a ragged ball, blue in the middle (it always turns to the camera)
ball = np.zeros_like(sheet)
X, Y = (xx + .5 - N / 2) / (N * .5), (yy + .5 - N / 2) / (N * .5)
for f in range(G * G):
    t = (f + .5) / (G * G)
    flow = t * .3
    wob = lambda n, k, s: pick(n, X * k + s, Y * k * .5 + flow)
    r = np.hypot(X + .07 * wob(B, .22, .1), Y + .07 * wob(B, .22, .6))
    big = (.2 + .5 * ss(0, .3, t)) * (1 - .45 * ss(.55, 1, t)) * (1 + .2 * wob(A, .2, .3) + .1 * wob(B, .25, .8))
    q = r / np.clip(big, .05, 1)
    torn = .5 * wob(B, .24, .4) + .35 * wob(C, .28, .2)
    d = np.exp(-1.5 * q ** 2.2) * ss(1.25, .7, q) * ss(-1.6 + 2.6 * t, .3 + 1.7 * t, torn + 1.1 - .5 * q)
    d = np.clip(gaussian_filter(d, 1.3), 0, 1)
    heat = np.clip(d ** .8 * (1.1 - .45 * np.clip(q, 0, 1)) * (1.05 - .55 * t) + .06 * torn * d, 0, 1)
    rgb = np.stack([np.interp(heat, RAMP[:, 0], RAMP[:, c]) for c in (1, 2, 3)], -1)
    blue = (ss(.5, .1, q) * .7 * (1 - t))[..., None]
    rgb = rgb * (1 - blue) + np.array([110, 165, 255.]) * blue
    edge = np.minimum.reduce([xx, yy, N - 1 - xx, N - 1 - yy]); a = np.clip(d * 1.2, 0, 1) * (1 - .55 * ss(.65, 1, t)) * ss(1, 10, edge)
    j, i = divmod(f, G); ball[j * N:(j + 1) * N, i * N:(i + 1) * N] = np.dstack([rgb, a * 255]).round().astype(np.uint8)
Image.fromarray(ball).save("imports/sync/flame28/flame_back.png")
k = ball[..., 3:] / 255.
Image.fromarray((night * (1 - k) + ball[..., :3] * k).astype(np.uint8)).resize((640, 640)).save("build/exhaust/flame_back_look.png")
