"""mc31_tex.py: our own pictures for Myanmar Centre (outside, 31 Dec 2026), painted by code from colours measured in the photos.
clad.png  rows (v, 1024 high): 0-256 grey granite slabs | 256-512 cream tower sheet | 512-768 white painted metal | 768-896 black granite | 896-1024 plaster, dark metal
glt.png   8 rows of tower and hotel windows (48 studs wide)      glp.png  4 rows of podium windows with curtains (40 studs wide)
lit.png   4 rows of lit rooms + lit_e.png the glow       site.png  planks, pool tiles, rough stone, kerbs, setts      pave.png  slabs 24 x 24 studs
All repeat in u. No letters."""
import math, os
import numpy as np, cv2
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "..", "build", "swarm31", "plaza_melia", "tex"); os.makedirs(OUT, exist_ok=True)
W = 1024
R = np.random.default_rng(31)


def noise(h, w, cell, seed, cy=None):
    """soft noise -1..1 that repeats in both ways"""
    r = np.random.default_rng(seed); cy = cy or cell; a = r.normal(size=(max(2, h // cy), max(2, w // cell)))
    a = np.pad(a, 2, mode="wrap"); s = cv2.resize(a, None, fx=w / (a.shape[1] - 4), fy=h / (a.shape[0] - 4), interpolation=cv2.INTER_CUBIC)
    y, x = int(2 * h / (a.shape[0] - 4)), int(2 * w / (a.shape[1] - 4)); s = s[y:y + h, x:x + w]; return s / (np.abs(s).max() + 1e-9)


def flat(h, w, c): return np.ones((h, w, 3), np.float32) * np.array(c, np.float32)
def fine(h, w, amp, seed): return np.random.default_rng(seed).normal(0, amp, (h, w, 1)).astype(np.float32)


def cuts(total, lo, hi, r):
    """uneven widths that fill total"""
    v = []
    while sum(v) < total: v.append(r.integers(lo, hi))
    v = np.array(v, float); v = np.round(np.cumsum(v * total / v.sum())).astype(int); return np.r_[0, v]


def slabs(h, c, lo, hi, tone, joint, seed, rows=1, streak=.05, off=True):
    r = np.random.default_rng(seed); a = flat(h, W, c); ys = np.linspace(0, h, rows + 1).astype(int)
    for q in range(rows):
        x = cuts(W, lo, hi, r); sh = r.integers(0, W) if off else 0
        for i in range(len(x) - 1):
            k = 1 + r.normal(0, tone); warm = r.normal(0, tone * .12); idx = (np.arange(x[i], x[i + 1]) + sh) % W
            a[ys[q]:ys[q + 1], idx] *= np.array([k + warm, k, k - warm]); a[ys[q]:ys[q + 1], [idx[0], (idx[0] + 1) % W]] *= joint
        if q: a[ys[q]:ys[q] + 2] *= joint
    s = noise(h, W, 9, seed + 1, h) * .6 + noise(h, W, 40, seed + 2, h) * .4; g = np.linspace(1, .25, h)[:, None]      # rain runs down from the ledge
    a *= (1 - streak * np.clip(s, 0, 1) * g)[..., None]; a *= (1 + .03 * noise(h, W, 128, seed + 3, 64))[..., None]
    return a + fine(h, W, 3.2, seed + 4)


def clad():
    a = np.zeros((W, W, 3), np.float32)
    a[0:256] = slabs(256, (180, 176, 167), 62, 94, .024, .80, 1, streak=.16)
    a[256:512] = slabs(256, (196, 186, 168), 80, 118, .012, .91, 2, rows=2, streak=.07)
    a[512:768] = slabs(256, (196, 194, 187), 236, 276, .006, .82, 3, streak=.12)
    d = flat(128, W, (40, 38, 38)) + (noise(128, W, 12, 5) * 5 + noise(128, W, 5, 6) * 4)[..., None]; x = cuts(W, 120, 170, R); d[:, x[:-1]] = 22; a[768:896] = d + fine(128, W, 3, 7)
    a[896:1024] = flat(128, W, (176, 171, 162)) * (1 + .05 * noise(128, W, 60, 8, 40))[..., None] + fine(128, W, 3, 9)
    return a


def curtain(w, h, c, r, folds=7):
    x = np.linspace(0, 1, w); f = .86 + .14 * np.sin(x * folds * 2 * np.pi + r.uniform(0, 6)) * r.uniform(.6, 1); return np.ones((h, w, 3)) * np.array(c) * f[None, :, None]


def panes(h, n, seed, glass, cloth, share, dark, strip=0, frame=(38, 44, 46)):
    """a row of n panes: tinted glass that mirrors a sky, some with curtains behind; strip = low strip under a dark bar"""
    r = np.random.default_rng(seed); g = np.linspace(1.18, .86, h)[:, None, None]; a = flat(h, W, glass) * g * (1 + .10 * noise(h, W, 150, seed + 1, h))[..., None]; pw = W / n; k = 0
    while k < n:
        run = min(n - k, r.integers(1, 5)); t = r.random()
        for j in range(run):
            x0, x1 = int((k + j) * pw), int((k + j + 1) * pw)
            if t < share: a[:, x0:x1] = a[:, x0:x1] * .42 + curtain(x1 - x0, h, cloth, r) * .58 * r.uniform(.86, 1.06)
            elif t > 1 - dark: a[:, x0:x1] *= r.uniform(.42, .6); a[:max(3, h // 12), x0:x1] += 12
            else: a[:, x0:x1] *= r.uniform(.9, 1.08)
        k += run
    if strip: a[h - strip:] *= .5; a[h - strip - 3:h - strip] = frame
    for k in range(n): x = int(k * pw); a[:, x:x + (3 if h < 200 else 4)] = frame
    a[:3] *= .45; a[3:8] *= .75; a[-2:] = frame                      # shade under the slab above
    return np.clip(a, 0, 255) + fine(h, W, 1.6, seed + 9)


def glt(): return np.concatenate([panes(128, 10, 50 + i, [(80, 118, 124), (68, 101, 109)][i % 2], (126, 150, 146) if i < 4 else (142, 170, 168), .22 if i < 4 else .55, .24 if i < 4 else .10) for i in range(8)])
def glp(): return np.concatenate([panes(256, 8, 70 + i, (66, 100, 110), (134, 176, 182), [.7, .45, .2, .6][i], [.05, .15, .3, .12][i], strip=0) for i in range(4)])


def lit():
    c = np.zeros((W, W, 3), np.float32); r = np.random.default_rng(9)
    for q, (n, base, kind) in enumerate([(10, (214, 224, 222), 'office'), (10, (232, 206, 150), 'office'), (10, (236, 188, 118), 'room'), (10, (214, 136, 54), 'hall')]):
        h = 256; a = flat(h, W, base) * np.linspace(1.0, .5, h)[:, None, None]
        if kind == 'office':
            for x in range(12, W, 62): cv2.line(a, (x, 14 + q * 4), (x + 34, 14 + q * 4), (255, 255, 250), 5); cv2.line(a, (x + 14, 40), (x + 36, 40), (255, 252, 240), 3)
            a[int(h * .62):] *= .55
        elif kind == 'hall':                                   # (round 2) the hotel's restaurant floor: amber, hanging lamps, curtains at the sides
            a = flat(h, W, base) * (np.interp(np.arange(h), [0, 40, 150, 256], [.75, 1.05, .85, .45]))[:, None, None] * (1 + .16 * noise(h, W, 60, 77, 50))[..., None]
            for k in range(26): x, y = int(r.uniform(8, W - 8)), int(r.uniform(46, 104)); cv2.circle(a, (x, y), int(r.integers(4, 8)), (255, 226, 160), -1, cv2.LINE_AA); cv2.line(a, (x, 4), (x, y - 6), (150, 92, 36), 1)
            for k in range(18): x = int(r.uniform(0, W - 60)); cv2.rectangle(a, (x, int(r.uniform(176, 204))), (x + int(r.integers(24, 60)), h), (92, 54, 24), -1)
            for k in range(n): x = int((k + .5) * W / n); a[:, max(0, x - 50):x - 38] *= .72
        else:
            for k in range(n):
                x0, x1 = int(k * W / n), int((k + 1) * W / n); s = r.uniform(.5, 1.05); a[:, x0:x1] = curtain(x1 - x0, h, base, r, 6) * s * np.linspace(1.1, .72, h)[:, None, None]
                if r.random() < .35: a[int(h * .2):, x0 + 20:x1 - 20] = np.array(base) * .32
        for k in range(n): x = int(k * W / n); a[:, x:x + 4] = 26
        a[:4] = 26; c[q * 256:q * 256 + 256] = a
    return c


def site():
    a = np.zeros((W, W, 3), np.float32); r = np.random.default_rng(12)
    ys = np.linspace(0, 256, 17).astype(int)                                                      # timber planks, 0.63 stud each
    for i in range(16): t = r.normal(1, .06); a[ys[i]:ys[i + 1]] = np.array((158, 108, 82)) * t * (1 + .05 * noise(ys[i + 1] - ys[i], W, 90, 200 + i, 4))[..., None]; a[ys[i]:ys[i] + 2] *= r.uniform(.70, .80)
    t = np.zeros((128, W, 3), np.float32); s = 16                                                 # pool tiles
    for y in range(8):
        for x in range(64): t[y * s:(y + 1) * s, x * s:(x + 1) * s] = np.array((70, 128, 132)) * r.normal(1, .10) + r.normal(0, 4, 3)
    t[::s] = (92, 138, 140); t[:, ::s] = (92, 138, 140); a[256:384] = t
    b = flat(128, W, (150, 134, 112)); y = 14; b[:14] = (164, 160, 152)                          # rough stone in thin courses under a grey cap
    while y < 128:
        h = int(r.integers(5, 11)); x = cuts(W, 40, 130, r)
        for i in range(len(x) - 1): b[y:y + h, x[i]:x[i + 1]] *= r.normal(1, .065); b[y:y + h, x[i]] *= .84
        b[y:y + 1] *= .82; y += h
    b[14:] *= (1 - .28 * np.clip(noise(114, W, 14, 14, 114), 0, 1) * np.linspace(1, .3, 114)[:, None])[..., None]; a[384:512] = b
    k = flat(128, W, (206, 200, 190))                                                             # kerb blocks, red and white, worn
    for x in range(0, W, 256): k[:, x:x + 128] = (150, 52, 46)
    k *= (1 - .22 * np.clip(noise(128, W, 24, 15) + noise(128, W, 7, 16) * .7, 0, 1))[..., None]; a[512:640] = k
    k = flat(128, W, (44, 44, 44))
    for x in range(0, W, 256): k[:, x:x + 128] = (204, 160, 44)
    a[640:768] = k * (1 - .2 * np.clip(noise(128, W, 20, 17), 0, 1))[..., None]
    t = flat(128, W, (196, 184, 168))                                                             # setts
    for y in range(8):
        for x in range(64): t[y * 16:(y + 1) * 16, (np.arange(x * 16, x * 16 + 16) + 8 * (y % 2)) % W] *= r.normal(1, .06)
        t[y * 16:y * 16 + 2] *= .74; t[y * 16:(y + 1) * 16, (np.arange(64) * 16 + 8 * (y % 2)) % W] *= .74
    a[768:896] = t; a[896:1024] = flat(128, W, (84, 66, 48)) * (1 + .3 * noise(128, W, 6, 18) + .15 * noise(128, W, 20, 19))[..., None]   # dry leaves and soil
    return a + fine(W, W, 4, 20)


def pave():
    a = flat(W, W, (140, 131, 122)); r = np.random.default_rng(21); y = 0; hs = cuts(W, 70, 84, r)            # (round 2) slabs of 0.6 m: 13 rows in 24 studs
    for q in range(len(hs) - 1):
        x = cuts(W, 74, 150, r); sh = r.integers(0, W)
        for i in range(len(x) - 1): idx = (np.arange(x[i], x[i + 1]) + sh) % W; t = r.normal(1, .05) * (.88 if r.random() < .05 else 1); a[hs[q]:hs[q + 1], idx] *= t; a[hs[q]:hs[q + 1], [idx[0], idx[1]]] *= .66
        a[hs[q]:hs[q] + 2] *= .66
    a *= (1 + .07 * noise(W, W, 130, 22) + .04 * noise(W, W, 30, 23))[..., None]; return a + fine(W, W, 4, 24)


def dots():
    """gold string lights, see-through between them: 0-512 loose strings over a hedge, 512-1024 wound round a cone"""
    r = np.random.default_rng(44); m = np.zeros((W, W), np.float32)
    for y0, n, amp in ((40, 13, 34), (560, 11, 26)):
        for k in range(n):
            y = y0 + k * (430 / n) + r.uniform(-10, 10); f, ph = r.integers(1, 5), r.uniform(0, 6.28); x = r.uniform(0, 20)
            while x < W: cv2.circle(m, (int(x), int(y + math.sin(x / W * f * 6.2832 + ph) * amp * r.uniform(.8, 1.2) + r.uniform(-7, 7))), int(r.integers(3, 6)), float(r.uniform(.7, 1)), -1, cv2.LINE_AA); x += r.uniform(17, 46)
    halo = np.clip(cv2.GaussianBlur(m, (0, 0), 7) * 1.5, 0, 1); a = np.clip(np.maximum(m, halo * .6), 0, 1)[..., None]; return np.concatenate([np.array((255, 172, 62)) * np.ones((W, W, 1)) + m[..., None] * (0, 50, 80), a * 255], 2)


if __name__ == "__main__":
    P = dict(clad=clad(), glt=glt(), glp=glp(), lit=lit(), site=site(), pave=pave(), dots=dots()); P["lit_e"] = np.repeat(P["lit"].max(2, keepdims=True), 3, 2)
    for n, a in P.items(): cv2.imwrite(os.path.join(OUT, "mc31_%s.png" % n), np.clip(a, 0, 255).astype(np.uint8)[:, :, ::-1] if a.shape[2] == 3 else cv2.cvtColor(np.clip(a, 0, 255).astype(np.uint8), cv2.COLOR_RGBA2BGRA))
    cv2.imwrite(os.path.join(OUT, "mc31_dots_e.png"), np.clip(P["dots"][:, :, 3:].repeat(3, 2), 0, 255).astype(np.uint8)); cv2.imwrite(os.path.join(OUT, "mc31_glass_r.png"), np.full((64, 64, 3), 150, np.uint8))
    S = np.concatenate([np.concatenate([cv2.resize(np.clip(P[k], 0, 255).astype(np.uint8), (512, 512), interpolation=cv2.INTER_AREA) for k in q], 1) for q in (("clad", "glt", "glp"), ("lit", "site", "pave"))]); cv2.imwrite(os.path.join(OUT, "_sheet.jpg"), S[:, :, ::-1])
