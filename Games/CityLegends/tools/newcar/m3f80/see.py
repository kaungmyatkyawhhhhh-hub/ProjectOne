"""The model seen by the photo's own camera, next to the photo.  see.py <npz> <out.png> <photo[:x0:y0:x1:y1]>[,..] [width] [skip words,..]"""
import sys, os, json, numpy as np, cv2; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, HERE+'/../g63']
import rast; from over import View
if os.path.exists(HERE+'/mats.json'): rast.MAT = json.load(open(HERE+'/mats.json'))
def shade(parts, v, box, W, skip=(), white=None):
    x0, y0, x1, y1 = box; ss = 2; s = W*ss/(x1-x0); H = int((y1-y0)*s); W2 = W*ss
    zb = np.zeros((H, W2)); col = np.zeros((H, W2, 5)); nor = np.zeros((H, W2, 3)); idx = -np.ones((H, W2), np.int64); glass = []; m1 = np.array([v.side, 1, 1.])
    gx, gy = np.meshgrid((np.arange(W2)+.5)/s+x0, (np.arange(H)+.5)/s+y0); V = v.ray(gx, gy)[1]
    def go(P, N, m, z, c, n, i): q = v.px(P); q[..., 0] = (q[..., 0]-x0)*s; q[..., 1] = (q[..., 1]-y0)*s; rast.ras(q, N.astype(float), np.tile(np.array(m, float), (len(P), 1)), W2, H, z, c, n, i, 0)
    def paint(k, c, n):
        c, n, w = c[k].astype(np.float32), n[k].astype(np.float32), V[k].astype(np.float32); n = n/np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9); vn = (n*w).sum(-1, keepdims=True); n = np.where(vn > 0, -n, n); vn = -np.abs(vn); R = w-2*vn*n
        base = (c[..., :3]/255)**2.2; ro, me = c[..., 3:4], c[..., 4:5]; F0 = .045*(1-me)+base*me; fr = F0+(np.maximum(1-ro, F0)-F0)*(1+vn)**5; amb = .55+.45*n[..., 2:3]; sun = np.clip((n*np.array([.45, -.35, .8], np.float32)).sum(-1, keepdims=True), 0, 1); e = rast.env(R)*(1-ro)+ro*.55*(amb+.2); return base*(1-me)*(amb*.75+sun*1.1)+fr*e
    for k, (P, N) in parts.items():
        if any(q in k for q in skip): continue
        m = rast.mat(k) if not (white and 'Paint' in k) else white
        if 'SeeThrough' in k: glass.append((P, N, m)); continue
        go(P, N, m, zb, col, nor, idx)
    img = np.full((H, W2, 3), .5); h = zb > 0; img[h] = paint(h, col, nor)
    if glass:
        z2 = zb.copy(); c2, n2, i2 = np.zeros_like(col), np.zeros_like(nor), -np.ones_like(idx)
        for g in glass: go(*g, z2, c2, n2, i2)
        k = i2 >= 0; r = c2[k][:, :1]; a = np.where(r < 100, .8, .12); a = np.where((r >= 100) & (c2[k][:, 1:2] < 150), .5, a); img[k] = img[k]*(1-a)+paint(k, c2, n2)
    img = np.clip(img/(1+.25*img), 0, 1)**(1/2.2); return cv2.resize((img*255).astype(np.uint8)[..., ::-1], (W, H//ss), interpolation=cv2.INTER_AREA)
def pair(D, spec, W, skip=(), white=(225, 226, 226, .15, 0), stack=False):
    q = spec.split(':'); v = View(q[0]); b = list(map(int, q[1:5])) if len(q) > 4 else [0, 0, v.W, v.H]; a = shade(D, v, b, W, skip, white); ph = cv2.resize(v.i[max(b[1],0):b[3], max(b[0],0):b[2]], (a.shape[1], a.shape[0]), interpolation=cv2.INTER_AREA); return np.vstack([ph, a]) if stack else np.hstack([ph, a])
if __name__ == '__main__':
    D = rast.load(sys.argv[1]); W = int(sys.argv[4]) if len(sys.argv) > 4 else 900; sk = tuple(sys.argv[5].split(',')) if len(sys.argv) > 5 else (); R = [pair(D, q, W, sk) for q in sys.argv[3].split(',')]; cv2.imwrite(sys.argv[2], np.vstack(R))
