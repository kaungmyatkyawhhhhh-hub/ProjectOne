"""The X167 Royale's seat middles had sideways channels of 3 to 4 mm pressed into the shape; the real ones have none, only diamonds. This fills them: every corner in
a channel comes up to the smooth line between the surface before and after it. No triangle goes away, nothing outside the seat middles moves. And the seams of cream thread."""
import numpy as np
from scipy.interpolate import PchipInterpolator, RegularGridInterpolator
# name, looks along (0 1 2 = x y z), line of the seat middle: place, inner, outer edge (twice), the channels' places along it, half width of a channel, from where to look, ends
SEATS = {'front back': dict(d=(0, 0, 1), t=1, lo=((-.28, .70), (.77, .80)), hi=((-.28, 1.754), (.77, 1.68)), at=(-.27, -.05, .17, .395, .62, .845), w=.05, start=-.9, ends=(-.37, 1.02)),
    'rear back': dict(d=(0, 0, 1), t=1, lo=((-.26, .70), (1.15, .784)), hi=((-.26, 1.56), (1.15, 1.494)), at=(-.50, -.27, .08, .42, .765), w=.055, start=2.9, ends=(-.57, 1.10)),
    'front seat': dict(d=(0, -1, 0), t=2, lo=((-1.5, .70), (-.2, .70)), hi=((-1.5, 1.754), (-.2, 1.754)), at=(-1.505, -1.245, -.975, -.715, -.455, -.19), w=.055, start=.12, ends=(-1.64, -.17)),
    'rear seat': dict(d=(0, -1, 0), t=2, lo=((1.8, .70), (3.2, .70)), hi=((1.8, 1.55), (3.2, 1.55)), at=(2.205, 2.56, 2.91), w=.06, start=.05, ends=(1.72, 3.2))}
def line(e, t): (a, x), (b, y) = e; return x+(y-x)*(np.asarray(t)-a)/(b-a)
def look(T, s, side, u, t):
    """depth of the surface at u (0 inner .. 1 outer edge) and t"""
    u, t = np.broadcast_arrays(u, t); x = side*(line(s['lo'], t)+(line(s['hi'], t)-line(s['lo'], t))*u); o = np.zeros(t.shape+(3,)); o[..., 0] = x; o[..., s['t']] = t; o[..., 3-s['t']] = s['start']; q = o.reshape(-1, 3); d, h = T.hit(q, np.repeat([s['d']], len(q), 0).astype(float), 3); return d.reshape(t.shape), h.reshape(t.shape)
def fill(p, n, red):
    import geo
    T = geo.Tree(p[red]); R = np.where(red)[0]; P = p[R].reshape(-1, 3); N = n[R].reshape(-1, 3); new, nor = P.copy(), N.copy(); D = {}; flat = {k: np.zeros(len(P), bool) for k in SEATS}
    for name, s in SEATS.items():
        if name == 'rear back': continue                                                         # (v3: a new round back, gls_shapes)
        ta = s['t']; da = 3-ta; sg = s['d'][da]; t = np.arange(s['ends'][0], s['ends'][1]+1e-6, .005); U = np.r_[.04:.961:24j]
        for side in (-1, 1):
            H, _ = look(T, s, side, U[:, None], t[None]); H[~np.isfinite(H)] = np.nan; ok = np.isfinite(H).all(0) & (abs(t[:, None]-np.array(s['at'])) > s['w']).all(1); G = np.stack([PchipInterpolator(t[ok], h[ok], extrapolate=False)(t) for h in H]); G = np.where(np.isfinite(G), G, H)
            old, smooth = (RegularGridInterpolator((U, t), q, bounds_error=False, fill_value=None) for q in (H, G)); D[name, side] = (s, smooth)
            x = P[:, 0]*side; tt = P[:, ta]; lo, hi = line(s['lo'], tt), line(s['hi'], tt); u = (x-lo)/(hi-lo); dep = (P[:, da]-s['start'])*sg; i = (u > -.012) & (u < 1.012) & (tt > t[0]) & (tt < t[-1]) & (abs(tt[:, None]-np.array(s['at'])) < s['w']+.03).any(1)
            i = np.where(i)[0]; q = np.stack([np.clip(u[i], .04, .96), tt[i]], 1); a, b = old(q), smooth(q); near = (dep[i] > b-.02) & (dep[i] < a+.05); i, q, a, b = i[near], q[near], a[near], b[near]; mid = (u[i] > .035) & (u[i] < .965); z = np.where(mid, b, dep[i]+b-a); moved = abs(z-dep[i])
            new[i, da] = s['start']+sg*z; e = .02; g = (smooth(q+[0, e])-smooth(q-[0, e]))/(2*e); m = np.zeros((len(i), 3)); m[:, da] = -sg; m[:, ta] = g; m /= np.linalg.norm(m, axis=1, keepdims=True); face = mid | (N[i]@m.mean(0) > .3); flat[name][i[mid]] = True; m[:, 0] = np.where(mid, 0, N[i][:, 0]*.9); m /= np.linalg.norm(m, axis=1, keepdims=True); nor[i[face]] = m[face]
            if side < 0: print('  %s: channels up to %.1f mm deep, %d corners moved, at most %.1f mm' % (name, np.nanmax(H-G)/3*1000, (moved > 1e-4).sum(), moved.max(initial=0)/3*1000))
    p[R], n[R] = new.reshape(-1, 3, 3), nor.reshape(-1, 3, 3); F = {k: np.zeros(len(p), bool) for k in SEATS}
    for k in F: F[k][R] = flat[k].reshape(-1, 3).all(1)
    return D, F
def thread(p, red, D, edge_lines):
    """seams: a 7 mm strip with cream stitches beside the piping on every bolster, and along edge_lines (points, normals in studs) -> triangles, normals, (along mm, across 0..1)"""
    import geo, resurface as rs
    T = geo.Tree(p[red]); f = p[red]; f = np.cross(f[:, 1]-f[:, 0], f[:, 2]-f[:, 0]); f /= np.maximum(np.linalg.norm(f, axis=1, keepdims=True), 1e-12); L = [(a, b, 0) for a, b in edge_lines]
    for (name, side), (s, _) in D.items():
        a, b = s['ends']; b = {'front back': 1.1, 'rear back': 1.12, 'front seat': -.25, 'rear seat': 3.1}[name]; t = np.arange(a+.03, b, .06)
        for u in (-.045, 1.045, -.012, 1.012):
            pipe = -.03 < u < 1.03; us = np.array([u-.02, u, u+.02] if pipe else [u]); hh, kk = look(T, s, side, us[:, None], t[None]); j = np.where(np.isfinite(hh), hh, 9).argmin(0); h, k = hh[j, np.arange(len(t))], kk[j, np.arange(len(t))]; ok = np.isfinite(h) & (k >= 0); q = np.zeros((len(t), 3)); q[:, 0] = side*(line(s['lo'], t)+(line(s['hi'], t)-line(s['lo'], t))*u); q[:, s['t']] = t; q[:, 3-s['t']] = s['start']+s['d'][3-s['t']]*h; m = f[k]; m = m*-np.sign(m@np.array(s['d'], float))[:, None]
            jump = np.r_[False, abs(np.diff(h)) > .11]; ok &= ~jump; run = np.split(np.arange(len(t)), np.where(~ok)[0]); run = max((r[ok[r]] for r in run), key=len)
            if len(run) > 5: L.append((q[run], m[run], int(pipe)))
    A, B, C = [], [], []
    for P, V, pipe in L:
        w = 1 if len(P) < 12 else 4; sm = lambda a: np.stack([np.convolve(np.pad(a[:, j], w, 'reflect', reflect_type='odd'), np.ones(2*w+1)/(2*w+1), 'valid') for j in range(3)], 1); V = sm(V); P = sm(P); V /= np.linalg.norm(V, axis=1, keepdims=True); P = P/3; a, b = rs.ribbon(P, V, .004 if pipe else .007, .0035); s = np.r_[0, np.linalg.norm(np.diff(P, axis=0), axis=1).cumsum()]*1000; c = []
        for i, q in enumerate(a):
            j = i//2; o = P[j]+V[j]*.0035; d = P[j+1]-P[j]; ln = np.linalg.norm(d); d = d/ln; x = np.cross(d, V[j]); c.append(np.stack([s[j] % 7+(q-o)@d*1000, .5+(q-o)@x/.0072], 1))
        c = np.array(c); c = np.dstack([c, np.full(c.shape[:2], pipe)]); A.append(a*3); B.append(b); C.append(c)
    print('  cream seams: %d lines, %d triangles' % (len(L), sum(map(len, A)))); return np.concatenate(A), np.concatenate(B), np.concatenate(C)
