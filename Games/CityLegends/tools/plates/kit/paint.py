"""paint.py: the pictures of the plate, all drawn here (numpy, fixed seed), version 5: three sets plate5_color1..3.png (see-through = the
part's own colour shows: black or red), plate5_normal1..3.png (OpenGL), plate5_rough1..3.png, and plate_names.png (third line).
Letters, band, seals, slots and screws are heights in mm first; light, shade and the normal picture come from those heights.
    python paint.py <folder>"""
import math, sys
import cv2, numpy as np, shapely
from scipy import ndimage as nd
from shapely import affinity
from shapely.geometry import LineString, Point, box
from shapely.ops import unary_union
import glyphs
from layout import *
Q = 3                                              # drawn three times as big, then shrunk
KQ = K * Q
DUST = (134, 122, 104)
FILM, ROUGH = .035, .21                            # the thin dust and the gloss of plain paint: the same at every seam, so no seam shows
smooth = lambda u: (lambda q: q * q * (3 - 2 * q))(np.clip(u, 0, 1))


def noise(h, w, size, seed):
    """soft noise, -1..1, 'size' pixels from hill to hill"""
    r = np.random.default_rng(seed); g = r.standard_normal((max(2, int(h / size) + 3), max(2, int(w / size) + 3))).astype(np.float32)
    n = cv2.resize(g, (int(g.shape[1] * size) + 1, int(g.shape[0] * size) + 1), interpolation=cv2.INTER_CUBIC)[:h, :w]
    return n / (np.abs(n).max() + 1e-6)


def shape_mask(polys, w, h, k, ox, oy, ss=3):
    """shapely shapes (mm) -> soft mask 0..1; ox, oy = the pixel of 0,0"""
    m = np.zeros((h * ss, w * ss), np.uint8)
    for g in polys:
        f = lambda r: np.round((np.array([((ox + x * k) * ss, (oy - y * k) * ss) for x, y in r.coords]) - .5) * 16).astype(np.int32)
        cv2.fillPoly(m, [f(g.exterior)] + [f(i) for i in g.interiors], 255, cv2.LINE_AA, 4)
    return (cv2.resize(m, (w, h), interpolation=cv2.INTER_AREA) if ss > 1 else m).astype(np.float32) / 255


def gauss(a, s): return nd.gaussian_filter(a.astype(np.float32), s)


def away(p, mask, shape, reach):
    """mm from a shape's edge, 0 inside it: measured to the shape itself; counted from pixel to pixel the round slopes got ribs"""
    d = nd.distance_transform_edt(mask < .5) / p.k; near = (d < reach + .3) & (mask < 1); d[mask >= 1] = 0; d[near] = shapely.distance(shape.simplify(.006), shapely.points(p.X[near], p.Y[near])); return d.astype(np.float32)


def emboss(mask, k, high, soft):
    """a mask -> heights in mm, with the soft slope of a press"""
    return gauss(high * smooth(1 - nd.distance_transform_edt(mask < .5) / k / soft), .2 * k)


class Pic:
    """a canvas: middle of it at (cx, cy) mm; X, Y = mm of every pixel"""
    def __init__(s, w, h, k=KQ, cx=0., cy=0.):
        s.w, s.hh, s.k = w, h, k; s.ox, s.oy = w / 2 - cx * k, h / 2 + cy * k
        s.rgb = np.zeros((h, w, 3), np.float32) + np.array([46, 45, 43], np.float32); s.a = np.zeros((h, w), np.float32); s.h = np.zeros((h, w), np.float32); s.r = np.zeros((h, w), np.float32) + ROUGH
        yy, xx = np.mgrid[0:h, 0:w].astype(np.float32); s.X, s.Y = (xx + .5 - s.ox) / k, (s.oy - yy - .5) / k
    def lay(s, col, a):
        """paint over what is there"""
        a = np.clip(a, 0, 1).astype(np.float32); out = a + s.a * (1 - a); c = np.broadcast_to(np.asarray(col, np.float32), s.rgb.shape)
        s.rgb = np.where(out[..., None] > 1e-3, (c * a[..., None] + s.rgb * (s.a * (1 - a))[..., None]) / np.maximum(out, 1e-3)[..., None], s.rgb); s.a = out
    def mask(s, polys): return shape_mask(polys, s.w, s.hh, s.k, s.ox, s.oy, 1)
    def noise(s, mm, seed): return noise(s.hh, s.w, mm * s.k, seed)
    def lit(s, ht, dark, bright):
        """a little light from above, painted in: in the shade of a building the engine gives none"""
        gy, gx = np.gradient(gauss(ht, .06 * s.k), 1 / s.k); l = np.clip(gy + gx * .25, -1, 1); s.lay((0, 0, 0), np.clip(-l, 0, 1) * dark); s.lay((226, 229, 235), np.clip(l, 0, 1) ** 1.4 * bright)


def rtad():
    """the faint grey RTAD marks all over real white sheeting, one big picture; everybody cuts a piece out"""
    w, h = int(W * KQ), int(H * KQ); ang, step, rows = math.radians(58), 27., 14.; word = [affinity.translate(glyphs.poly(c, 2.1, 3.1, .5, soft=.05), (i - 1.5) * 2.9, 0) for i, c in enumerate('RTAD')]; out = []
    for j in range(-40, 41):
        for i in range(-20, 21):
            u, v = i * step + (j % 2) * step / 2, j * rows; x, y = u * math.cos(ang) - v * math.sin(ang), u * math.sin(ang) + v * math.cos(ang)
            if -4 < x < W + 4 and -H - 4 < y < 4: out += [affinity.translate(affinity.rotate(g, 58, origin=(0, 0)), x, y) for g in word]
    return gauss(shape_mask(out, w, h, KQ, 0, 0, 1), .8)


def scratches(p, n, seed, lo, hi):
    r = np.random.default_rng(seed); m = np.zeros((p.hh, p.w), np.uint8)
    for _ in range(n):
        x, y, a, L = r.uniform(0, p.w), r.uniform(0, p.hh), r.normal(0, .5), r.uniform(lo, hi) * p.k; b = r.normal(0, .06)
        cv2.polylines(m, [np.round(np.array([(x + math.cos(a + b * t) * L * t, y + math.sin(a + b * t) * L * t) for t in np.linspace(0, 1, 8)]) * 16).astype(np.int32)], False, int(r.uniform(60, 200)), 2, cv2.LINE_AA, 4)
    return m.astype(np.float32) / 255


def specks(p, n, seed, mm):
    r = np.random.default_rng(seed); m = np.zeros((p.hh, p.w), np.uint8)
    for _ in range(n): cv2.circle(m, (int(r.uniform(0, p.w)), int(r.uniform(0, p.hh))), max(1, int(abs(r.normal(0, mm)) * p.k)), int(r.uniform(80, 255)), -1, cv2.LINE_AA)
    return m.astype(np.float32) / 255


def ground(p, inside, seed, low=0.):
    """the sheet's paint: thin dust, fine scratches, specks, never quite flat. inside = 0 at a seam (there everything is the same), 1 further in"""
    mid, fine = p.noise(12, seed + 2), p.noise(2.4, seed + 3); film = FILM + inside * (.030 * mid + .022 * fine) + low * (.13 + .09 * mid + .05 * fine); area = p.w * p.hh / p.k ** 2
    p.lay(DUST, np.clip(film, 0, .4)); p.r = ROUGH + .035 * mid * inside + np.clip(film - FILM, 0, .4) * 1.1; p.h += inside * .05 * p.noise(14, seed + 1) + .014 * p.noise(2.3, seed + 4)
    sp = specks(p, int(area / 138), seed + 5, .19) * inside; p.lay((150, 140, 124), sp * .42); p.r += sp * .3; sc = scratches(p, max(1, int(area / 2200)), seed + 6, 5, 30) * inside; p.lay((176, 178, 182), sc * .20); p.r += sc * .18


def white(p, m, seed, marks, low=0.):
    """white reflective sheeting where m is 1"""
    r = np.random.default_rng(seed); mid, fine = p.noise(14, seed), p.noise(3, seed + 1); area = p.w * p.hh / p.k ** 2; H_, W_ = marks.shape
    y, x = (0, 0) if (p.hh, p.w) == marks.shape else (r.integers(0, H_ - p.hh), r.integers(0, W_ - p.w)); t = marks[y:y + p.hh, x:x + p.w]
    p.lay((212, 213, 209), m); p.lay((112, 116, 122), t * m * .13); p.lay(DUST, m * np.clip(.045 + .05 * mid + .03 * fine + low * (.16 + .10 * mid), 0, .5))
    sp = specks(p, int(area / 180), seed + 2, .15); p.lay((92, 84, 74), sp * m * .5); sc = scratches(p, max(1, int(area / 2200)), seed + 3, 3, 18); p.lay((150, 150, 148), sc * m * .22); p.r = p.r * (1 - m) + m * (.34 + .05 * mid + sp * .2)


def press(p, polys, slope, high, seed, marks):
    """letters pressed out of the sheet: only the flat top is white, the soft slope round it keeps the sheet's paint"""
    m = p.mask(polys); u = np.clip(1 - gauss(away(p, m, unary_union(polys), slope), .08 * p.k) / slope, 0, 1); ht = high * smooth(u); f = p.noise(1.8, seed + 7); n = p.noise(10, seed + 8)
    p.h += ht; on = (u > 0) & (m < 1); p.lay((0, 0, 0), on * .34 * np.exp(-((u - .30) / .22) ** 2)); p.lay(DUST, on * np.clip(.05 + .06 * n + .04 * f, 0, 1) * (1 - u) ** .5); p.lit(ht, .42, .24)
    p.lay((176, 176, 172), on * np.clip(u - .9, 0, 1) * 10 * np.clip(.06 + .4 * n + .25 * f, 0, .5)); p.r = np.where(on, .18 + .03 * n, p.r); white(p, m, seed, marks)


def seal_mask(kind, d, X, Y):
    """left: a steering wheel; right: a wheel with the letters R T A H Q in its windows"""
    r = d / 2; parts = [Point(0, 0).buffer(r, 32).difference(Point(0, 0).buffer(r - 1.7, 32))]
    P = lambda a, q: (r * q * math.cos(math.radians(a)), r * q * math.sin(math.radians(a))); bar = lambda a, q0, b: LineString([P(a, q0), P(a, .92)]).buffer(b, cap_style='flat')
    if kind == 0: parts += [Point(0, r * .06).buffer(r * .25, 16)] + [bar(a, .0, r * .17) for a in (206, 334)]
    else:
        parts += [Point(0, 0).buffer(r * .30, 16).difference(Point(0, 0).buffer(r * .15, 12)), Point(0, 0).buffer(r * .07, 8)] + [bar(a, .27, .75) for a in (2, 62, 118, 178, 270)]
        parts += [affinity.translate(affinity.rotate(glyphs.poly(c, 2.9, 3.7, .8, soft=.08), a, origin=(0, 0)), *P(q, .585)) for c, q, a in (('R', 148, 40), ('T', 90, 0), ('A', 32, -40), ('H', 226, 0), ('Q', 314, 0))]
    g = affinity.translate(unary_union(parts), X, Y); return list(getattr(g, 'geoms', [g]))


# ---- a screw: heights by radius, then its metal
BOLT = {'cross': ([0, 3.6, 5.3, 5.75, 6.0, 8.2, 8.7, 8.9], [3.0, 2.9, 2.2, 1.2, 1.1, 1.1, .8, 0], 5.8, (118, 92, 66), 1.0),
        'cap': ([0, 6.8, 8.6, 9.2, 9.4], [2.4, 2.4, 2.1, 1.3, 0], 9.4, (128, 118, 102), .6), 'old': ([0, 2.6, 4.2, 4.8, 4.9], [2.0, 1.8, 1.1, .5, 0], 4.8, (92, 58, 38), 2.4)}


def bolt(p, kind, x, y, seed):
    if kind == 'old': x, y = x + 2, y + .8
    rs, hs, head, rust, dirty = BOLT[kind]; R_ = rs[-1]; X, Y = p.X - x, p.Y - y; r = np.hypot(X, Y); m = np.clip((R_ - r) * p.k + .5, 0, 1)
    p.lay((0, 0, 0), np.clip(1 - (np.hypot(X, Y + 1.3) - R_ + .6) / 2.6, 0, 1) ** 1.5 * .62)                         # its shadow on the sheet
    g, f = p.noise(4.6, seed), p.noise(.9, seed + 1); ht = np.interp(r, rs, hs).astype(np.float32); base = 150 + 10 * g + 6 * f + 6 * np.sin(r * 9.); col = np.stack([base] * 3, -1)
    if kind == 'cap': groove = np.exp(-((r - 6.6) / .4) ** 2); col *= (1 - .45 * groove)[..., None]; ht -= groove * .25
    else:
        t = .42 if kind == 'cross' else 1.0; u, v = X * math.cos(t) + Y * math.sin(t), -X * math.sin(t) + Y * math.cos(t); s, q = head * .52, head * .13
        cross = gauss(np.clip(np.maximum(np.minimum(s - np.abs(u), q - np.abs(v)), np.minimum(s - np.abs(v), q - np.abs(u))) * p.k + .5, 0, 1), .10 * p.k); col *= (1 - .78 * cross)[..., None]; ht -= cross * .7
    col *= (1 - .5 * np.exp(-((r - head) / .5) ** 2))[..., None]; dirt = np.clip((.10 + .22 * g + .12 * f + np.clip((r - head) / 5, 0, 1) * .18) * dirty, 0, .85)[..., None]; col = col * (1 - dirt) + np.array(rust, np.float32) * dirt
    ht = gauss(ht, .14 * p.k); p.lay(col, m); p.h = p.h * (1 - m) + ht * m; q = Pic.__new__(Pic); q.__dict__.update(p.__dict__); q.lit(ht * (r < R_ + .6), .55, .40); near = (r < R_ + .3)[..., None]
    p.rgb = np.where(near, q.rgb, p.rgb); p.a = np.where(near[..., 0], q.a, p.a); p.r = p.r * (1 - m) + m * np.clip(.36 + .10 * g + dirt[..., 0] * .4, .2, .9)


def sheet(bolts, marks):
    """the whole sheet, 358 x 162 mm and a little round it"""
    p = Pic(int((W + 6) * KQ), int((H + 6) * KQ)); X, Y = p.X, p.Y
    qx, qy = np.abs(X) - W / 2 + R, np.abs(Y) - H / 2 + R; edge = R - np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) - np.minimum(np.maximum(qx, qy), 0)       # mm inside the round-cornered edge
    gap = lambda x0, y0, x1, y1: np.hypot(np.maximum(np.maximum(x0 - X, X - x1), 0), np.maximum(np.maximum(y0 - Y, Y - y1), 0))
    inside = smooth(np.minimum(gap(-SIDE, ROW[0], SIDE, ROW[1]), gap(PATCH['words'][4], ROW[1], 79.5, TOP)) / 6.)
    low = np.clip(1 - (Y + H / 2 - 10) / 26., 0, 1) ** 1.6 * inside; ground(p, inside, 1, low); b0, b1, b2 = BAND
    crease = np.clip(1 - (edge - b1) / 4., 0, 1) * (edge > b1 - 1); p.lay(DUST, crease * (.07 + .05 * p.noise(12, 3)) * .8); p.lay((0, 0, 0), np.clip(1 - (edge - b1) / 4., 0, 1) * (edge > b1 - 1) * .34)
    # the band and the rolled rim outside it
    ht = np.where(edge < b0, .1 + (EMBOSS - .1) * smooth(edge / b0), EMBOSS * smooth((b2 - edge) / (b2 - b1))); p.h += ht; p.lit(gauss(ht, .12 * KQ), .40, .24); white(p, np.clip((edge - b0) * KQ + .5, 0, 1) * np.clip((b1 - edge) * KQ + .5, 0, 1), 11, marks_for(p, marks), low)
    for i, (x, y, d) in enumerate(SEALS): m = p.mask(seal_mask(i, d, x, y)); e = emboss(m, KQ, .8, 1.0); p.h += e; p.lit(e, .55, .30); p.lay(DUST, m * .05)
    for (x, y), n in zip(BOLTS, (7, 8)):                                        # water has run down from the two screws
        run = np.exp(-((X - x + 1.4 * p.noise(21, n)) / 3.4) ** 2) * np.clip((y - 6 - Y) / 5, 0, 1) * np.clip((Y - ROW[1] - 1) / 10, 0, 1); p.lay((112, 84, 58), run * .10)
    for x, y in SLOTS:                                                          # the screw slots: a hole with the bare cut edge of the aluminium
        g = LineString([(x - (SLOT[0] - SLOT[1]) / 2, y), (x + (SLOT[0] - SLOT[1]) / 2, y)]).buffer(SLOT[1] / 2, 32); hole = p.mask([g.buffer(-.3)])
        p.lay((150, 151, 152), p.mask([g]) * np.where(Y < y, .55, .12)); p.lay((13, 13, 14), hole); p.lay((104, 101, 96), hole * np.clip((y + .6 - Y) / 2.4, 0, 1) * .75); p.h -= .5 * gauss(p.mask([g]), .25 * KQ); p.r = p.r * (1 - hole) + .8 * hole
    x, y, q = QR; g = p.mask([box(x - q / 2, y - q / 2, x + q / 2, y + q / 2)]); c = 21; bits = np.random.default_rng(9).integers(0, 2, (c, c)).astype(np.float32)      # the small square with the code (says nothing)
    for a, b in ((0, 0), (0, c - 7), (c - 7, 0)): bits[a:a + 7, b:b + 7] = 1; bits[a + 1:a + 6, b + 1:b + 6] = 0; bits[a + 2:a + 5, b + 2:b + 5] = 1
    u = np.clip(((X - x) / (q - 2) + .5) * c, 0, c - .01).astype(int); v = np.clip((.5 - (Y - y) / (q - 2)) * c, 0, c - .01).astype(int); code = bits[v, u] * ((np.abs(X - x) < q / 2 - 1) & (np.abs(Y - y) < q / 2 - 1))
    p.lay(np.stack([172 - 40 * code, 170 - 40 * code, 174 - 39 * code], -1), g); p.r = p.r * (1 - g) + .5 * g
    # line one's word and dash, the long dash, RTA under it (pressed in the sheet's colour, the white long gone except for traces)
    press(p, [affinity.translate(glyphs.poly(c, *glyphs.SMALL), a, REGION_Y) for c, a in REGION], SMALL_SLOPE, SMALL_EMBOSS, 90, marks_for(p, marks)); press(p, [affinity.translate(glyphs.poly('-', *glyphs.BIG), DASH_X, BIG_Y)], SLOPE, EMBOSS, 95, marks_for(p, marks))
    m = p.mask([affinity.translate(glyphs.poly(c, 3.9, 6.0, 1.05, soft=.12), RTA[0] + (i - 1) * 5.2, RTA[1]) for i, c in enumerate('RTA')]); e = emboss(m, KQ, .7, 1.0); p.h += e; p.lit(e, .6, .35); p.lay((188, 188, 184), m * np.clip(.20 + .45 * p.noise(2., 70), 0, .6))
    for (x, y), kind, s in zip(BOLTS, bolts, (20, 30)): bolt(p, kind, x, y, s)
    return p


def marks_for(p, marks):
    m = np.zeros((p.hh, p.w), np.float32); h, w = min(p.hh, marks.shape[0]), min(p.w, marks.shape[1]); m[:h, :w] = marks[:h, :w]; return m


def tile(name, marks):
    """one letter on its cell, bleed included: the cell is wider than the tile, and outside the tile there is only plain paint"""
    _, _, _, cw, ch = CELLS[name]; c = name[-1]; big = name[0] == 'B'; w, h = TILE if big else SMALL_TILE; down = 0 if big else SMALL_DOWN; seed = 1000 + 20 * list(CELLS).index(name)
    p = Pic(cw * Q, ch * Q, KQ, 0, -down); inside = smooth(np.minimum(w / 2 - np.abs(p.X), h / 2 - np.abs(p.Y + down)) / 5.); ground(p, inside, seed)
    press(p, [glyphs.poly(c, *(glyphs.BIG if big else glyphs.SMALL))], SLOPE if big else SMALL_SLOPE, EMBOSS if big else SMALL_EMBOSS, seed + 10, marks); return p


def normal(p): gy, gx = np.gradient(p.h, 1 / p.k); return np.clip(-gx, -2.5, 2.5), np.clip(gy, -2.5, 2.5)


def layers(p): nx, ny = normal(p); return np.dstack([p.rgb * p.a[..., None], p.a, nx, ny, p.r]).astype(np.float32)


class Atlas:
    def __init__(s): s.L = np.zeros((N, N, 7), np.float32); s.L[...] = (*(np.array(DUST) * FILM), FILM, 0, 0, ROUGH)
    def put(s, x, y, a): s.L[y:y + a.shape[0], x:x + a.shape[1]] = a
    def save(s, out, i):
        L = s.L; a = L[..., 3:4]; rgb = np.where(a > 1e-3, L[..., :3] / np.maximum(a, 1e-3), 46); n = np.dstack([L[..., 4], L[..., 5], np.ones((N, N))]); n /= np.linalg.norm(n, axis=2, keepdims=True); u8 = lambda q: np.round(np.clip(q, 0, 255)).astype(np.uint8)
        cv2.imwrite(f'{out}/plate5_color{i}.png', u8(np.dstack([rgb[..., ::-1], a * 255]))); cv2.imwrite(f'{out}/plate5_normal{i}.png', u8((n[..., ::-1] * .5 + .5) * 255)); cv2.imwrite(f'{out}/plate5_rough{i}.png', cv2.resize(u8(np.clip(L[..., 6], .12, .95) * 255), (N // 2, N // 2), interpolation=cv2.INTER_AREA))


def shrink(a, sx, sy): h, w, c = a.shape; return a.reshape(h // sy, sy, w // sx, sx, c).mean((1, 3))


def cut(L, p, name):
    """a patch of the sheet, its bleed cut from the sheet too, so two patches meet without a seam"""
    _, _, w, h, x0, y0, x1, y1, turn = PATCH[name]
    if turn: w, h = h, w
    kx, ky = (w - 2 * BLEED) / (x1 - x0), (h - 2 * BLEED) / (y1 - y0); sx, sy = max(3, math.ceil(KQ / kx)), max(3, math.ceil(KQ / ky)); x = x0 + ((np.arange(w * sx) + .5) / sx - BLEED) / kx; y = y1 - ((np.arange(h * sy) + .5) / sy - BLEED) / ky
    mx, my = np.meshgrid((x * p.k + p.ox - .5).astype(np.float32), (p.oy - y * p.k - .5).astype(np.float32)); a = np.dstack([cv2.remap(L[..., i], mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE) for i in range(7)]); a = shrink(a, sx, sy)
    if turn: a = np.rot90(a, -1).copy(); a[..., 4], a[..., 5] = a[..., 5].copy(), -a[..., 4]
    return a


def names():
    w, h = 1024, 512; cw, ch = CELL; k = CELL_K; G = []; p = Pic(w, h, k); p.rgb[:] = (200, 200, 198)
    for i, c in enumerate(CHARS): x, y = i % 12 * cw + cw / 2, i // 12 * ch + ch / 2; G.append(affinity.translate(glyphs.poly(c, *((7.4,) if c in '()' else (10.,)), 20., glyphs.NAME[2]), x / k, -y / k))
    m = shape_mask(G, w, h, k, 0, 0); e = emboss(m, k, 1.0, 1.7); gy, gx = np.gradient(gauss(e, .5), 1 / k); l = np.clip(gy + gx * .25, -1, 1); out = np.clip(1 - m * 1.6, 0, 1); d = nd.distance_transform_edt(m < .5) / k
    p.lay((0, 0, 0), np.clip(1 - d / 2.0, 0, 1) * .30); p.lay((0, 0, 0), np.clip(-l, 0, 1) * .75 * out); p.lay((214, 218, 224), np.clip(l, 0, 1) ** 1.5 * .55 * out); t = 214 - 14 * noise(h, w, 40, 50) - 7 * noise(h, w, 8, 51); p.lay(np.stack([t, t, t * .98], -1), m)
    return np.round(np.dstack([np.clip(p.rgb[..., ::-1], 0, 255), np.clip(p.a, 0, 1) * 255])).astype(np.uint8)


def main(out):
    marks = rtad(); A = [Atlas() for _ in range(3)]
    for name, (s, x, y, w, h) in CELLS.items(): A[s].put(x, y, shrink(layers(tile(name, marks)), Q, Q))
    for v, kinds in ((1, ('cross', 'cap')), (2, ('cap', 'old'))):
        p = sheet(kinds, marks); L = layers(p)
        for name in PATCH:
            if (name[-1] == '2') == (v == 2): A[2].put(*PATCH[name][:2], cut(L, p, name))              # (only the two screws differ)
    x, y, w, h = DARK; A[2].L[y:y + h, x:x + w] = (22, 22, 23, 1, 0, 0, .7)
    for i, a in enumerate(A): a.save(out, i + 1)
    cv2.imwrite(out + '/plate_names.png', names())


if __name__ == '__main__': main(sys.argv[1])
