"""upload_check_test.py: proof that upload_check.py finds what it must (27 Dec 2026). Everything planted here is made up and stays in memory.
  python tools/upload_check_test.py [how many of each] [--show out.png]     big squares and small printed labels, 40 of each takes about 5 minutes"""
import glob, os, subprocess, sys, tempfile
import upload_check as u, cv2, numpy as np

ROOT = os.path.dirname(u.HERE); GROUND = ['imports/road_surface/*.png', 'imports/textures/*.png', 'imports/sync/render_weathered/*.png', 'imports/sync/kit_walls/*.png', 'imports/sync/rough/*.png', 'imports/sync/bridge_concrete/*.png']


def code(r, kind):
    """a made-up square: 1 = dark. qr = three corner marks and random dots; matrix = an L, a dotted edge and random dots; bars = a barcode"""
    if kind == 'bars': w = r.integers(1, 5, 41); return np.repeat(np.concatenate([np.full(k, i % 2 == 0) for i, k in enumerate(w)])[None].astype(np.float32), max(24, int(w.sum() * .45)), 0)
    c = int(r.choice([21, 25, 29])) if kind == 'qr' else int(r.integers(12, 23)) // 2 * 2; b = r.integers(0, 2, (c, c)).astype(np.float32)
    if kind == 'qr':
        for y, x in ((0, 0), (0, c - 7), (c - 7, 0)): b[max(0, y - 1):y + 8, max(0, x - 1):x + 8] = 0; b[y:y + 7, x:x + 7] = 1; b[y + 1:y + 6, x + 1:x + 6] = 0; b[y + 2:y + 5, x + 2:x + 5] = 1
    else: b[0] = np.arange(c) % 2 == 0; b[:, -1] = np.arange(c) % 2; b[:, 0] = 1; b[-1] = 1
    return b


def plant(img, r, kind, field=None):
    """the square on a picture: any place, size, angle, contrast; every fourth one light on dark, every fifth in one colour only"""
    b = code(r, kind); b = np.pad(b, 2); m = field or float(np.exp(r.uniform(np.log(1.5), np.log(6)))); h, w = b.shape; H, W = img.shape[:2]; m = min(m, .62 * min(H, W) / max(h, w)); ang = float(r.choice([0, 0, 90, r.uniform(0, 360), r.uniform(0, 360)])); t = np.radians(ang); c, s = np.cos(t) * m, np.sin(t) * m
    R = (abs(w * c) + abs(h * s)) / 2, (abs(w * s) + abs(h * c)) / 2; at = r.uniform(R[0] + 1, W - R[0] - 1), r.uniform(R[1] + 1, H - R[1] - 1); k = 8; M = np.array([[c / k, -s / k, at[0] - (w * c - h * s) / 2], [s / k, c / k, at[1] - (w * s + h * c) / 2]])
    big = cv2.resize(b, None, fx=k, fy=k, interpolation=cv2.INTER_NEAREST); over = 4; M2 = M.copy() * over; M2[:, 2] += over / 2; lay = lambda x: cv2.resize(cv2.warpAffine(x, M2, (W * over, H * over), flags=cv2.INTER_LINEAR), (W, H), interpolation=cv2.INTER_AREA)
    ink, card = lay(big), lay(np.ones_like(big)); gap = float(r.uniform(28, 160)); base = float(np.clip(img.mean() + r.uniform(-30, 30), gap / 2 + 5, 250 - gap / 2)); see = float(r.uniform(.8, 1)); flip = r.random() < .25; v = base + (gap / 2) * (1 - 2 * (ink / np.maximum(card, 1e-3)).clip(0, 1)) * (-1 if flip else 1)
    out = img.astype(np.float32).copy(); ch = [int(r.integers(3))] if r.random() < .2 else [0, 1, 2]
    for q in ch: out[..., q] = out[..., q] * (1 - card * see) + v * card * see
    return np.clip(out, 0, 255).astype(np.uint8), (at[0], at[1], m * max(w, h)), 'field %.1f px, %3.0f wide, %3.0f degrees, contrast %3.0f%s%s' % (m, m * w, ang, gap * see, ', light on dark' if flip else '', ', one colour only' if len(ch) < 3 else '')


def label(r, kind):
    """a made-up parts label, 1 = dark: pdf = rows of words between bars; matrix; bars. No real code: the numbers mean nothing"""
    if kind == 'matrix': return code(r, kind)
    if kind == 'bars': w = r.integers(1, 5, int(r.integers(35, 61))); return np.repeat(np.concatenate([np.full(k, i % 2 == 0) for i, k in enumerate(w)])[None].astype(np.float32), int(r.integers(10, 24)), 0)
    def word():
        k = np.ones(8, int)
        for _ in range(9): k[r.choice(np.flatnonzero(k < 6))] += 1
        return np.concatenate([np.full(m, i % 2 == 0) for i, m in enumerate(k)])
    rows, cols = int(r.integers(7, 16)), int(r.integers(1, 5)); a, b = [1] * 8 + [0, 1, 0, 1, 0, 1, 0, 0, 0], [1] * 7 + [0, 1, 0, 0, 0, 1, 0, 1, 0, 0, 1]
    return np.repeat(np.array([np.concatenate([a] + [word() for _ in range(cols)] + [b]) for _ in range(rows)]).astype(np.float32), int(r.integers(2, 4)), 0)


def stick(img, r, kind):
    """the label on a picture: dots of 1 to 1.8 pixels, turned to any of the four sides (some a little crooked), half of them mirrored, blurred, saved as JPEG"""
    b = np.pad(label(r, kind), 5); m = float(r.uniform(1., 1.8)); h, w = b.shape; H, W = img.shape[:2]; ang = float(r.choice([0, 90, 180, 270])) + float(r.choice([0, 0, 0, r.uniform(-3, 3)])); back = r.random() < .5; b = np.ascontiguousarray(b[:, ::-1] if back else b); t = np.radians(ang); c, s = np.cos(t) * m, np.sin(t) * m
    R = (abs(w * c) + abs(h * s)) / 2, (abs(w * s) + abs(h * c)) / 2; at = r.uniform(R[0] + 1, W - R[0] - 1), r.uniform(R[1] + 1, H - R[1] - 1); k = 6; over = 4; M = np.array([[c / k, -s / k, at[0] - (w * c - h * s) / 2], [s / k, c / k, at[1] - (w * s + h * c) / 2]]) * over; M[:, 2] += over / 2
    big = cv2.resize(b, None, fx=k, fy=k, interpolation=cv2.INTER_NEAREST); lay = lambda x: cv2.resize(cv2.warpAffine(x, M, (W * over, H * over), flags=cv2.INTER_LINEAR), (W, H), interpolation=cv2.INTER_AREA); ink, card = lay(big), lay(np.ones_like(big)); blur = float(r.uniform(0, .6)); ink = cv2.GaussianBlur(ink, (0, 0), blur) if blur > .2 else ink
    gap = float(r.uniform(60, 170)); base = float(r.uniform(gap + 20, 245)); neg = r.random() < .2; v = 255 - base + gap * ink if neg else base - gap * ink; out = img.astype(np.float32) * (1 - card[..., None]) + v[..., None] * card[..., None]
    out = cv2.imdecode(cv2.imencode('.jpg', np.clip(out, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, int(r.integers(70, 96))])[1], 1); return out, (*at, 2 * R[0], 2 * R[1]), 'dots of %.1f px, %d x %d, %d degrees, contrast %d%s%s' % (m, 2 * R[0], 2 * R[1], ang, gap, ', mirrored' if back else '', ', light on dark' if neg else '')


def speck(img, r):
    """a code of 9 to 14 pixels, as on the warning labels of a dashboard: its dots have run together to a mottled grey square on a calm dark or light ground"""
    w = int(r.integers(9, 15)); h = w + int(r.integers(-1, 2)) * (w > 9); H, W = img.shape[:2]; x, y = int(r.integers(30, W - 50)), int(r.integers(30, H - 50)); out = img.copy(); dark = r.random() < .6; out[y - 20:y + h + 20, x - 26:x + w + 20] = 9 if dark else 242
    out[y:y + h, x:x + w] = np.clip(r.uniform(105, 145) + cv2.GaussianBlur(r.uniform(-75, 75, (h, w)).astype(np.float32), (0, 0), .5), 0, 255)[..., None]; out = cv2.imdecode(cv2.imencode('.jpg', out, [cv2.IMWRITE_JPEG_QUALITY, 92])[1], 1); return out, (x + w / 2, y + h / 2), '%d x %d pixels on a %s ground' % (w, h, 'dark' if dark else 'light')


def sure(img): return [o for o in u.codes(img) if not o[0].startswith('maybe')]     # a 'maybe' is only a LOOK: here it counts as missed


def main(n=20, show=None):
    cv2.setNumThreads(1); r = np.random.default_rng(27); r2 = np.random.default_rng(28); files = sorted(f for g in GROUND for f in glob.glob(os.path.join(ROOT, g)) if os.path.getsize(f) > 90000); bad = 0; tiles = []
    for f in ('plate5_color3.png', 'plate_color3.png'):
        p = os.path.join(ROOT, 'build', 'plate5', 'never_upload', f)
        if os.path.exists(p): c = sure(cv2.imread(p, -1)); bad += not c; print('found ' if c else 'MISSED', f, c[0][0] if c else '', flush=True)
    p = os.path.join(ROOT, 'build', 'upload_check_proof', 'focus_engine_old.png')
    if os.path.exists(p):                                                   # a real label in a car's engine picture, as it is, upside down and mirrored
        img = cv2.imread(p, -1); H, W = img.shape[:2]
        for name, q, (x, y) in (('as it is', img, (358, 281)), ('upside down', img[::-1, ::-1], (W - 358, H - 281)), ('mirrored', img[:, ::-1], (W - 358, 281)), ('on its side', cv2.rotate(img, cv2.ROTATE_90_CLOCKWISE), (H - 281, 358))): c = [o for o in sure(np.ascontiguousarray(q)) if abs(o[1] - x) < 25 and abs(o[2] - y) < 25]; bad += not c; print('found ' if c else 'MISSED', 'focus_engine_old.png', name, '|', c[0][0] if c else '', flush=True)
    for i in range(n):
        img = cv2.imread(files[r2.integers(len(files))])[..., :3]; e = min(1, 512 / max(img.shape)); kind = ('pdf', 'matrix', 'bars')[i % 3]; img, (x, y, w, h), say = stick(cv2.resize(img, None, fx=e, fy=e, interpolation=cv2.INTER_AREA), r2, kind); c = [o for o in sure(img) if abs(o[1] - x) < w / 2 + 4 and abs(o[2] - y) < h / 2 + 4]; tiny = not c and kind == 'matrix' and min(w, h) < 28 and any(abs(o[1] - x) < w / 2 + 4 and abs(o[2] - y) < h / 2 + 4 for o in u.codes(img)); bad += not c and not tiny; print('found ' if c else 'LOOK  ' if tiny else 'MISSED', 'small %-6s' % kind, say, '|', c[0][0] if c else 'under 15 pixels: only a maybe' if tiny else '', flush=True)
        if show: s = int(max(w, h) * 1.3); P = cv2.copyMakeBorder(img, s, s, s, s, cv2.BORDER_CONSTANT); t = cv2.resize(P[int(y + s / 2):int(y + s * 1.5), int(x + s / 2):int(x + s * 1.5)], (200, 200), interpolation=cv2.INTER_AREA if s > 200 else cv2.INTER_NEAREST); cv2.rectangle(t, (0, 0), (199, 199), (0, 220, 0) if c else (0, 0, 255), 3); tiles.append(t)
    r3 = np.random.default_rng(29)
    for i in range(12):                                                     # too small to be sure of: a 'maybe', so a person looks
        img, (x, y), say = speck(cv2.resize(cv2.imread(files[r3.integers(len(files))])[..., :3], (400, 400), interpolation=cv2.INTER_AREA), r3); c = [o for o in u.codes(img) if abs(o[1] - x) + abs(o[2] - y) < 8]; bad += not c; print('found ' if c else 'MISSED', 'speck', say, '|', c[0][0] if c else '', flush=True)
    for i in range(n):
        img = cv2.imread(files[r.integers(len(files))]); kind = ('qr', 'qr', 'qr', 'matrix', 'bars')[i % 5]; img, (x, y, w), say = plant(img, r, kind); c = [o for o in sure(img) if abs(o[1] - x) < w and abs(o[2] - y) < w]; bad += not c; print('found ' if c else 'MISSED', '%-6s' % kind, say, '|', c[0][0] if c else '', flush=True)
        if show: s = int(max(w * 1.6, 60)); P = cv2.copyMakeBorder(img, s, s, s, s, cv2.BORDER_CONSTANT); t = cv2.resize(P[int(y + s / 2):int(y + s * 1.5), int(x + s / 2):int(x + s * 1.5)], (200, 200), interpolation=cv2.INTER_AREA if s > 200 else cv2.INTER_NEAREST); cv2.rectangle(t, (0, 0), (199, 199), (0, 220, 0) if c else (0, 0, 255), 3); tiles.append(t)
    if show: tiles += [np.zeros_like(tiles[0])] * (-len(tiles) % 10); cv2.imwrite(show, np.vstack([np.hstack(tiles[k:k + 10]) for k in range(0, len(tiles), 10)]))
    with tempfile.TemporaryDirectory() as d:                                # the program itself with --sheet, as a helper runs it, and a sheet with letters that are not English
        img, _, _ = plant(cv2.imread(files[0]), np.random.default_rng(3), 'qr', 5.); cv2.imwrite(os.path.join(d, 'planted.png'), img); out = os.path.join(d, 'new folder', 'sheet.png'); p = subprocess.run([sys.executable, u.__file__, d, '--workers', '1', '--sheet', out], capture_output=True, text=True, encoding='utf-8', errors='replace'); fine = p.returncode == 1 and os.path.exists(out); bad += not fine; print('found ' if fine else 'MISSED', 'a run with --sheet', '' if fine else (p.stdout + p.stderr)[-300:], flush=True)
        try: u.sheet([('a.png', 'LOOK', ['text: \u1000\u102c\u1038 \u00b7 \u4f60\u597d'], [(9, 9, 8)], open(os.path.join(d, 'planted.png'), 'rb').read())], os.path.join(d, 'two.png')); fine = os.path.exists(os.path.join(d, 'two.png'))
        except Exception as e: fine = False; print(type(e).__name__, e)
        bad += not fine; print('found ' if fine else 'MISSED', 'a sheet with Burmese and Chinese letters', flush=True)
    texts = [(('www.example.com', 'sure'), 'FAIL'), (('Follow @madeup_name', ''), 'FAIL'), (('09 555 012 345', ''), 'FAIL'), (('0 20 40 60 80 100', ''), 'LOOK'), (('0123456789', ''), 'LOOK'), (('FUEL', ''), 'LOOK'), (('T0YOTA', ''), 'LOOK')]
    for (t, _), want in texts: got = [v for v, _ in u.words([(t, .95)])]; bad += got[:1] != [want]; print('found ' if got[:1] == [want] else 'MISSED', want, t, got)
    print('ALL FOUND' if not bad else '%d MISSED' % bad); return int(bool(bad))


if __name__ == '__main__': sys.exit(main(int(next((a for a in sys.argv[1:] if a.isdigit()), 20)), sys.argv[sys.argv.index('--show') + 1] if '--show' in sys.argv else None))
