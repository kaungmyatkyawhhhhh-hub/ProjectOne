"""tower_panel30.py (31 Dec 2026): flat panel towers (Inno City, Golden City, Crystal): one picture strip = one floor of one wall.

A building gives SPEC = {name: (row, x, width, base colour, [elements])}; x and width in studs in a 1024 picture, row = 96 px.
Element: ("rect", u0, u1, y0, y1, rgb), a window ("two" | "four" | "wide", middle, width, y0, height) or ("line", y, rgb).
    paint(SPEC, out, px, F)                 win.png, win_n.png, win_r.png, lit.png, lit_e.png, windows where the SPEC has them
    panel(K, SPEC, e, u0, d, y, F, name, px)    one floor in the model (2 triangles); its windows are kept for lights()
    lights(K, SPEC)                         lit windows in short uneven rows, laid .07 in front of the wall (LTW warm, LTC cool)
Mix 2 or 3 strips of the same wall from floor to floor, and real depth (balconies, joints, ledges) goes on top as boxes."""
import numpy as np
from PIL import Image, ImageFilter
import tower_tex30 as T
N, H = 1024, 96
WIN = ("two", "four", "wide", "pane", "sky")      # pane = one curtain wall glass, sky = the pale empty glass of a roof crown (never lit)


def glass(R, kind, w, h, col, frame):
    """one window w x h px: day, lit, glow, depth"""
    if kind == "sky": col = [c * 1.35 + 22 for c in col]
    y, x = np.mgrid[0:h, 0:w]; g = y / h; t = x / w; ph = R.rand() * 6
    refl = .50 + .55 * (1 - g) + .16 * np.sin(t * 5 + ph) + .10 * np.sin(t * 11 + g * 3 + ph)
    if kind in ("pane", "sky"): refl = .98 + .26 * (1 - g)      # flat glass: no waves, they look like curtains
    day = np.array(col, float) * refl[..., None]; lit = np.array([196, 184, 160.]) * (1.0 - .35 * g)[..., None]; glow = .62 - .25 * g
    if kind in ("pane", "sky"): day *= R.uniform(.84, 1.14)
    if R.rand() < (0 if kind == "sky" else .05 if kind == "pane" else .55):                                                    # curtain on one or both sides
        s = R.uniform(.2, .5); m = t < s if R.rand() < .5 else t > 1 - s
        if R.rand() < .3: m = m | (t < .16) | (t > .84)
        day[m] = day[m] * .5 + np.array([168, 172, 164.]) * .42; lit[m] = (226, 212, 186); glow[m] = .82
    if kind not in ("two", "pane", "sky"): day[g > .62] = day[g > .62] * .7 + np.array([120, 158, 150.]) * .38
    f = np.zeros((h, w), bool); b = 2; f[:b] = f[-b:] = True; f[:, :b] = f[:, -b:] = True
    c = w // 2
    if kind == "two": f[:, c - 1:c + 1] = True
    elif kind in ("pane", "sky"):
        f[:, :b] = f[:, -b:] = False; f[:, :2] = f[:, -1:] = True; k = int(h * .8); f[k:k + 2] = True
        if R.rand() < .14: f[int(h * .3):int(h * .3) + 2] = True
    else:
        k = int(h * .62); f[k:k + 3] = True; f[k:, c - 1:c + 1] = True
        for q in ((.5,) if kind == "four" else (.27, .73)): f[:k, int(w * q) - 1:int(w * q) + 1] = True
    d = np.where(f, .6, 0.); sh = np.clip(1 - y / 7, 0, 1) * .45; day *= (1 - sh)[..., None]
    day[f] = frame; lit[f] = np.array(frame) * .8; glow = np.where(f, 0, glow)
    return day, lit, glow, d


def paint(SPEC, out, px, F, joints=3, col=(74, 98, 96), frame=(226, 229, 226), seed=8, step=12.0, dim=1.0):      # dim < 1: darker windows by day (not pane, not sky)
    R = np.random.RandomState(seed); A = np.full((N, N, 3), 214.); L = A * .7; E = np.zeros((N, N)); D = np.ones((N, N)); RO = np.full((N, N), 150.)
    ky = H / F
    for name, (row, x, w, base, el) in SPEC.items():
        x0, x1 = int(round(x * px)), int(round((x + w) * px)); W = x1 - x0; a = np.ones((H, W, 3)) * np.array(base, float); dep = np.ones((H, W))
        Y = lambda v: int(round(H - v * ky)); X = lambda v: int(round(v * px))
        for q in el:
            if q[0] == "rect": a[max(0, Y(q[4])):Y(q[3]), max(0, X(q[1])):X(q[2])] = q[5]
        a *= 1 + .035 * T.noise(R, W, H, ((6, 3), (30, 6)), False)[..., None]
        for k in range(joints): j = int(H * k / joints); a[j:j + 1] *= .84; dep[j:j + 1] = .75                 # hairlines between the wall panels
        for k in range(1, int(w / step) + 1): a[:, min(W - 1, X(k * step - 5))] *= .93
        for q in el:
            if q[0] == "line": a[max(0, Y(q[1]) - 3):Y(q[1]), :] = q[2]
        s = np.s_[row * H:row * H + H, x0:x1]; A[s] = a; L[s] = a * .7; D[s] = dep
        for q in el:
            if q[0] not in WIN: continue
            u, ww, y0, h = q[1:5]; c0, c1, r0, r1 = x0 + X(u - ww / 2), x0 + X(u + ww / 2), row * H + Y(y0 + h), row * H + Y(y0)
            d, l, g, z = glass(R, q[0], c1 - c0, r1 - r0, col, frame); d = d if q[0] in ("pane", "sky") or dim == 1 else d * dim; s = np.s_[r0:r1, c0:c1]; A[s], L[s], E[s], D[s] = d, l, g, z; RO[s] = np.where(z > 0, 120, 45)
            A[r1:r1 + 2, c0 - 1:c1 + 1] *= .72                                                              # the shade under the sill
    A += R.normal(0, 1.3, A.shape)
    T.save(A, out + "win.png"); T.save(L * .3 + A * .5, out + "lit.png"); T.save(np.dstack([E * 255] * 3), out + "lit_e.png"); T.save(np.dstack([RO] * 3), out + "win_r.png")
    b = np.asarray(Image.fromarray((D * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(.7)), float) / 255; T.save(T.normal(b, 1.5), out + "win_n.png")


def uv(SPEC, name, u0, u1, y0, y1, px, F):
    row, x, w = SPEC[name][:3]; q = .35 / N; a, b = (x + u0) * px / N, (x + u1) * px / N; c, d = (row + 1 - y0 / F) * H / N, (row + 1 - y1 / F) * H / N
    return [(a + q, c - q), (b - q, c - q), (b - q, d + q), (a + q, d + q)]


def panel(K, SPEC, e, u0, d, y, F, name, px, cut=None):
    """cut = (from, to) studs of the strip: only that piece is used (it still starts at u0 + from)"""
    a, b = cut or (0, SPEC[name][2]); e.face("FAC", u0 + a, u0 + b, d, y, y + F, uv(SPEC, name, a, b, 0, F, px, F))
    K.panels = getattr(K, "panels", []); K.panels.append((e, u0, d, y, F, name, px, a, b))


def lights(K, SPEC):
    """K.paint_F: floor height the pictures were painted for, when some walls have another one"""
    rows = {}
    for p in K.panels: rows.setdefault((id(p[0]), round(p[3], 1)), []).append(p)
    for ps in rows.values():
        on, left = None, 0
        for e, u0, d, y, F, name, px, lo, hi in sorted(ps, key=lambda p: p[1]):
            for q in sorted((q for q in SPEC[name][4] if q[0] in WIN and q[0] != "sky" and q[1] - q[2] / 2 >= lo - .01 and q[1] + q[2] / 2 <= hi + .01), key=lambda q: q[1]):
                if left <= 0:
                    left = K.rng.choice((1, 1, 2, 2, 3)); on = ("LTC" if K.rng.random() < K.cool_share else "LTW") if K.rng.random() < K.lit_share else None
                left -= 1
                if on: a, b, c, h = q[1] - q[2] / 2, q[1] + q[2] / 2, q[3], q[3] + q[4]; P = getattr(K, "paint_F", F); e.face(on, u0 + a, u0 + b, d + .07, y + c * F / P, y + h * F / P, uv(SPEC, name, a, b, c, h, px, P))


# ---------------------------------------------------------------- letters as real thin shapes
def letters(K, e, text, u, y, size, d, rgb, down=False, font="Georgia", weight="normal", right=1):
    """plain text on a wall; (u, y) = its middle; size = height of a capital; down = reads from top to bottom"""
    from matplotlib.textpath import TextPath
    from matplotlib.font_manager import FontProperties
    import shapely
    from shapely.geometry import Polygon, MultiPolygon
    p = None
    for a in TextPath((0, 0), text, size=100, prop=FontProperties(family=font, weight=weight)).to_polygons():
        q = Polygon(a).buffer(0).simplify(.9); p = q if p is None else p.symmetric_difference(q)
    x0, y0, x1, y1 = p.bounds; f = size / (y1 - y0); n = 0
    for t in shapely.constrained_delaunay_triangles(p).geoms:
        v = []
        for a, b in list(t.exterior.coords)[:3]:
            a, b = (a - (x0 + x1) / 2) * f, (b - (y0 + y1) / 2) * f
            if down: a, b = b, -a
            v.append(np.array(e.P(u + a * right, d, y + b)))
        if np.dot(np.cross(v[1] - v[0], v[2] - v[0]), e.N) < 0: v = v[::-1]
        K.M["WHT"].tri(*[tuple(q) for q in v], (0, 0), (0, 0), (0, 0), rgb); n += 1
    return n
