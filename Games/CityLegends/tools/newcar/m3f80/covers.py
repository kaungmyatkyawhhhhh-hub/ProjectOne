"""Fine joint lines on the bumpers: the lamp washers' covers in front and the round tow eye cover at the rear, laid on the finished skin."""
import numpy as np
from kit import rounded, circle, tube, densify
def hit(P, N, o, v):
    """first skin met by each ray"""
    a, e, f = P[:, 0], P[:, 1]-P[:, 0], P[:, 2]-P[:, 0]; out = []
    for q, d in zip(np.broadcast_to(o, v.shape), v):
        h = np.cross(d, f); D = (e*h).sum(1); D = np.where(abs(D) < 1e-14, 1e-14, D); s = q-a; u = (s*h).sum(1)/D; k = np.cross(s, e); w = (k@d)/D; t = (f*k).sum(1)/D; m = (u > -1e-6)&(w > -1e-6)&(u+w < 1+1e-6)&(t > 1e-4); i = np.where(m, t, 9e9).argmin()
        if not m[i]: out.append([np.nan]*6); continue
        n = N[i, 0]*(1-u[i]-w[i])+N[i, 1]*u[i]+N[i, 2]*w[i]; out.append([*(q+d*t[i]), *(n/np.linalg.norm(n))])
    return np.array(out)
def lines(B, D):
    """B: a bag for the new pieces, D: the finished parts"""
    w = rounded([(-.664, .531), (-.708, .537), (-.690, .492), (-.646, .487)], .007, 4); w = densify(w, .007); t = circle(-.418, .520, .031, 32)
    for part, o, d in (('Body_Paint_Front', np.c_[w[:, 0]-.35, np.full(len(w), -2.9), w[:, 1]], (.35/.94, 1, 0)), ('Body_Paint_Front', np.c_[-w[::-1, 0]+.35, np.full(len(w), -2.9), w[::-1, 1]], (-.35/.94, 1, 0)), ('Body_Paint_BumperR', np.c_[t[:, 0], np.full(len(t), 3.), t[:, 1]], (0, -1., 0))):
        d = np.array(d, float); d /= np.linalg.norm(d); P, N = D[part]; h = np.concatenate([hit(P.astype(float), N.astype(float), q[None], d[None]) for q in o])
        if np.isnan(h).any(): print('cover line misses the skin', part); continue
        print('cover', part, h[:, :3].min(0).round(3), h[:, :3].max(0).round(3)); tube(B, 'Body_Trim', h[:, :3]-h[:, 3:]*.0005, .0012, n=4, closed=True)
    from boot import SB, EDGE; e = np.array([q for q in EDGE if q[1] > .25 and q[0] <= .5691]); e = np.vstack([e, e[:-1][::-1]*[-1, 1]]); q = np.vstack([np.linspace(a, b, max(2, int(np.linalg.norm(b-a)/.03)+1))[:-1] for a, b in zip(e, e[1:])]+[e[-1:]])
    p, n = SB(q*[.9975, 1]-[0, .0008]); tube(B, 'Body_Trim', p-n*.0008, .0024, n=6)          # the joint under the boot lid reads as one dark line, like on the photos
