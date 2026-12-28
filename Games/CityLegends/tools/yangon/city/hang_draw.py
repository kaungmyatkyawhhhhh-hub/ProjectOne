"""hang_draw.py (28 Dec 2026): washing, plants, AC box, dish, bars and cables, drawn for hang_atlas.py. Work size is 2x the sheet's, made smaller at the end."""
import numpy as np, cv2
from hang_paint import rng, noise, step, mix, flat, grime
class Pad:
    """a picture under work at double size: colour, alpha, height"""
    def __init__(s, h, w): s.h, s.w = h * 2, w * 2; s.c = flat(s.h, s.w, (60, 60, 58)); s.a = np.zeros((s.h, s.w), 'f4'); s.z = np.zeros((s.h, s.w), 'f4'); s.y, s.x = np.mgrid[0:s.h, 0:s.w].astype('f4')
    def poly(s, pts):
        m = np.zeros((s.h, s.w), 'u1'); cv2.fillPoly(m, [np.round(np.array(pts) * 16).astype('i4')], 255, cv2.LINE_AA, 4); return m.astype('f4') / 255
    def line(s, pts, w):
        m = np.zeros((s.h, s.w), 'u1'); cv2.polylines(m, [np.round(np.array(pts) * 16).astype('i4')], False, 255, max(1, int(w)), cv2.LINE_AA, 4); return m.astype('f4') / 255
    def lay(s, m, c, z=None, shade=None):
        if shade is not None: s.c *= (1 - shade * s.a)[..., None]
        s.c = mix(s.c, c, m); s.a = np.maximum(s.a, m)
        if z is not None: s.z = s.z * (1 - m) + z * m
    def done(s):
        small = lambda q: cv2.resize(q, (s.w // 2, s.h // 2), interpolation=cv2.INTER_AREA)
        a = small(s.a); c = small(s.c * s.a[..., None]) / np.maximum(a, 1e-3)[..., None]
        return c, step(a, .3, .6), small(s.z)
def smooth(pts, n=6):
    """a closed outline through the points with soft corners"""
    p = np.array(pts, 'f4')
    for k in (.1, .2): q = np.roll(p, -1, 0); p = np.stack([p * (1 - k) + q * k, p * k + q * (1 - k)], 1).reshape(-1, 2)
    return p
# outlines in a unit box, x 0-1, y 0 (line) - 1 (hem)
SHIRT = [(.30, .0), (.40, .055), (.60, .055), (.70, .0), (.86, .05), (1.02, .30), (.88, .40), (.80, .28), (.83, .6), (.81, .97), (.55, .985), (.40, .955), (.17, .98), (.20, .6), (.19, .28), (.10, .41), (-.02, .31), (.13, .05)]
LONGS = [(.30, .0), (.40, .055), (.60, .055), (.70, .0), (.86, .05), (.95, .35), (1., .80), (.89, .82), (.82, .45), (.80, .30), (.82, .96), (.6, 1.), (.4, .965), (.18, .98), (.19, .30), (.16, .5), (.13, .74), (.01, .71), (.05, .33), (.14, .05)]
TROUS = [(.10, .0), (.90, .0), (.94, .5), (.97, .98), (.62, 1.), (.52, .32), (.47, .32), (.40, .99), (.05, .97), (.06, .5)]
CLOTH = [(.02, .01), (.5, .03), (.98, .0), (1., .5), (.97, .97), (.6, 1.), (.3, .97), (.03, .99), (.0, .5)]
def garment(p, kind, x, y, w, h, c, seed, pat=None):
    g = rng(seed); lean = g.uniform(-.05, .05)
    o = smooth([(x + w * (u + lean * v + g.uniform(-.012, .012)), y + h * v) for u, v in kind]); m = p.poly(o)
    u, v = (p.x - x) / w, (p.y - y) / h; H, W = p.h, p.w
    f = noise(H, W, 5, 90, seed) * .5 + noise(H, W, 12, 200, seed + 1) * .9 + noise(H, W, 12, 14, seed + 2) * .3 + .8 * np.sin(u * 17 + seed + 1.2 * np.sin(v * 3))        # hanging folds, long and soft
    f *= .45 + .55 * step(v, .0, .5); base = flat(H, W, c)
    if pat == 'check':                                                                                            # longyi: woven lines
        q = np.maximum(step(np.sin(u * 38 + f * .4), .55, .8), step(np.sin(v * 60), .6, .85) * .8); base = mix(base, np.array(c) * .45 + 95, q * .55)
    elif pat == 'bands': base = mix(base, np.array(c) * .35 + 40, step(np.sin(v * 34 + f * .15), .1, .4) * .7)
    elif pat == 'flower': base = mix(mix(base, (206, 190, 176), step(noise(H, W, 9, 9, seed + 5), .7, 1.) * .8), (150, 60, 80), step(noise(H, W, 6, 6, seed + 6), 1.2, 1.5) * .8)
    elif pat == 'hem': base = mix(base, np.array(c) * .5, ((v > .82) & (v < .92)) * .8)
    gy, gx = np.gradient(f); lit = np.clip(cv2.GaussianBlur(gx, (0, 0), 1.2) * -9, -1, 1)
    sh = .9 + .24 * lit + .12 * np.clip(f, -1.8, 1.6) - .1 * step(v, .55, 1) + .05 * step(.1 - v, 0, .1)
    e = cv2.GaussianBlur(m, (0, 0), 7); sh *= .74 + .26 * step(e, .45, .95)                                       # turns away at the sides
    if kind in (SHIRT, LONGS): sh *= 1 - .3 * np.exp(-((v - .04) / .03) ** 2) * (np.abs(u - .5) < .12)               # the neck
    base = base * sh[..., None] * (1 + .03 * noise(H, W, 1.6, 1.6, seed + 7))[..., None]
    cast = np.roll(cv2.GaussianBlur(m, (0, 0), 5), (4, 6), (0, 1)) * .4                                            # shadow on what hangs behind
    p.lay(m, base, 9 + f * 2.6, cast)
    for px in (x + w * .2, x + w * .8): p.lay(p.poly([(px - 3, y - 7), (px + 3, y - 7), (px + 3, y + 9), (px - 3, y + 9)]), flat(H, W, g.choice([(70, 100, 130), (176, 160, 120), (140, 60, 50)])), 14)
def washing(h, w, items, seed, sag=8):
    p = Pad(h, w); g = rng(seed); items = [(a, b * 1.18, *q) for a, b, *q in items]; tot = sum(i[1] for i in items); x = 16; gap = (p.w - 32 - tot) / max(1, len(items) - 1)
    ly = lambda q: 14 + sag * 2 * np.sin(np.pi * q / p.w)
    order = []
    for k in items: order.append((x, k)); x += k[1] + gap
    for j in g.permutation(len(order)):
        x, (kind, ww, hh, c, pat) = order[j]; garment(p, kind, x, ly(x + ww / 2) + 4, ww, hh, c, seed + 20 * int(j) + 1, pat)
    xs = np.linspace(0, p.w, 40); p.lay(p.line(np.stack([xs, ly(xs)], 1), 4), flat(p.h, p.w, (96, 98, 92)), 12); return p.done()
def leaf(p, x, y, ang, L, W, c, bend=.2):
    t = np.linspace(0, 1, 9); a = ang + bend * t * t * 2; cx = x + np.cumsum(np.r_[0, np.cos(a[1:])]) * L / 8; cy = y + np.cumsum(np.r_[0, np.sin(a[1:])]) * L / 8
    wd = W * np.sin(np.pi * np.clip(t, .02, 1) ** .8); nx, ny = -np.sin(a), np.cos(a)
    l = np.stack([cx + nx * wd, cy + ny * wd], 1); r = np.stack([cx - nx * wd, cy - ny * wd], 1); mid = np.stack([cx, cy], 1); c = np.array(c, 'f4')
    for side, f in ((l, 1.1), (r, .82)):
        q = np.round(np.r_[side, mid[::-1]] * 16).astype('i4'); cv2.fillPoly(p.ca, [q], tuple(float(k) for k in c * f), cv2.LINE_AA, 4); cv2.fillPoly(p.am, [q], 255, cv2.LINE_AA, 4)
def plants(h, w, pots, seed):
    """pots = (x middle 0-1, pot width px, pot height px, pot colour, plant kind, plant height px, leaf colour); double-size pixels"""
    p = Pad(h, w); g = rng(seed); p.am = np.zeros((p.h, p.w), 'u1'); p.ca = np.ascontiguousarray(p.c)
    for X, pw, ph, pc, kind, H, lc in pots:
        x0, top = X * p.w, p.h - 4 - ph; n = {'bush': 120, 'blade': 34, 'trail': 90, 'palm': 9}[kind]
        for i in range(n):
            t = i / n; shade = .42 + .68 * t + g.uniform(-.1, .1); c = np.clip(np.array(lc) * shade + g.uniform(-8, 8, 3), 0, 235)
            if kind == 'bush': r = np.sqrt(g.random()); a = g.uniform(0, 2 * np.pi); leaf(p, x0 + r * np.cos(a) * pw * .7, top - H * .42 + r * np.sin(a) * H * .48, g.uniform(-2.8, -.3), g.uniform(18, 34), g.uniform(5, 9), c)
            elif kind == 'blade': a = -np.pi / 2 + g.uniform(-.75, .75); leaf(p, x0 + g.uniform(-.2, .2) * pw, top + 3, a, H * g.uniform(.6, 1.05), g.uniform(3.5, 6), c, np.sign(a + np.pi / 2) * .35)
            elif kind == 'trail': q = g.uniform(-1, 1); leaf(p, x0 + q * pw * .6, top + abs(g.normal()) * ph * .7 - g.random() * H * .5, g.uniform(.2, 2.9), g.uniform(14, 24), g.uniform(4, 7), c)
            else:
                a = -np.pi / 2 + (i - n / 2 + .5) / n * 2.5; cv2.setRNGSeed(1); e = (x0 + np.cos(a) * H * .8, top + np.sin(a) * H * .8)
                for k in range(16):
                    f = k / 16; q = (x0 + (e[0] - x0) * f, top + (e[1] - top) * f + 26 * f * f)
                    for sg in (-1, 1): leaf(p, q[0], q[1], a + sg * .8, 34 * (1 - f * .6), 3.5, c * (.8 + .3 * (sg > 0)), sg * .2)
        P = p.poly([(x0 - pw / 2, top), (x0 + pw / 2, top), (x0 + pw * .4, p.h - 4), (x0 - pw * .4, p.h - 4)])
        u = (p.x - x0) / pw * 2; b = grime(flat(p.h, p.w, pc) * (.62 + .4 * np.sqrt(np.clip(1 - (u + .25) ** 2 * .8, 0, 1)))[..., None], seed + int(X * 99), .5)
        b *= (1 - .35 * np.exp(-np.abs(p.y - top - ph * .2) / 3))[..., None]
        front = P * (p.am < 128) if kind == 'trail' else P; p.ca[:] = mix(p.ca, b, front); p.am[:] = np.maximum(p.am, (P * 255).astype('u1'))
    p.c = np.asarray(p.ca); p.a = p.am.astype('f4') / 255; p.z = p.c.mean(2) / 40; return p.done()
