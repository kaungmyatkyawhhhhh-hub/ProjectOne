"""paint.py: the pictures of the plate, all drawn here (numpy, fixed seed): plate_color.png (see-through = the part's own colour shows:
black or red), plate_normal.png (OpenGL), plate_rough.png, plate_names.png (third line).   python paint.py <folder>"""
import math, sys
import cv2, numpy as np
from scipy import ndimage as nd
import glyphs
from layout import *
S = 3                                              # drawn three times as big, then shrunk
rng = np.random.default_rng(27)


def noise(h, w, size, seed):
    """soft noise, -1..1, 'size' pixels from hill to hill"""
    r = np.random.default_rng(seed); g = r.standard_normal((max(2, int(h / size) + 3), max(2, int(w / size) + 3))).astype(np.float32)
    n = cv2.resize(g, (int(g.shape[1] * size) + 1, int(g.shape[0] * size) + 1), interpolation=cv2.INTER_CUBIC)[:h, :w]
    return n / (np.abs(n).max() + 1e-6)


def shape_mask(polys, w, h, k, ox, oy):
    """shapely shapes (mm) -> soft mask 0..1; ox, oy = the pixel of 0,0"""
    m = np.zeros((h * S, w * S), np.uint8)
    for g in polys:
        f = lambda r: np.round(np.array([((ox + x * k) * S, (oy - y * k) * S) for x, y in r.coords]) * 16).astype(np.int32)
        cv2.fillPoly(m, [f(g.exterior)] + [f(i) for i in g.interiors], 255, cv2.LINE_AA, 4)
    return cv2.resize(m, (w, h), interpolation=cv2.INTER_AREA).astype(np.float32) / 255


def emboss(mask, k, high, soft):
    """a mask -> heights in mm, with the soft slope of a press"""
    d = nd.distance_transform_edt(mask < .5) / k
    u = np.clip(1 - d / soft, 0, 1); return gauss(high * u * u * (3 - 2 * u), .35 * k)


def gauss(a, s): return nd.gaussian_filter(a.astype(np.float32), s)


class Pic:
    def __init__(s, w, h):
        s.rgb = np.zeros((h, w, 3), np.float32) + np.array([46, 45, 43], np.float32); s.a = np.zeros((h, w), np.float32); s.h = np.zeros((h, w), np.float32); s.r = np.zeros((h, w), np.float32) + .3
    def lay(s, col, a, at=None):
        """paint over what is there (premultiplied 'over')"""
        y, x = at or (slice(None), slice(None)); a = np.clip(a, 0, 1); A, C = s.a[y, x], s.rgb[y, x]; out = a + A * (1 - a)
        c = np.asarray(col, np.float32); c = np.broadcast_to(c, C.shape)
        s.rgb[y, x] = np.where(out[..., None] > 1e-3, (c * a[..., None] + C * (A * (1 - a))[..., None]) / np.maximum(out, 1e-3)[..., None], C); s.a[y, x] = out


def light(h, k):
    """light from above on a height map: >0 lit, <0 in shade"""
    gy, gx = np.gradient(gauss(h, .5), 1 / k); return np.clip(gy * 1.0 + gx * .25, -1, 1)


def rtad(w, h, k):
    """the faint grey RTAD marks all over real white sheeting"""
    out = np.zeros((h, w), np.float32); ang, step, rows = math.radians(58), 27., 14.
    from shapely import affinity
    word = [affinity.translate(glyphs.poly(c, 2.1, 3.1, .5, soft=.05), (i - 1.5) * 2.9, 0) for i, c in enumerate('RTAD')]
    all_ = []
    for j in range(-40, 41):
        for i in range(-20, 21):
            u, v = i * step + (j % 2) * step / 2, j * rows; x, y = u * math.cos(ang) - v * math.sin(ang), u * math.sin(ang) + v * math.cos(ang)
            if -4 < x < w / k + 4 and -h / k - 4 < y < 4: all_ += [affinity.translate(affinity.rotate(g, 58, origin=(0, 0)), x, y) for g in word]
    return shape_mask(all_, w, h, k, 0, 0)


def scratches(w, h, n, seed, lo, hi):
    r = np.random.default_rng(seed); m = np.zeros((h * 2, w * 2), np.uint8)
    for _ in range(n):
        x, y, a, L = r.uniform(0, w * 2), r.uniform(0, h * 2), r.normal(0, .5), r.uniform(lo, hi) * 2; b = r.normal(0, .06)
        P = [(x + math.cos(a + b * t) * L * t, y + math.sin(a + b * t) * L * t) for t in np.linspace(0, 1, 8)]
        cv2.polylines(m, [np.round(np.array(P) * 16).astype(np.int32)], False, int(r.uniform(60, 200)), 1, cv2.LINE_AA, 4)
    return cv2.resize(m, (w, h), interpolation=cv2.INTER_AREA).astype(np.float32) / 255


def specks(w, h, n, seed, big):
    r = np.random.default_rng(seed); m = np.zeros((h * S, w * S), np.uint8)
    for _ in range(n): cv2.circle(m, (int(r.uniform(0, w * S)), int(r.uniform(0, h * S))), max(1, int(abs(r.normal(0, big)) * S)), int(r.uniform(80, 255)), -1, cv2.LINE_AA)
    return cv2.resize(m, (w, h), interpolation=cv2.INTER_AREA).astype(np.float32) / 255


DUST = (134, 122, 104)


def seal_mask(kind, d, w, h, k, ox, oy):
    """left: a steering wheel; right: a wheel with five round windows"""
    from shapely.geometry import Point, LineString
    from shapely.ops import unary_union
    r = d / 2; ring = Point(0, 0).buffer(r, 32).difference(Point(0, 0).buffer(r - 1.7, 32)); parts = [ring]
    P = lambda a, q: (r * q * math.cos(math.radians(a)), r * q * math.sin(math.radians(a))); bar = lambda a, q0, b: LineString([P(a, q0), P(a, .92)]).buffer(b, cap_style='flat')
    if kind == 0: parts += [Point(0, r * .06).buffer(r * .25, 16)] + [bar(a, .0, r * .17) for a in (206, 334)]
    else:                                                                        # (the letters stand in its windows)
        from shapely import affinity
        parts += [Point(0, 0).buffer(r * .30, 16).difference(Point(0, 0).buffer(r * .15, 12)), Point(0, 0).buffer(r * .07, 8)] + [bar(a, .27, .75) for a in (2, 62, 118, 178, 270)]
        parts += [affinity.translate(affinity.rotate(glyphs.poly(c, 2.9, 3.7, .8, soft=.08), a, origin=(0, 0)), *P(q, .585)) for c, q, a in (('R', 148, 40), ('T', 90, 0), ('A', 32, -40), ('H', 226, 0), ('Q', 314, 0))]
    return shape_mask([g for g in getattr(unary_union(parts), 'geoms', [unary_union(parts)])], w, h, k, ox, oy)


def field(p):
    from shapely.geometry import LineString, box
    w, h = N, int(round(H * K)); cx, cy = W / 2 * K, H / 2 * K; at = (slice(0, h), slice(0, w))
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32); X, Y = (xx - cx) / K, (cy - yy) / K
    edge = np.minimum(W / 2 - np.abs(X), H / 2 - np.abs(Y))                      # mm inside the sheet's edge
    big, mid, fine = noise(h, w, 150, 1), noise(h, w, 34, 2), noise(h, w, 7, 3)
    ht = .22 * big + .030 * mid + .0040 * noise(h, w, 6.5, 4) + .0016 * noise(h, w, 3., 14)                     # the sheet is never quite flat; paint like fine orange peel
    # the seals: pressed, in the colour of the sheet
    for i, (x, y, d) in enumerate(SEALS):
        m = seal_mask(i, d, w, h, K, cx + x * K, cy - y * K); e = emboss(m, K, .8, 1.0); ht += e; l = light(e, K)
        p.lay((232, 234, 238), np.clip(l, 0, 1) * .30, at); p.lay((0, 0, 0), np.clip(-l, 0, 1) * .55, at); p.lay(DUST, m * .05 * (1 + mid), at)
    # dust: along the lower edge, in the crease along the band, thin film with clouds
    inner = np.clip(1 - (edge - BAND[2]) / 5., 0, 1) * (edge > BAND[2] - 2)
    low = np.clip(1 - (Y + H / 2 - 10) / 26., 0, 1) ** 1.6
    film = np.clip(.030 + .030 * mid + .022 * fine, 0, 1) + low * (.13 + .09 * mid + .05 * fine) + inner * (.07 + .05 * mid)
    p.lay((0, 0, 0), np.clip(1 - (edge - BAND[2]) / 2.2, 0, 1) * (edge > BAND[2] - 2) * .35, at)
    p.lay(DUST, np.clip(film, 0, .4), at); p.r[at] = .17 + .035 * mid + np.clip(film, 0, .4) * 1.1
    sp = specks(w, h, 420, 5, .55); p.lay((150, 140, 124), sp * .42, at); p.r[at] += sp * .3
    sc = scratches(w, h, 26, 6, 14, 85); p.lay((176, 178, 182), sc * .20, at); p.r[at] += sc * .18
    # water has run down from the two bolts
    for (x, y), n in zip(BOLTS, (7, 8)):
        run = np.exp(-((X - x + 1.4 * noise(h, w, 60, n)) / 3.4) ** 2) * np.clip((y - 6 - Y) / 5, 0, 1) * np.clip((Y + 24) / 60, 0, 1); p.lay((112, 84, 58), run * (.10 + .05 * fine), at)
        ring = np.hypot(X - x, Y - y); p.lay((0, 0, 0), np.clip(1 - (ring - 6.) / 5., 0, 1) * .22, at)
    # the screw slots: a hole with the bare cut edge of the aluminium
    for x, y in SLOTS:
        g = LineString([(x - (SLOT[0] - SLOT[1]) / 2, y), (x + (SLOT[0] - SLOT[1]) / 2, y)]).buffer(SLOT[1] / 2, 16); f = lambda q: shape_mask([q], w, h, K, cx, cy)
        p.lay((150, 151, 152), f(g.buffer(.25)) * (.10 + .45 * (Y < y)), at); hole = f(g.buffer(-.25)); p.lay((13, 13, 14), hole, at); p.lay((104, 101, 96), hole * np.clip((y + .6 - Y) / 2.4, 0, 1) * .75, at); p.r[at] = p.r[at] * (1 - hole) + .8 * hole
    # the small square with the code
    x, y, q = QR; g = shape_mask([box(x - q / 2, y - q / 2, x + q / 2, y + q / 2)], w, h, K, cx + 0, cy); c = 21; bits = np.random.default_rng(9).integers(0, 2, (c, c)).astype(np.float32)
    for a, b in ((0, 0), (0, c - 7), (c - 7, 0)): bits[a:a + 7, b:b + 7] = 1; bits[a + 1:a + 6, b + 1:b + 6] = 0; bits[a + 2:a + 5, b + 2:b + 5] = 1
    u = np.clip(((X - x) / (q - 2) + .5) * c, 0, c - .01).astype(int); v = np.clip((.5 - (Y - y) / (q - 2)) * c, 0, c - .01).astype(int); inq = (np.abs(X - x) < q / 2 - 1) & (np.abs(Y - y) < q / 2 - 1)
    code = bits[v, u] * inq; col = np.stack([172 - 40 * code, 170 - 40 * code, 174 - 39 * code], -1); p.lay(col, g, at); p.r[at] = p.r[at] * (1 - g) + .5 * g
    # the white band (only its flat top is taken from here, so the paint may run over a little)
    b = np.clip((edge - BAND[0] + 1.1) * 3, 0, 1) * np.clip((BAND[1] + 1.1 - edge) * 3, 0, 1); white(p, at, b, X, Y, 11, low)
    p.h[at] = ht


def white(p, at, mask, X, Y, seed, low=None):
    h, w = mask.shape; mid, fine = noise(h, w, 42, seed), noise(h, w, 9, seed + 1)
    p.lay((212, 213, 209), mask, at); p.lay((112, 116, 122), rtad(w, h, K) * mask * .13, at)
    p.lay(DUST, mask * np.clip(.045 + .05 * mid + .03 * fine + (0 if low is None else low * (.16 + .10 * mid)), 0, .5), at)
    sp = specks(w, h, int(w * h / 1500), seed + 2, .45); p.lay((92, 84, 74), sp * mask * .5, at); sc = scratches(w, h, 24, seed + 3, 8, 50); p.lay((150, 150, 148), sc * mask * .22, at)
    p.r[at] = p.r[at] * (1 - mask) + mask * (.34 + .05 * mid + sp * .2)


def bolts(p):
    n = BOLT_PX; k = n / BOLT_MM; yy, xx = np.mgrid[0:n, 0:n].astype(np.float32); x, y = (xx - n / 2) / k, (n / 2 - yy) / k; r = np.hypot(x, y); a = np.arctan2(y, x)
    for i, (px, py) in enumerate(BOLT):
        at = (slice(py, py + n), slice(px, px + n)); g = noise(n, n, 26, 20 + i); f = noise(n, n, 5, 30 + i); turned = .5 + .5 * np.sin(r * 9.)
        base = 148 + 10 * g + 6 * f + 9 * turned; ht = np.zeros((n, n), np.float32)
        head = (5.8, 9.4, 4.8)[i]
        col = np.stack([base, base * 1.0, base * .995], -1)
        if i in (0, 2):                                                          # a cross screw, turned a little
            t = .42 if i == 0 else 1.0; u, v = x * math.cos(t) + y * math.sin(t), -x * math.sin(t) + y * math.cos(t); s = head * .52; q = head * .13
            cross = np.clip((np.maximum(np.minimum(s - np.abs(u), q - np.abs(v)), np.minimum(s - np.abs(v), q - np.abs(u)))) * 5 + .5, 0, 1); cross = gauss(cross, .8)
            col *= (1 - .78 * cross)[..., None]; ht -= cross * .7
        else:                                                                    # a flat cap with a turned ring
            groove = np.exp(-((r - 6.6) / .45) ** 2); col *= (1 - .45 * groove)[..., None]; ht -= groove * .25
        crease = np.exp(-((r - head) / .7) ** 2) * (r > head - .35); col *= (1 - .55 * crease)[..., None]
        dirt = np.clip(.10 + .22 * g + .12 * f + np.clip((r - head) / 5, 0, 1) * .18, 0, 1) * (1.0, .6, 2.4)[i]
        rust = np.array([(118, 92, 66), (128, 118, 102), (92, 58, 38)][i], np.float32); d = np.clip(dirt, 0, .85)[..., None]; col = col * (1 - d) + rust * d
        p.rgb[at] = col; p.a[at] = 1; p.h[at] = ht; p.r[at] = np.clip(.36 + .10 * g + dirt * .4, .2, .9)


def names():
    from shapely import affinity
    w, h = 1024, 512; p = Pic(w, h); p.rgb[:] = (200, 200, 198); cw, ch = CELL; k = CELL_K; G = []
    for i, c in enumerate(CHARS):
        x, y = i % 12 * cw + cw / 2, i // 12 * ch + ch / 2; G.append(affinity.translate(glyphs.poly(c, *((7.4,) if c in '()' else (10.,)), 20., glyphs.NAME[2]), x / k, -y / k))
    m = shape_mask(G, w, h, k, 0, 0); e = emboss(m, k, 1.0, 1.7); l = light(e, k); out = np.clip(1 - m * 1.6, 0, 1); d = nd.distance_transform_edt(m < .5) / k
    p.lay((0, 0, 0), np.clip(1 - d / 2.0, 0, 1) * .30, None); p.lay((0, 0, 0), np.clip(-l, 0, 1) * .75 * out, None); p.lay((214, 218, 224), np.clip(l, 0, 1) ** 1.5 * .55 * out, None)
    yy = np.mgrid[0:h, 0:w][0]; t = (214 - 14 * noise(h, w, 40, 50) - 7 * noise(h, w, 8, 51)); p.lay(np.stack([t, t, t * .98], -1), m, None)
    sp = specks(w, h, 260, 52, .7); p.lay((110, 100, 88), sp * m * .5, None)
    return p


def save(p, path, alpha=True):
    a = np.clip(p.a, 0, 1); im = np.dstack([np.clip(p.rgb[..., ::-1], 0, 255), a * 255]) if alpha else np.clip(p.rgb[..., ::-1], 0, 255); cv2.imwrite(path, np.round(im).astype(np.uint8))


def main(out):
    p = Pic(N, N); field(p)
    x, y, w, h = WHITE; at = (slice(y, y + h), slice(x, x + w)); white(p, at, np.ones((h, w), np.float32), None, None, 60); p.h[at] = .0016 * noise(h, w, 2.6, 64) + .05 * noise(h, w, 60, 65)
    bolts(p)
    # RTA under the dash: pressed in the sheet's colour, the white long gone except for traces
    from shapely import affinity
    x, y, w, h = RTAP; at = (slice(y, y + h), slice(x, x + w)); k = w / RTA[2]; T = [affinity.translate(glyphs.poly(c, 3.9, 6.0, 1.05, soft=.12), (i - 1) * 5.2, 0) for i, c in enumerate('RTA')]
    fx, fy, fw, fh = (RTA[0] - RTA[2] / 2 + W / 2) * K, (H / 2 - RTA[1] - RTA[3] / 2) * K, RTA[2] * K, RTA[3] * K                      # first the sheet itself as it is at that place, or the patch shows
    cut = lambda a: cv2.warpAffine(a, np.float32([[fw / w, 0, fx + fw / w / 2 - .5], [0, fh / h, fy + fh / h / 2 - .5]]), (w, h), flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP)
    p.rgb[at], p.a[at], p.r[at] = cut(p.rgb), cut(p.a), cut(p.r); ground = cut(p.h)
    m = shape_mask(T, w, h, k, w / 2, h / 2); e = emboss(m, k, .7, 1.0); l = light(e, k); p.lay((0, 0, 0), np.clip(-l, 0, 1) * .6, at); p.lay((226, 228, 230), np.clip(l, 0, 1) * .35, at)
    p.lay((188, 188, 184), m * np.clip(.20 + .45 * noise(h, w, 13, 70), 0, .6), at); p.h[at] = (ground + e) * k / K          # (this patch has its own scale)
    # the slopes: a soft dark crease, some dust near the foot, a hint of worn paint under the white's edge
    x, y, w, h = RAMP; at = (slice(y, y + h), slice(x, x + w)); v = 1 - np.linspace(0, 1, h)[:, None] * np.ones((1, w)); mid, fine = noise(h, w, 30, 80), noise(h, w, 6, 81)
    p.lay((0, 0, 0), .40 * np.exp(-((v - .38) / .22) ** 2), at); p.lay(DUST, np.clip(.05 + .06 * mid + .04 * fine, 0, 1) * (1 - v) ** .5, at); p.lay((176, 176, 172), np.clip(v - .86, 0, 1) * 7 * np.clip(.10 + .5 * mid + .3 * fine, 0, .6), at); p.r[at] = .18 + .04 * mid
    x, y, w, h = DARK; at = (slice(y, y + h), slice(x, x + w)); p.lay((22, 22, 23), np.ones((h, w), np.float32), at); p.r[at] = .7
    save(p, out + '/plate_color.png')
    gy, gx = np.gradient(p.h, 1 / K); n = np.dstack([-gx, gy, np.ones_like(gx)]); 
    for (px, py) in BOLT: s = (slice(py, py + BOLT_PX), slice(px, px + BOLT_PX)); n[s][..., :2] *= (BOLT_PX / BOLT_MM) / K
    for y0 in (WHITE[1] - 4, RAMP[1] - 4, DARK[1] - 4): n[y0 - 4:y0 + 5] = (0, 0, 1)
    n[RAMP[1] - 4:] = (0, 0, 1)
    # the slope's round shoulder and hollow foot: how far the real curve leans, less what the mesh leans already
    x, y, w, h = RAMP; v = 1 - (np.arange(h) - 2) / (h - 4); have = np.arcsin(LEAN[0]) + (np.arcsin(LEAN[1]) - np.arcsin(LEAN[0])) * np.clip(v, 0, 1); u = np.clip(v, 0, 1)
    want = np.arctan(1.5 * EMBOSS / SLOPE * 4 * u ** 1.15 * (1 - u ** 1.15)) + .10 * u; t = want - have; n[y:y + h, :, 1] = -np.sin(t)[:, None]; n[y:y + h, :, 2] = np.cos(t)[:, None]
    n /= np.linalg.norm(n, axis=2, keepdims=True); cv2.imwrite(out + '/plate_normal.png', np.round((n[..., ::-1] * .5 + .5) * 255).astype(np.uint8))
    cv2.imwrite(out + '/plate_rough.png', cv2.resize(np.round(np.clip(p.r, .12, .95) * 255).astype(np.uint8), (N // 2, N // 2), interpolation=cv2.INTER_AREA))
    save(names(), out + '/plate_names.png')


if __name__ == '__main__': main(sys.argv[1])
