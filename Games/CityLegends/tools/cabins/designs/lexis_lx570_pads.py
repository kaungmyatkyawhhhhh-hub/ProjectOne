"""One shaped seat pad (a back or a cushion) of the lexis_lx570: a net whose rows and columns run ALONG the real seams, so every seam is a sunken groove, every side a raised bolster, and the front edge rolls down. Shade goes with the shape: dark in the grooves and in the corner of back and cushion, a little light on the crowns."""
from lexis_lx570_base import *
from scipy.spatial import cKDTree
TOL = .0016
NC = 17                                                                                      # columns from the middle outwards: 0 middle .. 3 inner seam .. 7 bolster seam .. 11 ridge .. 13 edge .. 16 behind
def pad(c, fr, rows, W, a, b, HB, zc, side, chev=None, lum=None, H=1., deep=(.0060, .0075), inner=1., clip=None, plan=0., low=.07, letters=None):
    """rows = [(v, y, z drop)]; W, a, b, HB, zc = curves over v: outer edge, inner seam, bolster seam, bolster height, height of the middle. side = f(W, z) -> three (x, z) down and round behind.
    chev = (v, fall): the seam below the shoulders, level between the inner seams and falling outwards. lum = v of the level seam across the middle. inner = how high the bolster is at x < 0. clip = f(x, y) -> x."""
    e = .0052; G, K = [], []; ridge = .032
    for v, y0, dz in rows:
        w, A_, B_, h, z0 = (float(q(v)) for q in (W, a, b, HB, zc)); r = w-ridge*min(1, w/.2); X = A(0, .55*A_, A_-e, A_, A_+e, (A_+B_)/2, B_-e, B_, B_+e, B_+(r-B_)*.5, B_+(r-B_)*.82, r, r+(w-r)*.62, w)
        up = 0 if chev is None else smooth(chev[0]-.004, chev[0]+.03, v); ga = deep[0]*(1-.35*up); gb = deep[1]*(1-up); fr_ = smooth(.40, .47, v) if chev is None else 0; ga, gb = ga*(1-.75*fr_), gb*(1-.75*fr_)
        out = []
        for s in (-1, 1):
            hh = h*(inner if s < 0 else 1); Z = z0+A(.0035, .0020, -.0010, -ga, .0004, .0050+hh*.03, .0010+hh*.03, -gb+hh*.05, hh*.20, hh*.66, hh*.92, hh, hh*.80-.007, hh*.34-.030)
            k = np.array([1.05, 1.03, .98, .76 if ga > .002 else .95, .98, 1.04, .98, .74+.24*up, .98, 1.01, 1.05, 1.07, 1.0, .90])
            cr = 0 if chev is None else np.exp(-((v-chev[0])/.0034)**2); Z = Z-deep[1]*cr*np.r_[np.ones(11), .7, .35, .1]; k = k*(1-.24*cr*np.r_[np.ones(12), .6, .3])
            lu = 0 if lum is None else np.exp(-((v-lum)/.0034)**2); m = np.r_[1, 1, 1, .6, .2, np.zeros(9)]; Z = Z-.0050*lu*m; k = k*(1-.20*lu*m); k = k+(1-k)*.6*fr_*(k < 1)
            Y = np.full(14, y0)
            if chev is not None: f = np.clip((X-A_)/max(w-A_, .01), 0, 1)**.9; q = smooth(chev[0]-.33*H, chev[0], v)*(1-smooth(chev[0], chev[0]+.17*H, v)); Y = Y-chev[1]*f*q; Z = Z+.0060*np.exp(-((v-chev[0]-.055*H)/(.040*H))**2)*np.r_[np.ones(11), .8, .5, .2]
            Y = Y-plan*(X/w)**2*smooth(.15, .42, v); k = k*(1-.34*np.exp(-(v/low)**2)); Z = Z-dz*(1-.10*(X/w)**2)
            S = side(w, Z[-1]); X_ = np.r_[X, [q[0] for q in S]]; Z = np.r_[Z, [q[1] for q in S]]; Y = np.r_[Y, [Y[-1]]*3]; k = np.r_[k, .80, .70, .60]; out.append((X_*s, Y, Z, k))
        L, R = out; g = np.stack([np.r_[L[i][::-1], R[i][1:]] for i in range(4)], 1); g[NC-1, 2] = (L[2][0]+R[2][0])/2
        if clip is not None: g[:, 0] = [clip(x, y) for x, y in g[:, :2]]
        G.append(g[:, :3]); K.append(g[:, 3])
    G, K = np.array(G), np.array(K); m, n = K.shape; mat = np.full((m-1, n-1), 'R'); V = [r[0] for r in rows]
    for i in range(m-1):
        for j in range(n-1): q = abs(j-(n-2)/2); q = int(q); mat[i, j] = letters((V[i]+V[i+1])/2, q)
    G, K, mat = (G[:, ::-1], K[:, ::-1], mat[:, ::-1]) if np.cross(G[1, NC]-G[0, NC], G[0, NC+1]-G[0, NC])[2] < 0 else (G, K, mat)
    n0 = len(c.L); E.quilt(c, G, mat, LOOKS, fr, 58, G[..., :2]); T = cKDTree(fr(G.reshape(-1, 3)).reshape(-1, 3)); kk = K.ravel()
    for l in c.L[n0:]: d, i = T.query(l['p'].reshape(-1, 3)); l['c'] = np.clip(l['c']*(.95 if l['part'] == 'Detail' else 1)*kk[i].reshape(-1, 3, 1), 0, 255); l['tol'] = TOL
    return Lay(c, n0, len(c.L)), G
def roll(ys, y1, r, down, steps=(18, 38, 58, 78, 92)):
    """Rows of a cushion: level to y1, then round the front edge with radius r and down."""
    return [(y, y, 0.) for y in ys]+[(y1+r*np.sin(rad(t)), y1+r*np.sin(rad(t)), r*(1-np.cos(rad(t)))) for t in steps]+[(y1+r, y1+r-.004, down)]
def soft_shell(c, o, f, h, col, inset_=(.0, .004, .014, .030), z=(-.020, .0, .55, .86)):
    """A black shell with a soft rounded border: outline o swells to height h."""
    R = [ring3(inset(o, i) if i else o, zz if zz <= 0 else zz*h) for i, zz in zip(inset_, z)]+[ring3(inset(o, .070), h)]
    c.add('Leather', loft(R, cap1=True), col, f, 60)
