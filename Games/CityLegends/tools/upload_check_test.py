"""upload_check_test.py: proof that upload_check.py finds what it must (27 Dec 2026). Everything planted here is made up and stays in memory.
  python tools/upload_check_test.py [how many] [--show out.png]"""
import glob, os, sys
import cv2, numpy as np
import upload_check as u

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
    ink, card = lay(big), lay(np.ones_like(big)); gap = float(r.uniform(28, 160)); base = float(np.clip(img.mean() + r.uniform(-30, 30), gap / 2 + 5, 250 - gap / 2)); see = float(r.uniform(.75, 1)); flip = r.random() < .25; v = base + (gap / 2) * (1 - 2 * (ink / np.maximum(card, 1e-3)).clip(0, 1)) * (-1 if flip else 1)
    out = img.astype(np.float32).copy(); ch = [int(r.integers(3))] if r.random() < .2 else [0, 1, 2]
    for q in ch: out[..., q] = out[..., q] * (1 - card * see) + v * card * see
    return np.clip(out, 0, 255).astype(np.uint8), (at[0], at[1], m * max(w, h)), 'field %.1f px, %3.0f wide, %3.0f degrees, contrast %3.0f%s%s' % (m, m * w, ang, gap * see, ', light on dark' if flip else '', ', one colour only' if len(ch) < 3 else '')


def main(n=20, show=None):
    cv2.setNumThreads(1); r = np.random.default_rng(27); files = sorted(f for g in GROUND for f in glob.glob(os.path.join(ROOT, g)) if os.path.getsize(f) > 90000); bad = 0; tiles = []
    for f in ('plate5_color3.png', 'plate_color3.png'):
        p = os.path.join(ROOT, 'imports', 'sync', 'plates', f)
        if os.path.exists(p): c = u.codes(cv2.imread(p, -1)); bad += not c; print('found ' if c else 'MISSED', f, c[0][0] if c else '', flush=True)
    for i in range(n):
        img = cv2.imread(files[r.integers(len(files))]); kind = ('qr', 'qr', 'qr', 'matrix', 'bars')[i % 5]; img, (x, y, w), say = plant(img, r, kind); c = [o for o in u.codes(img) if abs(o[1] - x) < w and abs(o[2] - y) < w]; bad += not c; print('found ' if c else 'MISSED', '%-6s' % kind, say, '|', c[0][0] if c else '', flush=True)
        if show: s = int(max(w * 1.6, 60)); P = cv2.copyMakeBorder(img, s, s, s, s, cv2.BORDER_CONSTANT); t = cv2.resize(P[int(y + s / 2):int(y + s * 1.5), int(x + s / 2):int(x + s * 1.5)], (200, 200), interpolation=cv2.INTER_AREA if s > 200 else cv2.INTER_NEAREST); cv2.rectangle(t, (0, 0), (199, 199), (0, 220, 0) if c else (0, 0, 255), 3); tiles.append(t)
    if show: tiles += [np.zeros_like(tiles[0])] * (-len(tiles) % 10); cv2.imwrite(show, np.vstack([np.hstack(tiles[k:k + 10]) for k in range(0, len(tiles), 10)]))
    texts = [(('www.example.com', 'sure'), 'FAIL'), (('Follow @madeup_name', ''), 'FAIL'), (('09 555 012 345', ''), 'FAIL'), (('0 20 40 60 80 100', ''), 'LOOK'), (('0123456789', ''), 'LOOK'), (('FUEL', ''), 'LOOK'), (('T0YOTA', ''), 'LOOK')]
    for (t, _), want in texts: got = [v for v, _ in u.words([(t, .95)])]; bad += got[:1] != [want]; print('found ' if got[:1] == [want] else 'MISSED', want, t, got)
    print('ALL FOUND' if not bad else '%d MISSED' % bad); return int(bool(bad))


if __name__ == '__main__': sys.exit(main(int(next((a for a in sys.argv[1:] if a.isdigit()), 20)), sys.argv[sys.argv.index('--show') + 1] if '--show' in sys.argv else None))
