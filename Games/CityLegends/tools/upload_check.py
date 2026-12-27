"""upload_check.py: look at every picture BEFORE it goes to Roblox (27 Dec 2026).
Roblox reads any QR-like square as an off-site link and takes the picture down, even a made-up one without content.

  python tools/upload_check.py <files or folders> [--sheet out.png]     png, jpg, webp and every picture inside a .glb
  python tools/upload_check.py --ok "<reason>" <file> [<file>]          I looked at it, don't ask again (tools/upload_check_ok.json)
  python tools/upload_check.py --ok "<reason>" --false-alarm <file>     the same for a FAIL: only after looking at that spot, enlarged

PASS  nothing found
LOOK  readable text, a real company's name or 'maybe a tiny code' (from 8 pixels, seen as a mottled grey square): a person looks at that spot, enlarged, then --ok, or redraws it
FAIL  a code square (QR, data matrix, dot field), a printed label full of fine dots (PDF417), a barcode, a web address, @name, social site or phone number: redraw it
Exit code: 0 = no FAIL, 1 = a FAIL, 2 = something could not be checked (that is never a pass).
Test: python tools/upload_check_test.py. The words are read with rapidocr-onnxruntime (pip, 12 MB; with --no-deps, and pyclipper)."""
import argparse, ctypes, datetime, hashlib, json, multiprocessing, os, re, struct, sys, threading, warnings
from concurrent.futures import ProcessPoolExecutor, as_completed
for _v in ('OPENBLAS_NUM_THREADS', 'OMP_NUM_THREADS', 'MKL_NUM_THREADS'): os.environ.setdefault(_v, '1')     # before numpy: many small sums, one processor
import cv2, numpy as np
from numba import njit

HERE = os.path.dirname(os.path.abspath(__file__)); OK = os.path.join(HERE, 'upload_check_ok.json'); SEEN = os.path.join(os.path.dirname(HERE), 'build', 'upload_check_seen.json'); KINDS = ('.png', '.jpg', '.jpeg', '.webp')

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
            if cv2.blur(np.abs(x - k * o - d), (3, 3)).max() < 18 + .15 * abs(k) * o.std(): return
        out.append((name, x))
    if c.shape[2] == 3:
        for i, n in enumerate(('blue', 'green', 'red')): new(n, c[..., i])
    if a is not None and a.min() < 250:
        new('see-through part', a)
    return [(n, np.ascontiguousarray(x)) for n, x in out if x.max() - x.min() > 4]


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


TINY = ((3, 5, 9), (5, 7, 11)); SIZES = ((5, 9, 13), (7, 11, 15), (7, 13, 19))       # middle, light ring, dark ring in pixels


def _ideal(*edge):
    a = np.full((56, 56), -1, np.float32)
    for k, e in enumerate(edge): a[e:56 - e, e:56 - e] = 1 if k % 2 == 0 else -1
    return a


IDEAL = (_ideal(8, 16), _ideal(6, 12))                                      # 1:1:3:1:1 and, for the thin rings of tiny ones, 1:1:5:1:1


def marks(g, good=.5, most=400, turns=(0, 22.5, 45, 67.5)):
    """places that look like a corner mark: rows of x, y, field size, angle, how good, dark (1) or light (-1)"""
    rows = []; g = np.clip(g + .5, 0, 255).astype(np.uint8); h, w = g.shape
    for octave in range(9):                                                 # half the size every round: marks from 9 pixels to the whole picture
        s = .5 ** octave
        if min(h, w) * s < 24: break
        src = g if octave == 0 else cv2.resize(g, (max(1, int(w * s)), max(1, int(h * s))), interpolation=cv2.INTER_AREA); sh, sw = src.shape
        for ang in turns:
            c, d = np.cos(np.radians(ang)), np.sin(np.radians(ang)); W, H = (sw, sh) if ang == 0 else (int(sw * c + sh * d) + 1, int(sw * d + sh * c) + 1)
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


@njit(cache=True)
def _threes(A):
    """marks of one size that stand on three corners of a square, and nothing like them on the fourth: rows of corner, right, down, how good"""
    n = len(A); out = np.zeros((4000, 4)); c = 0; J = np.zeros(n, np.int64)
    for i in range(n):
        q = 0; x, y, m = A[i, 0], A[i, 1], A[i, 2]
        for j in range(n):
            if j == i or A[j, 5] != A[i, 5] or not .68 < A[j, 2] / m < 1.48: continue
            L = np.hypot(A[j, 0] - x, A[j, 1] - y)
            if not 8.5 * m < L < 62 * m: continue
            a = (np.degrees(np.arctan2(y - A[j, 1], A[j, 0] - x)) - A[i, 3] + 45) % 90 - 45
            if abs(a) < 17: J[q] = j; q += 1
        for u in J[:q]:
            dx, dy = A[u, 0] - x, A[u, 1] - y; near = max(1.7 * m, .07 * np.hypot(dx, dy)); best = near; k = -1
            for v in J[:q]:
                e = np.hypot(A[v, 0] - x + dy, A[v, 1] - y - dx)
                if e < best: best = e; k = v
            if k < 0 or c >= len(out): continue
            fx, fy = A[u, 0] + A[k, 0] - x, A[u, 1] + A[k, 1] - y; low = min(A[i, 4], A[u, 4], A[k, 4]); grid = False
            for v in range(n):
                if A[v, 5] == A[i, 5] and .6 < A[v, 2] / m < 1.6 and np.hypot(A[v, 0] - fx, A[v, 1] - fy) < near and A[v, 4] > low - .06: grid = True; break
            if not grid: out[c, 0] = i; out[c, 1] = u; out[c, 2] = k; out[c, 3] = A[i, 4] + A[u, 4] + A[k, 4] + low - best / near * .1; c += 1
    return out[:c]


def code_squares(g, tries=160, turns=(0, 22.5, 45, 67.5)):
    """three equal marks on the corners of a square, and a busy field between them"""
    A = marks(g, turns=turns); found, done = [], []
    if len(A) < 3: return found
    XY, m, pol = A[:, :2], A[:, 2], A[:, 5]; T = _threes(A)
    for i, j, k in T[np.argsort(-T[:, 3])][:tries, :3].astype(int):
        d1, d2 = XY[j] - XY[i], XY[k] - XY[i]; L1, L2 = np.hypot(*d1), np.hypot(*d2); mid = (XY[j] + XY[k]) / 2
        if any(np.hypot(*(mid - q)) < .3 * l for q, l in done) or not (-3 < 2 * mid[0] - XY[i, 0] < g.shape[1] + 2 and -3 < 2 * mid[1] - XY[i, 1] < g.shape[0] + 2): continue       # (the fourth corner lies in the picture too)
        u1, u2 = d1 / L1 * m[i], d2 / L2 * m[i]; best = (0,)
        if all(min(best_mark(g, XY[t], u1 * f, u2 * f, pol[i]) for t in (i, j, k)) < .45 for f in (.88, 1, 1.14)): continue
        for f in np.geomspace(.78, 1.3, 9):
            s = [best_mark(g, XY[t], u1 * f, u2 * f, pol[i]) for t in (i, j, k)]
            if min(s) + sum(s) > best[0]: best = (min(s) + sum(s), min(s), sum(s) / 3, f)
        if best[0] == 0 or best[1] < .6 or best[2] < .7: continue
        _, lo, mean, f = best; n = L1 / (m[i] * f) + 7; four = best_mark(g, XY[j] + d2, u1 * f, u2 * f, pol[i])
        if n > 31 and (lo < .68 or mean < .78): continue                    # small marks far apart: chance is likelier, so they must be clearer
        if four > mean - .12: continue                                      # a fourth one: windows, screws, tiles, not a code
        q = patch(g, XY[i] - 3.5 * (u1 + u2) * f, d1 / (n - 7), d2 / (n - 7), n, n, 4); mark = q[:28, :28].std() + 1e-6; inside = np.concatenate([q[2:28, 29:-29].ravel(), q[29:-29, 2:-2].ravel()]) if len(q) > 62 else q[29:, 29:].ravel()
        K = q[2::4, 2::4]; edge = (np.abs(np.diff(K, axis=0)).mean() + np.abs(np.diff(K, axis=1)).mean()) / 2 / mark
        if inside.std() / mark > .45 and edge > .3 and _same(np.where(K > np.median(K), 1., -1.)) < .6: done.append((mid, L1)); found.append((mean, XY[i], d1, d2, n, 'code square (three corner marks)'))
        elif lo > .86: done.append((mid, L1)); found.append((0, XY[i], d1, d2, n, 'three corner marks without dots'))
    return found


# ---------------------------------------------------------------- dot fields (data matrix, small codes) and barcodes

@njit(cache=True)
def _split(v):
    v = np.sort(v); n = len(v); m = v.sum() / n; t = 0.; top = -1.; c = 0.; i = 0; a = b = m
    for z in v: t += (z - m) ** 2
    for k in range(1, n):
        c += v[k - 1]; p, q = c / k, (m * n - c) / (n - k); s = k * (n - k) * (p - q) ** 2
        if s > top: top = s; i = k - 1; a = p; b = q
    return (top / (n * t) if n * t > 1e-6 else 0.), (v[i] + v[i + 1]) / 2, a, b


def _halves(x):
    """the best split in two tones: how much of the variance it explains (noise .64, two clean tones 1), the threshold, the two tones"""
    return _split(x.ravel().astype(np.float64))


_waves = {}


def _comb(p, lo, hi):
    """do the edges sit on a regular grid? (how much, the field size, the shift)"""
    key = (len(p), round(lo, 3), round(hi, 3)); p = np.maximum(p - np.percentile(p, 15), 0)
    if key not in _waves: ms = np.geomspace(lo, hi, int(np.log(hi / lo) / .012) + 2); _waves[key] = ms, np.exp(2j * np.pi * np.arange(len(p))[None] / ms[:, None])
    ms, E = _waves[key]; F = E @ p / (p.sum() + 1e-6); s = np.abs(F); i = int(np.argmax(s)); return float(s[i]), float(ms[i]), float(np.angle(F[i]) / (2 * np.pi) * ms[i])


@njit(cache=True, fastmath=True)
def _edges(g):
    """running sums over the picture of: edge strength squared, its direction twice and four times round, the tone and its square"""
    H, W = g.shape; S = np.zeros((7, H + 1, W + 1)); row = np.zeros(7)
    for y in range(H):
        row[:] = 0; a, b = max(y - 1, 0), min(y + 1, H - 1)
        for x in range(W):
            l, r = max(x - 1, 0), min(x + 1, W - 1); gx = (g[a, r] + 2 * g[y, r] + g[b, r] - g[a, l] - 2 * g[y, l] - g[b, l]) / 8; gy = (g[b, l] + 2 * g[b, x] + g[b, r] - g[a, l] - 2 * g[a, x] - g[a, r]) / 8; m = gx * gx + gy * gy; v = g[y, x]
            if m > .5: c, d = gx * gx - gy * gy, 2 * gx * gy; row[0] += m; row[1] += c; row[2] += d; row[3] += (c * c - d * d) / m; row[4] += 2 * c * d / m
            row[5] += v; row[6] += v * v
            for k in range(7): S[k, y + 1, x + 1] = S[k, y, x + 1] + row[k]
    return S


@njit(cache=True, fastmath=True)
def _windows(S, w, st):
    """square windows with many hard edges in two crossing directions (0, dots) or in one (1, bars): rows of kind, x, y, angle, how clear"""
    H, W = S.shape[1] - 1, S.shape[2] - 1; out = np.zeros((20000, 5)); n = 0; t = np.zeros(7)
    for y in range(0, H - w + 1, st):
        for x in range(0, W - w + 1, st):
            for k in range(7): t[k] = S[k, y + w, x + w] - S[k, y, x + w] - S[k, y + w, x] + S[k, y, x]
            dev = np.sqrt(max(t[6] / w ** 2 - (t[5] / w ** 2) ** 2, 0.))
            many = t[0] / (2 * dev * dev * w + 1e-6)                         # hard changes of tone from side to side
            if dev < 2.5 or many < 2.2: continue
            two, four = np.hypot(t[1], t[2]) / t[0], np.hypot(t[3], t[4]) / t[0]; k = -1
            if four > .36 and two < .42: k = 0; ang = np.arctan2(t[4], t[3]) / 4; v = four - two
            elif two > .75 and many > 6: k = 1; ang = np.arctan2(t[2], t[1]) / 2; v = two
            if k >= 0 and n < len(out): out[n, 0] = k; out[n, 1] = x; out[n, 2] = y; out[n, 3] = ang; out[n, 4] = v; n += 1
    return out[:n]


def fields(g, probe=None, most=670):
    """dot fields and barcodes: windows of many sizes, then a close look at the clearest of each size"""
    found = []; H, W = g.shape; S = _edges(g.astype(np.float32))
    for w in (18, 26, 38, 54, 78, 112, 160, 230, 330, 470, 670):
        if w > min(H, W, most): break
        A = _windows(S, w, max(2, w // 5))
        for kind, name in enumerate(('dots', 'bars')):
            P = A[A[:, 0] == kind]; P = P[np.argsort(-P[:, 4])[:300]]; close = 0
            for _, x, y, t, _ in P:
                x, y = int(x), int(y)
                if any(k == name and abs(x + w / 2 - X) < z * .6 and abs(y + w / 2 - Y) < z * .6 for X, Y, z, k, _ in found): continue
                eta, cut, a0, b0 = _halves(g[y:y + w:max(1, w // 36), x:x + w:max(1, w // 36)])
                if eta < (.6 if kind else .66) or b0 - a0 < 7 or close > 70: continue
                close += 1; c0, s0 = np.cos(t), np.sin(t); mid = np.array([x + w / 2, y + w / 2]) - .5; k = 128 / w if w > 110 else 1 if w > 50 else 2
                q = patch(g, mid - w / 2 * np.array([c0 - s0, s0 + c0]), np.array([c0, s0]), np.array([-s0, c0]), w, w, k).astype(np.float32); v = (_bars if kind else _dots)(q, k, probe)
                if v: found.append((*mid, w, name, v))
    return found


def _same(z):
    """does a field of dots repeat itself when it is moved up or sideways? 1 = a tile, a weave, windows"""
    z = z - z.mean(); z = z / (z.std() + 1e-6); return max(abs(float(np.mean(Z[d:] * Z[:-d]))) for Z in (z, z.T) for d in range(1, len(Z) // 2 + 1))


def _dots(q, k, probe=None):
    n = len(q); eta, t, a, b = _halves(q[::2, ::2]); dark = float((q < t).mean())
    if eta < .68 or not .22 < dark < .78 or b - a < 7: return
    dx, dy = np.abs(np.diff(q, axis=1)), np.abs(np.diff(q, axis=0)); turns = float(min(dx.sum(), dy.sum()) / (b - a) / n)
    if turns < 2.8: return                                                  # changes of tone in every row and every column
    lo = max(1.2 * k, n / 50); cx, mx, px = _comb(dx.sum(0), lo, n / 9.5); cy, my, py = _comb(dy.sum(1), lo, n / 9.5)
    if min(cx, cy) < .2 or abs(np.log(mx / my)) > .15: return
    ix = np.arange(px % mx + .5 + mx / 2, n - .5, mx).astype(int); iy = np.arange(py % my + .5 + my / 2, n - .5, my).astype(int); s = q if mx < 4 else cv2.blur(q, (int(mx / 3) | 1,) * 2); B = s[np.ix_(iy, ix)] > t
    if min(B.shape) < 10: return
    flips = float(min((B[1:] != B[:-1]).mean(), (B[:, 1:] != B[:, :-1]).mean())); same = _same(np.where(B, 1., -1.)); lines = min(len(np.unique(B, axis=0)) / len(B), len(np.unique(B.T, axis=0)) / B.shape[1])
    fit = float(np.abs(s[np.ix_(iy, ix)] - np.where(B, b, a)).mean() / (b - a)); v = dict(eta=eta, turns=turns, cx=min(cx, cy), cy=max(cx, cy), flips=flips, same=same, lines=lines, fit=fit, n=min(B.shape), dark=dark, tone=b - a)
    if probe is not None: probe.append((q, B, v))
    clear = min(.3 + .1 * max(0, (mx + my) / 2 / max(k, 1) - 1.6), .58)       # big dots have sharp edges on a sharp grid, tiny ones less
    if eta < .74 or min(cx, cy) < clear or cx + cy < max(.76, 2.1 * clear) or not .2 < flips < .7 or same > .55 or lines < .6 or fit > .2 or turns < 3.2: return      # a pattern that repeats is a tile or a weave, not a code
    return 'dot field like a code (%d x %d fields)' % B.shape[::-1]


def _bars(q, k, probe=None):
    n = len(q); p = q.mean(0); eta, t, a, b = _halves(p)
    if eta < .7 or b - a < 7 or q.std(0).mean() > .25 * (b - a): return     # every row is the same row
    up = p > t; runs = np.diff(np.flatnonzero(np.r_[True, up[1:] != up[:-1], True]))[1:-1] / k
    if len(runs) < 13: return
    big = np.flatnonzero(np.r_[True, runs > 7 * np.percentile(runs, 25), True]); i = int(np.argmax(np.diff(big))); a1, b1 = big[i], big[i + 1] - 1; x = np.flatnonzero(up[1:] != up[:-1]) + 1; runs = runs[a1:b1]       # the longest piece without a wide gap
    if len(runs) < 13: return
    p, up = p[x[a1] - 1:x[b1] + 2], up[x[a1] - 1:x[b1] + 2]; n = len(p); c, m, _ = _comb(np.abs(np.diff(p)), max(1.2 * k, n / 110), n / 12); r = runs * k / m; off = float(np.abs(r - np.maximum(1, np.round(r))).mean()); kinds = len(np.unique(np.clip(np.round(r), 1, 5)))
    z = np.where(up, 1., -1.); z -= z.mean(); s = np.correlate(z, z, 'full')[n:]; s = s / (z @ z) / (1 - np.arange(1, n) / n); far = s[int(3 * m):n // 2]; same = float(far.max()) if len(far) else 0.
    if probe is not None: probe.append(dict(bars=len(runs), comb=c, off=off, kinds=kinds, top=float(r.max()), same=same, eta=eta, rows=float(q.std(0).mean() / (b - a)), tone=b - a))
    if c < .4 or kinds < 3 or off > .25 or r.max() > 7 or same > .72: return     # even stripes: a grille, corrugated sheet
    return 'barcode (%d bars and gaps)' % len(runs)


# ---- small printed labels: dots of 1 to 2 pixels, too fine for a grid (a parts label in a car's engine picture, 28 Dec 2026)

@njit(cache=True)
def _line(g, s, a, p, q):
    """changes along a row (s < 2) or a column, and from it to the one before"""
    u = 0.; v = 0.
    if s < 2:
        for x in range(p, q): u += abs(g[a, x] - g[a, x - 1]); v += abs(g[a, x] - g[a - 1, x])
    else:
        for y in range(p, q): u += abs(g[y, a] - g[y - 1, a]); v += abs(g[y, a] - g[y, a - 1])
    return u, v


@njit(cache=True)
def _grow(g, cx, cy, most, part):
    """from a busy place outwards until all four sides are calm: x0, y0, x1, y1, all calm?"""
    H, W = g.shape; x0, x1, y0, y1 = max(cx - 5, 1), min(cx + 6, W - 1), max(cy - 5, 1), min(cy + 6, H - 1); done = [False] * 4; r = 0.; c = 0.
    for y in range(y0, y1): u, v = _line(g, 0, y, x0, x1); r += u; c += v
    while True:
        end = True
        for s in range(4):
            if done[s]: continue
            a = (y0 - 1, y1, x0 - 1, x1)[s]; n = (y1 - y0) * (x1 - x0)
            if a < 1 or a >= (H if s < 2 else W) - 1 or y1 - y0 > most or x1 - x0 > most: return x0, y0, x1, y1, False
            u, v = _line(g, s, a, x0, x1) if s < 2 else _line(g, s, a, y0, y1)
            if u / (x1 - x0 if s < 2 else y1 - y0) < part * (r if s < 2 else c) / n: done[s] = True; continue
            end = False
            if s < 2: r += u; c += v
            else: c += u; r += v
            if s == 0: y0 -= 1
            elif s == 1: y1 += 1
            elif s == 2: x0 -= 1
            else: x1 += 1
        if end: return x0, y0, x1, y1, True


def _block(e):
    """the longest piece without a calm line in it"""
    r = np.flatnonzero(np.diff(np.r_[0, (e > .33 * np.median(e[e >= np.median(e)])).astype(int), 0])); i = int(np.argmax(r[1::2] - r[::2])); return r[2 * i], r[2 * i + 1]


def _again(z):
    """does it come back after its first change? 1 = tiles, a weave, a grille"""
    z = (z - z.mean()) / (z.std() + 1e-6); best = 0.
    for Z in (z, z.T) if z.ndim > 1 else (z,):
        c = [float(np.mean(Z[d:] * Z[:-d])) for d in range(1, len(Z) * 2 // 3)]; i = next((k for k, v in enumerate(c) if v < .25), None)
        if i is None: return 1.
        best = max([best] + c[i:])
    return best


@njit(cache=True)
def _long(e):
    """_block for _area"""
    m = np.median(e); t = .33 * np.median(e[e >= m]); best = 0; at = 0; n = 0
    for i in range(len(e)):
        n = n + 1 if e[i] > t else 0
        if n > best: best = n; at = i + 1 - n
    return at, at + best


@njit(cache=True)
def _area(g, x, y, part):
    """the first half of _fine: the place, and 0 = nothing there, 1 = cannot be a code (the quick measures against the limits of _is_code, with a little room), 2 = look closer"""
    H, W = g.shape; x0, y0, x1, y1, ok = _grow(g, x, y, 110, part)
    for i in range(3 if ok else 0):
        e = np.zeros(y1 - y0)
        for r in range(y0, y1):
            for c in range(x0, x1): e[r - y0] += abs(g[r, c] - g[r, c - 1])
        a, b = _long(e)
        if b - a < 13: break
        y0, y1 = y0 + a, y0 + b; e = np.zeros(x1 - x0)
        for r in range(y0, y1):
            for c in range(x0, x1): e[c - x0] += abs(g[r, c] - g[r - 1, c])
        a, b = _long(e)
        if b - a < 13: break
        x0, x1 = x0 + a, x0 + b
    h, w = y1 - y0, x1 - x0; box = (x0, y0, x1, y1)
    if not ok or min(h, w) < 13 or max(h, w) > 7 * min(h, w) or y1 >= H or x1 >= W: return 0, box
    lo = hi = g[y0, x0]; dx = 0.; dy = 0.
    for r in range(y0, y1):
        for c in range(x0, x1):
            v = g[r, c]; lo = min(lo, v); hi = max(hi, v)
            if c > x0: dx += abs(v - g[r, c - 1])
            if r > y0: dy += abs(v - g[r - 1, c])
    if hi - lo < 14: return 0, box
    N = np.zeros(1025, np.int64); k = 1024 / (hi - lo); q = 0; a = -1; b = -1
    for r in range(y0, y1):
        for c in range(x0, x1): N[int((g[r, c] - lo) * k)] += 1
    for i in range(1025):
        q += N[i]
        if a < 0 and q > .08 * (h * w - 1): a = i
        if b < 0 and q > .92 * (h * w - 1): b = i; break
    t = (b - a) / k; low = lo + a / k
    if t < 13: return 0, box
    dx /= t; dy /= t; a_, b_ = dx / (h * (w - 1)), dy / (w * (h - 1))
    if min(dx / h, dy / w) <= 2.9 or max(a_, b_) <= .184 or min(a_, b_) <= .077: return 1, box
    plain = 0
    for z in (g[y0 - 1, x0:x1].copy(), g[y1, x0:x1].copy(), g[y0:y1, x0 - 1].copy(), g[y0:y1, x1].copy()):
        m = (np.median(z) - low) / t; plain += m > .76 or m < .24
        if z.std() / t >= .375 or m - 1 >= .52 or -m >= .52: return 1, box
    return 1 if plain < 2 else 2, box


def _fine(g, x, y, part=.38, quick=True):
    """a small field of fine dots around x, y: (its middle, its size, its measures)"""
    H, W = g.shape
    if quick:
        k, box = _area(g, x, y, part)
        if k < 2: return (None, False)[k], box
    x0, y0, x1, y1, ok = _grow(g, x, y, 110, part)
    for i in range(3 if ok else 0):                                         # a calm line inside: text above the code, a bar beside it
        a, b = _block(np.abs(np.diff(g[y0:y1, x0 - 1:x1], axis=1)).mean(1))
        if b - a < 13: break
        y0, y1 = y0 + a, y0 + b; c, d = _block(np.abs(np.diff(g[y0 - 1:y1, x0:x1], axis=0)).mean(0))
        if d - c < 13: break
        x0, x1 = x0 + c, x0 + d
    box = x0, y0, x1, y1; h, w = y1 - y0, x1 - x0
    if not ok or min(h, w) < 13 or max(h, w) > 7 * min(h, w) or y1 >= H or x1 >= W: return None, box
    q = g[y0:y1, x0:x1]; lo, hi = np.percentile(q, (8, 92)); t = float(hi - lo)
    if t < 14: return None, box
    dx, dy = np.abs(np.diff(q, axis=1)) / t, np.abs(np.diff(q, axis=0)) / t; rows, cols = dx.mean(1), dy.mean(0); side = [g[y0 - 1, x0:x1], g[y1, x0:x1], g[y0:y1, x0 - 1], g[y0:y1, x1]]; tone = [(float(np.median(s)) - lo) / t for s in side]
    m = cv2.blur(q, (5, 5)); s = np.sqrt(np.maximum(cv2.blur(q * q, (5, 5)) - m * m, 0))[2:-2, 2:-2] / (q.std() + 1e-6)
    if min(np.median(rows), np.median(cols)) <= 0: return None, box
    A = dx[1:] + dy[:, 1:]; a, b = max(4, int(.28 * h)), max(4, int(.28 * w)); corner = float(min(A[i][:, j].mean() for i in (np.s_[:a], np.s_[-a:]) for j in (np.s_[:b], np.s_[-b:])) / A.mean()); z = np.where(q > (lo + hi) / 2, 1., -1.); dark = float((z < 0).mean()); far = [[float((Z[d:] * Z[:-d]).mean() - Z.mean() ** 2) / max(1 - Z.mean() ** 2, .05) for d in (2, 3, 4, 5)] for Z in (z, z.T)]
    return dict(corner=corner, dark=dark, near=max(far[0][1], far[1][1]), near2=min(far[0][1], far[1][1]), low5=min(far[0] + far[1]), mid=float(((q > lo + .3 * t) & (q < hi - .3 * t)).mean()), w=w, h=h, tone=t, turns=min(float(dx.sum(1).mean()), float(dy.sum(0).mean())), more=max(float(dx.mean()), float(dy.mean())), less=min(float(dx.mean()), float(dy.mean())), gap=float(min(np.percentile(rows, 8) / np.median(rows), np.percentile(cols, 8) / np.median(cols))),
                calm=max(float(s_.std()) for s_ in side) / t, plain=sum(a > .78 or a < .22 for a in tone), out=max(max(tone) - 1, -min(tone)), low=float(np.percentile(s, 5)), flat=float((s < .35).mean()), spread=float(m[2:-2, 2:-2].std() / (q.std() + 1e-6)), same=_again(np.where(q > np.median(q), 1., -1.))), box


# one score out of all measures, fitted on 216 made-up labels against 250 of our own pictures, tried on the part it had not seen: 96 of 100 labels are over .7, and 6 of the 250 pictures; the real label has 3.2
SCORE = dict(gap=9.908, calm=-15.455, more=8.524, less=1.941, corner=3.801, same=-8.767, spread=10.487, low=12.459, near2=-8.108, near=8.639, mid=10.789, plain=-.174)


def _is_code(v):
    """2 = a code, 1 = maybe one (small letters, nets and icons come close), 0 = no"""
    if not (v['corner'] > .45 and v['same'] < .5 and v['gap'] > .42 and v['calm'] < .36 and v['plain'] > 1 and v['out'] < .5 and v['turns'] > 3 and v['more'] > .19 and v['less'] > .08 and v['flat'] < .05 and v['low'] > .4 and v['spread'] < .6): return 0
    s = sum(k * v[n] for n, k in SCORE.items()) - 19.244 * abs(v['dark'] - .5) + 4.79 * np.log(v['turns']) - 29.119; return 2 if s > .7 and min(v['w'], v['h']) > 14 else int(s > -.5)       # smaller than 15 pixels: letters look the same, so only a LOOK


@njit(cache=True)
def _stripes(p, wide):
    """the first half of _strip: how far the same bars go, or zeros"""
    H, n = p.shape; x0, x1, y0, y1 = n // 2 - 9, n // 2 + 10, H // 2 - 3, H // 2 + 4; m = np.zeros(n); e = np.zeros(n - 1)
    for _ in range(3):
        for x in range(n):
            m[x] = 0.
            for y in range(y0, y1): m[x] += p[y, x]
            m[x] /= y1 - y0
        for x in range(n - 1): e[x] = abs(m[x + 1] - m[x])
        big = .3 * np.sort(e[x0:x1])[-((x1 - x0 + 2) // 3):].mean()
        while x0 > 8 and e[x0 - wide:x0].max() > big: x0 -= 1
        while x1 < n - 8 and e[x1:x1 + wide].max() > big: x1 += 1
        far = np.flatnonzero(e[x0:x1] > big)
        if len(far) == 0: return 0, 0, 0, 0
        x0, x1 = x0 + far[0], x0 + far[-1] + 2; z = m[x0:x1] - m[x0:x1].mean(); zz = (z * z).sum(); a, b = y0, y1
        def same(y):
            q = 0.; u = 0.; v = 0.
            for x in range(x0, x1): q += p[y, x]
            q /= x1 - x0
            for x in range(x0, x1): k = p[y, x] - q; u += k * z[x - x0]; v += k * k
            return u > .72 * np.sqrt(v * zz) + 1e-6
        while a > 0 and same(a - 1): a -= 1
        while b < H and same(b): b += 1
        y0, y1 = max(a, 1), min(b, H - 1)
    return x0, x1, y0, y1


def _strip(p, wide, probe=None):
    """a small barcode through the middle of a patch, bars upright, no gap wider than `wide`: (from, to, rows, how many, sure?) or None"""
    n = p.shape[1]; x0, x1, y0, y1 = _stripes(p, wide)
    q = p[y0:y1, x0:x1]
    if y1 - y0 < 9 or x1 - x0 < 30 or x0 < 7 or x1 > n - 7 or y0 <= 1 or y1 >= len(p) - 1: return
    m = q.mean(0); lo, hi = np.percentile(m, (8, 92)); t = float(hi - lo)
    if t < 14: return
    up = m > (lo + hi) / 2; runs = np.diff(np.flatnonzero(np.r_[True, up[1:] != up[:-1], True])); left, right = p[y0 + 1:y1 - 1, x0 - 4:x0 - 1], p[y0 + 1:y1 - 1, x1 + 1:x1 + 4]
    z = [k - k.mean() for k in np.array_split(q[1:-1], 4)]; z = [k.mean(0) - k.mean() for k in z]; z = [k / (np.linalg.norm(k) + 1e-6) for k in z]; ends = min(float(z[i] @ z[j]) for i, j in ((0, 3), (0, 2), (1, 3)))        # are the upper and the lower rows the same bars? letters are not
    v = dict(ends=ends, w=x1 - x0, h=y1 - y0, tone=t, runs=len(runs), uneven=float(runs.std() / runs.mean()), top=float(runs.max() / np.median(runs)), same=_again(np.where(up, 1., -1.)), rows=float(q.std(0).mean() / t), quiet=max(float(left.std()), float(right.std())) / t, sides=abs(float(left.mean() - right.mean())) / t); 
    if probe is not None: probe.append(v)
    if 24 <= v['runs'] <= 110 and .4 < v['uneven'] < .85 and v['top'] < 6 and v['same'] < .55 and v['rows'] < .16 and v['quiet'] < .16 and v['w'] / v['runs'] < 6 and v['ends'] > .8: return x0, x1, y0, y1, len(runs), v['ends'] > .92


def labels(g, probe=None):
    """small rectangles full of fine dots, and small barcodes: [(x, y, width, kind, what)]"""
    out = []; H, W = g.shape
    if min(H, W) < 40: return out
    g = np.ascontiguousarray(g, np.float32); dx, dy = cv2.Sobel(g, cv2.CV_32F, 1, 0, ksize=1) / 2, cv2.Sobel(g, cv2.CV_32F, 0, 1, ksize=1) / 2; blur = lambda x: cv2.blur(x, (7, 7)); a, c, d, m = blur(dx * dx), blur(dy * dy), blur(dx * dy), blur(g); sd = np.sqrt(np.maximum(blur(g * g) - m * m, 0)) + 1e-6
    r = np.sqrt((a - c) ** 2 / 4 + d * d); l1, l2 = (a + c) / 2 + r, np.maximum((a + c) / 2 - r, 0); m2 = np.maximum(dx * dx + dy * dy, 1e-3); c4, s4 = ((dx * dx - dy * dy) ** 2 - 4 * (dx * dy) ** 2) / m2, 4 * (dx * dx - dy * dy) * dx * dy / m2
    wide = lambda x: cv2.blur(x, (13, 13)); M_ = wide(g); S_ = 2.4 * np.sqrt(np.maximum(wide(g * g) - M_ * M_, 0)) + 1e-6; ax, ay = wide(np.abs(np.diff(g, axis=1, prepend=g[:, :1]))) / S_, wide(np.abs(np.diff(g, axis=0, prepend=g[:1]))) / S_     # changes per pixel: a code has far more than a photo
    C4, S4, M4 = (cv2.blur(z, (29, 29)) for z in (c4, s4, m2)); D2, X2 = cv2.blur(dx * dx - dy * dy, (13, 13)), cv2.blur(2 * dx * dy, (13, 13)); lively = np.hypot(ax, ay); s5 = cv2.blur(g, (5, 5)); s5 = np.sqrt(np.maximum(cv2.blur(g * g, (5, 5)) - s5 * s5, 0)); even = cv2.erode(s5, np.ones((7, 7), np.uint8)) * 2.4 / S_       # no calm spot inside
    near = cv2.erode(sd, np.ones((45, 45), np.uint8))
    def turned(x, y, t, h=80, v=80):
        co, si = np.cos(t), np.sin(t); M = np.array([[co, -si, x - h * co + v * si], [si, co, y - h * si - v * co]]); return M, cv2.warpAffine(g, M, (2 * h + 1, 2 * v + 1), flags=cv2.INTER_LINEAR | cv2.WARP_INVERSE_MAP, borderMode=cv2.BORDER_REPLICATE)
    for kind, mask, part, k in (('dots', np.sqrt(l2) > .33 * sd, .93, 9), ('bars', (l2 < .12 * l1) & (np.sqrt(l1) > .3 * sd), .95, 4)):
        good = (lively > .28) & (np.minimum(ax, ay) > .09) & (even > .5) if kind == 'dots' else lively > .15       # measured on 240 made-up labels: every one is above this
        ys, xs = np.nonzero((cv2.blur((mask & (sd > 5)).astype(np.float32), (k, k)) > part) & good); k = (lively * even if kind == 'dots' else l1 / sd ** 2)[ys, xs]; t = sd[ys, xs]; o = np.stack([np.argsort(-z, kind='stable') for z in (k, k * t, k * (1 - near[ys, xs] / t))], 1).ravel();        # the liveliest, the strongest, and those with a calm edge near them: on a grainy ground every pixel looks like a code
        xs, ys = xs[o], ys[o]; o = np.sort(np.unique(ys // 3 * W + xs // 3, return_index=True)[1])[:30000]; xs, ys = xs[o], ys[o]       # one of each 3 x 3 pixels, the clearest first
        if kind == 'bars' and len(xs):                                      # three short lines across each place: many changes, and the same on all three
            t = np.arctan2(X2[ys, xs], D2[ys, xs])[:, None] / 2; u = np.arange(-28, 29)[None]; L = [cv2.remap(g, (xs[:, None] + u * np.cos(t) - v * np.sin(t)).astype(np.float32), (ys[:, None] + u * np.sin(t) + v * np.cos(t)).astype(np.float32), cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE) for v in (-3, 0, 3)]
            z = [l - l.mean(1, keepdims=True) for l in L]; z = [l / (np.sqrt((l * l).sum(1, keepdims=True)) + 1e-6) for l in z]; m = L[0] + L[1] + L[2]; up = m > (np.percentile(m, 15, axis=1) + np.percentile(m, 85, axis=1))[:, None] / 2
            o = ((z[0] * z[1]).sum(1) > .7) & ((z[2] * z[1]).sum(1) > .7) & ((up[:, 1:] != up[:, :-1]).sum(1) >= 6); xs, ys = xs[o], ys[o]
        seen = np.zeros((H, W), bool); n = 0
        for x, y in zip(xs.tolist(), ys.tolist()):
            if seen[y, x]: continue
            seen[max(y - 2, 0):y + 3, max(x - 2, 0):x + 3] = True
            if n > 800: break                                                # only the slow looks count
            if any(abs(x - X) + abs(y - Y) < w * .8 for X, Y, w, _, t in out if t[0] != 'm'): continue
            if kind == 'bars':
                n += 1; t = float(np.arctan2(X2[y, x], D2[y, x]) / 2); _, p = turned(x, y, t, 230, 10); q = [_stripes(p, k) for k in (7, 4)]
                if not any(b - a >= 9 and d - c >= 30 and c >= 7 and d <= 454 for c, d, a, b in q): seen[max(y - 4, 0):y + 5, max(x - 4, 0):x + 5] = True; continue       # less than 9 rows, or too short
                M, p = turned(x, y, t, 230, 70); v = _strip(p, 7, probe) or _strip(p, 4, probe)
                if not v: seen[max(y - 4, 0):y + 5, max(x - 4, 0):x + 5] = True      # the same bars a few pixels on: the same answer
                if v: q = M @ np.array([(v[0] + v[1]) / 2, (v[2] + v[3]) / 2, 1]); out.append((float(q[0]), float(q[1]), v[1] - v[0], 'bars', ('small barcode (%d bars and gaps)' if v[5] else 'maybe a tiny barcode (%d bars and gaps)') % v[4])); 
                continue
            v, (x0, y0, x1, y1) = _fine(g, x, y, quick=probe is None); mid = (x0 + x1) / 2, (y0 + y1) / 2
            if v and _is_code(v) > 1: seen[y0:y1, x0:x1] = True
            n += v is not None
            if not v or _is_code(v) < 2:
                first = v and _is_code(v); C, D = float(C4[y, x]), float(S4[y, x]); t = np.arctan2(D, C) / 4
                if probe is not None and v: probe.append((mid, v))
                if first: out.append((*mid, max(v['w'], v['h']), 'dots', 'maybe a tiny code (%d x %d pixels)' % (v['w'], v['h'])))
                if np.hypot(C, D) < .2 * float(M4[y, x]) or abs(np.degrees(t)) < 1.2: continue
                n += 1; M, p = turned(x, y, t); v, (x0, y0, x1, y1) = _fine(p, 80, 80, .42, probe is None); mid = tuple(float(z) for z in M @ np.array([(x0 + x1) / 2, (y0 + y1) / 2, 1]))
                if not (v and _is_code(v)): continue
            if probe is not None: probe.append((mid, v))
            out.append((*mid, max(v['w'], v['h']), 'dots', ('small label full of fine dots, like a printed code (%d x %d pixels)' if _is_code(v) > 1 else 'maybe a tiny code (%d x %d pixels)') % (v['w'], v['h'])))
    keep = []
    for o in sorted(out, key=lambda o: (o[4][0] == 'm', -o[2])):              # the sure ones first, each place once
        if not any(abs(o[0] - k[0]) + abs(o[1] - k[1]) < max(o[2], k[2]) for k in keep): keep.append(o)
    return keep


def tiny(g, probe=None):
    """the smallest codes, 8 to 24 pixels: the dots have run together to a mottled square of middle grey, alone on a calm ground: [(x, y, width, what)]"""
    out = []; G = np.clip(g, 0, 255).astype(np.uint8); H, W = G.shape
    for z in (G, 255 - G):                                                  # lighter than its ground, darker than its ground
        for t in range(24, 232, 16):
            n, _, st, _ = cv2.connectedComponentsWithStats((z > t).astype(np.uint8), connectivity=4); x, y, w, h, a = st[1:].T
            for x, y, w, h, a in st[1:][(np.minimum(w, h) >= 8) & (np.maximum(w, h) <= 24) & (np.maximum(w, h) <= 1.35 * np.minimum(w, h)) & (a >= .88 * w * h) & (x > 2) & (y > 2) & (x + w < W - 2) & (y + h < H - 2)].tolist():
                if any(abs(x + w / 2 - o[0]) + abs(y + h / 2 - o[1]) < 6 for o in out): continue
                q = z[y + 1:y + h - 1, x + 1:x + w - 1].astype(np.float32); r = z[y - 3:y + h + 3, x - 3:x + w + 3].astype(np.float32); r = np.r_[r[0], r[-1], r[1:-1, 0], r[1:-1, -1]]; lo = float(np.median(r)); up = float(np.median(q)) - lo
                if up < 40 or q.min() < lo + .1 * up: continue
                dx, dy = np.diff(q, axis=1), np.diff(q, axis=0); v = dict(w=w, h=h, up=up, calm=float((np.abs(r - lo) < 14).mean()), dx=float(np.abs(dx).mean()), dy=float(np.abs(dy).mean()), tx=float((dx[:, 1:] * dx[:, :-1] < 0).mean()), ty=float((dy[1:] * dy[:-1] < 0).mean()), top=float(np.percentile(q, 95) - lo) / up, x=x, y=y)
                if probe is not None: probe.append(v)
                v['one'] = float((np.abs(q - np.median(q)) < 9).mean())           # one tone nearly everywhere: a button
                if v['calm'] > .6 and v['one'] < .7 and min(v['dx'], v['dy']) > 5 and min(v['tx'], v['ty']) > .2: out.append((x + w / 2, y + h / 2, max(w, h), 'maybe a tiny code (%d x %d pixels)' % (w, h)))
    return out


def spots(g):
    """small busy places, 5 to 90 pixels, with calm around them: only these are worth a look at 2x (a code under 15 pixels, a small barcode)"""
    H, W = g.shape; e = np.zeros_like(g); e[:, 1:] += np.abs(np.diff(g, axis=1)); e[1:] += np.abs(np.diff(g, axis=0)); out = []
    for t in (8, 16, 32):                                                   # on a grainy ground only the stronger edges stand out
        m = cv2.morphologyEx((cv2.blur(e, (3, 3)) > t).astype(np.uint8), cv2.MORPH_CLOSE, np.ones((3, 3), np.uint8)); _, _, st, _ = cv2.connectedComponentsWithStats(m, connectivity=8)
        for x, y, w, h, a in st[1:][(st[1:, 2:4].min(1) >= 6) & (st[1:, 2:4].min(1) <= 34) & (st[1:, 2:4].max(1) <= 100) & (st[1:, 4] >= .6 * st[1:, 2] * st[1:, 3])].tolist():
            if not any(abs(x - a) + abs(y - b) + abs(w - c) + abs(h - d) < 12 for a, b, c, d in out): out.append((x, y, w, h))
    return sorted(out, key=lambda o: -o[2] * o[3])[:120]


def twice(g):
    """those places at double size: [(what, x, y, width)]"""
    out = []
    for x, y, w, h in spots(g):
        a, b = max(x - 12, 0), max(y - 12, 0); q = np.ascontiguousarray(cv2.resize(g[b:y + h + 12, a:x + w + 12], None, fx=2, fy=2, interpolation=cv2.INTER_CUBIC))
        for X, Y, z, kind, what in labels(q) + fields(q, most=112): out.append([what + ', at double size', a + X / 2, b + Y / 2, z / 2])
        for s, o, d1, d2, n, what in code_squares(q, turns=(0,)): c = o + (d1 + d2) / 2; out.append([what, a + c[0] / 2, b + c[1] / 2, np.hypot(*d1) * n / (n - 7) / 2])
    return out


def codes(img):
    """[(what, x, y, width)] of everything that looks like a code, in every layer"""
    out = []
    for name, g in layers(img):
        for s, p, d1, d2, n, what in code_squares(g): c = p + (d1 + d2) / 2; out.append((what, *c, np.hypot(*d1) * n / (n - 7), name))
        for x, y, w, kind, what in fields(g): out.append((what, x, y, w, name))
        if name in ('picture', 'see-through part'): out += [(what, x, y, w, name) for x, y, w, what in tiny(g)] + ([(*o, name) for o in twice(g)] if max(g.shape) < 1100 else [])
        for f in (1, .5):                                                   # as it is, and at half size; a label is never printed in one colour channel only
            if name in ('picture', 'see-through part'): out += [(what, x / f, y / f, w / f, name) for x, y, w, kind, what in labels(g if f == 1 else cv2.resize(g, None, fx=f, fy=f, interpolation=cv2.INTER_AREA))]
    keep = []
    for o in sorted(out, key=lambda o: o[0][0] == 'm'):                     # 'maybe' last
        if not any(abs(o[1] - k[1]) + abs(o[2] - k[2]) < max(o[3], k[3]) for k in keep): keep.append(o)
    return keep


# ---------------------------------------------------------------- words

BRANDS = '''toyota lexus honda acura nissan infiniti datsun mazda subaru mitsubishi suzuki isuzu daihatsu hino hyundai genesis kia ssangyong bmw mercedes benz maybach amg ams audi volkswagen porsche opel
ferrari lamborghini maserati alfaromeo fiat lancia pagani abarth bugatti renault peugeot citroen alpine bentley rollsroyce jaguar landrover rangerover astonmartin mclaren lotus koenigsegg volvo saab skoda polestar
ford chevrolet corvette camaro mustang dodge chrysler jeep cadillac buick pontiac tesla lucid rivian hummer byd geely chery greatwall haval foton dongfeng wuling changan yamaha kawasaki ducati harley vespa ktm scania kenworth peterbilt
supra skyline gtr impreza lancer civic corolla hilux fortuner alphard vellfire crown probox chaser silvia fairlady huracan aventador countach urus chiron veyron cayenne carrera panamera nismo mugen trd sti spoon tomei hks greddy rays volkracing enkei advan bbs ozracing vossen
brembo akebono endless apracing alcon michelin bridgestone pirelli goodyear dunlop yokohama continental hankook kumho toyo nitto falken firestone maxxis cooper nexen recaro sparco momo bride takata nardi alpina brabus mansory novitec akrapovic borla magnaflow bilstein ohlins eibach garrett borgwarner bosch denso ngk castrol mobil motul shell totalenergies caltex chevron petronas gulf esso texaco pioneer kenwood alpine clarion harman kardon bose burmester jbl
apple iphone samsung galaxy huawei xiaomi oppo vivo realme oneplus nokia sony google android microsoft windows intel nvidia panasonic toshiba hitachi philips lenovo asus acer dell canon nikon
facebook instagram tiktok youtube telegram discord whatsapp viber twitter snapchat twitch messenger wechat netflix spotify roblox robux minecraft fortnite
cocacola pepsi sprite fanta redbull heineken carlsberg tiger starbucks mcdonalds kfc burgerking pizzahut lotteria nestle nescafe adidas nike puma gucci louisvuitton chanel supreme visa mastercard paypal amazon grab uber foodpanda wavemoney kbzpay kbz ayabank telenor ooredoo mytel atom mpt marlboro rolex'''.split()
SITES = r'dis ?cord|you ?tube|tik ?tok|face ?book|insta ?gram|tele ?gram|whats ?app|snap ?chat'; NAMES = 'discord youtube tiktok facebook instagram telegram whatsapp snapchat'.split()
LINK = [(r'h ?t ?t ?p ?s? ?[:/]|https?\b|https?[a-z]', 'a web address'), (r'(?<![a-z])www(?![a-z]*w)|(?<![a-z])www\W', 'a web address'), (r'[a-z0-9]{2,} ?[.,•·] ?(com|net|org|info|xyz|shop|site|online|club|link|biz|app|me|gg|io|tv|mm|co|ly|be|ai|dev)\b(?!\.?[a-z]{3})', 'a web address'),
        (r't ?\. ?me\b|\bt\.me', 'a Telegram link'), (r'(?<![a-z0-9])@ ?[a-z][a-z0-9_.]{2,}|[a-z0-9_.]{3,}@[a-z]', 'an @name'), (SITES, 'a social site')]


def phone(t):
    """a phone number: 8 to 14 digits in one line, not a row of numbers from a dial or a drawn alphabet"""
    for m in re.finditer(r'[+(]?\d[\d \-().]{6,22}\d', t):
        s = m.group(); d = re.sub(r'\D', '', s); parts = [int(x) for x in re.findall(r'\d+', s)]
        if not 8 <= len(d) <= 14 or d in '01234567890123456789' or d in '98765432109876543210' or len(set(d)) < 3: continue
        if sum(int(b) == int(a) + 1 for a, b in zip(d, d[1:])) >= .6 * len(d): continue        # the keys 0 to 9, one misread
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
        if not hit and s > .5 and any(near(w, b) for w in re.findall(r'[a-z]{6,}', low.translate(str.maketrans('061549', 'oolsag'))) for b in NAMES): out.append(('FAIL', 'a social site: "%s"' % t)); hit = True
        if not hit and s > .7 and phone(low): out.append(('FAIL', 'a phone number: "%s"' % t)); hit = True
        flat = re.sub(r'[^a-z]', '', low); one = re.findall(r'[a-z]+', low)
        for b in () if hit else BRANDS:
            if b in one or b == flat or (len(b) > 5 and b in flat): out.append(('LOOK', 'a real name, %s: "%s"' % (b, t))); hit = True; break
            if len(b) > 5 and s > .5 and any(near(o, b) for o in one + [flat] if o not in ('', 'phone', 'phones')): out.append(('LOOK', 'close to a real name, %s: "%s"' % (b, t))); hit = True; break
        if not hit and s > .6 and len(re.sub(r'[\W_]', '', t)) > 1 and not (len(t) < 4 and s < .8): plain.append(t)
    if plain: out.append(('LOOK', 'text: ' + ' | '.join(plain[:14]) + (' ... %d lines' % len(plain) if len(plain) > 14 else '')))
    return out


def near(a, b):
    """one letter different, missing or too much"""
    if abs(len(a) - len(b)) > 1 or a[0] != b[0] and a[-1] != b[-1]: return False
    i = next((k for k in range(min(len(a), len(b))) if a[k] != b[k]), min(len(a), len(b))); return a[i + (len(a) >= len(b)):] == b[i + (len(b) >= len(a)):]


_reader = None


def reader():
    global _reader
    if _reader is None:
        import onnxruntime as rt; make = rt.InferenceSession

        def small(*a, **k): o = rt.SessionOptions(); o.intra_op_num_threads = 2; o.inter_op_num_threads = 1; o.log_severity_level = 3; o.enable_cpu_mem_arena = o.enable_mem_pattern = False; k['sess_options'] = o; return make(*[x for x in a if not isinstance(x, rt.SessionOptions)], **k)
        rt.InferenceSession = small
        from rapidocr_onnxruntime import RapidOCR
        for mod in list(sys.modules.values()):
            if getattr(mod, 'InferenceSession', None) is make and mod is not rt: mod.InferenceSession = small
        _reader = RapidOCR(); rt.InferenceSession = make
    return _reader


def read(img):
    """everything in the picture that looks like writing: [(text, how sure, box)]; under .3 it is a guess"""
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
        p = cv2.copyMakeBorder(p, 24, 24, 24, 24, cv2.BORDER_REPLICATE); r, _ = reader()(p, text_score=0, box_thresh=.5, unclip_ratio=1.6)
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
    say, spots, verdict, H = [], [], 'PASS', img.shape[0]
    lines = read(img) if img[..., :3].std() > .5 or img.ndim == 3 and img.shape[2] == 4 and img[..., 3].std() > .5 else []
    sure = [l[:2] for l in lines if l[1] > .6]; letters = [(l[1], np.array(l[2])) for l in lines]; over = []
    if len(sure) * 2 < len(lines):        # mostly unreadable: car pictures are often stored upside down or mirrored, so read it turned over too (no phone numbers there: rows of keys look like one)
        over = [l for l in read(cv2.flip(img, 0)) if l[1] > .45]; letters += [(l[1], np.array(l[2]) * [1, -1] + [0, H]) for l in over]; over = [l[:2] for l in over]
    for what, x, y, w, layer in codes(img):
        tiny = what.startswith(('small label', 'maybe'))
        if tiny and any(p > (.9 if what[0] == 's' else .7) and b[:, 0].min() - 2 < x < b[:, 0].max() + 2 and b[:, 1].min() - 2 < y < b[:, 1].max() + 2 for p, b in letters): continue        # it reads as letters
        say.append(('LOOK' if 'without dots' in what or what.startswith('maybe') else 'FAIL', '%s at pixel %d, %d, %d wide%s' % (what, x - w / 2, y - w / 2, w, '' if layer == 'picture' else ' (%s)' % layer))); spots.append((float(x), float(y), float(w)))
    say += [(v, 'upside down, ' + w) for v, w in words(over) if not w.startswith('a phone') and (sum(o[1] > .6 for o in over) > len(sure) or not w.startswith('text'))]
    lines = [l for l in lines if l[1] >= .3]; say += words([l[:2] for l in lines])
    for t, s, b in lines:
        if s > .6: b = np.array(b); spots.append((*b.mean(0).tolist(), float(np.ptp(b, 0).max())))
    for v, _ in say: verdict = 'FAIL' if 'FAIL' in (v, verdict) else 'LOOK'
    return verdict, ['(look) ' + s[1] if verdict == 'FAIL' and s[0] == 'LOOK' else s[1] for s in say], spots


def quiet():
    """below normal priority, one processor each: the PC stays usable"""
    warnings.filterwarnings('ignore'); cv2.setNumThreads(1)
    if os.name == 'nt': ctypes.windll.kernel32.SetPriorityClass(ctypes.c_void_p(-1), 0x4000)
    else: os.nice(10)
    boss = multiprocessing.parent_process()
    if boss: threading.Thread(target=lambda: (boss.join(), os._exit(1)), daemon=True).start()      # the check was stopped: its helpers stop too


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


def run(paths, workers=2, show=print):
    """[(name, verdict, what, spots, bytes)]; the same picture twice is looked at once, an approved one not again"""
    ok = json.load(open(OK, encoding='utf-8')) if os.path.exists(OK) else {}; todo, out = {}, []
    for f in gather(paths):
        try: P = pictures(f)
        except Exception as e: out.append((f, 'CANNOT', ['cannot read this file: %s' % e], [], b'')); continue
        for name, b in P: todo.setdefault(hashlib.sha256(b).hexdigest(), []).append((name, b))
    new = {}; me = hashlib.sha256(open(os.path.abspath(__file__), 'rb').read()).hexdigest()[:12]; seen = memory(me)      # the same picture again, the same check: the same answer
    for k, L in todo.items():
        if k in ok: out += [(n, 'PASS', ['looked at on %s: %s' % (ok[k]['date'], ok[k]['reason'])], [], b) for n, b in L]
        elif k in seen:
            out += [(n, *seen[k], b) for n, b in L]
            for n, _ in L: seen[k][0] == 'PASS' or show(seen[k][0], n, '-', '; '.join(seen[k][1]), flush=True)
        else: new[k] = L
    if new:
        with ProcessPoolExecutor(min(workers, len(new)), initializer=quiet) as ex:
            jobs = {ex.submit(job, L[0][0], L[0][1]): L for L in new.values()}; keys = {id(L): k for k, L in new.items()}
            for j in as_completed(jobs):
                _, v, what, spots = j.result()
                if v != 'CANNOT': seen[keys[id(jobs[j])]] = [v, what, spots]
                for n, b in jobs[j]:
                    out.append((n, v, what, spots, b))
                    if v != 'PASS': show(v, n, '-', '; '.join(what), flush=True)
        memory(me, seen)
    return out


def memory(me, add=None):
    """answers of earlier runs of exactly this version of the check (build/, only on this PC)"""
    try: old = json.load(open(SEEN, encoding='utf-8'))
    except (OSError, ValueError): old = {}
    old = old.get('answers', {}) if old.get('check') == me else {}
    if add is not None: old.update(add); t = '%s.%d' % (SEEN, os.getpid()); os.makedirs(os.path.dirname(SEEN), exist_ok=True); json.dump({'check': me, 'answers': old}, open(t, 'w', encoding='utf-8')); os.replace(t, SEEN)
    return old


def sheet(rows, path, size=300, cols=6):
    """the marked pictures on one page, with a red frame round what was found"""
    rows = [r for r in rows if r[1] != 'PASS' and r[4]]; tiles = []
    for n, v, what, spots, b in rows:
        i = cv2.imdecode(np.frombuffer(b, np.uint8), cv2.IMREAD_UNCHANGED)
        if i is None: continue
        i = (i / 257).astype(np.uint8) if i.dtype == np.uint16 else i; i = i if i.ndim == 3 else i[..., None]; a = i[..., 3:] / 255. if i.shape[2] == 4 else 1.; i = (i[..., :3] * a + 90 * (1 - a)).astype(np.uint8); i = i if i.shape[2] == 3 else np.repeat(i, 3, 2); k = size / max(i.shape[:2]); i = cv2.resize(i, None, fx=k, fy=k, interpolation=cv2.INTER_AREA); t = np.full((size + 34, size + 6, 3), 30, np.uint8); t[:i.shape[0], :i.shape[1]] = i
        for x, y, w in spots: cv2.rectangle(t, (int((x - w / 2) * k), int((y - w / 2) * k)), (int((x + w / 2) * k), int((y + w / 2) * k)), (0, 0, 255), 1)
        cv2.putText(t, '%d %s %s' % (len(tiles) + 1, v, os.path.basename(n)[-34:]), (3, size + 13), 0, .38, (255, 255, 255), 1, cv2.LINE_AA); cv2.putText(t, '; '.join(what).encode('ascii', 'replace').decode()[:52], (3, size + 28), 0, .34, (120, 220, 255), 1, cv2.LINE_AA); tiles.append(t)
    if not tiles: return print('nothing to show')
    while len(tiles) % cols: tiles.append(np.zeros_like(tiles[0]))
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True); print('sheet:' if cv2.imwrite(path, np.vstack([np.hstack(tiles[k:k + cols]) for k in range(0, len(tiles), cols)])) else 'COULD NOT WRITE the sheet:', path)


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); a.add_argument('paths', nargs='+'); a.add_argument('--sheet'); a.add_argument('--ok', metavar='REASON'); a.add_argument('--false-alarm', action='store_true'); a.add_argument('--workers', type=int, default=2); a = a.parse_args()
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
