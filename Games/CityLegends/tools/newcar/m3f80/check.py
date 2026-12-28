"""Own checks on car_parts.npz: wrong-lit paint, turned faces, the two sides, faces closer than 3.5 mm that look the same way (flicker), light through the shut door gaps."""
import sys, os, re, numpy as np, numba as nb; HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, HERE+'/../../cars']
OUT = os.path.abspath(HERE+'/../../../build/new4/bnw_m3_f80')+'/'; Z = np.load(OUT+('parts.npz' if 'raw' in sys.argv else 'car_parts.npz')); K = sorted({k[:-2] for k in Z.files})
P = np.concatenate([Z[k+'/p'] for k in K]).astype(float); N = np.concatenate([Z[k+'/n'] for k in K]).astype(float); own = np.concatenate([np.full(len(Z[k+'/p']), i) for i, k in enumerate(K)])
f = np.cross(P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]); ar = np.linalg.norm(f, axis=1); f /= np.maximum(ar, 1e-12)[:, None]; e = np.linalg.norm(P-np.roll(P, 1, 1), axis=2).max(1); fat = ar/np.maximum(e, 1e-9) > .001
n = N/np.maximum(np.linalg.norm(N, axis=2, keepdims=True), 1e-9); d = (n*f[:, None]).sum(2)
for i, k in enumerate(K):
    m = (own == i)&fat; far = m&(d.min(1) < .5); back = m&(d.mean(1) < -.3)
    if ar[far].sum()/2 > 1e-4 or back.any(): w = np.where(far)[0]; w = w[np.argsort(-ar[w])][:3]; print('lit   %-20s wrong %d faces %.1f cm2, turned %d  at' % (k, far.sum(), ar[far].sum()/2*1e4, back.sum()), P[w].mean(1).round(2).tolist())
import sides
for k in K:
    if not k.startswith('Body_'): continue
    T = Z[k+'/p'].astype(float); S, a = sides.points(T, .0004, 9999); from scipy.spatial import cKDTree; dd, _ = cKDTree(S*[-1, 1, 1]).query(S); m = dd > .03
    if a[m].sum() > 4e-3: print('sides %-20s %.0f cm2 without its mirror image, middle' % (k, a[m].sum()*1e4), S[m].mean(0).round(2))
@nb.njit(cache=True)
def layers(Q, facing, W, H, z, ix):                    # Q: x, y pixels, depth; the four nearest layers
    for t in range(len(Q)):
        a, b, c = Q[t, 0], Q[t, 1], Q[t, 2]; r = (b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
        if abs(r) < 1e-9: continue
        for y in range(max(int(min(a[1], b[1], c[1])), 0), min(int(max(a[1], b[1], c[1]))+1, H-1)+1):
            for x in range(max(int(min(a[0], b[0], c[0])), 0), min(int(max(a[0], b[0], c[0]))+1, W-1)+1):
                px, py = x+.5, y+.5; u = ((b[0]-px)*(c[1]-py)-(c[0]-px)*(b[1]-py))/r; v = ((c[0]-px)*(a[1]-py)-(a[0]-px)*(c[1]-py))/r
                if u <= 1e-6 or v <= 1e-6 or 1-u-v <= 1e-6: continue
                h = u*a[2]+v*b[2]+(1-u-v)*c[2]
                for q in range(4):
                    if h < z[y, x, q]:
                        for s in range(3, q, -1): z[y, x, s] = z[y, x, s-1]; ix[y, x, s] = ix[y, x, s-1]
                        z[y, x, q] = h; ix[y, x, q] = t; break
def look(v, S=330, sel=None):
    v = np.array(v, float); v /= np.linalg.norm(v); a = np.cross(v, [0, 0, 1] if abs(v[2]) < .9 else [1, 0, 0]); a /= np.linalg.norm(a); b = np.cross(a, v); W = 1720; c = np.array([0, .12, 1.])
    X = P-c; Q = np.stack([W/2+X@a*S, W/2-X@b*S, -(X@v)], -1); 
    if sel is not None: Q = np.where(sel[:, None, None], Q, 0)
    z = np.full((W, W, 4), 1e9); ix = -np.ones((W, W, 4), np.int64); layers(Q, d, W, W, z, ix); return v, a, b, c, W, z, ix
seen = {}
if __name__ == '__main__':
    for v in ((0, -1, .02), (0, 1, .02), (1, .02, 0), (-1, .02, 0), (.02, .03, 1), (.7, -.7, .3), (-.7, .7, .3), (.7, .7, .4), (-.7, -.7, .4), (.5, 0, .8), (0, -.6, .7)):
        w, a, b, c, W, z, ix = look(v)
        for q in range(2):
            i, j = ix[..., q], ix[..., q+1]; ok = (i >= 0)&(j >= 0); A, B_ = f[i], f[j]; g = (z[..., q+1]-z[..., q])*np.abs((A*w).sum(-1)); m = ok&((A*B_).sum(-1) > .985)&((A*w).sum(-1) > .15)&(g < .0035)
            for o, p_ in zip(*np.unique(own[i[m]]*1000+own[j[m]], return_counts=True)):
                if p_ < 12: continue
                s = m&(own[i]*1000+own[j] == o); y, x = np.where(s); k = (K[o//1000], K[o % 1000]); at = P[i[s]].mean(1); mid = at[np.argmin(np.abs(at-np.median(at, 0)).sum(1))].round(3)
                if p_ > seen.get(k, (0,))[0]: seen[k] = (int(p_), float(np.median(g[s])*1000), mid.tolist(), [q, tuple(v)])
    for k, s in sorted(seen.items(), key=lambda t: -t[1][0]): print('near ', *k, 'pixels(3mm) %d gap %.2f mm' % s[:2], s[2:])
    solid = np.array([not k.startswith('SeeThrough') for k in K])[own]; win = ~solid
    for v in ((1, 0, 0), (1, .5, 0), (1, -.5, 0), (1, .2, .4), (1, -.2, -.25), (-1, .4, .1), (-1, -.4, .1), (0, 1, 0), (.3, 1, .1), (0, -1, .0), (.3, -1, .3)):
        w, a, b, c, W, z, ix = look(v, sel=solid); i = ix[..., 0]; hole = (i >= 0)&((f[i]*w).sum(-1) < 0); hole &= ~((P[i].mean(-2))[..., 2] < .55)
        w2, *_, z2, ix2 = look(v, sel=win); hole &= z2[..., 0] > 1e8; from scipy import ndimage as ni; L, m = ni.label(hole)
        if m:
            sz = ni.sum(hole, L, range(1, m+1))
            for q in np.argsort(-sz)[:4]:
                if sz[q] > 15: y, x = ni.center_of_mass(L == q+1); y, x = np.argwhere(L == q+1)[len(np.argwhere(L == q+1))//2]; pt = c+a*(x-W/2)/330-b*(y-W/2)/330-w*z[y, x, 0]; print('open ', v, int(sz[q]), 'px back of', K[own[i[y, x]]], pt.round(2).tolist())
