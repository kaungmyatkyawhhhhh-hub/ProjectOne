"""Finds the metal rim's outer edge on a wheel photo from a few rough points, for photo_face.py --rim.
    python tools/wheels/rim_points.py shot.jpg "x,y x,y ..." [band 0.05] [check.jpg]
Fits an ellipse to the rough points, looks along rays for the strongest bright-to-dark step inside +-band of it, drops outliers."""
import sys, math, cv2, numpy as np
im = cv2.imread(sys.argv[1]); P = np.array([[float(v) for v in p.split(',')] for p in sys.argv[2].split()], np.float32)
band = float(sys.argv[3]) if len(sys.argv) > 3 else .05
g = cv2.GaussianBlur(cv2.cvtColor(im, cv2.COLOR_BGR2GRAY), (0, 0), 1.5).astype(np.float32)
E = cv2.fitEllipse(P)
for it in range(3):
    (cx, cy), (w, h), an = E; t = math.radians(an); Q = []
    for a in np.arange(0, 360, 5):
        c, s = math.cos(math.radians(a)) * w / 2, math.sin(math.radians(a)) * h / 2
        d = np.array([c * math.cos(t) - s * math.sin(t), c * math.sin(t) + s * math.cos(t)])
        k = np.linspace(1 - band, 1 + band, 121); X, Y = cx + d[0] * k, cy + d[1] * k
        if X.min() < 1 or Y.min() < 1 or X.max() > im.shape[1] - 2 or Y.max() > im.shape[0] - 2: continue
        v = cv2.remap(g, X[None].astype(np.float32), Y[None].astype(np.float32), 1)[0]; m = max(2, int(3 / np.linalg.norm(d) / (k[1] - k[0])))
        q = v[:-2 * m] - v[2 * m:]; i = int(np.argmax(q))
        if q[i] > 25: Q.append((X[i + m], Y[i + m]))
    Q = np.array(Q, np.float32)
    for _ in range(4):
        E = cv2.fitEllipse(Q); (cx, cy), (w, h), an = E; t = math.radians(an); d = Q - (cx, cy)
        r = np.hypot((d[:, 0] * math.cos(t) + d[:, 1] * math.sin(t)) / (w / 2), (-d[:, 0] * math.sin(t) + d[:, 1] * math.cos(t)) / (h / 2)); ok = abs(r - 1) < max(.004, 2 * np.median(abs(r - 1)))
        if ok.all() or ok.sum() < 8: break
        Q = Q[ok]
    band = max(.02, band * .6)
print(' '.join('%.0f,%.0f' % tuple(q) for q in Q[::max(1, len(Q) // 30)])); print('ellipse', E, len(Q), file=sys.stderr)
if len(sys.argv) > 4:
    for q in Q: cv2.circle(im, tuple(int(v) for v in q), 4, (0, 255, 0), -1)
    cv2.imwrite(sys.argv[4], im)
