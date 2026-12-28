"""hang_atlas.py (28 Dec 2026): the ONE picture sheet of the hung things on Yangon's house fronts -> imports/sync/dress28/fronts_c/_n/_r.png + fronts_uv.json (build/dress28/fronts)."""
import os, sys, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, cv2
import hang_paint as H; from hang_paint import *; import hang_draw as D
def sheets():
    for name, x, y, w, base, rust, seed in (('blue', 0, 0, 1024, (108, 150, 184), .28, 11), ('bluerust', 1024, 0, 1024, (104, 136, 160), .72, 21), ('rust', 0, 256, 1024, (126, 116, 106), 1.02, 31)):
        c, a, h = tin(256, w, base, rust, seed); put(name, x, y, c, a, h, .72)
    for name, x, base, rust, seed in (('green', 1024, (92, 132, 112), .45, 41), ('grey', 1536, (150, 152, 148), .5, 51)):
        c, a, h = tin(256, 512, base, rust, seed, 16, 2); put(name, x, 256, c, a, h, .72)
    c, a, h = tin(256, 1024, (70, 76, 80), .75, 61, dirt=.9); c = cv2.resize(c * .62, (1024, 128), interpolation=cv2.INTER_AREA); put('under', 1024, 1728, c, None, cv2.resize(h, (1024, 128)), .9)
def moulds():
    """rain and mould runs under a ledge, 3 x 3 m; the middle (a window at x 0.7-2.3, y 0.85-2.3 m) stays free"""
    for name, x, seed, amount in (('mould1', 0, 71, .1), ('mould2', 512, 83, -.25)):
        n = 512; Y, X = np.mgrid[0:n, 0:n].astype('f4'); X /= n; v = Y / n
        lane = noise(1, n, 15, 1, seed)[0] * .7 + noise(1, n, 5, 1, seed + 1)[0] * .45 + noise(1, n, 60, 1, seed + 2)[0] * .4
        reach = np.clip(.30 + .30 * lane + amount * .5, .03, 1.02)
        wig = noise(n, n, 40, 60, seed + 3) * 2.2; L = np.take_along_axis(np.repeat(reach[None], n, 0), np.clip(X * n + wig, 0, n - 1).astype(int), 1)
        win = (X > .215) & (X < .785); L = np.where(win, np.minimum(L, .20 + .025 * noise(1, n, 6, 1, seed + 4)), L)
        d = step(1 - v / np.maximum(L, .01), 0, .55)
        sl = np.clip(.42 * noise(1, n, 9, 1, seed + 5)[0] + .35 * np.exp(-((np.arange(n) / n - .235) / .03) ** 2) * 2 + .3 * np.exp(-((np.arange(n) / n - .765) / .03) ** 2) * 2 - .05, 0, .3)
        d = np.maximum(d, step(1 - (v - .73) / np.maximum(sl[None], .01), 0, .7) * (v > .73) * win)                      # under the window sill
        d *= np.clip(.72 + .22 * noise(n, n, 3, 80, seed + 6) + .07 * noise(n, n, 3, 6, seed + 7), 0, 1.1)
        side = step(np.minimum(X, 1 - X), 0, .02); a = np.clip(d * .72 * side, 0, .74); a[a < .03] = 0
        c = mix(flat(n, n, (56, 58, 53)), (72, 78, 58), step(noise(n, n, 30, 50, seed + 8), 0, 1.5) * .7); put(name, x, 704, c, a, None, .95)
    h, w = 192, 1024; Y, X = np.mgrid[0:h, 0:w].astype('f4'); v = 1 - Y / h
    top = .52 + .13 * noise(1, w, 40, 1, 91)[0] + .07 * noise(1, w, 9, 1, 92)[0]; d = step((top - v) + .1 * noise(h, w, 9, 7, 93), -.12, .3)
    a = np.clip(d * (.66 + .1 * noise(h, w, 12, 12, 94)), 0, .8); a[a < .03] = 0
    put('foot', 1024, 1024, mix(flat(h, w, (64, 60, 52)), (70, 76, 54), step(noise(h, w, 40, 14, 95) - v, -.3, 1.2)), a, None, .95)
def cables():
    def strands(h, w, n, spread, seed, stray=.12, wmin=1.2, wmax=2.6, loose=0):
        g = rng(seed); p = D.Pad(h, w); x = np.linspace(0, p.w, 160); t = x / p.w * 2 * np.pi; order = np.linspace(.55, 1.25, n)
        for i in range(n):
            y0 = p.h / 2 + np.clip(g.normal() * spread * p.h, -.36 * p.h, .36 * p.h); y = y0 * np.ones_like(x)
            for k in (1, 2, 3, 5): y += np.sin(k * t + g.uniform(0, 6.28)) * p.h * (.035 + stray * (g.random() < .3)) / k ** .8 * (1 + loose * .35)
            c = np.array(g.choice([(34, 34, 35), (44, 43, 42), (28, 28, 30), (58, 56, 54)])) * order[i]; wd = g.uniform(wmin, wmax) * 2
            y = np.clip(y, 5, p.h - 5); q = np.stack([x, y], 1); p.lay(p.line(q, wd), flat(p.h, p.w, c), 6, None); p.lay(p.line(q - (0, wd * .28), max(1, wd * .3)), flat(p.h, p.w, c + 34), 7)
        return p
    p = strands(192, 2048, 19, .2, 101)
    for k in range(9): xx = 220 + k * 440 + rng(k).uniform(-90, 90); p.lay(p.line([(xx, p.h * .3), (xx + 9, p.h * .7)], 5) * p.a, flat(p.h, p.w, (120, 116, 106)), 8)
    c, a, h = p.done(); a[:, 0] = a[:, -1] = np.maximum(a[:, 0], a[:, -1]); put('cable', 0, 512, c, a, h, .7)
    c, a, h = strands(160, 1024, 7, .1, 111, .12, 1.4, 2.6, .8).done(); put('loose', 0, 1728, c, a, h, .7)
    p = D.Pad(256, 256); g = rng(121); t = np.linspace(0, 2 * np.pi, 90)
    for i in range(34):
        r = g.normal(178, 17); e = g.uniform(.86, 1); o = g.uniform(-9, 9, 2); q = np.stack([256 + o[0] + r * np.cos(t) * e, 256 + o[1] + r * np.sin(t) + 9 * np.sin(3 * t + i)], 1)
        c = np.array((40, 40, 41)) * (.6 + i / 45); p.lay(p.line(q, g.uniform(4, 7)), flat(512, 512, c), 6); p.lay(p.line(q - 1.4, 2), flat(512, 512, c + 36), 7)
    for a0 in (.8, 2.7, 4.6): p.lay(p.line([(256 + 140 * np.cos(a0), 256 + 140 * np.sin(a0)), (256 + 222 * np.cos(a0), 256 + 222 * np.sin(a0))], 9), flat(512, 512, (128, 122, 108)), 9)
    for i in range(5): q = np.array([(256 + 170 * np.cos(i), 256 + 170 * np.sin(i)), (256 + 215 * np.cos(i + .4), 256 + 220 * np.sin(i + .4)), (256 + 236 * np.cos(i + .9), 256 + 236 * np.sin(i + .9))]); p.lay(p.line(q, 4), flat(512, 512, (38, 38, 39)), 6)
    c, a, h = p.done(); put('coil', 1152, 1472, c, a, h, .7)
