"""chfront30: plants.png, 1024 x 1024, one picture for palms and clipped trees (see-through between the leaves)
rows: 0-176 feather leaf in sun | 184-360 feather leaf in shade | 368-624 clipped leaves (closed, repeats in u) | 632-824 five leaf sprays | 832-944 palm trunk | 952-1016 green neck, thin stem"""
import numpy as np, cv2, sys
from chfront30_texkit import SS, noise, fine, flat, shrink, bleed, save
W = 1024


def feather(seed, dark, mid, bright, H=176):
    """half a feather leaf: midrib along the lower edge, base left, tip right"""
    r = np.random.default_rng(seed); a = np.zeros((H * SS, W * SS, 4), np.float32); a[..., :3] = mid; dark, mid, bright = (np.array(c, float) for c in (dark, mid, bright))
    def leaf(x, k):
        t = x / W; env = min(1, .42 + 2.6 * t) * (1 - max(0, t - .45) ** 1.5 * 1.75); L = (H - 8) * env * r.uniform(.66, 1.0); lean = r.uniform(.75, 1.05) * (1 + .5 * t)
        tip = np.array([min(x + L * lean * .8, W - 3), H - 5 - L]); base = np.array([x, H - 3.]); ctl = np.array([x + L * lean * .22, H - 5 - L * .62])
        s = np.linspace(0, 1, 9)[:, None]; c = (1 - s) ** 2 * base + 2 * s * (1 - s) * ctl + s * s * tip; d = np.gradient(c, axis=0); d /= np.linalg.norm(d, axis=1)[:, None]; n = np.c_[-d[:, 1], d[:, 0]]
        w = r.uniform(4.4, 6.4) * (np.minimum(1, .55 + s * 2) * (1 - s ** 2.6) + .03); q = r.beta(1.5, 1.5) if k else r.beta(1, 3)
        col = dark + (mid - dark) * min(1, q * 2) + (bright - mid) * max(0, q * 2 - 1); p = lambda z: np.round(z * SS * 8).astype(np.int32)
        cv2.fillPoly(a, [p(np.r_[c + n * w, (c - n * w)[::-1]])], (*(col * .84), 255.), cv2.LINE_8, 3)
        cv2.fillPoly(a, [p(np.r_[c + n * w * .9, c[::-1]])], (*np.minimum(col * 1.14, 250), 255.), cv2.LINE_8, 3)       # one half of the fold catches the light
    for k in (0, 1):
        for x in np.arange(40 + 17 * k, W - 26, 35): leaf(x + r.uniform(-4, 4), k)
    rib = np.array([150, 158, 78.]) if bright[1] > 150 else np.array([104, 116, 48.])
    pts = np.array([[0, H - 15], [W * .5, H - 9], [W - 4, H - 4], [W - 4, H], [0, H]]) * SS; cv2.fillPoly(a, [pts.astype(np.int32)], (*rib, 255.))
    return shrink(a)


def leaflets(a, r, pts, size, ramp):
    """many small oval leaves painted on top of each other, dark ones first; ramp(x, y, k) gives the colour"""
    h, w = a.shape[:2]
    for i, (x, y) in enumerate(pts):
        k = i / len(pts); s = size * r.uniform(.75, 1.25) * SS; ang = r.uniform(0, 360); col = ramp(x, y, k); X, Y = x * SS, y * SS
        for dx in ((0, -w, w) if size > 0 and a.shape[1] == W * SS else (0,)):
            c = (int(X + dx), int(Y)); ax = (int(s), int(s * r.uniform(.45, .7)))
            if -30 * SS < c[0] < w + 30 * SS:
                cv2.ellipse(a, c, ax, ang, 0, 360, (*(col * .82), 255.), -1); cv2.ellipse(a, c, ax, ang, 0, 180, (*np.minimum(col * 1.12, 250), 255.), -1)


DK, MD, LT = np.array([24, 32, 7.]), np.array([96, 111, 22.]), np.array([198, 208, 66.])
def tone(q): q = float(np.clip(q, 0, 1)); return DK + (MD - DK) * min(1, q * 2) + (LT - MD) * max(0, q * 2 - 1)


def clipped(H=256):
    """row 0 = top of the crown in sun, last row = under the crown in shade"""
    r = np.random.default_rng(5); a = np.zeros((H * SS, W * SS, 4), np.float32); a[..., :3] = DK; a[..., 3] = 255; n = 2900
    lump = noise(H, W, (7, 26), 3); pts = np.c_[r.uniform(0, W, n), r.uniform(-4, H + 4, n)]
    def ramp(x, y, k):
        t = np.clip(y / H, 0, 1); lit = .80 - .30 * t - .55 * max(0, t - .60) / .4; u = lump[int(np.clip(y, 0, H - 1)), int(x) % W]
        return tone(lit * (.20 + .85 * k) + (u - .5) * .5 + r.normal(0, .17))
    leaflets(a, r, pts, 7.6, ramp); return shrink(a)


def sprays(H=192):
    """five loose bunches: 0 1 in sun, 2 3 half, 4 in shade"""
    out = np.zeros((H, W, 4), np.float32); out[..., :3] = MD
    for j, lit in enumerate((.86, .78, .60, .54, .27)):
        r = np.random.default_rng(40 + j); a = np.zeros((H * SS, H * SS, 4), np.float32); a[..., :3] = MD; n = 240; an = r.uniform(0, 6.283, n); lob = 1 + .16 * np.sin(an * 3 + j) + .10 * np.sin(an * 7 + 2 * j)
        q = np.sqrt(r.uniform(0, 1, n)) * 78 * lob; o = np.argsort(-q * r.uniform(.6, 1, n)); pts = np.c_[H / 2 + np.cos(an) * q, H / 2 + np.sin(an) * q * .86][o]
        leaflets(a, r, pts, 8.6, lambda x, y, k: tone(lit * (.45 + .55 * k) + .10 * (H / 2 - y) / 90 + r.normal(0, .17))); out[:, j * 204:j * 204 + H] = shrink(a)
    return out


def trunk(H=112):
    """along u: foot (left) to the green neck (right); round the trunk in v, repeats every 96 rows"""
    g = np.tile(fine(96, W, 9, (6, 40), 3), (2, 1))[:H]; big = np.tile(noise(96, W, (3, 9), 21), (2, 1))[:H]; x = np.arange(W); c = flat(H, W, (150, 137, 123))
    c *= (.80 + .30 * g + .20 * (big - .5))[..., None]; r = np.random.default_rng(2); p = 10
    while p < W - 8:                                    # leaf scars: a dark line with a pale lip, closer together near the top
        s = 26 - 14 * p / W; wob = np.tile(noise(96, 1, (3, 1), p), (2, 1))[:H, 0] * 3; d = x[None] - (p + wob[:, None]); c *= (1 - .34 * np.exp(-(d / 1.7) ** 2) + .13 * np.exp(-((d - 4) / 2.2) ** 2))[..., None]; p += int(s * r.uniform(.8, 1.2)) + 2
    foot = np.clip(1 - x / 230, 0, 1)[None, :, None]; c *= 1 - .42 * foot * (.5 + big[..., None]); c[..., 0] *= 1.03
    return c


def picture(path):
    a = np.zeros((1024, 1024, 4), np.float32)
    a[0:176] = feather(1, (70, 88, 20), (142, 158, 46), (212, 222, 112)); a[184:360] = feather(2, (54, 68, 16), (112, 130, 36), (188, 198, 80)); a[632:824] = sprays()
    a[:360] = bleed(a[:360], MD); a[632:828] = bleed(a[632:828], MD)
    c = clipped(); a[368:624] = c; a[360:368] = a[368:369]; a[624:632, :, :3] = a[623:624, :, :3]; a[624:628, :, 3] = 255; a[360:368, :, 3] = 255
    a[832:944, :, :3] = trunk(); a[828:832, :, :3] = a[832:833, :, :3]
    nk = np.tile(fine(64, 512, 31, (4, 3), 4), (2, 1))[:80]; t = np.linspace(0, 1, 512)[None, :, None]; g = flat(80, 512, (186, 190, 62)) * (1 - t) + flat(80, 512, (136, 160, 52)) * t; a[944:1024, :512, :3] = g * (.80 + .36 * nk[..., None])
    st = fine(80, 512, 51, (10, 12), 4)[..., None]; a[944:1024, 512:, :3] = flat(80, 512, (112, 94, 74)) * (.55 + .8 * st); a[828:, :, 3] = 255
    save(path, a)


if __name__ == '__main__': picture(sys.argv[1])
