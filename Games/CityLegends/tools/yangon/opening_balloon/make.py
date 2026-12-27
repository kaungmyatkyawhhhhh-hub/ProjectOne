"""Opening-day advertising balloon on a rope (marks the first delivery), 27 Dec 2026. One balloon, 2 meshes, one 512 sheet.
  python make.py                      paints balloon_color / _normal / _glow.png + balloon_sheet.jpg into imports/sync/opening_balloon
  blender.exe -b --factory-startup -P build.py -- [glb] [views] [day] [night]      builds, checks, exports, renders (see build.py)
Shape: measured on photos of real ad balloons, looked at in the browser and not copied (0808.co.jp red and white balloon with 'grand opening' banner,
balloons.com.sg lit LED balloon, a balloon crew on a roof). The numbers and what each photo gave are on balloon_sheet.jpg, drawn by this file.
Frame: studs, z up, origin on the ground under the balloon. Colour = SurfaceAppearance.ColorMap, glow = EmissiveMask (grey)."""
import os, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); GAME = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
OUT = os.path.join(GAME, 'imports', 'sync', 'opening_balloon'); PIC = os.path.join(GAME, 'build', 'swarm27', 'balloon')
RED, CREAM = (214, 38, 32), (244, 232, 208)
GORES, RMAX, ZTOP, ZEQ, ZLOW, ZHEM = 12, 13., 76.5, 63.2, 48.8, 47.5     # widest at ZEQ; the skirt's hem at ZHEM
ZG, ZBAR, RIB_W, RIB_L, RIB_X = 39.6, 39.2, 2.7, 12., 2.75              # knot of the lines, the pole, the two ribbons
SK_R0, SK_R1, SK_Z = 2.6, 3.15, 50.6                                     # skirt: radius where it leaves the balloon, at the hem, top (hidden inside)

# ---------------------------------------------------------------- shape: s = 0 bottom .. 1 top, by length along the gore
def _r(z):
    t = (z - ZEQ) / (ZTOP - ZEQ) if z > ZEQ else (ZEQ - z) / (ZEQ - ZLOW); t = min(max(t, 0), 1)
    return RMAX * math.sqrt(1 - t * t) if z > ZEQ else RMAX * (.68 * math.sqrt(1 - t * t) + .32 * math.cos(math.pi * t / 2))   # below: a little pear
_a = np.linspace(0, math.pi, 4001); _z = np.where(_a < math.pi / 2, ZEQ - (ZEQ - ZLOW) * np.cos(_a), ZEQ - (ZTOP - ZEQ) * np.cos(_a)); _R = np.array([_r(z) for z in _z])
_S = np.concatenate([[0], np.cumsum(np.hypot(np.diff(_z), np.diff(_R)))]); LEN = _S[-1]; _S = _S / LEN
def ring(s): return np.interp(s, _S, _R), np.interp(s, _S, _z)           # radius, height
def sink(s):                                                             # how deep the seams lie under the middle of the gore
    d = np.interp(s, [0, .06, .16, .28, .42, .55, .8, 1], [0, .25, .72, .95, .72, .5, .36, 0]); return np.minimum(d, ring(s)[0] * .16)
def gore(s, p):                                                          # p = -1 .. 1 across the gore -> radius, height
    R, z = ring(s); return R - sink(s) * np.abs(p) ** 2.1, z + .35 * sink(s) * np.abs(p) ** 2.1 * np.interp(s, [.3, .56], [1, 0])
def patch():                                                             # where the lines pull: just under the point where a straight line from the knot touches
    s = np.linspace(.02, .6, 1200); R, z = ring(s); return float(s[np.argmax(np.arctan2(R, z - ZG))]) - 1.7 / LEN
SP = patch()

# ---------------------------------------------------------------- the sheet (pixels of 512, y down)
UV = dict(red=(12, 6, 164, 506), cream=(188, 6, 340, 506), ribA=(364, 8, 416, 248), ribB=(432, 8, 484, 248), rope=(494, 8, 501, 248), line=(504, 8, 511, 248),
          skirt=(364, 268, 500, 316), bag=(364, 336, 500, 446), pole=(364, 464, 500, 476))
def T(n, a, b): x0, y0, x1, y1 = UV[n]; return ((x0 + a * (x1 - x0)) / 512, 1 - (y1 - b * (y1 - y0)) / 512)      # a right, b up, both 0..1

def paint():
    from PIL import Image
    K = 2; N = 512 * K; rng = np.random.default_rng(27)
    col = np.zeros((N, N, 3)); hx = np.zeros((N, N)); hy = np.zeros((N, N)); glo = np.zeros((N, N))
    def noise(h, w, sy, sx):                                             # smooth random field, about -1..1, cells of sy x sx pixels
        g = rng.normal(size=(max(2, int(h / sy) + 3), max(2, int(w / sx) + 3))); im = Image.fromarray(g.astype('f4')).resize((w, h), Image.BICUBIC); a = np.asarray(im); return a / (a.std() * 2 + 1e-6)
    def cell(n, pad):                                                    # pixel window of a piece with its border, and a, b inside (outside 0..1 on the border)
        x0, y0, x1, y1 = (v * K for v in UV[n]); l, t, r, b = (v * K for v in pad); X0, Y0, X1, Y1 = max(0, x0 - l), max(0, y0 - t), min(N, x1 + r), min(N, y1 + b)
        yy, xx = np.mgrid[Y0:Y1, X0:X1] + .5; return (slice(Y0, Y1), slice(X0, X1)), (xx - x0) / (x1 - x0), (y1 - yy) / (y1 - y0)
    ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
    def put(w, c, k, h, sx, sy, g):                                      # colour, tone, height in studs with studs per pixel, glow
        c = np.broadcast_to(np.asarray(c, float), k.shape + (3,)) if np.ndim(c) == 1 else c
        lo = c * np.where(c[..., 1:2] > 100, [.82, .74, .64], [.80, .62, .60])      # shadows in the cloth's own darker colour, never grey
        col[w] = np.where(k[..., None] < 1, lo + (c - lo) * np.clip((k[..., None] - .5) * 2, 0, 1), np.minimum(255, c * k[..., None]))
        hx[w] = np.gradient(h, axis=1) / np.maximum(sx, .02); hy[w] = -np.gradient(h, axis=0) / sy; glo[w] = np.clip(g, 0, 1)
    # ---- the two gores
    for n, base in (('red', RED), ('cream', CREAM)):
        w, a, b = cell(n, (12, 6, 12, 6)); s = np.clip(b, 0, 1); p = np.clip(a * 2 - 1, -1, 1); R, z = ring(s); W = np.maximum(R * 2 * math.pi / GORES, .05); hgt, wid = a.shape
        d = (1 - np.abs(p)) * W / 2; y = s * LEN; side = np.where(p > 0, 1, 0); near = np.minimum(1, W / 3)
        low = ss(.5, .22, s) * ss(.02, .1, s); slack = .25 + .75 * low; ph = noise(hgt, wid, 60, 1e4); ph2 = noise(hgt, wid, 90, 40)
        pucker = np.where(side, np.sin(2 * math.pi * y / 1.55 + 2.2 * ph + 1.3), np.sin(2 * math.pi * y / 1.75 + 2.4 * ph)) * np.exp(-d / (.5 + .7 * low)) * (.035 + .06 * low) * ss(.0, .14, d)
        drape = np.cos(p * math.pi * 2.6 + .9 * ph2) * .11 * ss(.36, .16, s) * ss(.03, .1, s)
        h = (pucker + drape + .022 * noise(hgt, wid, 70, 44) * slack) * near
        if n == 'red':                                                   # folds that run from the pull point down to the knot
            dx, dy = p * W / 2, y - SP * LEN; r = np.hypot(dx, dy); an = np.arctan2(dx, -dy); h += .07 * np.exp(-((r - 1.4) / 2.3) ** 2) * np.cos(an * 7) * ss(1.7, .6, np.abs(an)) * ss(.9, 1.4, r)
        k = 1 + .022 * noise(hgt, wid, 120, 60) + .008 * noise(hgt, wid, 2, 5) + .03 * (s - .5) + np.clip(h * .9, -.07, .035)
        k -= .15 * np.exp(-(d / .8) ** 2) * near + .05 * (d < .17) * near                       # the seam lies in a soft valley; the tape over it
        k -= .05 * (np.abs(d - .36) < .045) * (np.sin(2 * math.pi * y / .42) > -.2) * near     # stitches
        k -= .10 * np.exp(-((R - SK_R1 - .5) / 1.6) ** 2) * (s < .3)                           # under the skirt's edge
        c = np.ones(k.shape + (3,)) * base; g = np.interp(s, [0, .1, .2, .34, .46, .6, .8, 1], [.46, .66, .90, 1., .84, .50, .24, .12])
        g = g * (.66 + .34 * ss(0, 1.5, d / near.clip(.2))) * (1 - .38 * (d < .17)) * (1 + .5 * np.clip(h, -.12, .08)) * (1.0 if n == 'red' else .93)
        hub = (R < SK_R1 + .75) & (s < .5); cap = (R < 2.3) & (s > .5)
        for m, edge in ((hub, SK_R1 + .75 - R), (cap, 2.3 - R)): c[m] = RED; k = np.where(m & (edge < .22), k * .93, k); g = np.where(m, g * .7, g)      # double cloth round the skirt and on the crown
        if n == 'red':
            m = r < .95; c[m] = CREAM; k = np.where(m, 1 - .10 * ss(.72, .95, r) - .06 * (np.abs(r - .74) < .05), np.where(r < 1.5, k - .10 * ss(1.5, .95, r), k)); m2 = r < .27; c[m2] = (120, 116, 110); k = np.where(m2, 1., k)
            h = h + .06 * ss(1.0, .86, r) + .05 * ss(.3, .2, r); g = np.where(m, g * .62, g); g = np.where(m2, .05, g)
        put(w, c, k, h, W / (152 * K), LEN / (500 * K), g)
    # ---- ribbons: a border in the other colour, cross ripples
    for n, c0, c1 in (('ribA', RED, CREAM), ('ribB', CREAM, RED)):
        w, a, b = cell(n, (12 if n == 'ribA' else 8, 8, 8, 8)); e = np.minimum(a, 1 - a) * RIB_W; y = b * RIB_L; hgt, wid = a.shape
        h = .035 * np.sin(2 * math.pi * y / 2.3 + 1.6 * noise(hgt, wid, 80, 60)) + .02 * noise(hgt, wid, 50, 30); k = .985 + h * 1.2 + .007 * noise(hgt, wid, 2, 4) - .05 * (np.abs(e - .47) < .05) - .10 * ss(RIB_L - 1.4, RIB_L, y)
        c = np.where((e < .42)[..., None], c1, c0) * 1.; put(w, c, k, h, RIB_W / (52 * K), RIB_L / (240 * K), (.10 + .34 * ss(.25, 1., b)) * (1 if n == 'ribA' else .8))
    # ---- rope and lines: three twisted strands; pole; skirt; sandbag
    for n, g in (('rope', .07), ('line', .34)):
        w, a, b = cell(n, (2, 8, 3, 8)); t = np.sin(2 * math.pi * (b * 40 + a * 1.)); put(w, (214, 203, 178), .93 + .10 * t, .02 * t, np.full(a.shape, .15), .05, np.full(a.shape, g))
    w, a, b = cell('pole', (10, 6, 10, 6)); put(w, (188, 164, 128), 1 + .05 * noise(*a.shape, 3, 60), a * 0, np.full(a.shape, .05), .05, .22 + a * 0)
    w, a, b = cell('skirt', (12, 9, 12, 8)); f = np.cos(2 * math.pi * a * 3 * 2); y = np.clip(b, 0, 1) * (SK_Z - ZHEM); c = np.where((y < .42)[..., None], CREAM, RED) * 1.
    put(w, c, .95 + .06 * f - .04 * (np.abs(y - .5) < .05), .06 * f, np.full(a.shape, .05), .05, .25 + .35 * ss(0, 1, b))
    w, a, b = cell('bag', (12, 8, 12, 9)); hgt, wid = a.shape; n1, n2 = noise(hgt, wid, 26, 40), noise(hgt, wid, 9, 9); weave = np.sin(np.arange(wid) * 2.1)[None] * np.sin(np.arange(hgt) * 2.1)[:, None]
    k = 1 + .06 * n1 + .03 * n2 + .035 * weave - .30 * ss(.30, .0, b) - .30 * np.exp(-((b - .755) / .02) ** 2) - .22 * np.exp(-((b - .845) / .02) ** 2) + .07 * np.sin(a * 2 * math.pi * 6) * ss(.42, .72, b) - .10 * (np.abs(np.mod(a * 2 + .25, 1) - .5) < .008) * (b < .72)
    tie = np.abs(b - .80) < .04; k = np.where(tie, .92 + .10 * np.sin(2 * math.pi * (a * 22 + b * 12)), k); put(w, np.where(tie[..., None], (206, 192, 160), (178, 156, 118)) * 1., k, .05 * n1 + .08 * np.sin(a * 2 * math.pi * 6) * ss(.4, .72, b), np.full(a.shape, .035), .035, a * 0)
    # ---- save
    rs = lambda a, m: Image.fromarray(np.clip(a, 0, 255).astype('u1'), m).resize((512, 512), Image.LANCZOS); os.makedirs(OUT, exist_ok=True); os.makedirs(PIC, exist_ok=True)
    empty = glo.sum(1) * 0; blank = col.sum(2) == 0; col[blank] = (200, 60, 50)
    rs(col, 'RGB').save(f'{OUT}/balloon_color.png', optimize=True); rs(glo * 255, 'L').save(f'{OUT}/balloon_glow.png', optimize=True)
    nx, ny = np.clip(-hx, -.9, .9), np.clip(-hy, -.9, .9); L = np.sqrt(nx * nx + ny * ny + 1); rs(np.dstack([nx / L, ny / L, 1 / L]) * 127.5 + 127.5, 'RGB').save(f'{OUT}/balloon_normal.png', optimize=True)      # green up, as Roblox and glTF want

def sheet():
    """Design sheet: the outline and every part, drawn from the numbers above, with the photo ratios they come from."""
    from PIL import Image, ImageDraw, ImageFont
    im = Image.new('RGB', (1600, 1080), (238, 238, 236)); d = ImageDraw.Draw(im); f, fb = ImageFont.truetype('arial.ttf', 19), ImageFont.truetype('arialbd.ttf', 22); ink = (40, 42, 48)
    q = 12.6; X = lambda x: 260 + x * q; Y = lambda z: 1040 - z * q; s = np.linspace(0, 1, 160)
    def body(cx, sc, cy0, rot=0.):
        r, z = ring(s); r = gore(s, np.zeros(160))[0]; edge = list(zip(cx + r * sc, cy0 - z * sc)) + list(zip(cx - r[::-1] * sc, cy0 - z[::-1] * sc)); d.polygon(edge, fill=CREAM)
        for i in range(GORES):
            t0 = math.radians(30 * i + rot)
            if math.sin(t0) > -.3: continue
            L = [], []
            for e, p in ((0, -1), (1, 1)):
                r, z = gore(s, np.full(160, p)); t = t0 + p * math.pi / GORES; L[e].extend(zip(cx + r * math.cos(t) * sc, cy0 - z * sc))
            d.polygon(L[0] + L[1][::-1], fill=RED if i % 2 else CREAM)
            for l in L: d.line(l, fill=(150, 60, 50), width=1)
        d.line(edge + edge[:1], fill=ink, width=2)
    d.text((40, 18), 'A  Front, assembled (1 stud = 0.28 m)', font=fb, fill=ink)
    d.line([X(-19), Y(0), X(19), Y(0)], fill=(120, 120, 120), width=2)
    rp, zp = ring(SP)
    body(X(0), q, Y(0)); d.line([X(0), Y(0), X(0), Y(ZLOW)], fill=(150, 130, 90), width=4)
    d.polygon([(X(a), Y(z)) for a, z in ((-SK_R0, 49.6), (SK_R0, 49.6), (SK_R1, ZHEM), (-SK_R1, ZHEM))], fill=RED, outline=ink)
    for t in range(6): x = rp * math.cos(math.radians(30 + 60 * t)); d.line([X(x), Y(zp), X(0), Y(ZG)], fill=ink, width=2); d.ellipse([X(x) - 9, Y(zp) - 9, X(x) + 9, Y(zp) + 9], fill=CREAM, outline=ink)
    d.line([X(-4.2), Y(ZBAR), X(4.2), Y(ZBAR)], fill=(120, 90, 50), width=4)
    for k, c, e in ((-1, RED, CREAM), (1, CREAM, RED)):
        x = k * RIB_X; d.polygon([(X(a), Y(z)) for a, z in ((x - RIB_W / 2, ZBAR), (x + RIB_W / 2, ZBAR), (x + RIB_W / 2, ZBAR - RIB_L), (x, ZBAR - RIB_L + 1.6), (x - RIB_W / 2, ZBAR - RIB_L))], fill=c, outline=ink)
    d.ellipse([X(-1.5), Y(1.5), X(1.5), Y(-.2)], fill=(178, 156, 118), outline=ink)
    for z, t in ((ZTOP, 'top 76.5'), (ZEQ, 'widest 63.2, 26 wide'), (ZHEM, 'hem 47.5'), (ZG, 'knot 39.6'), (ZBAR - RIB_L, 'ribbon end 27.2')): d.line([X(14), Y(z), X(18), Y(z)], fill=ink); d.text((X(18.4), Y(z) - 11), t, font=f, fill=ink)
    x0 = 700; d.text((x0, 18), 'B  Parts, pulled apart along the rope', font=fb, fill=ink); sc = 7.
    body(x0 + 110, sc, 60 + ZTOP * sc)
    d.text((x0 + 225, 130), '1 Balloon: 12 gores, red / cream,\n   seams sunk 0.36 (top) to 0.95 (low)', font=f, fill=ink); yy = 290
    d.polygon([(x0 + 85, yy), (x0 + 135, yy), (x0 + 141, yy + 26), (x0 + 79, yy + 26)], fill=RED, outline=ink); d.text((x0 + 225, yy), '2 Skirt: red, cream hem, 6 soft waves', font=f, fill=ink); yy += 60
    for t in range(6): d.line([x0 + 110 + 80 * math.cos(math.radians(30 + 60 * t)), yy, x0 + 110, yy + 80], fill=ink, width=2)
    d.text((x0 + 225, yy + 20), '3 Six lines from cream load patches\n   to one knot', font=f, fill=ink); yy += 110
    d.line([x0 + 80, yy, x0 + 140, yy], fill=(120, 90, 50), width=5); d.text((x0 + 225, yy - 10), '4 Pole 8.4 long', font=f, fill=ink); yy += 24
    for k, c in ((0, RED), (1, CREAM)): d.polygon([(x0 + 70 + 50 * k, yy), (x0 + 100 + 50 * k, yy), (x0 + 100 + 50 * k, yy + 130), (x0 + 85 + 50 * k, yy + 112), (x0 + 70 + 50 * k, yy + 130)], fill=c, outline=ink)
    d.text((x0 + 225, yy + 40), '5 Two ribbons 2.7 x 12, twisting\n   opposite ways. No text.', font=f, fill=ink); yy += 160
    d.line([x0 + 110, yy, x0 + 110, yy + 80], fill=(150, 130, 90), width=5); d.text((x0 + 225, yy + 25), '6 Rope 0.35, straight', font=f, fill=ink); yy += 100
    d.ellipse([x0 + 85, yy, x0 + 135, yy + 34], fill=(178, 156, 118), outline=ink); d.text((x0 + 225, yy + 4), '7 Sandbag 3 x 2 x 3, tied neck', font=f, fill=ink)
    d.text((1230, 18), 'C  One gore, flat', font=fb, fill=ink); R, z = ring(s); w = R * math.pi / GORES
    for k, c in ((0, RED), (1, CREAM)): cx = 1300 + 130 * k; d.polygon([(cx + a * 14, 560 - t * 500) for a, t in zip(w, s)] + [(cx - a * 14, 560 - t * 500) for a, t in zip(w[::-1], s[::-1])], fill=c, outline=ink)
    d.ellipse([1287, 560 - SP * 500 - 9, 1313, 560 - SP * 500 + 9], fill=CREAM, outline=ink)
    D = 2 * RMAX; T_ = [('What the photos showed (share of the width D)', 'photo', 'ours'), ('height of the balloon', '1.01 - 1.08', f'{(ZTOP - ZLOW) / D:.2f}'), ('knot under the balloon', '0.22 - 0.57', f'{(ZLOW - ZG) / D:.2f}'), ('lines leave as a tangent, from a ring of patches', 'yes, 6 - 8', 'yes, 6'), ('banner under the knot on a pole, width', '0.40', f'{2 * RIB_W / D:.2f} (two)'), ('banner length', '2.2', f'{RIB_L / D:.2f} (short, asked)'), ('lit: even white, seams darker, lines catch light', 'yes', 'yes')]
    d.text((700, 800), 'D  Proportions', font=fb, fill=ink)
    for i, r in enumerate(T_):
        for x, t in zip((700, 1170, 1340), r): d.text((x, 838 + 30 * i), t, font=f, fill=ink if i else (110, 50, 40))
    for i, (c, t) in enumerate(((RED, 'red 214,38,32 (the umbrella)'), (CREAM, 'cream 244,232,208'))): d.rectangle([1230, 610 + 50 * i, 1270, 645 + 50 * i], fill=c, outline=ink); d.text((1282, 616 + 50 * i), t, font=f, fill=ink)
    im.save(f'{OUT}/balloon_sheet.jpg', quality=90)

if __name__ == '__main__':
    paint(); sheet(); print('gore length', round(LEN, 1), 'patch at s', round(SP, 3), 'r,z', [round(float(v), 2) for v in ring(SP)])
