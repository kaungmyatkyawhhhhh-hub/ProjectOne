"""no_code.py: does a picture hold a code square (a square with three corner boxes)? Roblox reads any QR-like square as an off-site link and takes the picture down.
    python tools/plates/no_code.py <picture or .glb> ...
A corner box is a dark ring round a light ring round a dark middle, 7 fields wide. It is searched in every size from 1.2 to 14 pixels a
field, dark on light and light on dark; three of the same size on the corners of a square = a code."""
import json, os, struct, sys
import cv2, numpy as np


def layers(img):
    """the picture as it can be seen: on black, on white, its see-through part, every colour alone"""
    img = img if img.ndim == 3 else img[..., None]; a = img[..., 3:].astype(np.float32) / 255 if img.shape[2] == 4 else None; c = img[..., :3].astype(np.float32); g = c.mean(2); out = [c[..., i] for i in range(3)] if c.shape[2] == 3 and np.abs(c - g[..., None]).max() > 40 and a is None else [g]
    return out + ([g * a[..., 0] + b * (1 - a[..., 0]) for b in (0, 255)] + [a[..., 0] * 255] if a is not None else [])


def box(m):
    """a corner box, m pixels a field, with half a light field round it"""
    k = 12; b = np.full((8 * k, 8 * k), 255, np.uint8)
    for i, v in ((.5, 0), (1.5, 255), (2.5, 0)): b[int(i * k):int((8 - i) * k), int(i * k):int((8 - i) * k)] = v
    n = max(9, round(8 * m)); return cv2.resize(b, (n, n), interpolation=cv2.INTER_AREA).astype(np.float32)


def codes(img, good=.62):
    """[(x, y, side)] of the code squares in a picture"""
    found = []
    for g in layers(img):
        if g.std() < .5: continue
        for m in np.geomspace(1.2, 14, 27):
            t = box(m); n = len(t)
            if n >= min(g.shape): break
            r = np.nan_to_num(cv2.matchTemplate(g.astype(np.float32), t, cv2.TM_CCOEFF_NORMED), nan=0, posinf=0, neginf=0)
            f = lambda a: cv2.boxFilter(a, cv2.CV_64F, (n, n), anchor=(0, 0), borderType=cv2.BORDER_CONSTANT)[:r.shape[0], :r.shape[1]]
            G = g.astype(np.float64); r[f(G * G) - f(G) ** 2 < 25] = 0                       # (an even area has no score)
            for s in (r, -r):
                top = (s > good) & (s >= cv2.dilate(s, np.ones((3, 3))) - 1e-6); P = np.argwhere(top)
                if len(P) > 400: P = P[np.argsort(-s[top])[:400]]
                for p in P:                                                     # p = the corner between the two others
                    d = P - p; L = np.hypot(*d.T); near = d[(L > 9 * m) & (L < 60 * m)]
                    for q in near:
                        w = np.abs(near - np.array([q[1], -q[0]])).max(1)
                        if (w < 1.6 * m).any(): found.append((int(p[1]), int(p[0]), int(np.hypot(*q) + 7 * m)))
        if found: break
    return found


def pictures(path):
    """a picture, or every picture inside a glb: [(name, pixels)]"""
    if not path.endswith('.glb'): return [(os.path.basename(path), cv2.imread(path, cv2.IMREAD_UNCHANGED))]
    b = open(path, 'rb').read(); n = struct.unpack_from('<I', b, 12)[0]; J = json.loads(b[20:20 + n]); out = []
    for i in J.get('images', []): v = J['bufferViews'][i['bufferView']]; o = 28 + n + v.get('byteOffset', 0); out.append((os.path.basename(path) + ' > ' + i.get('name', '?'), cv2.imdecode(np.frombuffer(b[o:o + v['byteLength']], np.uint8), cv2.IMREAD_UNCHANGED)))
    return out


def fake(size=1024, m=2.4, at=(500, 300), dark=132, light=172):
    """a picture with a made-up code in it, only in memory: the search has to find this one"""
    c = 21; b = np.random.default_rng(9).integers(0, 2, (c, c)).astype(np.float32)
    for y, x in ((0, 0), (0, c - 7), (c - 7, 0)): b[y:y + 7, x:x + 7] = 1; b[y + 1:y + 6, x + 1:x + 6] = 0; b[y + 2:y + 5, x + 2:x + 5] = 1
    n = round((c + 2) * m); q = cv2.resize(np.pad(light + (dark - light) * b, 1, constant_values=light), (n, n), interpolation=cv2.INTER_AREA); g = np.full((size, size, 3), 45, np.uint8); g[at[1]:at[1] + n, at[0]:at[0] + n] = np.round(q)[..., None]; return g


if __name__ == '__main__':
    bad = 0
    for p in sys.argv[1:]:
        for n, img in pictures(p): c = codes(img); bad += bool(c); print('FAIL' if c else 'PASS', n, f'a code square at pixel {c[0][0]}, {c[0][1]}, {c[0][2]} wide' if c else '')
    sys.exit(bool(bad))
