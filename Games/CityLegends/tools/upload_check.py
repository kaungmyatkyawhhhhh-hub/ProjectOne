"""upload_check.py: look at every picture BEFORE it goes to Roblox (27 Dec 2026).
Roblox reads any QR-like square as an off-site link and takes the picture down, even a made-up one without content.

  python tools/upload_check.py <files or folders> [--sheet out.png]     png, jpg, webp and every picture inside a .glb
  python tools/upload_check.py --ok "<reason>" <file> [<file>]          I looked at it, don't ask again (tools/upload_check_ok.json)
  python tools/upload_check.py --ok "<reason>" --false-alarm <file>     the same for a FAIL: only after looking at that spot, enlarged

PASS  nothing found
LOOK  readable text or a real company's name: a person looks, then --ok, or redraws it
FAIL  a code square (QR, data matrix, dot field), a barcode, a web address, @name, social site or phone number: redraw it
Exit code: 0 = no FAIL, 1 = a FAIL, 2 = something could not be checked (that is never a pass).
Test: python tools/upload_check_test.py. The words are read with rapidocr-onnxruntime (pip, 12 MB; with --no-deps, and pyclipper)."""
import argparse, ctypes, datetime, hashlib, json, os, re, struct, sys, warnings
from concurrent.futures import ProcessPoolExecutor, as_completed
import cv2, numpy as np
from numba import njit

HERE = os.path.dirname(os.path.abspath(__file__)); OK = os.path.join(HERE, 'upload_check_ok.json'); KINDS = ('.png', '.jpg', '.jpeg', '.webp')

# ---------------------------------------------------------------- the pictures


def pictures(path):
    """[(name, bytes)]: the file itself, or every picture packed inside a .glb"""
    b = open(path, 'rb').read()
    if not path.lower().endswith('.glb'): return [(path, b)]
    n = struct.unpack_from('<I', b, 12)[0]; J = json.loads(b[20:20 + n]); out = []
    for k, i in enumerate(J.get('images', [])):
        name = '%s > %s' % (path, i.get('name') or k)
        if 'bufferView' in i: v = J['bufferViews'][i['bufferView']]; o = 28 + n + v.get('byteOffset', 0); out.append((name, b[o:o + v['byteLength']]))
        else: out.append((name, b''))                                    # a link to a file outside: cannot be checked here
    return out


def layers(img):
    """every way the picture can be seen, as float grey pictures: [(name, grey)]. A layer that shows nothing new is left out."""
    if img.dtype != np.uint8: img = (img / 257).astype(np.uint8) if img.dtype == np.uint16 else np.clip(img, 0, 255).astype(np.uint8)
    if img.ndim == 2: img = img[..., None]
    a = img[..., -1].astype(np.float32) if img.shape[2] in (2, 4) else None; c = img[..., :3 if img.shape[2] > 2 else 1].astype(np.float32); g = c.mean(2); out = [('picture', g)]
    see = np.ones(g.shape, bool) if a is None else a > 8

    def new(name, x):
        for _, o in out:                                                  # x = k * o + d everywhere (a small square may not differ either)
            k, d = np.polyfit(o[::7, ::7].ravel(), x[::7, ::7].ravel(), 1) if o.std() > .5 else (0, float(x.mean()))
            if cv2.blur(np.abs(x - k * o - d), (3, 3)).max() < 7 + .15 * abs(k) * o.std(): return
        out.append((name, x))
    if c.shape[2] == 3:
        for i, n in enumerate(('blue', 'green', 'red')): new(n, c[..., i])
    if a is not None and a.min() < 250:
        new('see-through part', a)
    return [(n, x) for n, x in out if x.max() - x.min() > 4]


# ---------------------------------------------------------------- code squares: three corner marks (dark ring, light ring, dark middle: 1:1:3:1:1)

@njit(cache=True, fastmath=True)
def _marks(I, Q, w3, w5, w7, low):
    """how much every place looks like a corner mark, -1..1, free of brightness and contrast. I, Q = integral pictures of x and x * x"""
    h, w = I.shape[0] - 1, I.shape[1] - 1; H, W = h - w7 + 1, w - w7 + 1; out = np.zeros((max(H, 0), max(W, 0)), np.float32)
    a, b = (w7 - w5) // 2, (w7 - w3) // 2; n = w7 * w7; mt = (-n + 2. * w5 * w5 - 2. * w3 * w3) / n; kt = np.sqrt(n * (1 - mt * mt))
    for y in range(H):
        for x in range(W):
            s7 = I[y + w7, x + w7] - I[y, x + w7] - I[y + w7, x] + I[y, x] + 0.; v = Q[y + w7, x + w7] - Q[y, x + w7] - Q[y + w7, x] + Q[y, x] - s7 * s7 / n
            if v < low * n: continue
            p, q = y + a, x + a; s5 = I[p + w5, q + w5] - I[p, q + w5] - I[p + w5, q] + I[p, q]; p, q = y + b, x + b; s3 = I[p + w3, q + w3] - I[p, q + w3] - I[p + w3, q] + I[p, q]
            out[y, x] = (-s7 + 2 * s5 - 2 * s3 - mt * s7) / (kt * np.sqrt(v))
    return out


@njit(cache=True)
def _peaks(R, good, most):
    """the highest places above good and below -good: rows of x, y, how much"""
    H, W = R.shape; out = np.zeros((most * 40, 3), np.float32); n = 0
    for y in range(1, H - 1):
        for x in range(1, W - 1):
            v = R[y, x]
            if v > good: top = v >= R[y - 1, x - 1] and v >= R[y - 1, x] and v >= R[y - 1, x + 1] and v >= R[y, x - 1] and v > R[y, x + 1] and v > R[y + 1, x - 1] and v > R[y + 1, x] and v > R[y + 1, x + 1]
            elif v < -good: top = v <= R[y - 1, x - 1] and v <= R[y - 1, x] and v <= R[y - 1, x + 1] and v <= R[y, x - 1] and v < R[y, x + 1] and v < R[y + 1, x - 1] and v < R[y + 1, x] and v < R[y + 1, x + 1]
            else: continue
            if top and n < len(out): out[n, 0] = x; out[n, 1] = y; out[n, 2] = v; n += 1
    return out[:n]


TINY = ((3, 5, 9), (5, 7, 11)); SIZES = ((5, 9, 13), (7, 11, 15), (7, 13, 19), (9, 15, 21))       # middle, light ring, dark ring in pixels


def _ideal(*edge):
    a = np.full((56, 56), -1, np.float32)
    for k, e in enumerate(edge): a[e:56 - e, e:56 - e] = 1 if k % 2 == 0 else -1
    return a


IDEAL = (_ideal(8, 16), _ideal(6, 12))                                      # 1:1:3:1:1 and, for the thin rings of tiny ones, 1:1:5:1:1


def marks(g, good=.5, most=400):
    """places that look like a corner mark: rows of x, y, field size, angle, how good, dark (1) or light (-1)"""
    rows = []; g = np.clip(g + .5, 0, 255).astype(np.uint8); h, w = g.shape
    for octave in range(9):                                                 # half the size every round: marks from 9 pixels to the whole picture
        s = .5 ** octave
        if min(h, w) * s < 24: break
        src = g if octave == 0 else cv2.resize(g, (max(1, int(w * s)), max(1, int(h * s))), interpolation=cv2.INTER_AREA); sh, sw = src.shape
        for ang in (0, 22.5, 45, 67.5):
            c, d = np.cos(np.radians(ang)), np.sin(np.radians(ang)); W, H = int(sw * c + sh * d) + 1, int(sw * d + sh * c) + 1
            M = np.array([[c, d, (W - 1 - (sw - 1) * c - (sh - 1) * d) / 2], [-d, c, (H - 1 + (sw - 1) * d - (sh - 1) * c) / 2]]); r = src if ang == 0 else cv2.warpAffine(src, M, (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
            I, Q = cv2.integral2(r, sdepth=cv2.CV_32S, sqdepth=cv2.CV_64F); back = cv2.invertAffineTransform(M)
            for w3, w5, w7 in (TINY if octave == 0 else ()) + SIZES:
                if w7 * 2 > min(H, W): break
                top = _peaks(_marks(I, Q, w3, w5, w7, 4.), good, most)
                if len(top) > most: top = top[np.argpartition(-np.abs(top[:, 2]), most)[:most]]
                if len(top): xy = np.c_[top[:, :2] + (w7 - 1) / 2, np.ones(len(top))] @ back.T; xy = (xy + .5) * (w / sw) - .5; rows.append(np.c_[xy, np.full(len(top), w7 / 7 * w / sw), np.full(len(top), ang), np.abs(top[:, 2]), np.sign(top[:, 2])])
    if not rows: return np.zeros((0, 6))
    A = np.concatenate(rows); A = A[(A[:, 0] > 0) & (A[:, 1] > 0) & (A[:, 0] < w) & (A[:, 1] < h)]; A = A[np.argsort(-A[:, 4])]; keep = np.ones(len(A), bool)
    for i in range(len(A)):                                                 # the same mark in the next size or angle
        if keep[i]: near = (np.abs(A[i + 1:, :2] - A[i, :2]).max(1) < 1.5 * A[i, 2]) & (A[i + 1:, 5] == A[i, 5]) & (np.abs(np.log(A[i + 1:, 2] / A[i, 2])) < .5); keep[i + 1:][near] = False
        if i % 100 == 99 and keep[:i].sum() > 800: break
    return A[keep][:800]


def patch(g, o, e1, e2, w, h, k):
    """w x h fields cut out straight, k pixels a field; o = the corner, e1 and e2 = one field to the right and one down"""
    M = np.array([[e1[0] / k, e2[0] / k, o[0]], [e1[1] / k, e2[1] / k, o[1]]]); f = np.hypot(*e1) / k
    if f > 1.6:                                                             # smaller than it was: average, but only the piece that is needed
        c = np.array([o, o + e1 * w, o + e2 * h, o + e1 * w + e2 * h]); x0, y0 = np.maximum(c.min(0) - f - 2, 0).astype(int); x1, y1 = np.maximum(c.max(0) + f + 3, 1).astype(int); g = g[min(y0, g.shape[0] - 1):y1, min(x0, g.shape[1] - 1):x1]
        g = cv2.blur(g, (int(f), int(f))); M[:, 2] -= min(x0, 10 ** 9), min(y0, 10 ** 9)
    return cv2.warpAffine(g, M, (int(round(w * k)), int(round(h * k))), flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP, borderMode=cv2.BORDER_REPLICATE)


def best_mark(g, p, e1, e2, pol):
    """how good one place is as a mark when the angle is known (it may move by one field)"""
    q = patch(g, np.array(p) - 4.5 * (e1 + e2), e1, e2, 9, 9, 8); return 0. if q.std() < 1 else max(float((cv2.matchTemplate(q, t, cv2.TM_CCOEFF_NORMED) * pol).max()) for t in IDEAL)


def code_squares(g):
    """three equal marks on the corners of a square, and a busy field between them"""
    A = marks(g); found = []
    if len(A) < 3: return found
    XY, m, th, sc, pol = A[:, :2], A[:, 2], A[:, 3], A[:, 4], A[:, 5]; tried = 0; done = []
    for i in range(len(A)):
        d = XY - XY[i]; L = np.hypot(d[:, 0], d[:, 1]); r = m / m[i]; a = (np.degrees(np.arctan2(-d[:, 1], d[:, 0])) - th[i] + 45) % 90 - 45
        J = np.flatnonzero((pol == pol[i]) & (r > .68) & (r < 1.48) & (L > 8.5 * m[i]) & (L < 62 * m[i]) & (np.abs(a) < 17))
        for j in J:
            want = np.array([-d[j, 1], d[j, 0]]); e = np.hypot(*(d[J] - want).T); k = J[np.argmin(e)]
            if e.min() > max(1.7 * m[i], .07 * L[j]): continue
            mid = (XY[j] + XY[k]) / 2
            if any(np.hypot(*(mid - q)) < .3 * l for q, l in done): continue
            tried += 1
            if tried > 700: return found
            u1, u2 = d[j] / L[j] * m[i], d[k] / L[k] * m[i]; best = (0,)
            if best_mark(g, XY[i], u1, u2, pol[i]) < .5 or best_mark(g, XY[j], u1, u2, pol[i]) < .45 or best_mark(g, XY[k], u1, u2, pol[i]) < .45: continue
            for f in np.geomspace(.78, 1.3, 9):
                u1, u2 = d[j] / L[j] * m[i] * f, d[k] / L[k] * m[i] * f; s = [best_mark(g, XY[t], u1, u2, pol[i]) for t in (i, j, k)]
                if min(s) + sum(s) > best[0]: best = (min(s) + sum(s), min(s), sum(s) / 3, u1, u2, f)
            if best[0] == 0 or best[1] < .6 or best[2] < .7: continue
            _, lo, mean, u1, u2, f = best; n = L[j] / (m[i] * f) + 7; four = best_mark(g, XY[j] + d[k], u1, u2, pol[i]); q = patch(g, XY[i] - 3.5 * (u1 + u2), d[j] / (n - 7), d[k] / (n - 7), n, n, 4)
            t = int(28 * 1.05); mark = q[:28, :28].std(); inside = np.concatenate([q[2:28, t:-t].ravel(), q[t:-t, 2:-2].ravel()]) if q.shape[0] > 2 * t + 4 else q[t:, t:].ravel()
            busy = float(inside.std() / (mark + 1e-6)); K = q[::4, ::4]; edge = (np.abs(np.diff(K, axis=0)).mean() + np.abs(np.diff(K, axis=1)).mean()) / 2 / (mark + 1e-6)
            if four > mean - .12: continue                                  # a fourth one: windows, screws, tiles, not a code
            if busy > .45 and edge > .3: done.append((mid, L[j])); found.append((mean, XY[i], d[j], d[k], n, 'code square (three corner marks)'))
            elif lo > .86: done.append((mid, L[j])); found.append((0, XY[i], d[j], d[k], n, 'three corner marks without dots'))
    return found


# ---------------------------------------------------------------- dot fields (data matrix, small codes) and barcodes

def _halves(x):
    """the best split in two tones: how much of the variance it explains (noise .64, two clean tones 1), the threshold, the two tones"""
    v = np.sort(x.ravel().astype(np.float64)); n = len(v); c = np.cumsum(v); k = np.arange(1, n); a, b = c[:-1] / k, (c[-1] - c[:-1]) / (n - k); s = k * (n - k) * (a - b) ** 2; i = int(np.argmax(s)); t = n * n * v.var()
    return (s[i] / t if t > 1e-6 else 0.), (v[i] + v[i + 1]) / 2, a[i], b[i]


_waves = {}


def _comb(p, lo, hi):
    """do the edges sit on a regular grid? (how much, the field size, the shift)"""
    key = (len(p), round(lo, 3), round(hi, 3)); p = np.maximum(p - np.percentile(p, 15), 0)
    if key not in _waves: ms = np.geomspace(lo, hi, int(np.log(hi / lo) / .012) + 2); _waves[key] = ms, np.exp(2j * np.pi * np.arange(len(p))[None] / ms[:, None])
    ms, E = _waves[key]; F = E @ p / (p.sum() + 1e-6); s = np.abs(F); i = int(np.argmax(s)); return float(s[i]), float(ms[i]), float(np.angle(F[i]) / (2 * np.pi) * ms[i])


def fields(g, probe=None):
    """square windows full of sharp edges in two crossing directions (dots) or in one (bars), then a close look at each"""
    found = []; H, W = g.shape; gx, gy = cv2.Sobel(g, cv2.CV_32F, 1, 0, scale=.125), cv2.Sobel(g, cv2.CV_32F, 0, 1, scale=.125); mag = np.hypot(gx, gy); mag[mag < .7] = 0; z = (gx + 1j * gy) / (mag + 1e-6); z2 = z * z; z4 = z2 * z2
    parts = [cv2.integral(x.astype(np.float32), sdepth=cv2.CV_64F) for x in (mag, z2.real * mag, z2.imag * mag, z4.real * mag, z4.imag * mag)]; I, Q = cv2.integral2(g, sdepth=cv2.CV_64F, sqdepth=cv2.CV_64F)
    for w in (18, 26, 38, 54, 78, 112, 160, 230, 330, 470, 670):
        if w > min(H, W): break
        st = max(2, w // 5); ys, xs = np.arange(0, H - w + 1, st), np.arange(0, W - w + 1, st); f = lambda I: I[np.ix_(ys + w, xs + w)] - I[np.ix_(ys, xs + w)] - I[np.ix_(ys + w, xs)] + I[np.ix_(ys, xs)]
        s, a, b, c, d = (f(P) for P in parts); s = s + 1e-6; R2, R4 = np.hypot(a, b) / s, np.hypot(c, d) / s; ang = np.degrees(np.arctan2(d, c)) / 4; ang2 = np.degrees(np.arctan2(b, a)) / 2
        dev = np.sqrt(np.maximum(f(Q) / w ** 2 - (f(I) / w ** 2) ** 2, 0)); many = s / w / (2 * dev + .1); hard = dev > 3                       # changes of tone from side to side
        for kind, ok, score in (('dots', hard & (R4 > .36) & (R2 < .42) & (many > 5.5), R4 - R2), ('bars', hard & (R2 > .75) & (many > 9), R2)):
            P = np.argwhere(ok)
            if len(P) > 70: P = P[np.argsort(-score[ok])[:70]]
            for i, j in P:
                x, y = xs[j], ys[i]
                if any(k == kind and abs(x + w / 2 - X) < S * .6 and abs(y + w / 2 - Y) < S * .6 for X, Y, S, k, _ in found): continue
                t = np.radians(ang[i, j] if kind == 'dots' else ang2[i, j]); c0, s0 = np.cos(t), np.sin(t); mid = np.array([x + w / 2, y + w / 2]) - .5; k = 128 / w if w > 110 else 1 if w > 50 else 2
                q = patch(g, mid - w / 2 * np.array([c0 - s0, s0 + c0]), np.array([c0, s0]), np.array([-s0, c0]), w, w, k).astype(np.float32); v = (_dots if kind == 'dots' else _bars)(q, k, probe)
                if v: found.append((*mid, w, kind, v))
    return found


def _dots(q, k, probe=None):
    n = len(q); eta, t, a, b = _halves(q[::2, ::2]); dark = float((q < t).mean())
    if eta < .68 or not .22 < dark < .78 or b - a < 7: return
    dx, dy = np.abs(np.diff(q, axis=1)), np.abs(np.diff(q, axis=0)); turns = float(min(dx.sum(), dy.sum()) / (b - a) / n)
    if turns < 2.8: return                                                  # changes of tone in every row and every column
    lo = max(1.2 * k, n / 50); cx, mx, px = _comb(dx.sum(0), lo, n / 8); cy, my, py = _comb(dy.sum(1), lo, n / 8)
    if min(cx, cy) < .2 or abs(np.log(mx / my)) > .15: return
    ix = np.arange(px % mx + .5 + mx / 2, n - .5, mx).astype(int); iy = np.arange(py % my + .5 + my / 2, n - .5, my).astype(int); s = q if mx < 4 else cv2.blur(q, (int(mx / 3) | 1,) * 2); B = s[np.ix_(iy, ix)] > t
    if min(B.shape) < 8: return
    z = np.where(B, 1., -1.); flips = float(min((B[1:] != B[:-1]).mean(), (B[:, 1:] != B[:, :-1]).mean())); z -= z.mean(); z /= z.std() + 1e-6
    same = max(max(abs(float(np.mean(Z[d:] * Z[:-d]))) for d in range(1, len(Z) // 2 + 1)) for Z in (z, z.T)); lines = min(len(np.unique(B, axis=0)) / len(B), len(np.unique(B.T, axis=0)) / B.shape[1])
    fit = float(np.abs(s[np.ix_(iy, ix)] - np.where(B, b, a)).mean() / (b - a)); v = dict(eta=eta, turns=turns, cx=min(cx, cy), cy=max(cx, cy), flips=flips, same=same, lines=lines, fit=fit, n=min(B.shape), dark=dark, tone=b - a)
    if probe is not None: probe.append(v)
    if eta < .74 or cx + cy < .8 or min(cx, cy) < .3 or not .2 < flips < .7 or same > .55 or lines < .6 or fit > .2 or turns < 3.2: return      # a pattern that repeats is a tile or a weave, not a code
    return 'dot field like a code (%d x %d fields)' % B.shape[::-1]


def _bars(q, k, probe=None):
    n = len(q); p = q.mean(0); eta, t, a, b = _halves(p)
    if eta < .7 or b - a < 7 or q.std(0).mean() > .25 * (b - a): return     # every row is the same row
    up = p > t; runs = np.diff(np.flatnonzero(np.r_[True, up[1:] != up[:-1], True]))[1:-1] / k
    if len(runs) < 13: return
    c, m, _ = _comb(np.abs(np.diff(p)), max(1.2 * k, n / 110), n / 14); r = runs * k / m; off = float(np.abs(r - np.maximum(1, np.round(r))).mean()); kinds = len(np.unique(np.clip(np.round(r), 1, 5)))
    z = np.where(up, 1., -1.); z -= z.mean(); s = np.correlate(z, z, 'full')[n:]; s = s / (z @ z) / (1 - np.arange(1, n) / n); far = s[int(3 * m):n // 2]; same = float(far.max()) if len(far) else 0.
    if probe is not None: probe.append(dict(bars=len(runs), comb=c, off=off, kinds=kinds, top=float(r.max()), same=same, eta=eta, rows=float(q.std(0).mean() / (b - a)), tone=b - a))
    if c < .4 or kinds < 3 or off > .25 or r.max() > 7 or same > .72: return     # even stripes: a grille, corrugated sheet
    return 'barcode (%d bars and gaps)' % len(runs)


def codes(img):
    """[(what, x, y, width)] of everything that looks like a code, in every layer"""
    out = []
    for name, g in layers(img):
        for s, p, d1, d2, n, what in code_squares(g): c = p + (d1 + d2) / 2; out.append((what, *c, np.hypot(*d1) * n / (n - 7), name))
        for x, y, w, kind, what in fields(g): out.append((what, x, y, w, name))
    keep = []
    for o in out:
        if not any(abs(o[1] - k[1]) + abs(o[2] - k[2]) < max(o[3], k[3]) for k in keep): keep.append(o)
    return keep


# ---------------------------------------------------------------- words

BRANDS = '''toyota lexus honda acura nissan infiniti datsun mazda subaru mitsubishi suzuki isuzu daihatsu hino hyundai genesis kia ssangyong bmw mercedes benz maybach amg audi volkswagen porsche opel
ferrari lamborghini maserati alfaromeo fiat lancia pagani abarth bugatti renault peugeot citroen alpine bentley rollsroyce jaguar landrover rangerover astonmartin mclaren lotus koenigsegg volvo saab skoda polestar
ford chevrolet corvette camaro mustang dodge chrysler jeep cadillac buick pontiac tesla lucid rivian hummer byd geely chery greatwall haval foton dongfeng wuling changan yamaha kawasaki ducati harley vespa ktm scania kenworth peterbilt
supra skyline gtr impreza lancer civic corolla hilux fortuner alphard vellfire crown probox chaser silvia fairlady huracan aventador countach urus chiron veyron cayenne carrera panamera nismo mugen trd sti spoon tomei hks greddy rays volkracing enkei advan bbs ozracing vossen
brembo akebono endless apracing alcon michelin bridgestone pirelli goodyear dunlop yokohama continental hankook kumho toyo nitto falken firestone maxxis cooper nexen recaro sparco momo bride takata nardi alpina brabus mansory novitec akrapovic borla magnaflow bilstein ohlins eibach garrett borgwarner bosch denso ngk castrol mobil motul shell totalenergies caltex chevron petronas gulf esso texaco pioneer kenwood alpine clarion harman kardon bose burmester jbl
apple iphone samsung galaxy huawei xiaomi oppo vivo realme oneplus nokia sony google android microsoft windows intel nvidia panasonic toshiba hitachi philips lenovo asus acer dell canon nikon
facebook instagram tiktok youtube telegram discord whatsapp viber twitter snapchat twitch messenger wechat netflix spotify roblox robux minecraft fortnite
cocacola pepsi sprite fanta redbull heineken carlsberg tiger starbucks mcdonalds kfc burgerking pizzahut lotteria nestle nescafe adidas nike puma gucci louisvuitton chanel supreme visa mastercard paypal amazon grab uber foodpanda wavemoney kbzpay kbz ayabank telenor ooredoo mytel atom mpt marlboro rolex'''.split()
SITES = r'dis ?cord|you ?tube|tik ?tok|face ?book|insta ?gram|tele ?gram|whats ?app|snap ?chat'
LINK = [(r'h ?t ?t ?p ?s? ?[:/]|https?\b|https?[a-z]', 'a web address'), (r'(?<![a-z])www(?![a-z]*w)|(?<![a-z])www\W', 'a web address'), (r'[a-z0-9]{2,} ?[.,•·] ?(com|net|org|info|xyz|shop|site|online|club|link|biz|app|me|gg|io|tv|mm|co|ly|be|ai|dev)\b(?!\.?[a-z]{3})', 'a web address'),
        (r't ?\. ?me\b|\bt\.me', 'a Telegram link'), (r'(?<![a-z0-9])@ ?[a-z][a-z0-9_.]{2,}|[a-z0-9_.]{3,}@[a-z]', 'an @name'), (SITES, 'a social site')]


def phone(t):
    """a phone number: 8 to 14 digits in one line, not a row of numbers from a dial or a drawn alphabet"""
    for m in re.finditer(r'[+(]?\d[\d \-().]{6,22}\d', t):
        s = m.group(); d = re.sub(r'\D', '', s); parts = [int(x) for x in re.findall(r'\d+', s)]
        if not 8 <= len(d) <= 14 or d in '01234567890123456789' or d in '98765432109876543210' or len(set(d)) < 3: continue
        if len(parts) > 3 and (parts == sorted(parts) or parts == sorted(parts)[::-1]): continue        # 0 20 40 60 80
        if re.fullmatch(r'(0|10|20|30|40|50|60|70|80|90|1[0-9]0|2[0-9]0|3[0-9]0|4[0-9]0)+', d) and any(d.startswith(x) for x in ('0204', '2040', '4060', '0306', '3060', '0102', '1020')): continue
        if re.match(r'\+|0\d|\(|959|95', s) or len(re.findall(r'[ \-]', s)) in (1, 2, 3): return s


def words(lines):
    """[(verdict, what)] of the lines that were read: [(text, how sure)]"""
    out = []; plain = []
    for t, s in lines:
        low = t.lower().replace('，', ',').replace('。', '.').replace('：', ':').replace('＠', '@'); hit = False
        for rx, what in LINK:
            if s > .45 and re.search(rx, low): out.append(('FAIL', '%s: "%s"' % (what, t))); hit = True; break
        if not hit and s > .5 and phone(low): out.append(('FAIL', 'a phone number: "%s"' % t)); hit = True
        flat = re.sub(r'[^a-z]', '', low); one = re.findall(r'[a-z]+', low)
        for b in BRANDS:
            if b in one or b == flat or (len(b) > 4 and b in flat) or (len(b) > 5 and s > .5 and any(abs(len(o) - len(b)) < 2 and near(o, b) for o in one + [flat])): out.append(('LOOK', 'a real name, %s: "%s"' % (b, t))); hit = True; break
        if not hit and s > .6 and len(re.sub(r'[\W_]', '', t)) > 1 and not (len(t) < 4 and s < .8): plain.append(t)
    if plain: out.append(('LOOK', 'text: ' + ' | '.join(plain[:14]) + (' ... %d lines' % len(plain) if len(plain) > 14 else '')))
    return out


def near(a, b):
    """one letter different, missing or too much"""
    if a[0] != b[0] and a[-1] != b[-1]: return False
    i = next((k for k in range(min(len(a), len(b))) if a[k] != b[k]), min(len(a), len(b))); return a[i + (len(a) >= len(b)):] == b[i + (len(b) >= len(a)):]


_reader = None


def reader():
    global _reader
    if _reader is None:
        import onnxruntime as rt; make = rt.InferenceSession

        def small(*a, **k): o = rt.SessionOptions(); o.intra_op_num_threads = 2; o.inter_op_num_threads = 1; o.log_severity_level = 3; k['sess_options'] = o; return make(*[x for x in a if not isinstance(x, rt.SessionOptions)], **k)
        rt.InferenceSession = small
        from rapidocr_onnxruntime import RapidOCR
        for mod in list(sys.modules.values()):
            if getattr(mod, 'InferenceSession', None) is make and mod is not rt: mod.InferenceSession = small
        _reader = RapidOCR(); rt.InferenceSession = make
    return _reader


def read(img):
    """every line of writing in the picture: [(text, how sure, box)]"""
    img = img if img.ndim == 3 else img[..., None]
    if img.dtype != np.uint8: img = (img / 257).astype(np.uint8)
    a = img[..., -1:] if img.shape[2] in (2, 4) else None; c = img[..., :3] if img.shape[2] > 2 else np.repeat(img[..., :1], 3, 2); looks = [c]
    if a is not None and a.min() < 250:
        f = a.astype(np.float32) / 255; see = c[a[..., 0] > 40]; back = 0 if len(see) and see.mean() > 110 else 255; looks = [(c * f + back * (1 - f)).astype(np.uint8)]
        if c[a[..., 0] < 40].std() > 6 if (a < 40).any() else False: looks.append(c)             # colours hidden under the see-through part
    g = cv2.cvtColor(looks[0], cv2.COLOR_BGR2GRAY)
    if 1 < g.std() < 22: looks.append(cv2.cvtColor(cv2.createCLAHE(4, (6, 6)).apply(cv2.normalize(g, None, 0, 255, cv2.NORM_MINMAX)), cv2.COLOR_GRAY2BGR))        # pale on pale
    out = []
    for p in looks:
        h, w = p.shape[:2]; k = 1.
        if max(h, w) < 480: k = 480 / max(h, w)
        elif max(h, w) > 2048: k = 2048 / max(h, w)
        if k != 1: p = cv2.resize(p, None, fx=k, fy=k, interpolation=cv2.INTER_CUBIC if k > 1 else cv2.INTER_AREA)
        p = cv2.copyMakeBorder(p, 24, 24, 24, 24, cv2.BORDER_REPLICATE); r, _ = reader()(p, text_score=.3, box_thresh=.5, unclip_ratio=1.6)
        for b, t, s in r or []:
            if not any(t == o[0] for o in out): out.append((t, float(s), ((np.array(b) - 24) / k).tolist()))
    return out


# ---------------------------------------------------------------- one picture, many pictures

def check(data):
    """(verdict, [what], [(x, y, width)]) of one picture's bytes"""
    img = cv2.imdecode(np.frombuffer(data, np.uint8), cv2.IMREAD_UNCHANGED) if data else None
    if img is None: return 'CANNOT', ['this picture cannot be opened'], []
    if min(img.shape[:2]) < 8: return 'PASS', [], []
    if max(img.shape[:2]) > 4096: k = 4096 / max(img.shape[:2]); img = cv2.resize(img, None, fx=k, fy=k, interpolation=cv2.INTER_AREA)
    say, spots, verdict = [], [], 'PASS'
    for what, x, y, w, layer in codes(img): say.append(('LOOK' if 'without dots' in what else 'FAIL', '%s at pixel %d, %d, %d wide%s' % (what, x - w / 2, y - w / 2, w, '' if layer == 'picture' else ' (%s)' % layer))); spots.append((float(x), float(y), float(w)))
    lines = read(img) if img[..., :3].std() > .5 or img.ndim == 3 and img.shape[2] == 4 and img[..., 3].std() > .5 else []; say += words([l[:2] for l in lines])
    for t, s, b in lines:
        if s > .6: b = np.array(b); spots.append((*b.mean(0).tolist(), float(np.ptp(b, 0).max())))
    for v, _ in say: verdict = 'FAIL' if 'FAIL' in (v, verdict) else 'LOOK'
    return verdict, ['%s %s' % s if verdict == 'FAIL' else s[1] for s in say], spots


def quiet():
    """below normal priority, one processor each: the PC stays usable"""
    warnings.filterwarnings('ignore'); cv2.setNumThreads(1)
    if os.name == 'nt': ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x4000)
    else: os.nice(10)


def job(name, data):
    try: return (name, *check(data))
    except ImportError as e: return name, 'CANNOT', ['the reader is missing (%s): pip install --no-deps rapidocr-onnxruntime pyclipper' % e], []
    except Exception as e: return name, 'CANNOT', ['%s: %s' % (type(e).__name__, e)], []


def gather(paths):
    out = []
    for p in paths:
        if os.path.isdir(p): out += [os.path.join(p, f) for f in sorted(os.listdir(p)) if f.lower().endswith(KINDS + ('.glb',))]
        elif os.path.exists(p): out.append(p)
        else: raise SystemExit('not there: ' + p)
    return out


def run(paths, workers=5, show=print):
    """[(name, verdict, what, spots, bytes)]; the same picture twice is looked at once, an approved one not again"""
    ok = json.load(open(OK, encoding='utf-8')) if os.path.exists(OK) else {}; todo, out = {}, []
    for f in gather(paths):
        try: P = pictures(f)
        except Exception as e: out.append((f, 'CANNOT', ['cannot read this file: %s' % e], [], b'')); continue
        for name, b in P: todo.setdefault(hashlib.sha256(b).hexdigest(), []).append((name, b))
    new = {}
    for k, L in todo.items():
        if k in ok: out += [(n, 'PASS', ['looked at on %s: %s' % (ok[k]['date'], ok[k]['reason'])], [], b) for n, b in L]
        else: new[k] = L
    if new:
        with ProcessPoolExecutor(min(workers, len(new)), initializer=quiet) as ex:
            jobs = {ex.submit(job, L[0][0], L[0][1]): L for L in new.values()}
            for j in as_completed(jobs):
                _, v, what, spots = j.result()
                for n, b in jobs[j]:
                    out.append((n, v, what, spots, b))
                    if v != 'PASS': show(v, n, '-', '; '.join(what), flush=True)
    return out


def sheet(rows, path, size=300, cols=6):
    """the marked pictures on one page, with a red frame round what was found"""
    rows = [r for r in rows if r[1] != 'PASS' and r[4]]; tiles = []
    for n, v, what, spots, b in rows:
        i = cv2.imdecode(np.frombuffer(b, np.uint8), cv2.IMREAD_UNCHANGED)
        if i is None: continue
        i = i if i.ndim == 3 else i[..., None]; a = i[..., 3:] / 255. if i.shape[2] == 4 else 1.; i = (i[..., :3] * a + 90 * (1 - a)).astype(np.uint8); i = i if i.shape[2] == 3 else np.repeat(i, 3, 2); k = size / max(i.shape[:2]); i = cv2.resize(i, None, fx=k, fy=k, interpolation=cv2.INTER_AREA); t = np.full((size + 34, size + 6, 3), 30, np.uint8); t[:i.shape[0], :i.shape[1]] = i
        for x, y, w in spots: cv2.rectangle(t, (int((x - w / 2) * k), int((y - w / 2) * k)), (int((x + w / 2) * k), int((y + w / 2) * k)), (0, 0, 255), 1)
        cv2.putText(t, '%d %s %s' % (len(tiles) + 1, v, os.path.basename(n)[-34:]), (3, size + 13), 0, .38, (255, 255, 255), 1, cv2.LINE_AA); cv2.putText(t, '; '.join(what).encode('ascii', '?').decode()[:52], (3, size + 28), 0, .34, (120, 220, 255), 1, cv2.LINE_AA); tiles.append(t)
    if not tiles: return print('nothing to show')
    while len(tiles) % cols: tiles.append(np.zeros_like(tiles[0]))
    cv2.imwrite(path, np.vstack([np.hstack(tiles[k:k + cols]) for k in range(0, len(tiles), cols)])); print('sheet:', path)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); a.add_argument('paths', nargs='+'); a.add_argument('--sheet'); a.add_argument('--ok', metavar='REASON'); a.add_argument('--false-alarm', action='store_true'); a.add_argument('--workers', type=int, default=5); a = a.parse_args()
    sys.stdout.reconfigure(errors='replace'); rows = run(a.paths, a.workers); n = {v: sum(r[1] == v for r in rows) for v in ('PASS', 'LOOK', 'FAIL', 'CANNOT')}
    if a.ok is not None:
        if len(a.ok.strip()) < 8: raise SystemExit('--ok needs a real reason: what is in the picture, and why it is fine')
        ok = json.load(open(OK, encoding='utf-8')) if os.path.exists(OK) else {}
        for name, v, what, _, b in rows:
            if v == 'CANNOT' or v == 'FAIL' and not a.false_alarm: print('NOT approved, %s: %s' % (v, name)); continue
            if b and v != 'PASS': ok[hashlib.sha256(b).hexdigest()] = {'file': os.path.basename(name), 'was': v, 'found': what, 'reason': a.ok, 'date': str(datetime.date.today())}; print('approved:', name)
        json.dump(ok, open(OK, 'w', encoding='utf-8', newline='\n'), indent=1, ensure_ascii=False)
    if a.sheet: sheet(rows, a.sheet)
    print('%d pictures: %d PASS, %d LOOK, %d FAIL' % (len(rows), n['PASS'], n['LOOK'], n['FAIL']) + (', %d COULD NOT BE CHECKED' % n['CANNOT'] if n['CANNOT'] else '')); return 2 if n['CANNOT'] and not n['FAIL'] else int(bool(n['FAIL']))


if __name__ == '__main__': sys.exit(main())
