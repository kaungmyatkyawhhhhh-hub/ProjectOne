"""jc31_tex.py: our own pictures for Junction City (31 Dec 2026), painted by code from colours measured in the photos. No letters.
clad.png rows (v of 1024): 0-200 grey-beige column granite | 200-400 light stone of the towers | 400-600 pale metal panels | 600-700 dark metal | 700-824 plaster, roof | 824-1024 ribbed silver wall
glt.png 8 rows of tower glass (48 studs)   glp.png 4 rows: shop glass, blinds, dark band, louvres (48 studs)   lit.png white, shops, rooms, light strips (+ lit_e)
site.png kerb, planter stone, louvres, solar, lane, hedge   pave.png striped paving 24 x 24   leaf.png leaves (see-through)   led.png the big screen"""
import os
import numpy as np, cv2
import mc31_tex as T
from mc31_tex import noise, flat, fine, slabs, cuts, curtain, W
OUT = os.path.join(T.HERE, "..", "..", "..", "build", "swarm31", "junction_city", "tex"); os.makedirs(OUT, exist_ok=True)


def clad():
    a = np.zeros((W, W, 3), np.float32)
    s = slabs(200, (176, 163, 146), 90, 150, .03, .82, 101, rows=2, streak=.08); s *= (1 + .10 * noise(200, W, 4, 102) + .06 * noise(200, W, 9, 103))[..., None]; a[0:200] = s
    a[200:400] = slabs(200, (208, 201, 188), 100, 130, .018, .88, 104, rows=2, streak=.07)
    a[400:600] = slabs(200, (206, 207, 201), 78, 92, .008, .90, 105, streak=.06)
    a[600:700] = flat(100, W, (64, 66, 68)) * (1 + .06 * noise(100, W, 80, 106, 50))[..., None]
    a[700:824] = flat(124, W, (170, 168, 162)) * (1 + .07 * noise(124, W, 60, 107, 40))[..., None]
    r = np.random.default_rng(108); b = flat(200, W, (186, 190, 192)); x = np.arange(W); b *= (.90 + .10 * np.abs(np.sin(x * np.pi / 16)))[None, :, None]; b[:, ::16] *= .72          # ribs, some of them open: dark slots of uneven length
    for i in range(0, W, 16):
        if r.random() < .42: y = r.integers(6, 120); b[y:y + r.integers(30, 110), i + 5:i + 11] = (44, 48, 52)
    a[824:1024] = b; return a + fine(W, W, 3, 109)


def glt():
    """tower glass: thin mullions every 3 studs or so, a transom near the top, sky in it, some blinds"""
    o = []
    for q in range(8):
        r = np.random.default_rng(120 + q); h = 128; a = flat(h, W, [(76, 106, 128), (66, 96, 119), (82, 112, 132), (57, 82, 102)][q % 4]) * np.linspace(1.16, .84, h)[:, None, None] * (1 + .16 * noise(h, W, 170, 130 + q, h))[..., None]; x = cuts(W, 54, 84, r)
        for i in range(len(x) - 1):
            t = r.random(); s = slice(x[i], x[i + 1])
            if t < .13: a[:int(h * r.uniform(.4, 1)), s] = a[:1, s] * 0 + np.array((150, 156, 152)) * r.uniform(.8, 1)
            elif t < .32: a[:, s] *= r.uniform(.52, .72)
            else: a[:, s] *= r.uniform(.9, 1.1)
            a[:, x[i]:x[i] + 3] = (34, 40, 45)
        a[26:29] = (60, 68, 74); a[:4] *= .5; o.append(a + fine(h, W, 1.6, 140 + q))
    return np.concatenate(o)


def glp():
    r = np.random.default_rng(150); h = 256; o = []
    a = flat(h, W, (50, 84, 76)) * np.linspace(1.25, .8, h)[:, None, None] * (1 + .22 * noise(h, W, 200, 151, 90))[..., None]              # shop glass, two storeys, green by its edge
    for k in range(9): x = int(k * W / 9); a[:, x:x + 3] = (120, 170, 160); a[150:, x + 20:x + 90] *= r.uniform(.6, 1.7)
    for k in range(5): x = int(r.integers(0, W - 160)); a[60:96, x:x + 150] += np.array((58, 66, 62)) * r.uniform(.4, 1)                         # sky and houses in it
    a[94:101] = (38, 46, 46); a[-10:] = (52, 54, 54); o.append(a)
    a = flat(h, W, (200, 214, 214)) * np.linspace(1.06, .93, h)[:, None, None]; x = np.linspace(0, W, 9).astype(int)                       # white blinds behind clear glass
    for i in range(8): a[:, x[i]:x[i + 1]] *= r.uniform(.86, 1.05); a[:, x[i]:x[i] + 4] = (104, 112, 112)
    a[70:74] = (120, 128, 128); a[:6] *= .6; a[74:] *= (1 + .05 * noise(h - 74, W, 60, 153, 180))[..., None]; o.append(a)
    a = flat(h, W, (46, 60, 70)) * (1 + .2 * noise(h, W, 200, 154, h))[..., None]; a[:, np.linspace(0, W - 4, 13).astype(int)] = (26, 32, 36); a[int(h * .5):int(h * .5) + 4] = (30, 36, 40); o.append(a)
    a = flat(h, W, (150, 152, 150)); 
    for y in range(0, h, 16): a[y:y + 7] = (56, 58, 60); a[y + 7:y + 9] = (196, 198, 196)
    o.append(a); return np.concatenate(o) + fine(W, W, 1.6, 155)


def lit():
    c = np.zeros((W, W, 3), np.float32); r = np.random.default_rng(160); h = 256; c[:h] = (244, 246, 250); y = np.linspace(0, W, 9).astype(int); c[110:h] = np.array((214, 206, 158)) * np.linspace(.78, 1, h - 110)[:, None, None]      # white lamps; under them the blinds of the glass front, lit from behind
    for i in range(8): c[110:h, y[i]:y[i + 1]] *= r.uniform(.62, 1.05); c[110:h, y[i]:y[i] + 4] = 40
    a = flat(h, W, (226, 224, 210)) * np.linspace(1., .5, h)[:, None, None]                    # shops, two storeys: ceiling lights, shelves, people-high dark things
    for x in range(8, W, 70): cv2.line(a, (x, 14), (x + 40, 14), (255, 255, 250), 5); cv2.line(a, (x + 20, 116), (x + 50, 116), (255, 252, 236), 4)
    a[92:102] = (60, 62, 62)
    for k in range(26): x = int(r.integers(0, W - 60)); w = int(r.integers(16, 54)); y = int(r.integers(190, 226)); a[y:, x:x + w] *= r.uniform(.25, .6)
    for k in range(9): x = int(k * W / 9); a[:, x:x + 4] = 24
    c[h:2 * h] = a; a = flat(h, W, (10, 13, 17)); x = cuts(W, 54, 84, r)                           # rooms behind curtains, warm; many stay dark
    for i in range(len(x) - 1):
        w = x[i + 1] - x[i]
        if r.random() < .62: a[:, x[i]:x[i + 1]] = curtain(w, h, (232, 184, 118), r, 5) * r.uniform(.35, .95) * np.linspace(1.1, .6, h)[:, None, None]
        a[:, x[i]:x[i] + 4] = 8
    a[52:58] = 12; c[2 * h:3 * h] = a; a = flat(h, W, (9, 12, 16))                               # a warm strip of light beside the stone bar
    for i in range(8): x0 = i * 128 + 8; a[:, x0:x0 + 22] = np.array((255, 206, 138)) * np.linspace(1., .35, h)[:, None, None]; a[:, x0 + 22:x0 + 60] += np.array((70, 52, 30)) * np.linspace(1, .2, h)[:, None, None]
    c[3 * h:] = a; return c


def leafy(h, w, seed, n, base):
    """many small painted leaves"""
    r = np.random.default_rng(seed); a = flat(h, w, (22, 34, 14)); 
    for i in range(n):
        x, y, L = r.integers(0, w), r.integers(0, h), r.uniform(5, 10); t = r.uniform(0, 180); k = r.uniform(.45, 1.15) * (.5 + .5 * i / n); col = tuple(float(v) for v in np.array(base) * k)
        for dx in (0, -w if x > w / 2 else w): cv2.ellipse(a, (int(x + dx), int(y)), (int(L), int(L * .42) + 1), t, 0, 360, col, -1, cv2.LINE_AA)
    return a


def site():
    a = np.zeros((W, W, 3), np.float32); r = np.random.default_rng(170); k = flat(128, W, (204, 200, 192))
    for x in range(0, W, 256): k[:, x:x + 128] = (156, 44, 40)
    a[:128] = k * (1 - .25 * np.clip(noise(128, W, 24, 171) + noise(128, W, 7, 172) * .7, 0, 1))[..., None]
    a[128:256] = slabs(128, (150, 143, 132), 120, 190, .04, .8, 173) * (1 + .1 * noise(128, W, 5, 174))[..., None]
    a[256:384] = (176, 178, 176)
    for y in range(256, 384, 16): a[y:y + 8] = (58, 60, 62)
    s = flat(128, W, (30, 40, 58)) * (1 + .1 * noise(128, W, 100, 175))[..., None]; s[::32] = (120, 126, 132); s[:, ::64] = (120, 126, 132); a[384:512] = s
    d = flat(256, W, (92, 91, 88)) * (1 + .08 * noise(256, W, 60, 176) + .10 * noise(256, W, 3, 177) + .06 * noise(256, W, 14, 178))[..., None]; a[512:768] = d
    a[768:] = leafy(256, W, 179, 9000, (96, 128, 52)); return a + fine(W, W, 3, 180)


def pave():
    """grey paving in long stripes, light and dark, as on the forecourt"""
    r = np.random.default_rng(190); a = np.zeros((W, W, 3), np.float32); hs = np.linspace(0, W, 17).astype(int)
    for q in range(16):
        x = cuts(W, 90, 150, r); base = [(132, 129, 124), (112, 110, 107), (142, 139, 133), (104, 102, 100)][q % 4]; sh = int(r.integers(0, W))
        for i in range(len(x) - 1): idx = (np.arange(x[i], x[i + 1]) + sh) % W; a[hs[q]:hs[q + 1], idx] = np.array(base) * r.normal(1, .05); a[hs[q]:hs[q + 1], idx[0]] *= .72
        a[hs[q]:hs[q] + 2] *= .74
    return a * (1 + .08 * noise(W, W, 140, 191) + .05 * noise(W, W, 24, 192))[..., None] + fine(W, W, 4, 193)


def leaf():
    """a spray of leaves on nothing: colour + alpha, 512"""
    r = np.random.default_rng(200); c = flat(512, 512, (70, 96, 40)); m = np.zeros((512, 512), np.float32)
    for i in range(330):
        t, d = r.uniform(0, 6.283), 225 * np.sqrt(r.random()); x, y = int(256 + np.cos(t) * d), int(256 + np.sin(t) * d); L = r.uniform(16, 27); an = np.degrees(t) + r.uniform(-50, 50); k = r.uniform(.6, 1.2) * (.55 + .45 * i / 330); e = (int(L), int(L * .4))
        cv2.ellipse(c, (x, y), e, an, 0, 360, tuple(float(v) for v in np.array((128, 164, 72)) * k), -1, cv2.LINE_AA); cv2.ellipse(m, (x, y), e, an, 0, 360, 255., -1, cv2.LINE_AA)
    return np.dstack([c, m])


def led():
    """the screen: golden padauk flowers over deep green-blue, painted by us"""
    H = 720; r = np.random.default_rng(210); y, x = np.mgrid[0:H, 0:W] / H; a = np.stack([20 + 40 * y, 92 + 60 * (1 - y), 96 + 50 * x], -1).astype(np.float32); a = cv2.GaussianBlur(a * (1 + .25 * noise(H, W, 200, 211))[..., None], (0, 0), 3)
    L = [(r.uniform(-.05, 1.5), r.uniform(-.05, 1.05), r.uniform(.05, .10)) for _ in range(46)] + [(.42, .5, .2), (1.02, .36, .17), (.78, .78, .15), (.1, .82, .14), (1.3, .72, .16), (.14, .2, .13)]
    for i, (cx, cy, s) in enumerate(L):
        if i < 46: cv2.ellipse(a, (int(cx * H), int(cy * H)), (int(s * H * 1.5), int(s * H * .5)), r.uniform(0, 180), 0, 360, tuple(float(v) for v in np.array((34, 104, 62)) * r.uniform(.7, 1.3)), -1, cv2.LINE_AA); continue
        for lay, n, q, col in ((0, 7, 1., (236, 158, 20)), (1, 6, .74, (252, 190, 40)), (2, 5, .46, (255, 214, 84))):
            for k in range(n):
                t = 6.283 * (k + lay * .4) / n + i; p = (int((cx + np.cos(t) * s * q * .55) * H), int((cy + np.sin(t) * s * q * .55) * H)); e = (int(s * q * .62 * H), int(s * q * .40 * H)); d = np.degrees(t)
                cv2.ellipse(a, p, e, d, 0, 360, tuple(v * .8 for v in col), -1, cv2.LINE_AA); cv2.ellipse(a, p, (int(e[0] * .9), int(e[1] * .84)), d, 0, 360, tuple(float(v) for v in col), -1, cv2.LINE_AA)
        cv2.circle(a, (int(cx * H), int(cy * H)), int(s * H * .12), (190, 92, 20), -1, cv2.LINE_AA)
    return cv2.resize(np.clip(a, 0, 255), (W, W), interpolation=cv2.INTER_AREA)


if __name__ == "__main__":
    P = dict(clad=clad(), glt=glt(), glp=glp(), lit=lit(), site=site(), pave=pave(), led=led()); P["lit_e"], P["led_e"] = [np.repeat(P[k].max(2, keepdims=True), 3, 2) for k in ("lit", "led")]; f = lambda a: np.clip(a, 0, 255).astype(np.uint8)
    for n, a in P.items(): cv2.imwrite(os.path.join(OUT, "jc31_%s.png" % n), f(a)[:, :, ::-1])
    l = f(leaf()); cv2.imwrite(os.path.join(OUT, "jc31_leaf.png"), l[:, :, [2, 1, 0, 3]]); cv2.imwrite(os.path.join(OUT, "jc31_glass_r.png"), np.full((64, 64, 3), 26, np.uint8))
    P["leaf"] = l[:, :, :3] * (l[:, :, 3:] / 255.) + 90 * (1 - l[:, :, 3:] / 255.)
    S = np.concatenate([np.concatenate([cv2.resize(f(P[k]), (512, 512), interpolation=cv2.INTER_AREA) for k in q], 1) for q in (("clad", "glt", "glp", "lit"), ("site", "pave", "leaf", "led"))]); cv2.imwrite(os.path.join(OUT, "_sheet.jpg"), S[:, :, ::-1])
