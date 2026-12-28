"""One repeat of a straightened wheel photo, big, with the design files' own (u, s) grid.   python tools/wheels/trace_view.py <ref folder> <turn deg> <n> [one] [u0 u1]
median of all repeats (one = only the first, no median); u to the right, s up, lines every 0.05, numbers every 0.1 -> <ref>/trace.jpg"""
import sys, math, cv2, numpy as np
d, turn, n = sys.argv[1], float(sys.argv[2]), int(sys.argv[3]); one = 'one' in sys.argv; f = [a for a in sys.argv[4:] if a != 'one']; u0, u1 = (float(f[0]), float(f[1])) if f else (.05, 1.04)
im = cv2.imread(d + '/photo_front_plain.jpg'); N = im.shape[0]; m = 1.1; W = 1900; S = W / (u1 - u0); hs = .33; H = int(2 * hs * S); H = min(H, 1500); hs = H / S / 2
X, Y = np.meshgrid(u0 + (np.arange(W) + .5) / S, hs - (np.arange(H) + .5) / S); T = []
for i in range(1 if one else n):
    a = math.radians(turn + i * 360 / n); y, z = X * math.cos(a) - Y * math.sin(a), X * math.sin(a) + Y * math.cos(a)
    T.append(cv2.remap(im, ((y + m) / (2 * m) * N).astype(np.float32), ((m - z) / (2 * m) * N).astype(np.float32), cv2.INTER_CUBIC))
o = np.median(np.stack(T), 0).astype(np.uint8)
for i in range(-20, 25):
    v = i * .05; c = (0, 255, 255) if i % 2 == 0 else (120, 160, 0)
    if u0 < v < u1: x = int((v - u0) * S); cv2.line(o, (x, 0), (x, H), c, 1); i % 2 == 0 and cv2.putText(o, '%.1f' % v, (x + 3, 16), 0, .5, (255, 255, 255), 1)
    if abs(v) < hs: y = int((hs - v) * S); cv2.line(o, (0, y), (W, y), c, 1); i % 2 == 0 and cv2.putText(o, '%.1f' % v, (3, y - 3), 0, .5, (255, 255, 255), 1)
cv2.imwrite(d + '/trace.jpg', o, [1, 92])
