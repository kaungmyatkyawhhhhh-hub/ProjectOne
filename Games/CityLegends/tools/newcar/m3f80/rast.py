"""Fast look at the car without Blender or the queue (numba): python rast.py <parts.npz> <outprefix> view[,view..] [w]   views: see VIEWS, or az:el:dist:x:y:z:lens"""
import sys, numpy as np, numba as nb, math, cv2, re, json, os
MAT = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'mats.json')))
VIEWS = dict(f34='38:9:8.5:0:-.1:.92:66', f34r='-38:9:8.5:0:-.1:.92:66', side='90:2:11:0:.12:.95:84', front='0:3:9:0:0:.95:80', rear='180:3:9:0:0:1.0:80', r34='142:9:8.5:0:.2:.95:60', r34r='-142:9:8.5:0:.2:.95:60', top='60:50:10:0:.1:.8:60',
             lamp='22:6:2.2:.55:-2:.85:50', nose='14:5:4:0:-2:.8:55', flank='70:8:3.4:.8:-.2:.8:45', step='75:2:2.6:.85:.4:.45:45', tail='158:8:3.2:.3:2.2:.8:45', roof='150:35:5:0:.8:1.7:45', mirror='35:5:1.8:.9:-.6:1.25:45', hood='25:28:3.6:0:-1.4:1.05:45', q='115:6:3:.8:1.5:.9:45', sp1='20:22:1.0:.82:-2.02:.66:45', sp2='60:8:1.0:.85:-2.0:.66:45', cowl='30:30:1.6:.6:-.8:1.15:45', seam='30:35:1.3:.65:-1.95:1.0:45', bump='30:0:1.9:.6:-2.1:.6:45', eye='0:0:.9:.636:-2.07:.86:45', spare='150:10:2.2:.1:2.3:1.0:45', lampr='165:5:1.1:.7:2.17:.68:45', arch='70:-4:2.4:.9:1.4:.6:45', knob='70:15:1.0:.85:.12:1.0:45', low='40:-6:7:0:0:.6:50')
def mat(n):
    n = n.split('|')[-1]; return next((v for k, v in MAT.items() if n.startswith(k)), [120, 120, 120, .5, 0])
@nb.njit(cache=True, fastmath=True)
def ras(P, N, C, W, H, zb, col, nor, idx, first):
    for t in range(len(P)):
        a, b, c = P[t, 0], P[t, 1], P[t, 2]
        if a[2] < .05 or b[2] < .05 or c[2] < .05: continue
        ar = (b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
        if abs(ar) < 1e-9: continue
        x0 = max(int(min(a[0], b[0], c[0])), 0); x1 = min(int(max(a[0], b[0], c[0]))+1, W-1); y0 = max(int(min(a[1], b[1], c[1])), 0); y1 = min(int(max(a[1], b[1], c[1]))+1, H-1)
        for y in range(y0, y1+1):
            for x in range(x0, x1+1):
                px, py = x+.5, y+.5
                u = ((b[0]-px)*(c[1]-py)-(c[0]-px)*(b[1]-py))/ar; v = ((c[0]-px)*(a[1]-py)-(a[0]-px)*(c[1]-py))/ar; w = 1-u-v
                if u < 0 or v < 0 or w < 0: continue
                iz = u/a[2]+v/b[2]+w/c[2]
                if iz > zb[y, x]:
                    zb[y, x] = iz; idx[y, x] = first+t; k0, k1, k2 = u/a[2]/iz, v/b[2]/iz, w/c[2]/iz
                    for q in range(3): nor[y, x, q] = N[t, 0, q]*k0+N[t, 1, q]*k1+N[t, 2, q]*k2
                    for q in range(5): col[y, x, q] = C[t, q]
def env(d):                                    # a street under a bright sky: gradient, a dark horizon band, two soft boxes
    z = d[..., 2]; c = np.where(z[..., None] > 0, np.array([.75, .85, 1.])*(1.15-.55*np.clip(z, 0, 1)[..., None]), np.array([.28, .27, .26])*(.6+.4*np.clip(-z*3, 0, 1)[..., None]))
    band = np.exp(-(((z-.06)/.07)**2)); c = c*(1-.75*band[..., None]); a = np.arctan2(d[..., 0], -d[..., 1]); tree = (np.sin(a*9)+np.sin(a*23+1) > .4)&(z > 0)&(z < .28); c = np.where(tree[..., None], c*.45, c)
    return c+1.6*np.exp(-(((z-.75)/.12)**2))[..., None]
def render(parts, view, W=1200, H=750, ss=2, skip=()):
    az, el, r, x, y, z, lens = map(float, VIEWS.get(view, view).split(':')); az, el = math.radians(az), math.radians(el); tgt = np.array([x, y, z]); W, H = W*ss, H*ss
    f = -np.array([math.sin(az)*math.cos(el), -math.cos(az)*math.cos(el), math.sin(el)]); eye = tgt-f*r; rt = np.cross(f, [0, 0, 1]); rt /= np.linalg.norm(rt); up = np.cross(rt, f); F = lens/36*W
    zb = np.zeros((H, W)); col = np.zeros((H, W, 5)); nor = np.zeros((H, W, 3)); idx = -np.ones((H, W), np.int64); glass = []
    def go(P, N, m, z_, c_, n_, i_):
        q = P-eye; Q = np.stack([W/2+F*(q@rt)/np.maximum(q@f, 1e-3), H/2-F*(q@up)/np.maximum(q@f, 1e-3), q@f], -1); ras(Q, N.astype(float), np.tile(np.array(m, float), (len(P), 1)), W, H, z_, c_, n_, i_, 0)
    jx, jy = np.meshgrid((np.arange(W)+.5-W/2)/F, (H/2-np.arange(H)-.5)/F); V = f+jx[..., None]*rt+jy[..., None]*up; V /= np.linalg.norm(V, axis=-1, keepdims=True)
    def shade(k, c, n):                            # only the pixels that need it
        c, n, v = c[k].astype(np.float32), n[k].astype(np.float32), V[k].astype(np.float32)
        n = n/np.maximum(np.linalg.norm(n, axis=-1, keepdims=True), 1e-9); vn = (n*v).sum(-1, keepdims=True); n = np.where(vn > 0, -n, n); vn = -np.abs(vn); R = v-2*vn*n
        base = (c[..., :3]/255)**2.2; ro, me = c[..., 3:4], c[..., 4:5]; F0 = .045*(1-me)+base*me; fr = F0+(np.maximum(1-ro, F0)-F0)*(1+vn)**5
        amb = .55+.45*n[..., 2:3]; sun = np.clip((n*np.array([.45, -.55, .7], np.float32)).sum(-1, keepdims=True), 0, 1); e = env(R)*(1-ro)+ro*.55*(amb+.2)
        return base*(1-me)*(amb*.75+sun*1.1)+fr*e
    for k, (P, N) in parts.items():
        if any(s in k for s in skip): continue
        if 'SeeThrough' in k: glass.append((P, N, mat(k))); continue
        go(P, N, mat(k), zb, col, nor, idx)
    img = np.where(V[..., 2:3] > 0, .62, .42)*np.ones(3); hit = zb > 0; img[hit] = shade(hit, col, nor)
    if glass:
        z2 = zb.copy(); c2, n2, i2 = np.zeros_like(col), np.zeros_like(nor), -np.ones_like(idx)
        for P, N, m in glass: go(P, N, m, z2, c2, n2, i2)
        k = i2 >= 0; a = np.where(c2[k][:, :1] < 100, .72, .12); a = np.where((c2[k][:, :1] >= 100) & (c2[k][:, 1:2] < 150), .55, a); img[k] = img[k]*(1-a)+shade(k, c2, n2)
    img = np.clip(img/(1+.25*img), 0, 1)**(1/2.2); return cv2.resize((img*255).astype(np.uint8)[..., ::-1], (W//ss, H//ss), interpolation=cv2.INTER_AREA)
def load(p): z = np.load(p); return {k[:-2]: (z[k], z[k[:-2]+'/n']) for k in z.files if k.endswith('/p')}
if __name__ == '__main__':
    parts = load(sys.argv[1]); W = int(sys.argv[4]) if len(sys.argv) > 4 else 1200
    for i, v in enumerate(sys.argv[3].split(',')): cv2.imwrite(f'{sys.argv[2]}{v if ":" not in v else i}.png', render(parts, v, W, int(W*.625)))
